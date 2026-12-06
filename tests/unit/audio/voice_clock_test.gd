extends GdUnitTestSuite
## VoiceClock: the engine's position on desktop; on the web build the wall
## clock from the end of the starting frame, with the engine's late report
## (held for a second, then a second behind) used only as a check: the
## report plus the lag is a floor, a stale report (after a long frame) never
## pulls the clock back, a report that stands still (audio held back) holds
## the clock until the audio moves again, and an engine restart is followed.

## The web build's report lag and the resync threshold, as shipped.
const LAG_S: float = 1.0
const RESYNC_S: float = 0.5
## When the voice was told to play, and when that frame ended.
const T_PLAY: float = 10.0
const T_STAMP: float = 10.05
const FROM_S: float = 40.0


func _web_clock() -> VoiceClock:
	var c := VoiceClock.new(true, LAG_S, RESYNC_S)
	c.start(FROM_S, T_PLAY)
	c.stamp(T_STAMP)
	return c


# Reads the clock every frame (20 a second) from the stamp to [param until]
# seconds after it, with the reports a voice gives; returns the last reading.
func _run_to(c: VoiceClock, until: float) -> float:
	var since: float = 0.0
	var p: float = 0.0
	while since < until - 0.0001:
		since = minf(until, since + 0.05)
		p = c.position(T_STAMP + since, _web_report(since))
	return p


# What Godot 4.7's web build reports [param since] seconds after a voice
# really started at FROM_S: the start for its first second, then a second
# behind (plus [param stale] seconds of message delay).
func _web_report(since: float, stale: float = 0.0) -> float:
	if since < LAG_S + stale:
		return FROM_S
	return FROM_S + since - LAG_S - stale


func test_desktop_clock_returns_reported_position() -> void:
	var c := VoiceClock.new(false, LAG_S, RESYNC_S)
	c.start(FROM_S, T_PLAY)
	c.stamp(T_STAMP)
	assert_float(c.position(T_PLAY + 5.0, 12.25)).is_equal(12.25)


func test_web_clock_runs_from_the_stamp_while_report_is_held() -> void:
	var c := _web_clock()
	assert_float(c.position(T_STAMP + 0.5, _web_report(0.5))).is_equal_approx(FROM_S + 0.5, 0.0001)


func test_web_clock_ignores_stamps_after_the_first() -> void:
	var c := _web_clock()
	c.stamp(T_STAMP + 0.3)
	assert_float(c.position(T_STAMP + 0.5, _web_report(0.5))).is_equal_approx(FROM_S + 0.5, 0.0001)


func test_web_clock_keeps_wall_time_when_report_lags_as_expected() -> void:
	var c := _web_clock()
	var since: float = 0.0
	var worst: float = 0.0
	while since < 30.0:
		since += 1.0 / 20.0
		var p: float = c.position(T_STAMP + since, _web_report(since, 0.1))
		worst = maxf(worst, absf(p - (FROM_S + since)))
	assert_float(worst).is_less(0.001)


func test_web_clock_caps_while_browser_holds_audio_back() -> void:
	var c := _web_clock()
	var p: float = c.position(T_STAMP + 200.0, FROM_S)
	assert_float(p).is_equal_approx(FROM_S + LAG_S + RESYNC_S, 0.0001)


func test_web_clock_follows_report_once_held_audio_resumes() -> void:
	var c := _web_clock()
	c.position(T_STAMP + 30.0, FROM_S)
	# Audio resumed at T_STAMP + 30; a second later the report starts moving.
	# For a second the clock reads at most RESYNC_S past the report's floor,
	# then takes the floor.
	var first: float = c.position(T_STAMP + 31.1, FROM_S + 0.1)
	var taken: float = c.position(T_STAMP + 32.1, FROM_S + 1.1)
	assert_float(first).is_between(FROM_S + 0.1 + LAG_S, FROM_S + 0.1 + LAG_S + RESYNC_S)
	assert_float(taken).is_equal_approx(FROM_S + 1.1 + LAG_S, 0.0001)
	assert_float(c.position(T_STAMP + 33.1, FROM_S + 2.1)).is_equal_approx(FROM_S + 2.1 + LAG_S, 0.0001)


func test_web_clock_moves_up_to_a_report_that_proves_it_behind() -> void:
	var c := _web_clock()
	_run_to(c, 5.0)
	# Two frames say the audio is 0.2 s further on than the clock thinks.
	c.position(T_STAMP + 6.0, _web_report(6.2))
	var p: float = c.position(T_STAMP + 6.05, _web_report(6.25))
	assert_float(p).is_equal_approx(FROM_S + 6.25, 0.0001)


func test_web_clock_ignores_one_bogus_report_ahead() -> void:
	var c := _web_clock()
	_run_to(c, 5.0)
	c.position(T_STAMP + 5.05, _web_report(9.0))
	var p: float = c.position(T_STAMP + 5.1, _web_report(5.1))
	assert_float(p).is_equal_approx(FROM_S + 5.1, 0.0001)


func test_web_clock_keeps_time_when_report_runs_slightly_ahead() -> void:
	var c := _web_clock()
	var since: float = 1.0
	var worst: float = 0.0
	while since < 20.0:
		since += 0.05
		# The browser has rendered 30 ms more than has played.
		var p: float = c.position(T_STAMP + since, _web_report(since + 0.03))
		worst = maxf(worst, absf(p - (FROM_S + since)))
	assert_float(worst).is_less(0.001)


func test_web_clock_ignores_reports_in_the_first_second() -> void:
	var c := _web_clock()
	# A reused position counter still reports the last voice's count.
	var p: float = c.position(T_STAMP + 0.1, FROM_S + 37.0)
	assert_float(p).is_equal_approx(FROM_S + 0.1, 0.0001)
	assert_float(c.position(T_STAMP + 0.2, FROM_S)).is_equal_approx(FROM_S + 0.2, 0.0001)


func test_web_clock_keeps_time_through_stale_reports_after_a_long_frame() -> void:
	var c := _web_clock()
	var since: float = 0.0
	while since < 1.2:
		since += 0.05
		c.position(T_STAMP + since, _web_report(since))
	# A 2 s frame; afterwards the reports arrive stale and catch up over a second.
	since += 2.0
	var worst: float = 0.0
	for i: int in 40:
		var stale: float = maxf(0.0, 1.5 - 0.05 * i)
		var p: float = c.position(T_STAMP + since, _web_report(since, stale))
		worst = maxf(worst, absf(p - (FROM_S + since)))
		since += 0.05
	assert_float(worst).is_less(0.001)


func test_web_clock_holds_while_audio_stops_and_takes_report_after() -> void:
	var c := _web_clock()
	_run_to(c, 4.95)
	# The audio stops at 5 s (the report stands still on every frame) and
	# resumes at 15 s.
	var frozen: float = _web_report(5.0)
	var held: float = 0.0
	var t: float = 5.0
	while t < 14.0:
		held = c.position(T_STAMP + t, frozen)
		t += 0.05
	var moved: float = c.position(T_STAMP + 15.2, frozen + 0.2)
	var taken: float = c.position(T_STAMP + 16.2, frozen + 1.2)
	assert_float(held).is_less_equal(frozen + LAG_S + RESYNC_S)
	assert_float(moved).is_between(frozen + 0.2 + LAG_S, frozen + 0.2 + LAG_S + RESYNC_S)
	assert_float(taken).is_equal_approx(frozen + 1.2 + LAG_S, 0.0001)


func test_web_clock_started_after_the_frame_drew_stamps_on_its_first_read() -> void:
	# play() ran after this frame's draw (a scene change) and a 2 s load
	# followed; the first read comes with the last voice's count.
	var c := VoiceClock.new(true, LAG_S, RESYNC_S)
	c.start(FROM_S, T_PLAY)
	var first: float = c.position(T_PLAY + 2.0, FROM_S + 154.5)
	var next: float = c.position(T_PLAY + 2.2, FROM_S + 0.003)
	assert_float(first).is_equal_approx(FROM_S, 0.0001)
	assert_float(next).is_equal_approx(FROM_S + 0.2, 0.0001)


func test_web_clock_stamped_on_time_ignores_an_old_count_after_a_long_frame() -> void:
	# The frame drew right after play(), then a 2 s load ran before the
	# first read, which brings the last voice's count.
	var c := _web_clock()
	var first: float = c.position(T_STAMP + 2.0, FROM_S + 154.5)
	var next: float = c.position(T_STAMP + 2.2, _web_report(2.2))
	var later: float = c.position(T_STAMP + 3.5, _web_report(3.5))
	assert_float(first).is_equal_approx(FROM_S + 2.0, 0.0001)
	assert_float(next).is_equal_approx(FROM_S + 2.2, 0.0001)
	assert_float(later).is_equal_approx(FROM_S + 3.5, 0.0001)


func test_web_clock_read_in_the_starting_frame_waits_for_that_frame_to_draw() -> void:
	# The owner read the clock in the frame that started the voice, before
	# that frame drew; the draw took a second (shaders compiling at boot),
	# and the voice really started when it ended.
	var c := VoiceClock.new(true, LAG_S, RESYNC_S)
	c.start(FROM_S, T_PLAY, 7)
	var same: float = c.position(T_PLAY + 0.03, FROM_S, 7)
	c.stamp(T_PLAY + 1.0)
	var later: float = c.position(T_PLAY + 1.5, FROM_S, 8)
	assert_float(same).is_equal_approx(FROM_S, 0.0001)
	assert_float(later).is_equal_approx(FROM_S + 0.5, 0.0001)


func test_web_clock_keeps_wall_time_when_a_stall_after_the_start_delays_the_reports() -> void:
	# The frame drew right after play(), then the main thread stalled for
	# 1.55 s: the first read still shows the start (held past the clock's
	# cap), and from then on the reports come about 0.2 s stale at five
	# frames a second. The audio itself started on time.
	var c := _web_clock()
	var since: float = 1.55
	c.position(T_STAMP + since, FROM_S + 0.003)
	var worst: float = 0.0
	while since < 6.0:
		since += 0.2
		var p: float = c.position(T_STAMP + since, _web_report(since, 0.21))
		worst = maxf(worst, absf(p - (FROM_S + since)))
	assert_float(worst).is_less(0.001)


func test_web_clock_keeps_wall_time_when_reports_catch_up_slowly_after_a_stall() -> void:
	# A 3 s stall right after the start; the reports then come 1.2 s stale
	# and catch up over the next three seconds, at five frames a second.
	# The audio itself started on time.
	var c := _web_clock()
	var since: float = 3.0
	c.position(T_STAMP + since, FROM_S + 0.003)
	var ahead: float = -1.0
	var late_err: float = 0.0
	while since < 8.0:
		since += 0.2
		var stale: float = maxf(0.1, 1.2 - 0.4 * (since - 3.0))
		var p: float = c.position(T_STAMP + since, _web_report(since, stale))
		ahead = maxf(ahead, p - (FROM_S + since))
		if since >= 6.0:
			late_err = maxf(late_err, absf(p - (FROM_S + since)))
	assert_float(ahead).is_less_equal(0.001)
	assert_float(late_err).is_less(0.001)


func test_web_clock_keeps_time_when_the_first_report_after_a_long_frame_has_not_moved() -> void:
	# A 1 s frame; the first read after it still brings the report from
	# before it (its messages are not in yet), the next one has moved.
	var c := _web_clock()
	_run_to(c, 4.95)
	var before: float = _web_report(5.0)
	c.position(T_STAMP + 5.0, before)
	var p: float = c.position(T_STAMP + 6.0, before)
	var next: float = c.position(T_STAMP + 6.05, _web_report(6.05, 0.3))
	assert_float(p).is_equal_approx(FROM_S + 6.0, 0.0001)
	assert_float(next).is_equal_approx(FROM_S + 6.05, 0.0001)


func test_web_clock_follows_engine_restart_without_lag() -> void:
	var c := _web_clock()
	_run_to(c, 60.0)
	# The engine looped the voice to 0 by itself; the restart has no reset window.
	assert_float(c.position(T_STAMP + 60.2, 0.15)).is_equal_approx(0.15, 0.0001)
	assert_float(c.position(T_STAMP + 61.2, 1.15)).is_equal_approx(1.15, 0.0001)


func test_stopped_clock_returns_reported_position() -> void:
	var c := _web_clock()
	c.stop()
	assert_bool(c.is_running()).is_false()
	assert_float(c.position(T_STAMP + 3.0, 7.5)).is_equal(7.5)


func test_from_config_reads_web_tuning() -> void:
	var c := VoiceClock.from_config({"web_position_lag_s": 1.25, "web_resync_s": 0.4, "web_floor_margin_s": 0.08}, true)
	assert_bool(c.use_wall).is_true()
	assert_float(c.lag_s).is_equal(1.25)
	assert_float(c.resync_s).is_equal(0.4)
	assert_float(c.floor_margin_s).is_equal(0.08)
