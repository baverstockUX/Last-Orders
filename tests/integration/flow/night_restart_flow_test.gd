extends GdUnitTestSuite
## Restart night and New night over a saved night (design/gdd/run-restart.md):
## the night underway ends quietly as abandoned (banked, recorded, never
## routed to the results), then a fresh night starts at once. Meta progress
## (Embers, flags, background) is kept.

const Nx = preload("res://tests/unit/narrative/narrative_fixtures.gd")

const VISIT_SEED: int = 4242
const FIRST_SEED: int = 777


class FakeEnv:
	extends RunFlowEnv
	var _db: GameDb
	var _reg: EffectRegistry
	var _streams := RngStreams.new()
	var _profile: ProfileData
	var _run := RunData.new()
	var routes: Array[StringName] = []
	var saves: Array[StringName] = []

	func _init(p_db: GameDb, p_reg: EffectRegistry, p_profile: ProfileData) -> void:
		_db = p_db
		_reg = p_reg
		_profile = p_profile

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

	func save(reason: StringName) -> void:
		saves.append(reason)

	func route(id: StringName) -> bool:
		routes.append(id)
		return true

	func is_built(_id: StringName) -> bool:
		return false

	func emit(_signal_name: StringName, _args: Array = []) -> void:
		pass


var _db: GameDb
var _reg: EffectRegistry


func before() -> void:
	_reg = Nx.effects()
	BuildEffects.register(_reg)
	BondEffects.register(_reg)
	var files: Dictionary = Nx.files(RunFixture.files())
	# The shipped keepsakes and House Stakes, so both carried choices are real.
	files["keepsakes.json"] = JSON.parse_string(FileAccess.get_file_as_string("res://data/keepsakes.json"))
	files["balance/stakes.json"] = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/stakes.json"))
	_db = DataFactory.db(files, _reg)
	assert_array(Array(_db.error_lines())).is_empty()


func _flow(profile: ProfileData, run: RunData = null) -> RunFlow:
	var env := FakeEnv.new(_db, _reg, profile)
	if run != null:
		env._run = run
	var flow := RunFlow.new()
	flow.use_env(env)
	return flow


func _rng(seed_value: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = seed_value
	return r


## The tavern scene's pre-run flow (tavern_view.gd _ready, _record_last_run,
## the three patrons, _cellar, _start_run), without the scene. [param tale]
## is the Tale the player picks ("" picks the first offered).
func _tavern_route(flow: RunFlow, profile: ProfileData, run: RunData, tale: String = "") -> Dictionary:
	var flags := FlagStore.new(profile, _db)
	if run != null and run.run_id > 0 and run.status == RunData.STATUS_ENDED:
		flow.credit_if_ended()
		var result: Dictionary = run.last_result
		StoryRecorder.new(_db, flags, profile, _reg).record_run_end(run, str(result.get("outcome", "death")), str(run.run_stats.get("killed_by", "")),
			{"flow_recorded": true, "tale_completed": bool(result.get("tale_completed", false)), "tale_first": bool(result.get("first_tale_completion", false))})
	Legacy.new(_db, profile, flags).record_story_end()
	var director := TavernDirector.new(_db, profile, flags)
	director.ensure_visit(_rng(VISIT_SEED))
	if flags.get_string("background").is_empty():
		director.choose_background("brawler")
	var pick: String = tale if tale != "" else str(director.offer()[0])
	if not director.choose_tale(pick):
		# The quick route keeps last night's Tale even when tonight's offer
		# does not show it; the player is given the same Tale here.
		profile.tavern[TavernDirector.TALE] = pick
	var d20 := D20.new(director.streams())
	var fortune := FortuneSession.new(_db, profile.fortune, d20, Forge.new(_db, profile, flags, _reg).fortune_bonus(),
		_db.balance_int("meta", "fortune.luck_start", 1), flags)
	fortune.roll()
	var options: Dictionary = director.descend(fortune)
	var meta := MetaRunStart.new(_db, profile, flags, _reg)
	var opts: Dictionary = meta.flow_options(options)
	flow.start_run(opts)
	meta.apply_extras(flow.env.run(), opts, flow.env.streams())
	return opts


## A first night through the tavern, still underway in its first room.
func _night_underway() -> Array:
	var profile := ProfileData.new()
	var flow: RunFlow = _flow(profile)
	_tavern_route(flow, profile, null)
	flow.choose_node(flow.reachable_nodes()[0].id())
	return [profile, flow]


func test_restart_is_offered_for_a_night_underway() -> void:
	var s: Array = _night_underway()
	var flow: RunFlow = s[1]
	var nr := NightRestart.new(_db, s[0], _reg)
	assert_bool(nr.offered(flow.env.run())).is_true()


func test_restart_is_not_offered_without_a_run_or_after_the_story() -> void:
	var profile := ProfileData.new()
	var nr := NightRestart.new(_db, profile, _reg)
	assert_bool(nr.offered(RunData.new())).is_false()
	var s: Array = _night_underway()
	var p: ProfileData = s[0]
	p.set_flag("final_hand_won", true)
	assert_bool(NightRestart.new(_db, p, _reg).offered((s[1] as RunFlow).env.run())).is_false()


func test_restart_ends_the_night_quietly_and_starts_a_fresh_one() -> void:
	var s: Array = _night_underway()
	var profile: ProfileData = s[0]
	var flow: RunFlow = s[1]
	var env: FakeEnv = flow.env as FakeEnv
	var old: RunData = env.run()
	var embers_before: int = profile.embers
	var night: Dictionary = NightRestart.new(_db, profile, _reg).restart(flow, old, _rng(VISIT_SEED), env.streams())
	assert_bool(night.get("started", false)).is_true()
	# The old night ended as abandoned and was never routed to the results.
	assert_str(str(old.last_result.get("outcome", ""))).is_equal("abandon")
	assert_bool(env.routes.has(&"run_results")).is_false()
	assert_int(profile.last_concluded_run_id).is_equal(old.run_id)
	assert_int(profile.embers).is_greater_equal(embers_before)
	# A fresh night is on the map, numbered after the old one.
	var run: RunData = env.run()
	assert_int(run.run_id).is_equal(old.run_id + 1)
	assert_bool(run.is_active()).is_true()
	assert_int(run.row).is_equal(0)
	assert_str(String(run.phase)).is_equal(String(RunData.PHASE_ON_MAP))
	# Meta progress survives: the background is kept, the abandon is counted.
	assert_str(str(profile.get_flag("background", ""))).is_equal("brawler")
	assert_int(int(profile.get_flag("runs_started", 0))).is_equal(2)


func test_new_night_over_a_saved_night_ends_it_for_the_tavern() -> void:
	var s: Array = _night_underway()
	var flow: RunFlow = s[1]
	var env: FakeEnv = flow.env as FakeEnv
	var old: RunData = env.run()
	assert_bool(NightRestart.end_for_new_night(flow, old)).is_true()
	assert_str(String(old.status)).is_equal(String(RunData.STATUS_ENDED))
	assert_bool(env.routes.has(&"run_results")).is_false()
	# A second call (nothing underway) does nothing.
	assert_bool(NightRestart.end_for_new_night(flow, env.run())).is_false()
