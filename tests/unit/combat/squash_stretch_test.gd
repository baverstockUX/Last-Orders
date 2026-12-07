extends GdUnitTestSuite
## SquashStretch: the visual-only squash and stretch curve, its landing
## blend, whole-pixel snapping and the Reduce motion gate.

const LAND_LIGHT := Vector2(1.08, 0.92)
const LAND_HEAVY := Vector2(1.28, 0.74)
const SPEED_MIN: float = 250.0
const SPEED_MAX: float = 840.0
const HOLD_S: float = 0.03
const RETURN_S: float = 0.12
const HERO := Vector2(24, 48)


func test_kick_holds_the_shape_then_eases_back_to_rest() -> void:
	var s := SquashStretch.new()
	s.kick(LAND_HEAVY, HOLD_S, RETURN_S)
	assert_vector(s.value()).is_equal(LAND_HEAVY)
	assert_vector(s.advance(HOLD_S * 0.5)).is_equal(LAND_HEAVY)
	var mid: Vector2 = s.advance(HOLD_S * 0.5 + RETURN_S * 0.5)
	assert_float(mid.y).is_between(LAND_HEAVY.y, 1.0)
	assert_float(mid.x).is_between(1.0, LAND_HEAVY.x)
	assert_vector(s.advance(RETURN_S)).is_equal(Vector2.ONE)
	assert_bool(s.is_active()).is_false()


func test_return_moves_fastest_at_the_start() -> void:
	var early: Vector2 = SquashStretch.shape_at(LAND_HEAVY, 0.0, RETURN_S, RETURN_S * 0.25)
	var late: Vector2 = SquashStretch.shape_at(LAND_HEAVY, 0.0, RETURN_S, RETURN_S * 0.75)
	# More than half the way home after a quarter of the time.
	assert_float(1.0 - early.y).is_less((1.0 - LAND_HEAVY.y) * 0.5)
	assert_float(1.0 - late.y).is_less(1.0 - early.y)


func test_reduce_motion_ignores_kicks_and_rests_a_running_one() -> void:
	var s := SquashStretch.new()
	s.kick(LAND_HEAVY, HOLD_S, RETURN_S)
	s.enabled = false
	assert_vector(s.value()).is_equal(Vector2.ONE)
	s.kick(LAND_HEAVY, HOLD_S, RETURN_S)
	assert_vector(s.advance(0.01)).is_equal(Vector2.ONE)
	assert_bool(s.is_active()).is_false()


func test_landing_scales_with_fall_speed_between_the_two_shapes() -> void:
	assert_vector(SquashStretch.landing(100.0, LAND_LIGHT, LAND_HEAVY, SPEED_MIN, SPEED_MAX)).is_equal(LAND_LIGHT)
	assert_vector(SquashStretch.landing(2000.0, LAND_LIGHT, LAND_HEAVY, SPEED_MIN, SPEED_MAX)).is_equal(LAND_HEAVY)
	var mid: Vector2 = SquashStretch.landing((SPEED_MIN + SPEED_MAX) * 0.5, LAND_LIGHT, LAND_HEAVY, SPEED_MIN, SPEED_MAX)
	assert_float(mid.y).is_equal_approx((LAND_LIGHT.y + LAND_HEAVY.y) * 0.5, 0.0001)


func test_snapped_scale_keeps_the_figure_on_whole_pixels() -> void:
	var snapped: Vector2 = SquashStretch.snapped_scale(Vector2(1.13, 0.77), HERO)
	assert_float(snapped.x * HERO.x).is_equal_approx(roundf(snapped.x * HERO.x), 0.0001)
	assert_float(snapped.y * HERO.y).is_equal_approx(roundf(snapped.y * HERO.y), 0.0001)
	assert_vector(SquashStretch.snapped_scale(Vector2.ONE, HERO)).is_equal(Vector2.ONE)


func test_big_bodies_squash_less() -> void:
	var soft: Vector2 = SquashStretch.softened(Vector2(1.2, 0.8), 0.5)
	assert_float(soft.x).is_equal_approx(1.1, 0.0001)
	assert_float(soft.y).is_equal_approx(0.9, 0.0001)


func test_pair_reads_a_two_number_list_or_falls_back() -> void:
	assert_vector(SquashStretch.pair([1.2, 0.8], Vector2.ONE)).is_equal(Vector2(1.2, 0.8))
	assert_vector(SquashStretch.pair(null, Vector2.ONE)).is_equal(Vector2.ONE)
