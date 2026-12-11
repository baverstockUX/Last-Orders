class_name RelicHooks
extends RefCounted
## Dispatches [code]build_hook[/code] effects of owned relics and perks
## (weapons-and-relics.md relic table, progression.md R7). This is the body of
## [method RunFlow.notify].
##
## [method dispatch] returns the adjustments the caller applies:
## [codeblock]
## {"heal": 3}                     # heal the player by 3 (caller applies to the live Health)
## {"reroll": true}                # reroll this attack d20 (Weighted Die)
## {"natural": 10}                 # treat this natural 1 as a 10 (Ysolde's Shaved Die)
## {"survive": true, "set_hp": 1, "heal": 42, "invuln_s": 1.0}   # cancel a lethal hit
## {"burst_damage": 30, "burst_radius": 96.0}                     # Snake Eyes Charm
## {"burn": {"dps": 3, "duration_s": 3.0}}                         # Ember Vow
## {"luck": 1, "gold": 0, "luck_lost": 0}                          # already applied to RunData
## {"mana": 15, "hp_cost": 3, "damage_pct": 0.2}                   # build actions (BuildRuntime applies)
## {"force_crit": true, "no_fumble": true}                         # this attack roll (BuildRuntime)
## {"fumble_as_crit": true}                                        # a fumble on this roll becomes a crit (Fumbler 5)
## {"arc": {"damage": 12, "radius": 120.0, "from": target}}        # a crit leaps to the next foe (Gambler 5)
## {"prevent_death": true}                                          # set with "survive" (the player's name)
## {"triggered": ["relic:weighted_die"]}                           # for VFX and toasts
## [/codeblock]
## Luck and gold are run resources, so they are written to [RunData] here
## and reported for display; heals are instructions because combat owns the
## live HP. Context keys: [code]natural[/code] (int), [code]node_type[/code],
## [code]lethal[/code] (bool, on [code]on_damaged[/code]), [code]max_hp[/code],
## [code]only[/code] ("relic:<id>" or "perk:<id>" restricts the dispatch),
## [code]move_id[/code] (filter [code]moves[/code]: "heavy", "light" matches
## light_1..n), [code]crit[/code] (filter [code]if_crit[/code]),
## [code]damage[/code] (shrug). Build family set bonuses fire as owners
## "set:<family>:<tier>" ([BuildIdentity]).
##
## Hook state lives in the owner's state: the relic's [code]state[/code] or
## [code]run_flags.perk_state[perk_id][/code], one sub-dictionary per hook
## ([code]group[/code] or "h<index>") with room, act and run use counts.

## Every hook event data may name.
const EVENTS: PackedStringArray = [
	"on_pickup", "on_act_started", "on_node_entered", "on_room_entered", "on_room_cleared",
	"on_attack_roll", "on_check_roll", "on_save_roll", "on_hit", "on_crit", "on_fumble", "on_kill",
	"on_damaged", "on_lethal", "on_cast",
]
## The effect type this dispatcher reads.
const EFFECT_TYPE: String = "build_hook"

## A hook of [param source] ("relic:<id>" or "perk:<id>") fired.
signal hook_fired(source: String, action: String)

var _run: RunData
var _db: GameDb


## [param run] is modified in place (luck, gold, hook state).
func _init(run: RunData, db: GameDb) -> void:
	_run = run
	_db = db


## Fires every matching hook for [param event] and returns the adjustments.
## An [code]on_damaged[/code] context with [code]lethal: true[/code] also fires
## [code]on_lethal[/code] hooks; at most one survive applies per call.
func dispatch(event: StringName, ctx: Dictionary = {}) -> Dictionary:
	var result: Dictionary = {}
	var events: Array[String] = [String(event)]
	if event == &"on_damaged" and bool(ctx.get("lethal", false)):
		events.append("on_lethal")
	var only: String = str(ctx.get("only", ""))
	for owner: Dictionary in _owners():
		if only != "" and owner["source"] != only:
			continue
		var effects: Array = owner["effects"]
		for i: int in effects.size():
			var hook: Variant = effects[i]
			if not (hook is Dictionary) or str(hook.get("type", "")) != EFFECT_TYPE:
				continue
			if not events.has(str(hook.get("on", ""))):
				continue
			_try_fire(owner, hook, i, ctx, result)
	return result


## Resets per-room counters (call on entering a combat room).
func reset_room() -> void:
	_reset(["room", "room_amount", "room_stack"])


## Resets per-act counters (call at the start of each act).
func reset_act() -> void:
	_reset(["room", "room_amount", "room_stack", "act"])


func _reset(keys: Array[String]) -> void:
	for owner: Dictionary in _owners():
		var st: Dictionary = owner["state"]
		for hk: Variant in st.keys():
			if st[hk] is Dictionary:
				for k: String in keys:
					(st[hk] as Dictionary).erase(k)


func _owners() -> Array[Dictionary]:
	# Perks first, so a renewable Last Stand spends before a once-per-run relic.
	var out: Array[Dictionary] = []
	var counts: Dictionary = ModifierStack.perk_counts(_run)
	if not _run.run_flags.has("perk_state") or not (_run.run_flags["perk_state"] is Dictionary):
		_run.run_flags["perk_state"] = {}
	var perk_state: Dictionary = _run.run_flags["perk_state"]
	for id: String in counts:
		if not perk_state.has(id) or not (perk_state[id] is Dictionary):
			perk_state[id] = {}
		out.append({"source": "perk:" + id, "kind": "perk", "id": id, "stacks": int(counts[id]),
			"effects": _db.perk(id).get("effects", []), "state": perk_state[id]})
	for r: Dictionary in _run.relics:
		if not r.has("state") or not (r["state"] is Dictionary):
			r["state"] = {}
		var st: Dictionary = r["state"]
		if st.get("inert", false):
			continue
		var id: String = str(r["id"])
		out.append({"source": "relic:" + id, "kind": "relic", "id": id, "stacks": 1,
			"effects": _db.relic(id).get("effects", []), "state": st})
	for set_owner: Dictionary in BuildIdentity.active_sets(_run, _db):
		var src: String = str(set_owner["source"])
		out.append({"source": src, "kind": "set", "id": src, "stacks": 1,
			"effects": set_owner["effects"], "state": BuildIdentity.state_for(_run, src)})
	# The carried keepsake fires like a relic ("keepsake:<id>").
	var keepsake: Dictionary = Keepsakes.hook_owner(_run, _db)
	if not keepsake.is_empty():
		out.append(keepsake)
	return out


func _try_fire(owner: Dictionary, hook: Dictionary, index: int, ctx: Dictionary, result: Dictionary) -> void:
	var action: String = str(hook.get("action", ""))
	# Filters.
	if hook.has("node_types") and not (hook["node_types"] as Array).has(str(ctx.get("node_type", ctx.get("kind", "")))):
		return
	if hook.has("natural") and int(ctx.get("natural", -1)) != int(hook["natural"]):
		return
	if hook.has("if_luck_at_most") and _run.luck > int(hook["if_luck_at_most"]):
		return
	if action == "survive" and result.get("survive", false):
		return
	if hook.has("moves") and not _move_matches(hook["moves"] as Array, str(ctx.get("move_id", ""))):
		return
	if bool(hook.get("if_crit", false)) and not bool(ctx.get("crit", false)):
		return
	if action == "survive" and int(hook.get("gold_cost", 0)) > _run.gold:
		return
	var owner_state: Dictionary = owner["state"]
	var key: String = str(hook.get("group", "h%d" % index))
	if not owner_state.has(key) or not (owner_state[key] is Dictionary):
		owner_state[key] = {}
	var st: Dictionary = owner_state[key]
	var limit: String = str(hook.get("limit", "none"))
	if limit != "none" and int(st.get(limit, 0)) >= 1:
		return
	var luck_max: int = _db.balance_int("progression", "luck_max", 3)
	if hook.has("every"):
		var every: int = int(hook["every"])
		var count: int = int(st.get("count", 0)) + 1
		if action == "luck" and _run.luck >= luck_max:
			# Rattling Cup at full Luck: the counter stops one short and waits.
			st["count"] = mini(count, every - 1)
			return
		if count < every:
			st["count"] = count
			return
		st["count"] = 0
	var stacks: int = int(owner["stacks"])
	var amount: float = float(hook.get("amount", 0.0))
	var max_hp: int = int(ctx.get("max_hp", _run.max_hp))
	match action:
		"heal":
			var heal: int = roundi(amount * stacks)
			if hook.has("cap"):
				var left: int = maxi(0, int(hook["cap"]) - int(st.get("room_amount", 0)))
				heal = mini(heal, left)
				if heal <= 0:
					return
				st["room_amount"] = int(st.get("room_amount", 0)) + heal
			result["heal"] = int(result.get("heal", 0)) + heal
		"heal_pct":
			result["heal"] = int(result.get("heal", 0)) + roundi(amount * max_hp) * stacks
		"luck":
			_gain_luck(roundi(amount * stacks), luck_max, result)
		"luck_refill":
			_gain_luck(luck_max - _run.luck, luck_max, result)
		"gold":
			var g: int = maxi(roundi(amount * stacks), -_run.gold)
			if g == 0:
				return
			_run.gold += g
			result["gold"] = int(result.get("gold", 0)) + g
		"reroll":
			result["reroll"] = true
		"survive":
			result["survive"] = true
			result["prevent_death"] = true
			var cost: int = int(hook.get("gold_cost", 0))
			if cost > 0:
				_run.gold -= cost
				result["gold"] = int(result.get("gold", 0)) - cost
			result["set_hp"] = maxi(1, roundi(amount))
			result["heal"] = int(result.get("heal", 0)) + roundi(float(hook.get("heal_pct", 0.0)) * max_hp)
			result["invuln_s"] = maxf(float(result.get("invuln_s", 0.0)), float(hook.get("invuln_s", 0.0)))
		"burst":
			result["burst_damage"] = int(result.get("burst_damage", 0)) + roundi(amount + float(hook.get("per_level", 0.0)) * _run.level)
			result["burst_radius"] = maxf(float(result.get("burst_radius", 0.0)), float(hook.get("radius", 0.0)))
		"burn":
			result["burn"] = {"dps": amount, "duration_s": float(hook.get("duration_s", 0.0))}
		"natural_as":
			result["natural"] = roundi(amount)
		"mana":
			result["mana"] = int(result.get("mana", 0)) + roundi(amount * stacks)
		"hp_cost":
			result["hp_cost"] = int(result.get("hp_cost", 0)) + roundi(amount * stacks)
		"no_fumble":
			result["no_fumble"] = true
		"force_crit":
			if bool(hook.get("needs_charge", false)):
				if int(st.get("charges", 0)) <= 0:
					return
				st["charges"] = 0
			result["force_crit"] = true
		"charge":
			var cap_n: int = maxi(1, int(hook.get("cap", 1)))
			var had: int = int(st.get("charges", 0))
			if had >= cap_n:
				return
			st["charges"] = had + 1
		"damage_pct":
			var pct: float = amount * stacks
			if bool(hook.get("per_stack", false)):
				var stacks_n: int = int(st.get("room_stack", 0))
				if stacks_n <= 0:
					return
				pct *= stacks_n
			if bool(hook.get("per_charge", false)):
				var charges: int = int(st.get("charges", 0))
				if charges <= 0:
					return
				pct *= charges
				st["charges"] = 0
			result["damage_pct"] = float(result.get("damage_pct", 0.0)) + pct
		"stack":
			var cap_s: int = maxi(1, int(hook.get("cap", 1)))
			var had_s: int = int(st.get("room_stack", 0))
			if had_s >= cap_s:
				return
			st["room_stack"] = had_s + 1
		"gold_damage":
			var steps: int = floori(float(_run.gold) / 100.0)
			var gpct: float = amount * float(steps)
			if hook.has("cap"):
				gpct = minf(gpct, float(hook["cap"]))
			if gpct <= 0.0:
				return
			result["damage_pct"] = float(result.get("damage_pct", 0.0)) + gpct
		"fumble_as_crit":
			result["fumble_as_crit"] = true
		"arc":
			var hit_dmg: int = int(ctx.get("damage", 0))
			var arc_dmg: int = roundi(float(hit_dmg) * amount)
			if arc_dmg <= 0:
				return
			result["arc"] = {"damage": arc_dmg, "radius": float(hook.get("radius", 0.0)), "from": ctx.get("target")}
		"interest":
			var paid: int = floori(float(_run.gold) * amount)
			if hook.has("cap"):
				paid = mini(paid, int(hook["cap"]))
			if paid <= 0:
				return
			_run.gold += paid
			result["gold"] = int(result.get("gold", 0)) + paid
		"shrug":
			var dmg: int = int(ctx.get("damage", 0))
			if dmg <= 0:
				return
			if bool(ctx.get("lethal", false)):
				# A lethal hit shrugged off leaves the player standing on 1 HP.
				result["prevent_death"] = true
			else:
				result["heal"] = int(result.get("heal", 0)) + dmg
			result["shrugged"] = true
		_:
			return
	for scope: String in ["room", "act", "run"]:
		st[scope] = int(st.get(scope, 0)) + 1
	if bool(hook.get("inert_after", false)) and owner["kind"] == "relic":
		owner_state["inert"] = true
	if not result.has("triggered"):
		result["triggered"] = []
	(result["triggered"] as Array).append(owner["source"])
	hook_fired.emit(owner["source"], action)


## True when [param move_id] is one of [param moves] or begins with one of
## them followed by "_" ("light" matches "light_3").
static func _move_matches(moves: Array, move_id: String) -> bool:
	if move_id == "":
		return false
	for m: Variant in moves:
		var name: String = str(m)
		if move_id == name or move_id.begins_with(name + "_"):
			return true
	return false


func _gain_luck(amount: int, luck_max: int, result: Dictionary) -> void:
	var gain: int = clampi(amount, 0, maxi(0, luck_max - _run.luck))
	_run.luck += gain
	result["luck"] = int(result.get("luck", 0)) + gain
	if amount > gain:
		result["luck_lost"] = int(result.get("luck_lost", 0)) + amount - gain
