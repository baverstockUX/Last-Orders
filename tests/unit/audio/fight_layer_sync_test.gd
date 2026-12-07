extends GdUnitTestSuite
## FightLayerSync: a layer voice that is off its music voice is started
## again where the music is; voices in step, or a loop apart, are left alone.

const STEP: float = 1.0 / 60.0
const LOOP_S: float = 150.0
const CFG: Dictionary = {"sync_tolerance_s": 0.004, "sync_confirm": 3, "sync_cooldown_s": 0.5, "sync_mute_s": 0.1, "sync_unmute_s": 0.05}


func test_voices_in_step_are_left_alone() -> void:
	var s := FightLayerSync.new(CFG)
	for i: int in 120:
		var p: float = 10.0 + i * STEP
		assert_float(s.step(STEP, p, p + 0.001, LOOP_S)).is_equal(FightLayerSync.NONE)
	assert_int(s.restarts()).is_equal(0)
	assert_float(s.gain()).is_equal(1.0)


func test_a_steady_offset_restarts_the_layer_at_the_music() -> void:
	var s := FightLayerSync.new(CFG)
	assert_float(s.step(STEP, 10.0, 10.011, LOOP_S)).is_equal(FightLayerSync.NONE)
	assert_float(s.step(STEP, 10.02, 10.031, LOOP_S)).is_equal(FightLayerSync.NONE)
	assert_float(s.step(STEP, 10.04, 10.051, LOOP_S)).is_equal_approx(10.04, 0.0001)
	assert_int(s.restarts()).is_equal(1)
	assert_float(s.gain()).is_equal(0.0)
	assert_float(s.last_error_s()).is_equal_approx(0.011, 0.0001)


func test_a_single_odd_reading_is_ignored() -> void:
	var s := FightLayerSync.new(CFG)
	assert_float(s.step(STEP, 10.0, 10.02, LOOP_S)).is_equal(FightLayerSync.NONE)
	assert_float(s.step(STEP, 10.02, 10.02, LOOP_S)).is_equal(FightLayerSync.NONE)
	assert_float(s.step(STEP, 10.04, 10.06, LOOP_S)).is_equal(FightLayerSync.NONE)
	assert_float(s.step(STEP, 10.06, 10.08, LOOP_S)).is_equal(FightLayerSync.NONE)
	assert_int(s.restarts()).is_equal(0)


func test_one_voice_a_loop_ahead_is_not_an_error() -> void:
	var s := FightLayerSync.new(CFG)
	for i: int in 10:
		assert_float(s.step(STEP, 3.01, 3.01 + LOOP_S - 0.01, LOOP_S)).is_equal(FightLayerSync.NONE)
		assert_float(s.step(STEP, 153.0, 3.02, LOOP_S)).is_equal(FightLayerSync.NONE)
	assert_int(s.restarts()).is_equal(0)


func test_the_mute_lifts_after_the_restart() -> void:
	var s := FightLayerSync.new(CFG)
	for i: int in 3:
		s.step(STEP, 10.0, 10.02, LOOP_S)
	assert_float(s.gain()).is_equal(0.0)
	for i: int in 5:
		s.step(STEP, 11.0, 11.0, LOOP_S)
	assert_float(s.gain()).is_equal(0.0)
	for i: int in 6:
		s.step(STEP, 11.0, 11.0, LOOP_S)
	assert_float(s.gain()).is_equal(1.0)


func test_restarts_wait_for_the_cooldown() -> void:
	var s := FightLayerSync.new(CFG)
	var count: int = 0
	for i: int in 30:
		if s.step(STEP, 10.0, 10.02, LOOP_S) >= 0.0:
			count += 1
	assert_int(count).is_equal(1)


func test_a_restart_that_lands_off_teaches_the_lead() -> void:
	var s := FightLayerSync.new(CFG)
	for i: int in 3:
		s.step(STEP, 10.0, 10.5, LOOP_S)
	assert_float(s.learned_lead_s()).is_equal(0.0)
	# The restart landed 10 ms late: the next one starts 10 ms further on.
	var to: float = FightLayerSync.NONE
	for i: int in 60:
		to = s.step(STEP, 20.0, 19.99, LOOP_S)
		if to >= 0.0:
			break
	assert_float(s.learned_lead_s()).is_equal_approx(0.01, 0.0001)
	assert_float(to).is_equal_approx(20.01, 0.0001)


func test_restart_forgets_the_count_but_keeps_the_lead() -> void:
	var s := FightLayerSync.new(CFG)
	s.step(STEP, 10.0, 10.02, LOOP_S)
	s.step(STEP, 10.0, 10.02, LOOP_S)
	s.restart()
	assert_float(s.step(STEP, 10.0, 10.02, LOOP_S)).is_equal(FightLayerSync.NONE)
	assert_float(s.gain()).is_equal(1.0)
