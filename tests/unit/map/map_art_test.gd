extends GdUnitTestSuite
## MapArt: the sheet layouts of the cutaway's pixel art (regions inside their
## sheets, fallbacks for unknown kinds), flame timing, and that the shipped
## sheets match the sizes the code expects (gen_map_art.py and map_art.gd
## must agree).


func _inside(r: Rect2i, sheet: Vector2i) -> bool:
	return r.position.x >= 0 and r.position.y >= 0 and r.end.x <= sheet.x and r.end.y <= sheet.y


func test_prop_regions_tile_the_chamber_sheet() -> void:
	var sheet := Vector2i(MapArt.PROP_SIZE.x * MapArt.PROP_KINDS.size(), MapArt.PROP_SIZE.y * 3)
	var seen: Dictionary = {}
	for kind: StringName in MapArt.PROP_KINDS:
		for look: MapArt.Look in [MapArt.Look.LIT, MapArt.Look.SPENT, MapArt.Look.GHOST]:
			var r: Rect2i = MapArt.prop_region(kind, look)
			assert_vector(Vector2(r.size)).is_equal(Vector2(MapArt.PROP_SIZE))
			assert_bool(_inside(r, sheet)).is_true()
			assert_bool(seen.has(r.position)).is_false()
			seen[r.position] = true


func test_boss_and_final_regions_use_their_own_sheets() -> void:
	for look: MapArt.Look in [MapArt.Look.LIT, MapArt.Look.SPENT, MapArt.Look.GHOST]:
		var lair: Rect2i = MapArt.prop_region(&"boss", look)
		assert_vector(Vector2(lair.size)).is_equal(Vector2(MapArt.LAIR_SIZE))
		assert_bool(_inside(lair, Vector2i(MapArt.LAIR_SIZE.x * 3, MapArt.LAIR_SIZE.y))).is_true()
		var fin: Rect2i = MapArt.prop_region(&"final", look)
		assert_vector(Vector2(fin.size)).is_equal(Vector2(MapArt.FINAL_SIZE))
		assert_bool(_inside(fin, Vector2i(MapArt.FINAL_SIZE.x * 3, MapArt.FINAL_SIZE.y))).is_true()
	assert_vector(Vector2(MapArt.prop_size(&"boss"))).is_equal(Vector2(MapArt.LAIR_SIZE))
	assert_vector(Vector2(MapArt.prop_size(&"final"))).is_equal(Vector2(MapArt.FINAL_SIZE))
	assert_vector(Vector2(MapArt.prop_size(&"hearth"))).is_equal(Vector2(MapArt.PROP_SIZE))


func test_unknown_kinds_fall_back() -> void:
	assert_bool(MapArt.prop_region(&"nope", MapArt.Look.LIT).has_area()).is_false()
	assert_bool(MapArt.mark_region(&"nope").has_area()).is_false()
	assert_bool(MapArt.icon_region(&"nope") == MapArt.icon_region(&"unknown")).is_true()
	assert_bool(MapArt.reward_region(&"nope") == MapArt.reward_region(&"loot")).is_true()
	assert_bool(MapArt.vignette_region(&"nope") == MapArt.vignette_region(&"unknown")).is_true()


func test_every_chamber_type_has_an_icon_and_a_vignette_of_its_own() -> void:
	var icons: Dictionary = {}
	var vigs: Dictionary = {}
	for t: StringName in MapNode.TYPES:
		assert_bool(MapArt.ICON_KINDS.has(t)).is_true()
		assert_bool(MapArt.VIGNETTE_KINDS.has(t)).is_true()
		icons[MapArt.icon_region(t).position] = true
		vigs[MapArt.vignette_region(t).position] = true
	assert_int(icons.size()).is_equal(MapNode.TYPES.size())
	assert_int(vigs.size()).is_equal(MapNode.TYPES.size())


func test_marks_fit_their_cells() -> void:
	for name: StringName in MapArt.MARK_ORDER:
		var r: Rect2i = MapArt.mark_region(name)
		assert_bool(r.has_area()).is_true()
		assert_int(r.size.x).is_less_equal(MapArt.MARK_CELL)
		assert_int(r.size.y).is_less_equal(MapArt.MARK_CELL)
		assert_int(r.position.x % MapArt.MARK_CELL).is_equal(0)


func test_flame_frames_advance_and_wrap() -> void:
	var fps: float = 10.0
	var frames: int = MapArt.FLAME_FRAMES[MapArt.CAMPFIRE].z
	assert_int(MapArt.flame_frame(MapArt.CAMPFIRE, 0.0, fps)).is_equal(0)
	assert_int(MapArt.flame_frame(MapArt.CAMPFIRE, 1.0 / fps * 1.5, fps)).is_equal(1)
	assert_int(MapArt.flame_frame(MapArt.CAMPFIRE, float(frames) / fps + 0.01, fps)).is_equal(0)
	assert_int(MapArt.flame_frame(MapArt.CAMPFIRE, -0.05, fps)).is_equal(frames - 1)
	# An out-of-range strip clamps to the last one instead of failing.
	var last: int = MapArt.FLAME_FRAMES.size() - 1
	assert_int(MapArt.flame_frame(99, 0.25, fps)).is_equal(MapArt.flame_frame(last, 0.25, fps))


func test_prop_origin_stands_on_whole_pixels() -> void:
	var o: Vector2 = MapArt.prop_origin(Vector2(100.4, 50.0), Vector2i(7, 9))
	assert_vector(o).is_equal(Vector2(97, 41))
	assert_vector(MapArt.prop_origin(Vector2(100, 50), MapArt.PROP_SIZE)).is_equal(Vector2(100 - MapArt.PROP_SIZE.x / 2, 50 - MapArt.PROP_SIZE.y))


func test_act_index_clamps_to_the_three_acts() -> void:
	assert_int(MapArt.act_index(0)).is_equal(0)
	assert_int(MapArt.act_index(2)).is_equal(1)
	assert_int(MapArt.act_index(7)).is_equal(2)


func test_sign_text_areas_sit_inside_their_boards() -> void:
	assert_bool(_inside(MapArt.SIGN_TEXT, MapArt.SIGN_SIZE)).is_true()
	assert_bool(_inside(MapArt.CARD_TEXT, MapArt.CARD_SIZE)).is_true()


func test_shipped_sheets_match_the_layout() -> void:
	for act: int in [1, 2, 3]:
		assert_vector(MapArt.sign_texture(act).get_size()).is_equal(Vector2(MapArt.SIGN_SIZE))
		assert_vector(MapArt.sign_texture(act, true).get_size()).is_equal(Vector2(MapArt.CARD_SIZE))
		assert_vector(MapArt.vignette_sheet(act).get_size()).is_equal(
			Vector2(MapArt.VIGNETTE_SIZE.x * MapArt.VIGNETTE_KINDS.size(), MapArt.VIGNETTE_SIZE.y))
	var icon: AtlasTexture = MapArt.icon_texture(&"fight")
	assert_vector(icon.atlas.get_size()).is_equal(Vector2(MapArt.ICON_SIZE.x * MapArt.ICON_KINDS.size(), MapArt.ICON_SIZE.y))
	var pip: AtlasTexture = MapArt.reward_texture(&"xp")
	assert_vector(pip.atlas.get_size()).is_equal(Vector2(MapArt.REWARD_SIZE.x * MapArt.REWARD_KINDS.size(), MapArt.REWARD_SIZE.y))
