extends GdUnitTestSuite
## CombatFx damage numbers, words and the crit starburst (combat.md R12,
## hud-and-menus.md rule 1, art bible 7): PixelNumerals colours and scales,
## whole-pixel rise, a fade that ends at nothing, stacking that never
## overlaps, and the starburst strip timing.

const FRAME_S: float = 0.04


func test_crit_numbers_are_spark_and_one_scale_bigger() -> void:
	assert_that(CombatFx.number_colour(true, false, false)).is_equal(UiPalette.SPARK)
	assert_that(CombatFx.number_colour(false, false, false)).is_equal(UiPalette.CANDLE)
	assert_int(CombatFx.number_scale(true)).is_equal(CombatFx.number_scale(false) + 1)
	assert_int(CombatFx.number_scale(false, 100)).is_equal(1)
	assert_int(CombatFx.number_scale(false, 150)).is_equal(2)


func test_damage_to_the_player_is_ember_red_with_a_minus_sign() -> void:
	assert_that(CombatFx.number_colour(false, false, true)).is_equal(UiPalette.EMBER_RED)
	assert_that(CombatFx.number_colour(false, false, true, true)).is_equal(UiPalette.semantic(&"damage_taken", true))
	var fx: CombatFx = auto_free(CombatFx.new())
	fx.number(Vector2(10, 10), 9, false, false, true)
	assert_str(str(fx.texts()[0]["text"])).is_equal("-9")


func test_number_colours_read_on_the_ink_outline() -> void:
	# PixelNumerals are bold 2 px stems at 21 px tall at 1080p: large text.
	for safe: bool in [false, true]:
		for flags: Array in [[false, false, false], [true, false, false], [false, true, false], [false, false, true]]:
			var c: Color = CombatFx.number_colour(flags[0], flags[1], flags[2], safe)
			assert_float(UiPalette.contrast_ratio(c, UiPalette.INK)).is_greater_equal(UiPalette.AA_LARGE)


func test_word_text_is_never_below_the_minimum_size() -> void:
	for role: StringName in [&"hud", &"body", &"heading"]:
		assert_int(CombatFx.text_size(role)).is_greater_equal(UiThemeBuilder.MIN_FONT_SIZE)


func test_rise_is_whole_pixels_and_ends_at_the_full_rise() -> void:
	assert_float(CombatFx.rise_at(0.0, 8.0, 0.3)).is_equal(0.0)
	for i: int in 31:
		var r: float = CombatFx.rise_at(i * 0.01, 8.0, 0.3)
		assert_float(r).is_equal(floorf(r))
	assert_float(CombatFx.rise_at(0.3, 8.0, 0.3)).is_equal(8.0)
	assert_float(CombatFx.rise_at(0.5, 8.0, 0.3)).is_equal(8.0)


func test_fade_holds_then_reaches_nothing() -> void:
	assert_float(CombatFx.fade_at(0.0, 0.55)).is_equal(1.0)
	assert_float(CombatFx.fade_at(0.3, 0.55)).is_equal(1.0)
	assert_float(CombatFx.fade_at(0.45, 0.55)).is_between(0.0, 1.0)
	assert_float(CombatFx.fade_at(0.55, 0.55)).is_equal(0.0)


func test_free_offset_keeps_the_spot_when_nothing_is_there() -> void:
	var taken: Array[Rect2] = []
	var off: Vector2 = CombatFx.free_offset(Rect2(0, -9, 13, 9), 8.0, taken, Vector2(8, 10))
	assert_that(off).is_equal(Vector2.ZERO)


func test_free_offset_steps_aside_then_lifts() -> void:
	var rect := Rect2(0, -9, 13, 9)
	var taken: Array[Rect2] = [Rect2(0, -17, 13, 17)]
	var off: Vector2 = CombatFx.free_offset(rect, 8.0, taken, Vector2(8, 10))
	assert_float(off.y).is_equal(0.0)
	assert_float(absf(off.x)).is_greater_equal(13.0)
	# Block the whole row: the number lifts clear of it.
	var wide: Array[Rect2] = [Rect2(-40, -17, 93, 17)]
	var lifted: Vector2 = CombatFx.free_offset(rect, 8.0, wide, Vector2(8, 18))
	assert_float(lifted.y).is_less(0.0)
	assert_bool(CombatFx.sweep_hits(Rect2(rect.position + lifted, rect.size), 8.0, wide)).is_false()


func test_free_offset_reports_no_room_when_every_slot_is_busy() -> void:
	var wall: Array[Rect2] = [Rect2(-100, -200, 200, 200)]
	var off: Vector2 = CombatFx.free_offset(Rect2(0, -9, 13, 9), 8.0, wall, Vector2(8, 18), 4)
	assert_that(off).is_equal(Vector2.INF)


func test_numbers_at_one_spot_never_overlap() -> void:
	var fx: CombatFx = auto_free(CombatFx.new())
	for i: int in 6:
		fx.number(Vector2(100, 100), 12 + i, i == 2)
	var live: Array[Dictionary] = fx.texts()
	assert_int(live.size()).is_equal(6)
	_assert_apart(live)


func test_a_flood_of_numbers_still_never_overlaps() -> void:
	var fx: CombatFx = auto_free(CombatFx.new())
	for i: int in 40:
		fx.number(Vector2(100, 100), 10 + i, i % 5 == 0)
	var live: Array[Dictionary] = fx.texts()
	assert_int(live.size()).is_greater(0)
	_assert_apart(live)


func test_side_by_side_numbers_keep_a_gap() -> void:
	# Two single digits 8 px apart would touch and read as one number.
	var taken: Array[Rect2] = [Rect2(0, -17, 7, 17)]
	var off: Vector2 = CombatFx.free_offset(Rect2(0, -9, 7, 9), 8.0, taken, Vector2(8, 18), 4, 3.0)
	assert_float(off.y).is_equal(0.0)
	assert_float(absf(off.x)).is_greater_equal(7.0 + 3.0)


func _assert_apart(live: Array[Dictionary]) -> void:
	for a: int in live.size():
		for b: int in range(a + 1, live.size()):
			assert_bool(CombatFx.text_sweep(live[a]).intersects(CombatFx.text_sweep(live[b]))).is_false()


func test_numbers_take_pixel_numeral_sizes() -> void:
	var fx: CombatFx = auto_free(CombatFx.new())
	fx.number(Vector2(10, 10), 12)
	fx.number(Vector2(200, 10), 40, true)
	fx.word(Vector2(400, 10), "+4", UiPalette.LICHEN)
	var live: Array[Dictionary] = fx.texts()
	assert_that(live[0]["size"]).is_equal(Vector2(PixelNumerals.text_size("12", 1)))
	assert_that(live[1]["size"]).is_equal(Vector2(PixelNumerals.text_size("40", 2)))
	assert_that(live[2]["size"]).is_equal(Vector2(PixelNumerals.text_size("+4", 1)))
	assert_int(fx.count()).is_equal(3)


func test_crit_starburst_plays_each_frame_once() -> void:
	assert_float(CombatFx.crit_life(FRAME_S)).is_equal_approx(FRAME_S * HudArt.CRIT_FRAMES, 0.0001)
	assert_int(CombatFx.crit_frame_at(0.0, FRAME_S)).is_equal(0)
	assert_int(CombatFx.crit_frame_at(FRAME_S * 3.5, FRAME_S)).is_equal(3)
	assert_int(CombatFx.crit_frame_at(1.0, FRAME_S)).is_equal(HudArt.CRIT_FRAMES - 1)
