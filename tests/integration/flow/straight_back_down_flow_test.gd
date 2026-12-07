extends GdUnitTestSuite
## Straight Back Down end to end (design/gdd/scorecard/recap-restart.md):
## a night dies, then the next night starts either through the tavern (the
## same calls the tavern scene makes) or with one press on the night-ends
## page. Both routes must leave the profile in the same state (Embers, story
## flags, the Tale drawn, the Fortune streak, the visit) and start the same
## night, apart from the last_start_was_quick flag that tells them apart.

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


## A first night through the tavern that dies in its first room.
func _first_death() -> Array:
	var profile := ProfileData.new()
	var flow: RunFlow = _flow(profile)
	_tavern_route(flow, profile, null)
	var run: RunData = flow.env.run()
	DamageLog.push(run, DamageLog.make({"src": "cellar_grunt", "atk": "swipe", "dmg": 30, "hp": 30, "t": 2.0}))
	flow.choose_node(flow.reachable_nodes()[0].id())
	flow.player_died("cellar_grunt")
	return [profile, run]


func _copy_profile(p: ProfileData) -> ProfileData:
	var out := ProfileData.new()
	out.from_dict(JSON.parse_string(JSON.stringify(p.to_dict())))
	return out


func _copy_run(r: RunData) -> RunData:
	var out := RunData.new()
	out.from_dict(JSON.parse_string(JSON.stringify(r.to_dict())))
	out.status = r.status
	out.last_result = r.last_result.duplicate(true)
	return out


# The profile dictionary without the one flag the routes differ on.
func _drop_quick_flag(d: Variant) -> void:
	if d is Dictionary:
		(d as Dictionary).erase(StraightBackDown.FLAG_QUICK)
		for v: Variant in (d as Dictionary).values():
			_drop_quick_flag(v)


func test_the_death_stamps_the_recap_on_the_result() -> void:
	var s: Array = _first_death()
	var run: RunData = s[1]
	var recap: Dictionary = run.last_result["recap"]
	assert_int((recap["hits"] as Array).size()).is_equal(1)
	assert_str(str((recap["hits"] as Array)[0]["src"])).is_equal("cellar_grunt")


func test_straight_back_down_starts_the_next_night_on_the_map() -> void:
	var s: Array = _first_death()
	var profile: ProfileData = s[0]
	var dead: RunData = s[1]
	var flow: RunFlow = _flow(profile, dead)
	var sbd := StraightBackDown.new(_db, profile, _reg)
	assert_bool(sbd.available(dead)).is_true()
	var night: Dictionary = sbd.start(flow, dead, _rng(VISIT_SEED), flow.env.streams())
	assert_bool(night.get("started", false)).is_true()
	var run: RunData = flow.env.run()
	assert_int(run.run_id).is_equal(2)
	assert_bool(run.is_active()).is_true()
	assert_str(String(run.phase)).is_equal(String(RunData.PHASE_ON_MAP))
	# Last night's Tale is kept.
	assert_str(run.tale_id).is_equal(dead.tale_id)
	assert_str(str(night["tale_id"])).is_equal(dead.tale_id)
	# The die was thrown and stands; its row is the run's Fortune.
	assert_int(run.fortune_value).is_equal(int((night["fortune"] as Dictionary)["row"]))
	assert_bool(profile.fortune.has(FortuneSession.PENDING)).is_false()
	assert_bool(StraightBackDown.was_quick(profile)).is_true()
	assert_bool(profile.tavern.get("visit", 0) == -1).is_true()


func test_both_routes_leave_the_same_profile_and_start_the_same_night() -> void:
	var s: Array = _first_death()
	var p_tavern: ProfileData = _copy_profile(s[0])
	var p_quick: ProfileData = _copy_profile(s[0])
	var r_tavern: RunData = _copy_run(s[1])
	var r_quick: RunData = _copy_run(s[1])
	var f_tavern: RunFlow = _flow(p_tavern, r_tavern)
	var f_quick: RunFlow = _flow(p_quick, r_quick)
	_tavern_route(f_tavern, p_tavern, r_tavern, r_tavern.tale_id)
	var night: Dictionary = StraightBackDown.new(_db, p_quick, _reg).start(f_quick, r_quick, _rng(VISIT_SEED), f_quick.env.streams())
	assert_bool(night.get("started", false)).is_true()
	assert_bool(StraightBackDown.was_quick(p_tavern)).is_false()
	assert_bool(StraightBackDown.was_quick(p_quick)).is_true()
	var a: Dictionary = p_tavern.to_dict()
	var b: Dictionary = p_quick.to_dict()
	_drop_quick_flag(a)
	_drop_quick_flag(b)
	assert_str(JSON.stringify(b, "", true)).is_equal(JSON.stringify(a, "", true))
	var na: RunData = f_tavern.env.run()
	var nb: RunData = f_quick.env.run()
	for field: String in ["run_id", "run_seed", "tale_id", "background_id", "fortune_value", "fortune_result_id", "luck", "gold", "hp", "max_hp", "weapon_id"]:
		assert_str(str(nb.get(field))).override_failure_message("run field %s differs" % field).is_equal(str(na.get(field)))
	assert_str(JSON.stringify(nb.consumables)).is_equal(JSON.stringify(na.consumables))


func test_the_embers_are_banked_once_on_the_quick_route() -> void:
	var s: Array = _first_death()
	var profile: ProfileData = s[0]
	var dead: RunData = s[1]
	var embers: int = profile.embers
	var flow: RunFlow = _flow(profile, dead)
	StraightBackDown.new(_db, profile, _reg).start(flow, dead, _rng(VISIT_SEED), flow.env.streams())
	assert_int(profile.embers).is_equal(embers)
	assert_int(int(profile.get_flag("deaths_total", 0))).is_equal(1)
	assert_str(str(profile.get_flag("last_run.killer", ""))).is_equal("cellar_grunt")


func test_stakes_and_keepsake_are_carried_when_the_profile_has_them() -> void:
	var s: Array = _first_death()
	var profile: ProfileData = s[0]
	profile.tavern["last_stakes"] = {"id": "double"}
	profile.tavern["last_keepsake_id"] = "lucky_button"
	var flow: RunFlow = _flow(profile, s[1])
	var sbd := StraightBackDown.new(_db, profile, _reg)
	sbd.settle_night(flow, s[1])
	# Up to the cellar door only: what the keepsake does at start_run is the
	# bonds lane's to test.
	var night: Dictionary = sbd.prepare((s[1] as RunData).tale_id, _rng(VISIT_SEED))
	var options: Dictionary = night["options"]
	assert_dict(options["stakes"]).is_equal({"id": "double"})
	assert_str(str(options["keepsake_id"])).is_equal("lucky_button")


func test_quick_night_carries_the_chosen_keepsake_and_chalked_stakes_like_the_door() -> void:
	# Arrange: a profile that owns and chose Ysolde's die and has the board open and chalked.
	var s: Array = _first_death()
	var base: ProfileData = s[0]
	base.legacy["stories_completed"] = 1
	var book := BondBook.new(_db, base)
	book.give("ysoldes_bone_die")
	book.choose("ysoldes_bone_die")
	base.tavern[StakesBoard.TAVERN_KEY] = {"champions": 1}
	var p_tavern: ProfileData = _copy_profile(base)
	var p_quick: ProfileData = _copy_profile(base)
	var f_tavern: RunFlow = _flow(p_tavern, _copy_run(s[1]))
	var f_quick: RunFlow = _flow(p_quick, _copy_run(s[1]))
	# Act: the cellar door, and one press of Straight back down.
	_tavern_route(f_tavern, p_tavern, f_tavern.env.run(), (s[1] as RunData).tale_id)
	var night: Dictionary = StraightBackDown.new(_db, p_quick, _reg).start(f_quick, f_quick.env.run(), _rng(VISIT_SEED), f_quick.env.streams())
	# Assert: both nights carry the die and the wager, and agree on what it did.
	assert_bool(night.get("started", false)).is_true()
	assert_str(str((night["options"] as Dictionary)["keepsake_id"])).is_equal("ysoldes_bone_die")
	var door: RunData = f_tavern.env.run()
	var quick: RunData = f_quick.env.run()
	assert_str(str(Keepsakes.held(quick).get("id", ""))).is_equal("ysoldes_bone_die")
	assert_str(str(Keepsakes.held(door).get("id", ""))).is_equal("ysoldes_bone_die")
	assert_dict(Stakes.active(quick)).is_equal({"champions": 1})
	assert_dict(Stakes.active(quick)).is_equal(Stakes.active(door))
	assert_int(quick.luck).is_equal(door.luck)


func test_a_cellar_door_start_clears_the_quick_flag() -> void:
	var s: Array = _first_death()
	var profile: ProfileData = s[0]
	var flow: RunFlow = _flow(profile, s[1])
	StraightBackDown.new(_db, profile, _reg).start(flow, s[1], _rng(VISIT_SEED), flow.env.streams())
	assert_bool(StraightBackDown.was_quick(profile)).is_true()
	var second: RunData = flow.env.run()
	flow.player_died("cellar_grunt")
	_tavern_route(flow, profile, second)
	assert_bool(StraightBackDown.was_quick(profile)).is_false()
