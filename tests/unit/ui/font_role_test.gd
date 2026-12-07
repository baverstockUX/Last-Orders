extends GdUnitTestSuite
## The typography rule (polish round 4; ui.json "fonts" _comment): in the
## shipped jersey style every body, label, button and heading role is set in
## Jersey, and Jacquard 12 (blackletter) is kept for the title role alone,
## which is always 2x (cap 24 px).

const PCTS: Array[int] = [100, 125, 150]
const JERSEY_FACES: Array[StringName] = [UiFonts.JERSEY, UiFonts.JERSEY15, UiFonts.JERSEY20]


func test_only_the_title_role_is_blackletter_in_the_jersey_style() -> void:
	for pct: int in PCTS:
		for role: StringName in UiThemeBuilder.ROLE_SIZES:
			var fam: StringName = UiFonts.family(role, UiFonts.JERSEY_STYLE, pct)
			if role == &"title":
				assert_str(String(fam)).is_equal(String(UiFonts.TITLE))
			else:
				assert_bool(JERSEY_FACES.has(fam)).override_failure_message("%s at %d%% is %s" % [role, pct, fam]).is_true()


func test_blackletter_is_never_smaller_than_two_times() -> void:
	for pct: int in PCTS:
		var px: int = UiFonts.size_for(&"title", UiFonts.JERSEY_STYLE, pct)
		assert_int(px / UiFonts.NATIVE[UiFonts.TITLE]).is_equal(2)
		assert_float(UiFonts.cap_px(&"title", UiFonts.JERSEY_STYLE, pct)).is_equal(24.0)


func test_headings_step_through_the_jersey_faces_with_the_text_size() -> void:
	# Boundary values: the heading's cap height is 15, 15, 20 px.
	var want: Array[StringName] = [UiFonts.JERSEY15, UiFonts.JERSEY15, UiFonts.JERSEY20]
	for i: int in PCTS.size():
		assert_str(String(UiFonts.family(&"heading", UiFonts.JERSEY_STYLE, PCTS[i]))).is_equal(String(want[i]))
		assert_int(UiFonts.size_for(&"heading", UiFonts.JERSEY_STYLE, PCTS[i])).is_equal(UiFonts.NATIVE[want[i]])


func test_no_themed_type_but_the_title_label_wears_blackletter() -> void:
	var t: Theme = UiThemeBuilder.build(100, UiFonts.JERSEY_STYLE)
	var blackletter: Font = UiFonts.family_font(UiFonts.TITLE)
	for type_name: StringName in UiThemeBuilder.TYPE_ROLES:
		var is_title: bool = UiThemeBuilder.TYPE_ROLES[type_name] == &"title"
		assert_bool(t.get_font(&"font", type_name) == blackletter).override_failure_message(String(type_name)).is_equal(is_title)


func test_the_other_styles_keep_their_bible_table() -> void:
	assert_str(String(UiFonts.family(&"heading", UiFonts.PIXEL, 100))).is_equal(String(UiFonts.TITLE))
	assert_str(String(UiFonts.family(&"heading", UiFonts.MIXED, 100))).is_equal(String(UiFonts.TITLE))
	assert_str(String(UiFonts.family(&"heading", UiFonts.SMOOTH, 100))).is_equal(String(UiFonts.SMOOTH_FAMILY))
