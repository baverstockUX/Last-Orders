extends GdUnitTestSuite
## CardMotion (src/ui/common/cards): the lift, the tilt and the flight arc
## are whole-pixel maths; the arc ends exactly on its target; Reduce motion
## removes every movement.

const CFG: Dictionary = {"lift_px": 3, "lift_s": 0.09, "overshoot_px": 1, "shadow_px": 2, "tilt_px": 1,
	"pulse_s": 0.1, "burn_s": 0.28, "fly_s": 0.28, "land_s": 0.12, "reduced_fade_s": 0.15, "arc_px": 36,
	"token_px": 28, "shrink_share": 0.45, "shrink_steps": 4}
const FROM := Vector2(246.5, 180.0)
const HOME := Vector2(262.0, 11.0)


func _motion(reduced: bool = false) -> CardMotion:
	return CardMotion.from_config(CFG, reduced)


func test_the_lift_overshoots_by_a_pixel_then_settles() -> void:
	var m := _motion()
	assert_int(m.lift_at(0.0)).is_equal(0)
	var peak: int = 0
	for i: int in 40:
		peak = maxi(peak, m.lift_at(0.09 * i / 40.0))
	assert_int(peak).is_equal(4)
	assert_int(m.lift_at(0.09)).is_equal(3)
	assert_int(m.lift_at(5.0)).is_equal(3)


func test_the_shadow_grows_with_the_lift() -> void:
	var m := _motion()
	assert_int(m.shadow_at(0)).is_equal(2)
	assert_int(m.shadow_at(3)).is_equal(5)


func test_the_tilt_is_one_pixel_towards_the_pointer() -> void:
	var m := _motion()
	assert_int(m.tilt_at(-0.9)).is_equal(-1)
	assert_int(m.tilt_at(0.0)).is_equal(0)
	assert_int(m.tilt_at(0.9)).is_equal(1)


func test_reduce_motion_never_lifts_or_tilts() -> void:
	var m := _motion(true)
	for t: float in [0.0, 0.03, 0.06, 0.09, 1.0]:
		assert_int(m.lift_at(t)).is_equal(0)
	assert_int(m.tilt_at(1.0)).is_equal(0)
	assert_float(m.pick_total_s()).is_equal_approx(0.15, 0.0001)


func test_a_pick_takes_under_nine_tenths_of_a_second() -> void:
	var m := _motion()
	assert_float(m.pick_total_s()).is_equal_approx(0.78, 0.0001)
	assert_float(m.pick_total_s()).is_less(0.9)
	# A card with no home does not fly.
	assert_float(m.pick_total_s(false)).is_equal_approx(0.38, 0.0001)


func test_the_arc_ends_exactly_on_the_target() -> void:
	var m := _motion()
	assert_vector(m.arc_point(FROM, HOME, 1.0)).is_equal(HOME)
	assert_vector(m.arc_point(FROM, HOME, 1.5)).is_equal(HOME)
	# A target on a half pixel is still hit exactly.
	var odd := Vector2(100.5, 20.25)
	assert_vector(m.arc_point(FROM, odd, 1.0)).is_equal(odd)


func test_the_arc_moves_in_whole_pixels_and_bows_upwards() -> void:
	var m := _motion()
	var a := Vector2(100, 200)
	var b := Vector2(300, 200)
	assert_vector(m.arc_point(a, b, 0.0)).is_equal(a)
	var top: float = 200.0
	for i: int in 20:
		var p: Vector2 = m.arc_point(a, b, i / 20.0)
		assert_vector(p).is_equal(p.round())
		top = minf(top, p.y)
	assert_float(top).is_less(200.0)
	assert_float(top).is_greater_equal(200.0 - 36.0)


func test_the_flying_card_shrinks_in_whole_steps_to_the_token() -> void:
	var m := _motion()
	var card := Vector2(148, 196)
	assert_vector(m.shrink_size(card, 0.0)).is_equal(card)
	assert_vector(m.shrink_size(card, 0.45)).is_equal(Vector2(28, 28))
	assert_vector(m.shrink_size(card, 1.0)).is_equal(Vector2(28, 28))
	var sizes: Dictionary = {}
	for i: int in 100:
		sizes[m.shrink_size(card, i / 100.0)] = true
	assert_int(sizes.size()).is_equal(5)


func test_out_of_range_config_is_clamped() -> void:
	var m := CardMotion.from_config({"lift_px": 99, "burn_s": -1, "tilt_px": 7}, false)
	assert_int(m.lift_px).is_equal(8)
	assert_float(m.burn_s).is_equal_approx(0.01, 0.0001)
	assert_int(m.tilt_px).is_equal(2)
