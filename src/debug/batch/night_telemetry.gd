class_name NightTelemetry
extends RefCounted
## Builds the one-line JSON record the batch bot writes per night (debug only;
## design/gdd/scorecard/proof-kit.md, record shape in tools/batch/README.md).
##
## The bot feeds it what it saw (room entries, damage taken with its source,
## rolls, gold and Luck changes, act ends) and [method finish] returns the
## record. No engine state is read here, so every rule is unit-testable.
## [codeblock]
## var t := NightTelemetry.new()
## t.begin(42, "average", "mixed", "", 0.0)
## t.enter_room(1, 1, "fight", "cellar_a", 3.0, 80)
## t.on_damage("cellar_grunt", "club_lunge", 15)
## t.leave_room(20.0, 65)
## var rec: Dictionary = t.finish("death", 1, 1, {}, 21.0)
## [/codeblock]

const SCHEMA: int = 1

var _rec: Dictionary = {}
var _room: Dictionary = {}
var _swings_seen: Dictionary = {}
var _last_hit: Dictionary = {}


## Starts a night. [param route] is the route policy name.
func begin(seed: int, policy: String, route: String, class_id: String, t: float) -> void:
	_rec = {
		"schema": SCHEMA, "seed": seed, "policy": policy, "route_policy": route, "class": class_id,
		"outcome": "", "act": 1, "row": 0, "seconds": 0.0, "started_at": t,
		"rooms": [], "nodes": [], "route_counts": {"safe": 0, "greedy": 0},
		"dmg_by_enemy": {}, "dmg_by_attack": {}, "dmg_by_tell": {}, "dmg_by_attack_tell": {}, "hp_lost": 0, "healed": 0,
		"killer": "", "killing_attack": "",
		"relics_by_act": {}, "relic_ids": [], "perk_ids": [],
		"gold_earned": 0, "gold_spent": 0, "luck_spent": 0,
		"elites_fought": 0, "elites_beaten": 0,
		"swings": 0, "crits": 0, "fumbles": 0, "checks": 0, "check_crits": 0, "check_fumbles": 0,
		"stakes": {}, "assist": {}, "stuck": "", "choices": [],
	}
	_room = {}
	_swings_seen = {}
	_last_hit = {}


## The record built so far (a live reference).
func record() -> Dictionary:
	return _rec


## A map node was chosen. [param route_tag] is safe or greedy.
func on_node(act: int, row: int, node_type: String, route_tag: String) -> void:
	(_rec["nodes"] as Array).append({"act": act, "row": row, "type": node_type, "route": route_tag})
	var rc: Dictionary = _rec["route_counts"]
	rc[route_tag] = int(rc.get(route_tag, 0)) + 1
	if node_type == "elite":
		_rec["elites_fought"] = int(_rec["elites_fought"]) + 1
	_rec["act"] = act
	_rec["row"] = row


## A combat room began at night time [param t] with [param hp].
func enter_room(act: int, row: int, kind: String, room_id: String, t: float, hp: int) -> void:
	if not _room.is_empty():
		leave_room(t, hp)
	_room = {"act": act, "row": row, "kind": kind, "room_id": room_id, "t0": t, "hp_in": hp,
		"hp_lost": 0, "seconds": 0.0, "hits": 0, "dmg_by_enemy": {}, "cleared": false}
	_rec["act"] = act
	_rec["row"] = row


## The current room ended at [param t]. [param cleared] is false when the
## player died there.
func leave_room(t: float, hp: int, cleared: bool = true) -> void:
	if _room.is_empty():
		return
	_room["seconds"] = snappedf(t - float(_room["t0"]), 0.01)
	_room["hp_out"] = hp
	_room["cleared"] = cleared
	if cleared and str(_room["kind"]) == "elite":
		_rec["elites_beaten"] = int(_rec["elites_beaten"]) + 1
	_room.erase("t0")
	(_rec["rooms"] as Array).append(_room)
	_room = {}


## True while a combat room is open.
func in_room() -> bool:
	return not _room.is_empty()


## The player lost [param amount] HP to [param enemy_id] using
## [param attack_id] ("environment" when nothing is known). [param tell] says
## what the bot saw before the hit: [code]read[/code] (tell seen, evasion
## tried), [code]missed[/code] (tell on screen, not read this time),
## [code]offscreen[/code] (tell shown out of view), [code]no_tell[/code]
## (no windup seen: contact, or a source with no tell), [code]hazard[/code].
func on_damage(enemy_id: String, attack_id: String, amount: int, tell: String = "") -> void:
	if amount <= 0:
		return
	var who: String = enemy_id if enemy_id != "" else "environment"
	var what: String = "%s:%s" % [who, attack_id if attack_id != "" else "?"]
	_bump(_rec["dmg_by_enemy"], who, amount)
	_bump(_rec["dmg_by_attack"], what, amount)
	if tell != "":
		_bump(_rec["dmg_by_tell"], tell, amount)
		_bump(_rec["dmg_by_attack_tell"], what + "|" + tell, amount)
	_rec["hp_lost"] = int(_rec["hp_lost"]) + amount
	_last_hit = {"enemy": who, "attack": what}
	if not _room.is_empty():
		_room["hp_lost"] = int(_room["hp_lost"]) + amount
		_room["hits"] = int(_room["hits"]) + 1
		_bump(_room["dmg_by_enemy"], who, amount)


## The player regained [param amount] HP.
func on_heal(amount: int) -> void:
	if amount > 0:
		_rec["healed"] = int(_rec["healed"]) + amount


## A landed player swing. Several hits of one swing count once.
func on_swing(swing_id: int, is_crit: bool, is_fumble: bool) -> void:
	if _swings_seen.has(swing_id):
		return
	_swings_seen[swing_id] = true
	_rec["swings"] = int(_rec["swings"]) + 1
	if is_crit:
		_rec["crits"] = int(_rec["crits"]) + 1
	if is_fumble:
		_rec["fumbles"] = int(_rec["fumbles"]) + 1


## A non-attack d20 roll (check, save, fortune) was shown.
func on_check(is_crit: bool, is_fumble: bool) -> void:
	_rec["checks"] = int(_rec["checks"]) + 1
	if is_crit:
		_rec["check_crits"] = int(_rec["check_crits"]) + 1
	if is_fumble:
		_rec["check_fumbles"] = int(_rec["check_fumbles"]) + 1


## Gold went from [param before] to [param after].
func on_gold(before: int, after: int) -> void:
	if after > before:
		_rec["gold_earned"] = int(_rec["gold_earned"]) + after - before
	elif after < before:
		_rec["gold_spent"] = int(_rec["gold_spent"]) + before - after


## Luck went from [param before] to [param after] (only drops count).
func on_luck(before: int, after: int) -> void:
	if after < before:
		_rec["luck_spent"] = int(_rec["luck_spent"]) + before - after


## Relics held when [param act] ended (or the night ended inside it).
func on_act_end(act: int, relic_ids: Array) -> void:
	var ids: Array = relic_ids.duplicate()
	(_rec["relics_by_act"] as Dictionary)[str(act)] = {"count": ids.size(), "ids": ids}


## A choice the bot made on a generic panel, for the log.
func on_choice(where: String, label: String) -> void:
	var c: Array = _rec["choices"]
	if c.size() < 60:
		c.append("%s: %s" % [where, label])


## Optional systems other lanes may add (stakes board, assist): stored as is.
func set_extra(key: String, value: Variant) -> void:
	if _rec.has(key) and _rec[key] is Dictionary and value is Dictionary:
		(_rec[key] as Dictionary).merge(value, true)
	else:
		_rec[key] = value


## Marks the night as aborted by the watchdog at [param where].
func mark_stuck(where: String) -> void:
	_rec["stuck"] = where


## Closes the night and returns the record. [param result] is
## [code]RunData.last_result[/code] (may be empty); it fills relics, perks,
## the killer and gold earned when present.
func finish(outcome: String, act: int, row: int, result: Dictionary, t: float, hp: int = 0) -> Dictionary:
	if not _room.is_empty():
		leave_room(t, hp, outcome != "death")
	_rec["outcome"] = outcome
	_rec["act"] = int(result.get("act", act))
	_rec["row"] = int(result.get("row", row))
	_rec["seconds"] = snappedf(t - float(_rec["started_at"]), 0.01)
	_rec.erase("started_at")
	if result.get("relic_ids") is Array:
		_rec["relic_ids"] = (result["relic_ids"] as Array).duplicate()
	if result.get("perk_ids") is Array:
		_rec["perk_ids"] = (result["perk_ids"] as Array).duplicate()
	if not (_rec["relics_by_act"] as Dictionary).has(str(_rec["act"])):
		on_act_end(int(_rec["act"]), _rec["relic_ids"])
	if result.has("gold_earned"):
		_rec["gold_earned_game"] = int(result["gold_earned"])
	if outcome == "death":
		var killed_by: String = str(result.get("killed_by", ""))
		_rec["killer"] = killed_by if killed_by != "" else str(_last_hit.get("enemy", ""))
		_rec["killing_attack"] = str(_last_hit.get("attack", ""))
		if _rec["killer"] == "":
			_rec["killer"] = "unknown"
	return _rec


static func _bump(d: Dictionary, key: String, amount: int) -> void:
	d[key] = int(d.get(key, 0)) + amount
