extends GdUnitTestSuite
## Map routes (design/gdd/scorecard/map-routes.md): the branching lattice,
## the greedy and safe lanes, the fewer-hearths wager and the lane purse.
## Property tests run over the shipped data (res://data) on 200 seeds per
## act, so they cover the maps players see.

const SEEDS: int = 200
## Acceptance: share of rows 1 to 6 chambers with two or more ways down.
const MIN_BRANCHING: float = 0.8

var _db: GameDb


func _shipped() -> GameDb:
	if _db == null:
		_db = GameDb.new()
		_db.load_from_dir()
	return _db


func _gen() -> MapGenerator:
	return MapGenerator.new(_shipped())


static func _seed(s: int, act: int) -> int:
	return s * 104729 + act * 7


## Chambers of rows 1..last_row and how many of them have 2+ exits.
static func _exits(g: MapGraph, last_row: int) -> Vector2i:
	var total: int = 0
	var multi: int = 0
	for r: int in range(1, last_row + 1):
		for n: MapNode in g.row_nodes(r):
			total += 1
			if n.children.size() >= 2:
				multi += 1
	return Vector2i(multi, total)


# ------------------------------------------------------------ branching

func test_at_least_80_percent_of_chambers_branch_in_every_act() -> void:
	var gen := _gen()
	for act: int in [1, 2, 3]:
		var multi: int = 0
		var total: int = 0
		var worst: float = 1.0
		for s: int in SEEDS:
			var g: MapGraph = gen.generate(_seed(s, act), act)
			var e: Vector2i = _exits(g, 6)
			multi += e.x
			total += e.y
			if not g.used_fallback:
				worst = minf(worst, float(e.x) / float(e.y))
		var share: float = float(multi) / float(total)
		prints("act %d: %d of %d chambers branch (%.3f), worst map %.3f" % [act, multi, total, share, worst])
		assert_float(share).override_failure_message("act %d branching %.3f" % [act, share]).is_greater_equal(MIN_BRANCHING)
		assert_float(worst).override_failure_message("act %d worst map %.3f" % [act, worst]).is_greater_equal(MIN_BRANCHING)


func test_no_row_below_the_first_is_a_single_chamber_or_a_forced_corridor() -> void:
	var gen := _gen()
	for act: int in [1, 2, 3]:
		for s: int in SEEDS:
			var g: MapGraph = gen.generate(_seed(s, act), act)
			for r: int in range(1, 7):
				assert_int(g.row_nodes(r).size()).is_greater_equal(2)
				var branching: int = 0
				for n: MapNode in g.row_nodes(r):
					if n.children.size() >= 2:
						branching += 1
				# Every row offers at least one real fork.
				assert_int(branching).override_failure_message("act %d seed %d row %d has no fork" % [act, s, r]).is_greater_equal(1)


func test_every_map_is_valid_and_the_fallback_stays_rare() -> void:
	var gen := _gen()
	var fallbacks: int = 0
	for act: int in [1, 2, 3]:
		for s: int in SEEDS:
			var g: MapGraph = gen.generate(_seed(s, act), act)
			if g.used_fallback:
				fallbacks += 1
			var bad: PackedStringArray = gen.validate(g)
			assert_array(Array(bad)).override_failure_message("act %d seed %d: %s" % [act, s, bad]).is_empty()
			if not bad.is_empty():
				return
	prints("fallback maps: %d of %d" % [fallbacks, SEEDS * 3])
	assert_float(float(fallbacks) / float(SEEDS * 3)).is_less(0.01)


func test_edges_never_cross_and_fans_are_capped() -> void:
	var gen := _gen()
	for s: int in SEEDS:
		var g: MapGraph = gen.generate(_seed(s, 2), 2)
		for r: int in range(1, 7):
			var pairs: Array = g.edges().filter(func(e: Array) -> bool: return int(e[0]) == r)
			for a: Array in pairs:
				for b: Array in pairs:
					if int(a[1]) < int(b[1]):
						assert_int(int(a[2])).is_less_equal(int(b[2]))
			for n: MapNode in g.row_nodes(r + 1):
				assert_int(n.parents.size()).is_between(1, 3)
		for n: MapNode in g.all_nodes():
			if n.row <= 7:
				assert_int(n.children.size()).is_between(1, 3)


func test_lattice_split_gives_every_parent_a_fork_when_the_row_below_is_wider() -> void:
	var rng := RngStreams.new()
	rng.begin_run(5)
	for k: int in 50:
		var split: Array[int] = MapGenerator.lattice_split(3, 4, 3, rng)
		assert_array(split).is_equal([1, 1, 1])
		var even: Array[int] = MapGenerator.lattice_split(4, 4, 3, rng)
		assert_int(even.count(1)).is_equal(3)
		assert_int(even.count(0)).is_equal(1)
		var wide: Array[int] = MapGenerator.lattice_split(2, 4, 3, rng)
		assert_int(wide[0] + wide[1]).is_equal(3)
		assert_int(maxi(wide[0], wide[1])).is_less_equal(2)


func test_lattice_edges_are_a_single_step_staircase() -> void:
	# Parents 0 and 2 fork, parent 1 goes straight down; 3 + 3 - 1 = 5 edges.
	assert_array(MapGenerator.lattice_edges([1, 0, 1] as Array[int], 3)).is_equal([[0, 0], [0, 1], [1, 1], [2, 1], [2, 2]])
	assert_array(MapGenerator.lattice_edges([1, 1, 1] as Array[int], 4)).is_equal([[0, 0], [0, 1], [1, 1], [1, 2], [2, 2], [2, 3]])


# ------------------------------------------------------------ lanes

func test_every_map_has_a_greedy_and_a_safe_lane_that_never_meet() -> void:
	var gen := _gen()
	for act: int in [1, 2, 3]:
		var elites: int = 0
		var lanes: int = 0
		for s: int in SEEDS:
			var g: MapGraph = gen.generate(_seed(s, act), act)
			if g.used_fallback:
				continue
			var greedy: Dictionary = RouteLanes.summary(g, RouteLanes.GREEDY)
			var safe: Dictionary = RouteLanes.summary(g, RouteLanes.SAFE)
			assert_bool(greedy.is_empty() or safe.is_empty()).override_failure_message("act %d seed %d lacks a lane" % [act, s]).is_false()
			if greedy.is_empty() or safe.is_empty():
				return
			lanes += 1
			elites += int(greedy["elites"])
			assert_int(int(greedy["elites"])).is_between(1, 2)
			assert_bool(bool(greedy["relic"])).is_true()
			assert_int(int(greedy["purse"])).is_greater(0)
			assert_int(int(safe["elites"])).is_equal(0)
			assert_int(int(safe["hearth"])).is_equal(1)
			assert_int(int(safe["merchant"])).is_equal(1)
			assert_int(int(safe["fights"])).is_greater_equal(1)
			# One chamber per lane row, on opposite edges of the row.
			var gn: Array = greedy["nodes"]
			var sn: Array = safe["nodes"]
			assert_int(gn.size()).is_equal(4)
			for i: int in gn.size():
				var a: MapNode = gn[i]
				var b: MapNode = sn[i]
				assert_int(a.row).is_equal(b.row)
				assert_int(absi(a.index - b.index)).is_equal(g.row_nodes(a.row).size() - 1)
			var end: MapNode = gn[gn.size() - 1]
			assert_str(String(end.type)).is_equal("treasure")
			assert_bool(bool(end.content.get(RouteLanes.KEY_LANE_END, false))).is_true()
		# The greedy lane is meaningfully riskier: about 1.5 elites a map.
		assert_float(float(elites) / float(lanes)).is_between(1.3, 1.8)


func test_greedy_side_varies_with_the_seed() -> void:
	var gen := _gen()
	var right: int = 0
	for s: int in 100:
		var g: MapGraph = gen.generate(_seed(s, 1), 1)
		var gn: Array[MapNode] = RouteLanes.lane_nodes(g, RouteLanes.GREEDY)
		if not gn.is_empty() and gn[0].index > 0:
			right += 1
	assert_int(right).is_between(30, 70)


func test_greedy_purses_follow_the_act_multiplier() -> void:
	var lanes := RouteLanes.new(_shipped())
	var base: int = lanes.purse_for(MapNode.FIGHT, 1)
	assert_int(base).is_greater(0)
	assert_int(lanes.purse_for(MapNode.FIGHT, 3)).is_equal(roundi(base * 2.0))
	assert_int(lanes.purse_for(MapNode.EVENT, 1)).is_equal(0)


func test_spaced_slots_never_touch() -> void:
	var rng := RngStreams.new()
	rng.begin_run(11)
	for k: int in 40:
		var two: Array[int] = RouteLanes.spaced_slots(3, 2, rng, &"map")
		assert_array(two).is_equal([0, 2])
		var one: Array[int] = RouteLanes.spaced_slots(3, 1, rng, &"map")
		assert_int(one.size()).is_equal(1)
	# Asking for more than fits clamps.
	assert_int(RouteLanes.spaced_slots(3, 5, rng, &"map").size()).is_equal(2)


# ------------------------------------------------------------ fewer hearths

func test_fewer_hearths_rank_one_removes_every_hearth_above_the_last_row() -> void:
	var gen := _gen()
	for s: int in 120:
		var g: MapGraph = gen.generate(_seed(s, 1), 1, {}, {"fewer_hearths": 1})
		for n: MapNode in g.all_nodes():
			if n.row < 7:
				assert_str(String(n.type)).is_not_equal("hearth")
		for n: MapNode in g.row_nodes(7):
			assert_str(String(n.type)).is_equal("hearth")
		assert_array(Array(gen.validate(g))).is_empty()


func test_fewer_hearths_rank_two_keeps_one_hearth_on_the_last_row() -> void:
	var gen := _gen()
	for s: int in 120:
		var g: MapGraph = gen.generate(_seed(s, 2), 2, {}, {"fewer_hearths": 2})
		var hearths: int = 0
		for n: MapNode in g.row_nodes(7):
			if n.type == MapNode.HEARTH:
				hearths += 1
		assert_int(hearths).is_equal(1)
		assert_array(Array(gen.validate(g))).is_empty()


func test_fewer_hearths_is_read_defensively() -> void:
	var gen := _gen()
	var plain: String = gen.generate(77, 1).signature()
	assert_str(gen.generate(77, 1, {}, {"fewer_hearths": "lots"}).signature()).is_equal(plain)
	assert_str(gen.generate(77, 1, {}, {"fewer_hearths": -3}).signature()).is_equal(plain)
	assert_str(gen.generate(77, 1, {}, {"fewer_hearths": null}).signature()).is_equal(plain)


# ------------------------------------------------------------ determinism

func test_the_same_seed_gives_the_same_lanes() -> void:
	for act: int in [1, 2, 3]:
		var a: String = MapGenerator.new(_shipped()).generate(4242, act).signature()
		var b: String = MapGenerator.new(_shipped()).generate(4242, act).signature()
		assert_str(a).is_equal(b)
		assert_str(a).contains("\"lane\":\"greedy\"")


# ------------------------------------------------------------ purse

func test_purse_is_due_on_a_cleared_room_and_not_on_a_lost_one() -> void:
	var state: Dictionary = {"kind": "fight", "purse": 14}
	assert_int(RouteLanes.purse_due(state, {})).is_equal(14)
	assert_int(RouteLanes.purse_due(state, {"cleared": false})).is_equal(0)
	assert_int(RouteLanes.purse_due({"kind": "treasure", "purse": 30}, {})).is_equal(30)
	assert_int(RouteLanes.purse_due({"kind": "fight"}, {})).is_equal(0)


func test_node_state_extras_copy_the_lane_keys() -> void:
	var n := MapNode.new(1, 4, 3)
	n.content = {"lane": "greedy", "purse": 22, "lane_end": true, "seed": 5}
	var state: Dictionary = {}
	RouteLanes.node_state_extras(n, state)
	assert_dict(state).is_equal({"lane": "greedy", "purse": 22, "lane_end": true})


func test_paid_toast_is_taken_once() -> void:
	var run := RunData.new()
	run.run_flags[RouteLanes.FLAG_PAID] = 21
	assert_str(RouteLanes.take_paid_toast(run, "Purse +{gold} gold")).is_equal("Purse +21 gold")
	assert_str(RouteLanes.take_paid_toast(run, "Purse +{gold} gold")).is_equal("")
