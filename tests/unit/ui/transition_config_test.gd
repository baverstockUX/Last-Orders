extends GdUnitTestSuite
## TransitionConfig: which style a scene change gets (by destination and
## source), the fallbacks, and the Reduce motion and Reduce flashing gates.

const UI_JSON: String = "res://data/balance/ui.json"
const ROOMS: Array[StringName] = [&"combat_room", &"boss_room", &"event", &"merchant", &"hearth", &"treasure"]
const PLAIN: Array[StringName] = [&"title", &"tavern", &"run_results", &"ending", &"nowhere"]


func _fixture() -> TransitionConfig:
	return TransitionConfig.new({
		"frame_s": 0.05,
		"default_style": "fade",
		"routes": [
			{"to": ["a", "b"], "style": "door"},
			{"to": "c", "from": ["a"], "style": "stairs"},
			{"to": ["c"], "style": "ember"},
			{"to": ["d"], "style": "missing"},
		],
		"styles": {
			"door": {"shape": "door", "out_s": 0.3, "in_s": 0.4, "hold_s": 0.1, "cover": "INK", "trim": "OAK"},
			"stairs": {"shape": "stairs"},
			"ember": {"shape": "fade", "stepped": true, "cover": "HEARTH_3", "reduce_flashing_style": "fade"},
			"odd": {"shape": "spiral"},
		},
	})


func _shipped() -> TransitionConfig:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(UI_JSON))
	return TransitionConfig.new(parsed["ui"]["transitions"])


func test_route_picks_style_by_destination() -> void:
	var cfg := _fixture()
	assert_that(cfg.style_for(&"a")).is_equal(&"door")
	assert_that(cfg.style_for(&"b", &"anything")).is_equal(&"door")


func test_first_matching_route_wins_and_from_narrows() -> void:
	var cfg := _fixture()
	assert_that(cfg.style_for(&"c", &"a")).is_equal(&"stairs")
	assert_that(cfg.style_for(&"c", &"b")).is_equal(&"ember")
	assert_that(cfg.style_for(&"c")).is_equal(&"ember")


func test_unlisted_and_undefined_fall_back_to_fade() -> void:
	var cfg := _fixture()
	assert_that(cfg.style_for(&"zzz")).is_equal(TransitionConfig.FADE)
	assert_that(cfg.style_for(&"d")).is_equal(TransitionConfig.FADE)
	assert_that(TransitionConfig.new().style_for(&"a")).is_equal(TransitionConfig.FADE)
	assert_that(TransitionConfig.new("not a dictionary").style_for(&"a")).is_equal(TransitionConfig.FADE)


func test_reduce_motion_makes_everything_the_fade() -> void:
	var cfg := _fixture()
	for to: StringName in [&"a", &"b", &"c", &"d"]:
		assert_that(cfg.resolve(to, &"a", true, false)).is_equal(TransitionConfig.FADE)
		assert_that(cfg.resolve(to, &"a", true, true)).is_equal(TransitionConfig.FADE)


func test_reduce_flashing_swaps_only_styles_that_ask() -> void:
	var cfg := _fixture()
	assert_that(cfg.resolve(&"c", &"b", false, true)).is_equal(TransitionConfig.FADE)
	assert_that(cfg.resolve(&"c", &"b", false, false)).is_equal(&"ember")
	assert_that(cfg.resolve(&"a", &"", false, true)).is_equal(&"door")


func test_durations_fall_back_to_the_router_fade() -> void:
	var cfg := _fixture()
	assert_float(cfg.out_s(&"door", 0.25)).is_equal(0.3)
	assert_float(cfg.in_s(&"door", 0.25)).is_equal(0.4)
	assert_float(cfg.hold_s(&"door", 0.25)).is_equal(0.1)
	assert_float(cfg.out_s(&"stairs", 0.25)).is_equal(0.25)
	assert_float(cfg.in_s(TransitionConfig.FADE, 0.25)).is_equal(0.25)
	assert_float(cfg.hold_s(TransitionConfig.FADE, 0.25)).is_equal(0.0)


func test_zero_fade_turns_every_transition_off() -> void:
	var cfg := _fixture()
	assert_float(cfg.out_s(&"door", 0.0)).is_equal(0.0)
	assert_float(cfg.in_s(&"door", 0.0)).is_equal(0.0)
	assert_float(cfg.hold_s(&"door", 0.0)).is_equal(0.0)


func test_shape_and_stepping() -> void:
	var cfg := _fixture()
	assert_that(cfg.shape(&"door")).is_equal(TransitionMasks.SHAPE_DOOR)
	assert_that(cfg.shape(&"odd")).is_equal(TransitionMasks.SHAPE_FADE)
	assert_that(cfg.shape(TransitionConfig.FADE)).is_equal(TransitionMasks.SHAPE_FADE)
	assert_bool(cfg.stepped(&"door")).is_true()
	assert_bool(cfg.stepped(&"ember")).is_true()
	assert_bool(cfg.stepped(TransitionConfig.FADE)).is_false()
	assert_int(cfg.steps(0.3)).is_equal(6)


func test_colours_come_from_the_palette() -> void:
	var cfg := _fixture()
	assert_that(cfg.colour(&"door", "cover", Color.BLACK)).is_equal(UiPalette.INK)
	assert_that(cfg.colour(&"door", "trim", Color.BLACK)).is_equal(UiPalette.OAK)
	assert_that(cfg.colour(&"door", "accent", Color.RED)).is_equal(Color.RED)
	assert_that(TransitionConfig.palette_colour("BLACK", Color.RED)).is_equal(Color.BLACK)
	assert_that(TransitionConfig.palette_colour("NOT_A_COLOUR", Color.RED)).is_equal(Color.RED)


func test_cue_id_is_transition_plus_style() -> void:
	assert_that(TransitionConfig.cue_id(&"boss_door")).is_equal(&"transition_boss_door")
	assert_that(TransitionConfig.cue_id(TransitionConfig.FADE)).is_equal(&"transition_fade")


func test_shipped_routes_match_the_design() -> void:
	var cfg := _shipped()
	assert_that(cfg.style_for(&"combat_room", &"run_map")).is_equal(&"door")
	assert_that(cfg.style_for(&"boss_room", &"run_map")).is_equal(&"boss_door")
	assert_that(cfg.style_for(&"event", &"run_map")).is_equal(&"page")
	assert_that(cfg.style_for(&"merchant", &"run_map")).is_equal(&"shutter")
	assert_that(cfg.style_for(&"hearth", &"run_map")).is_equal(&"ember")
	assert_that(cfg.style_for(&"treasure", &"run_map")).is_equal(&"glint")
	for from: StringName in ROOMS:
		assert_that(cfg.style_for(&"run_map", from)).is_equal(&"stairs")
	assert_that(cfg.style_for(&"run_map", &"tavern")).is_equal(TransitionConfig.FADE)
	assert_that(cfg.style_for(&"run_map", &"boot")).is_equal(TransitionConfig.FADE)
	for to: StringName in PLAIN:
		assert_that(cfg.style_for(to, &"run_map")).is_equal(TransitionConfig.FADE)


func test_shipped_styles_are_complete_and_within_budget() -> void:
	var cfg := _shipped()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(UI_JSON))["ui"]
	var fade_s: float = data["scene_fade_s"]
	for id: String in (data["transitions"]["styles"] as Dictionary).keys():
		var style: StringName = StringName(id)
		assert_str(String(cfg.shape(style))).is_equal(str(cfg.style(style)["shape"]))
		assert_float(cfg.out_s(style, fade_s)).is_between(0.1, 0.4)
		assert_float(cfg.in_s(style, fade_s)).is_between(0.1, 0.4)
		for key: String in ["cover", "trim", "accent"]:
			if cfg.style(style).has(key):
				# A misspelt palette name would fall back to this marker.
				assert_that(cfg.colour(style, key, Color.MAGENTA)).is_not_equal(Color.MAGENTA)
	assert_float(cfg.out_s(&"boss_door", fade_s)).is_greater(cfg.out_s(&"door", fade_s))
	assert_float(cfg.hold_s(&"boss_door", fade_s)).is_greater(0.0)


func test_shipped_settings_gates() -> void:
	var cfg := _shipped()
	for to: StringName in ROOMS:
		assert_that(cfg.resolve(to, &"run_map", true, false)).is_equal(TransitionConfig.FADE)
	assert_that(cfg.resolve(&"run_map", &"event", true, false)).is_equal(TransitionConfig.FADE)
	assert_that(cfg.resolve(&"hearth", &"run_map", false, true)).is_equal(TransitionConfig.FADE)
	assert_that(cfg.resolve(&"treasure", &"run_map", false, true)).is_equal(&"glint_calm")
	assert_int(int(cfg.style(&"glint_calm").get("glint_px", 0))).is_equal(0)
	assert_that(cfg.resolve(&"combat_room", &"run_map", false, true)).is_equal(&"door")
