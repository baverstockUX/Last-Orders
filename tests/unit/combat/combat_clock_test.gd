extends GdUnitTestSuite
## CombatClock hit-stop rules (combat.md R12, acceptance 12).

const DT: float = 1.0 / 60.0
const SLOW_SCALE: float = 0.25


func test_freeze_returns_zero_then_leftover() -> void:
	var c := CombatClock.new(0.30)
	c.request(0.045)
	assert_float(c.advance(DT)).is_equal(0.0)
	assert_float(c.advance(DT)).is_equal(0.0)
	var left: float = c.advance(DT)
	assert_float(left).is_equal_approx(3.0 * DT - 0.045, 0.00001)
	assert_bool(c.is_stopped()).is_false()


func test_new_stop_replaces_only_if_longer_never_sums() -> void:
	var c := CombatClock.new(0.30)
	c.request(0.2)
	c.request(0.09)
	assert_float(c.remaining()).is_equal_approx(0.2, 0.00001)
	c.request(0.25)
	assert_float(c.remaining()).is_equal_approx(0.25, 0.00001)


func test_stops_never_exceed_cap() -> void:
	var c := CombatClock.new(0.30)
	c.request(0.11 * 2.5)
	c.request(0.9)
	assert_float(c.remaining()).is_equal_approx(0.30, 0.00001)


func test_bind_listens_to_bus_like_signal() -> void:
	var fake := FakeBus.new()
	var c := CombatClock.new(0.30)
	c.bind(fake)
	fake.hit_stop_requested.emit(0.1)
	assert_bool(c.is_stopped()).is_true()
	c.unbind(fake)
	c.clear()
	fake.hit_stop_requested.emit(0.1)
	assert_bool(c.is_stopped()).is_false()


func test_time_scale_slows_the_delta() -> void:
	var c := CombatClock.new(0.30)
	c.time_scale = SLOW_SCALE
	assert_float(c.advance(DT)).is_equal_approx(DT * SLOW_SCALE, 0.000001)
	assert_bool(c.is_stopped()).is_false()
	c.time_scale = 1.0
	assert_float(c.advance(DT)).is_equal_approx(DT, 0.000001)


func test_time_scale_zero_reads_as_stopped() -> void:
	var c := CombatClock.new(0.30)
	c.time_scale = 0.0
	assert_float(c.advance(DT)).is_equal(0.0)
	assert_bool(c.is_stopped()).is_true()
	assert_float(c.remaining()).is_equal(0.0)


func test_time_scale_is_clamped() -> void:
	var c := CombatClock.new(0.30)
	c.time_scale = 3.0
	assert_float(c.time_scale).is_equal(1.0)
	c.time_scale = -1.0
	assert_float(c.time_scale).is_equal(0.0)


func test_hit_stop_leftover_is_scaled_too() -> void:
	var c := CombatClock.new(0.30)
	c.time_scale = SLOW_SCALE
	c.request(DT * 0.5)
	assert_float(c.advance(DT)).is_equal_approx(DT * 0.5 * SLOW_SCALE, 0.000001)


func test_shake_state_caps_and_halves() -> void:
	var s := ShakeState.new(8.0, 0.06)
	s.add(5.0)
	s.add(5.0)
	assert_float(s.amplitude).is_equal(8.0)
	assert_float(s.step(0.06)).is_equal_approx(4.0, 0.0001)


class FakeBus:
	extends RefCounted
	signal hit_stop_requested(duration_s: float)
	signal camera_shake_requested(amplitude: float, duration_s: float)
	signal roll_presented(result: RefCounted)
