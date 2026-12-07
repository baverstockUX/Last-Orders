extends GdUnitTestSuite
## RoomLighting: where the lit top edges, drips and cobwebs go for a layout,
## the drip cycle, and the node itself (pools per candle, the hero pool
## resting at the room centre until a node joins the hero group).


## A layout from [param rows]: "#" solid, "=" one-way, "~" water, "." air.
static func _layout(rows: Array, lights: Array = []) -> RoomLayout:
	var l := RoomLayout.new()
	l.height = rows.size()
	l.width = str(rows[0]).length()
	for y: int in rows.size():
		for x: int in l.width:
			match str(rows[y])[x]:
				"#":
					l.cells[Vector2i(x, y)] = RoomLayout.TILE_SOLID
				"=":
					l.cells[Vector2i(x, y)] = RoomLayout.TILE_ONEWAY
				"~":
					l.cells[Vector2i(x, y)] = RoomLayout.TILE_WATER
	for c: Vector2i in lights:
		l.lights.append({"cell": c, "light_id": "candle"})
	return l


static func _tall() -> RoomLayout:
	return _layout([
		"##########",
		"#........#",
		"#........#",
		"#..==....#",
		"#........#",
		"#.....##.#",
		"#.....##.#",
		"##########",
	], [Vector2i(2, 6)])


func test_edges_follow_open_tops_and_planks() -> void:
	var runs: Array[Dictionary] = RoomLighting.edge_runs(_tall(), 2, 1)
	var rects: Array[Rect2] = []
	for r: Dictionary in runs:
		rects.append(r["rect"])
	assert_array(rects).contains_exactly_in_any_order([
		Rect2(48, 48, 32, 1),
		Rect2(96, 80, 32, 2),
		Rect2(16, 112, 80, 2),
		Rect2(128, 112, 16, 2),
	])
	assert_bool(runs[0]["oneway"]).is_true()


func test_edges_skip_the_ceiling_row_water_floors_and_zero_heights() -> void:
	var wet: RoomLayout = _layout([
		"....",
		".~~.",
		"####",
	])
	var rects: Array[Rect2] = []
	for r: Dictionary in RoomLighting.edge_runs(wet, 2, 1):
		rects.append(r["rect"])
	assert_array(rects).contains_exactly_in_any_order([Rect2(0, 32, 16, 2), Rect2(48, 32, 16, 2)])
	assert_array(RoomLighting.edge_runs(_tall(), 0, 0)).is_empty()


func test_drips_hang_from_stone_with_room_to_fall() -> void:
	var sites: Array[Dictionary] = RoomLighting.drip_sites(_tall(), 2, 3.0)
	assert_int(sites.size()).is_equal(2)
	for s: Dictionary in sites:
		var pos: Vector2 = s["pos"]
		assert_float(pos.y).is_equal(16.0)
		assert_float(pos.x).is_between(16.0, 144.0)
		assert_float(float(s["fall_px"])).is_greater_equal(48.0)
		assert_float(float(s["phase"])).is_between(0.0, 3.0)
	assert_array(RoomLighting.drip_sites(_tall(), 0, 3.0)).is_empty()
	assert_array(RoomLighting.drip_sites(_tall(), 2, 3.0)).is_equal(sites)


func test_drip_cycle_hangs_falls_and_goes() -> void:
	assert_float(RoomLighting.drip_offset(0.5, 4.0, 400.0, 100.0)).is_equal(0.0)
	assert_float(RoomLighting.drip_offset(2.1, 4.0, 400.0, 100.0)).is_equal_approx(2.0, 0.001)
	assert_float(RoomLighting.drip_offset(2.5, 4.0, 400.0, 100.0)).is_equal_approx(50.0, 0.001)
	assert_float(RoomLighting.drip_offset(3.5, 4.0, 400.0, 100.0)).is_equal(-1.0)
	assert_float(RoomLighting.drip_offset(6.5, 4.0, 400.0, 100.0)).is_equal_approx(50.0, 0.001)


func test_cobwebs_sit_in_upper_corners() -> void:
	var sites: Array[Dictionary] = RoomLighting.cobweb_sites(_tall(), 2)
	assert_int(sites.size()).is_equal(2)
	assert_dict(sites[0]).is_equal({"cell": Vector2i(1, 1), "flip": false})
	assert_dict(sites[1]).is_equal({"cell": Vector2i(8, 1), "flip": true})
	assert_array(RoomLighting.cobweb_sites(_tall(), 0)).is_empty()


func test_node_builds_a_pool_per_candle_and_rests_at_the_centre() -> void:
	var cfg := RoomLightingConfig.new({"hero": {"group": "lighting_test_nobody"}})
	var node: RoomLighting = auto_free(RoomLighting.new())
	add_child(node)
	node.setup(_tall(), 1, cfg)
	assert_int(node.pool_count()).is_equal(1)
	node._process(0.1)
	assert_object(node.hero()).is_null()
	var pool: Sprite2D = node.find_child("HeroPool", true, false) as Sprite2D
	assert_vector(pool.position).is_equal(Vector2(80, 64))


func test_hero_pool_follows_the_hero_group_on_whole_pixels() -> void:
	var cfg := RoomLightingConfig.new({"hero": {"group": "lighting_test_hero", "offset_px": [0, -24], "light_energy": 0.5}})
	var node: RoomLighting = auto_free(RoomLighting.new())
	add_child(node)
	node.setup(_tall(), 1, cfg)
	var hero: Node2D = auto_free(Node2D.new())
	hero.add_to_group(&"lighting_test_hero")
	add_child(hero)
	hero.position = Vector2(40.4, 100.6)
	node._process(0.1)
	assert_object(node.hero()).is_same(hero)
	var pool: Sprite2D = node.find_child("HeroPool", true, false) as Sprite2D
	assert_vector(pool.position).is_equal(Vector2(40, 77))
	var light: PointLight2D = node.find_child("HeroLight", true, false) as PointLight2D
	assert_object(light).is_not_null()
	assert_vector(light.position).is_equal(Vector2(40, 77))


func test_hero_with_its_own_light_gets_no_second() -> void:
	var cfg := RoomLightingConfig.new({"hero": {"group": "lighting_test_lit", "light_energy": 0.5}})
	var node: RoomLighting = auto_free(RoomLighting.new())
	add_child(node)
	node.setup(_tall(), 1, cfg)
	var hero: Node2D = auto_free(Node2D.new())
	hero.add_child(PointLight2D.new())
	hero.add_to_group(&"lighting_test_lit")
	add_child(hero)
	node._process(0.1)
	assert_object(node.find_child("HeroLight", true, false)).is_null()
