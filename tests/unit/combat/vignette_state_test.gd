extends GdUnitTestSuite
## VignetteState: the hurt pulse, the low-health pulse and heartbeat, and
## how Reduce motion and Reduce flashing change them.

const CFG: Dictionary = {
	"hurt_s": 0.4, "hurt_alpha": 0.8, "low_alpha_min": 0.25, "low_alpha_max": 0.75,
	"alpha_steps": 8, "reduced_flash_scale": 0.5,
}
const PULSE_HZ: float = 1.0
const DT: float = 1.0 / 60.0


func _state(reduce_motion: bool = false, reduce_flashing: bool = false) -> VignetteState:
	var v := VignetteState.new()
	v.configure(CFG, PULSE_HZ, reduce_motion, reduce_flashing)
	return v


func test_rest_is_invisible() -> void:
	assert_float(_state().advance(DT)).is_equal(0.0)


func test_hurt_pulse_peaks_at_the_hit_and_is_gone_after_its_time() -> void:
	var v: VignetteState = _state()
	v.hurt()
	var first: float = v.advance(0.0)
	assert_float(first).is_equal_approx(0.75, 0.07)
	assert_bool(v.hurt_leads()).is_true()
	assert_float(v.advance(0.2)).is_less(first)
	assert_float(v.advance(0.21)).is_equal(0.0)


func test_strength_moves_in_steps() -> void:
	var v: VignetteState = _state()
	v.hurt()
	var a: float = v.advance(0.1)
	assert_float(a * 8.0).is_equal_approx(roundf(a * 8.0), 0.0001)


func test_low_health_pulses_between_floor_and_peak_and_beats_once_a_cycle() -> void:
	var v: VignetteState = _state()
	v.set_low(true)
	assert_bool(v.take_beat()).is_true()
	assert_bool(v.take_beat()).is_false()
	assert_float(v.advance(0.0)).is_equal_approx(0.75, 0.0001)
	assert_float(v.advance(0.5)).is_equal_approx(0.25, 0.0001)
	assert_bool(v.take_beat()).is_false()
	v.advance(0.51)
	assert_bool(v.take_beat()).is_true()


func test_heal_stops_the_pulse_and_the_heartbeat_at_once() -> void:
	var v: VignetteState = _state()
	v.set_low(true)
	v.advance(0.3)
	v.set_low(false)
	assert_bool(v.take_beat()).is_false()
	assert_float(v.advance(DT)).is_equal(0.0)
	v.advance(2.0)
	assert_bool(v.take_beat()).is_false()


func test_clear_stops_everything_at_once() -> void:
	var v: VignetteState = _state()
	v.hurt()
	v.set_low(true)
	v.clear()
	assert_float(v.advance(DT)).is_equal(0.0)
	assert_bool(v.take_beat()).is_false()
	assert_bool(v.is_low()).is_false()


func test_reduce_motion_has_no_pulse_but_keeps_a_steady_edge_and_the_heartbeat() -> void:
	var v: VignetteState = _state(true)
	v.hurt()
	assert_float(v.advance(0.0)).is_equal(0.0)
	v.set_low(true)
	var a: float = v.advance(0.1)
	assert_float(a).is_equal_approx(0.5, 0.0001)
	assert_float(v.advance(0.4)).is_equal(a)
	assert_bool(v.take_beat()).is_true()


func test_reduce_flashing_weakens_the_hurt_pulse_and_steadies_low_health() -> void:
	var full: VignetteState = _state()
	var calm: VignetteState = _state(false, true)
	full.hurt()
	calm.hurt()
	assert_float(calm.hurt_strength()).is_equal_approx(full.hurt_strength() * 0.5, 0.0001)
	calm.set_low(true)
	calm.advance(0.4)
	var a: float = calm.low_strength()
	calm.advance(0.3)
	assert_float(calm.low_strength()).is_equal(a)


func test_mask_is_clear_in_the_middle_and_full_in_the_corners_in_bands() -> void:
	assert_float(VignetteState.mask_alpha(0.0, 0.0, 0.7, 5)).is_equal(0.0)
	assert_float(VignetteState.mask_alpha(0.5, 0.5, 0.7, 5)).is_equal(0.0)
	assert_float(VignetteState.mask_alpha(1.0, 1.0, 0.7, 5)).is_equal(1.0)
	var edge: float = VignetteState.mask_alpha(0.93, 0.0, 0.7, 5)
	assert_float(edge).is_between(0.2, 1.0)
	assert_float(edge * 5.0).is_equal_approx(roundf(edge * 5.0), 0.0001)
