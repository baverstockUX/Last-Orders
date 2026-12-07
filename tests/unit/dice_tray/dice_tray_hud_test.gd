extends GdUnitTestSuite
## The dice tray on the HUD (DiceTrayHud; design/gdd/scorecard/dice-tray.md
## Presentation): look, words, hint, motion rules and placement.

const VIEW: Dictionary = {"label": "Next", "crit_tag": "CRIT", "glance_tag": "GLANCE", "fumble_tag": "FUMBLE"}


func test_look_follows_crit_range_and_fumble_faces() -> void:
	assert_str(String(DiceTrayHud.look_for(20, 20, 1))).is_equal("crit")
	assert_str(String(DiceTrayHud.look_for(19, 20, 1))).is_equal("bone")
	assert_str(String(DiceTrayHud.look_for(19, 19, 1))).is_equal("crit")
	assert_str(String(DiceTrayHud.look_for(1, 20, 1))).is_equal("fumble")
	assert_str(String(DiceTrayHud.look_for(2, 20, 1))).is_equal("bone")
	# The Loaded Die: a 2 fumbles too.
	assert_str(String(DiceTrayHud.look_for(2, 18, 2))).is_equal("fumble")
	assert_str(String(DiceTrayHud.look_for(0, 20, 1))).is_equal("bone")


func test_words_carry_the_state_without_colour() -> void:
	assert_str(DiceTrayHud.tag_for(&"crit", VIEW, true)).is_equal("CRIT")
	assert_str(DiceTrayHud.tag_for(&"fumble", VIEW, true)).is_equal("GLANCE")
	assert_str(DiceTrayHud.tag_for(&"fumble", VIEW, false)).is_equal("FUMBLE")
	assert_str(DiceTrayHud.tag_for(&"bone", VIEW, true)).is_equal("Next")
	assert_str(DiceTrayHud.tag_for(&"bone", {}, true)).is_equal("Next")


func test_crit_and_fumble_colours_differ_in_both_palettes() -> void:
	for safe: bool in [false, true]:
		var crit: Color = DiceTrayHud.tag_colour(&"crit", safe)
		var fumble: Color = DiceTrayHud.tag_colour(&"fumble", safe)
		assert_bool(crit.is_equal_approx(fumble)).is_false()
		# Apart in brightness too, so greyscale still tells them apart.
		assert_float(absf(crit.get_luminance() - fumble.get_luminance())).is_greater(0.15)


func test_tip_only_for_a_one_or_a_twenty() -> void:
	assert_bool(DiceTrayHud.wants_tip(1)).is_true()
	assert_bool(DiceTrayHud.wants_tip(20)).is_true()
	assert_bool(DiceTrayHud.wants_tip(19)).is_false()
	assert_bool(DiceTrayHud.wants_tip(0)).is_false()


func test_hint_needs_the_tray_and_enough_luck() -> void:
	assert_bool(DiceTrayHud.hint_visible(true, 1, 1)).is_true()
	assert_bool(DiceTrayHud.hint_visible(true, 0, 1)).is_false()
	assert_bool(DiceTrayHud.hint_visible(false, 3, 1)).is_false()
	assert_bool(DiceTrayHud.hint_visible(true, 1, 2)).is_false()


func test_tumble_drop_eases_to_rest_and_reduce_motion_drops_it() -> void:
	assert_int(DiceTrayHud.drop_offset(0.0, 6, false)).is_equal(-6)
	assert_int(DiceTrayHud.drop_offset(1.0, 6, false)).is_equal(0)
	assert_int(DiceTrayHud.drop_offset(0.5, 6, false)).is_between(-2, -1)
	assert_int(DiceTrayHud.drop_offset(0.0, 6, true)).is_equal(0)


func test_luck_ring_opens_out_unless_motion_is_reduced() -> void:
	assert_float(DiceTrayHud.ring_radius(0.0, 20.0, false)).is_equal_approx(16.0, 0.001)
	assert_float(DiceTrayHud.ring_radius(1.0, 20.0, false)).is_equal_approx(20.0, 0.001)
	assert_float(DiceTrayHud.ring_radius(0.0, 20.0, true)).is_equal(20.0)


func test_tray_steps_under_a_wave_line_in_its_column() -> void:
	assert_float(DiceTrayHud.top_for(60.0, Rect2(), 4.0)).is_equal(64.0)
	assert_float(DiceTrayHud.top_for(60.0, Rect2(6, 62, 80, 12), 4.0)).is_equal(78.0)
	# A line wholly above the cluster's bottom changes nothing.
	assert_float(DiceTrayHud.top_for(60.0, Rect2(6, 20, 80, 12), 4.0)).is_equal(64.0)


# --- Art round 2 (lane combat) ---------------------------------------------------

func test_tumble_runs_eight_hand_frames_and_ends_upright() -> void:
	assert_int(DiceTrayHud.TUMBLE_FRAMES.size()).is_equal(8)
	assert_int(DiceTrayHud.tumble_frame(0.0)).is_equal(0)
	assert_int(DiceTrayHud.tumble_frame(0.5)).is_equal(4)
	assert_int(DiceTrayHud.tumble_frame(1.0)).is_equal(7)
	# The last frame is upright and shows the numeral (the die it lands on).
	var last: Array = DiceTrayHud.TUMBLE_FRAMES[7]
	assert_bool(last[0] or last[1]).is_false()
	assert_bool(last[2]).is_true()


func test_luck_ring_closes_from_a_horseshoe() -> void:
	assert_float(DiceTrayHud.ring_sweep(0.0, false)).is_equal(0.75)
	assert_float(DiceTrayHud.ring_sweep(0.5, false)).is_equal(1.0)
	assert_float(DiceTrayHud.ring_sweep(0.0, true)).is_equal(1.0)
	# Open at the bottom, lit at the top.
	assert_bool(DiceTrayHud.ring_lit(PI, 0.75)).is_false()
	assert_bool(DiceTrayHud.ring_lit(0.0, 0.75)).is_true()
	assert_bool(DiceTrayHud.ring_lit(PI, 1.0)).is_true()


func test_ring_pixels_make_a_closed_whole_pixel_ring() -> void:
	var px: Array[Vector3] = DiceTrayHud.ring_pixels(10)
	assert_int(px.size()).is_greater(40)
	var cells: Dictionary = {}
	for p: Vector3 in px:
		assert_float(p.x).is_equal(roundf(p.x))
		assert_float(absf(Vector2(p.x, p.y).length() - 10.0)).is_less(1.0)
		cells[Vector2i(int(p.x), int(p.y))] = true
	# Closed: every pixel has a ring neighbour on two sides (8-connected).
	for c: Vector2i in cells:
		var n: int = 0
		for dx: int in range(-1, 2):
			for dy: int in range(-1, 2):
				if (dx != 0 or dy != 0) and cells.has(c + Vector2i(dx, dy)):
					n += 1
		assert_int(n).is_greater_equal(2)


func test_words_are_laid_out_past_the_die_as_drawn() -> void:
	# At a 150 % HUD the 32 px die is drawn at 2x: it covers 42.67 local px.
	assert_float(DiceTrayHud.die_extent(32.0, 1.5)).is_equal_approx(42.6667, 0.001)
	assert_float(DiceTrayHud.die_extent(32.0, 1.0)).is_equal(32.0)
	assert_float(DiceTrayHud.die_extent(32.0, 2.0)).is_equal(32.0)
	assert_float(DiceTrayHud.die_extent(32.0, 0.0)).is_equal(32.0)
