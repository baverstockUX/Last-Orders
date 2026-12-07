extends GdUnitTestSuite
## FeatFacts and FeatService: the run-side facts and hooks
## (design/gdd/feats.md criteria 2, 3, 7, 8).

const F = preload("res://tests/unit/feats/feat_fixture.gd")


class FakeEnv:
	extends RunFlowEnv
	var _db: GameDb
	var _profile := ProfileData.new()
	var _run: RunData
	var toasts: Array[String] = []

	func _init(p_db: GameDb, p_run: RunData) -> void:
		_db = p_db
		_run = p_run

	func db() -> GameDb:
		return _db

	func profile() -> ProfileData:
		return _profile

	func run() -> RunData:
		return _run

	func emit(signal_name: StringName, args: Array = []) -> void:
		if signal_name == &"toast_requested":
			toasts.append(str(args[0]))


class SpellDb:
	extends GameDb

	func spell(id: String) -> Dictionary:
		return {"id": id} if id == "firebolt" else {}


class FakeTarget:
	extends Node
	var is_elite: bool = true
	var dead: bool = true

	func is_dead() -> bool:
		return dead


func _env(kind: String = "fight") -> FakeEnv:
	return FakeEnv.new(F.db(), F.run(kind))


func _book(env: FakeEnv) -> FeatBook:
	return FeatBook.from_db(env.db(), env.profile())


func test_facts_start_at_zero_and_count_per_node() -> void:
	var run: RunData = F.run()
	assert_int(int(FeatFacts.read(run)["hits_taken"])).is_equal(0)
	FeatFacts.note(run, "dashes")
	FeatFacts.note(run, "dashes", 2)
	assert_int(int(FeatFacts.read(run)["dashes"])).is_equal(3)
	run.node_state = {"kind": "event"}
	assert_int(int(FeatFacts.read(run)["dashes"])).is_equal(0)


func test_facts_ignore_a_run_that_is_not_active() -> void:
	var run := RunData.new()
	FeatFacts.note(run, "dashes")
	assert_bool(run.node_state.has(FeatFacts.KEY)).is_false()


func test_note_roll_counts_a_natural_twenty() -> void:
	var run: RunData = F.run("event")
	var roll := RollResult.new()
	roll.natural = 20
	FeatFacts.note_roll(run, roll)
	roll.natural = 7
	FeatFacts.note_roll(run, roll)
	FeatFacts.note_roll(run, null)
	assert_int(int(FeatFacts.read(run)["nat20_checks"])).is_equal(1)
	assert_int(int(FeatFacts.read(run)["checks_rolled"])).is_equal(2)


func test_clean_room_completes_both_room_feats_and_toasts_each() -> void:
	var env: FakeEnv = _env()
	FeatService.on_hook(env, &"on_room_cleared", {"kind": "fight"})
	assert_array(_book(env).claimable()).contains_exactly(["clean", "still"])
	assert_array(env.toasts).contains_exactly(["Clean!", "Still!"])
	assert_array(env.run().run_stats[FeatService.STAT_DONE]).contains_exactly(["clean", "still"])


func test_damage_and_dashes_spoil_the_room_feats() -> void:
	var env: FakeEnv = _env()
	FeatService.on_hook(env, &"on_damaged", {"damage": 3})
	FeatFacts.note(env.run(), "dashes")
	FeatService.on_hook(env, &"on_room_cleared", {"kind": "fight"})
	assert_int(_book(env).done_count()).is_equal(0)
	assert_array(env.toasts).is_empty()


func test_zero_damage_is_not_a_hit() -> void:
	var env: FakeEnv = _env()
	FeatService.on_hook(env, &"on_damaged", {"damage": 0})
	assert_int(int(FeatFacts.read(env.run())["hits_taken"])).is_equal(0)


func test_room_is_judged_once_even_when_the_node_completes_after() -> void:
	var env: FakeEnv = _env()
	FeatService.on_hook(env, &"on_damaged", {"damage": 3})
	FeatFacts.note(env.run(), "dashes")
	FeatService.on_hook(env, &"on_room_cleared", {"kind": "fight"})
	env.run().node_state[FeatFacts.KEY]["hits_taken"] = 0
	FeatService.on_node_completed(env, "fight", {"cleared": true})
	assert_bool(_book(env).is_done("clean")).is_false()


func test_node_completion_judges_a_room_that_never_reported_its_clear() -> void:
	var env: FakeEnv = _env()
	FeatService.on_node_completed(env, "fight", {"cleared": true})
	assert_bool(_book(env).is_done("clean")).is_true()


func test_uncleared_room_is_not_judged() -> void:
	var env: FakeEnv = _env()
	FeatService.on_node_completed(env, "fight", {"cleared": false})
	assert_bool(_book(env).is_done("clean")).is_false()


func test_event_check_natural_twenty_completes_on_node_completion() -> void:
	var env: FakeEnv = _env("event")
	var roll := RollResult.new()
	roll.natural = 20
	FeatFacts.note_roll(env.run(), roll)
	FeatService.on_node_completed(env, "event")
	assert_bool(_book(env).is_done("nat20")).is_true()


func test_merchant_bought_out() -> void:
	var env: FakeEnv = _env("merchant")
	env.run().node_state["merchant"] = {"items": [{"kind": "a", "sold": true}, {"kind": "b"}]}
	assert_dict(FeatService.merchant_facts(env.run())).is_equal({"merchant_items": 2, "merchant_sold": 1, "merchant_unsold": 1})
	FeatService.on_node_completed(env, "merchant")
	assert_bool(_book(env).is_done("round")).is_false()
	env.run().node_state["merchant"]["items"][1]["sold"] = true
	FeatService.on_node_completed(env, "merchant")
	assert_bool(_book(env).is_done("round")).is_true()


func test_boss_kills_feed_the_distinct_feat() -> void:
	var env: FakeEnv = _env("boss")
	FeatService.on_boss_killed(env, "warden")
	FeatService.on_boss_killed(env, "king")
	assert_bool(_book(env).is_done("bosses")).is_true()


func test_run_end_sums_kills_and_lists_the_nights_feats_for_the_results() -> void:
	var env: FakeEnv = _env()
	FeatService.on_hook(env, &"on_room_cleared", {"kind": "fight"})
	var result: Dictionary = {"kills": F.KILL_TARGET, "outcome": "death"}
	FeatService.on_run_ended(env, &"death", result)
	var listed: Array = result[FeatService.RESULT_KEY]
	assert_int(listed.size()).is_equal(3)
	assert_dict(listed[2]).is_equal({"id": "kills", "title": "Kills", "embers": F.PRICE_OWN})


func test_resumed_run_hands_its_earned_feats_to_the_profile() -> void:
	var env: FakeEnv = _env()
	env.run().run_stats[FeatService.STAT_DONE] = ["clean"]
	FeatService.on_node_completed(env, "event")
	assert_bool(_book(env).is_done("clean")).is_true()
	assert_array(env.toasts).is_empty()


func test_spell_kill_of_an_elite_is_noted() -> void:
	var env := FakeEnv.new(SpellDb.new(), F.run("elite"))
	var target: FakeTarget = auto_free(FakeTarget.new())
	FeatService.on_hook(env, &"on_hit", {"target": target, "move_id": &"light_1"})
	assert_int(int(FeatFacts.read(env.run())["spell_kills"])).is_equal(0)
	FeatService.on_hook(env, &"on_hit", {"target": target, "move_id": &"firebolt"})
	assert_int(int(FeatFacts.read(env.run())["elite_spell_kills"])).is_equal(1)
	target.dead = false
	FeatService.on_hook(env, &"on_hit", {"target": target, "move_id": &"firebolt"})
	assert_int(int(FeatFacts.read(env.run())["spell_kills"])).is_equal(1)


func test_context_carries_run_facts() -> void:
	var run: RunData = F.run()
	run.hp = 15
	run.act = 2
	run.class_id = "hedge_witch"
	var ctx: Dictionary = FeatService.context(run)
	assert_int(int(ctx["hp_pct"])).is_equal(15)
	assert_int(int(ctx["act"])).is_equal(2)
	assert_str(str(ctx["class_id"])).is_equal("hedge_witch")


func test_no_feats_data_means_no_work() -> void:
	var env := FakeEnv.new(GameDb.new(), F.run())
	FeatService.on_hook(env, &"on_room_cleared", {"kind": "fight"})
	assert_array(env.toasts).is_empty()
	assert_bool(env.run().run_stats.has(FeatService.STAT_DONE)).is_false()
