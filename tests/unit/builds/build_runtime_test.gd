extends GdUnitTestSuite
## BuildRuntime's pure rules (design/gdd/scorecard/builds.md): how a hook
## result shapes an attack roll, who a burst reaches, and what an HP cost
## may take.


func _roll(natural: int, crit_min: int = 20) -> RollResult:
	var r := RollResult.new()
	r.kind = &"attack"
	r.natural = natural
	r.is_crit = natural >= crit_min
	r.is_fumble = natural == 1
	r.success = not r.is_fumble
	return r


func test_widened_fumble_range_turns_a_two_into_a_fumble() -> void:
	var r: RollResult = _roll(2)
	BuildRuntime.shape_roll(r, {}, 2)
	assert_bool(r.is_fumble).is_true()
	assert_bool(r.success).is_false()
	var three: RollResult = _roll(3)
	BuildRuntime.shape_roll(three, {}, 2)
	assert_bool(three.is_fumble).is_false()


func test_no_fumble_clears_a_fumble() -> void:
	var r: RollResult = _roll(1)
	BuildRuntime.shape_roll(r, {"no_fumble": true}, 1)
	assert_bool(r.is_fumble).is_false()
	assert_bool(r.success).is_true()


func test_force_crit_wins_over_a_fumble() -> void:
	var r: RollResult = _roll(1)
	BuildRuntime.shape_roll(r, {"force_crit": true}, 1)
	assert_bool(r.is_crit).is_true()
	assert_bool(r.is_fumble).is_false()


func test_a_crit_is_never_widened_into_a_fumble() -> void:
	var r: RollResult = _roll(2, 2)
	BuildRuntime.shape_roll(r, {}, 3)
	assert_bool(r.is_crit).is_true()
	assert_bool(r.is_fumble).is_false()


func test_burst_reach_includes_its_edge() -> void:
	assert_bool(BuildRuntime.in_burst(Vector2.ZERO, 64.0, Vector2(64, 0))).is_true()
	assert_bool(BuildRuntime.in_burst(Vector2.ZERO, 64.0, Vector2(65, 0))).is_false()
	assert_bool(BuildRuntime.in_burst(Vector2.ZERO, 0.0, Vector2.ZERO)).is_false()


func test_hp_cost_never_takes_the_last_point() -> void:
	assert_int(BuildRuntime.payable_hp(50, 3)).is_equal(3)
	assert_int(BuildRuntime.payable_hp(2, 3)).is_equal(1)
	assert_int(BuildRuntime.payable_hp(1, 3)).is_equal(0)
	assert_int(BuildRuntime.payable_hp(10, -2)).is_equal(0)
