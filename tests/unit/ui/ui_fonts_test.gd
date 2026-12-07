extends GdUnitTestSuite
## UiFonts: the one font switch (ui.fonts.style), the crisp pixel sizes and
## the Text size rule, and the theme it writes for each style.


func test_style_comes_from_config_with_pixel_as_default() -> void:
	assert_str(String(UiFonts.style_from({}))).is_equal("jersey")
	assert_str(String(UiFonts.style_from({"style": "mixed"}))).is_equal("mixed")
	assert_str(String(UiFonts.style_from({"style": "smooth"}))).is_equal("smooth")
	assert_str(String(UiFonts.style_from({"style": "pixel"}))).is_equal("pixel")
	assert_str(String(UiFonts.style_from({"style": "comic"}))).is_equal("jersey")
	assert_str(String(UiFonts.DEFAULT_STYLE)).is_equal("jersey")


func test_families_per_style_follow_the_bible_table() -> void:
	# pixel: body font for body, numbers and HUD; Jacquard 12 for titles.
	assert_str(String(UiFonts.family(&"body", UiFonts.PIXEL))).is_equal(String(UiFonts.BODY))
	assert_str(String(UiFonts.family(&"number", UiFonts.PIXEL))).is_equal(String(UiFonts.BODY))
	assert_str(String(UiFonts.family(&"heading", UiFonts.PIXEL))).is_equal(String(UiFonts.TITLE))
	assert_str(String(UiFonts.family(&"title", UiFonts.PIXEL))).is_equal(String(UiFonts.TITLE))
	# mixed: Jacquard titles, pixel numbers, smooth body.
	assert_str(String(UiFonts.family(&"heading", UiFonts.MIXED))).is_equal(String(UiFonts.TITLE))
	assert_str(String(UiFonts.family(&"hud", UiFonts.MIXED))).is_equal(String(UiFonts.BODY))
	assert_str(String(UiFonts.family(&"body", UiFonts.MIXED))).is_equal(String(UiFonts.SMOOTH_FAMILY))
	# smooth: everything in the default font.
	for role: StringName in UiThemeBuilder.ROLE_SIZES:
		assert_bool(UiFonts.is_pixel(role, UiFonts.SMOOTH)).is_false()


func test_pixel_sizes_are_whole_multiples_of_the_native_size() -> void:
	for role: StringName in UiThemeBuilder.ROLE_SIZES:
		for pct: int in UiFormat.SCALE_STEPS:
			var fam: StringName = UiFonts.family(role, UiFonts.PIXEL)
			var px: int = UiFonts.size_for(role, UiFonts.PIXEL, pct)
			assert_int(px % UiFonts.NATIVE[fam]).override_failure_message("%s %d%% is %d" % [role, pct, px]).is_equal(0)
			assert_int(px / UiFonts.NATIVE[fam]).is_between(1, UiFonts.MAX_MULTIPLE[fam])


func test_text_size_rule_table() -> void:
	# The rule documented in UiFonts: nearest cap height to the smooth font's.
	var expected: Dictionary = {
		&"micro": [11, 11, 22], &"body": [11, 22, 22], &"hud": [11, 22, 22], &"number": [22, 22, 33],
		&"subheading": [22, 22, 33], &"heading": [21, 21, 42], &"title": [42, 42, 42],
	}
	for role: StringName in expected:
		for i: int in 3:
			var pct: int = [100, 125, 150][i]
			assert_int(UiFonts.size_for(role, UiFonts.PIXEL, pct)).override_failure_message("%s %d%%" % [role, pct]).is_equal(expected[role][i])


func test_smooth_sizes_are_the_old_role_sizes() -> void:
	for role: StringName in UiThemeBuilder.ROLE_SIZES:
		assert_int(UiFonts.size_for(role, UiFonts.SMOOTH, 100)).is_equal(UiThemeBuilder.ROLE_SIZES[role])


func test_multiple_picks_the_nearest_cap_height_and_ties_step_up() -> void:
	# smooth 13 px body: cap 9.3 -> 1x (7) is nearer than 2x (14)
	assert_int(UiFonts.multiple(UiFonts.BODY, 13)).is_equal(1)
	# smooth 16 px: cap 11.4 -> 2x (14) is nearer than 1x (7)
	assert_int(UiFonts.multiple(UiFonts.BODY, 16)).is_equal(2)
	# Jacquard never goes past 2x
	assert_int(UiFonts.multiple(UiFonts.TITLE, 80)).is_equal(2)


func test_pixel_fonts_are_crisp_with_exact_line_metrics() -> void:
	for role: StringName in [&"body", &"heading"]:
		var f: Font = UiFonts.font_for(role, UiFonts.PIXEL)
		assert_bool(UiFonts.is_pixel_font(f)).is_true()
		var ff: FontFile = f as FontFile
		assert_int(ff.antialiasing).is_equal(TextServer.FONT_ANTIALIASING_NONE)
		assert_int(ff.hinting).is_equal(TextServer.HINTING_NONE)
		assert_int(ff.subpixel_positioning).is_equal(TextServer.SUBPIXEL_POSITIONING_DISABLED)
		assert_int(ff.fixed_size_scale_mode).is_equal(TextServer.FIXED_SIZE_SCALE_INTEGER_ONLY)
		assert_int(ff.fallbacks.size()).is_equal(0)
	var body: Font = UiFonts.font_for(&"body", UiFonts.PIXEL)
	assert_float(body.get_ascent(11)).is_equal(10.0)
	assert_float(body.get_descent(11)).is_equal(3.0)
	var title: Font = UiFonts.font_for(&"heading", UiFonts.PIXEL)
	assert_float(title.get_ascent(21)).is_equal(16.0)
	assert_float(title.get_descent(21)).is_equal(5.0)


func test_crisp_size_snaps_pixel_fonts_and_keeps_smooth_sizes() -> void:
	var body: Font = UiFonts.font_for(&"body", UiFonts.PIXEL)
	assert_int(UiFonts.crisp_size(body, 10)).is_equal(11)
	assert_int(UiFonts.crisp_size(body, 21)).is_equal(22)
	assert_int(UiFonts.crisp_size(body, 30)).is_equal(33)
	assert_float(UiFonts.font_cap(body, 22)).is_equal(14.0)
	var smooth: Font = UiFonts.smooth_font()
	assert_int(UiFonts.crisp_size(smooth, 13)).is_equal(13)


func test_apply_writes_each_style_into_the_theme() -> void:
	var t: Theme = UiThemeBuilder.build(100, UiFonts.PIXEL)
	assert_bool(UiFonts.is_pixel_font(t.get_font(&"font", &"LabelHeading"))).is_true()
	assert_bool(UiFonts.is_pixel_font(t.default_font)).is_true()
	assert_int(t.get_font_size(&"font_size", &"LabelHeading")).is_equal(21)
	UiFonts.apply(t, UiFonts.MIXED, 100)
	assert_object(t.default_font).is_null()
	assert_bool(UiFonts.is_pixel_font(t.get_font(&"font", &"LabelTitle"))).is_true()
	assert_bool(t.has_font(&"font", &"LabelBody")).is_false()
	UiFonts.apply(t, UiFonts.SMOOTH, 100)
	assert_bool(t.has_font(&"font", &"LabelHeading")).is_false()
	assert_int(t.get_font_size(&"font_size", &"LabelHeading")).is_equal(UiThemeBuilder.ROLE_SIZES[&"heading"])
	assert_int(t.get_font_size(&"font_size", &"LabelBody")).is_equal(UiThemeBuilder.ROLE_SIZES[&"body"])


func test_cap_and_descender_heights_are_whole_pixels_for_pixel_fonts() -> void:
	assert_float(UiFonts.cap_px(&"heading", UiFonts.PIXEL, 100)).is_equal(12.0)
	assert_float(UiFonts.cap_px(&"heading", UiFonts.PIXEL, 150)).is_equal(24.0)
	assert_float(UiFonts.descender_px(&"heading", UiFonts.PIXEL, 100)).is_equal(3.0)
	assert_float(UiFonts.cap_px(&"body", UiFonts.PIXEL, 125)).is_equal(14.0)


func test_jersey_style_swaps_each_pixelify_size_for_the_jersey_face_drawn_for_it() -> void:
	assert_str(String(UiFonts.style_from({"style": "jersey"}))).is_equal("jersey")
	# Where the pixel style uses Pixelify at 1x, 2x, 3x: Jersey 10, 15, 20.
	for pct: int in [100, 125, 150]:
		for role: StringName in UiThemeBuilder.ROLE_SIZES:
			var pf: StringName = UiFonts.family(role, UiFonts.PIXEL, pct)
			var jf: StringName = UiFonts.family(role, UiFonts.JERSEY_STYLE, pct)
			if pf != UiFonts.BODY:
				assert_str(String(jf)).is_equal(String(pf))
				continue
			var k: int = UiFonts.size_for(role, UiFonts.PIXEL, pct) / UiFonts.NATIVE[UiFonts.BODY]
			assert_str(String(jf)).is_equal(String(UiFonts.JERSEY_BY_MULTIPLE[mini(k, 3) - 1]))
			assert_int(UiFonts.size_for(role, UiFonts.JERSEY_STYLE, pct)).is_equal(UiFonts.NATIVE[jf])
	assert_str(String(UiFonts.family(&"heading", UiFonts.JERSEY_STYLE, 100))).is_equal(String(UiFonts.TITLE))


func test_jersey_faces_are_crisp_with_whole_pixel_caps() -> void:
	# Boundary values: native sizes 19, 27, 34 with caps 10, 15, 20 px.
	var want: Dictionary = {UiFonts.JERSEY: [19, 10.0], UiFonts.JERSEY15: [27, 15.0], UiFonts.JERSEY20: [34, 20.0]}
	for fam: StringName in want:
		var f: Font = UiFonts.family_font(fam)
		assert_bool(UiFonts.is_pixel_font(f)).is_true()
		assert_int((f as FontFile).fixed_size).is_equal(want[fam][0])
		assert_float(UiFonts.font_cap(f, want[fam][0])).is_equal(want[fam][1])
	assert_float(UiFonts.cap_px(&"body", UiFonts.JERSEY_STYLE, 100)).is_equal(10.0)
	assert_float(UiFonts.cap_px(&"body", UiFonts.JERSEY_STYLE, 125)).is_equal(15.0)
	assert_float(UiFonts.cap_px(&"micro", UiFonts.JERSEY_STYLE, 125)).is_equal(10.0)


func test_compact_style_keeps_the_narrow_face_only_for_jersey() -> void:
	assert_str(String(UiFonts.compact_style(UiFonts.JERSEY_STYLE))).is_equal(String(UiFonts.PIXEL))
	for s: StringName in [UiFonts.PIXEL, UiFonts.MIXED, UiFonts.SMOOTH]:
		assert_str(String(UiFonts.compact_style(s))).is_equal(String(s))
