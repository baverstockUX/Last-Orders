extends GdUnitTestSuite
## PanelMotionModel: the shared open and close state machine of every modal
## panel (polish round 4). The swing overshoots and settles on exactly 1,
## heights land on whole pixels, Reduce motion swaps the swing for a fade,
## and a close always completes: from any phase, at any frame rate, with
## any tuning.

const OPEN_S: float = 0.14
const CLOSE_S: float = 0.1
const FRAME_S: float = 1.0 / 60.0
const P := PanelMotionModel.Phase


func _model(reduced: bool = false) -> PanelMotionModel:
	var m := PanelMotionModel.new()
	m.configure({"close_s": CLOSE_S, "overshoot": 1.70158, "dim_fade_s": 0.12, "reduced_fade_s": 0.08}, OPEN_S)
	m.reduced = reduced
	return m


func _run(m: PanelMotionModel, seconds: float, step: float = FRAME_S) -> int:
	var closes: int = 0
	var t: float = 0.0
	while t < seconds:
		if m.advance(step):
			closes += 1
		t += step
	return closes


func test_a_new_panel_is_closed_and_takes_no_input() -> void:
	var m := _model()
	assert_int(m.phase).is_equal(P.CLOSED)
	assert_bool(m.accepts_input()).is_false()
	assert_float(m.share()).is_equal(0.0)
	assert_float(m.dim()).is_equal(0.0)


func test_open_swings_past_full_height_and_settles_on_it() -> void:
	var m := _model()
	m.open()
	assert_int(m.phase).is_equal(P.OPENING)
	assert_bool(m.accepts_input()).is_true()
	var peak: float = 0.0
	var t: float = 0.0
	while t < OPEN_S:
		m.advance(FRAME_S)
		peak = maxf(peak, m.share())
		t += FRAME_S
	assert_float(peak).is_greater(1.0)
	_run(m, 0.2)
	assert_int(m.phase).is_equal(P.OPEN)
	assert_float(m.share()).is_equal(1.0)
	assert_float(m.dim()).is_equal(1.0)
	assert_bool(m.is_moving()).is_false()


func test_close_hands_input_back_at_once_and_reports_exactly_once() -> void:
	var m := _model()
	m.open()
	_run(m, 0.3)
	assert_bool(m.close()).is_true()
	assert_int(m.phase).is_equal(P.CLOSING)
	assert_bool(m.accepts_input()).is_false()
	assert_int(_run(m, 0.5)).is_equal(1)
	assert_int(m.phase).is_equal(P.CLOSED)
	assert_float(m.share()).is_equal(0.0)
	assert_bool(m.advance(1.0)).is_false()
	assert_bool(m.finish()).is_false()


func test_close_shrinks_steadily_from_where_the_panel_was() -> void:
	var m := _model()
	m.open()
	_run(m, 0.3)
	m.close()
	var last: float = m.share()
	for i: int in 5:
		m.advance(FRAME_S)
		assert_float(m.share()).is_less_equal(last)
		last = m.share()


func test_close_completes_from_every_phase() -> void:
	# Closed: nothing to close.
	assert_bool(_model().close()).is_false()
	# Opening: it reverses from where it got to.
	var opening := _model()
	opening.open()
	opening.advance(0.03)
	var at: float = opening.share()
	assert_bool(opening.close()).is_true()
	assert_float(opening.share()).is_equal_approx(at, 0.0001)
	assert_int(_run(opening, 0.3)).is_equal(1)
	# Closing: a second close changes nothing and the first still ends once.
	var closing := _model()
	closing.open()
	_run(closing, 0.3)
	closing.close()
	assert_bool(closing.close()).is_false()
	assert_int(_run(closing, 0.3)).is_equal(1)


func test_close_completes_at_any_frame_rate_and_with_any_tuning() -> void:
	for step: float in [1.0 / 240.0, FRAME_S, 0.25, 5.0]:
		var m := _model()
		m.open()
		m.advance(step)
		m.close()
		assert_int(_run(m, maxf(1.0, step * 2.0), step)).override_failure_message("step %f" % step).is_equal(1)
		assert_int(m.phase).is_equal(P.CLOSED)
	# No duration at all: closed the moment it is asked, reported by the next tick.
	var instant := PanelMotionModel.new()
	instant.configure({"close_s": 0.0}, 0.0)
	instant.open()
	assert_int(instant.phase).is_equal(P.OPEN)
	instant.close()
	assert_int(instant.phase).is_equal(P.CLOSED)
	assert_bool(instant.advance(0.0)).is_true()
	# Bad tuning never makes a close that can not end.
	var bad := PanelMotionModel.new()
	bad.configure({"close_s": -3.0, "reduced_fade_s": -1.0, "overshoot": 99.0}, 0.1)
	bad.open()
	bad.close()
	assert_bool(bad.advance(0.0)).is_true()


func test_finish_ends_a_close_when_the_panel_leaves_the_tree() -> void:
	var m := _model()
	m.open()
	m.advance(0.05)
	m.close()
	assert_bool(m.finish()).is_true()
	assert_int(m.phase).is_equal(P.CLOSED)
	assert_bool(m.advance(1.0)).is_false()


func test_reopening_during_a_close_cancels_it() -> void:
	var m := _model()
	m.open()
	_run(m, 0.3)
	m.close()
	m.advance(0.02)
	m.open()
	assert_bool(m.accepts_input()).is_true()
	assert_int(_run(m, 0.5)).is_equal(0)
	assert_int(m.phase).is_equal(P.OPEN)


func test_time_never_runs_backwards() -> void:
	var m := _model()
	m.open()
	m.advance(0.05)
	var at: float = m.share()
	m.advance(-1.0)
	assert_float(m.share()).is_equal(at)


func test_reduce_motion_fades_and_never_swings() -> void:
	var m := _model(true)
	m.open()
	m.advance(0.04)
	assert_float(m.share()).is_equal(1.0)
	assert_float(m.alpha()).is_between(0.01, 0.99)
	_run(m, 0.3)
	assert_float(m.alpha()).is_equal(1.0)
	m.close()
	m.advance(0.04)
	assert_float(m.share()).is_equal(1.0)
	assert_float(m.alpha()).is_between(0.01, 0.99)
	assert_int(_run(m, 0.3)).is_equal(1)
	assert_float(m.alpha()).is_equal(0.0)


func test_heights_snap_to_whole_pixels_and_never_to_zero() -> void:
	assert_float(PanelMotionModel.snap(0.5, 101.0) * 101.0).is_equal(51.0)
	assert_float(PanelMotionModel.snap(1.04, 100.0) * 100.0).is_equal(104.0)
	assert_float(PanelMotionModel.snap(0.0, 100.0) * 100.0).is_equal(1.0)
	assert_float(PanelMotionModel.snap(1.0, 100.0)).is_equal(1.0)
	# A panel not laid out yet (no height) keeps the raw share.
	assert_float(PanelMotionModel.snap(0.5, 0.0)).is_equal(0.5)


func test_back_out_starts_at_zero_and_ends_at_one() -> void:
	assert_float(PanelMotionModel.back_out(0.0, 1.70158)).is_equal_approx(0.0, 0.0001)
	assert_float(PanelMotionModel.back_out(1.0, 1.70158)).is_equal(1.0)
	assert_float(PanelMotionModel.back_out(2.0, 1.70158)).is_equal(1.0)


func test_configure_reads_the_shared_swing_time_and_keeps_defaults_for_missing_keys() -> void:
	var m := PanelMotionModel.new()
	m.configure({}, 0.2)
	assert_float(m.open_s).is_equal(0.2)
	assert_float(m.close_s).is_equal(0.1)
	m.configure("nonsense")
	assert_float(m.close_s).is_equal(0.1)
