extends GdUnitTestSuite
## MomentTimeline: beats, the time-scale curve and the skip rule that every
## staged moment (last kill, death, level-up, boss entrance) runs on.

const DT: float = 1.0 / 60.0
const LENGTH: float = 2.0
const FREEZE: float = 0.1
const SLOW: float = 0.3
const SLOW_SCALE: float = 0.25


func _timeline() -> MomentTimeline:
	var tl := MomentTimeline.new(LENGTH)
	tl.add_time(FREEZE, 0.0).add_time(SLOW, SLOW_SCALE)
	tl.add_beat(1.0, &"card").add_beat(0.0, &"start").add_beat(LENGTH, &"end")
	return tl


func test_beats_at_zero_fire_on_the_first_advance_even_with_no_time() -> void:
	var tl: MomentTimeline = _timeline()
	assert_array(tl.advance(0.0)).contains_exactly([&"start"])
	assert_array(tl.advance(0.0)).is_empty()


func test_beats_fire_once_in_time_order_however_they_were_added() -> void:
	var tl: MomentTimeline = _timeline()
	var seen: Array[StringName] = []
	for i: int in 200:
		seen.append_array(tl.advance(DT))
	assert_array(seen).contains_exactly([&"start", &"card", &"end"])
	assert_bool(tl.is_done()).is_true()


func test_a_long_frame_returns_every_beat_it_crossed() -> void:
	var tl: MomentTimeline = _timeline()
	assert_array(tl.advance(LENGTH * 2.0)).contains_exactly([&"start", &"card", &"end"])
	assert_float(tl.elapsed()).is_equal(LENGTH)


func test_time_scale_runs_freeze_then_slow_then_normal() -> void:
	var tl: MomentTimeline = _timeline()
	tl.advance(FREEZE * 0.5)
	assert_float(tl.time_scale()).is_equal(0.0)
	tl.advance(FREEZE)
	assert_float(tl.time_scale()).is_equal(SLOW_SCALE)
	tl.advance(SLOW)
	assert_float(tl.time_scale()).is_equal(1.0)
	assert_float(tl.curve_length()).is_equal_approx(FREEZE + SLOW, 0.00001)


func test_time_scale_is_normal_once_done_even_if_the_curve_is_longer() -> void:
	var tl := MomentTimeline.new(FREEZE)
	tl.add_time(FREEZE * 4.0, 0.0)
	tl.advance(FREEZE)
	assert_bool(tl.is_done()).is_true()
	assert_float(tl.time_scale()).is_equal(1.0)


func test_segments_with_no_length_are_dropped() -> void:
	var tl := MomentTimeline.new(LENGTH)
	tl.add_time(0.0, 0.0).add_time(SLOW, SLOW_SCALE)
	tl.advance(0.0)
	assert_float(tl.time_scale()).is_equal(SLOW_SCALE)


func test_skip_waits_for_skip_after_then_jumps_to_the_end() -> void:
	var tl: MomentTimeline = _timeline()
	tl.skip_after_s = 0.5
	tl.advance(0.2)
	assert_bool(tl.can_skip()).is_false()
	assert_array(tl.skip()).is_empty()
	tl.advance(0.4)
	assert_bool(tl.can_skip()).is_true()
	assert_array(tl.skip()).contains_exactly([&"card", &"end"])
	assert_bool(tl.is_done()).is_true()
	assert_bool(tl.was_skipped()).is_true()


func test_skip_to_jumps_to_a_beat_and_plays_on() -> void:
	var tl: MomentTimeline = _timeline()
	tl.skip_to_s = 1.0
	tl.advance(0.1)
	assert_array(tl.skip()).contains_exactly([&"card"])
	assert_bool(tl.is_done()).is_false()
	assert_bool(tl.can_skip()).is_false()
	assert_array(tl.advance(LENGTH)).contains_exactly([&"end"])


func test_no_skip_past_the_skip_target() -> void:
	var tl: MomentTimeline = _timeline()
	tl.skip_to_s = 1.0
	tl.advance(1.5)
	assert_bool(tl.can_skip()).is_false()


func test_progress_windows() -> void:
	var tl: MomentTimeline = _timeline()
	tl.advance(0.5)
	assert_float(tl.progress(1.0, 0.5)).is_equal(0.0)
	assert_float(tl.progress(0.25, 0.5)).is_equal_approx(0.5, 0.00001)
	assert_float(tl.progress(0.0, 0.25)).is_equal(1.0)
	assert_float(tl.progress(0.5, 0.0)).is_equal(1.0)


func test_beats_are_clamped_into_the_moment() -> void:
	var tl := MomentTimeline.new(1.0)
	tl.add_beat(5.0, &"late").add_beat(-1.0, &"early")
	assert_array(tl.advance(1.0)).contains_exactly([&"early", &"late"])
