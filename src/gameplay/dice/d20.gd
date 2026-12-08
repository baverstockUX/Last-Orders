class_name D20
extends RefCounted
## d20 resolution (d20-resolution.md R1 to R11, F1 to F4). CONTRACT: the
## method signatures are stable; the dice module owner refines internals.
##
## Refinements (dice owner, 2026-12-05):
## - [method configure] takes [code]balance.d20[/code]; numbers come from data.
## - Fumble pity (R5) persists in a run's [member RunData.pity] through
##   [method use_pity_store], so it survives rooms, nodes and save and load.
## - Advantage (R7) accepts a resolved +1, 0, -1 or a list of sources in the
##   attack mods ([code]advantage_sources[/code], see [RollModifiers]).
## - Pity redraws the whole roll (both dice with advantage) until the kept die is not 1.
##
## Usage:
## [codeblock]
## var d20 := D20.new(streams)
## d20.configure(db.balance("d20"))
## d20.use_pity_store(run.pity)
## var r: RollResult = d20.roll_attack(RollModifiers.attack_mods(mods, 1, db.balance("d20")))
## [/codeblock]

signal roll_resolved(result: RollResult)

## Key in the pity store that holds the previous kept attack natural.
const PITY_KEY: String = "attack_last_natural"

var _streams: RngStreams
var _cfg: Dictionary = {}
var _pity: Dictionary = {}
## The dice tray whose front die every attack roll uses (null: roll on the
## swing, the pre-tray rule). See [method use_tray].
var tray: DiceTray = null
# The previous attack natural before the last roll_attack, so a relic
# reroll ([method reroll_attack]) judges pity against the right roll.
var _prev_before_last: int = 0
## Natural of the previous attack roll (R5 fumble pity); saved by the run
## through the pity store when one is bound.
var last_attack_natural: int:
	get:
		return int(_pity.get(PITY_KEY, 0))
	set(value):
		_pity[PITY_KEY] = value


func _init(streams: RngStreams) -> void:
	_streams = streams


## Uses [param d20_balance] (the [code]balance.d20[/code] section) for crit,
## fumble and clamp numbers. Without it the GDD defaults apply.
func configure(d20_balance: Dictionary) -> void:
	_cfg = d20_balance


## Binds the fumble pity memory to [param store] (pass [code]run.pity[/code]);
## the dictionary is written in place, so the run save carries it.
func use_pity_store(store: Dictionary) -> void:
	var previous: int = last_attack_natural
	_pity = store
	if not _pity.has(PITY_KEY):
		_pity[PITY_KEY] = previous


## Binds the dice tray (R14): while it is active, every attack roll's first
## die is the tray's front die. Null unbinds.
func use_tray(p_tray: DiceTray) -> void:
	tray = p_tray


## Attack roll (R4). [param mods]: {"crit_min": 20, "advantage": 0} where
## advantage is +1, 0 or -1, or {"advantage_sources": [{"category": "attack",
## "value": 1, "label": ".."}]}. Never decides hit or miss, only crit or fumble.
## [code]fumble_max[/code] (the Loaded Die: 2) widens the fumble faces;
## [code]no_tray[/code] true rolls fresh dice even with a tray bound.
## With an active [member tray], the first die is its front die (R14) and any
## second die for advantage is drawn when the roll is used.
func roll_attack(mods: Dictionary = {}) -> RollResult:
	var r := RollResult.new()
	r.kind = &"attack"
	var adv: int = int(mods.get("advantage", 0))
	if mods.has("advantage_sources"):
		adv = RollModifiers.resolve_advantage(mods["advantage_sources"], RollModifiers.CAT_ATTACK)
		r.advantage_sources = RollModifiers.source_labels(mods["advantage_sources"], RollModifiers.CAT_ATTACK)
	elif mods.has("sources"):
		r.advantage_sources = mods["sources"]
	r.advantage = clampi(adv, -1, 1)
	var natural_crit: int = int(_cfg.get("crit_natural", 20))
	r.crit_min = clampi(int(mods.get("crit_min", natural_crit)), int(_cfg.get("crit_floor", 17)), natural_crit)
	var fumble_max: int = clampi(int(mods.get("fumble_max", _fumble_face())), _fumble_face(), r.crit_min - 1)
	if tray != null:
		tray.fumble_max = fumble_max
	var use_tray_die: bool = tray != null and not bool(mods.get("no_tray", false)) and tray.is_active()
	if use_tray_die:
		_roll_from_tray(r, r.advantage)
	else:
		_roll_dice(r, &"attack", r.advantage)
	_prev_before_last = last_attack_natural
	if r.natural <= fumble_max and last_attack_natural >= 1 and last_attack_natural <= fumble_max:
		while r.natural <= fumble_max:
			_roll_dice(r, &"attack", r.advantage)
		r.pity_redrawn = true
	last_attack_natural = r.natural
	r.is_crit = r.natural >= r.crit_min
	r.is_fumble = r.natural <= fumble_max
	r.success = not r.is_fumble
	roll_resolved.emit(r)
	return r


## A relic reroll of the attack roll [param first] (Weighted Die: "the
## reroll stands"): fresh dice from the attack stream (never the tray),
## pity judged against the attack before [param first]. The result is
## marked [member RollResult.rerolled].
func reroll_attack(mods: Dictionary, first: RollResult = null) -> RollResult:
	last_attack_natural = _prev_before_last
	var m: Dictionary = mods.duplicate()
	m["no_tray"] = true
	var r: RollResult = roll_attack(m)
	r.rerolled = true
	if first != null and first.from_tray:
		r.tray_natural = first.tray_natural
	return r


## Skill check (R3, F1). Natural 20 always succeeds, natural 1 always fails.
func roll_check(stat: StringName, stat_value: int, dc: int, situational: int = 0, advantage: int = 0) -> RollResult:
	return _roll_vs_dc(&"check", stat, stat_value, dc, situational, advantage)


## Saving throw (R6, F5); same rules as a check, kind &"save".
func roll_save(stat: StringName, stat_value: int, dc: int, situational: int = 0, advantage: int = 0) -> RollResult:
	return _roll_vs_dc(&"save", stat, stat_value, dc, situational, advantage)


## Fortune Roll (R11, F4). Returns a RollResult whose [member RollResult.total]
## is the table row 1 to 20. [param pity_bonus] is 0 or 5, [param fortune_bonus] 0 to 2.
func roll_fortune(pity_bonus: int, fortune_bonus: int) -> RollResult:
	var r := RollResult.new()
	r.kind = &"fortune"
	_roll_dice(r, &"fortune", 0)
	var natural_crit: int = int(_cfg.get("crit_natural", 20))
	if r.natural == natural_crit:
		r.modifier = 0
	else:
		var row: int = clampi(r.natural + pity_bonus + fortune_bonus, 1, int(_cfg.get("fortune_max_row", 19)))
		r.modifier = row - r.natural
	if pity_bonus > 0:
		r.modifier_parts.append({"label": "Pity", "value": pity_bonus})
	if fortune_bonus > 0:
		r.modifier_parts.append({"label": "Ysolde's Blessing", "value": fortune_bonus})
	r.is_crit = r.natural == natural_crit
	r.is_fumble = r.total() == 1
	r.success = r.total() > int(_cfg.get("fortune_bad_max_row", 7))
	roll_resolved.emit(r)
	return r


## F2: chance that d20 + [param modifier] meets [param dc], natural 20 and 1 rules applied.
static func chance(modifier: int, dc: int, advantage: int = 0) -> float:
	var need: int = clampi(dc - modifier, 2, 20)
	var p: float = float(21 - need) / 20.0
	if advantage > 0:
		p = 1.0 - (1.0 - p) * (1.0 - p)
	elif advantage < 0:
		p = p * p
	return clampf(p, 0.05, 0.95)


## F5: the saving throw DC for a hazard of base [param base_dc] in [param act].
func save_dc(base_dc: int, act: int) -> int:
	var per_act: int = int(_cfg.get("save_dc_per_act", 2))
	return mini(int(_cfg.get("save_dc_max", 20)), base_dc + per_act * (maxi(1, act) - 1))


func _fumble_face() -> int:
	return int(_cfg.get("fumble_natural", 1))


func _roll_vs_dc(kind: StringName, stat: StringName, stat_value: int, dc: int, situational: int, advantage: int) -> RollResult:
	var r := RollResult.new()
	r.kind = kind
	r.stat = stat
	r.dc = dc
	r.advantage = clampi(advantage, -1, 1)
	var cap: int = int(_cfg.get("situational_cap", 5))
	var sit: int = clampi(situational, -cap, cap)
	var stat_mod: int = clampi(stat_value, int(_cfg.get("stat_min", -1)), int(_cfg.get("stat_max", 5)))
	r.modifier = stat_mod + sit
	if stat != &"":
		r.modifier_parts.append({"label": String(stat).capitalize(), "value": stat_mod})
	if sit != 0:
		r.modifier_parts.append({"label": "Situation", "value": sit})
	r.chance = chance(r.modifier, dc, r.advantage)
	_roll_dice(r, &"checks", r.advantage)
	r.is_crit = r.natural == int(_cfg.get("crit_natural", 20))
	r.is_fumble = r.natural == _fumble_face()
	r.success = r.is_crit or (not r.is_fumble and r.total() >= dc)
	roll_resolved.emit(r)
	return r


# R14: the tray's front die is the first die; a second die (advantage or
# disadvantage) comes from the stream now.
func _roll_from_tray(r: RollResult, advantage: int) -> void:
	var a: int = tray.take()
	r.from_tray = true
	r.tray_natural = a
	var dice: Array[int] = [a]
	r.natural = a
	if advantage != 0:
		var b: int = _streams.range_int(&"attack", 1, 20)
		dice.append(b)
		r.natural = maxi(a, b) if advantage > 0 else mini(a, b)
	r.dice = dice


func _roll_dice(r: RollResult, stream: StringName, advantage: int) -> void:
	var a: int = _streams.range_int(stream, 1, 20)
	var dice: Array[int] = [a]
	r.natural = a
	if advantage != 0:
		var b: int = _streams.range_int(stream, 1, 20)
		dice.append(b)
		r.natural = maxi(a, b) if advantage > 0 else mini(a, b)
	if r.dice.is_empty():
		r.dice = dice
	else:
		r.dice.append_array(dice)
