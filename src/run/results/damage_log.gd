class_name DamageLog
extends RefCounted
## The hits the player took this night, kept on the run for the death recap
## (design/gdd/scorecard/recap-restart.md, "Damage log"). A ring buffer of
## the last [code]balance.recap.log.max_hits[/code] hits in
## [code]run.run_stats.recap_hits[/code], and the night's damage per source
## in [code]run.run_stats.recap_by_source[/code]. Both live in run_stats, so
## they are saved with the run (a resumed night keeps its log) and an old
## save without them reads as an empty log.
##
## One hit (short keys: the log is saved on every run save):
## [codeblock]
## {"src": "cellar_archer", "kind": "enemy", "tier": "normal", "atk": "arrow",
##  "akind": "projectile", "via": "projectile", "dmg": 10, "hp": 14, "hp_after": 4,
##  "max_hp": 110, "tell": 0.75, "st": ["swing"], "on": false, "t": 12.4,
##  "node": "a2r4n1", "act": 2, "row": 4}
## [/codeblock]
## [code]kind[/code] is "enemy", "hazard" or "unknown"; [code]via[/code] is
## "body", "projectile", "patch" or ""; [code]st[/code] lists the player's
## states at the hit ([constant STATES]); [code]tell[/code] is the wind-up
## the attack played (0 when unknown); [code]t[/code] the seconds since the
## room began (-1 when unknown).
## [codeblock]
## DamageLog.push(run, DamageLog.make({"src": "cellar_grunt", "dmg": 15, "hp": 40}), 8)
## var last: Array[Dictionary] = DamageLog.hits(run)
## [/codeblock]

## run_stats keys.
const KEY_HITS: String = "recap_hits"
const KEY_TOTALS: String = "recap_by_source"
const KEY_COUNTS: String = "recap_hits_by_source"
## node_state key: when the room began (Time.get_ticks_msec, memory clock).
const KEY_ROOM_MS: String = "recap_room_ms"
## Player states a hit can carry.
const STATES: PackedStringArray = ["swing", "cast", "roll", "air", "stagger"]
## Source kinds.
const KIND_ENEMY: String = "enemy"
const KIND_HAZARD: String = "hazard"
const KIND_UNKNOWN: String = "unknown"
## Default ring size when the balance key is missing.
const DEFAULT_MAX_HITS: int = 8


## The ring size from [code]balance.recap.log.max_hits[/code] (the default
## when [param db] has no recap section, as in module test fixtures).
static func max_hits(db: GameDb) -> int:
	if db == null or not db.balance_sections().has("recap"):
		return DEFAULT_MAX_HITS
	return maxi(1, db.balance_int("recap", "log.max_hits", DEFAULT_MAX_HITS))


## A well formed hit from [param fields] (any missing key takes its default).
static func make(fields: Dictionary) -> Dictionary:
	var hp: int = maxi(0, int(fields.get("hp", 0)))
	var dmg: int = maxi(0, int(fields.get("dmg", 0)))
	var states: Array = []
	if fields.get("st") is Array or fields.get("st") is PackedStringArray:
		for s: Variant in fields["st"]:
			if STATES.has(str(s)) and not states.has(str(s)):
				states.append(str(s))
	var kind: String = str(fields.get("kind", KIND_ENEMY if str(fields.get("src", "")) != "" else KIND_UNKNOWN))
	if not [KIND_ENEMY, KIND_HAZARD, KIND_UNKNOWN].has(kind):
		kind = KIND_UNKNOWN
	return {
		"src": str(fields.get("src", "")), "kind": kind, "tier": str(fields.get("tier", "")),
		"atk": str(fields.get("atk", "")), "akind": str(fields.get("akind", "")), "via": str(fields.get("via", "")),
		"dmg": dmg, "hp": hp, "hp_after": int(fields.get("hp_after", maxi(0, hp - dmg))),
		"max_hp": maxi(0, int(fields.get("max_hp", 0))),
		"tell": snappedf(maxf(0.0, float(fields.get("tell", 0.0))), 0.01), "st": states,
		"on": bool(fields.get("on", true)), "t": snappedf(float(fields.get("t", -1.0)), 0.1),
		"node": str(fields.get("node", "")), "act": int(fields.get("act", 0)), "row": int(fields.get("row", 0)),
	}


## Adds [param hit] (from [method make]) to [param run]'s log, keeping the
## last [param cap], and adds its damage to its source's total. Does
## nothing without a run or for a hit of no damage.
static func push(run: RunData, hit: Dictionary, cap: int = DEFAULT_MAX_HITS) -> void:
	if run == null or int(hit.get("dmg", 0)) <= 0:
		return
	var ring: Array = run.run_stats.get(KEY_HITS, []) if run.run_stats.get(KEY_HITS) is Array else []
	ring.append(hit)
	while ring.size() > maxi(1, cap):
		ring.pop_front()
	run.run_stats[KEY_HITS] = ring
	var key: String = source_key(hit)
	var sums: Dictionary = run.run_stats.get(KEY_TOTALS, {}) if run.run_stats.get(KEY_TOTALS) is Dictionary else {}
	sums[key] = int(sums.get(key, 0)) + int(hit["dmg"])
	run.run_stats[KEY_TOTALS] = sums
	var tally: Dictionary = run.run_stats.get(KEY_COUNTS, {}) if run.run_stats.get(KEY_COUNTS) is Dictionary else {}
	tally[key] = int(tally.get(key, 0)) + 1
	run.run_stats[KEY_COUNTS] = tally


## The logged hits of [param run], oldest first (empty for an old save).
static func hits(run: RunData) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if run == null or not (run.run_stats.get(KEY_HITS) is Array):
		return out
	for h: Variant in run.run_stats[KEY_HITS]:
		if h is Dictionary:
			out.append(make(h))
	return out


## Damage per source over the night: [code]{source key: damage}[/code].
static func totals(run: RunData) -> Dictionary:
	if run == null or not (run.run_stats.get(KEY_TOTALS) is Dictionary):
		return {}
	return (run.run_stats[KEY_TOTALS] as Dictionary).duplicate()


## Hits per source over the night: [code]{source key: hits}[/code].
static func counts(run: RunData) -> Dictionary:
	if run == null or not (run.run_stats.get(KEY_COUNTS) is Dictionary):
		return {}
	return (run.run_stats[KEY_COUNTS] as Dictionary).duplicate()


## The key a hit's damage is totalled under: its source id, or "unknown".
static func source_key(hit: Dictionary) -> String:
	var src: String = str(hit.get("src", ""))
	return src if src != "" else KIND_UNKNOWN


## Notes that a room began now (RunFlow.choose_node), for the hits'
## seconds-into-the-room.
static func mark_room_start(run: RunData, now_ms: int) -> void:
	if run != null:
		run.node_state[KEY_ROOM_MS] = now_ms


## Seconds since the room began, or -1 when unknown (no mark, or a mark from
## before the game was restarted).
static func room_seconds(run: RunData, now_ms: int) -> float:
	if run == null or not run.node_state.has(KEY_ROOM_MS):
		return -1.0
	var start: int = int(run.node_state[KEY_ROOM_MS])
	if start > now_ms or start < 0:
		return -1.0
	return float(now_ms - start) / 1000.0


## What the results page needs from the log, stamped on the night's result
## as [code]result.recap[/code]: the last hits, the per-source totals and
## counts, and what the player still held (belt, Luck, max HP).
static func snapshot(run: RunData, shown: int = DEFAULT_MAX_HITS) -> Dictionary:
	var logged: Array[Dictionary] = hits(run)
	var last: Array = logged.slice(maxi(0, logged.size() - maxi(1, shown)))
	var belt: Array = []
	if run != null:
		for c: Variant in run.consumables:
			if c != null and str(c) != "":
				belt.append(str(c))
	return {"hits": last, "totals": totals(run), "counts": counts(run), "belt": belt,
		"luck": run.luck if run != null else 0, "max_hp": run.max_hp if run != null else 0}
