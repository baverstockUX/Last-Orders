extends GdUnitTestSuite
## RunFlow and Veteran Nights (veterans-and-classes.md rule 2 and Edge
## Cases): the gate is read once at run start and opens the House Stakes
## board (design/gdd/scorecard/house-stakes.md); run_flags.veteran follows
## the Veteran wagers, the veteran_open story flag is written, boss forms
## reach node_state and the map, and Gilded Embers are banked.
## Updated 2026-12-07 for House Stakes: an open gate alone no longer makes
## a Veteran night; the wagers do.


class FakeEnv:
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
		_run.last_result = result

	func save(_reason: StringName) -> void:
		pass

	func route(_id: StringName) -> bool:
		return true

	func is_built(_id: StringName) -> bool:
		return false

	func emit(_signal_name: StringName, _args: Array = []) -> void:
		pass


func _start(runs_before: int, options: Dictionary = {}) -> Array:
	var env := FakeEnv.new(VeteranTestData.db())
	env._profile.set_flag("runs_started", runs_before)
	var flow := RunFlow.new()
	flow.use_env(env)
	var opts: Dictionary = {"seed": 424242, "background_id": "brawler", "tale_id": ""}
	opts.merge(options, true)
	flow.start_run(opts)
	return [flow, env]


func test_fresh_profile_starts_a_normal_night() -> void:
	var s: Array = _start(0)
	var env: FakeEnv = s[1]
	assert_bool(bool(env.run().run_flags.get(VeteranGate.RUN_FLAG, true))).is_false()
	assert_that(env.profile().get_flag(VeteranGate.STORY_FLAG, null)).is_null()


func test_fifth_night_opens_the_board_and_sets_the_story_flag() -> void:
	var s: Array = _start(4)
	var env: FakeEnv = s[1]
	assert_bool(bool(env.run().run_flags[VeteranGate.RUN_FLAG])).is_false()
	assert_bool(env.profile().get_flag(VeteranGate.STORY_FLAG, false)).is_true()


func test_fifth_night_with_the_veteran_wagers_is_veteran() -> void:
	var s: Array = _start(4, {"stakes": {"champions": 1, "boss_forms": 1}})
	var env: FakeEnv = s[1]
	assert_bool(bool(env.run().run_flags[VeteranGate.RUN_FLAG])).is_true()
	assert_bool(VeteranGate.run_is_veteran(env.run(), false)).is_true()


func test_resumed_run_keeps_its_flag_when_the_profile_changes() -> void:
	var s: Array = _start(0)
	var env: FakeEnv = s[1]
	env.profile().set_flag("runs_started", 9)
	assert_bool(VeteranGate.run_is_veteran(env.run(), false)).is_false()


func test_veteran_map_shows_forms_and_snapshots_them() -> void:
	var found: bool = false
	for i: int in 30:
		var s: Array = _start(4, {"seed": 1000 + i, "stakes": {"boss_forms": 1}})
		var flow: RunFlow = s[0]
		var env: FakeEnv = s[1]
		var boss: MapNode = flow.current_graph().boss()
		if boss.content.has("boss_form"):
			found = true
			var snap: Dictionary = env.run().run_flags[RunFlow.FLAG_MAP_CONTENT]["1"]
			assert_str(str(snap[boss.id()]["boss_form"])).is_equal(str(boss.content["boss_form"]))
			assert_str(VeteranMods.node_boss_name(env.db(), boss.content)).is_not_equal(str(env.db().enemy(str(boss.content["boss_id"]))["name"]))
			break
	assert_bool(found).is_true()


func test_gilded_embers_are_banked() -> void:
	var s: Array = _start(4)
	var flow: RunFlow = s[0]
	var env: FakeEnv = s[1]
	var before: int = EmberTally.accrued(env.run(), env.db())
	flow.add_bonus_embers(1)
	flow.add_bonus_embers(2)
	assert_int(EmberTally.accrued(env.run(), env.db())).is_equal(before + 3)
	assert_int(EmberTally.bonus(env.run())).is_equal(3)
