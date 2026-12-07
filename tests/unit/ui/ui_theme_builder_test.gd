extends GdUnitTestSuite
## UiThemeBuilder: text roles in every font style (UiFonts), outlines or
## pixel drop shadows on world text, ribbon margins that keep headings clear
## of the stitching, and readable disabled buttons.


func test_role_sizes_are_comfortable_and_never_below_minimum() -> void:
	# The smooth font keeps the old comfortable sizes.
	assert_int(UiThemeBuilder.role_size(&"body", 100, UiFonts.SMOOTH)).is_greater_equal(13)
	assert_int(UiThemeBuilder.role_size(&"micro", 100, UiFonts.SMOOTH)).is_greater_equal(11)
	# The pixel body font sits at its native size (cap height 7 art px).
	assert_int(UiThemeBuilder.role_size(&"body", 100, UiFonts.PIXEL)).is_equal(UiFonts.NATIVE[UiFonts.BODY])
	for style: StringName in UiFonts.STYLES:
		assert_int(UiThemeBuilder.role_size(&"heading", 100, style)).is_greater(UiThemeBuilder.role_size(&"body", 100, style))
		assert_int(UiThemeBuilder.role_size(&"title", 100, style)).is_greater(UiThemeBuilder.role_size(&"heading", 100, style))
		for role: StringName in UiThemeBuilder.ROLE_SIZES:
			for pct: int in UiFormat.SCALE_STEPS:
				assert_int(UiThemeBuilder.role_size(role, pct, style)).is_greater_equal(UiThemeBuilder.MIN_FONT_SIZE)


func test_role_size_scales_with_text_size() -> void:
	assert_int(UiThemeBuilder.role_size(&"body", 150, UiFonts.SMOOTH)).is_equal(20)
	assert_int(UiThemeBuilder.role_size(&"heading", 125, UiFonts.SMOOTH)).is_equal(23)
	assert_int(UiThemeBuilder.role_size(&"body", 150, UiFonts.PIXEL)).is_equal(22)
	assert_int(UiThemeBuilder.role_size(&"heading", 125, UiFonts.PIXEL)).is_equal(21)
	assert_int(UiThemeBuilder.role_size(&"unknown")).is_equal(UiThemeBuilder.role_size(&"body"))


func test_built_theme_uses_role_sizes() -> void:
	var t: Theme = UiThemeBuilder.build(125)
	assert_int(t.get_font_size(&"font_size", &"LabelBody")).is_equal(UiThemeBuilder.role_size(&"body", 125))
	assert_int(t.get_font_size(&"font_size", &"LabelHud")).is_equal(UiThemeBuilder.role_size(&"hud", 125))
	assert_int(t.default_font_size).is_equal(UiThemeBuilder.role_size(&"body", 125))


func test_world_text_has_outline_shadow_and_tabular_figures() -> void:
	# Smooth: an Ink outline plus a soft shadow, and tabular figures.
	var t: Theme = UiThemeBuilder.build(100, UiFonts.SMOOTH)
	for v: StringName in [&"LabelHud", &"LabelTitle", &"LabelCallout"]:
		assert_int(t.get_constant(&"outline_size", v)).is_greater_equal(UiThemeBuilder.WORLD_OUTLINE)
		assert_float(t.get_color(&"font_shadow_color", v).a).is_greater(0.0)
	var f: Font = t.get_font(&"font", &"LabelHud")
	assert_bool(f is FontVariation).is_true()
	var tag: int = TextServerManager.get_primary_interface().name_to_tag("tnum")
	assert_int(int((f as FontVariation).opentype_features.get(tag, 0))).is_equal(1)


func test_pixel_world_text_has_a_whole_pixel_drop_shadow_and_no_outline() -> void:
	var t: Theme = UiThemeBuilder.build(100, UiFonts.PIXEL)
	for v: StringName in [&"LabelHud", &"LabelTitle", &"LabelCallout"]:
		assert_int(t.get_constant(&"outline_size", v)).is_equal(0)
		assert_that(t.get_color(&"font_shadow_color", v)).is_equal(UiPalette.INK)
		assert_int(t.get_constant(&"shadow_offset_x", v)).is_equal(1)
		assert_int(t.get_constant(&"shadow_offset_y", v)).is_equal(1)
	assert_bool(UiFonts.is_pixel_font(t.get_font(&"font", &"LabelHud"))).is_true()


func test_wrapped_text_has_line_spacing() -> void:
	var t: Theme = UiThemeBuilder.build()
	assert_int(t.get_constant(&"line_spacing", &"Label")).is_equal(UiThemeBuilder.LINE_SPACING)
	assert_int(t.get_constant(&"line_separation", &"RichTextLabel")).is_equal(UiThemeBuilder.LINE_SPACING)


func test_button_text_passes_aa_on_its_faces() -> void:
	var t: Theme = UiThemeBuilder.build()
	assert_float(UiPalette.contrast_ratio(t.get_color(&"font_disabled_color", &"Button"), UiPalette.UMBRA)).is_greater_equal(UiPalette.AA_BODY)
	assert_float(UiPalette.contrast_ratio(t.get_color(&"font_color", &"Button"), UiPalette.DARK_OAK)).is_greater_equal(UiPalette.AA_BODY)


func test_tag_face_is_soot_so_coloured_tags_pass() -> void:
	var img: Image = UiThemeBuilder.tag_image()
	assert_that(img.get_pixel(6, 6)).is_equal(UiPalette.SOOT)


func test_rich_text_follows_the_body_role() -> void:
	var t: Theme = UiThemeBuilder.build(150)
	assert_int(t.get_font_size(&"normal_font_size", &"RichTextLabel")).is_equal(UiThemeBuilder.role_size(&"body", 150))
	assert_int(t.get_font_size(&"bold_font_size", &"RichTextLabel")).is_equal(UiThemeBuilder.role_size(&"body", 150))


func test_live_role_size_matches_the_text_size_setting() -> void:
	assert_int(UiThemeBuilder.live_role_size(&"body")).is_equal(UiThemeBuilder.role_size(&"body", UiThemeBuilder.live_text_pct()))
	assert_bool(UiFormat.SCALE_STEPS.has(UiThemeBuilder.live_text_pct())).is_true()


func test_world_label_is_shadowed_and_role_sized() -> void:
	var l: Label = auto_free(Label.new())
	UiThemeBuilder.style_world_label(l, &"micro", UiPalette.BONE)
	assert_int(l.get_theme_font_size(&"font_size")).is_equal(UiThemeBuilder.live_role_size(&"micro"))
	assert_that(l.get_theme_color(&"font_color")).is_equal(UiPalette.BONE)
	assert_float(l.get_theme_color(&"font_shadow_color").a).is_greater(0.0)
	if UiFonts.is_pixel(&"micro", UiFonts.live_style()):
		# pixel fonts: a 1 px Ink drop shadow, no engine outline
		assert_int(l.get_theme_constant(&"outline_size")).is_equal(0)
		assert_that(l.get_theme_color(&"font_shadow_color")).is_equal(UiPalette.INK)
	else:
		assert_int(l.get_theme_constant(&"outline_size")).is_equal(UiThemeBuilder.WORLD_OUTLINE)
		assert_that(l.get_theme_color(&"font_outline_color")).is_equal(UiPalette.INK)


func test_text_width_grows_with_size() -> void:
	# Pixel fonts snap to whole multiples of their native size, so compare
	# sizes two multiples apart in any style.
	assert_float(UiThemeBuilder.text_width("Wave 2 / 3", 40)).is_greater(UiThemeBuilder.text_width("Wave 2 / 3", 11))
	assert_float(UiThemeBuilder.text_width("", 13)).is_zero()


func test_callout_is_a_label_variation_in_the_number_role() -> void:
	var t: Theme = UiThemeBuilder.build(100, UiFonts.PIXEL)
	assert_str(String(t.get_type_variation_base(&"LabelCallout"))).is_equal("Label")
	assert_int(t.get_font_size(&"font_size", &"LabelCallout")).is_equal(UiThemeBuilder.role_size(&"number", 100, UiFonts.PIXEL))
	assert_that(t.get_color(&"font_color", &"LabelCallout")).is_equal(UiPalette.STRAW)


func test_ribbon_label_sits_between_the_stitches_in_every_style_and_size() -> void:
	for style: StringName in UiFonts.STYLES:
		for pct: int in UiFormat.SCALE_STEPS:
			var m: Vector4 = UiThemeBuilder.ribbon_content(style, pct)
			var px: int = UiThemeBuilder.role_size(&"heading", pct, style)
			var f: Font = UiFonts.font_for(&"heading", style)
			var ascent: float = f.get_ascent(px)
			var height: float = m.y + ascent + f.get_descent(px) + m.w
			var cap_top: float = m.y + ascent - UiFonts.cap_px(&"heading", style, pct)
			var ink_bottom: float = m.y + ascent - 1.0 + UiFonts.descender_px(&"heading", style, pct)
			var why: String = "%s %d%%" % [style, pct]
			assert_float(cap_top - UiThemeBuilder.RIBBON_STITCH_TOP).override_failure_message(why).is_greater_equal(UiThemeBuilder.RIBBON_CLEARANCE + 1)
			var stitch_bottom: float = height - 1.0 - UiThemeBuilder.RIBBON_STITCH_BOTTOM
			assert_float(stitch_bottom - ink_bottom).override_failure_message(why).is_greater_equal(UiThemeBuilder.RIBBON_CLEARANCE + 1)


func test_pixel_heading_makes_the_ribbon_its_art_height() -> void:
	var m: Vector4 = UiThemeBuilder.ribbon_content(UiFonts.PIXEL, 100)
	var f: Font = UiFonts.font_for(&"heading", UiFonts.PIXEL)
	var px: int = UiThemeBuilder.role_size(&"heading", 100, UiFonts.PIXEL)
	assert_float(m.y + f.get_height(px) + m.w).is_equal(float(UiKit.texture(&"ribbon_normal").get_height()))


func test_text_size_change_updates_the_ribbon_margins() -> void:
	var t: Theme = UiThemeBuilder.build(100, UiFonts.PIXEL)
	UiThemeBuilder.apply_text_scale(t, 150, UiFonts.PIXEL)
	var box: StyleBox = t.get_stylebox(&"panel", &"PanelRibbonHearth")
	var m: Vector4 = UiThemeBuilder.ribbon_content(UiFonts.PIXEL, 150)
	assert_float(box.content_margin_top).is_equal(m.y)
	assert_float(box.content_margin_bottom).is_equal(m.w)


# ---------------------------------------------------------------- button feel

func test_hover_boxes_lift_one_pixel_and_pressed_boxes_sink_one() -> void:
	var t: Theme = UiThemeBuilder.build()
	for type_name: StringName in [&"Button", &"ButtonSmall", &"ButtonPrimary", &"ButtonDanger"]:
		var normal: StyleBox = t.get_stylebox(&"normal", type_name)
		var hover: StyleBoxTexture = t.get_stylebox(&"hover", type_name) as StyleBoxTexture
		var pressed: StyleBoxTexture = t.get_stylebox(&"pressed", type_name) as StyleBoxTexture
		# Face: one pixel up, one pixel down, the same height.
		assert_float(hover.expand_margin_top).is_equal(1.0)
		assert_float(hover.expand_margin_bottom).is_equal(-1.0)
		assert_float(pressed.expand_margin_top).is_equal(-1.0)
		assert_float(pressed.expand_margin_bottom).is_equal(1.0)
		# Text moves with the face and the button's size never changes.
		assert_float(hover.content_margin_top).is_equal(normal.content_margin_top - 1.0)
		assert_float(pressed.content_margin_top).is_equal(normal.content_margin_top + 1.0)
		for box: StyleBox in [hover, pressed]:
			assert_float(box.content_margin_top + box.content_margin_bottom).is_equal(normal.content_margin_top + normal.content_margin_bottom)
			assert_that(box.get_minimum_size()).is_equal(normal.get_minimum_size())
	assert_float(t.get_stylebox(&"pressed", &"Button").content_margin_top).is_equal(UiThemeBuilder.BUTTON_CONTENT_PRESSED.y)
	assert_float(t.get_stylebox(&"pressed", &"ButtonSmall").content_margin_top).is_equal(UiThemeBuilder.SMALL_CONTENT_PRESSED.y)


func test_the_button_ring_rides_up_with_the_face_and_cards_keep_theirs_centred() -> void:
	var t: Theme = UiThemeBuilder.build()
	var ring: StyleBoxTexture = t.get_stylebox(&"focus", &"Button") as StyleBoxTexture
	assert_float(ring.expand_margin_top).is_equal(UiKit.FOCUS_EXPAND + 1.0)
	assert_float(ring.expand_margin_bottom).is_equal(UiKit.FOCUS_EXPAND - 1.0)
	var card_ring: StyleBoxTexture = t.get_stylebox(&"focus", &"CardRare") as StyleBoxTexture
	assert_float(card_ring.expand_margin_top).is_equal(float(UiKit.FOCUS_EXPAND))
	assert_float(card_ring.expand_margin_bottom).is_equal(float(UiKit.FOCUS_EXPAND))
	# Both rings still breathe.
	assert_bool(FocusPulse.focus_boxes(t).has(ring)).is_true()
	assert_bool(FocusPulse.focus_boxes(t).has(t.get_stylebox(&"focus", &"HSlider"))).is_true()


func test_reduce_motion_flattens_every_lift_and_puts_it_back() -> void:
	var t: Theme = UiThemeBuilder.build()
	var boxes: Array[StyleBoxTexture] = ButtonFeel.marked(t)
	assert_int(boxes.size()).is_greater(6)
	var rest: Vector4 = UiThemeBuilder.BUTTON_CONTENT
	for sb: StyleBoxTexture in boxes:
		ButtonFeel.write(sb, ButtonFeel.shift_for(sb.get_meta(ButtonFeel.META_ROLE), 1, 1, true))
	var hover: StyleBoxTexture = t.get_stylebox(&"hover", &"Button") as StyleBoxTexture
	var pressed: StyleBoxTexture = t.get_stylebox(&"pressed", &"Button") as StyleBoxTexture
	var ring: StyleBoxTexture = t.get_stylebox(&"focus", &"Button") as StyleBoxTexture
	for box: StyleBoxTexture in [hover, pressed]:
		assert_float(box.expand_margin_top).is_equal(0.0)
		assert_float(box.expand_margin_bottom).is_equal(0.0)
		assert_float(box.content_margin_top).is_equal(rest.y)
		assert_float(box.content_margin_bottom).is_equal(rest.w)
	assert_float(ring.expand_margin_top).is_equal(float(UiKit.FOCUS_EXPAND))
	for sb: StyleBoxTexture in boxes:
		ButtonFeel.write(sb, ButtonFeel.shift_for(sb.get_meta(ButtonFeel.META_ROLE), 1, 1, false))
	assert_float(hover.expand_margin_top).is_equal(1.0)
	assert_float(pressed.content_margin_top).is_equal(rest.y + 1.0)


func test_shift_is_whole_pixels_per_role() -> void:
	assert_int(ButtonFeel.shift_for(ButtonFeel.ROLE_HOVER, 1, 1, false)).is_equal(1)
	assert_int(ButtonFeel.shift_for(ButtonFeel.ROLE_RING, 2, 1, false)).is_equal(2)
	assert_int(ButtonFeel.shift_for(ButtonFeel.ROLE_PRESSED, 1, 1, false)).is_equal(-1)
	assert_int(ButtonFeel.shift_for(ButtonFeel.ROLE_HOVER, 1, 1, true)).is_equal(0)
	assert_int(ButtonFeel.shift_for(&"other", 1, 1, false)).is_equal(0)


func test_button_feel_configure_clamps_tuning() -> void:
	var feel: ButtonFeel = auto_free(ButtonFeel.new(UiThemeBuilder.build()))
	feel.configure({"hover_lift_px": 9, "press_sink_px": -4, "focus_lifts": false})
	assert_int(feel.hover_lift_px).is_equal(3)
	assert_int(feel.press_sink_px).is_equal(0)
	assert_bool(feel.focus_lifts).is_false()
	feel.configure("nonsense")
	assert_int(feel.hover_lift_px).is_equal(3)


func test_focus_borrows_the_hover_face_only_for_plain_enabled_buttons() -> void:
	# Theme lookups need the tree: the buttons sit under a themed holder.
	var holder: Control = auto_free(Control.new())
	holder.theme = UiThemeBuilder.build()
	add_child(holder)
	var plain := Button.new()
	holder.add_child(plain)
	assert_bool(ButtonFeel.lends_to(plain)).is_true()
	var off := Button.new()
	off.disabled = true
	holder.add_child(off)
	assert_bool(ButtonFeel.lends_to(off)).is_false()
	var card := Button.new()
	card.theme_type_variation = &"CardRare"
	holder.add_child(card)
	assert_bool(ButtonFeel.lends_to(card)).is_false()
	var own := Button.new()
	own.add_theme_stylebox_override(&"normal", StyleBoxEmpty.new())
	holder.add_child(own)
	assert_bool(ButtonFeel.lends_to(own)).is_false()
	var label := Label.new()
	holder.add_child(label)
	assert_bool(ButtonFeel.lends_to(label)).is_false()
