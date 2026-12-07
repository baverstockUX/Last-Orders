extends GdUnitTestSuite
## SceneRouter transitions: the debug demo argument, the focus point, and the
## style the autoload picks from the shipped data.

const ROUTER_SCRIPT: Script = preload("res://src/core/router/scene_router.gd")


func test_demo_arg_is_absent_by_default() -> void:
	assert_dict(ROUTER_SCRIPT.parse_demo(PackedStringArray(["--no-tips", "--route=run_map"]))).is_empty()
	assert_dict(ROUTER_SCRIPT.parse_demo(PackedStringArray(["--transition-demo="]))).is_empty()


func test_demo_arg_reads_style_coverage_and_phase() -> void:
	var demo: Dictionary = ROUTER_SCRIPT.parse_demo(PackedStringArray(["--transition-demo=door@0.5"]))
	assert_that(demo["style"]).is_equal(&"door")
	assert_float(demo["coverage"]).is_equal(0.5)
	assert_bool(demo["opening"]).is_true()
	demo = ROUTER_SCRIPT.parse_demo(PackedStringArray(["--x", "--transition-demo=page@0.25@out"]))
	assert_that(demo["style"]).is_equal(&"page")
	assert_float(demo["coverage"]).is_equal(0.25)
	assert_bool(demo["opening"]).is_false()
	demo = ROUTER_SCRIPT.parse_demo(PackedStringArray(["--transition-demo=stairs@7"]))
	assert_float(demo["coverage"]).is_equal(1.0)
	assert_float(ROUTER_SCRIPT.parse_demo(PackedStringArray(["--transition-demo=ember"]))["coverage"]).is_equal(0.5)


func test_focus_defaults_to_the_centre_and_stays_on_screen() -> void:
	var screen := Vector2i(640, 360)
	assert_that(TransitionOverlay.focus_px(Vector2.INF, screen)).is_equal(Vector2i(320, 180))
	assert_that(TransitionOverlay.focus_px(Vector2(100.4, 59.6), screen)).is_equal(Vector2i(100, 60))
	assert_that(TransitionOverlay.focus_px(Vector2(-50, 900), screen)).is_equal(Vector2i(0, 360))


func test_overlay_steps_its_coverage() -> void:
	var overlay: TransitionOverlay = auto_free(TransitionOverlay.new())
	overlay.begin(TransitionMasks.SHAPE_DOOR, {}, Color.BLACK, Color.BLACK, Color.BLACK)
	overlay.set_coverage(0.55, false, 8)
	assert_float(overlay.coverage()).is_equal(0.5)
	overlay.set_coverage(1.0, false, 8)
	assert_float(overlay.coverage()).is_equal(1.0)
	overlay.clear()
	assert_float(overlay.coverage()).is_equal(0.0)


func test_router_uses_an_injected_config_and_the_settings() -> void:
	var saved: TransitionConfig = SceneRouter.transition_config
	SceneRouter.transition_config = TransitionConfig.new({
		"routes": [{"to": ["combat_room"], "style": "door"}],
		"styles": {"door": {"shape": "door"}},
	})
	var settings: Dictionary = Profile.data.effective_settings()
	var expected: StringName = TransitionConfig.FADE if AccessibilityApplier.motion_reduced(settings) else &"door"
	assert_that(SceneRouter.style_for(&"combat_room", &"run_map")).is_equal(expected)
	assert_that(SceneRouter.style_for(&"title", &"run_map")).is_equal(TransitionConfig.FADE)
	SceneRouter.transition_config = saved
