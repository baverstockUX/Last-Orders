extends GdUnitTestSuite
## HudLayout: HUD rows grow with the text size instead of overlapping.


func test_row_pitch_never_below_minimum() -> void:
	assert_int(HudLayout.row_pitch(10)).is_equal(HudLayout.MIN_PITCH)
	assert_int(HudLayout.row_pitch(18)).is_equal(20)


func test_left_rows_at_default_size() -> void:
	var rows: PackedFloat32Array = HudLayout.left_rows(12)
	assert_float(rows[0]).is_equal(12.0)
	assert_float(rows[1]).is_equal(26.0)
	# The badge clears the 6 px mana bar (bottom at 29) by 3 px.
	assert_float(rows[2] - HudLayout.BADGE / 2.0).is_greater_equal(rows[1] + 3.0 + 3.0)


func test_left_rows_do_not_overlap_at_150_percent() -> void:
	var fs: int = UiThemeBuilder.role_size(&"hud", 150)
	var rows: PackedFloat32Array = HudLayout.left_rows(fs)
	assert_float(rows[1] - rows[0]).is_greater_equal(float(fs))
	assert_float(rows[2] - rows[1]).is_greater_equal(float(fs))


func test_centred_y_rounds_to_whole_pixels() -> void:
	assert_float(HudLayout.centred_y(12.0, 17.0)).is_equal(4.0)


func test_centre_lines_move_under_the_badge_when_crowded() -> void:
	var top: PackedFloat32Array = HudLayout.centre_lines(12, 17.0, false, 60.0)
	assert_float(top[0]).is_equal(4.0)
	assert_float(top[1] - top[0]).is_equal(float(HudLayout.row_pitch(12)))
	var under: PackedFloat32Array = HudLayout.centre_lines(12, 17.0, true, 60.0)
	assert_float(under[0]).is_equal(64.0)


func test_boss_box_sits_above_bottom_edge() -> void:
	var box: Dictionary = HudLayout.boss_box(360.0, 18.0)
	assert_float(float(box["top"]) + float(box["height"])).is_equal(352.0)
	# The name's oak tag (line + 4) sits over the bar with 1 px of air.
	assert_float(float(box["plate_h"])).is_equal(22.0)
	assert_float(float(box["bar_y"])).is_equal(23.0)
	assert_float(float(box["bar_h"])).is_equal(HudLayout.BOSS_BAR_H)


func test_boss_box_clears_the_key_hint_strip() -> void:
	# Text 100%: Micro 11, so the strip row is 17 px tall, 3 px off the bottom.
	var word: int = UiThemeBuilder.role_size(&"micro", 100)
	var reserve: float = HudLayout.key_strip_reserve(true, word, 14, 3.0, 2.0)
	assert_float(reserve).is_equal(22.0)
	var box: Dictionary = HudLayout.boss_box(360.0, 18.0, reserve)
	var strip_top: float = 360.0 - 3.0 - float(word + 6)
	assert_float(float(box["top"]) + float(box["height"])).is_less_equal(strip_top - 2.0)


func test_boss_box_clears_the_strip_at_150_percent_text() -> void:
	var word: int = UiThemeBuilder.role_size(&"micro", 150)
	var reserve: float = HudLayout.key_strip_reserve(true, word, 14, 3.0, 2.0)
	var box: Dictionary = HudLayout.boss_box(360.0, 27.0, reserve)
	assert_float(float(box["top"]) + float(box["height"])).is_less_equal(360.0 - 3.0 - float(word + 6))


func test_key_strip_reserve_is_zero_when_hidden_and_respects_glyphs() -> void:
	assert_float(HudLayout.key_strip_reserve(false, 11, 14, 3.0)).is_equal(0.0)
	# A pad glyph taller than the word row sets the height.
	assert_float(HudLayout.key_strip_reserve(true, 6, 14, 3.0, 2.0)).is_equal(19.0)


func test_snapped_scale_keeps_hud_pixels_square() -> void:
	# 1080p is 3 screen px per game px: 125% and 150% round to 4 and 5.
	assert_float(HudLayout.snapped_scale(1.25, 3.0)).is_equal_approx(4.0 / 3.0, 0.0001)
	assert_float(HudLayout.snapped_scale(1.5, 3.0)).is_equal_approx(5.0 / 3.0, 0.0001)
	# 720p (2x): both give 3 screen px per art px.
	assert_float(HudLayout.snapped_scale(1.25, 2.0)).is_equal(1.5)
	assert_float(HudLayout.snapped_scale(1.5, 2.0)).is_equal(1.5)
	# 1440p (4x): exact.
	assert_float(HudLayout.snapped_scale(1.25, 4.0)).is_equal(1.25)
	for s: float in [2.0, 3.0, 4.0]:
		for ui: float in [1.25, 1.5]:
			var px: float = HudLayout.snapped_scale(ui, s) * s
			assert_float(px - roundf(px)).is_equal_approx(0.0, 0.0001)
			assert_float(HudLayout.snapped_scale(ui, s)).is_greater_equal(1.0)


func test_snapped_scale_leaves_100_fractional_and_small_screens() -> void:
	assert_float(HudLayout.snapped_scale(1.0, 3.0)).is_equal(1.0)
	assert_float(HudLayout.snapped_scale(1.5, 2.4)).is_equal(1.5)
	assert_float(HudLayout.snapped_scale(1.25, 1.0)).is_equal(1.25)
