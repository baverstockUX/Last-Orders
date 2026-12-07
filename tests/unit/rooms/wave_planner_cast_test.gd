extends GdUnitTestSuite
## WavePlanner casts, guests and the per-act budget curve
## (design/gdd/scorecard/map-routes.md "Variety" and "Difficulty curve").

const CASTS: Array = [
	{"id": "rats", "name": "Rats", "weight": 1, "weights": {"rat_swarm": 4.0, "cellar_grunt": 0.0}},
	{"id": "wet", "name": "Wet", "weight": 1, "weights": {},
		"guests": {"drowned_thrall": {"cost": 4, "weight": 10, "min_row": 3}, "ghost_of_nothing": {"cost": 2, "weight": 5}}},
]


func _db(with_encounters: bool = true) -> GameDb:
	var enemies: Array = []
	for id: String in ["cellar_grunt", "rat_swarm", "cellar_archer"]:
		enemies.append(DataFactory.make_enemy({"id": id, "act": 1}))
	enemies.append(DataFactory.make_enemy({"id": "drowned_thrall", "act": 2}))
	var files: Dictionary = {
		"enemies.json": DataFactory.envelope("enemies", enemies),
		"balance/rooms.json": DataFactory.balance_file("rooms", {
			"budget_base": 8, "budget_per_row": 2, "wave_count_min_budget": {"two": 8, "three": 14},
			"wave_shares": {"1": [1.0], "2": [0.45, 0.55], "3": [0.30, 0.33, 0.37]},
			"max_ranged_per_wave": 2,
			"pools": {"1": {"cellar_grunt": {"cost": 2, "weight": 40}, "rat_swarm": {"cost": 3, "weight": 25},
				"cellar_archer": {"cost": 2, "weight": 25, "ranged": true}}},
		}),
	}
	if with_encounters:
		files["balance/encounters.json"] = DataFactory.balance_file("encounters", {
			"casts": {"1": CASTS}, "row_budget": {"1": [6, 9, 12]}, "three_wave_budget": {"1": 12}})
	return DataFactory.db(files)


func _planner(db: GameDb, run_seed: int = 3) -> WavePlanner:
	var s := RngStreams.new()
	s.begin_run(run_seed)
	return WavePlanner.new(db, s)


func _room() -> Dictionary:
	return {"id": "r", "act": 1, "kind": "fight", "tags": [], "waves": [{"delay_s": 0.0, "spawns": [{"enemy_id": "cellar_grunt", "spawn_point": "1"}]}]}


func _ids(waves: Array[Dictionary]) -> Array:
	var out: Array = []
	for w: Dictionary in waves:
		for s: Dictionary in w["spawns"]:
			out.append(s["enemy_id"])
	return out


func test_cast_weights_multiply_the_pool_and_zero_removes_an_enemy() -> void:
	var p := _planner(_db())
	var pool: Array[Dictionary] = p.apply_cast(p.pool_for(1, []), CASTS[0], 1)
	var by_id: Dictionary = {}
	for e: Dictionary in pool:
		by_id[e["id"]] = e["weight"]
	assert_bool(by_id.has("cellar_grunt")).is_false()
	assert_float(float(by_id["rat_swarm"])).is_equal(100.0)
	assert_float(float(by_id["cellar_archer"])).is_equal(25.0)


func test_guests_join_from_their_row_and_unknown_ids_are_skipped() -> void:
	var p := _planner(_db())
	var early: Array = p.apply_cast(p.pool_for(1, []), CASTS[1], 2).map(func(e: Dictionary) -> String: return e["id"])
	var deep: Array = p.apply_cast(p.pool_for(1, []), CASTS[1], 3).map(func(e: Dictionary) -> String: return e["id"])
	assert_bool(early.has("drowned_thrall")).is_false()
	assert_bool(deep.has("drowned_thrall")).is_true()
	assert_bool(deep.has("ghost_of_nothing")).is_false()


func test_a_cast_shapes_the_whole_room() -> void:
	var p := _planner(_db())
	var ids: Array = _ids(p.plan(_room(), {"act": 1, "row": 3, "cast": "rats"}))
	assert_array(ids).is_not_empty()
	assert_bool(ids.has("cellar_grunt")).is_false()


func test_cast_draw_depends_only_on_run_seed_and_act() -> void:
	var db := _db()
	var a: Dictionary = WavePlanner.cast_for(db, 99, 1)
	for i: int in 5:
		assert_str(str(WavePlanner.cast_for(db, 99, 1)["id"])).is_equal(str(a["id"]))
	assert_dict(WavePlanner.cast_for(db, 99, 2)).is_empty()
	var seen: Dictionary = {}
	for s: int in 60:
		seen[str(WavePlanner.cast_for(db, s, 1)["id"])] = true
	assert_int(seen.size()).is_equal(2)


func test_planning_does_not_move_with_the_cast_lookup() -> void:
	# The cast comes from a private generator: two planners on the same streams
	# plan the same room, and an explicit cast equal to the drawn one matches.
	var db := _db()
	var drawn: String = str(WavePlanner.cast_for(db, 3, 1)["id"])
	var a: Array = _ids(_planner(db).plan(_room(), {"act": 1, "row": 3}))
	var b: Array = _ids(_planner(db).plan(_room(), {"act": 1, "row": 3, "cast": drawn}))
	assert_array(a).is_equal(b)


func test_budget_curve_replaces_f1_where_listed() -> void:
	var p := _planner(_db())
	assert_int(p.row_budget(1, 1)).is_equal(6)
	assert_int(p.row_budget(1, 3)).is_equal(12)
	# Past the curve's end the last value holds.
	assert_int(p.row_budget(1, 6)).is_equal(12)
	# Other acts keep F1: 8 + 2 x (row - 1).
	assert_int(p.row_budget(2, 4)).is_equal(14)
	assert_int(p.three_wave_budget(1)).is_equal(12)
	assert_int(p.three_wave_budget(2)).is_equal(14)


func test_three_waves_start_at_the_act_threshold() -> void:
	var p := _planner(_db())
	assert_int(p.plan(_room(), {"act": 1, "row": 3, "cast": "wet"}).size()).is_equal(3)
	assert_int(p.plan(_room(), {"act": 1, "row": 2, "cast": "wet"}).size()).is_equal(2)


func test_without_the_encounters_section_the_planner_is_unchanged() -> void:
	var p := _planner(_db(false))
	assert_dict(WavePlanner.cast_for(_db(false), 5, 1)).is_empty()
	assert_int(p.row_budget(1, 3)).is_equal(12)
	assert_int(p.three_wave_budget(1)).is_equal(14)
	assert_array(_ids(p.plan(_room(), {"act": 1, "row": 2}))).is_not_empty()
