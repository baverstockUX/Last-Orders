extends GdUnitTestSuite
## DuckStack: the volume ducks of music and ambience as a state machine.
## Stacked reasons (pause and a stinger together), release in either order,
## timed holds, per-reason fades, and the shipped levels in
## data/balance/audio.json.

const AUDIO_PATH: String = "res://data/balance/audio.json"
## One frame of the fixtures' clock.
const TICK_S: float = 1.0 / 60.0
## Long enough for any fixture fade to settle.
const SETTLE_S: float = 12.0

const MUSIC: Dictionary = {
	"dialogue_db": -5.0, "stinger_db": -15.0, "pause_db": -12.0,
	"pause_attack_s": 0.4, "pause_release_s": 0.5, "stinger_attack_s": 0.1, "stinger_release_s": 0.9,
	"stack_db": -2.0, "floor_db": -24.0, "attack_s": 0.25, "release_s": 0.7,
}
const AMBIENCE: Dictionary = {"dialogue_db": -3.0, "pause_db": -10.0, "stinger_db": -6.0}


func _stack() -> DuckStack:
	var s := DuckStack.new()
	s.configure(MUSIC, AMBIENCE)
	return s


func _run(s: DuckStack, seconds: float) -> void:
	var left: float = seconds
	while left > 0.0:
		s.step(TICK_S)
		left -= TICK_S


func test_nothing_held_is_zero_db() -> void:
	var s := _stack()
	_run(s, 1.0)
	assert_float(s.music_db()).is_equal(0.0)
	assert_float(s.ambience_db()).is_equal(0.0)
	assert_bool(s.is_settled()).is_true()


func test_one_reason_settles_on_its_own_levels() -> void:
	var s := _stack()
	s.hold(&"pause")
	assert_float(s.music_target_db()).is_equal(-12.0)
	assert_float(s.ambience_target_db()).is_equal(-10.0)
	_run(s, SETTLE_S)
	assert_float(s.music_db()).is_equal(-12.0)
	assert_float(s.ambience_db()).is_equal(-10.0)


func test_an_unlisted_reason_uses_the_default_levels() -> void:
	var s := _stack()
	s.hold(&"somebody_new")
	assert_float(s.music_target_db()).is_equal(DuckStack.DEFAULT_MUSIC_DB)
	assert_float(s.ambience_target_db()).is_equal(DuckStack.DEFAULT_AMBIENCE_DB)


func test_pause_and_stinger_stack_deepest_plus_a_step() -> void:
	var s := _stack()
	s.hold(&"pause")
	s.hold(&"stinger")
	# Deepest (-15) plus stack_db for the one other reason.
	assert_float(s.music_target_db()).is_equal(-17.0)
	assert_float(s.ambience_target_db()).is_equal(-12.0)
	assert_array(s.reasons()).is_equal([&"pause", &"stinger"] as Array[StringName])


func test_releasing_the_stinger_first_leaves_the_pause() -> void:
	var s := _stack()
	s.hold(&"pause")
	s.hold(&"stinger")
	_run(s, SETTLE_S)
	s.release(&"stinger")
	assert_float(s.music_target_db()).is_equal(-12.0)
	_run(s, SETTLE_S)
	assert_float(s.music_db()).is_equal(-12.0)
	s.release(&"pause")
	_run(s, SETTLE_S)
	assert_float(s.music_db()).is_equal(0.0)
	assert_float(s.ambience_db()).is_equal(0.0)


func test_releasing_the_pause_first_leaves_the_stinger() -> void:
	var s := _stack()
	s.hold(&"pause")
	s.hold(&"stinger")
	_run(s, SETTLE_S)
	s.release(&"pause")
	assert_float(s.music_target_db()).is_equal(-15.0)
	assert_float(s.ambience_target_db()).is_equal(-6.0)
	s.release(&"stinger")
	assert_float(s.music_target_db()).is_equal(0.0)
	_run(s, SETTLE_S)
	assert_bool(s.is_settled()).is_true()
	assert_float(s.music_db()).is_equal(0.0)


func test_holding_twice_and_releasing_once_lets_go() -> void:
	var s := _stack()
	s.hold(&"pause")
	s.hold(&"pause")
	assert_array(s.reasons()).has_size(1)
	s.release(&"pause")
	assert_bool(s.is_held(&"pause")).is_false()
	s.release(&"pause")
	assert_float(s.music_target_db()).is_equal(0.0)


func test_a_timed_hold_lets_go_by_itself() -> void:
	var s := _stack()
	s.hold_for(&"stinger", 1.0)
	_run(s, 0.9)
	assert_bool(s.is_held(&"stinger")).is_true()
	_run(s, 0.2)
	assert_bool(s.is_held(&"stinger")).is_false()
	assert_float(s.music_target_db()).is_equal(0.0)


func test_a_stinger_that_ends_under_the_pause_leaves_the_pause() -> void:
	var s := _stack()
	s.hold(&"pause")
	s.hold_for(&"stinger", 0.5)
	_run(s, 0.25)
	assert_float(s.music_target_db()).is_equal(-17.0)
	_run(s, SETTLE_S)
	assert_bool(s.is_held(&"pause")).is_true()
	assert_float(s.music_db()).is_equal(-12.0)


func test_a_timed_hold_never_shortens_and_zero_does_nothing() -> void:
	var s := _stack()
	s.hold_for(&"stinger", 0.0)
	assert_bool(s.is_held(&"stinger")).is_false()
	s.hold_for(&"stinger", 2.0)
	s.hold_for(&"stinger", 0.5)
	_run(s, 1.0)
	assert_bool(s.is_held(&"stinger")).is_true()
	# A reason held until released is not turned into a timed one.
	s.hold(&"pause")
	s.hold_for(&"pause", 0.1)
	_run(s, 1.0)
	assert_bool(s.is_held(&"pause")).is_true()


func test_clear_lets_everything_go() -> void:
	var s := _stack()
	s.hold(&"pause")
	s.hold_for(&"stinger", 5.0)
	s.clear()
	assert_array(s.reasons()).is_empty()
	_run(s, SETTLE_S)
	assert_float(s.music_db()).is_equal(0.0)


func test_levels_move_smoothly_and_never_overshoot() -> void:
	var s := _stack()
	s.hold(&"pause")
	var last: float = 0.0
	for i: int in 120:
		s.step(TICK_S)
		assert_float(s.music_db()).is_less_equal(last)
		assert_float(s.music_db()).is_greater_equal(-12.0)
		# No jump bigger than a frame of the fade could make.
		assert_float(last - s.music_db()).is_less(1.0)
		last = s.music_db()
	s.release(&"pause")
	for i: int in 120:
		s.step(TICK_S)
		assert_float(s.music_db()).is_greater_equal(last)
		assert_float(s.music_db()).is_less_equal(0.0)
		last = s.music_db()


func test_each_reason_fades_with_its_own_times() -> void:
	# After one attack time an exponential fade has covered about 63%.
	var slow := _stack()
	slow.hold(&"pause")
	_run(slow, 0.4)
	assert_float(slow.music_db() / -12.0).is_between(0.58, 0.68)
	var fast := _stack()
	fast.hold(&"stinger")
	_run(fast, 0.1)
	assert_float(fast.music_db() / -15.0).is_between(0.58, 0.72)
	# The release in use is that of the reason let go last.
	_run(fast, SETTLE_S)
	fast.release(&"stinger")
	_run(fast, 0.9)
	assert_float(fast.music_db() / -15.0).is_between(0.3, 0.42)


func test_a_zero_time_snaps() -> void:
	var s := DuckStack.new()
	s.configure({"pause_db": -9.0, "attack_s": 0.0, "release_s": 0.0}, {})
	s.hold(&"pause")
	s.step(TICK_S)
	assert_float(s.music_db()).is_equal(-9.0)
	s.release(&"pause")
	s.step(TICK_S)
	assert_float(s.music_db()).is_equal(0.0)


func test_combine_respects_the_floor_and_ignores_a_positive_step() -> void:
	assert_float(DuckStack.combine([] as Array[float], -2.0, -24.0)).is_equal(0.0)
	assert_float(DuckStack.combine([-12.0] as Array[float], -2.0, -24.0)).is_equal(-12.0)
	assert_float(DuckStack.combine([-12.0, -15.0, -5.0] as Array[float], -2.0, -24.0)).is_equal(-19.0)
	assert_float(DuckStack.combine([-12.0, -15.0, -5.0] as Array[float], -8.0, -24.0)).is_equal(-24.0)
	assert_float(DuckStack.combine([-12.0, -15.0] as Array[float], 3.0, -24.0)).is_equal(-15.0)


func test_a_duck_never_raises_the_level() -> void:
	assert_float(DuckStack.reason_db({"odd_db": 4.0}, &"odd", -5.0)).is_equal(0.0)
	assert_float(DuckStack.reason_db({"odd_db": "loud"}, &"odd", -5.0)).is_equal(-5.0)


func test_without_a_table_the_old_behaviour_holds() -> void:
	# No stack_db: the deepest held duck wins, as before DuckStack.
	var s := DuckStack.new()
	s.configure({"dialogue_db": -5.0, "stinger_db": -10.0}, {})
	s.hold(&"dialogue")
	s.hold(&"stinger")
	assert_float(s.music_target_db()).is_equal(-10.0)
	assert_float(s.ambience_target_db()).is_equal(-3.0)


func test_the_shipped_levels_muffle_pause_and_panel_and_deepen_the_stinger() -> void:
	var audio: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(AUDIO_PATH)) as Dictionary)["audio"]
	var music: Dictionary = audio["duck"]
	var amb: Dictionary = audio["ambience"]["duck"]
	# The stinger ducks harder than the -10 dB it shipped with.
	assert_float(float(music["stinger_db"])).is_less(-10.0)
	# Pause and panel are strong ducks of both channels, pause the deeper.
	assert_float(float(music["pause_db"])).is_between(-20.0, -10.0)
	assert_float(float(music["panel_db"])).is_between(float(music["pause_db"]), -6.0)
	assert_float(float(amb["pause_db"])).is_between(-18.0, -8.0)
	assert_float(float(amb["panel_db"])).is_between(float(amb["pause_db"]), -4.0)
	# Smooth, not a switch.
	for key: String in ["pause_attack_s", "pause_release_s", "panel_attack_s", "panel_release_s"]:
		assert_float(float(music[key])).is_between(0.2, 1.5)
	# Everything stacked stays above the floor's silence and under 0.
	var s := DuckStack.new()
	s.configure(music, amb)
	for reason: StringName in [&"dialogue", &"panel", &"pause", &"stinger", &"cue"]:
		s.hold(reason)
	assert_float(s.music_target_db()).is_between(float(music["floor_db"]), float(music["stinger_db"]))
	assert_float(float(music["floor_db"])).is_greater(-40.0)
