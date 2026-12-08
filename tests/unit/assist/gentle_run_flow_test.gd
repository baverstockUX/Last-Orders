extends GdUnitTestSuite
## RunFlow with Gentle Nights (gentle-nights.md rules 2 and 4): the extra
## Luck lands at run start, and a Gentle Night win counts in full (hands
## won, Embers, the result stamp) exactly as any other.


class FakeEnv:
	extends RunFlowEnv
	var _db: GameDb
	var _reg := EffectRegistry.new()
	var _streams := RngStreams.new()
	var _profile: ProfileData
	var _run := RunData.new()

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

	func emit(_signal_name: StringName, _args: Array = []) -> void:
		pass


func _db() -> GameDb:
	var files: Dictionary = RunFixture.files()
	files["balance/assist.json"] = AssistFixture.file()
	var reg := EffectRegistry.new()
	BuildEffects.register(reg)
	return DataFactory.db(files, reg)


func _start(profile: ProfileData) -> Array:
	var env := FakeEnv.new(_db(), profile)
	var flow := RunFlow.new()
	flow.use_env(env)
	flow.start_run({"seed": 777, "background_id": "brawler", "tale_id": "", "fortune_effects": []})
	return [flow, env]


func test_gentle_night_starts_with_extra_luck() -> void:
	var plain: Array = _start(AssistFixture.profile())
	var gentle: Array = _start(AssistFixture.profile({Assist.KEY_LUCK: 1}))
	var base: int = (plain[1] as FakeEnv).run().luck
	assert_int((gentle[1] as FakeEnv).run().luck).is_equal(base + 1)
	assert_bool(GentleNights.is_gentle((gentle[1] as FakeEnv).run())).is_true()
	assert_bool(GentleNights.is_gentle((plain[1] as FakeEnv).run())).is_false()


func test_gentle_win_counts_in_full() -> void:
	var p: ProfileData = AssistFixture.profile({Assist.KEY_DAMAGE: 40})
	var s: Array = _start(p)
	var flow: RunFlow = s[0]
	var env: FakeEnv = s[1]
	flow.call(&"_end_run", RunFlow.OUTCOME_VICTORY)
	assert_int(int(p.get_flag("hands_won", 0))).is_equal(1)
	assert_bool(bool(env.run().last_result[GentleNights.RESULT_KEY])).is_true()
	assert_int(p.embers).is_equal(int(env.run().last_result["embers"]))
	assert_int(p.embers).is_greater(0)


func test_ordinary_death_feeds_the_offer_streak() -> void:
	var p: ProfileData = AssistFixture.profile()
	var s: Array = _start(p)
	(s[0] as RunFlow).player_died("rat")
	assert_int(int(p.assist.get(GentleNights.DEATH_STREAK, 0))).is_equal(1)
	assert_bool(bool((s[1] as FakeEnv).run().last_result[GentleNights.RESULT_KEY])).is_false()
