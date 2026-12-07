extends GdUnitTestSuite
## MusicLoop: when and where the second voice starts for a loop or a song
## change, the alignment check, the linear handover, missed windows, the
## engine's own loop as a new pass, and a full simulated pass with start
## latency (the heard song never jumps by more than the tolerance).

const SONG: StringName = &"song_a"
const OTHER: StringName = &"song_b"
const A_TO_B: StringName = &"song_a_to_b"
## Track facts as the build makes them: twin 1 s, loop_offset after the twin.
const TRACKS: Dictionary = {
	&"song_a": {"length_s": 100.0, "loop_offset_s": 3.0, "loop": true},
	&"song_b": {"length_s": 80.0, "loop_offset_s": 2.5, "loop": true},
	&"song_a_to_b": {"length_s": 3.4, "loop_offset_s": 0.0, "loop": false},
}
const CFG: Dictionary = {
	"twin_s": 1.0, "splice_s": 0.03, "settle_s": 0.12, "align_tolerance_s": 0.006, "realign_tries": 2, "lead_s": 0.0,
	"drain_s": 0.2,
	"exits": {"song_a": {"song_b": {"at_s": 60.0, "via": "song_a_to_b"}}},
	"then": {"song_a_to_b": "song_b"},
}


func _info(cue: StringName) -> Dictionary:
	return TRACKS.get(cue, {})


func _loop(managed: bool = true) -> MusicLoop:
	var ml := MusicLoop.new(CFG, _info)
	ml.manage_self = managed
	return ml


func _ops(cmds: Array[Dictionary], op: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for c: Dictionary in cmds:
		if str(c["op"]) == op:
			out.append(c)
	return out


func test_manages_by_mode_and_platform() -> void:
	assert_bool(MusicLoop.manages("web", true)).is_true()
	assert_bool(MusicLoop.manages("web", false)).is_false()
	assert_bool(MusicLoop.manages("always", false)).is_true()
	assert_bool(MusicLoop.manages("never", true)).is_false()


func test_reads_its_tuning() -> void:
	var ml := _loop()
	assert_float(ml.twin_s).is_equal(1.0)
	assert_float(ml.splice_s).is_equal_approx(0.03, 0.0001)
	assert_int(ml.tries).is_equal(2)
	assert_float(ml.window_s()).is_equal_approx(1.0 - 0.12 - 0.03 - MusicLoop.MARGIN_S, 0.0001)


func test_start_plays_voice_zero_and_plans_the_twin_splice() -> void:
	var ml := _loop()
	var cmds: Array[Dictionary] = ml.start(SONG)
	var plays: Array[Dictionary] = _ops(cmds, "play")
	assert_int(plays.size()).is_equal(1)
	assert_int(plays[0]["slot"]).is_equal(0)
	assert_float(plays[0]["from_s"]).is_equal(0.0)
	# The splice starts where the end twin starts and lands where the twin
	# before loop_offset starts: the same audio.
	assert_float(ml.plan()["at"]).is_equal(99.0)
	assert_float(ml.plan()["to"]).is_equal(2.0)
	assert_str(String(ml.plan()["cue"])).is_equal(String(SONG))


func test_desktop_leaves_the_loop_to_the_engine() -> void:
	var ml := _loop(false)
	ml.start(SONG)
	assert_bool(ml.plan().is_empty()).is_true()
	assert_int(ml.step(0.016, [99.5, 0.0], [true, false]).size()).is_equal(0)


func test_partner_starts_as_far_into_the_twin_as_the_first_voice() -> void:
	var ml := _loop()
	ml.start(SONG)
	assert_int(ml.step(0.016, [98.99, 0.0], [true, false]).size()).is_equal(0)
	var cmds: Array[Dictionary] = ml.step(0.016, [99.013, 0.0], [true, false])
	assert_int(cmds.size()).is_equal(1)
	assert_int(cmds[0]["slot"]).is_equal(1)
	assert_float(cmds[0]["from_s"]).is_equal_approx(2.013, 0.0001)
	assert_bool(ml.is_splicing()).is_true()
	assert_float(ml.gain(1)).is_equal(0.0)


func test_aligned_partner_takes_over_with_a_linear_crossfade() -> void:
	var ml := _loop()
	ml.start(SONG)
	ml.step(0.016, [99.0, 0.0], [true, false])
	# Settle: still silent, then aligned within tolerance.
	ml.step(0.12, [99.12, 2.123], [true, true])
	assert_int(ml.state()).is_equal(MusicLoop.FADE)
	ml.step(0.015, [99.135, 2.138], [true, true])
	assert_float(ml.gain(0)).is_equal_approx(0.5, 0.001)
	assert_float(ml.gain(1)).is_equal_approx(0.5, 0.001)
	assert_float(ml.gain(0) + ml.gain(1)).is_equal_approx(1.0, 0.0001)
	var cmds: Array[Dictionary] = ml.step(0.015, [99.15, 2.153], [true, true])
	assert_int(ml.active_slot()).is_equal(1)
	assert_int(ml.passes()).is_equal(1)
	assert_float(ml.gain(0)).is_equal(0.0)
	assert_float(ml.gain(1)).is_equal(1.0)
	# The next pass is planned on the new voice.
	assert_float(ml.plan()["at"]).is_equal(99.0)


func test_old_voice_stops_only_after_its_drain() -> void:
	var ml := _loop()
	ml.start(SONG)
	ml.step(0.016, [99.0, 0.0], [true, false])
	ml.step(0.12, [99.12, 2.123], [true, true])
	# One long step completes the fade: the old voice is silent, not stopped.
	assert_int(_ops(ml.step(0.05, [99.17, 2.173], [true, true]), "stop").size()).is_equal(0)
	assert_float(ml.gain(0)).is_equal(0.0)
	# Still running on silent: the 2D player applies the new volumes a step late.
	assert_int(_ops(ml.step(0.15, [99.32, 2.323], [true, true]), "stop").size()).is_equal(0)
	assert_str(String(ml.cue_on(0))).is_equal(String(SONG))
	var cmds: Array[Dictionary] = ml.step(0.15, [99.47, 2.473], [true, true])
	assert_int(_ops(cmds, "stop").size()).is_equal(1)
	assert_int(_ops(cmds, "stop")[0]["slot"]).is_equal(0)
	assert_str(String(ml.cue_on(0))).is_equal("")


func test_drain_waits_two_steps_even_when_a_step_outlasts_it() -> void:
	var ml := _loop()
	ml.start(SONG)
	ml.step(0.016, [99.0, 0.0], [true, false])
	ml.step(0.2, [99.2, 2.2], [true, true])
	ml.step(0.2, [99.4, 2.4], [true, true])
	# A 0.3 s step is longer than the drain, but only one step has passed.
	assert_int(_ops(ml.step(0.3, [99.7, 2.7], [true, true]), "stop").size()).is_equal(0)
	assert_int(_ops(ml.step(0.3, [100.0, 3.0], [true, true]), "stop").size()).is_equal(1)


func test_stop_during_drain_stops_both_voices() -> void:
	var ml := _loop()
	ml.start(SONG)
	ml.step(0.016, [99.0, 0.0], [true, false])
	ml.step(0.12, [99.12, 2.123], [true, true])
	ml.step(0.05, [99.17, 2.173], [true, true])
	assert_int(_ops(ml.stop(), "stop").size()).is_equal(2)


func test_misaligned_partner_is_restarted_where_it_should_be() -> void:
	var ml := _loop()
	ml.start(SONG)
	ml.step(0.016, [99.0, 0.0], [true, false])
	# 20 ms behind: it started 20 ms late, so it restarts 20 ms further on.
	var cmds: Array[Dictionary] = ml.step(0.12, [99.12, 2.10], [true, true])
	assert_int(cmds.size()).is_equal(1)
	assert_int(cmds[0]["slot"]).is_equal(1)
	assert_float(cmds[0]["from_s"]).is_equal_approx(2.14, 0.0001)
	assert_float(ml.learned_lead_s()).is_equal_approx(0.02, 0.0001)
	assert_int(ml.state()).is_equal(MusicLoop.SETTLE)


func test_realign_gives_up_after_its_tries() -> void:
	var ml := _loop()
	ml.start(SONG)
	ml.step(0.016, [99.0, 0.0], [true, false])
	assert_int(ml.step(0.12, [99.12, 2.10], [true, true]).size()).is_equal(1)
	assert_int(ml.step(0.12, [99.24, 2.22], [true, true]).size()).is_equal(1)
	# Out of tries: it hands over as it is rather than miss the twin.
	assert_int(ml.step(0.12, [99.36, 2.34], [true, true]).size()).is_equal(0)
	assert_int(ml.state()).is_equal(MusicLoop.FADE)


func test_missed_window_leaves_the_loop_to_the_engine() -> void:
	var ml := _loop()
	ml.start(SONG)
	ml.step(0.016, [98.5, 0.0], [true, false])
	# A long hitch: the twin is almost over, too late to splice inside it.
	var cmds: Array[Dictionary] = ml.step(1.0, [99.0 + ml.window_s() + 0.01, 0.0], [true, false])
	assert_int(cmds.size()).is_equal(0)
	assert_bool(ml.is_splicing()).is_false()
	assert_bool(ml.plan().is_empty()).is_true()


func test_engine_loop_starts_a_new_pass() -> void:
	var ml := _loop(false)
	var asked: Array[StringName] = []
	ml.chooser = func(c: StringName) -> StringName:
		asked.append(c)
		return c
	ml.start(SONG)
	ml.step(0.016, [99.9, 0.0], [true, false])
	ml.step(0.016, [3.01, 0.0], [true, false])
	assert_int(asked.size()).is_equal(2)


func test_chosen_song_leaves_at_its_exit_through_the_transition() -> void:
	var ml := _loop(false)
	ml.chooser = func(_c: StringName) -> StringName: return OTHER
	var cmds: Array[Dictionary] = ml.start(SONG)
	assert_float(ml.plan()["at"]).is_equal(60.0)
	assert_str(String(ml.plan()["cue"])).is_equal(String(A_TO_B))
	assert_float(ml.plan()["to"]).is_equal(0.0)
	var prepared: Array[String] = []
	for c: Dictionary in _ops(cmds, "prepare"):
		prepared.append(String(c["cue"]))
	assert_array(prepared).contains_exactly_in_any_order([String(A_TO_B), String(OTHER)])
	cmds = ml.step(0.016, [60.004, 0.0], [true, false])
	assert_str(String(cmds[0]["cue"])).is_equal(String(A_TO_B))
	assert_float(cmds[0]["from_s"]).is_equal_approx(0.004, 0.0001)


func test_transition_hands_over_to_its_song_before_the_opening_twin() -> void:
	var ml := _loop(false)
	ml.start(A_TO_B)
	# Transition: 3.4 s, its end twin starts at 2.4 s; song_b's twin before
	# its loop_offset (2.5 s) starts at 1.5 s.
	assert_float(ml.plan()["at"]).is_equal_approx(2.4, 0.0001)
	assert_str(String(ml.plan()["cue"])).is_equal(String(OTHER))
	assert_float(ml.plan()["to"]).is_equal_approx(1.5, 0.0001)


func test_song_started_past_its_exit_loops_once_more() -> void:
	var ml := _loop()
	ml.chooser = func(_c: StringName) -> StringName: return OTHER
	ml.start(SONG, 70.0)
	assert_str(String(ml.plan()["cue"])).is_equal(String(SONG))
	assert_float(ml.plan()["at"]).is_equal(99.0)


func test_same_song_chosen_just_loops() -> void:
	var ml := _loop()
	ml.chooser = func(c: StringName) -> StringName: return c
	ml.start(SONG)
	assert_str(String(ml.plan()["cue"])).is_equal(String(SONG))


func test_transition_that_ran_out_goes_on_to_its_song() -> void:
	var ml := _loop(false)
	ml.start(A_TO_B)
	var cmds: Array[Dictionary] = ml.step(0.016, [0.0, 0.0], [false, false])
	assert_int(cmds.size()).is_greater_equal(1)
	assert_str(String(cmds[0]["cue"])).is_equal(String(OTHER))
	assert_float(cmds[0]["from_s"]).is_equal_approx(2.5, 0.0001)
	assert_str(String(ml.active_cue())).is_equal(String(OTHER))


func test_stop_stops_both_voices() -> void:
	var ml := _loop()
	ml.start(SONG)
	ml.step(0.016, [99.0, 0.0], [true, false])
	var cmds: Array[Dictionary] = ml.stop()
	assert_int(_ops(cmds, "stop").size()).is_equal(2)
	assert_int(ml.state()).is_equal(MusicLoop.IDLE)
	assert_str(String(ml.active_cue())).is_equal("")


func test_stream_info_of_nothing_plans_nothing() -> void:
	var info: Dictionary = MusicLoop.stream_info(null, true)
	assert_float(info["length_s"]).is_equal(0.0)
	var ml := MusicLoop.new(CFG, func(_c: StringName) -> Dictionary: return info)
	ml.manage_self = true
	ml.start(&"none")
	assert_bool(ml.plan().is_empty()).is_true()


## Two fake voices: play() starts a voice [param latency] seconds late. The
## first check sees the partner behind, learns the latency and restarts it
## in line; the song as heard (the louder voice, unwrapped by the loop
## length) never jumps by more than the tolerance, and the next splice
## starts in line at once.
func test_simulated_passes_with_start_latency_stay_continuous() -> void:
	var ml := _loop()
	var dt: float = 1.0 / 60.0
	# Two frames late (the fake voice holds still for two frames after play).
	var latency: float = 2.0 * dt
	var loop_len: float = 97.0
	var pos: Array[float] = [95.0, 0.0]
	var on: Array[bool] = [true, false]
	var wait: Array[float] = [0.0, 0.0]
	var base: Array[float] = [0.0, 0.0]
	var restarts: Array[int] = [0, 0]
	ml.start(SONG, 95.0)
	var prev: float = 95.0
	var worst: float = 0.0
	var t: float = 0.0
	while t < 110.0:
		for v: int in 2:
			if on[v]:
				if wait[v] > 0.0:
					wait[v] = maxf(0.0, wait[v] - dt)
				else:
					pos[v] += dt
		var active: int = ml.active_slot()
		for c: Dictionary in ml.step(dt, pos, on):
			var slot: int = int(c.get("slot", -1))
			match str(c["op"]):
				"play":
					pos[slot] = float(c["from_s"])
					on[slot] = true
					wait[slot] = latency
					base[slot] = base[active] + loop_len
					restarts[ml.passes()] += 1
				"stop":
					on[slot] = false
		var loud: int = 0 if ml.gain(0) >= ml.gain(1) else 1
		var heard: float = pos[loud] + base[loud]
		worst = maxf(worst, absf(heard - prev - dt))
		prev = heard
		t += dt
	assert_int(ml.passes()).is_equal(2)
	assert_float(worst).is_less(ml.tolerance_s)
	assert_float(ml.learned_lead_s()).is_equal_approx(latency, 0.001)
	# First splice: a start and one restart; the second starts in line.
	assert_int(restarts[0]).is_equal(2)
	assert_int(restarts[1]).is_equal(1)
