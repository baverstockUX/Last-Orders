extends GdUnitTestSuite
## The scorecard readability lift in RoomLightingConfig (lighting.backdrop
## and lighting.characters), the character light and figure marking, and
## the room overlay's zoom-aware edge marks.

const CFG_PATH: String = "res://data/balance/rooms.json"


static func _rooms() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CFG_PATH))
	return (parsed as Dictionary).get("rooms", {}) if parsed is Dictionary else {}


func test_missing_blocks_are_neutral() -> void:
	var cfg := RoomLightingConfig.new()
	assert_float(cfg.far_gain_for(1)).is_equal(1.0)
	assert_float(cfg.mid_gain_for(2)).is_equal(1.0)
	assert_float(cfg.gloom_lift_for(3)).is_equal(0.0)
	assert_float(cfg.character_energy_for(1)).is_equal(0.0)
	assert_bool(cfg.lifted_tint(Color("#8a7fa6"), 1).is_equal_approx(Color("#8a7fa6"))).is_true()


func test_values_are_clamped_and_wrong_types_fall_back() -> void:
	var cfg := RoomLightingConfig.new({
		"backdrop": {"far_gain": {"1": 9.0, "2": "x"}, "mid_gain": {"1": 0.0}, "gloom_lift": {"1": 2.0}},
		"characters": {"light_energy": {"1": 5.0}, "boss_scale": -1, "light_layer": 99, "light_colour": 4},
	})
	assert_float(cfg.far_gain_for(1)).is_equal(3.0)
	assert_float(cfg.far_gain_for(2)).is_equal(1.0)
	assert_float(cfg.mid_gain_for(1)).is_equal(0.5)
	assert_float(cfg.gloom_lift_for(1)).is_equal(0.8)
	assert_float(cfg.character_energy_for(1)).is_equal(2.0)
	assert_float(cfg.character_energy_for(1, true)).is_equal(0.0)
	assert_int(cfg.character_layer).is_equal(20)
	assert_int(cfg.character_mask()).is_equal(1 << 19)
	assert_bool(cfg.character_colour.is_equal_approx(Color("#F4EDE1"))).is_true()


func test_legacy_reads_every_lift_as_neutral() -> void:
	var block: Dictionary = _rooms().get("lighting", {})
	var cfg := RoomLightingConfig.new(block, {"readability_legacy": true})
	for act: int in [1, 2, 3]:
		assert_float(cfg.far_gain_for(act)).is_equal(1.0)
		assert_float(cfg.gloom_lift_for(act)).is_equal(0.0)
		assert_float(cfg.character_energy_for(act)).is_equal(0.0)


func test_lifted_tint_moves_towards_white_and_stays_opaque() -> void:
	var cfg := RoomLightingConfig.new({"backdrop": {"gloom_lift": {"1": 0.5}}})
	var t: Color = cfg.lifted_tint(Color(0.4, 0.2, 0.6, 0.3), 1)
	assert_float(t.r).is_equal_approx(0.7, 0.0001)
	assert_float(t.g).is_equal_approx(0.6, 0.0001)
	assert_float(t.a).is_equal(1.0)


func test_shipped_lift_brightens_the_wall_within_the_value_cap() -> void:
	var rooms: Dictionary = _rooms()
	var cfg := RoomLightingConfig.new(rooms.get("lighting", {}))
	var parallax: Dictionary = rooms.get("parallax", {})
	for act: int in [1, 2, 3]:
		var tint := Color(str(rooms["ambience"][str(act)]["modulate"]))
		var before: float = float(parallax["far_shade"]) * RoomPalette.luminance(tint)
		var after: float = float(parallax["far_shade"]) * cfg.far_gain_for(act) * RoomPalette.luminance(cfg.lifted_tint(tint, act))
		# Act 1 wall about 0.06 measured before; the lift aims at 0.14 to 0.20.
		assert_float(after / before).is_between(2.0, 3.6)
		assert_float(cfg.character_energy_for(act)).is_greater(0.0)
	# The far layer must still sit below the play plane face (art bible 4.5).
	assert_float(float(parallax["far_shade"]) * cfg.far_gain_for(1)).is_less(1.5)


func test_mark_character_reaches_every_canvas_item() -> void:
	var root: Node2D = auto_free(Node2D.new())
	var child := Sprite2D.new()
	var grandchild := Polygon2D.new()
	var plain := Node.new()
	root.add_child(child)
	child.add_child(plain)
	plain.add_child(grandchild)
	RoomLighting.mark_character(root, 1 << 9)
	for ci: CanvasItem in [root, child, grandchild]:
		assert_int(ci.light_mask & (1 << 9)).is_equal(1 << 9)
		assert_int(ci.light_mask & 1).is_equal(1)


func test_character_light_only_lights_marked_figures() -> void:
	var layout := RoomLayout.new()
	layout.width = 4
	layout.height = 4
	var cfg := RoomLightingConfig.new({"characters": {"light_energy": {"1": 0.5}, "boss_scale": 0.5, "light_layer": 10}})
	var lighting: RoomLighting = auto_free(RoomLighting.new())
	lighting.setup(layout, 1, cfg)
	var light: DirectionalLight2D = lighting.add_character_light(true)
	assert_object(light).is_not_null()
	assert_float(light.energy).is_equal(0.25)
	assert_int(light.range_item_cull_mask).is_equal(1 << 9)
	assert_bool(light.shadow_enabled).is_false()
	var off: RoomLighting = auto_free(RoomLighting.new())
	off.setup(layout, 1, RoomLightingConfig.new())
	assert_object(off.add_character_light(false)).is_null()


func test_edge_point_accounts_for_zoom() -> void:
	var view := Vector2(640, 360)
	# 250 px right of centre: on screen at zoom 1, off it at zoom 1.5.
	var at1: Dictionary = RoomOverlay.edge_point(Vector2(350, 0), Vector2(100, 0), Vector2.ONE, view, 14.0)
	assert_bool(at1["on_screen"]).is_true()
	assert_vector(at1["pos"]).is_equal(Vector2(570, 180))
	var at15: Dictionary = RoomOverlay.edge_point(Vector2(350, 0), Vector2(100, 0), Vector2(1.5, 1.5), view, 14.0)
	assert_bool(at15["on_screen"]).is_false()
	assert_vector(at15["pos"]).is_equal(Vector2(640 - 14, 180))
	assert_vector(at15["dir"]).is_equal(Vector2.RIGHT)


func test_halo_parses_clamps_and_goes_quiet_in_legacy() -> void:
	var off := RoomLightingConfig.new()
	assert_float(off.halo_alpha_for()).is_equal(0.0)
	var cfg := RoomLightingConfig.new({"characters": {"halo": {"alpha": 3.0, "radius_px": 1, "bands": [0.5, 1.0], "band_alpha": [1.0, 0.4]}}})
	assert_float(cfg.halo_alpha_for()).is_equal(1.0)
	assert_int(cfg.halo_radius_px).is_equal(8)
	assert_array(cfg.halo_bands).is_equal([0.5, 1.0])
	var radii: PackedInt32Array = cfg.halo_band_radii()
	assert_int(radii[radii.size() - 1]).is_equal(8)
	var mismatched := RoomLightingConfig.new({"characters": {"halo": {"alpha": 0.5, "bands": [0.5, 1.0], "band_alpha": [1.0]}}})
	assert_int(mismatched.halo_bands.size()).is_equal(mismatched.halo_band_alpha.size())
	var shipped := RoomLightingConfig.new(_rooms().get("lighting", {}), {"readability_legacy": true})
	assert_float(shipped.halo_alpha_for()).is_equal(0.0)


func test_halo_scale_covers_the_body() -> void:
	assert_vector(RoomLighting.halo_scale(Vector2(24, 48), 36)).is_equal(Vector2(1, 1))
	var big: Vector2 = RoomLighting.halo_scale(Vector2(40, 120), 36)
	assert_float(big.y * 36.0).is_greater_equal(120.0 * 0.6)
	assert_float(big.x).is_greater_equal(big.y / 1.5 - 0.25)
	var wide: Vector2 = RoomLighting.halo_scale(Vector2(200, 20), 36)
	assert_float(wide.x).is_less_equal(wide.y * 1.5 + 0.25)


func test_halo_sits_behind_the_figure_and_skips_the_character_light() -> void:
	var layout := RoomLayout.new()
	var lighting: RoomLighting = auto_free(RoomLighting.new())
	lighting.setup(layout, 1, RoomLightingConfig.new({"characters": {"halo": {"alpha": 0.5}}}))
	var figure: Node2D = auto_free(Node2D.new())
	var halo: Sprite2D = lighting.add_halo(figure, Vector2(24, 48))
	assert_object(halo).is_not_null()
	assert_bool(halo.z_as_relative).is_false()
	assert_int(halo.z_index).is_less(0)
	assert_vector(halo.position).is_equal(Vector2(0, -24))
	RoomLighting.mark_character(figure, 1 << 9)
	assert_int(halo.light_mask & (1 << 9)).is_equal(0)
	assert_int(figure.light_mask & (1 << 9)).is_equal(1 << 9)
