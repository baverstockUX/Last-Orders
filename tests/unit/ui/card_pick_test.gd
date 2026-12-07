extends GdUnitTestSuite
## CardPick (src/ui/common/cards): the state machine of a row of cards:
## idle, focused, picked, burning, flying, done; confirm again skips; Reduce
## motion is one fade.

const CFG: Dictionary = {"pulse_s": 0.1, "burn_s": 0.28, "fly_s": 0.28, "land_s": 0.12, "reduced_fade_s": 0.15}
const COUNT: int = 3
const CHOSEN: int = 1


func _pick(reduced: bool = false, flies: bool = true) -> CardPick:
	return CardPick.new(CardMotion.from_config(CFG, reduced), COUNT, flies)


func test_cards_are_idle_until_one_is_focused() -> void:
	var p := _pick()
	for i: int in COUNT:
		assert_int(p.state_of(i)).is_equal(CardPick.State.IDLE)
	assert_bool(p.focus(2)).is_true()
	assert_int(p.state_of(2)).is_equal(CardPick.State.FOCUSED)
	assert_int(p.state_of(0)).is_equal(CardPick.State.IDLE)
	# The same card again is not a move (no second ui_move).
	assert_bool(p.focus(2)).is_false()
	assert_bool(p.is_busy()).is_false()


func test_the_picked_card_pulses_while_the_others_wait() -> void:
	var p := _pick()
	assert_bool(p.pick(CHOSEN)).is_true()
	assert_int(p.phase()).is_equal(CardPick.Phase.PULSE)
	assert_int(p.state_of(CHOSEN)).is_equal(CardPick.State.PICKED)
	assert_int(p.state_of(0)).is_equal(CardPick.State.IDLE)
	assert_bool(p.is_busy()).is_true()


func test_the_sequence_runs_pulse_burn_fly_land_done() -> void:
	var p := _pick()
	p.pick(CHOSEN)
	assert_array(p.advance(0.1)).contains_exactly([CardPick.Phase.BURN])
	assert_int(p.state_of(CHOSEN)).is_equal(CardPick.State.PICKED)
	assert_int(p.state_of(0)).is_equal(CardPick.State.BURNING)
	assert_int(p.state_of(2)).is_equal(CardPick.State.BURNING)
	assert_array(p.advance(0.28)).contains_exactly([CardPick.Phase.FLY])
	assert_int(p.state_of(CHOSEN)).is_equal(CardPick.State.FLYING)
	assert_int(p.state_of(0)).is_equal(CardPick.State.DONE)
	assert_array(p.advance(0.28)).contains_exactly([CardPick.Phase.LAND])
	assert_int(p.state_of(CHOSEN)).is_equal(CardPick.State.FLYING)
	assert_array(p.advance(0.12)).contains_exactly([CardPick.Phase.DONE])
	assert_bool(p.is_done()).is_true()
	for i: int in COUNT:
		assert_int(p.state_of(i)).is_equal(CardPick.State.DONE)
	assert_bool(p.was_skipped()).is_false()


func test_one_long_frame_reports_every_phase_it_passed() -> void:
	var p := _pick()
	p.pick(CHOSEN)
	assert_array(p.advance(5.0)).contains_exactly([CardPick.Phase.BURN, CardPick.Phase.FLY, CardPick.Phase.LAND, CardPick.Phase.DONE])
	assert_array(p.advance(1.0)).is_empty()


func test_phase_progress_runs_from_nought_to_one() -> void:
	var p := _pick()
	assert_float(p.phase_u()).is_equal(0.0)
	p.pick(CHOSEN)
	p.advance(0.1)
	p.advance(0.14)
	assert_float(p.phase_u()).is_equal_approx(0.5, 0.001)
	p.advance(9.0)
	assert_float(p.phase_u()).is_equal(1.0)


func test_a_second_pick_is_refused() -> void:
	var p := _pick()
	assert_bool(p.pick(CHOSEN)).is_true()
	assert_bool(p.pick(0)).is_false()
	assert_int(p.chosen()).is_equal(CHOSEN)
	assert_bool(p.focus(0)).is_false()


func test_an_index_out_of_range_is_refused() -> void:
	var p := _pick()
	assert_bool(p.pick(-1)).is_false()
	assert_bool(p.pick(COUNT)).is_false()
	assert_bool(p.is_busy()).is_false()


func test_confirm_again_skips_to_the_end() -> void:
	var p := _pick()
	assert_bool(p.skip()).is_false()
	p.pick(CHOSEN)
	p.advance(0.05)
	assert_bool(p.skip()).is_true()
	assert_bool(p.is_done()).is_true()
	assert_bool(p.was_skipped()).is_true()
	assert_int(p.chosen()).is_equal(CHOSEN)
	# Nothing is left to skip or to play.
	assert_bool(p.skip()).is_false()
	assert_array(p.advance(1.0)).is_empty()


func test_a_card_with_no_home_does_not_fly() -> void:
	var p := _pick(false, false)
	p.pick(CHOSEN)
	assert_bool(p.flies()).is_false()
	assert_array(p.advance(0.1)).contains_exactly([CardPick.Phase.BURN])
	assert_array(p.advance(0.28)).contains_exactly([CardPick.Phase.DONE])


func test_reduce_motion_is_one_fade_with_no_burn_or_flight() -> void:
	var p := _pick(true)
	p.pick(CHOSEN)
	assert_int(p.phase()).is_equal(CardPick.Phase.FADE)
	assert_bool(p.flies()).is_false()
	assert_float(p.fade_alpha(0)).is_equal(1.0)
	p.advance(0.075)
	# The others are gone by half way; the picked card fades last.
	assert_float(p.fade_alpha(0)).is_equal_approx(0.0, 0.001)
	assert_float(p.fade_alpha(CHOSEN)).is_equal_approx(1.0, 0.001)
	assert_array(p.advance(0.075)).contains_exactly([CardPick.Phase.DONE])
	assert_float(p.fade_alpha(CHOSEN)).is_equal(0.0)


func test_a_phase_of_no_length_is_passed_over() -> void:
	var p := CardPick.new(CardMotion.from_config({"pulse_s": 0.0, "burn_s": 0.2, "fly_s": 0.2, "land_s": 0.0}, false), COUNT)
	p.pick(0)
	assert_int(p.phase()).is_equal(CardPick.Phase.BURN)
	assert_array(p.advance(0.4)).contains_exactly([CardPick.Phase.FLY, CardPick.Phase.LAND, CardPick.Phase.DONE])
