extends GdUnitTestSuite
## A Tale's elite slot reaches the room (tales.md "The Drowned Choir": the
## first Act 2 Elite node uses the Hollow Cantor instead of the Siren Matron).
## RunFlow reads [method TaleRules.elite_override] into node_state.elite_id
## for the first Elite of the act only, and [WavePlanner] spawns that elite.

const SEED: int = 424242
const TALE: String = "drowned_choir"
const TALE_ELITE: String = "hollow_cantor"
const TALE_ACT: int = 2
## Seeds tried (in order, from [constant SEED]) for a map with two Elites.
const SEED_TRIES: int = 40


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


## A run in [param act] under [param tale_id] whose map has at least
## [param min_elites] Elite nodes: [flow, env, elite nodes].
func _run_with_elites(tale_id: String, act: int, min_elites: int) -> Array:
	for i: int in SEED_TRIES:
		var env := FakeEnv.new(VeteranTestData.db())
		var flow := RunFlow.new()
		flow.use_env(env)
		flow.start_run({"seed": SEED + i, "background_id": "brawler", "tale_id": tale_id})
		env.run().act = act
		var elites: Array[MapNode] = []
		for n: MapNode in flow.graph_for(env.run(), act).all_nodes():
			if n.type == MapNode.ELITE:
				elites.append(n)
		if elites.size() >= min_elites:
			return [flow, env, elites]
	return []


func _enter(flow: RunFlow, env: FakeEnv, visited: Array[MapNode]) -> Dictionary:
	var ids: Array[String] = []
	for n: MapNode in visited:
		ids.append(n.id())
	env.run().visited = ids
	return flow._node_state(env.run(), visited[visited.size() - 1])


func test_drowned_choir_names_the_hollow_cantor_for_the_first_act_2_elite() -> void:
	var s: Array = _run_with_elites(TALE, TALE_ACT, 1)
	assert_array(s).is_not_empty()
	var elites: Array[MapNode] = s[2]
	var state: Dictionary = _enter(s[0], s[1], [elites[0]])
	assert_str(str(state.get("elite_id", ""))).is_equal(TALE_ELITE)


func test_the_room_planned_from_that_node_spawns_the_hollow_cantor() -> void:
	var s: Array = _run_with_elites(TALE, TALE_ACT, 1)
	assert_array(s).is_not_empty()
	var elites: Array[MapNode] = s[2]
	var state: Dictionary = _enter(s[0], s[1], [elites[0]])
	var room: Dictionary = VeteranTestData.fight_room(TALE_ACT, "elite", "siren_matron")
	for seed_i: int in 20:
		var planner := WavePlanner.new(VeteranTestData.db(), VeteranTestData.streams(SEED + seed_i))
		var waves: Array[Dictionary] = planner.plan(room, {"act": TALE_ACT, "row": elites[0].row, "tale_id": TALE, "elite_id": str(state.get("elite_id", ""))})
		assert_str(str(waves[0]["spawns"][0]["enemy_id"])).is_equal(TALE_ELITE)


func test_the_second_act_2_elite_goes_back_to_the_pool() -> void:
	var s: Array = _run_with_elites(TALE, TALE_ACT, 2)
	assert_array(s).is_not_empty()
	var elites: Array[MapNode] = s[2]
	var state: Dictionary = _enter(s[0], s[1], [elites[0], elites[1]])
	assert_bool(state.has("elite_id")).is_false()


func test_no_tale_and_other_acts_force_no_elite() -> void:
	var plain: Array = _run_with_elites("", TALE_ACT, 1)
	assert_array(plain).is_not_empty()
	var plain_elites: Array[MapNode] = plain[2]
	assert_bool(_enter(plain[0], plain[1], [plain_elites[0]]).has("elite_id")).is_false()
	var act1: Array = _run_with_elites(TALE, 1, 1)
	assert_array(act1).is_not_empty()
	var act1_elites: Array[MapNode] = act1[2]
	assert_bool(_enter(act1[0], act1[1], [act1_elites[0]]).has("elite_id")).is_false()
