extends GdUnitTestSuite
## HudArt, XpRing, LuckToken and RollPopup art: the combat HUD is pixel art
## at 1x on the master palette (art bible 7 and 8.2), cut from the UI kit.


# A 6 x 4 test piece: caps "A" and "B" in columns 0 and 5, middle "1 2 3 4".
func _piece() -> Image:
	var img := Image.create_empty(6, 4, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y: int in 4:
		img.set_pixel(0, y, UiPalette.INK)
		img.set_pixel(5, y, UiPalette.GOLD)
		for x: int in range(1, 5):
			img.set_pixel(x, y, HudArt.EMBER_RAMP[x - 1])
	return img


# The art bible's master 32 (4.1) plus the Hearthlight ramp, which is allowed
# in UI (4.2).
const PALETTE: PackedStringArray = [
	"0E0A12", "1C1622", "2E2536", "463B4F", "6A5E6E", "988C94", "CBBFB8", "F4EDE1",
	"3A1F1A", "5C3324", "85502F", "B07444", "D9A066", "F2CF8C",
	"4A1420", "7A1F2B", "B3322F", "E0602F", "F7A13B", "FFE27A",
	"142033", "1F3550", "2F5470", "4C7F94", "7FB3B8", "C2E3DC",
	"25381F", "4F6B2E", "94B04A", "3D2459", "6B3F8C", "A574C9",
	"2A140F", "5E2A12", "A84A18", "E07B23", "FFB54D", "FFE8B0",
]


func _palette() -> Array[Color]:
	var out: Array[Color] = []
	for h: String in PALETTE:
		out.append(Color("#" + h))
	return out


func _on_palette(img: Image) -> bool:
	var pal: Array[Color] = _palette()
	for y: int in img.get_height():
		for x: int in img.get_width():
			var c: Color = img.get_pixel(x, y)
			if c.a8 != 0 and c.a8 != 255:
				return false
			if c.a8 == 0:
				continue
			var hit: bool = false
			for p: Color in pal:
				if p.r8 == c.r8 and p.g8 == c.g8 and p.b8 == c.b8:
					hit = true
					break
			if not hit:
				return false
	return true


func test_compose_keeps_caps_and_tiles_the_middle() -> void:
	var out: Image = HudArt.compose(_piece(), 13, 1, 1, PackedInt32Array([0, 1, 2, 3]))
	assert_int(out.get_width()).is_equal(13)
	assert_int(out.get_height()).is_equal(4)
	assert_bool(out.get_pixel(0, 0).is_equal_approx(UiPalette.INK)).is_true()
	assert_bool(out.get_pixel(12, 2).is_equal_approx(UiPalette.GOLD)).is_true()
	# The middle repeats 1 2 3 4 1 2 3 4 1 2 3: tiled, never stretched.
	for x: int in range(1, 12):
		assert_bool(out.get_pixel(x, 1).is_equal_approx(HudArt.EMBER_RAMP[(x - 1) % 4])).is_true()


func test_slim_chip_trail_matches_the_bar_it_sits_in() -> void:
	# The chip trail sits inside the health bar (10 rows) and the slim mana
	# bar (6 rows).
	assert_int(HudArt.bar_height(&"chip", false)).is_equal(HudArt.bar_height(&"hp", false))
	assert_int(HudArt.bar_height(&"chip", true)).is_equal(HudArt.bar_height(&"mana", true))
	assert_int(HudArt.bar_height(&"mana", true)).is_equal(HudArt.SLIM_ROWS)


func test_shift_steps_along_the_ramp_and_clamps() -> void:
	var out: Image = HudArt.shift(_piece(), HudArt.EMBER_RAMP, 1)
	assert_bool(out.get_pixel(1, 0).is_equal_approx(UiPalette.BLOOD)).is_true()
	assert_bool(out.get_pixel(4, 0).is_equal_approx(UiPalette.GOLD)).is_true()
	# Off-ramp colours stay.
	assert_bool(out.get_pixel(0, 0).is_equal_approx(UiPalette.INK)).is_true()
	var far: Image = HudArt.shift(_piece(), HudArt.EMBER_RAMP, 9)
	assert_bool(far.get_pixel(1, 0).is_equal_approx(UiPalette.SPARK)).is_true()


func test_kit_bars_are_whole_pixel_palette_art_at_any_width() -> void:
	for look: StringName in [&"hp", &"mana", &"boss", &"chip"]:
		for slim: bool in [false, true]:
			for w: int in [40, 120, 301]:
				var frame: Image = HudArt.bar_frame(look, w, slim, false).get_image()
				var fill: Image = HudArt.bar_fill(look, w, slim, false, 0).get_image()
				assert_int(frame.get_width()).is_equal(w)
				assert_int(frame.get_height()).is_equal(HudArt.bar_height(look, slim))
				assert_bool(_on_palette(frame)).is_true()
				assert_bool(_on_palette(fill)).is_true()


func test_mana_is_the_slim_bar_and_health_the_tall_one() -> void:
	# Colour-blind cue (hud-and-menus.md rule 2): bar heights 10 and 6.
	assert_int(HudArt.bar_height(&"hp", false)).is_equal(10)
	assert_int(HudArt.bar_height(&"mana", true)).is_equal(6)


func test_health_and_boss_bars_share_the_decision_3_colours() -> void:
	# Ink backing with a Wine lip; Ember red fill, Flame top row, Blood
	# bottom row (round 3 decision 3).
	for look: StringName in [&"hp", &"boss"]:
		var frame: Image = HudArt.bar_frame(look, 40, false, false).get_image()
		var fill: Image = HudArt.bar_fill(look, 40, false, false, 0).get_image()
		var rows: Vector2i = HudArt.inner_rows(look, false)
		var x: int = HudArt.caps(look).x + 4
		assert_bool(frame.get_pixel(x, rows.x).is_equal_approx(UiPalette.WINE)).is_true()
		assert_bool(frame.get_pixel(x, rows.x + 2).is_equal_approx(UiPalette.INK)).is_true()
		assert_bool(fill.get_pixel(x, rows.x).is_equal_approx(UiPalette.FLAME)).is_true()
		assert_bool(fill.get_pixel(x, rows.x + 2).is_equal_approx(UiPalette.EMBER_RED)).is_true()
		assert_bool(fill.get_pixel(x, rows.x + rows.y - 1).is_equal_approx(UiPalette.BLOOD)).is_true()


func test_chip_trail_is_oak_and_the_flash_is_candle() -> void:
	var chip: Image = HudArt.bar_fill(&"chip", 40, false, false, 0).get_image()
	var rows: Vector2i = HudArt.inner_rows(&"chip", false)
	var x: int = HudArt.caps(&"chip").x + 4
	var oak: Array[Color] = HudArt.OAK_RAMP
	var c: Color = chip.get_pixel(x, rows.x + 1)
	assert_bool(oak.any(func(o: Color) -> bool: return o.is_equal_approx(c))).is_true()
	var flash: Image = HudArt.bar_fill(&"hp", 40, false, false, 0, true).get_image()
	assert_bool(flash.get_pixel(x, rows.x + 1).is_equal_approx(UiPalette.CANDLE)).is_true()


func test_low_health_frame_steps_in_at_the_cut_corners() -> void:
	var rects: Array[Rect2] = StatBar.alert_rects(40, 10)
	var covered: Callable = func(px: Vector2) -> bool:
		return rects.any(func(r: Rect2) -> bool: return r.has_point(px + Vector2(0.5, 0.5)))
	# The outer corners stay clear; the bar's own clear corner pixels fill.
	for corner: Vector2 in [Vector2(-1, -1), Vector2(40, -1), Vector2(-1, 10), Vector2(40, 10)]:
		assert_bool(covered.call(corner)).is_false()
	for corner: Vector2 in [Vector2(0, 0), Vector2(39, 0), Vector2(0, 9), Vector2(39, 9)]:
		assert_bool(covered.call(corner)).is_true()
	assert_bool(covered.call(Vector2(20, -1))).is_true()
	assert_bool(covered.call(Vector2(-1, 5))).is_true()


func test_studs_and_luck_tokens_are_palette_art() -> void:
	assert_bool(_on_palette(HudArt.stud(true).get_image())).is_true()
	assert_bool(_on_palette(HudArt.stud(false).get_image())).is_true()
	assert_bool(_on_palette(LuckToken.texture(true).get_image())).is_true()
	assert_bool(_on_palette(LuckToken.texture(false).get_image())).is_true()


func test_empty_luck_slot_has_the_same_silhouette_and_no_light_iron() -> void:
	var full: PackedStringArray = LuckToken.rows(true)
	var empty: PackedStringArray = LuckToken.rows(false)
	assert_int(empty.size()).is_equal(full.size())
	for y: int in full.size():
		for x: int in full[y].length():
			assert_bool(empty[y][x] == ".").is_equal(full[y][x] == ".")
		assert_bool(empty[y].contains("b") or empty[y].contains("w")).is_false()
	assert_bool("".join(full).contains("w")).is_true()


func test_xp_ring_fills_whole_pixels_clockwise_from_twelve() -> void:
	assert_int(XpRing.filled_count(0.0)).is_equal(0)
	var full: int = XpRing.filled_count(1.0)
	assert_int(full).is_greater(60)
	var last: int = 0
	for i: int in 21:
		var n: int = XpRing.filled_count(i / 20.0)
		assert_int(n).is_greater_equal(last)
		last = n
	# A quarter fills the top right: the pixel right of twelve o'clock is lit,
	# the one left of it is not.
	var c: int = XpRing.SIZE / 2
	assert_bool(XpRing.is_filled(c, 3, 0.25)).is_true()
	assert_bool(XpRing.is_filled(c - 1, 3, 0.25)).is_false()
	assert_bool(XpRing.is_filled(XpRing.SIZE - 4, c, 0.25)).is_false()
	assert_bool(XpRing.is_filled(XpRing.SIZE - 4, c - 1, 0.25)).is_true()


func test_xp_ring_is_pixel_art_not_an_antialiased_arc() -> void:
	for f: float in [0.0, 0.37, 1.0]:
		for lit: bool in [false, true]:
			assert_bool(_on_palette(XpRing.image(f, lit))).is_true()


func test_xp_ring_level_up_flash_fills_the_groove_in_straw_and_honey_only() -> void:
	# The level-up flash keeps off the crit colours: no Candle or Spark in the
	# groove, and the whole groove lights whatever the progress.
	var lit: Image = XpRing.image(0.1, true)
	for y: int in XpRing.SIZE:
		for x: int in XpRing.SIZE:
			var k: int = XpRing.pixel_class(x, y)
			var c: Color = lit.get_pixel(x, y)
			if k == XpRing.PX_GROOVE_OUTER:
				assert_bool(c.is_equal_approx(UiPalette.STRAW)).is_true()
			elif k == XpRing.PX_GROOVE_INNER:
				assert_bool(c.is_equal_approx(UiPalette.HONEY)).is_true()
	assert_int(_count(lit, UiPalette.CANDLE)).is_equal(0)


func test_crit_starburst_strip_is_palette_art_and_skips_candle_when_flashing_is_reduced() -> void:
	for f: int in HudArt.CRIT_FRAMES:
		var img: Image = HudArt.crit_frame(f).get_image()
		assert_int(img.get_width()).is_equal(HudArt.CRIT_FRAME_PX)
		assert_int(img.get_height()).is_equal(HudArt.CRIT_FRAME_PX)
		assert_bool(_on_palette(img)).is_true()
		var calm: Image = HudArt.crit_frame(f, true).get_image()
		for y: int in calm.get_height():
			for x: int in calm.get_width():
				var c: Color = calm.get_pixel(x, y)
				assert_bool(c.a8 == 255 and c.is_equal_approx(UiPalette.CANDLE)).is_false()
	# The first frame is the hot Candle core; the last has broken up.
	assert_int(_count(HudArt.crit_frame(0).get_image(), UiPalette.CANDLE)).is_greater(0)
	assert_int(_opaque(HudArt.crit_frame(HudArt.CRIT_FRAMES - 1).get_image())).is_less(_opaque(HudArt.crit_frame(3).get_image()))


func test_hud_sprites_are_palette_art_at_their_sizes() -> void:
	var sizes: Dictionary = {
		"icon_crit-star_16x16": 16, "icon_level-up_16x16": 16, "icon_save-tick_12x12": 12,
		"icon_save-cross_12x12": 12, "icon_stat-might_9x9": 9, "icon_stat-finesse_9x9": 9,
		"icon_stat-wits_9x9": 9, "icon_stat-charm_9x9": 9,
	}
	for stem: String in sizes:
		var img: Image = HudArt.sprite(stem).get_image()
		assert_int(img.get_width()).is_equal(int(sizes[stem]))
		assert_int(img.get_height()).is_equal(int(sizes[stem]))
		assert_bool(_on_palette(img)).is_true()
	assert_bool(_on_palette(HudArt.sprite("ui_hud-card-save_normal_24x16").get_image())).is_true()
	assert_bool(_on_palette(HudArt.card_stud().get_image())).is_true()


func test_level_up_chevron_keeps_off_the_crit_colours() -> void:
	var img: Image = HudArt.sprite("icon_level-up_16x16").get_image()
	for c: Color in [UiPalette.GOLD, UiPalette.SPARK]:
		assert_int(_count(img, c)).is_equal(0)
	assert_int(_count(img, UiPalette.STRAW) + _count(img, UiPalette.HONEY)).is_greater(0)


func test_popups_take_theme_variations_only() -> void:
	assert_str(String(RollPopup.variation_for(&"crit"))).is_equal("LabelNumber")
	assert_str(String(RollPopup.variation_for(&"level"))).is_equal("LabelBody")
	assert_str(String(RollPopup.variation_for(&"save_ok"))).is_equal("LabelMicro")
	for style: StringName in UiFonts.STYLES:
		assert_int(RollPopup.font_size_for(&"crit", 100, style)).is_greater(RollPopup.font_size_for(&"level", 100, style))
		assert_int(RollPopup.font_size_for(&"level", 100, style)).is_greater_equal(RollPopup.font_size_for(&"save_ok", 100, style))


func _count(img: Image, colour: Color) -> int:
	var n: int = 0
	for y: int in img.get_height():
		for x: int in img.get_width():
			var c: Color = img.get_pixel(x, y)
			if c.a8 == 255 and c.is_equal_approx(colour):
				n += 1
	return n


func _opaque(img: Image) -> int:
	var n: int = 0
	for y: int in img.get_height():
		for x: int in img.get_width():
			if img.get_pixel(x, y).a8 == 255:
				n += 1
	return n


func test_save_cards_use_micro_text_and_never_go_below_minimum() -> void:
	assert_bool(RollPopup.is_card(&"save_ok")).is_true()
	assert_bool(RollPopup.is_card(&"crit")).is_false()
	assert_int(RollPopup.font_size_for(&"save_fail")).is_equal(UiThemeBuilder.role_size(&"micro"))
	assert_int(RollPopup.font_size_for(&"save_ok", 150)).is_greater_equal(UiThemeBuilder.MIN_FONT_SIZE)
