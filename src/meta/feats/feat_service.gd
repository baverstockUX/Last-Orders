class_name FeatService
extends RefCounted
## The feats' seam into a run (design/gdd/feats.md, Dependencies): RunFlow
## and the combat room call these one-line hooks; this class gathers the
## facts, asks [FeatTracker] and announces what was completed. Static and
## stateless: everything it knows is in the run, the profile and the data.
##
## Completed ids are written to the profile at once and also kept in
## [code]run.run_stats["feats_done"][/code], so a run resumed from its save
## still hands them to the profile, and the results screen can list them
## from [code]result["feats_completed"][/code].
##
## Usage:
## [codeblock]
## FeatService.on_hook(env, &"on_damaged", {"damage": 4})
## FeatService.on_node_completed(env, "fight")
## FeatService.on_run_ended(env, &"victory", result)
## [/codeblock]

## run_stats key: ids of feats completed during this run.
const STAT_DONE: String = "feats_done"
## Result key written by [method on_run_ended]: [{"id", "title", "embers"}].
const RESULT_KEY: String = "feats_completed"
const ROOM_KINDS: PackedStringArray = ["fight", "elite", "boss", "final"]


## A relic-hook event passed through RunFlow.notify: counts hits taken,
## natural 20 attacks and spell kills, and judges the room when it clears.
static func on_hook(e: RunFlowEnv, event: StringName, ctx: Dictionary) -> void:
	var run: RunData = e.run()
	if run == null or not run.is_active():
		return
	match event:
		&"on_damaged":
			if int(ctx.get("damage", 0)) > 0:
				FeatFacts.note(run, "hits_taken")
				FeatFacts.note(run, "damage_taken", int(ctx.get("damage", 0)))
		&"on_attack_roll":
			if int(ctx.get("natural", 0)) == 20:
				FeatFacts.note(run, "nat20_attacks")
		&"on_hit":
			_note_kill(run, e.db(), ctx)
		&"on_room_cleared":
			_judge_room(e, str(ctx.get("kind", ctx.get("node_type", run.node_state.get("kind", "")))))


## The current node finished ([param kind] is its node type). Judges the
## room if the room itself did not, then the node.
static func on_node_completed(e: RunFlowEnv, kind: String, result: Dictionary = {}) -> void:
	var run: RunData = e.run()
	if run == null or not run.is_active():
		return
	if ROOM_KINDS.has(kind) and bool(result.get("cleared", true)):
		_judge_room(e, kind)
	var facts: Dictionary = {"kind": kind}
	if kind == "merchant":
		facts.merge(merchant_facts(run))
	report(e, "node_completed", facts)


## A boss died in its room.
static func on_boss_killed(e: RunFlowEnv, enemy_id: String) -> void:
	report(e, "boss_killed", {"enemy_id": enemy_id})


## The run ended with [param outcome]. Judges the run and writes
## [constant RESULT_KEY] into [param result] for the results screen.
static func on_run_ended(e: RunFlowEnv, outcome: StringName, result: Dictionary) -> void:
	var run: RunData = e.run()
	if run == null or run.run_id == 0:
		return
	report(e, "run_ended", {
		"outcome": String(outcome), "kills": int(result.get("kills", 0)), "bosses": int(result.get("bosses", 0)),
		"tale_completed": bool(result.get("tale_completed", false)), "embers": int(result.get("embers", 0)),
	})
	var book := FeatBook.from_db(e.db(), e.profile())
	var listed: Array = []
	for id: Variant in run.run_stats.get(STAT_DONE, []):
		listed.append({"id": str(id), "title": book.title(str(id)), "embers": book.reward(str(id))})
	result[RESULT_KEY] = listed


## Counts the player's rolls and dashes in the room ([param player] emits
## [code]dashed[/code]). The combat room calls it once the player exists.
static func watch_player(player: Node, run: RunData) -> void:
	if player != null and player.has_signal(&"dashed"):
		Signal(player, &"dashed").connect(func(_air: bool) -> void: FeatFacts.note(run, "dashes"))
	FeatsDebug.stage_toast(player)


## Judges [param event] with [param facts] on top of the run's context and
## the node's counters; records and announces what it completes. Returns the
## completed ids.
static func report(e: RunFlowEnv, event: String, facts: Dictionary) -> Array[String]:
	var fresh: Array[String] = evaluate(e.run(), e.profile(), e.db(), event, facts)
	if not fresh.is_empty():
		var book := FeatBook.from_db(e.db(), e.profile())
		for id: String in fresh:
			e.emit(&"toast_requested", [book.text("toast", "{title}", {"title": book.title(id)})])
	return fresh


## The pure part of [method report]: merges facts, runs the tracker, writes
## completions to the profile and to run_stats. No signals, no saves.
static func evaluate(run: RunData, profile: ProfileData, db: GameDb, event: String, facts: Dictionary) -> Array[String]:
	var empty: Array[String] = []
	if run == null or profile == null or db == null:
		return empty
	var book := FeatBook.from_db(db, profile)
	if book.total() == 0:
		return empty
	# A run restored from its save hands over what it had already earned.
	var earned: Array = run.run_stats.get(STAT_DONE, []) if run.run_stats.get(STAT_DONE) is Array else []
	for id: Variant in earned:
		book.mark_done(str(id))
	var all: Dictionary = context(run)
	all.merge(FeatFacts.read(run), true)
	all.merge(facts, true)
	var fresh: Array[String] = FeatTracker.new(book).observe(event, all)
	if not fresh.is_empty():
		for id: String in fresh:
			earned.append(id)
		run.run_stats[STAT_DONE] = earned
		GentleNights.mark_feats(run, profile, fresh)  # [lane:gentle-nights]
	return fresh


## The run-wide facts every event carries.
static func context(run: RunData) -> Dictionary:
	var max_hp: int = maxi(run.max_hp, 1)
	return {
		"act": run.act, "row": run.row, "class_id": run.class_id, "level": run.level, "gold": run.gold,
		"hp": run.hp, "max_hp": run.max_hp, "hp_pct": int(floor(100.0 * float(run.hp) / float(max_hp))),
		"relics": run.relics.size(), "luck": run.luck, "fortune": run.fortune_value, "tale_id": run.tale_id,
		"weapon_id": run.weapon_id, "spell_id": run.spell_id,
		"nodes": int(run.run_stats.get("nodes", 0)), "run_kills": int(run.run_stats.get("kills", 0)),
	}


## What was bought at the merchant the run is standing in:
## merchant_items, merchant_sold, merchant_unsold.
static func merchant_facts(run: RunData) -> Dictionary:
	var shop: Variant = run.node_state.get("merchant", {})
	var items: Variant = (shop as Dictionary).get("items", []) if shop is Dictionary else []
	var total: int = 0
	var sold: int = 0
	if items is Array:
		for it: Variant in items:
			if it is Dictionary:
				total += 1
				if bool((it as Dictionary).get("sold", false)):
					sold += 1
	return {"merchant_items": total, "merchant_sold": sold, "merchant_unsold": total - sold}


static func _judge_room(e: RunFlowEnv, kind: String) -> void:
	var run: RunData = e.run()
	if FeatFacts.room_judged(run):
		return
	FeatFacts.mark_room_judged(run)
	report(e, "room_cleared", {"kind": kind})


# An on_hit that left its target dead: a spell kill when the move is a spell.
static func _note_kill(run: RunData, db: GameDb, ctx: Dictionary) -> void:
	var target: Variant = ctx.get("target")
	if not (target is Node) or not is_instance_valid(target) or not (target as Node).has_method(&"is_dead"):
		return
	if not bool((target as Node).call(&"is_dead")) or db.spell(str(ctx.get("move_id", ""))).is_empty():
		return
	FeatFacts.note(run, "spell_kills")
	if bool((target as Node).get(&"is_elite")):
		FeatFacts.note(run, "elite_spell_kills")
