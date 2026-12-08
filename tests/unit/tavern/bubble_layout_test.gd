extends GdUnitTestSuite
## BubbleLayout: wrapping and sizing at each Text size, placement (inside
## the screen, apart from each other and from name tags), the tail, and the
## timings (typing, pop, fade, dots) with and without Reduce motion.

const VIEW: Rect2 = Rect2(0, 0, 640, 360)
## Every character 6 px wide: a stand-in for the body font.
const CHAR_PX: float = 6.0


func _measure() -> Callable:
	return func(s: String) -> float: return float(s.length()) * CHAR_PX


func _cfg(over: Dictionary = {}) -> Dictionary:
	return BubbleLayout.config(over)


func _item(x: float, y: float, w: float = 60.0, h: float = 16.0) -> Dictionary:
	return {"anchor": Vector2(x, y), "size": Vector2(w, h)}


func _overlap(a: Rect2, b: Rect2) -> bool:
	return a.intersects(b, false)


func test_config_keeps_defaults_for_missing_or_bad_keys() -> void:
	var cfg: Dictionary = _cfg({"max_lines": 3, "pop_s": "slow"})
	assert_float(float(cfg["max_lines"])).is_equal(3.0)
	assert_float(float(cfg["pop_s"])).is_equal(float(BubbleLayout.DEFAULTS["pop_s"]))


func test_wrap_breaks_at_spaces_and_keeps_a_long_word_whole() -> void:
	var lines: PackedStringArray = BubbleLayout.wrap_text("aa bb cc", 30.0, _measure())
	assert_array(Array(lines)).is_equal(["aa bb", "cc"])
	lines = BubbleLayout.wrap_text("abcdefghij x", 30.0, _measure())
	assert_array(Array(lines)).is_equal(["abcdefghij", "x"])


func test_fit_lines_keeps_to_two_lines_by_widening() -> void:
	var text: String = "Sixty years and that tap still drips, they say, every night"
	var cfg: Dictionary = _cfg()
	var lines: PackedStringArray = BubbleLayout.fit_lines(text, cfg, 100, 632.0, _measure())
	assert_int(lines.size()).is_less_equal(2)
	# At 150% the box may be wider, never more than the screen allows.
	var big: PackedStringArray = BubbleLayout.fit_lines(text, cfg, 150, 632.0, _measure())
	assert_int(big.size()).is_less_equal(2)
	for line: String in big:
		assert_float(float(line.length()) * CHAR_PX).is_less_equal(632.0)


func test_box_size_wraps_the_text_with_padding() -> void:
	var cfg: Dictionary = _cfg({"pad_x_px": 5, "pad_y_px": 2, "line_gap_px": 0})
	var size: Vector2 = BubbleLayout.box_size(PackedStringArray(["abcd", "ab"]), 13.0, cfg, _measure())
	assert_vector(size).is_equal(Vector2(34, 30))


func test_a_lone_bubble_sits_centred_over_its_speaker() -> void:
	var cfg: Dictionary = _cfg()
	var out: Array[Dictionary] = BubbleLayout.arrange([_item(300, 200)], VIEW, [], cfg)
	var r: Rect2 = out[0]["rect"]
	assert_float(r.get_center().x).is_equal_approx(300.0, 1.0)
	assert_float(r.end.y).is_less(200.0)
	var tip: Vector2 = out[0]["tail"]
	assert_float(tip.x).is_equal(300.0)
	assert_float(tip.y).is_greater(r.end.y)


func test_bubbles_stay_inside_the_screen_at_both_edges() -> void:
	var cfg: Dictionary = _cfg()
	var out: Array[Dictionary] = BubbleLayout.arrange([_item(2, 200, 120), _item(638, 200, 120)], VIEW, [], cfg)
	for o: Dictionary in out:
		var r: Rect2 = o["rect"]
		assert_float(r.position.x).is_greater_equal(float(cfg["margin_px"]))
		assert_float(r.end.x).is_less_equal(640.0 - float(cfg["margin_px"]))
	# The tail still points as near the speaker as the box allows.
	assert_float((out[0]["tail"] as Vector2).x).is_less((out[0]["rect"] as Rect2).get_center().x)
	assert_float((out[1]["tail"] as Vector2).x).is_greater((out[1]["rect"] as Rect2).get_center().x)


func test_bubbles_stay_under_the_top_margin() -> void:
	var cfg: Dictionary = _cfg()
	var out: Array[Dictionary] = BubbleLayout.arrange([_item(300, 10)], VIEW, [], cfg)
	assert_float((out[0]["rect"] as Rect2).position.y).is_greater_equal(float(cfg["top_margin_px"]))


func test_neighbours_never_overlap() -> void:
	var cfg: Dictionary = _cfg()
	var items: Array[Dictionary] = [_item(300, 200, 90), _item(320, 200, 90), _item(340, 205, 90)]
	var out: Array[Dictionary] = BubbleLayout.arrange(items, VIEW, [], cfg)
	for i: int in out.size():
		for j: int in i:
			assert_bool(_overlap(out[i]["rect"], out[j]["rect"])).is_false()


func test_bubbles_stay_off_name_tags_and_prompts() -> void:
	var cfg: Dictionary = _cfg()
	var tag := Rect2(270, 170, 60, 10)
	var out: Array[Dictionary] = BubbleLayout.arrange([_item(300, 200, 70)], VIEW, [tag], cfg)
	assert_bool(_overlap(out[0]["rect"], tag)).is_false()
	# A wide tag the tail cannot step round: the bubble lifts over it and
	# its tail stops at the tag's top.
	var wide := Rect2(100, 170, 400, 10)
	out = BubbleLayout.arrange([_item(300, 200, 70)], VIEW, [wide], cfg)
	assert_bool(_overlap(out[0]["rect"], wide)).is_false()
	assert_float((out[0]["rect"] as Rect2).end.y).is_less_equal(wide.position.y)
	assert_float((out[0]["tail"] as Vector2).y).is_less_equal(wide.position.y)


func test_the_tail_reaches_down_but_no_further_than_its_limit() -> void:
	var cfg: Dictionary = _cfg({"tail_h_px": 5, "tail_max_px": 16, "gap_px": 1})
	var r := Rect2(100, 100, 60, 16)
	assert_float(BubbleLayout.tail_tip(r, Vector2(130, 200), cfg).y).is_equal(116.0 + 16.0)
	assert_float(BubbleLayout.tail_tip(r, Vector2(130, 118), cfg).y).is_equal(116.0 + 5.0)
	assert_float(BubbleLayout.tail_tip(r, Vector2(130, 200), cfg, 120.0).y).is_equal(120.0)
	# Under the box, inset from its ends.
	assert_float(BubbleLayout.tail_tip(r, Vector2(0, 200), cfg).x).is_equal(100.0 + float(cfg["tail_inset_px"]))


func test_life_types_holds_and_fades() -> void:
	var cfg: Dictionary = _cfg({"chars_per_s": 30, "hold_s": 1.6, "hold_per_char_s": 0.05, "fade_out_s": 0.3})
	var life: Dictionary = BubbleLayout.life(30, cfg)
	assert_float(float(life["type_s"])).is_equal_approx(1.0, 0.0001)
	assert_float(float(life["hold_s"])).is_equal_approx(3.1, 0.0001)
	assert_float(float(life["total_s"])).is_equal_approx(4.4, 0.0001)
	assert_int(BubbleLayout.revealed(0.5, 30, cfg)).is_equal(15)
	assert_int(BubbleLayout.revealed(9.0, 30, cfg)).is_equal(30)


func test_pop_bounces_past_one_and_settles_and_is_off_with_reduce_motion() -> void:
	var cfg: Dictionary = _cfg({"pop_s": 0.2, "pop_from": 0.6, "pop_overshoot": 1.12})
	assert_float(BubbleLayout.pop_scale(0.0, cfg, false)).is_equal_approx(0.6, 0.001)
	assert_float(BubbleLayout.pop_scale(0.12, cfg, false)).is_equal_approx(1.12, 0.001)
	assert_float(BubbleLayout.pop_scale(0.2, cfg, false)).is_equal(1.0)
	assert_float(BubbleLayout.pop_scale(0.05, cfg, true)).is_equal(1.0)


func test_alpha_fades_in_and_out() -> void:
	var cfg: Dictionary = _cfg({"fade_in_s": 0.1})
	assert_float(BubbleLayout.alpha(0.0, 2.0, 0.3, cfg)).is_equal(0.0)
	assert_float(BubbleLayout.alpha(1.0, 2.0, 0.3, cfg)).is_equal(1.0)
	assert_float(BubbleLayout.alpha(1.85, 2.0, 0.3, cfg)).is_equal_approx(0.5, 0.001)
	assert_float(BubbleLayout.alpha(2.5, 2.0, 0.3, cfg)).is_equal(0.0)


func test_follow_eases_and_snaps_with_reduce_motion() -> void:
	var cfg: Dictionary = _cfg({"follow_per_s": 14})
	var moved: Vector2 = BubbleLayout.follow(Vector2.ZERO, Vector2(100, 0), 1.0 / 60.0, cfg, false)
	assert_float(moved.x).is_greater(0.0)
	assert_float(moved.x).is_less(100.0)
	assert_vector(BubbleLayout.follow(Vector2.ZERO, Vector2(100, 0), 1.0 / 60.0, cfg, true)).is_equal(Vector2(100, 0))


func test_dots_hop_in_turn_and_hold_still_when_asked() -> void:
	var cfg: Dictionary = _cfg({"dots_period_s": 0.9, "dots_bounce_px": 2})
	var lifted: Array[int] = []
	for step: int in 90:
		var t: float = float(step) * 0.01
		var up: int = 0
		for i: int in 3:
			if BubbleLayout.dot_lift(i, 3, t, cfg, false) > 0.0:
				up += 1
		lifted.append(up)
	# Never more than one dot up at a time, and some are.
	assert_int(lifted.max()).is_equal(1)
	assert_float(BubbleLayout.dot_lift(0, 3, 0.1, cfg, true)).is_equal(0.0)


func test_a_bubble_steps_clear_of_a_hud_box_at_the_top() -> void:
	var cfg: Dictionary = _cfg()
	var hud := Rect2(8, 0, 160, 60)
	# Lifted high by a wide tag, the bubble would rise into the HUD box.
	var wide := Rect2(0, 60, 640, 10)
	var out: Array[Dictionary] = BubbleLayout.arrange([_item(200, 90, 120)], VIEW, [wide], cfg, [hud])
	assert_bool(_overlap(out[0]["rect"], hud)).is_false()
	# Its tail still points at the speaker from under the box.
	var r: Rect2 = out[0]["rect"]
	assert_float((out[0]["tail"] as Vector2).x).is_between(r.position.x, r.end.x)


func test_a_bubble_that_cannot_step_aside_stays_under_the_hud_box() -> void:
	var cfg: Dictionary = _cfg()
	var hud := Rect2(0, 0, 640, 40)
	var out: Array[Dictionary] = BubbleLayout.arrange([_item(300, 50, 80)], VIEW, [], cfg, [hud])
	assert_float((out[0]["rect"] as Rect2).position.y).is_greater_equal(40.0)


func test_a_bubble_pinned_between_a_neighbour_and_a_prompt_still_never_overlaps() -> void:
	# Regression (7.2 capture): Hal's bubble, held off Tobin's prompt on the
	# left and Brenna's bubble on the right, ran out of sweeps overlapping.
	var cfg: Dictionary = BubbleLayout.config({"tail_h_px": 6})
	var view := Rect2(124, 0, 640, 360)
	var items: Array[Dictionary] = [
		{"anchor": Vector2(252, 221), "size": Vector2(142, 34)},
		{"anchor": Vector2(337, 236), "size": Vector2(118, 34)},
		{"anchor": Vector2(463, 229), "size": Vector2(155, 34)},
		{"anchor": Vector2(512, 217), "size": Vector2(159, 34)},
	]
	var prompt := Rect2(268, 201, 135, 19)
	var out: Array[Dictionary] = BubbleLayout.arrange(items, view, [prompt], cfg)
	for i: int in out.size():
		assert_bool(_overlap(out[i]["rect"], prompt)).is_false()
		for j: int in i:
			assert_bool(_overlap(out[i]["rect"], out[j]["rect"])).is_false()
