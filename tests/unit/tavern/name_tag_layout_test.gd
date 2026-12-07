extends GdUnitTestSuite
## NameTagLayout (owner playtest 2026-12-06, "Put names above the NPCs"): a
## figure's box to its name tag's place (centred, on whole pixels, clear of
## the head and the idle bob), the fresh-line candle over the name, the prompt
## lifted only when the stack reaches it, and the tag's opacity by distance.

## Mara's measured art box at x 250 on the walking line (node-local
## (-12, -51), 27 x 51).
const MARA_BODY := Rect2(238, 253, 27, 51)
## "Mara" in the pixel micro font at 1x: 28 x 13 (ascent 10, cap 7).
const MARA_SIZE := Vector2(28, 13)
const CAP_OFFSET: float = 3.0


func _cfg(over: Dictionary = {}) -> Dictionary:
	return NameTagLayout.config(over)


# == config ==

func test_config_takes_numbers_and_keeps_defaults_for_the_rest() -> void:
	var cfg: Dictionary = _cfg({"near_px": 40, "far_alpha": "loud", "unknown": 3})
	assert_float(cfg["near_px"]).is_equal(40.0)
	assert_float(cfg["far_alpha"]).is_equal(float(NameTagLayout.DEFAULTS["far_alpha"]))
	assert_bool(cfg.has("unknown")).is_false()
	assert_float(NameTagLayout.config(null)["far_px"]).is_equal(float(NameTagLayout.DEFAULTS["far_px"]))


# == placement ==

func test_clearance_is_the_gap_plus_the_bob_rounded_up() -> void:
	assert_float(NameTagLayout.clearance(_cfg({"gap_px": 1}), 1.5)).is_equal(3.0)
	assert_float(NameTagLayout.clearance(_cfg({"gap_px": 2}), 0.0)).is_equal(2.0)
	assert_float(NameTagLayout.clearance(_cfg({"gap_px": -4}), -2.0)).is_equal(0.0)


func test_tag_is_centred_over_the_figure_and_clear_of_its_top() -> void:
	var at: Vector2 = NameTagLayout.label_position(MARA_BODY, MARA_SIZE, 3.0)
	var r := Rect2(at, MARA_SIZE)
	assert_float(absf(r.get_center().x - MARA_BODY.get_center().x)).is_less_equal(0.5)
	assert_float(r.end.y).is_equal(MARA_BODY.position.y - 3.0)


func test_tag_lands_on_whole_pixels_wherever_the_figure_stands() -> void:
	# Pip walks in fractional steps; odd and even text widths alike.
	for w: float in [14.0, 15.0, 37.0]:
		for i: int in 12:
			var body := Rect2(Vector2(811.0 + 0.37 * i, 265.0), Vector2(30, 39))
			var at: Vector2 = NameTagLayout.label_position(body, Vector2(w, 13), 3.0)
			assert_that(at).is_equal(at.round())
			assert_float(absf(at.x + w * 0.5 - body.get_center().x)).is_less_equal(0.5)


func test_tag_follows_the_figure_and_its_facing() -> void:
	var local := Rect2(-9, -39, 30, 39)
	var right := Rect2(Vector2(820, 304) + local.position, local.size)
	var left := Rect2(Vector2(820, 304) + PatronView.flip_box(local, true).position, local.size)
	var a: Vector2 = NameTagLayout.label_position(right, Vector2(14, 13), 3.0)
	var b: Vector2 = NameTagLayout.label_position(left, Vector2(14, 13), 3.0)
	# Mirrored about the feet: the tag moves with the figure's box.
	assert_float(a.x + 7.0 - 820.0).is_equal(-(b.x + 7.0 - 820.0))
	assert_float(a.y).is_equal(b.y)


func test_a_taller_figure_or_a_dais_lifts_the_tag_by_the_same_rows() -> void:
	var floor_tag: Vector2 = NameTagLayout.label_position(Rect2(1013, 248, 29, 56), Vector2(32, 13), 3.0)
	var dais_tag: Vector2 = NameTagLayout.label_position(Rect2(1013, 244, 29, 56), Vector2(32, 13), 3.0)
	assert_float(floor_tag.y - dais_tag.y).is_equal(4.0)


# == neighbours ==

func test_neighbours_that_fit_are_left_alone() -> void:
	var rects: Array[Rect2] = [Rect2(447, 245, 15, 13), Rect2(493, 233, 37, 13)]
	assert_array(NameTagLayout.separate(rects, 4.0)).contains_exactly([0.0, 0.0])


func test_overlapping_neighbours_split_the_difference_on_whole_pixels() -> void:
	# Hal and Brenna at twice the size: 2 px of overlap, 4 px gap wanted.
	var rects: Array[Rect2] = [Rect2(475, 220, 74, 26), Rect2(447, 232, 30, 26)]
	var offs: Array[float] = NameTagLayout.separate(rects, 4.0)
	var hal := Rect2(rects[1].position + Vector2(offs[1], 0), rects[1].size)
	var brenna := Rect2(rects[0].position + Vector2(offs[0], 0), rects[0].size)
	assert_float(brenna.position.x - hal.end.x).is_equal(4.0)
	assert_float(absf(offs[0] + offs[1])).is_less_equal(1.0)
	assert_float(offs[0]).is_equal(roundf(offs[0]))
	assert_float(offs[1]).is_equal(roundf(offs[1]))


func test_names_on_different_rows_never_push() -> void:
	var rects: Array[Rect2] = [Rect2(100, 200, 40, 13), Rect2(110, 220, 40, 13)]
	assert_array(NameTagLayout.separate(rects, 4.0)).contains_exactly([0.0, 0.0])


func test_a_row_of_three_spreads_until_all_fit() -> void:
	var rects: Array[Rect2] = [Rect2(100, 200, 30, 13), Rect2(120, 200, 30, 13), Rect2(140, 200, 30, 13)]
	var offs: Array[float] = NameTagLayout.separate(rects, 2.0)
	for i: int in 2:
		var a: float = rects[i].end.x + offs[i]
		var b: float = rects[i + 1].position.x + offs[i + 1]
		assert_float(b - a).is_greater_equal(2.0)


# == the candle and the prompt ==

func test_candle_stands_centred_over_the_name_clear_of_its_capitals() -> void:
	var r := Rect2(NameTagLayout.label_position(MARA_BODY, MARA_SIZE, 3.0), MARA_SIZE)
	var c: Vector2 = NameTagLayout.candle_position(r, CAP_OFFSET, 2.0, PatronView.CANDLE_DOWN_PX)
	assert_float(c.x).is_equal(floorf(r.get_center().x))
	# Its lowest reach (bob included) leaves exactly the gap above the caps.
	assert_float(r.position.y + CAP_OFFSET - (c.y + PatronView.CANDLE_DOWN_PX)).is_equal(2.0)


func test_prompt_keeps_its_height_until_the_stack_reaches_it() -> void:
	assert_float(NameTagLayout.prompt_y(220.0, 240.0, 2.0)).is_equal(220.0)
	assert_float(NameTagLayout.prompt_y(220.0, 221.0, 2.0)).is_equal(219.0)
	assert_float(NameTagLayout.prompt_y(220.0, INF, 2.0)).is_equal(220.0)


func test_stack_top_is_the_flame() -> void:
	assert_float(NameTagLayout.stack_top(Vector2(250, 230), PatronView.CANDLE_UP_PX)).is_equal(230.0 - PatronView.CANDLE_UP_PX)


# == opacity ==

func test_alpha_is_full_near_and_modest_far() -> void:
	var cfg: Dictionary = _cfg({"near_px": 72, "far_px": 224, "far_alpha": 0.55})
	assert_float(NameTagLayout.distance_alpha(0.0, cfg)).is_equal(1.0)
	assert_float(NameTagLayout.distance_alpha(72.0, cfg)).is_equal(1.0)
	assert_float(NameTagLayout.distance_alpha(224.0, cfg)).is_equal_approx(0.55, 0.0001)
	assert_float(NameTagLayout.distance_alpha(900.0, cfg)).is_equal_approx(0.55, 0.0001)


func test_alpha_eases_down_with_distance_and_either_side() -> void:
	var cfg: Dictionary = _cfg({"near_px": 72, "far_px": 224, "far_alpha": 0.55})
	var last: float = 1.0
	for d: int in range(72, 232, 8):
		var a: float = NameTagLayout.distance_alpha(float(d), cfg)
		assert_float(a).is_less_equal(last)
		assert_float(NameTagLayout.distance_alpha(-float(d), cfg)).is_equal(a)
		last = a
	var mid: float = NameTagLayout.distance_alpha(148.0, cfg)
	assert_float(mid).is_between(0.56, 0.99)


func test_alpha_steps_when_near_and_far_meet() -> void:
	var cfg: Dictionary = _cfg({"near_px": 50, "far_px": 50, "far_alpha": 0.3})
	assert_float(NameTagLayout.distance_alpha(50.0, cfg)).is_equal(1.0)
	assert_float(NameTagLayout.distance_alpha(51.0, cfg)).is_equal_approx(0.3, 0.0001)


func test_a_tag_that_must_not_show_heads_for_zero() -> void:
	var cfg: Dictionary = _cfg()
	assert_float(NameTagLayout.target_alpha(false, 0.0, cfg)).is_equal(0.0)
	assert_float(NameTagLayout.target_alpha(true, 0.0, cfg)).is_equal(1.0)


func test_fade_moves_at_its_rate_and_snaps_without_one() -> void:
	var cfg: Dictionary = _cfg({"fade_per_s": 8.0})
	assert_float(NameTagLayout.fade(0.0, 1.0, 0.0625, cfg)).is_equal_approx(0.5, 0.0001)
	assert_float(NameTagLayout.fade(0.9, 1.0, 1.0, cfg)).is_equal(1.0)
	assert_float(NameTagLayout.fade(1.0, 0.0, 0.0625, cfg)).is_equal_approx(0.5, 0.0001)
	assert_float(NameTagLayout.fade(0.2, 0.7, 0.01, _cfg({"fade_per_s": 0}))).is_equal(0.7)
