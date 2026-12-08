extends GdUnitTestSuite
## RunFlow with House Stakes (design/gdd/scorecard/house-stakes.md): the
## wagers come in through start_run options, the Ember multiplier and the
## two-hands rule apply at run end, the house takes its cut between acts,
## and the tavern's options carry the chalked board.


class FakeEnv:
	extends RunFlowEnv
	var _db: GameDb
	var _reg := EffectRegistry.new()
	var _streams := RngStreams.new()
	var _profile: ProfileData
	var _run := RunData.new()
	var toasts: Array = []

	func _init(p_db: GameDb, p_profile: ProfileData) -> void:
		_db = p_db
		_profile = p_profile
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
		_run.last_result = result

	func save(_reason: StringName) -> void:
		pass

	func route(_id: StringName) -> bool:
		return true

	func is_built(_id: StringName) -> bool:
		return false

	func emit(signal_name: StringName, args: Array = []) -> void:
		if signal_name == &"toast_requested":
			toasts.append(args)


func _start(p: ProfileData, stakes: Dictionary) -> Array:
	var env := FakeEnv.new(VeteranTestData.db(), p)
	var flow := RunFlow.new()
	flow.use_env(env)
	flow.start_run({"seed": 4242, "background_id": "brawler", "tale_id": "", "fortune_effects": [], "stakes": stakes})
	return [flow, env]


func test_start_run_reads_the_wagers() -> void:
	var s: Array = _start(VeteranTestData.profile(5), {"champions": 1, "lean_purses": 2})
	var run: RunData = (s[1] as FakeEnv).run()
	assert_dict(Stakes.active(run)).is_equal({"champions": 1, "lean_purses": 2})
	assert_bool(VeteranGate.run_is_veteran(run, false)).is_true()


func test_board_open_but_empty_is_a_plain_night() -> void:
	var p: ProfileData = VeteranTestData.profile(5)
	var s: Array = _start(p, {})
	var run: RunData = (s[1] as FakeEnv).run()
	assert_bool(VeteranGate.run_is_veteran(run, false)).is_false()
	assert_bool(p.get_flag(VeteranGate.STORY_FLAG, false)).is_true()


func test_fresh_profile_cannot_wager() -> void:
	var s: Array = _start(VeteranTestData.profile(0), {"champions": 1})
	assert_dict(Stakes.active((s[1] as FakeEnv).run())).is_empty()


func test_bold_win_counts_two_hands_and_scales_embers() -> void:
	var p: ProfileData = VeteranTestData.profile(5)
	var s: Array = _start(p, {"champions": 2, "boss_forms": 1, "ill_omen": 1})
	var flow: RunFlow = s[0]
	var env: FakeEnv = s[1]
	flow.call(&"_end_run", RunFlow.OUTCOME_VICTORY)
	assert_int(int(p.get_flag("hands_won", 0))).is_equal(2)
	var result: Dictionary = env.run().last_result
	var block: Dictionary = result["stakes"]
	assert_int(int(block["points"])).is_equal(8)
	assert_bool(bool(block["double_hand"])).is_true()
	var base: int = int(result["embers"]) - int(block["bonus_embers"])
	assert_int(int(result["embers"])).is_equal(floori(float(base) * 1.4))
	# Embers banked: the night's (with the multiplier) plus the two prizes.
	assert_int(p.embers).is_equal(int(result["embers"]) + 150)


func test_hands_never_pass_the_story_cap() -> void:
	var p: ProfileData = VeteranTestData.profile(5)
	p.set_flag("hands_won", 2)
	var s: Array = _start(p, {"champions": 2, "boss_forms": 1, "ill_omen": 1})
	(s[0] as RunFlow).call(&"_end_run", RunFlow.OUTCOME_VICTORY)
	assert_int(int(p.get_flag("hands_won", 0))).is_equal(3)


func test_low_stakes_win_counts_one_hand() -> void:
	var p: ProfileData = VeteranTestData.profile(5)
	var s: Array = _start(p, {"thick_hides": 1})
	(s[0] as RunFlow).call(&"_end_run", RunFlow.OUTCOME_VICTORY)
	assert_int(int(p.get_flag("hands_won", 0))).is_equal(1)


func test_house_cut_between_acts() -> void:
	var s: Array = _start(VeteranTestData.profile(5), {"house_cut": 1})
	var flow: RunFlow = s[0]
	var env: FakeEnv = s[1]
	env.run().gold = 200
	flow.call(&"_begin_act", env.run(), 2)
	assert_int(env.run().gold).is_equal(180)
	assert_int(env.toasts.size()).is_equal(1)


func test_lean_purses_on_kills() -> void:
	var s: Array = _start(VeteranTestData.profile(5), {"lean_purses": 2})
	var flow: RunFlow = s[0]
	var env: FakeEnv = s[1]
	var before: int = env.run().gold
	flow.on_enemy_killed("cellar_grunt", 0, 10)
	assert_int(env.run().gold - before).is_equal(6)


func test_tavern_options_carry_the_chalked_board() -> void:
	var p: ProfileData = VeteranTestData.profile(5)
	StakesBoard.new(VeteranTestData.db(), p).set_rank("dear_merchants", 2)
	var meta := MetaRunStart.new(VeteranTestData.db(), p, FlagStore.new(p, VeteranTestData.db()), EffectRegistry.new())
	var opts: Dictionary = meta.flow_options({"background_id": "brawler"})
	assert_dict(opts["stakes"]).is_equal({"dear_merchants": 2})
	var carried: Dictionary = meta.flow_options({"stakes": {"ill_omen": 1}})
	assert_dict(carried["stakes"]).is_equal({"ill_omen": 1})


func _rows_hearths(graph: MapGraph) -> Dictionary:
	var out: Dictionary = {"above": 0, "last": 0}
	for n: MapNode in graph.all_nodes():
		if n.type != MapNode.HEARTH:
			continue
		if n.row < 7:
			out["above"] = int(out["above"]) + 1
		elif n.row == 7:
			out["last"] = int(out["last"]) + 1
	return out


func test_cold_hearths_reach_the_generated_map_end_to_end() -> void:
	# Arrange and act: the wager goes in through start_run, the map comes out of RunFlow.
	var plain: MapGraph = (_start(VeteranTestData.profile(5), {})[0] as RunFlow).current_graph()
	var r1: MapGraph = (_start(VeteranTestData.profile(5), {"fewer_hearths": 1})[0] as RunFlow).current_graph()
	var r2: MapGraph = (_start(VeteranTestData.profile(5), {"fewer_hearths": 2})[0] as RunFlow).current_graph()
	# Assert: the plain map has a spare Hearth above the last row; rank 1 has
	# none there; rank 2 also keeps a single Hearth on the last row.
	assert_int(int(_rows_hearths(plain)["above"])).is_greater(0)
	assert_int(int(_rows_hearths(r1)["above"])).is_equal(0)
	assert_int(int(_rows_hearths(r1)["last"])).is_greater(0)
	assert_int(int(_rows_hearths(r2)["above"])).is_equal(0)
	assert_int(int(_rows_hearths(r2)["last"])).is_equal(1)


func test_cold_hearths_need_the_board_open() -> void:
	var shut: MapGraph = (_start(VeteranTestData.profile(0), {"fewer_hearths": 2})[0] as RunFlow).current_graph()
	assert_int(int(_rows_hearths(shut)["above"])).is_greater(0)
