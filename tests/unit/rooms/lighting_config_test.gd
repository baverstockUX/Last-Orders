extends GdUnitTestSuite
## RoomLightingConfig and LightPoolTexture: parsing balance.rooms.lighting
## with fallbacks, the pool band radii, the stepped flicker and its Reduce
## flashing gate, and the value hierarchy (back wall < platform face <
## platform edge) for every act with the shipped tuning.

const CFG_PATH: String = "res://data/balance/rooms.json"
const RAMPS: Array[String] = ["M", "T", "V"]


static func _rooms() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CFG_PATH))
	return (parsed as Dictionary).get("rooms", {}) if parsed is Dictionary else {}


static func _shipped(settings: Dictionary = {}) -> RoomLightingConfig:
	return RoomLightingConfig.new(_rooms().get("lighting", {}), settings)


func test_empty_block_takes_every_fallback() -> void:
	var cfg := RoomLightingConfig.new()
	assert_float(cfg.plane_gain).is_equal(1.0)
	assert_int(cfg.edge_px).is_equal(2)
	assert_int(cfg.oneway_edge_px).is_equal(1)
	assert_int(cfg.pool_radius_px).is_equal(64)
	assert_int(cfg.hero_radius_px).is_equal(72)
	assert_str(String(cfg.hero_group)).is_equal("player")
	assert_array(cfg.bands).is_equal([0.4, 0.7, 1.0])
	assert_bool(cfg.flicker_enabled()).is_false()
	assert_int(cfg.drips_for(1)).is_equal(0)
	assert_int(cfg.cobwebs_for(1)).is_equal(0)
	assert_int(cfg.edge_colours(2).size()).is_equal(2)


func test_wrong_types_fall_back_and_numbers_are_clamped() -> void:
	var cfg := RoomLightingConfig.new({
		"plane": {"gain": "bright", "edge_px": 9, "edges": {"1": ["#zzzzzz"]}},
		"pool": {"colour": 12, "radius_px": 9000, "alpha": 4.0, "bands": [0.5, 1.0], "band_alpha": [1.0]},
		"hero": "none",
		"flicker": {"amount": 3.0, "hz": -2.0},
	})
	assert_float(cfg.plane_gain).is_equal(1.0)
	assert_int(cfg.edge_px).is_equal(2)
	assert_int(cfg.pool_radius_px).is_equal(160)
	assert_float(cfg.pool_alpha).is_equal(1.0)
	assert_bool(cfg.pool_colour.is_equal_approx(Color("#E07B23"))).is_true()
	assert_array(cfg.bands).is_equal([0.4, 0.7, 1.0])
	assert_int(cfg.band_alpha.size()).is_equal(cfg.bands.size())
	assert_int(cfg.hero_radius_px).is_equal(72)
	assert_float(cfg.flicker_amount).is_equal(0.5)
	assert_bool(cfg.flicker_enabled()).is_false()
	assert_bool(cfg.edge_colours(1)[0].is_equal_approx(Color("#F2CF8C"))).is_true()


func test_shipped_block_is_read() -> void:
	var cfg := _shipped()
	assert_float(cfg.plane_gain).is_greater(1.0)
	assert_int(cfg.bands.size()).is_between(2, 3)
	assert_bool(cfg.flicker_enabled()).is_true()
	assert_bool(cfg.pool_colour_for(2).is_equal_approx(cfg.pool_colour)).is_false()
	assert_bool(cfg.pool_colour_for(1).is_equal_approx(cfg.pool_colour)).is_true()
	assert_float(cfg.pool_alpha_for(1)).is_greater(0.0)


func test_band_radii_are_even_increasing_and_end_at_the_radius() -> void:
	assert_array(RoomLightingConfig.band_radii(64, [0.4, 0.7, 1.0])).is_equal(PackedInt32Array([26, 44, 64]))
	assert_array(RoomLightingConfig.band_radii(72, [0.4, 0.7, 1.0])).is_equal(PackedInt32Array([28, 50, 72]))
	assert_array(RoomLightingConfig.band_radii(65, [1.0])).is_equal(PackedInt32Array([64]))


func test_band_radii_put_disordered_fractions_in_order() -> void:
	var r: PackedInt32Array = RoomLightingConfig.band_radii(40, [0.9, 0.2, 5.0])
	assert_int(r.size()).is_equal(3)
	for i: int in range(1, r.size()):
		assert_int(r[i]).is_greater(r[i - 1])
	assert_int(r[r.size() - 1]).is_equal(40)
	assert_array(RoomLightingConfig.band_radii(40, [])).is_equal(PackedInt32Array([40]))


func test_pool_alpha_steps_down_in_bands_with_a_checker_ring() -> void:
	var radii := PackedInt32Array([24, 44, 64])
	var alphas: Array[float] = [1.0, 0.5, 0.25]
	assert_float(LightPoolTexture.alpha_at(5.0, true, radii, alphas, 6)).is_equal(1.0)
	assert_float(LightPoolTexture.alpha_at(20.0, false, radii, alphas, 6)).is_equal(1.0)
	assert_float(LightPoolTexture.alpha_at(20.0, true, radii, alphas, 6)).is_equal(0.5)
	assert_float(LightPoolTexture.alpha_at(30.0, true, radii, alphas, 6)).is_equal(0.5)
	assert_float(LightPoolTexture.alpha_at(60.0, true, radii, alphas, 6)).is_equal(0.0)
	assert_float(LightPoolTexture.alpha_at(60.0, false, radii, alphas, 6)).is_equal(0.25)
	assert_float(LightPoolTexture.alpha_at(64.0, false, radii, alphas, 6)).is_equal(0.0)


func test_pool_image_uses_only_the_band_alphas() -> void:
	var radii := PackedInt32Array([4, 8])
	var alphas: Array[float] = [1.0, 0.5]
	var img: Image = LightPoolTexture.paint(radii, alphas, 2)
	assert_int(img.get_width()).is_equal(16)
	var seen: Dictionary = {}
	for y: int in img.get_height():
		for x: int in img.get_width():
			seen[snappedf(img.get_pixel(x, y).a, 0.05)] = true
	var levels: Array = seen.keys()
	levels.sort()
	assert_array(levels).is_equal([0.0, 0.5, 1.0])
	assert_float(img.get_pixel(0, 0).a).is_equal(0.0)


func test_flicker_is_stepped_and_bounded() -> void:
	var cfg := RoomLightingConfig.new({"flicker": {"amount": 0.12, "hz": 0.8, "steps": 3}})
	var levels: Dictionary = {}
	for i: int in 400:
		var g: float = cfg.flicker_gain(i * 0.05, 1.3)
		assert_float(g).is_between(0.88 - 0.0001, 1.12 + 0.0001)
		levels[snappedf(g, 0.001)] = true
	assert_int(levels.size()).is_between(2, 7)


func test_reduce_flashing_holds_the_light_steady() -> void:
	var block: Dictionary = {"flicker": {"amount": 0.12, "hz": 0.8, "steps": 3}}
	for settings: Dictionary in [{"reduce_flashing": true}, {"photosensitivity": true}]:
		var cfg := RoomLightingConfig.new(block, settings)
		assert_bool(cfg.flicker_enabled()).is_false()
		for i: int in 40:
			assert_float(cfg.flicker_gain(i * 0.21, 0.4)).is_equal(1.0)
	assert_bool(RoomLightingConfig.new(block, {"reduce_motion": true}).flicker_enabled()).is_true()
	assert_bool(RoomLightingConfig.new(block, {"reduce_motion": true}).reduce_motion).is_true()


func test_value_hierarchy_holds_in_every_act() -> void:
	var cfg := _shipped()
	var shade: float = float(_rooms().get("parallax", {}).get("mid_shade", 1.0))
	for act: int in [1, 2, 3]:
		var tones: Dictionary = cfg.plane_tones(act, RAMPS[act - 1], shade)
		var wall: float = RoomPalette.luminance(tones["wall"])
		var face: float = RoomPalette.luminance(tones["face"])
		var edge: float = RoomPalette.luminance(tones["edge"])
		assert_float(face).override_failure_message("act %d: face %.3f not above wall %.3f" % [act, face, wall]).is_greater(wall)
		assert_float(edge).override_failure_message("act %d: edge %.3f not above face %.3f" % [act, edge, face]).is_greater(face)
		var cols: Array[Color] = cfg.edge_colours(act)
		assert_float(RoomPalette.luminance(cols[0])).is_greater_equal(RoomPalette.luminance(cols[1]))


func test_procedural_surface_bricks_sit_above_the_fill() -> void:
	for ramp_id: String in RAMPS:
		var img: Image = RoomTileset.paint_atlas(ramp_id)
		var top: float = _mean_luma(img, Rect2i(0, RoomTileset.ROW_TOP * 16 + 4, 128, 12))
		var fill: float = _mean_luma(img, Rect2i(0, RoomTileset.ROW_FILL * 16 + 4, 128, 12))
		assert_float(top).override_failure_message("%s: surface %.3f not above fill %.3f" % [ramp_id, top, fill]).is_greater(fill)


static func _mean_luma(img: Image, r: Rect2i) -> float:
	var sum: float = 0.0
	for y: int in range(r.position.y, r.end.y):
		for x: int in range(r.position.x, r.end.x):
			sum += RoomPalette.luminance(img.get_pixel(x, y))
	return sum / float(r.size.x * r.size.y)
