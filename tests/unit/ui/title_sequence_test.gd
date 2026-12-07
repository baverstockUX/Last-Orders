extends GdUnitTestSuite
## TitleSequence: the painting alone, the logo struck in, the tagline, the
## prompt, then the menu on any press; skippable at every point; the
## reduced motion, Reduce flashing and back-from-a-night paths. TitleIdle:
## the painting plays alone after a while without input.

const CFG: Dictionary = {
	"painting_s": 1.0, "cut_in_s": 0.12, "afterglow_s": 0.6, "fade_s": 0.8, "fade_steps": 4,
	"tagline_delay_s": 0.2, "tagline_cps": 20.0, "prompt_delay_s": 0.3, "prompt_pulse_hz": 1.0,
}
const TAGLINE: int = 30


func _seq(reduced: bool = false, flashes: bool = true, skip: bool = false) -> TitleSequence:
	return TitleSequence.new(CFG, reduced, flashes, skip, TAGLINE)


func test_plays_painting_reveal_tagline_prompt() -> void:
	var s: TitleSequence = _seq()
	assert_int(s.state).is_equal(TitleSequence.State.PAINTING)
	assert_float(s.logo_alpha()).is_equal(0.0)
	assert_int(s.tagline_chars()).is_equal(0)
	s.step(0.9)
	assert_int(s.state).is_equal(TitleSequence.State.PAINTING)
	s.step(0.2)
	assert_int(s.state).is_equal(TitleSequence.State.REVEAL)
	assert_bool(s.events.has(TitleSequence.EV_STRIKE)).is_true()
	assert_float(s.logo_alpha()).is_equal(1.0)
	s.step(0.9)
	assert_int(s.state).is_equal(TitleSequence.State.TAGLINE)
	s.step(0.5)
	assert_int(s.tagline_chars()).is_equal(10)
	s.step(1.4)
	assert_int(s.state).is_equal(TitleSequence.State.PROMPT)
	assert_int(s.tagline_chars()).is_equal(-1)
	assert_bool(s.prompt_visible()).is_true()
	assert_bool(s.menu_visible()).is_false()
	assert_bool(s.unlocked).is_false()


func test_strike_cuts_letters_in_then_cools() -> void:
	var s: TitleSequence = _seq()
	s.step(1.0)
	s.step(0.01)
	assert_int(s.logo_heat()).is_equal(3)
	assert_float(s.logo_shown()).is_equal_approx(1.0 / 3.0, 0.001)
	s.step(0.06)
	assert_float(s.logo_shown()).is_equal_approx(2.0 / 3.0, 0.001)
	s.step(0.1)
	assert_float(s.logo_shown()).is_equal(1.0)
	assert_int(s.logo_heat()).is_equal(2)
	s.step(0.3)
	assert_int(s.logo_heat()).is_equal(1)
	s.step(0.3)
	assert_int(s.logo_heat()).is_equal(0)


func test_any_press_skips_to_the_menu_from_every_state() -> void:
	for advance: float in [0.0, 1.05, 2.0, 5.0]:
		var s: TitleSequence = _seq()
		var t: float = 0.0
		while t < advance:
			s.step(0.05)
			t += 0.05
		assert_bool(s.press()).is_true()
		assert_bool(s.events.has(TitleSequence.EV_MENU)).is_true()
		assert_bool(s.menu_visible()).is_true()
		assert_bool(s.unlocked).is_true()
		assert_float(s.logo_alpha()).is_equal(1.0)
		assert_float(s.logo_shown()).is_equal(1.0)
		assert_int(s.logo_heat()).is_equal(0)
		assert_int(s.tagline_chars()).is_equal(-1)
		# A press at the menu belongs to the menu.
		assert_bool(s.press()).is_false()


func test_back_from_a_night_starts_at_the_menu() -> void:
	var s: TitleSequence = _seq(false, true, true)
	assert_bool(s.menu_visible()).is_true()
	assert_bool(s.unlocked).is_true()
	s.step(5.0)
	assert_array(s.events).is_empty()
	assert_bool(s.press()).is_false()


func test_reduced_motion_shows_the_final_state_and_a_steady_prompt() -> void:
	var s: TitleSequence = _seq(true)
	assert_int(s.state).is_equal(TitleSequence.State.PROMPT)
	assert_float(s.logo_alpha()).is_equal(1.0)
	assert_float(s.logo_shown()).is_equal(1.0)
	assert_int(s.tagline_chars()).is_equal(-1)
	for i: int in 40:
		s.step(0.1)
		assert_float(s.prompt_alpha()).is_equal(1.0)
		assert_bool(s.events.has(TitleSequence.EV_STRIKE)).is_false()
	# It still waits for the press (the browser needs one).
	assert_bool(s.menu_visible()).is_false()
	assert_bool(s.press()).is_true()


func test_reduce_flashing_fades_in_steps_with_no_strike() -> void:
	var s: TitleSequence = _seq(false, false)
	var seen: Dictionary = {}
	for i: int in 60:
		s.step(0.05)
		assert_bool(s.events.has(TitleSequence.EV_STRIKE)).is_false()
		assert_int(s.logo_heat()).is_equal(0)
		if s.state == TitleSequence.State.REVEAL:
			assert_float(s.logo_shown()).is_equal(1.0)
			seen[s.logo_alpha()] = true
	assert_array(seen.keys()).contains_exactly_in_any_order([0.25, 0.5, 0.75, 1.0])


func test_prompt_pulses_in_two_steps() -> void:
	var s: TitleSequence = _seq()
	for i: int in 100:
		s.step(0.05)
	var seen: Dictionary = {}
	for i: int in 40:
		s.step(0.05)
		seen[s.prompt_alpha()] = true
	assert_array(seen.keys()).contains_exactly_in_any_order([1.0, 0.45])


func test_turning_reduced_motion_on_mid_opening_jumps_to_the_prompt() -> void:
	var s: TitleSequence = _seq()
	s.step(0.3)
	s.set_flags(true, true)
	assert_int(s.state).is_equal(TitleSequence.State.PROMPT)


func test_press_kinds() -> void:
	var key := InputEventKey.new()
	key.pressed = true
	assert_bool(TitleSequence.is_press(key)).is_true()
	key.echo = true
	assert_bool(TitleSequence.is_press(key)).is_false()
	var pad := InputEventJoypadButton.new()
	pad.pressed = true
	assert_bool(TitleSequence.is_press(pad)).is_true()
	pad.pressed = false
	assert_bool(TitleSequence.is_press(pad)).is_false()
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	assert_bool(TitleSequence.is_press(touch)).is_true()
	var click := InputEventMouseButton.new()
	click.pressed = true
	assert_bool(TitleSequence.is_press(click)).is_true()
	assert_bool(TitleSequence.is_press(InputEventMouseMotion.new())).is_false()
	assert_bool(TitleSequence.is_press(InputEventJoypadMotion.new())).is_false()


func test_idle_after_a_while_and_any_input_wakes() -> void:
	var idle := TitleIdle.new({"after_s": 30.0, "fade_s": 0.6, "fade_steps": 4})
	for i: int in 299:
		idle.step(0.1)
	assert_bool(idle.is_idle()).is_false()
	assert_float(idle.ui_alpha()).is_equal(1.0)
	idle.step(0.2)
	assert_bool(idle.is_idle()).is_true()
	var seen: Dictionary = {}
	for i: int in 20:
		idle.step(0.05)
		seen[idle.ui_alpha()] = true
	assert_float(idle.ui_alpha()).is_equal(0.0)
	assert_bool(seen.has(0.5)).is_true()
	# The waking input is used up; the next one is not.
	assert_bool(idle.poke()).is_true()
	assert_bool(idle.is_idle()).is_false()
	assert_bool(idle.poke()).is_false()
	for i: int in 20:
		idle.step(0.05)
	assert_float(idle.ui_alpha()).is_equal(1.0)


func test_idle_clock_waits_while_busy_and_zero_never_idles() -> void:
	var idle := TitleIdle.new({"after_s": 5.0})
	for i: int in 100:
		idle.step(0.1, true)
	assert_bool(idle.is_idle()).is_false()
	for i: int in 51:
		idle.step(0.1)
	assert_bool(idle.is_idle()).is_true()
	var never := TitleIdle.new({"after_s": 0.0})
	never.step(1000.0)
	assert_bool(never.is_idle()).is_false()
	assert_float(never.ui_alpha()).is_equal(1.0)
