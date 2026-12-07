extends GdUnitTestSuite
## KeyHintBar's fit plan (tighten, then wrap, then drop) and KeyCap's
## whole-pixel kit keycap.

const W: float = 50.0


static func _widths(n: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for i: int in n:
		out.append(W)
	return out


func test_plan_keeps_one_row_at_the_normal_gap_when_it_fits() -> void:
	var plan: Dictionary = KeyHintBar.plan(_widths(10), 9.0, 4.0, 600.0)
	assert_float(plan["gap"]).is_equal(9.0)
	assert_array(Array(plan["rows"])).is_equal([10])


func test_plan_tightens_the_gaps_before_wrapping() -> void:
	# 10 x 50 + 9 x 9 = 581 is too wide; 9 x 4 = 536 fits
	var plan: Dictionary = KeyHintBar.plan(_widths(10), 9.0, 4.0, 540.0)
	assert_float(plan["gap"]).is_equal(4.0)
	assert_array(Array(plan["rows"])).is_equal([10])


func test_plan_wraps_onto_two_even_rows_before_dropping() -> void:
	var plan: Dictionary = KeyHintBar.plan(_widths(10), 9.0, 4.0, 400.0)
	assert_array(Array(plan["rows"])).is_equal([5, 5])
	assert_float(plan["gap"]).is_equal(9.0)
	# the last hints (Use, Map, Pause in combat) stay on screen
	var shown: int = 0
	for c: int in plan["rows"]:
		shown += c
	assert_int(shown).is_equal(10)


func test_plan_drops_from_the_end_only_when_two_rows_cannot_hold_all() -> void:
	var plan: Dictionary = KeyHintBar.plan(_widths(10), 9.0, 4.0, 200.0)
	assert_float(plan["gap"]).is_equal(4.0)
	assert_array(Array(plan["rows"])).is_equal([3, 3])


func test_plan_with_one_row_allowed_drops_like_the_model() -> void:
	var plan: Dictionary = KeyHintBar.plan(_widths(10), 9.0, 4.0, 300.0, 1)
	var expected: int = KeyHintModel.fit_count(_widths(10), 4.0, 300.0)
	assert_array(Array(plan["rows"])).is_equal([expected])


func test_keycap_is_whole_pixels_and_at_least_square() -> void:
	var f: Font = UiFonts.font_for(&"micro", UiFonts.PIXEL)
	var s: Vector2 = KeyCap.cap_size("J", 10, f)
	assert_float(s.y).is_equal(float(KeyCap.PAD_TOP + 7 + KeyCap.PAD_BOTTOM))
	assert_float(s.x).is_greater_equal(s.y)
	assert_float(s.x).is_equal(roundf(s.x))
	var wide: Vector2 = KeyCap.cap_size("Space", 10, f)
	assert_float(wide.x).is_greater(s.x)
	assert_float(wide.y).is_equal(s.y)
	var arrow: Vector2 = KeyCap.cap_size("Left", 10, f)
	assert_float(arrow.x).is_equal(arrow.y)
	# 2x text makes a taller cap with a 2x arrow
	assert_float(KeyCap.cap_size("J", 21, f).y).is_equal(float(KeyCap.PAD_TOP + 14 + KeyCap.PAD_BOTTOM))
	assert_int(KeyCap.arrow_scale(14.0)).is_equal(2)
	assert_int(KeyCap.arrow_scale(7.0)).is_equal(1)


func test_keycap_legend_is_in_capitals_so_no_descender_hangs_into_the_edge() -> void:
	for key: String in ["Space", "PgUp", "Esc", "Tab", "Enter", "j"]:
		var shown: String = KeyCap.legend(key)
		assert_str(shown).is_equal(key.to_upper())
		for ch: String in ["g", "j", "p", "q", "y"]:
			assert_bool(shown.contains(ch)).is_false()
	var f: Font = UiFonts.font_for(&"micro", UiFonts.PIXEL)
	# the width follows the capitals that are drawn
	var px: int = UiFonts.crisp_size(f, 10)
	var tw: int = ceili(f.get_string_size("SPACE", HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)
	assert_float(KeyCap.cap_size("Space", 10, f).x).is_equal(float(tw + 2 * (KeyCap.PAD_X + 1)))


func test_keycap_draws_the_kit_piece() -> void:
	var box: StyleBoxTexture = KeyCap.box()
	assert_object(box.texture).is_same(UiKit.texture(&"keycap_normal"))
	assert_float(box.texture_margin_left).is_equal(4.0)
