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


func test_boss_box_sits_at_the_top_centre_between_the_clusters() -> void:
	# 640 wide: the player's cluster ends at 200, the right cluster starts at 520.
	var box: Dictionary = HudLayout.boss_box(640.0, 200.0, 520.0, 120.0, 13.0, 20.0, 40.0)
	assert_bool(box["below"]).is_false()
	assert_float(float(box["top"])).is_equal(HudLayout.BOSS_TOP_Y)
	var x: float = float(box["x"])
	var bar_w: float = float(box["bar_w"])
	assert_float(absf(x + floorf(bar_w / 2.0) - 320.0)).is_less_equal(1.0)
	assert_float(x).is_greater_equal(204.0)
	assert_float(x + float(box["width"])).is_less_equal(516.0)
	# The name's oak tag (line + 4) sits over the bar with 1 px of air.
	assert_float(float(box["plate_h"])).is_equal(17.0)
	assert_float(float(box["bar_y"])).is_equal(18.0)
	assert_float(float(box["bar_h"])).is_equal(HudLayout.BOSS_BAR_H)
	assert_float(float(box["studs_x"])).is_equal(bar_w + 1.0)


func test_boss_box_slides_along_the_top_when_one_cluster_is_wide() -> void:
	var box: Dictionary = HudLayout.boss_box(640.0, 280.0, 600.0, 120.0, 13.0, 20.0, 40.0)
	assert_bool(box["below"]).is_false()
	assert_float(float(box["top"])).is_equal(HudLayout.BOSS_TOP_Y)
	assert_float(float(box["x"])).is_greater_equal(284.0)
	assert_float(float(box["x"]) + float(box["width"])).is_less_equal(596.0)
	assert_float(float(box["bar_w"])).is_greater_equal(120.0)


func test_boss_box_drops_under_the_clusters_when_the_top_is_full() -> void:
	# 150% UI at 1080p: the HUD root is 384 wide and the clusters nearly meet.
	var box: Dictionary = HudLayout.boss_box(384.0, 200.0, 260.0, 120.0, 13.0, 20.0, 46.0)
	assert_bool(box["below"]).is_true()
	assert_float(float(box["top"])).is_greater_equal(50.0)
	assert_float(float(box["x"])).is_greater_equal(HudLayout.BOSS_SIDE_MARGIN)
	assert_float(float(box["x"]) + float(box["width"])).is_less_equal(384.0 - HudLayout.BOSS_SIDE_MARGIN)


func test_banner_top_clears_the_boss_box() -> void:
	assert_float(HudLayout.banner_top(100.0, 20.0)).is_equal(90.0)
	assert_float(HudLayout.banner_top(30.0, 20.0, 40.0)).is_equal(44.0)


func test_banner_lifts_above_a_tall_popup_column_or_gives_way() -> void:
	# Banner at y 120, 30 tall; a save card column whose top is at 140.
	var lift: float = HudLayout.banner_lift(120.0, 30.0, 140.0, 60.0)
	assert_float(lift).is_equal(-14.0)
	assert_float(120.0 + lift + 30.0).is_less_equal(140.0 - 4.0)
	# Already clear: no lift.
	assert_float(HudLayout.banner_lift(120.0, 30.0, 200.0, 60.0)).is_equal(0.0)
	# The column reaches the top clusters: no room, the banner gives way.
	assert_bool(is_nan(HudLayout.banner_lift(120.0, 30.0, 80.0, 60.0))).is_true()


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
