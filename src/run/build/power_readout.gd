class_name PowerReadout
extends RefCounted
## How much stronger the night made you (design/gdd/build-progression.md A5).
## Counts the player's own hits on ordinary (normal tier) enemies and the
## kills among them, per act, in [code]run_flags.power[/code]; the night-ends
## page shows the average hits to fell one in the first and last acts that
## have enough kills ("Act I 3.8, Act III 1.6"). A single blow that fells an
## enemy from full health also shows "OVERKILL" in Candle over it.
##
## The rules are pure static functions over a dictionary (unit tested); the
## player calls [method on_player_hit] once per landed hit.
## [codeblock]
## PowerReadout.record(run.run_flags, 2, true)      # a hit in Act 2 that killed
## var acts: Dictionary = PowerReadout.hits_per_kill(run.run_flags)   # {1: 3.8, 2: 2.4}
## [/codeblock]

## The run_flags key.
const KEY: String = "power"
## Result key on the night's result.
const RESULT_KEY: String = "power"
## Kills an act needs before its average counts.
const MIN_KILLS: int = 5
## The word over a one-blow kill.
const OVERKILL_WORD: String = "OVERKILL"


## Records one hit on an ordinary enemy in [param act] into [param flags];
## [param killed] when the hit felled it.
static func record(flags: Dictionary, act: int, killed: bool) -> void:
	if not (flags.get(KEY) is Dictionary):
		flags[KEY] = {}
	var all: Dictionary = flags[KEY]
	var k: String = str(act)
	if not (all.get(k) is Dictionary):
		all[k] = {"hits": 0, "kills": 0}
	var row: Dictionary = all[k]
	row["hits"] = int(row.get("hits", 0)) + 1
	if killed:
		row["kills"] = int(row.get("kills", 0)) + 1


## Act number to average hits per kill, for every act with at least
## [constant MIN_KILLS] kills.
static func hits_per_kill(flags: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var all: Variant = flags.get(KEY, {})
	if not (all is Dictionary):
		return out
	for k: Variant in all:
		var row: Variant = all[k]
		if not (row is Dictionary):
			continue
		var kills: int = int(row.get("kills", 0))
		if kills >= MIN_KILLS:
			out[int(str(k))] = float(row.get("hits", 0)) / float(kills)
	return out


## The snapshot stamped on the night's result: {act: hits per kill}, with
## string keys so it survives JSON.
static func snapshot(flags: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var hpk: Dictionary = hits_per_kill(flags)
	for a: Variant in hpk:
		out[str(a)] = snappedf(float(hpk[a]), 0.1)
	return out


## True when a hit of [param damage] felled an enemy of [param max_hp] that
## was at full health: one blow did it all.
static func is_overkill(damage: int, hp_before: int, max_hp: int) -> bool:
	return max_hp > 0 and hp_before >= max_hp and damage >= max_hp


## The page's line text from a [method snapshot] ("" with fewer than two
## acts): the first and last acts with a reading. [param fmt] has {first},
## {first_n}, {last}, {last_n}; [param numerals] maps act numbers to text.
static func line_value(snap: Dictionary, fmt: String, numerals: Callable) -> String:
	var acts: Array[int] = []
	for k: Variant in snap:
		acts.append(int(str(k)))
	if acts.size() < 2:
		return ""
	acts.sort()
	var a: int = acts.front()
	var b: int = acts.back()
	return fmt.format({"first": numerals.call(a), "first_n": "%.1f" % float(snap[str(a)]),
		"last": numerals.call(b), "last_n": "%.1f" % float(snap[str(b)])})


## The night-ends page line ([ResultsExtras] hook): "Hits to fell" with the
## first and last act readings, gold when the last is lower.
static func results_lines(result: Dictionary, db: GameDb, _profile: ProfileData) -> Array:
	var snap: Variant = result.get(RESULT_KEY, {})
	if not (snap is Dictionary) or db == null:
		return []
	var words: Variant = db.balance_value(BuildIdentity.SECTION, "power_readout", {})
	var w: Dictionary = words if words is Dictionary else {}
	var value: String = line_value(snap, str(w.get("value", "Act {first} {first_n}, Act {last} {last_n}")), MapView._roman)
	if value == "":
		return []
	var keys: Array = (snap as Dictionary).keys()
	keys.sort_custom(func(x: Variant, y: Variant) -> bool: return int(str(x)) < int(str(y)))
	var better: bool = float(snap[keys.back()]) < float(snap[keys.front()])
	return [ResultsExtras.line(str(w.get("label", "Hits to fell")), value, "", ResultsExtras.TONE_GOLD if better else ResultsExtras.TONE_PLAIN)]


## Called by the player for each landed hit: records hits on ordinary
## enemies (not bursts, arcs or other build splash) and shows OVERKILL over
## a one-blow kill. [param target] is the hurtbox struck.
static func on_player_hit(player: Node2D, target: Node, info: HitInfo) -> void:
	if player == null or target == null or info == null:
		return
	var body: Node = target.owner if target.owner != null else target.get_parent()
	if body == null or not is_instance_valid(body):
		return
	var def: Variant = body.get(&"def")
	var health: Variant = body.get(&"health")
	if not (health is Health):
		return
	var h: Health = health
	var killed: bool = h.is_dead()
	if killed and is_overkill(info.damage, h.hp + info.damage, h.max_hp):
		var fx: Variant = player.get(&"fx")
		if fx != null:
			var tall: float = (def as EnemyDef).body_size.y if def is EnemyDef else 44.0
			fx.call(&"shout", (body as Node2D).global_position + Vector2(0, -tall + 2.0), OVERKILL_WORD, CombatPalette.CANDLE, 8.0, 0.7)
	if def is EnemyDef and String((def as EnemyDef).tier) == "normal":
		var run: RunData = RunState.data if RunState != null else null
		if run != null:
			record(run.run_flags, run.act, killed)
