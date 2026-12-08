extends GdUnitTestSuite
## Screens art round 4 (production/qa/evidence/scorecard/critics/screens-round3.md):
## the rules behind the fixes, so they hold without a screenshot.

const RunMapScript = preload("res://src/run/map/run_map.gd")

const CANDLE := Color("#F4EDE1")
const H3 := Color("#A84A18")
const H4 := Color("#E07B23")
const H5 := Color("#FFB54D")


# A 6 x 6 ring in the focus ring's layout: Ink edge, Candle line, Hearth 3
# line, Ink inner edge (transparent centre).
func _ring_image() -> Image:
	var img := Image.create_empty(8, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for i: int in 4:
		var c: Color = [UiPalette.INK, CANDLE, H3, UiPalette.INK][i]
		for x: int in range(i, 8 - i):
			img.set_pixel(x, i, c)
			img.set_pixel(x, 7 - i, c)
			img.set_pixel(i, x, c)
			img.set_pixel(7 - i, x, c)
	return img


func _count(img: Image, c: Color) -> int:
	var n: int = 0
	for y: int in img.get_height():
		for x: int in img.get_width():
			var p: Color = img.get_pixel(x, y)
			if p.a > 0.5 and Color(p.r, p.g, p.b).to_rgba32() == Color(c.r, c.g, c.b).to_rgba32():
				n += 1
	return n


# --- Focus: the breath never dims the Candle line ---------------------------

func test_focus_breath_rests_on_the_first_step_and_peaks_on_the_last() -> void:
	assert_int(FocusPulse.step_for(1.0, 0.78, 3)).is_equal(0)
	assert_int(FocusPulse.step_for(0.78, 0.78, 3)).is_equal(2)
	assert_int(FocusPulse.step_for(0.89, 0.78, 3)).is_equal(1)
	# One step, or a pulse that never breathes, always rests.
	assert_int(FocusPulse.step_for(0.5, 0.78, 1)).is_equal(0)
	assert_int(FocusPulse.step_for(0.5, 1.0, 3)).is_equal(0)


func test_focus_breath_under_reduce_motion_holds_the_authored_ring() -> void:
	for t_s: float in [0.0, 0.2, 0.33, 0.9]:
		var k: float = FocusPulse.brightness(t_s, 1.5, 0.78, true)
		assert_int(FocusPulse.step_for(k, 0.78, 3)).is_equal(0)


func test_every_breath_step_keeps_the_candle_line_exact() -> void:
	var base: ImageTexture = ImageTexture.create_from_image(_ring_image())
	var steps: Array[Color] = [H3, H4, H5]
	var textures: Array[Texture2D] = FocusPulse.ring_variants(base, steps)
	assert_int(textures.size()).is_equal(3)
	var candle_n: int = _count(_ring_image(), CANDLE)
	var inner_n: int = _count(_ring_image(), H3)
	for i: int in textures.size():
		var img: Image = textures[i].get_image()
		assert_int(_count(img, CANDLE)).override_failure_message("step %d dimmed the Candle line" % i).is_equal(candle_n)
		assert_int(_count(img, steps[i])).is_equal(inner_n)
		assert_int(_count(img, UiPalette.INK)).is_equal(_count(_ring_image(), UiPalette.INK))


func test_focus_pulse_reads_its_steps_from_data() -> void:
	var pulse: FocusPulse = auto_free(FocusPulse.new())
	pulse.configure({"focus_pulse_steps": ["#A84A18", "#E07B23", "not a colour"]})
	assert_int(pulse.steps.size()).is_equal(2)
	assert_bool(pulse.steps[1].is_equal_approx(H4)).is_true()
	pulse.configure({"focus_pulse_steps": []})
	assert_int(pulse.steps.size()).is_equal(2)


func test_shipped_focus_steps_are_palette_hearthlight() -> void:
	var raw: Variant = GameData.db.balance_value("ui", "ui_kit.focus_pulse_steps", []) if GameData.db != null and GameData.db.is_loaded() else []
	if not (raw is Array) or (raw as Array).is_empty():
		return
	assert_str(str((raw as Array)[0]).to_upper()).is_equal("#A84A18")
	for v: Variant in raw:
		assert_bool(["#A84A18", "#E07B23", "#FFB54D", "#FFE8B0", "#5E2A12"].has(str(v).to_upper())).is_true()


# --- Tavern prompts: the pointer stays on the station -----------------------

func test_prompt_plate_centres_over_its_station() -> void:
	assert_float(InteractionPrompt.panel_left(100.0, 500.0, Vector2(8, 1272))).is_equal(-50.0)


func test_prompt_plate_slides_off_the_wall_but_keeps_its_pointer() -> void:
	# The front door at x 53: a 144 px plate would start left of the wall.
	var left: float = InteractionPrompt.panel_left(144.0, 53.0, Vector2(8, 1272))
	assert_float(53.0 + left).is_equal(8.0)
	# The pointer still sits inside the plate, clear of its ends.
	assert_bool(-left >= float(InteractionPrompt.TAIL_INSET)).is_true()
	assert_bool(-left <= 144.0 - float(InteractionPrompt.TAIL_INSET)).is_true()
	var right: float = InteractionPrompt.panel_left(144.0, 1250.0, Vector2(8, 1272))
	assert_float(1250.0 + right + 144.0).is_equal(1272.0)


func test_prompt_pointer_never_leaves_a_plate_pinned_to_a_wall() -> void:
	# A station right at the wall: the plate may not slide past its pointer.
	var left: float = InteractionPrompt.panel_left(80.0, 2.0, Vector2(8, 1272))
	assert_bool(-left >= float(InteractionPrompt.TAIL_INSET)).is_true()


# --- Map card: a count stays with its noun; rewards stack when they wrap -----

func test_greedy_line_keeps_counts_with_their_nouns() -> void:
	var copy: Dictionary = {"greedy": "Greedy lane: {elites}, {gold} gold, a relic.", "elite_many": "{n} elites", "elite_one": "1 elite"}
	var line: String = ChamberCopy.lane_line(RouteLanes.GREEDY, {"elites": 2, "purse": 88}, copy)
	assert_str(line).contains("2" + ChamberCopy.NBSP + "elites")
	assert_str(line).contains("88" + ChamberCopy.NBSP + "gold")
	assert_str(line.replace(ChamberCopy.NBSP, " ")).is_equal("Greedy lane: 2 elites, 88 gold, a relic.")


func test_rewards_that_fit_stay_on_one_line() -> void:
	var widths: Array[float] = [30.0, 20.0, 25.0]
	assert_float(RunMapScript._InfoCard.reward_block_width(widths, 5.0, 200.0)).is_equal(0.0)


func test_rewards_that_wrap_go_one_per_line_at_the_widest() -> void:
	var widths: Array[float] = [60.0, 50.0, 40.0, 55.0]
	assert_float(RunMapScript._InfoCard.reward_block_width(widths, 5.0, 120.0)).is_equal(60.0)
	# Never wider than the room.
	assert_float(RunMapScript._InfoCard.reward_block_width([150.0, 10.0] as Array[float], 5.0, 120.0)).is_equal(120.0)


func test_lane_marks_under_the_key_strip_are_not_drawn() -> void:
	assert_bool(LaneMarks.clipped(331.0, 330.0)).is_true()
	assert_bool(LaneMarks.clipped(330.0, 330.0)).is_false()
	assert_bool(LaneMarks.clipped(1000.0, INF)).is_false()


# --- Stakes track: one "you are here", milestones as ticks --------------------

func test_prize_ticks_never_use_the_stake_markers_colours() -> void:
	var track_cls = StakesPanel._PrizeTrack
	# Won before: Lichen (success), whatever is staked tonight.
	assert_bool(track_cls.tick_colour(4, true, 0) == UiPalette.LICHEN).is_true()
	# Reached by tonight's stake: Straw; ahead of it: Ash.
	assert_bool(track_cls.tick_colour(8, false, 9) == UiPalette.STRAW).is_true()
	assert_bool(track_cls.tick_colour(8, false, 3) == UiPalette.ASH).is_true()
	for won: bool in [true, false]:
		for staked: int in [0, 4, 12]:
			var c: Color = track_cls.tick_colour(4, won, staked)
			assert_bool(c == UiPalette.CANDLE or c == UiPalette.GOLD or c == UiPalette.SPARK).is_false()


# --- Tavern names: plates that nearly meet step apart -------------------------

func test_plates_one_row_apart_still_step_apart() -> void:
	# Mara's plate ends one row above Old Tobin's and overlaps it sideways.
	var mara := Rect2(230, 230, 80, 14)
	var tobin := Rect2(300, 245, 100, 14)
	var air: float = NameTags.PLATE_AIR_PX * 0.5
	var rects: Array[Rect2] = [mara.grow_individual(0, air, 0, air), tobin.grow_individual(0, air, 0, air)]
	var offs: Array[float] = NameTagLayout.separate(rects, 4.0)
	assert_float((tobin.position.x + offs[1]) - (mara.end.x + offs[0])).is_greater_equal(4.0)
	# Far enough apart vertically: nobody moves.
	var apart: Array[Rect2] = [Rect2(230, 200, 80, 14).grow_individual(0, air, 0, air), tobin.grow_individual(0, air, 0, air)]
	assert_array(NameTagLayout.separate(apart, 4.0)).is_equal([0.0, 0.0])
