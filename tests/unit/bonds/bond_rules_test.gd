extends GdUnitTestSuite
## BondRules: steps, progress, keepsake ranks and night gains
## (design/gdd/scorecard/bonds-keepsakes.md, Formulas).

const T: Array = [5, 18, 40, 75]


func test_step_for_counts_thresholds_reached() -> void:
	assert_int(BondRules.step_for(0, T)).is_equal(0)
	assert_int(BondRules.step_for(4, T)).is_equal(0)
	assert_int(BondRules.step_for(5, T)).is_equal(1)
	assert_int(BondRules.step_for(18, T)).is_equal(2)
	assert_int(BondRules.step_for(39, T)).is_equal(2)
	assert_int(BondRules.step_for(75, T)).is_equal(4)
	assert_int(BondRules.step_for(999, T)).is_equal(4)


func test_points_for_step_returns_threshold() -> void:
	assert_int(BondRules.points_for_step(0, T)).is_equal(0)
	assert_int(BondRules.points_for_step(2, T)).is_equal(18)
	assert_int(BondRules.points_for_step(4, T)).is_equal(75)


func test_progress_is_share_of_current_band() -> void:
	assert_float(BondRules.progress(0, T)).is_equal_approx(0.0, 0.001)
	assert_float(BondRules.progress(11, T)).is_equal_approx(6.0 / 13.0, 0.001)
	assert_float(BondRules.progress(80, T)).is_equal_approx(1.0, 0.001)


func test_rank_for_is_one_to_three_from_step() -> void:
	var rs: Array = [2, 3, 4]
	assert_int(BondRules.rank_for(0, rs)).is_equal(1)
	assert_int(BondRules.rank_for(2, rs)).is_equal(1)
	assert_int(BondRules.rank_for(3, rs)).is_equal(2)
	assert_int(BondRules.rank_for(4, rs)).is_equal(3)


func test_night_gain_weights_losing_and_not_abandoning() -> void:
	var p: Dictionary = {"night": 1, "death": 1, "win": 2}
	assert_int(BondRules.night_gain(p, "death")).is_equal(2)
	assert_int(BondRules.night_gain(p, "victory")).is_equal(3)
	assert_int(BondRules.night_gain(p, "abandon")).is_equal(1)


func test_pacing_matches_design_targets() -> void:
	# A patron talked to after every death gains 4 a night (night 1, death 1, talk 2).
	var nights_to: Array[int] = []
	var pts: int = 0
	var night: int = 0
	while nights_to.size() < 4 and night < 100:
		night += 1
		pts += 4
		while nights_to.size() < BondRules.step_for(pts, T):
			nights_to.append(night)
	assert_array(nights_to).is_equal([2, 5, 10, 19])
	# An ignored patron gains 2 a night: first step by night 3.
	assert_int(BondRules.step_for(2 * 3, T)).is_equal(1)
