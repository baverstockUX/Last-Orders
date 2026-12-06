extends GdUnitTestSuite
## UiKit: the shared pixel UI kit (9-slice art, theme variations, focus ring
## pulse, close disc and d20 body). Checks the art obeys the pixel rules
## (palette colours only, alpha 0 or 255, no orphan pixels, a centre in every
## slice) and that text stays readable on every face it sits on.

## Master 32 plus the two accent ramps the kit uses (art bible 4.1):
## Hearthlight (H1 to H6) for the UI, Velvet (V1 to V6) for Ysolde's table.
const MASTER_HEX: Array[String] = [
	"0E0A12", "1C1622", "2E2536", "463B4F", "6A5E6E", "988C94", "CBBFB8", "F4EDE1",
	"3A1F1A", "5C3324", "85502F", "B07444", "D9A066", "F2CF8C",
	"4A1420", "7A1F2B", "B3322F", "E0602F", "F7A13B", "FFE27A",
	"142033", "1F3550", "2F5470", "4C7F94", "7FB3B8", "C2E3DC",
	"25381F", "4F6B2E", "94B04A", "3D2459", "6B3F8C", "A574C9",
]
const HEARTH_HEX: Array[String] = ["2A140F", "5E2A12", "A84A18", "E07B23", "FFB54D", "FFE8B0"]
const VELVET_HEX: Array[String] = ["1A0B1E", "3A1238", "631C55", "8E2C6E", "C04F8A", "F08CB4"]

## Button styles and the face pixel sampled for each text colour slot of
## UiThemeBuilder.BUTTON_TEXT (normal, hover, pressed, focus, disabled).
const BUTTON_FACES: Dictionary = {
	&"btn": [&"btn_normal", &"btn_hover", &"btn_pressed", &"btn_normal", &"btn_disabled"],
	&"btn-primary": [&"btn-primary_normal", &"btn-primary_hover", &"btn-primary_pressed", &"btn-primary_normal", &"btn_disabled"],
	&"btn-danger": [&"btn-danger_normal", &"btn-danger_hover", &"btn-danger_pressed", &"btn-danger_normal", &"btn_disabled"],
}


static func _palette() -> Dictionary:
	var out: Dictionary = {}
	for list: Array[String] in [MASTER_HEX, HEARTH_HEX, VELVET_HEX]:
		for h: String in list:
			out[h.to_lower()] = true
	return out


static func _image(piece: StringName) -> Image:
	var img: Image = UiKit.texture(piece).get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	return img


## Pixels that break the pixel rules: [off palette, partial alpha, orphans].
static func _rule_breaks(img: Image) -> Array[int]:
	var pal: Dictionary = _palette()
	var off: int = 0
	var partial: int = 0
	var orphans: int = 0
	var w: int = img.get_width()
	var h: int = img.get_height()
	for y: int in h:
		for x: int in w:
			var c: Color = img.get_pixel(x, y)
			var a: int = roundi(c.a * 255.0)
			if a != 0 and a != 255:
				partial += 1
			if a != 255:
				continue
			if not pal.has(c.to_html(false).to_lower()):
				off += 1
			var neighbours: int = 0
			for dy: int in range(-1, 2):
				for dx: int in range(-1, 2):
					if (dx != 0 or dy != 0) and x + dx >= 0 and x + dx < w and y + dy >= 0 and y + dy < h:
						if img.get_pixel(x + dx, y + dy).a > 0.99:
							neighbours += 1
			if neighbours == 0:
				orphans += 1
	return [off, partial, orphans]


static func _face(piece: StringName) -> Color:
	var img: Image = _image(piece)
	return img.get_pixel(img.get_width() >> 1, img.get_height() >> 1)


func test_every_slice_loads_and_keeps_a_centre() -> void:
	for piece: StringName in UiKit.SLICES:
		var tex: Texture2D = UiKit.texture(piece)
		assert_int(tex.get_width()).override_failure_message("%s did not load" % piece).is_greater(1)
		var m: Vector4i = UiKit.margins(piece)
		if m == Vector4i.ZERO:
			continue
		assert_int(m.x + m.z).override_failure_message("%s has no horizontal centre" % piece).is_less(tex.get_width())
		assert_int(m.y + m.w).override_failure_message("%s has no vertical centre" % piece).is_less(tex.get_height())


func test_kit_art_keeps_to_the_palette_with_binary_alpha_and_no_orphans() -> void:
	for piece: StringName in UiKit.SLICES:
		var breaks: Array[int] = _rule_breaks(_image(piece))
		assert_array(breaks).override_failure_message("%s breaks pixel rules %s (off palette, partial alpha, orphans)" % [piece, breaks]).is_equal([0, 0, 0])


func test_button_text_passes_aa_on_every_face() -> void:
	for style: StringName in BUTTON_FACES:
		var colours: Array = UiThemeBuilder.BUTTON_TEXT[style]
		var faces: Array = BUTTON_FACES[style]
		for i: int in faces.size():
			var ratio: float = UiPalette.contrast_ratio(colours[i], _face(faces[i]))
			assert_float(ratio).override_failure_message("%s slot %d on %s is %.2f:1" % [style, i, faces[i], ratio]).is_greater_equal(UiPalette.AA_BODY)


func test_card_text_passes_aa_on_card_faces() -> void:
	var colours: Array = UiThemeBuilder.BUTTON_TEXT[&"card"]
	for rarity: StringName in UiKit.RARITIES:
		for pair: Array in [[&"_normal", 0], [&"_lit", 1]]:
			var piece := StringName("card-%s%s" % [rarity, pair[0]])
			assert_float(UiPalette.contrast_ratio(colours[pair[1]], _face(piece))).is_greater_equal(UiPalette.AA_BODY)
	assert_float(UiPalette.contrast_ratio(colours[4], _face(&"card-disabled_normal"))).is_greater_equal(UiPalette.AA_BODY)


func test_surfaces_match_the_art_behind_text() -> void:
	assert_that(_face(&"panel-oak_normal")).is_equal(UiKit.surface(&"oak"))
	assert_that(_face(&"panel-inset_normal")).is_equal(UiKit.surface(&"inset"))
	assert_that(_face(&"btn_normal")).is_equal(UiKit.surface(&"button"))
	assert_that(_face(&"btn-primary_normal")).is_equal(UiKit.surface(&"button_primary"))
	assert_that(_face(&"btn-danger_normal")).is_equal(UiKit.surface(&"button_danger"))
	assert_that(UiKit.surface(&"no_such_surface")).is_equal(UiPalette.SOOT)


func test_ink_text_reads_on_parchment() -> void:
	var t: Theme = UiKit.ink_theme()
	var paper: Color = UiKit.surface(&"parchment")
	for pair: Array in [[&"font_color", &"Label"], [&"font_color", &"LabelHeading"], [&"font_color", &"LabelMicro"],
			[&"default_color", &"RichTextLabel"]]:
		var ink: Color = t.get_color(pair[0], pair[1])
		assert_float(UiPalette.contrast_ratio(ink, paper)).is_greater_equal(UiPalette.AA_BODY)
	assert_int(t.get_constant(&"outline_size", &"Label")).is_equal(0)


func test_shared_theme_ink_variations_read_on_parchment() -> void:
	var t: Theme = UiThemeBuilder.build()
	for v: StringName in [&"LabelInk", &"LabelInkHeading", &"LabelInkMicro"]:
		assert_float(UiPalette.contrast_ratio(t.get_color(&"font_color", v), UiPalette.STRAW)).is_greater_equal(UiPalette.AA_BODY)


func test_card_type_names_and_unknown_rarity_falls_back_to_common() -> void:
	assert_str(str(UiKit.card_type("rare"))).is_equal("CardRare")
	assert_str(str(UiKit.card_type("BOON"))).is_equal("CardBoon")
	assert_str(str(UiKit.card_type("legendary"))).is_equal("CardCommon")
	assert_str(str(UiKit.card_panel_type("curse"))).is_equal("PanelCardCurse")
	assert_str(str(UiKit.bar_type(&"hp"))).is_equal("BarHealth")
	assert_str(str(UiKit.bar_type(&"stamina"))).is_equal("BarXp")


func test_built_theme_declares_every_kit_variation() -> void:
	var t: Theme = UiThemeBuilder.build()
	var expected: Dictionary = {
		&"PanelOak": &"PanelContainer", &"PanelInset": &"PanelContainer", &"PanelParchment": &"PanelContainer",
		&"PanelNote": &"PanelContainer", &"PanelTag": &"PanelContainer", &"PanelRibbon": &"PanelContainer",
		&"PanelFelt": &"PanelContainer", &"PanelFeltMoss": &"PanelContainer", &"PanelClear": &"PanelContainer",
		&"PanelCardDisabled": &"PanelContainer",
		&"ButtonPrimary": &"Button", &"ButtonDanger": &"Button", &"ButtonSmall": &"Button",
		&"LabelInk": &"Label", &"LabelInkHeading": &"Label", &"LabelInkMicro": &"Label",
		&"BarHealth": &"ProgressBar", &"BarMana": &"ProgressBar", &"BarXp": &"ProgressBar",
	}
	for rarity: StringName in UiKit.RARITIES:
		expected[UiKit.card_type(rarity)] = &"Button"
		expected[UiKit.card_panel_type(rarity)] = &"PanelContainer"
	for v: StringName in expected:
		assert_str(str(t.get_type_variation_base(v))).override_failure_message("%s base" % v).is_equal(str(expected[v]))


func test_kit_boxes_keep_the_old_content_margins() -> void:
	var t: Theme = UiThemeBuilder.build()
	var oak: StyleBox = t.get_stylebox(&"panel", &"PanelOak")
	assert_float(oak.get_content_margin(SIDE_LEFT)).is_equal(8.0)
	assert_float(oak.get_content_margin(SIDE_TOP)).is_equal(7.0)
	var btn: StyleBox = t.get_stylebox(&"normal", &"Button")
	assert_float(btn.get_content_margin(SIDE_LEFT)).is_equal(8.0)
	assert_float(btn.get_content_margin(SIDE_TOP)).is_equal(3.0)
	assert_float(btn.get_content_margin(SIDE_BOTTOM)).is_equal(4.0)


func test_focus_ring_sits_outside_the_control_without_a_centre() -> void:
	var ring: StyleBoxTexture = UiKit.focus_ring()
	assert_bool(ring.draw_center).is_false()
	for side: int in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		assert_float(ring.get_expand_margin(side)).is_equal(float(UiKit.FOCUS_EXPAND))


func test_focus_pulse_finds_the_shared_focus_boxes() -> void:
	var boxes: Array[StyleBoxTexture] = FocusPulse.focus_boxes(UiThemeBuilder.build())
	assert_int(boxes.size()).is_greater(0)
	var seen: Dictionary = {}
	for b: StyleBoxTexture in boxes:
		assert_bool(seen.has(b)).is_false()
		seen[b] = true
	assert_int(FocusPulse.focus_boxes(null).size()).is_equal(0)


func test_focus_pulse_breathes_between_low_and_full() -> void:
	var hz: float = 1.5
	var low: float = 0.78
	assert_float(FocusPulse.brightness(0.0, hz, low, false)).is_equal_approx(1.0, 0.0001)
	assert_float(FocusPulse.brightness(0.5 / hz, hz, low, false)).is_equal_approx(low, 0.0001)
	for i: int in 40:
		var b: float = FocusPulse.brightness(i * 0.037, hz, low, false)
		assert_float(b).is_between(low - 0.0001, 1.0001)


func test_focus_pulse_holds_still_under_reduce_motion_or_zero_rate() -> void:
	for t_s: float in [0.0, 0.21, 0.33, 1.7]:
		assert_float(FocusPulse.brightness(t_s, 1.5, 0.5, true)).is_equal(1.0)
		assert_float(FocusPulse.brightness(t_s, 0.0, 0.5, false)).is_equal(1.0)


func test_focus_pulse_configure_clamps_tuning() -> void:
	var pulse: FocusPulse = auto_free(FocusPulse.new())
	pulse.configure({"focus_pulse_hz": 9.0, "focus_pulse_low": -1.0})
	assert_float(pulse.hz).is_equal(4.0)
	assert_float(pulse.low).is_equal(0.0)
	pulse.configure("not a dictionary")
	assert_float(pulse.hz).is_equal(4.0)


func test_close_disc_is_symmetric_pixel_art_in_every_state() -> void:
	for state: StringName in ModalCloseButton.DISC_LOOKS:
		var img: Image = ModalCloseButton.disc_image(24, state)
		assert_array(_rule_breaks(img)).override_failure_message("disc %s" % state).is_equal([0, 0, 0])
		var w: int = img.get_width()
		for y: int in img.get_height():
			for x: int in w:
				var a: bool = img.get_pixel(x, y).a > 0.5
				var b: bool = img.get_pixel(w - 1 - x, y).a > 0.5
				assert_bool(a).override_failure_message("disc %s not symmetric at %d,%d" % [state, x, y]).is_equal(b)


func test_d20_body_is_palette_pixel_art_with_an_ink_outline() -> void:
	for look: StringName in D20Glyph.TONES:
		for s: int in [16, 32, 64]:
			var img: Image = D20Glyph.body_image(s, look)
			assert_array(_rule_breaks(img)).override_failure_message("d20 %s %d" % [look, s]).is_equal([0, 0, 0])
			var cx: int = s >> 1
			assert_float(img.get_pixel(cx, cx).a).is_equal(1.0)
			# the top vertex is on the Ink outline
			var top_y: int = 0
			while top_y < s and img.get_pixel(cx, top_y).a < 0.5:
				top_y += 1
			assert_that(img.get_pixel(cx, top_y)).is_equal(UiPalette.INK)


func test_d20_body_keeps_its_size_when_squashed_or_flashed() -> void:
	var img: Image = D20Glyph.body_image(40, &"crit", 3, true)
	assert_int(img.get_width()).is_equal(40)
	assert_int(img.get_height()).is_equal(40)
	assert_array(_rule_breaks(img)).is_equal([0, 0, 0])


func test_button_side_edges_tile_without_splitting_a_nail() -> void:
	# The side strips of a button tile down its height, so every row of the
	# centre band must match: a nail half in the band shows up split.
	var pieces: Array[StringName] = []
	for piece: StringName in UiKit.SLICES:
		var p: String = str(piece)
		if p.begins_with("btn") or p.begins_with("tab_") or p.begins_with("focus-ring"):
			pieces.append(piece)
	assert_int(pieces.size()).is_greater(10)
	for piece: StringName in pieces:
		var img: Image = _image(piece)
		var m: Vector4i = UiKit.margins(piece)
		var w: int = img.get_width()
		var columns: Array[int] = []
		for x: int in m.x:
			columns.append(x)
		for x: int in range(w - m.z, w):
			columns.append(x)
		for x: int in columns:
			var first: Color = img.get_pixel(x, m.y)
			for y: int in range(m.y + 1, img.get_height() - m.w):
				assert_that(img.get_pixel(x, y)).override_failure_message("%s side strip changes at %d,%d" % [piece, x, y]).is_equal(first)
