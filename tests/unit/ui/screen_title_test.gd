extends GdUnitTestSuite
## ScreenTitle: the one title style (polish round 3). A ribbon hangs centred
## across a frame's top rail or is pinned at its left, always on whole
## pixels, and the frame keeps room for the part inside it.


func test_hang_position_centres_the_ribbon_across_the_top_edge() -> void:
	var p: Vector2 = ScreenTitle.hang_position(Rect2(50, 40, 300, 200), Vector2(120, 34))
	assert_vector(p).is_equal(Vector2(140, 23))


func test_hang_position_lands_on_whole_pixels() -> void:
	var p: Vector2 = ScreenTitle.hang_position(Rect2(50.5, 40, 301, 200), Vector2(120, 33))
	assert_float(p.x).is_equal(roundf(p.x))
	assert_float(p.y).is_equal(roundf(p.y))


func test_pin_position_sits_at_the_left_inset_across_the_top_edge() -> void:
	var p: Vector2 = ScreenTitle.pin_position(Rect2(8, 25, 624, 110), Vector2(150, 34), 16.0)
	assert_vector(p).is_equal(Vector2(24, 8))


func test_inner_drop_is_the_half_below_the_edge() -> void:
	assert_int(ScreenTitle.inner_drop(Vector2(100, 34))).is_equal(17)
	assert_int(ScreenTitle.inner_drop(Vector2(100, 35))).is_equal(18)


func test_head_height_never_goes_negative() -> void:
	assert_float(ScreenTitle.head_height(Vector2(100, 34), 8.0)).is_equal(5.0)
	assert_float(ScreenTitle.head_height(Vector2(100, 10), 30.0)).is_equal(0.0)


func test_title_text_reads_on_both_ribbon_cloths() -> void:
	for mood: StringName in [ScreenTitle.MOOD_HEARTH, ScreenTitle.MOOD_BLOOD]:
		var face: Color = UiKit.surface(&"ribbon" if mood == ScreenTitle.MOOD_BLOOD else &"ribbon_hearth")
		assert_float(UiPalette.contrast_ratio(ScreenTitle.text_colour(mood), face)).is_greater_equal(4.5)


func test_ribbon_carries_its_text_and_ignores_the_mouse() -> void:
	var r: PanelContainer = auto_free(ScreenTitle.ribbon("Settings", ScreenTitle.MOOD_BLOOD))
	assert_str(ScreenTitle.text_of(r)).is_equal("Settings")
	assert_int(r.mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)
	assert_str(String(r.theme_type_variation)).is_equal(String(UiKit.ribbon_type(&"blood")))


func test_label_variation_is_a_ribbon_or_heading_variation() -> void:
	assert_bool(ScreenTitle.VARIATIONS.has(ScreenTitle.label_variation())).is_true()
