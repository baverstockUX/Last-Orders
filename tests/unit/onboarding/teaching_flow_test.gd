extends GdUnitTestSuite
## The run-flow rule for the teaching room (hud-and-menus.md rule 16a): the
## first Fight of a first night becomes the teaching room at node entry,
## and nothing about the rest of the night's seed moves. Proved by running
## the same seed twice, once for a newcomer and once for a player who has
## done the lesson: the map, the random streams after entering the node and
## the node's own state (bar the room) are identical.

const SEED: int = 4815162342
const TEACH_ROOM: String = "teach_room"
const MAX_RUNS: int = 3


class FakeEnv:
	extends RunFlowEnv
	var _db: GameDb
	var _reg := EffectRegistry.new()
	var _streams := RngStreams.new()
	var _profile := ProfileData.new()
	var _run := RunData.new()
	var routes: Array[StringName] = []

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

	func route(id: StringName) -> bool:
		routes.append(id)
		return true

	func is_built(_id: StringName) -> bool:
		return false

	func emit(_signal_name: StringName, _args: Array = []) -> void:
		pass


static func _db() -> GameDb:
	var files: Dictionary = RunFixture.files()
	(files["rooms.json"]["rooms"] as Array).append({
		"id": TEACH_ROOM, "act": 1, "kind": "teaching", "weight": 0, "tags": [], "grid": ["#P......D#"]})
	files["balance/onboarding.json"] = DataFactory.balance_file("onboarding", {
		"max_runs": MAX_RUNS, "tips": [], "teaching": {"enabled": true, "room_id": TEACH_ROOM, "steps": []}})
	var reg := EffectRegistry.new()
	BuildEffects.register(reg)
	return DataFactory.db(files, reg)


# A started run; [param prepare] edits the profile before the night starts.
func _night(prepare: Callable = Callable()) -> Array:
	var env := FakeEnv.new(_db())
	if prepare.is_valid():
		prepare.call(env.profile())
	var flow := RunFlow.new()
	flow.use_env(env)
	flow.start_run({"seed": SEED, "background_id": "brawler", "tale_id": ""})
	return [flow, env]


static func _done(profile: ProfileData) -> void:
	TeachingModel.finish(profile.onboarding, TeachingModel.OPEN_CORE)


static func _map(flow: RunFlow) -> Array:
	var out: Array = []
	for n: MapNode in flow.current_graph().all_nodes():
		out.append(n.to_dict())
	return out


func _enter_first(flow: RunFlow) -> String:
	var id: String = flow.reachable_nodes()[0].id()
	flow.choose_node(id)
	return id


func test_the_first_fight_of_a_first_night_is_the_teaching_room() -> void:
	var s: Array = _night()
	var env: FakeEnv = s[1]
	_enter_first(s[0])
	var state: Dictionary = env.run().node_state
	assert_str(str(state["room_id"])).is_equal(TEACH_ROOM)
	assert_bool(bool(state.get(TeachingModel.STATE_KEY, false))).is_true()
	assert_str(str(state["kind"])).is_equal("fight")
	assert_that(env.routes[-1]).is_equal(&"combat_room")


func test_the_lesson_leaves_the_seed_of_the_night_alone() -> void:
	var newcomer: Array = _night()
	var taught: Array = _night(_done)
	var env_a: FakeEnv = newcomer[1]
	var env_b: FakeEnv = taught[1]
	# The same map, room for room and seed for seed.
	assert_array(_map(newcomer[0])).is_equal(_map(taught[0]))
	assert_str(_enter_first(newcomer[0])).is_equal(_enter_first(taught[0]))
	# Entering the node drew nothing extra from any stream.
	assert_dict(env_a.streams().get_state()).is_equal(env_b.streams().get_state())
	assert_dict(env_a.run().rng).is_equal(env_b.run().rng)
	# The node state differs only by the room.
	var a: Dictionary = env_a.run().node_state.duplicate(true)
	var b: Dictionary = env_b.run().node_state.duplicate(true)
	assert_str(str(b["room_id"])).is_not_equal(TEACH_ROOM)
	for k: String in ["room_id", TeachingModel.STATE_KEY, "flipped", "recap_room_ms"]:  # recap_room_ms is a clock stamp, not a seed
		a.erase(k)
		b.erase(k)
	assert_dict(a).is_equal(b)
	# Leaving the lesson and walking on: the map and the streams still match
	# a night where that first node gave nothing.
	(newcomer[0] as RunFlow).complete_node({"cleared": false, "teaching": true})
	(taught[0] as RunFlow).complete_node({"cleared": false})
	assert_array(_map(newcomer[0])).is_equal(_map(taught[0]))
	assert_dict(env_a.streams().get_state()).is_equal(env_b.streams().get_state())


func test_the_lesson_pays_nothing() -> void:
	var s: Array = _night()
	var env: FakeEnv = s[1]
	_enter_first(s[0])
	(s[0] as RunFlow).complete_node({"cleared": false, "teaching": true})
	assert_int(env.run().xp).is_equal(0)
	assert_int(env.run().embers_pending).is_equal(0)
	assert_that(env.routes[-1]).is_equal(&"run_map")


func test_the_scripted_first_fight_moves_to_the_next_fight_once() -> void:
	var s: Array = _night()
	var flow: RunFlow = s[0]
	var env: FakeEnv = s[1]
	_enter_first(flow)
	assert_bool(env.run().node_state.has("first_room")).is_false()
	flow.complete_node({"cleared": false, "teaching": true})
	var given: int = 0
	var fights: int = 0
	# Walk down the act; the first Fight met after the lesson is scripted.
	while given == 0 and not flow.reachable_nodes().is_empty():
		var next: MapNode = null
		for n: MapNode in flow.reachable_nodes():
			if n.type == MapNode.FIGHT:
				next = n
		if next == null:
			next = flow.reachable_nodes()[0]
		if next.type == MapNode.BOSS:
			break
		flow.choose_node(next.id())
		if next.type == MapNode.FIGHT:
			fights += 1
			given += 1 if bool(env.run().node_state.get("first_room", false)) else 0
			assert_bool(env.run().node_state.has(TeachingModel.STATE_KEY)).is_false()
		flow.complete_node({"cleared": true})
		while not flow.pending_choice().is_empty():
			break
	if fights > 0:
		assert_int(given).is_equal(1)
		assert_bool(bool(env.run().run_flags.get(TeachingModel.FLAG_FIRST_FIGHT, false))).is_true()


func test_no_lesson_with_tips_off() -> void:
	var s: Array = _night(func(p: ProfileData) -> void: p.set_setting("tips", false))
	_enter_first(s[0])
	assert_str(str((s[1] as FakeEnv).run().node_state["room_id"])).is_not_equal(TEACH_ROOM)


func test_no_lesson_after_the_first_nights() -> void:
	var s: Array = _night(func(p: ProfileData) -> void: p.set_flag("runs_started", MAX_RUNS))
	_enter_first(s[0])
	assert_str(str((s[1] as FakeEnv).run().node_state["room_id"])).is_not_equal(TEACH_ROOM)


func test_no_lesson_on_a_veteran_night() -> void:
	var env := FakeEnv.new(_db())
	var flow := RunFlow.new()
	flow.use_env(env)
	flow.start_run({"seed": SEED, "background_id": "brawler", "tale_id": "", "veteran": true})
	_enter_first(flow)
	assert_str(str(env.run().node_state["room_id"])).is_not_equal(TEACH_ROOM)


func test_the_teaching_room_is_in_no_room_pool() -> void:
	var db: GameDb = _db()
	var picker := RoomPicker.new(db, RngStreams.new())
	for kind: String in ["fight", "elite", "boss"]:
		for r: Dictionary in picker.eligible(1, kind):
			assert_str(str(r["id"])).is_not_equal(TEACH_ROOM)
