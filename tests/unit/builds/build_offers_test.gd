extends GdUnitTestSuite
## Build-aware offers (design/gdd/scorecard/builds.md rules 5 and 6): level-up
## shortlists show at least two families and lean their last card towards
## the leading family; elite spoils offer three relics from at least two
## families without moving the Rare pity, are granted when the room is
## cleared, and wait behind any other relic choice.

var _db: GameDb


func before_test() -> void:
	_db = BuildsFixture.db()


func _streams(seed_value: int) -> RngStreams:
	var s := RngStreams.new()
	s.begin_run(seed_value)
	return s


func _families(ids: Array, perks: bool) -> Dictionary:
	var out: Dictionary = {}
	for id: Variant in ids:
		var e: Dictionary = _db.perk(str(id)) if perks else _db.relic(str(id))
		out[BuildIdentity.family_of(e)] = true
	return out


func test_every_shortlist_shows_at_least_two_families() -> void:
	for seed_value: int in 120:
		var run: RunData = BuildsFixture.run([], [], 4)
		var ids: Array[String] = PerkOffer.new(_db, _streams(seed_value)).shortlist(run, 4)
		assert_int(ids.size()).is_equal(3)
		assert_int(_families(ids, true).size()).override_failure_message("seed %d: %s" % [seed_value, ids]).is_greater_equal(2)


func test_the_last_card_leans_towards_the_leading_family() -> void:
	# A bruiser run: the last card is a bruiser perk far more often than the
	# 3 bruiser perks in 18 would give unbiased.
	var lead: int = 0
	var trials: int = 200
	for seed_value: int in trials:
		var run: RunData = BuildsFixture.run(["chipped_whetstone", "quake_gauntlet"], [], 4)
		var ids: Array[String] = PerkOffer.new(_db, _streams(1000 + seed_value)).shortlist(run, 4)
		if BuildIdentity.family_of(_db.perk(ids.back())) == "bruiser":
			lead += 1
	assert_int(lead).is_greater(trials / 4)


func test_shortlists_without_families_still_draw_three() -> void:
	# The run fixture snapshot has no builds section: the old rules hold.
	var db: GameDb = RunFixture.db()
	var run: RunData = BuildsFixture.run([], [], 4)
	var s := RngStreams.new()
	s.begin_run(5)
	assert_int(PerkOffer.new(db, s).shortlist(run, 4).size()).is_equal(3)


func test_elite_spoils_offer_three_relics_of_two_families_and_keep_the_pity() -> void:
	for seed_value: int in 60:
		var run: RunData = BuildsFixture.run(["chipped_whetstone"])
		var streams: RngStreams = _streams(seed_value)
		var state: Dictionary = {"kind": "elite"}
		state["relic_id"] = RelicOffer.new(_db, streams).draw(run, "elite", 1)
		var pity: int = int(run.pity.get(RelicOffer.PITY_KEY, 0))
		EliteSpoils.roll(state, run, _db, streams)
		var ids: Array = state[EliteSpoils.STATE_KEY]
		assert_int(ids.size()).is_equal(3)
		assert_str(str(ids[0])).is_equal(str(state["relic_id"]))
		assert_int(_families(ids, false).size()).override_failure_message("seed %d: %s" % [seed_value, ids]).is_greater_equal(2)
		var unique: Dictionary = {}
		for id: Variant in ids:
			unique[id] = true
			assert_bool(str(id) == "chipped_whetstone").is_false()
		assert_int(unique.size()).is_equal(3)
		assert_int(int(run.pity.get(RelicOffer.PITY_KEY, 0))).is_equal(pity)


func test_grant_queues_the_choice_once_and_promote_waits_for_other_choices() -> void:
	var run: RunData = BuildsFixture.run()
	var state: Dictionary = {"kind": "elite", "relic_id": "weighted_die", "relic_choices": ["weighted_die", "gilded_tooth", "rattling_cup"]}
	run.run_flags[EliteSpoils.CHOICE_KEY] = ["the_loaded_die"]
	EliteSpoils.grant(run, _db, state)
	EliteSpoils.grant(run, _db, state)
	# A boss relic choice was waiting: the spoils queue behind it.
	assert_array(run.run_flags[EliteSpoils.CHOICE_KEY]).contains_exactly(["the_loaded_die"])
	assert_int((run.run_flags[EliteSpoils.QUEUE_KEY] as Array).size()).is_equal(1)
	run.run_flags.erase(EliteSpoils.CHOICE_KEY)
	assert_bool(EliteSpoils.promote(run)).is_true()
	assert_array(run.run_flags[EliteSpoils.CHOICE_KEY]).contains_exactly(["weighted_die", "gilded_tooth", "rattling_cup"])
	assert_int(int(run.run_flags[EliteSpoils.SKIP_KEY])).is_equal(25)
	assert_bool(run.run_flags.has(EliteSpoils.QUEUE_KEY)).is_false()


func test_grant_pays_gold_when_no_relic_was_left() -> void:
	var run: RunData = BuildsFixture.run()
	EliteSpoils.grant(run, _db, {"kind": "elite", "relic_id": "", "relic_gold": 25})
	assert_int(run.gold).is_equal(25)
	assert_bool(run.run_flags.has(EliteSpoils.CHOICE_KEY)).is_false()


func test_a_cleared_elite_grants_its_relic_choice_through_the_flow() -> void:
	# Regression: the elite relic rolled into node_state.relic_id was never granted.
	var env := BuildsFlowEnv.new(_db)
	var flow := RunFlow.new()
	flow.use_env(env)
	flow.start_run({"seed": 42, "background_id": "brawler", "tale_id": ""})
	var run: RunData = env.run()
	run.phase = RunData.PHASE_NODE_ENTERED
	run.node_state = {"kind": "elite", "relic_id": "weighted_die", "relic_choices": ["weighted_die", "gilded_tooth", "rattling_cup"]}
	flow.complete_node({"hp": 80})
	run.run_flags.erase("pending_levels")
	var choice: Dictionary = flow.pending_choice()
	assert_str(str(choice.get("kind", ""))).is_equal("boss_relic")
	assert_array(choice["options"]).contains_exactly(["weighted_die", "gilded_tooth", "rattling_cup"])
	assert_bool(flow.choose_boss_relic("gilded_tooth")).is_true()
	assert_bool(RelicSet.new(run, _db).has("gilded_tooth")).is_true()
	assert_dict(flow.pending_choice()).is_empty()


class BuildsFlowEnv:
	extends RunFlowEnv
	var _db: GameDb
	var _reg := EffectRegistry.new()
	var _streams := RngStreams.new()
	var _profile := ProfileData.new()
	var _run := RunData.new()

	func _init(p_db: GameDb) -> void:
		_db = p_db
		BuildEffects.register(_reg)

	func db() -> GameDb:
		return _db

	func effects() -> EffectRegistry:
		return _reg

	func streams() -> RngStreams:
		return _streams

	func profile() -> ProfileData:
		return _profile

	func run() -> RunData:
		return _run

	func begin(run_data: RunData) -> void:
		_run = run_data

	func end(result: Dictionary) -> void:
		_run.status = RunData.STATUS_ENDED

	func save(_reason: StringName) -> void:
		pass

	func route(_id: StringName) -> bool:
		return true

	func is_built(_id: StringName) -> bool:
		return false

	func emit(_signal_name: StringName, _args: Array = []) -> void:
		pass
