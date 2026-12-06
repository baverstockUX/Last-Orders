extends GdUnitTestSuite
## CardReveal: the level-up card drop (art bible 7 UI motion) stays on whole
## pixels, ends in the slot, staggers in order and does not move at all
## under Reduce motion.

const CFG := {"duration_s": 0.14, "stagger_s": 0.04, "drop_px": 8, "overshoot_px": 1}


func _reveal(reduced: bool = false) -> CardReveal:
	return CardReveal.from_config(CFG, reduced)


func test_config_values_are_read() -> void:
	var r := _reveal()
	assert_float(r.duration_s).is_equal_approx(0.14, 0.0001)
	assert_float(r.stagger_s).is_equal_approx(0.04, 0.0001)
	assert_int(r.drop_px).is_equal(8)
	assert_int(r.overshoot_px).is_equal(1)


func test_out_of_range_config_is_clamped() -> void:
	var r := CardReveal.from_config({"duration_s": -3.0, "stagger_s": 9.0, "drop_px": 500, "overshoot_px": -2}, false)
	assert_float(r.duration_s).is_greater(0.0)
	assert_float(r.stagger_s).is_less_equal(0.5)
	assert_int(r.drop_px).is_less_equal(64)
	assert_int(r.overshoot_px).is_equal(0)


func test_card_starts_above_its_slot_and_ends_in_it() -> void:
	var r := _reveal()
	assert_int(r.offset_at(0, 0.0)).is_equal(-8)
	assert_int(r.offset_at(0, r.duration_s)).is_equal(0)
	assert_int(r.offset_at(0, 5.0)).is_equal(0)


func test_card_swings_one_pixel_past_its_slot() -> void:
	var r := _reveal()
	var lowest: int = -100
	var t: float = 0.0
	while t <= r.duration_s:
		lowest = maxi(lowest, r.offset_at(0, t))
		t += 0.002
	assert_int(lowest).is_equal(1)


func test_offsets_stay_within_drop_and_overshoot() -> void:
	var r := _reveal()
	var t: float = 0.0
	while t <= r.total_s(3):
		for i: int in 3:
			var y: int = r.offset_at(i, t)
			assert_int(y).is_between(-8, 1)
		t += 0.005


func test_later_cards_start_later() -> void:
	var r := _reveal()
	var t: float = r.stagger_s * 0.5
	assert_float(r.progress(0, t)).is_greater(0.0)
	assert_float(r.progress(1, t)).is_equal(0.0)
	assert_float(r.total_s(3)).is_equal_approx(0.14 + 0.08, 0.0001)


func test_alpha_fades_in_over_the_first_half() -> void:
	var r := _reveal()
	assert_float(r.alpha_at(0, 0.0)).is_equal(0.0)
	assert_float(r.alpha_at(0, r.duration_s * 0.5)).is_equal_approx(1.0, 0.0001)


func test_reduce_motion_never_moves_a_card() -> void:
	var r := _reveal(true)
	var t: float = 0.0
	while t <= 0.3:
		for i: int in 3:
			assert_int(r.offset_at(i, t)).is_equal(0)
		t += 0.01
	assert_float(r.total_s(3)).is_equal_approx(r.duration_s, 0.0001)


func test_reduce_motion_fades_cards_together() -> void:
	var r := _reveal(true)
	var t: float = r.duration_s * 0.5
	assert_float(r.alpha_at(0, t)).is_equal_approx(r.alpha_at(2, t), 0.0001)
	assert_float(r.alpha_at(2, r.duration_s)).is_equal(1.0)
