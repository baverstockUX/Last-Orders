extends RefCounted
## Fixtures for bond and keepsake tests: the narrative snapshot plus the
## derived flags, a bonds balance section and two keepsakes, all in memory.
##
## Usage:
## [codeblock]
## const Bx = preload("res://tests/unit/bonds/bond_fixtures.gd")
## var db: GameDb = Bx.db()
## var book := BondBook.new(db, ProfileData.new())
## [/codeblock]

const Fx = preload("res://tests/unit/narrative/narrative_fixtures.gd")

## Thresholds used throughout the tests (the shipped numbers).
const THRESHOLDS: Array = [5, 18, 40, 75]

const DERIVED: Array = [
	{"id": "bond.*", "type": "int", "default": 0},
	{"id": "bond_rounds.*", "type": "int", "default": 0},
	{"id": "keepsake_owned.*", "type": "bool", "default": false},
	{"id": "keepsake_held", "type": "string", "default": ""},
	{"id": "stakes_points", "type": "int", "default": 0},
	{"id": "stakes_has.*", "type": "bool", "default": false},
	{"id": "assist_on", "type": "bool", "default": false},
	{"id": "build_family", "type": "string", "default": ""},
	{"id": "quick_restarted_last", "type": "bool", "default": false},
	{"id": "last_relic.*", "type": "bool", "default": false},
]


## The bonds balance section (mirrors data/balance/bonds.json).
static func bonds_section(overrides: Dictionary = {}) -> Dictionary:
	var b: Dictionary = {
		"patrons": ["mara", "brenna", "ysolde", "pip", "tobin", "hal"],
		"present_when": {"hal": [{"flag": "brenna_brother_found", "op": "==", "value": true}]},
		"thresholds": THRESHOLDS.duplicate(),
		"points": {"night": 1, "death": 1, "win": 2, "talk": 2, "tale": 3, "round": 2},
		"tale_teller": "tobin",
		"round_cost": 15,
		"keepsake_step": 2,
		"rank_steps": [2, 3, 4],
		"round_thanks": "Much obliged.",
		"patron_names": {"mara": "Mara", "brenna": "Brenna", "ysolde": "Ysolde", "pip": "Pip", "tobin": "Tobin", "hal": "Hal"},
		"step_names": ["Strangers", "Nodding terms", "Friends", "Trusted", "Kin"],
		"ui": {"rank": "Rank {rank}", "locked": "Grows with {name}'s trust", "round_label": "Buy {name} a round ({cost} Embers)"},
	}
	b.merge(overrides, true)
	return b


## Two keepsakes: Ysolde's die (start Luck, a run modifier, a build hook)
## and Mara's towel (start gold cost, a build modifier).
static func keepsakes() -> Array:
	return [
		{"id": "ysoldes_bone_die", "patron": "ysolde", "name": "Ysolde's Bone Die", "family": "gambler", "blurb": "b", "icon": "bone_die",
			"ranks": [
				{"gain": "g1", "cost": "c1", "effects": [{"type": "start_luck", "amount": 1}, {"type": "run_modifier", "key": "crit_range", "value": 1, "act": 1}],
					"build": [{"type": "build_hook", "on": "on_fumble", "action": "luck", "amount": 1, "limit": "room"}]},
				{"gain": "g2", "cost": "c2", "effects": [{"type": "start_luck", "amount": 1}, {"type": "run_modifier", "key": "crit_range", "value": 1, "act": 0}],
					"build": [{"type": "build_modifier", "key": "crit_damage_bonus", "value": 0.25}]},
				{"gain": "g3", "cost": "c3", "effects": [{"type": "start_luck", "amount": 2}], "build": []},
			]},
		{"id": "maras_bar_towel", "patron": "mara", "name": "Mara's Bar Towel", "family": "bulwark", "blurb": "b", "icon": "towel",
			"ranks": [
				{"gain": "g1", "cost": "c1", "effects": [{"type": "start_gold", "amount": -20}], "build": [{"type": "build_modifier", "key": "hearth_rest_pct", "value": 0.4}]},
				{"gain": "g2", "cost": "c2", "effects": [{"type": "start_gold", "amount": -20}], "build": [{"type": "build_modifier", "key": "hearth_rest_pct", "value": 0.45}]},
				{"gain": "g3", "cost": "c3", "effects": [{"type": "start_gold", "amount": -15}], "build": [{"type": "build_modifier", "key": "hearth_rest_pct", "value": 0.5}]},
			]},
	]


## Every effect type the fixtures use.
static func effects() -> EffectRegistry:
	var r: EffectRegistry = Fx.effects()
	BuildEffects.register(r)
	BondEffects.register(r)
	return r


## A loaded GameDb: the narrative snapshot, derived flags, bonds balance,
## keepsakes and [param extra] files. Pushes an error on data errors.
static func db(extra: Dictionary = {}, bond_overrides: Dictionary = {}) -> GameDb:
	var f: Dictionary = Fx.files(extra)
	var flags: Dictionary = f["flags.json"]
	for d: Dictionary in DERIVED:
		var def: Dictionary = d.duplicate()
		def["description"] = "derived"
		(flags["flags"] as Array).append(def)
	f["balance/bonds.json"] = DataFactory.balance_file("bonds", bonds_section(bond_overrides))
	if not f.has("keepsakes.json"):
		f["keepsakes.json"] = DataFactory.envelope("keepsakes", keepsakes())
	var d := DataFactory.db(f, effects())
	if d.error_count() > 0:
		push_error("bond fixture data errors:\n" + "\n".join(d.error_lines()))
	return d


## A dialogue/<patron>.json with a step 2 hand-over scene for [param keepsake].
static func handover_speaker(patron: String, keepsake: String) -> Dictionary:
	return Fx.speaker_file(patron, [
		Fx.line("%s_idle" % patron, 1, [], false),
		Fx.line("%s_bond_2" % patron, 5, [Fx.cond("bond.%s" % patron, ">=", 2)], true, {"next": "%s_bond_2_b" % patron}),
		Fx.line("%s_bond_2_b" % patron, 5, [], true, {"chain": true, "effects": [{"type": "give_keepsake", "keepsake": keepsake}]}),
		Fx.line("%s_round_any" % patron, 2, [], false),
		Fx.line("%s_round_close" % patron, 2, [Fx.cond("bond.%s" % patron, ">=", 3)], true),
	])
