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


func test_slim_rows_keep_the_outline_and_four_fill_rows() -> void:
	# The kit bar is 10 rows with the fill in rows 3 to 7.
	var rows: PackedInt32Array = HudArt.bar_rows(10, 3, 5, true)
	assert_int(rows.size()).is_equal(HudArt.SLIM_ROWS)
	assert_array(Array(rows)).is_equal([0, 3, 4, 6, 7, 9])
	assert_int(HudArt.bar_rows(10, 3, 5, false).size()).is_equal(10)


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


func test_boss_fill_is_hotter_than_the_players() -> void:
	var hp: Image = HudArt.bar_fill(&"hp", 40, false, false, 0).get_image()
	var boss: Image = HudArt.bar_fill(&"boss", 40, false, false, 0).get_image()
	var row: int = HudArt.inner_rows(&"hp", false).x + 2
	var x: int = HudArt.caps(&"hp").x + 2
	assert_bool(hp.get_pixel(x, row).is_equal_approx(boss.get_pixel(x, row))).is_false()
	assert_bool(boss.get_pixel(x, row).is_equal_approx(UiPalette.EMBER_RED)).is_true()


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


func test_crit_burst_frames_are_palette_art_and_skip_candle_when_flashing_is_reduced() -> void:
	for f: int in RollPopup.BURST_FRAMES:
		assert_bool(_on_palette(RollPopup.burst_image(f))).is_true()
	var calm: Image = RollPopup.burst_image(0, false, true)
	for y: int in calm.get_height():
		for x: int in calm.get_width():
			assert_bool(calm.get_pixel(x, y).is_equal_approx(UiPalette.CANDLE)).is_false()


func test_save_cards_use_micro_text_and_never_go_below_minimum() -> void:
	assert_bool(RollPopup.is_card(&"save_ok")).is_true()
	assert_bool(RollPopup.is_card(&"crit")).is_false()
	assert_int(RollPopup.font_size_for(&"save_fail")).is_equal(UiThemeBuilder.role_size(&"micro"))
	assert_int(RollPopup.font_size_for(&"save_ok", 150)).is_greater_equal(UiThemeBuilder.MIN_FONT_SIZE)
