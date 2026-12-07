extends GdUnitTestSuite
## TransitionMasks: the mask geometry of every themed transition at coverage
## 0, 0.5 and 1, on the 640 x 360 base screen. Whole pixels only.

const SCREEN: Vector2i = Vector2i(640, 360)
const CENTRE: Vector2i = Vector2i(320, 180)
const SCREEN_AREA: int = 640 * 360
const PARAMS: Dictionary = {
	&"door": {"ease": 1.6, "aspect": 0.62, "block_px": 2, "accent_px": 2, "trim_px": 4},
	&"iris": {"ease": 1.3, "block_px": 2, "trim_px": 2, "glint_px": 14, "glint_from": 0.5},
	&"page": {"bulge_px": 28, "block_px": 4, "trim_px": 12, "accent_px": 2},
	&"shutter": {"slat_px": 12, "trim_px": 2, "accent_px": 4},
	&"stairs": {"step_w_px": 64, "step_h_px": 24, "trim_px": 2},
}


func _build(shape: StringName, opening: bool, t: float, focus: Vector2i = CENTRE) -> Dictionary:
	return TransitionMasks.build(shape, opening, t, SCREEN, focus, PARAMS[shape])


func _painted(m: Dictionary) -> int:
	return TransitionMasks.area(m[TransitionMasks.COVER]) + TransitionMasks.area(m[TransitionMasks.TRIM])


func _all(m: Dictionary) -> Array[Rect2i]:
	var out: Array[Rect2i] = []
	out.append_array(m[TransitionMasks.COVER])
	out.append_array(m[TransitionMasks.TRIM])
	out.append_array(m[TransitionMasks.ACCENT])
	return out


func test_quantise_steps_and_reaches_both_ends() -> void:
	assert_float(TransitionMasks.quantise(0.0, 8)).is_equal(0.0)
	assert_float(TransitionMasks.quantise(1.0, 8)).is_equal(1.0)
	assert_float(TransitionMasks.quantise(0.5, 8)).is_equal(0.5)
	assert_float(TransitionMasks.quantise(0.55, 8)).is_equal(0.5)
	assert_float(TransitionMasks.quantise(0.57, 8)).is_equal(0.625)
	assert_float(TransitionMasks.quantise(1.7, 8)).is_equal(1.0)
	assert_float(TransitionMasks.quantise(0.4, 0)).is_equal(0.0)


func test_steps_for_a_duration() -> void:
	assert_int(TransitionMasks.steps_for(0.32, 0.04)).is_equal(8)
	assert_int(TransitionMasks.steps_for(0.01, 0.04)).is_equal(1)
	assert_int(TransitionMasks.steps_for(0.3, 0.0)).is_equal(1)


func test_open_is_empty_for_every_shape_and_phase() -> void:
	for shape: StringName in TransitionMasks.MASK_SHAPES:
		for opening: bool in [false, true]:
			assert_int(_all(_build(shape, opening, 0.0)).size()).is_equal(0)


func test_covered_hides_the_whole_screen_with_no_dressing_left_over() -> void:
	for shape: StringName in TransitionMasks.MASK_SHAPES:
		for opening: bool in [false, true]:
			var m: Dictionary = _build(shape, opening, 1.0)
			var painted: int = _painted(m)
			if shape == TransitionMasks.SHAPE_SHUTTER:
				# The shutter's bottom rail is part of the sheet.
				painted += TransitionMasks.area(m[TransitionMasks.ACCENT])
			assert_int(painted).override_failure_message("%s opening=%s is not fully covered" % [shape, opening]).is_equal(SCREEN_AREA)
	# Only the shutter (a wooden sheet) keeps its dressing when shut.
	for shape: StringName in [TransitionMasks.SHAPE_DOOR, TransitionMasks.SHAPE_PAGE, TransitionMasks.SHAPE_STAIRS]:
		assert_int(TransitionMasks.area(_build(shape, false, 1.0)[TransitionMasks.COVER])).is_equal(SCREEN_AREA)


func test_rectangles_stay_on_screen_and_never_overlap() -> void:
	var bounds := Rect2i(Vector2i.ZERO, SCREEN)
	for shape: StringName in TransitionMasks.MASK_SHAPES:
		for opening: bool in [false, true]:
			for t: float in [0.125, 0.5, 0.875]:
				var m: Dictionary = _build(shape, opening, t)
				var rects: Array[Rect2i] = []
				rects.append_array(m[TransitionMasks.COVER])
				rects.append_array(m[TransitionMasks.TRIM])
				var sum: int = 0
				for r: Rect2i in rects:
					assert_bool(bounds.encloses(r)).is_true()
					assert_bool(r.size.x > 0 and r.size.y > 0).is_true()
					sum += r.size.x * r.size.y
				assert_int(sum).is_less_equal(SCREEN_AREA)
				for i: int in rects.size():
					for j: int in range(i + 1, rects.size()):
						if rects[i].intersects(rects[j]):
							fail("%s t=%s: %s overlaps %s" % [shape, t, rects[i], rects[j]])
							return


func test_coverage_grows_with_t() -> void:
	for shape: StringName in TransitionMasks.MASK_SHAPES:
		for opening: bool in [false, true]:
			var last: int = 0
			for i: int in 9:
				var m: Dictionary = _build(shape, opening, i / 8.0)
				var painted: int = _painted(m)
				if shape == TransitionMasks.SHAPE_SHUTTER:
					painted += TransitionMasks.area(m[TransitionMasks.ACCENT])
				assert_int(painted).override_failure_message("%s opening=%s shrank at step %d" % [shape, opening, i]).is_greater_equal(last)
				last = painted


func test_door_half_way_is_an_arch_round_the_focus() -> void:
	var m: Dictionary = _build(TransitionMasks.SHAPE_DOOR, false, 0.5)
	var cover: Array[Rect2i] = m[TransitionMasks.COVER]
	# Open at the focus, shut at the corners and far left and right.
	assert_bool(TransitionMasks.has_point(_all(m), CENTRE)).is_false()
	for p: Vector2i in [Vector2i(0, 0), Vector2i(639, 0), Vector2i(0, 359), Vector2i(639, 359), Vector2i(4, 180)]:
		assert_bool(TransitionMasks.has_point(cover, p)).is_true()
	# Mirror symmetric about the focus column.
	for y: int in [10, 90, 180, 300]:
		for dx: int in [20, 80, 140, 200, 300]:
			assert_bool(TransitionMasks.has_point(cover, Vector2i(320 - dx, y))).is_equal(TransitionMasks.has_point(cover, Vector2i(319 + dx, y)))
	# A frame runs round the opening.
	assert_int(TransitionMasks.area(m[TransitionMasks.TRIM])).is_greater(0)
	assert_int(TransitionMasks.area(m[TransitionMasks.ACCENT])).is_greater(0)


func test_door_shape_has_straight_jambs_and_a_round_head() -> void:
	# s 100, jambs 62 either side: spring line 38 px above the focus.
	assert_int(TransitionMasks.door_half(0.0, 100, 62)).is_equal(62)
	assert_int(TransitionMasks.door_half(99.0, 100, 62)).is_equal(62)
	assert_int(TransitionMasks.door_half(-38.0, 100, 62)).is_equal(62)
	assert_int(TransitionMasks.door_half(-69.0, 100, 62)).is_equal(53)
	assert_int(TransitionMasks.door_half(-100.0, 100, 62)).is_equal(0)
	assert_int(TransitionMasks.door_half(-101.0, 100, 62)).is_equal(-1)
	assert_int(TransitionMasks.door_half(100.0, 100, 62)).is_equal(-1)


func test_door_and_iris_start_larger_than_the_screen_wherever_the_focus_is() -> void:
	for focus: Vector2i in [CENTRE, Vector2i(0, 0), Vector2i(600, 40), Vector2i(100, 340)]:
		var s: int = TransitionMasks.hole_max(TransitionMasks.SHAPE_DOOR, SCREEN, focus, 0.62)
		var hw: int = roundi(s * 0.62)
		for corner: Vector2i in [Vector2i(0, 0), Vector2i(640, 0), Vector2i(0, 359), Vector2i(640, 359)]:
			assert_int(TransitionMasks.door_half(float(corner.y - focus.y), s, hw)).is_greater_equal(absi(corner.x - focus.x))
		var r: int = TransitionMasks.hole_max(TransitionMasks.SHAPE_IRIS, SCREEN, focus, 1.0)
		assert_float(float(r)).is_greater(Vector2(SCREEN).length() * 0.5)


func test_hole_size_follows_the_ease_curve() -> void:
	assert_int(TransitionMasks.hole_size(0.0, 400, 1.6)).is_equal(400)
	assert_int(TransitionMasks.hole_size(1.0, 400, 1.6)).is_equal(0)
	assert_int(TransitionMasks.hole_size(0.5, 400, 1.0)).is_equal(200)
	assert_int(TransitionMasks.hole_size(0.5, 400, 2.0)).is_equal(100)


func test_door_closes_on_the_focus_it_is_given() -> void:
	var focus := Vector2i(120, 250)
	var m: Dictionary = _build(TransitionMasks.SHAPE_DOOR, false, 0.75, focus)
	assert_bool(TransitionMasks.has_point(_all(m), focus)).is_false()
	assert_bool(TransitionMasks.has_point(m[TransitionMasks.COVER], CENTRE + Vector2i(200, 0))).is_true()


func test_iris_half_way_is_round_and_glints_as_it_closes() -> void:
	var m: Dictionary = _build(TransitionMasks.SHAPE_IRIS, false, 0.5)
	var cover: Array[Rect2i] = m[TransitionMasks.COVER]
	var r: int = TransitionMasks.hole_size(0.5, TransitionMasks.hole_max(TransitionMasks.SHAPE_IRIS, SCREEN, CENTRE, 1.0), 1.3)
	assert_bool(TransitionMasks.has_point(cover, CENTRE + Vector2i(r - 8, 0))).is_false()
	assert_bool(TransitionMasks.has_point(cover, CENTRE + Vector2i(r + 8, 0))).is_true()
	assert_bool(TransitionMasks.has_point(cover, CENTRE + Vector2i(0, r - 8))).is_false()
	assert_bool(TransitionMasks.has_point(cover, CENTRE + Vector2i(0, -r - 8))).is_true()
	# No glint yet at the start of its window, a full one when shut.
	assert_int(TransitionMasks.area(_build(TransitionMasks.SHAPE_IRIS, false, 0.25)[TransitionMasks.ACCENT])).is_equal(0)
	var shut: Array[Rect2i] = _build(TransitionMasks.SHAPE_IRIS, false, 1.0)[TransitionMasks.ACCENT]
	assert_bool(TransitionMasks.has_point(shut, CENTRE + Vector2i(13, 0))).is_true()
	assert_bool(TransitionMasks.has_point(shut, CENTRE + Vector2i(0, -13))).is_true()
	assert_bool(TransitionMasks.has_point(shut, CENTRE + Vector2i(13, 13))).is_false()
	var calm: Dictionary = {"ease": 1.3, "block_px": 2, "trim_px": 2}
	assert_int(TransitionMasks.area(TransitionMasks.build(TransitionMasks.SHAPE_IRIS, false, 1.0, SCREEN, CENTRE, calm)[TransitionMasks.ACCENT])).is_equal(0)


func test_page_sweeps_right_to_left_in_both_halves() -> void:
	var out_m: Dictionary = _build(TransitionMasks.SHAPE_PAGE, false, 0.5)
	# Out: the right is covered, the left still shows the old scene.
	assert_bool(TransitionMasks.has_point(out_m[TransitionMasks.COVER], Vector2i(600, 180))).is_true()
	assert_bool(TransitionMasks.has_point(_all(out_m), Vector2i(40, 180))).is_false()
	var in_m: Dictionary = _build(TransitionMasks.SHAPE_PAGE, true, 0.5)
	# In: the right shows the new scene, the left is still covered.
	assert_bool(TransitionMasks.has_point(in_m[TransitionMasks.COVER], Vector2i(40, 180))).is_true()
	assert_bool(TransitionMasks.has_point(_all(in_m), Vector2i(600, 180))).is_false()
	assert_int(TransitionMasks.area(out_m[TransitionMasks.TRIM])).is_greater(0)
	assert_int(TransitionMasks.area(in_m[TransitionMasks.TRIM])).is_greater(0)


func test_page_edge_curves_leading_at_mid_height() -> void:
	var trim: Array[Rect2i] = _build(TransitionMasks.SHAPE_PAGE, false, 0.5)[TransitionMasks.TRIM]
	var mid_x: int = SCREEN.x
	var top_x: int = SCREEN.x
	for r: Rect2i in trim:
		if r.position.y <= 180 and r.end.y > 180:
			mid_x = mini(mid_x, r.position.x)
		if r.position.y == 0:
			top_x = mini(top_x, r.position.x)
	assert_int(top_x - mid_x).is_between(20, 28)


func test_shutter_drops_from_the_top_in_slats() -> void:
	var m: Dictionary = _build(TransitionMasks.SHAPE_SHUTTER, false, 0.5)
	assert_bool(TransitionMasks.has_point(_all(m), Vector2i(320, 100))).is_true()
	assert_bool(TransitionMasks.has_point(_all(m), Vector2i(320, 179))).is_true()
	assert_bool(TransitionMasks.has_point(_all(m), Vector2i(320, 180))).is_false()
	# The rail is the bottom 4 px, and every slat above carries a 2 px lip.
	var rail: Array[Rect2i] = m[TransitionMasks.ACCENT]
	assert_that(rail[0]).is_equal(Rect2i(0, 176, 640, 4))
	var lips: Array[Rect2i] = m[TransitionMasks.TRIM]
	assert_int(lips.size()).is_equal(15)
	for lip: Rect2i in lips:
		assert_int(lip.size.y).is_equal(2)
		assert_int(lip.size.x).is_equal(640)
	# The same sheet lifts on the way in.
	assert_that(_build(TransitionMasks.SHAPE_SHUTTER, true, 0.5)).is_equal(m)


func test_stairs_step_down_to_the_right_and_keep_descending() -> void:
	var out_m: Dictionary = _build(TransitionMasks.SHAPE_STAIRS, false, 0.5)
	var cover: Array[Rect2i] = out_m[TransitionMasks.COVER]
	assert_int(cover.size()).is_between(2, 10)
	# Each column to the right reaches 24 px further down (until the floor).
	var bottoms: Dictionary[int, int] = {}
	for r: Rect2i in cover:
		assert_int(r.position.y).is_equal(0)
		assert_int(r.position.x % 64).is_equal(0)
		bottoms[r.position.x / 64] = r.end.y
	for col: int in bottoms.keys():
		if bottoms.has(col + 1) and bottoms[col + 1] < SCREEN.y:
			assert_int(bottoms[col + 1] - bottoms[col]).is_equal(24)
	# In: the cover hangs from the bottom, so the top of the screen clears first.
	var in_m: Dictionary = _build(TransitionMasks.SHAPE_STAIRS, true, 0.5)
	for r: Rect2i in in_m[TransitionMasks.COVER]:
		assert_int(r.end.y).is_equal(SCREEN.y)
	assert_bool(TransitionMasks.has_point(_all(in_m), Vector2i(630, 4))).is_false()
	assert_bool(TransitionMasks.has_point(in_m[TransitionMasks.COVER], Vector2i(10, 350))).is_true()


func test_unknown_shape_and_empty_screen_give_nothing() -> void:
	assert_int(_all(TransitionMasks.build(&"spiral", false, 0.5, SCREEN, CENTRE, {})).size()).is_equal(0)
	assert_int(_all(TransitionMasks.build(TransitionMasks.SHAPE_FADE, false, 0.5, SCREEN, CENTRE, {})).size()).is_equal(0)
	assert_int(_all(TransitionMasks.build(TransitionMasks.SHAPE_DOOR, false, 0.5, Vector2i.ZERO, CENTRE, {})).size()).is_equal(0)
