class_name EliteSpoils
extends RefCounted
## The elite's relic reward (weapons-and-relics.md, reworked by
## design/gdd/scorecard/builds.md): an elite room pays one relic from a
## choice of [code]builds.elite_spoils.choices[/code] (3), shown on the map
## through the Spoils panel with a Skip-for-gold card.
##
## Before this, the relic rolled into [code]node_state.relic_id[/code] was
## never granted: nothing read it after the fight. Now:
## 1. [method roll] runs when the elite node is entered (saved with the
##    node, so a reload cannot reroll it): the run's own draw stays first,
##    the extra choices are drawn without moving the Rare pity, at least two
##    families are on show when the pool allows, and the last choice leans
##    towards the run's leading family.
## 2. [method grant] runs when the elite room is cleared: it queues the
##    choice (or pays the exhausted-pool gold when no relic was left).
## 3. [method promote] runs from [method RunFlow.pending_choice]: a queued
##    choice becomes the pending Spoils once no other relic choice waits.

## node_state key holding the offered ids.
const STATE_KEY: String = "relic_choices"
## node_state key set once the spoils were queued (one grant per node).
const GRANTED_KEY: String = "spoils_granted"
## run_flags key holding queued spoils ({"ids", "skip_gold"} each).
const QUEUE_KEY: String = "pending_elite_spoils"
## run_flags keys of the map's relic choice (RunFlow.FLAG_BOSS_RELICS and its skip gold).
const CHOICE_KEY: String = "pending_boss_relics"
const SKIP_KEY: String = "boss_skip_gold"


## How many relics an elite offers.
static func choice_count(db: GameDb) -> int:
	if not BuildIdentity.enabled(db):
		return 1
	return maxi(1, db.balance_int(BuildIdentity.SECTION, "elite_spoils.choices", 3))


## Fills [code]state.relic_choices[/code] for an elite node whose
## [code]relic_id[/code] was just drawn.
static func roll(state: Dictionary, run: RunData, db: GameDb, streams: RngStreams) -> void:
	var first: String = str(state.get("relic_id", ""))
	var ids: Array = [] if first == "" else [first]
	var n: int = choice_count(db)
	if first != "" and ids.size() < n:
		var pity_before: Variant = run.pity.get(RelicOffer.PITY_KEY, 0)
		var offer := RelicOffer.new(db, streams)
		var lead: String = BuildIdentity.leading_family(run, db)
		var min_families: int = db.balance_int(BuildIdentity.SECTION, "offer.min_families", 2) if BuildIdentity.enabled(db) else 1
		while ids.size() < n:
			var last: bool = ids.size() == n - 1
			var avoid: Array = []
			var fams: Array = families_of(ids, db)
			if last and fams.size() < min_families:
				avoid = fams
			var id: String = offer.draw(run, "elite", run.act, ids, lead if last else "", avoid)
			if id == "":
				break
			ids.append(id)
		# The extra choices are a menu, not extra drops: the pity moves once.
		run.pity[RelicOffer.PITY_KEY] = pity_before
	state[STATE_KEY] = ids


## The distinct families of relic [param ids], in order ("" left out).
static func families_of(ids: Array, db: GameDb) -> Array:
	var out: Array = []
	for id: Variant in ids:
		var f: String = BuildIdentity.family_of(db.relic(str(id)))
		if f != "" and not out.has(f):
			out.append(f)
	return out


## Queues the spoils of a cleared elite node [param state] (or pays its
## exhausted-pool gold). Safe to call twice: the second call does nothing.
static func grant(run: RunData, db: GameDb, state: Dictionary) -> void:
	if str(state.get("kind", "")) != "elite" or bool(state.get(GRANTED_KEY, false)):
		return
	state[GRANTED_KEY] = true
	var ids: Array = []
	var offered: Variant = state.get(STATE_KEY, [])
	if not (offered is Array) or (offered as Array).is_empty():
		offered = [state.get("relic_id", "")]
	var owned: RelicSet = RelicSet.new(run, db)
	for id: Variant in offered:
		var s: String = str(id)
		if s != "" and owned.can_add(s) and not ids.has(s):
			ids.append(s)
	var gold: int = roundi(float(state.get("relic_gold", 0)))
	if ids.is_empty():
		if gold <= 0:
			gold = RelicOffer.new(db, null).exhausted_gold(run.act)
		run.gold += gold
		return
	var mult: float = db.balance_float(BuildIdentity.SECTION, "elite_spoils.skip_gold_mult", 1.0) if BuildIdentity.enabled(db) else 1.0
	var skip: int = roundi(float(RelicOffer.new(db, null).exhausted_gold(run.act)) * mult)
	var queue: Array = run.run_flags.get(QUEUE_KEY, []) if run.run_flags.get(QUEUE_KEY) is Array else []
	queue.append({"ids": ids, "skip_gold": skip})
	run.run_flags[QUEUE_KEY] = queue
	promote(run)


## Moves the oldest queued spoils into the map's relic choice when no other
## relic choice is waiting. Returns true when one was promoted.
static func promote(run: RunData) -> bool:
	var pending: Variant = run.run_flags.get(CHOICE_KEY)
	if pending is Array and not (pending as Array).is_empty():
		return false
	var queue: Variant = run.run_flags.get(QUEUE_KEY)
	if not (queue is Array) or (queue as Array).is_empty():
		return false
	var next: Dictionary = (queue as Array).pop_front()
	if (queue as Array).is_empty():
		run.run_flags.erase(QUEUE_KEY)
	run.run_flags[CHOICE_KEY] = (next.get("ids", []) as Array).duplicate()
	run.run_flags[SKIP_KEY] = int(next.get("skip_gold", 0))
	return true
