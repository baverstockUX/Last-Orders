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
## Focus samples the hover face: ButtonFeel lends it to the focused button.  # [lane:screens]
const BUTTON_FACES: Dictionary = {
	&"btn": [&"btn_normal", &"btn_hover", &"btn_pressed", &"btn_hover", &"btn_disabled"],  # [lane:screens]
	&"btn-primary": [&"btn-primary_normal", &"btn-primary_hover", &"btn-primary_pressed", &"btn-primary_hover", &"btn_disabled"],  # [lane:screens]
	&"btn-danger": [&"btn-danger_normal", &"btn-danger_hover", &"btn-danger_pressed", &"btn-danger_hover", &"btn_disabled"],  # [lane:screens]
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


func test_ribbon_label_keeps_straw_on_an_inked_page() -> void:
	var page: PanelContainer = auto_free(PanelContainer.new())
	page.theme = UiThemeBuilder.build()
	var inked := PanelContainer.new()
	UiKit.use_ink(inked)
	page.add_child(inked)
	var ribbon_label := Label.new()
	ribbon_label.theme_type_variation = &"LabelRibbon"
	inked.add_child(ribbon_label)
	var body := Label.new()
	inked.add_child(body)
	add_child(page)
	assert_that(ribbon_label.get_theme_color(&"font_color")).is_equal(UiPalette.STRAW)
	assert_that(body.get_theme_color(&"font_color")).is_equal(UiPalette.SOOT)
	remove_child(page)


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
		&"PanelParchmentBurnt": &"PanelContainer", &"PanelRibbonHearth": &"PanelContainer",
		&"BarXpLine": &"ProgressBar",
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


# ------------------------------------------------- round 2 kit art and API

static func _hex(c: Color) -> String:
	return c.to_html(false).to_lower()


## Opaque pixel counts by lower-case hex inside [param rect].
static func _counts(img: Image, rect: Rect2i) -> Dictionary:
	var out: Dictionary = {}
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			var c: Color = img.get_pixel(x, y)
			if c.a < 0.99:
				continue
			var k: String = _hex(c)
			out[k] = int(out.get(k, 0)) + 1
	return out


static func _most_common(counts: Dictionary) -> String:
	var best: String = ""
	var best_n: int = -1
	for k: String in counts:
		if int(counts[k]) > best_n:
			best = k
			best_n = int(counts[k])
	return best


## The tiled centre of a 9-slice piece.
static func _centre_tile(piece: StringName) -> Rect2i:
	var tex: Texture2D = UiKit.texture(piece)
	var m: Vector4i = UiKit.margins(piece)
	return Rect2i(m.x, m.y, tex.get_width() - m.x - m.z, tex.get_height() - m.y - m.w)


## Opaque pixels on the outside of the art (an edge or a clear 4-neighbour)
## that are not Ink.
static func _non_ink_edge_pixels(img: Image) -> int:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var bad: int = 0
	for y: int in h:
		for x: int in w:
			var c: Color = img.get_pixel(x, y)
			if c.a < 0.99:
				continue
			var outside: bool = false
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q := Vector2i(x, y) + d
				if q.x < 0 or q.y < 0 or q.x >= w or q.y >= h or img.get_pixelv(q).a < 0.5:
					outside = true
			if outside and c != UiPalette.INK:
				bad += 1
	return bad


## The pixel [param depth] px in from side [param side] (0 top, 1 bottom,
## 2 left, 3 right) at position [param i] along it.
static func _edge_pixel(side: int, i: int, depth: int, w: int, h: int) -> Vector2i:
	match side:
		0:
			return Vector2i(i, depth)
		1:
			return Vector2i(i, h - 1 - depth)
		2:
			return Vector2i(depth, i)
	return Vector2i(w - 1 - depth, i)


func test_old_tab_names_still_resolve() -> void:
	assert_bool(UiKit.texture(&"tab_unselected") == UiKit.texture(&"tab_normal")).is_true()
	assert_bool(UiKit.texture(&"tab_hovered") == UiKit.texture(&"tab_hover")).is_true()
	assert_that(UiKit.margins(&"tab_hovered")).is_equal(UiKit.margins(&"tab_hover"))
	assert_that(UiKit.margins(&"tab_unselected")).is_equal(UiKit.margins(&"tab_normal"))
	var t: Theme = UiThemeBuilder.build()
	for state: StringName in [&"tab_selected", &"tab_unselected", &"tab_hovered", &"tab_disabled"]:
		assert_bool(t.has_stylebox(state, &"TabBar")).override_failure_message("TabBar %s" % state).is_true()


func test_ribbon_moods_and_the_xp_line_map_to_their_variations() -> void:
	assert_str(str(UiKit.ribbon_type(&"hearth"))).is_equal("PanelRibbonHearth")
	assert_str(str(UiKit.ribbon_type(&"blood"))).is_equal("PanelRibbon")
	assert_str(str(UiKit.ribbon_type(&"gloomy"))).is_equal("PanelRibbon")
	assert_str(str(UiKit.bar_type(&"xp_line"))).is_equal("BarXpLine")
	var t: Theme = UiThemeBuilder.build()
	var line: StyleBox = t.get_stylebox(&"background", &"BarXpLine")
	assert_float(line.get_minimum_size().y).is_less_equal(4.0)


func test_divider_is_a_kit_rule_that_ignores_the_mouse() -> void:
	for ornament: bool in [true, false]:
		var rule: Control = auto_free(UiKit.divider(ornament, 64.0))
		assert_str(str(rule.name)).is_equal("KitDivider")
		assert_that(rule.custom_minimum_size).is_equal(Vector2(64, 7))
		assert_int(rule.mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)
		assert_int(rule.size_flags_horizontal).is_equal(Control.SIZE_EXPAND_FILL)
	assert_int(UiKit.texture(&"divider-knot").get_height()).is_equal(UiKit.texture(&"divider_h").get_height())


func test_buttons_and_focus_ring_keep_an_ink_outer_edge_in_every_state() -> void:
	# Art bible 8.2: Ink outside, then the highlight. The hover Candle ring
	# sits inside the Ink so the edge holds on parchment (critics A4, B7).
	var checked: int = 0
	for piece: StringName in UiKit.SLICES:
		var p: String = str(piece)
		if not (p.begins_with("btn") or p.begins_with("focus-ring")):
			continue
		var bad: int = _non_ink_edge_pixels(_image(piece))
		assert_int(bad).override_failure_message("%s: %d outer pixels are not Ink" % [piece, bad]).is_equal(0)
		checked += 1
	assert_int(checked).is_equal(11)


func test_hover_buttons_light_the_inner_ring_with_candle() -> void:
	for piece: StringName in [&"btn_hover", &"btn-primary_hover", &"btn-danger_hover"]:
		var img: Image = _image(piece)
		var w: int = img.get_width()
		var h: int = img.get_height()
		var mid_y: int = h >> 1
		var mid_x: int = w >> 1
		for pair: Array in [[Vector2i(0, mid_y), Vector2i(1, mid_y)], [Vector2i(w - 1, mid_y), Vector2i(w - 2, mid_y)],
				[Vector2i(mid_x, 0), Vector2i(mid_x, 1)], [Vector2i(mid_x, h - 1), Vector2i(mid_x, h - 2)]]:
			assert_that(img.get_pixelv(pair[0])).override_failure_message("%s outer at %s" % [piece, pair[0]]).is_equal(UiPalette.INK)
			assert_that(img.get_pixelv(pair[1])).override_failure_message("%s inner at %s" % [piece, pair[1]]).is_equal(UiPalette.CANDLE)


func test_primary_and_danger_faces_carry_grain() -> void:
	for piece: StringName in [&"btn-primary_normal", &"btn-primary_hover", &"btn-primary_pressed",
			&"btn-danger_normal", &"btn-danger_hover", &"btn-danger_pressed", &"btn_normal"]:
		# The grain runs in streaks just under the lit row and just over the
		# underside, in the edge strips that tile along the button (critics
		# A4 and B5); the middle stays clear for the label.
		var m: Vector4i = UiKit.margins(piece)
		var size := Vector2i(UiKit.texture(piece).get_size())
		var tile := Rect2i(m.x, 2, size.x - m.x - m.z, size.y - 6)
		var counts: Dictionary = _counts(_image(piece), tile)
		var face: String = _most_common(counts)
		var grain: float = 1.0 - float(counts[face]) / float(tile.get_area())
		assert_int(counts.size()).override_failure_message("%s face is flat" % piece).is_greater(1)
		assert_float(grain).override_failure_message("%s grain covers %.3f" % [piece, grain]).is_between(0.01, 0.35)


func test_focus_ring_is_candle_over_hearth_between_ink_lines() -> void:
	# Critic r2 (A7): the outer band is Candle, the Interactable colour, so
	# the ring stays a light line on Gold frames and primary planks too.
	var img: Image = _image(&"focus-ring_normal")
	var counts: Dictionary = _counts(img, Rect2i(Vector2i.ZERO, img.get_size()))
	var allowed: Array[String] = [_hex(UiPalette.INK), _hex(UiPalette.CANDLE), _hex(UiPalette.HEARTH_3)]
	for k: String in counts:
		assert_bool(allowed.has(k)).override_failure_message("focus ring holds #%s" % k).is_true()
	# The outer band (one in from the Ink edge) is Candle, the inner Hearth 3.
	var mid: int = img.get_width() >> 1
	assert_that(img.get_pixel(mid, 0)).is_equal(UiPalette.INK)
	assert_that(img.get_pixel(mid, 1)).is_equal(UiPalette.CANDLE)
	assert_that(img.get_pixel(mid, 2)).is_equal(UiPalette.HEARTH_3)
	assert_that(img.get_pixel(mid, 3)).is_equal(UiPalette.INK)
	# The deep band holds on parchment, the bright band on dark wood.
	assert_float(UiPalette.contrast_ratio(UiPalette.HEARTH_3, UiKit.surface(&"parchment"))).is_greater_equal(UiPalette.AA_LARGE)
	assert_float(UiPalette.contrast_ratio(UiPalette.CANDLE, UiKit.surface(&"oak"))).is_greater_equal(UiPalette.AA_BODY)


func test_no_kit_piece_spends_the_natural_twenty_trio_or_mixes_accent_ramps() -> void:
	# Art bible 4.3: Gold, Spark and Candle together belong to the natural 20.
	var trio: Array[String] = [_hex(UiPalette.GOLD), _hex(UiPalette.SPARK), _hex(UiPalette.CANDLE)]
	var hearth: Dictionary = {}
	var velvet: Dictionary = {}
	for h: String in HEARTH_HEX:
		hearth[h.to_lower()] = true
	for v: String in VELVET_HEX:
		velvet[v.to_lower()] = true
	for piece: StringName in UiKit.SLICES:
		var img: Image = _image(piece)
		var counts: Dictionary = _counts(img, Rect2i(Vector2i.ZERO, img.get_size()))
		var all_three: bool = trio.all(func(k: String) -> bool: return counts.has(k))
		assert_bool(all_three).override_failure_message("%s holds Gold, Spark and Candle together" % piece).is_false()
		var uses_h: bool = counts.keys().any(func(k: Variant) -> bool: return hearth.has(k))
		var uses_v: bool = counts.keys().any(func(k: Variant) -> bool: return velvet.has(k))
		assert_bool(uses_h and uses_v).override_failure_message("%s mixes two accent ramps" % piece).is_false()


func test_radio_is_a_round_symmetric_disc() -> void:
	# 12 px circle, runs 4, 2, 1, 1 per quarter (critic A5).
	var widths: Array[int] = [0, 4, 8, 10, 10, 12, 12, 12, 12, 10, 10, 8, 4, 0]
	for piece: StringName in [&"radio_off", &"radio_on", &"radio_off-disabled", &"radio_on-disabled"]:
		var img: Image = _image(piece)
		var w: int = img.get_width()
		var h: int = img.get_height()
		var mismatched: int = 0
		var rows: Array[int] = []
		for y: int in h:
			var row: int = 0
			for x: int in w:
				var a: bool = img.get_pixel(x, y).a > 0.5
				if a:
					row += 1
				if a != (img.get_pixel(w - 1 - x, y).a > 0.5) or a != (img.get_pixel(x, h - 1 - y).a > 0.5):
					mismatched += 1
			rows.append(row)
		assert_int(mismatched).override_failure_message("%s is not symmetric" % piece).is_equal(0)
		assert_array(rows).override_failure_message("%s rows %s" % [piece, rows]).is_equal(widths)


func test_felt_nap_is_short_strokes_never_single_pixels() -> void:
	for piece: StringName in [&"felt_velvet", &"felt_moss"]:
		var img: Image = _image(piece)
		var tile: Rect2i = _centre_tile(piece)
		var base: String = _most_common(_counts(img, tile))
		var nap: int = 0
		var lone: int = 0
		for y: int in range(tile.position.y, tile.end.y):
			for x: int in range(tile.position.x, tile.end.x):
				var k: String = _hex(img.get_pixel(x, y))
				if k == base:
					continue
				nap += 1
				var paired: bool = false
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					# the centre tiles, so its neighbours wrap
					var qx: int = tile.position.x + posmod(x + d.x - tile.position.x, tile.size.x)
					var qy: int = tile.position.y + posmod(y + d.y - tile.position.y, tile.size.y)
					if _hex(img.get_pixel(qx, qy)) == k:
						paired = true
				if not paired:
					lone += 1
		assert_int(lone).override_failure_message("%s has %d lone nap pixels" % [piece, lone]).is_equal(0)
		assert_float(float(nap) / float(tile.get_area())).override_failure_message("%s nap share" % piece).is_between(0.01, 0.05)


func test_parchment_edges_tear_in_steps_of_one_pixel_up_to_two_deep() -> void:
	# Art bible 7: a 2 px torn edge. Along every tiled side the Ink edge sits
	# 0, 1 or 2 px in, moves 1 px at a time (also across the tile seam) and
	# holds each depth for at least 3 px, so there are no lone nubs.
	for piece: StringName in [&"panel-parchment_normal", &"panel-parchment_burnt", &"panel-parchment_small"]:
		var img: Image = _image(piece)
		var m: Vector4i = UiKit.margins(piece)
		var w: int = img.get_width()
		var h: int = img.get_height()
		for side: int in 4:
			var along_x: bool = side < 2
			var lo: int = m.x if along_x else m.y
			var hi: int = (w - m.z) if along_x else (h - m.w)
			var depths: Array[int] = []
			var not_ink: int = 0
			for i: int in range(lo, hi):
				var d: int = 0
				while d < 6 and img.get_pixelv(_edge_pixel(side, i, d, w, h)).a < 0.5:
					d += 1
				depths.append(d)
				if img.get_pixelv(_edge_pixel(side, i, d, w, h)) != UiPalette.INK:
					not_ink += 1
			var n: int = depths.size()
			var step: int = 0
			var start: int = -1
			for i: int in n:
				step = maxi(step, absi(depths[i] - depths[(i + 1) % n]))
				if start < 0 and depths[i] != depths[(i + n - 1) % n]:
					start = i
			var shortest: int = n
			if start >= 0:
				var run: int = 0
				for j: int in n:
					var i: int = (start + j) % n
					if j > 0 and depths[i] != depths[(i + n - 1) % n]:
						shortest = mini(shortest, run)
						run = 0
					run += 1
				shortest = mini(shortest, run)
			var where: String = "%s side %d %s" % [piece, side, depths]
			assert_int(not_ink).override_failure_message(where + " edge not Ink").is_equal(0)
			assert_int(depths.max()).override_failure_message(where + " too deep").is_less_equal(2)
			assert_int(step).override_failure_message(where + " jumps").is_less_equal(1)
			assert_int(shortest).override_failure_message(where + " has a nub").is_greater_equal(3)


func test_parchment_centre_holds_sparse_fibres_on_straw() -> void:
	# Critics A3 and B9: a little fibre and foxing (under 4 per cent), no
	# Hearthlight specks.
	for piece: StringName in [&"panel-parchment_normal", &"panel-parchment_burnt"]:
		var tile: Rect2i = _centre_tile(piece)
		var counts: Dictionary = _counts(_image(piece), tile)
		assert_str(_most_common(counts)).is_equal(_hex(UiPalette.STRAW))
		var other: float = 1.0 - float(counts[_hex(UiPalette.STRAW)]) / float(tile.get_area())
		assert_float(other).override_failure_message("%s texture %.4f" % [piece, other]).is_between(0.005, 0.04)
		for h: String in HEARTH_HEX:
			assert_bool(counts.has(h.to_lower())).override_failure_message("%s has a #%s speck" % [piece, h]).is_false()


func test_ribbon_cloth_matches_its_surface_and_headings_read_on_it() -> void:
	for pair: Array in [[&"ribbon_normal", &"ribbon"], [&"ribbon_hearth", &"ribbon_hearth"]]:
		var counts: Dictionary = _counts(_image(pair[0]), Rect2i(20, 7, 56, 14))
		var cloth: Color = UiKit.surface(pair[1])
		assert_str(_most_common(counts)).override_failure_message("%s cloth" % pair[0]).is_equal(_hex(cloth))
		# LabelHeading (Straw, 18 px) is large text; body labels are Candle.
		var t: Theme = UiThemeBuilder.build()
		assert_float(UiPalette.contrast_ratio(t.get_color(&"font_color", &"LabelHeading"), cloth)).is_greater_equal(UiPalette.AA_LARGE)
		assert_float(UiPalette.contrast_ratio(t.get_color(&"font_color", &"Label"), cloth)).is_greater_equal(UiPalette.AA_BODY)


func test_boss_trim_reads_on_soot_with_an_ember_pinstripe() -> void:
	# Critic A2: Pewter top light (5.5:1 on Soot) and an F3 pinstripe inside
	# the Ink.
	var img: Image = _image(&"card-boss_normal")
	var x: int = img.get_width() >> 1
	var y: int = 0
	while img.get_pixel(x, y).a < 0.5:
		y += 1
	assert_that(img.get_pixel(x, y)).is_equal(UiPalette.INK)
	var light: Color = img.get_pixel(x, y + 1)
	assert_float(UiPalette.contrast_ratio(light, UiPalette.SOOT)).is_greater_equal(UiPalette.AA_LARGE)
	y += 1
	while img.get_pixel(x, y) != UiPalette.INK:
		y += 1
	assert_that(img.get_pixel(x, y + 1)).is_equal(UiPalette.EMBER_RED)


func test_keycap_is_a_chamfered_pixel_cap_lit_from_the_top() -> void:
	# Critic r2 (A4): Ink outline, 2-step chamfer, Ash top rail, Dusk face,
	# 9-slice 4 px margins.
	var img: Image = _image(&"keycap_normal")
	assert_that(Vector2i(img.get_size())).is_equal(Vector2i(12, 12))
	assert_that(UiKit.margins(&"keycap_normal")).is_equal(Vector4i(4, 4, 4, 4))
	var w: int = img.get_width()
	var h: int = img.get_height()
	for p: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(w - 1, h - 1), Vector2i(w - 2, h - 1)]:
		assert_float(img.get_pixelv(p).a).override_failure_message("corner %s not cut" % p).is_equal(0.0)
	assert_that(img.get_pixel(1, 1)).is_equal(UiPalette.INK)
	assert_that(img.get_pixel(w >> 1, 0)).is_equal(UiPalette.INK)
	assert_that(img.get_pixel(w >> 1, 1)).is_equal(UiPalette.ASH)
	assert_that(img.get_pixel(w >> 1, h >> 1)).is_equal(UiPalette.DUSK)
	assert_that(img.get_pixel(w >> 1, h - 1)).is_equal(UiPalette.INK)
	# the tiled centre rows are all face, so a tall cap never repeats an edge
	for y: int in range(4, h - 4):
		for x: int in range(1, w - 1):
			assert_that(img.get_pixel(x, y)).is_equal(UiPalette.DUSK)


func test_ribbon_keeps_its_stitching_and_ends_in_the_fixed_margins() -> void:
	# Critic r2 (A6, B2): 22 clear rows between the stitches; rows that tile
	# when a ribbon grows hold no stitch, rod cap or tail edge.
	for piece: StringName in [&"ribbon_normal", &"ribbon_hearth"]:
		var img: Image = _image(piece)
		var m: Vector4i = UiKit.margins(piece)
		var h: int = img.get_height()
		assert_int(h).is_equal(40)
		var top_row: int = UiThemeBuilder.RIBBON_STITCH_TOP
		var bottom_row: int = h - 1 - UiThemeBuilder.RIBBON_STITCH_BOTTOM
		assert_int(top_row).is_less(m.y)
		assert_int(bottom_row).is_greater_equal(h - m.w)
		var stitch_top: Color = img.get_pixel(m.x + 1, top_row)
		var stitch_bottom: Color = img.get_pixel(m.x + 1, bottom_row)
		var cloth: Color = img.get_pixel(m.x + 1, top_row + 4)
		assert_bool(stitch_top != cloth and stitch_bottom != cloth).override_failure_message("%s stitch rows" % piece).is_true()
		for y: int in range(top_row + 1, bottom_row):
			for x: int in range(12, img.get_width() - 12):
				var c: Color = img.get_pixel(x, y)
				assert_bool(c == stitch_top or c == stitch_bottom).override_failure_message("%s stitch at %d,%d" % [piece, x, y]).is_false()
		for y: int in range(m.y + 1, h - m.w):
			for x: int in img.get_width():
				if x >= m.x and x < img.get_width() - m.z:
					continue
				# transparent pixels match whatever colour the importer bled into them
				var a: Color = img.get_pixel(x, y)
				var b: Color = img.get_pixel(x, m.y)
				var same: bool = (a.a < 0.5 and b.a < 0.5) or a == b
				assert_bool(same).override_failure_message("%s row %d differs from row %d at x %d" % [piece, y, m.y, x]).is_true()


func test_studs_and_nails_are_lit_from_the_top_and_brackets_mirror() -> void:
	# Critic r2 (B14, A nice-to-have): both top pixels lit, both bottom ones
	# shaded; the oak panel's studs are Gold with a Spark pixel.
	for piece: StringName in [&"btn_normal", &"btn_hover", &"btn-primary_normal", &"btn-danger_normal", &"btn_disabled"]:
		var img: Image = _image(piece)
		var top: int = 3
		assert_that(img.get_pixel(3, top)).override_failure_message("%s nail top" % piece).is_equal(img.get_pixel(4, top))
		assert_that(img.get_pixel(3, top + 1)).override_failure_message("%s nail bottom" % piece).is_equal(img.get_pixel(4, top + 1))
		assert_bool(img.get_pixel(3, top) != img.get_pixel(3, top + 1)).is_true()
	var normal: Image = _image(&"btn_normal")
	assert_that(normal.get_pixel(3, 3)).is_equal(UiPalette.SPARK)
	assert_that(normal.get_pixel(3, 4)).is_equal(UiPalette.HEARTH_3)
	var oak: Image = _image(&"panel-oak_normal")
	assert_that(oak.get_pixel(3, 2)).is_equal(UiPalette.SPARK)
	assert_that(oak.get_pixel(3, 3)).is_equal(UiPalette.GOLD)
	assert_that(oak.get_pixel(2, 2)).is_equal(oak.get_pixel(4, 2))
	assert_that(oak.get_pixel(2, 4)).is_equal(oak.get_pixel(4, 4))
	var w: int = oak.get_width()
	for y: int in 12:
		for x: int in 12:
			assert_that(oak.get_pixel(w - 1 - x, y)).override_failure_message("top brackets differ at %d,%d" % [x, y]).is_equal(oak.get_pixel(x, y))


func test_burnt_parchment_has_no_lone_specks() -> void:
	# Critic r2 (A, B): the 43 single pixels along the burnt rim are merged.
	var img: Image = _image(&"panel-parchment_burnt")
	var lone: int = 0
	for y: int in img.get_height():
		for x: int in img.get_width():
			var c: Color = img.get_pixel(x, y)
			if c.a < 0.5 or c == UiPalette.INK:
				continue
			var paired: bool = false
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q: Vector2i = Vector2i(x, y) + d
				if q.x >= 0 and q.y >= 0 and q.x < img.get_width() and q.y < img.get_height() and img.get_pixelv(q) == c:
					paired = true
			if not paired:
				lone += 1
	assert_int(lone).is_equal(0)


func test_primary_plank_is_hearthlight_not_gold() -> void:
	# Critic r2 (B9): Gold and Spark stay special to the dice.
	for piece: StringName in [&"btn-primary_normal", &"btn-primary_hover", &"btn-primary_pressed"]:
		var counts: Dictionary = _counts(_image(piece), Rect2i(Vector2i.ZERO, _image(piece).get_size()))
		assert_bool(counts.has(_hex(UiPalette.GOLD))).override_failure_message("%s holds Gold" % piece).is_false()
		assert_bool(counts.has(_hex(UiPalette.SPARK))).override_failure_message("%s holds Spark" % piece).is_false()
	assert_that(_face(&"btn-primary_normal")).is_equal(UiPalette.HEARTH_4)


func test_d20_sprites_exist_at_the_bible_sizes() -> void:
	for s: int in D20Glyph.SPRITE_SIZES:
		for look: StringName in D20Glyph.TONES:
			var img: Image = D20Glyph.sprite_image(s, look)
			assert_object(img).override_failure_message("no %s sprite at %d" % [look, s]).is_not_null()
			assert_that(Vector2i(img.get_size())).is_equal(Vector2i(s, s))
			assert_array(_rule_breaks(img)).override_failure_message("d20 sprite %s %d" % [look, s]).is_equal([0, 0, 0])
		assert_object(D20Glyph.sprite_image(s, &"face-mask")).is_not_null()
	assert_object(D20Glyph.sprite_image(40, &"bone")).is_null()


func test_d20_materials_follow_the_bible() -> void:
	# Bone N6 to N8 (lines Ash); Ysolde's die Velvet V2 to V4 (lines V1, a V5
	# rim and glint), both with Ink outlines.
	var bone: Dictionary = _counts(D20Glyph.sprite_image(64, &"bone"), Rect2i(0, 0, 64, 64))
	for k: String in bone:
		assert_bool([_hex(UiPalette.INK), _hex(UiPalette.ASH), _hex(UiPalette.PEWTER), _hex(UiPalette.BONE), _hex(UiPalette.CANDLE)].has(k)) \
			.override_failure_message("bone die holds #%s" % k).is_true()
	var velvet: Dictionary = _counts(D20Glyph.sprite_image(64, &"velvet"), Rect2i(0, 0, 64, 64))
	for k: String in velvet:
		assert_bool(k == _hex(UiPalette.INK) or VELVET_HEX.slice(0, 5).has(k.to_upper())).override_failure_message("velvet die holds #%s" % k).is_true()
	assert_that((D20Glyph.LOOKS[&"velvet"] as Array)[4]).is_equal(UiPalette.GOLD)
	assert_that((D20Glyph.LOOKS[&"bone"] as Array)[4]).is_equal(UiPalette.SOOT)


func test_d20_squash_drops_rows_and_flash_lights_the_face() -> void:
	var still: Image = D20Glyph.body_image(64, &"velvet")
	var squashed: Image = D20Glyph.body_image(64, &"velvet", 2)
	assert_that(Vector2i(squashed.get_size())).is_equal(Vector2i(64, 64))
	for x: int in 64:
		assert_float(squashed.get_pixel(x, 0).a).is_equal(0.0)
		assert_that(squashed.get_pixel(x, 63)).is_equal(still.get_pixel(x, 63))
	var lit: Image = D20Glyph.body_image(64, &"velvet", 0, true)
	var face_row: int = (D20Glyph.SPRITE_FACE[64] as Array)[1] - 4
	assert_that(lit.get_pixel(32, face_row)).is_equal(UiPalette.CANDLE)
	assert_bool(still.get_pixel(32, face_row) != UiPalette.CANDLE).is_true()


func test_d20_numerals_are_bitmap_at_whole_scales() -> void:
	var die: D20Glyph = auto_free(D20Glyph.new())
	die.die_size = 64
	assert_int(die.numeral_scale()).is_equal(2)
	die.die_size = 32
	assert_int(die.numeral_scale()).is_equal(1)
	die.numeral_size = 24
	assert_int(die.numeral_scale()).is_equal(2)
	var rows: Vector2i = D20Glyph.face_rows(64)
	assert_int(rows.y - rows.x).is_greater_equal(PixelNumerals.text_size("20", 2).y)
