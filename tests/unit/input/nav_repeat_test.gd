extends GdUnitTestSuite
## NavRepeat: the radial stick dead zone and the held-direction repeat
## timing for menus (input-and-controls.md rule 5: 0.4 s delay, 0.1 s rate).

const DT: float = 1.0 / 60.0
const DEAD_ZONE: float = 0.25


## Steps [param rep] with [param dir] held for [param seconds]; returns the
## number of navigation steps fired.
func _hold(rep: NavRepeat, dir: Vector2i, seconds: float, fire_on_press: bool = true) -> int:
	var fired: int = 0
	var frames: int = roundi(seconds / DT)
	for i: int in frames:
		if rep.step(dir, DT, fire_on_press):
			fired += 1
	return fired


func test_inside_the_radial_dead_zone_is_no_direction() -> void:
	assert_that(NavRepeat.stick_direction(Vector2(0.2, 0.0), DEAD_ZONE)).is_equal(Vector2i.ZERO)
	# 0.17 on both axes is 0.24 long: still inside, though each axis alone is
	# past what a square dead zone of 0.15 would allow.
	assert_that(NavRepeat.stick_direction(Vector2(0.17, 0.17), DEAD_ZONE)).is_equal(Vector2i.ZERO)


func test_just_past_the_dead_zone_picks_the_longer_axis() -> void:
	assert_that(NavRepeat.stick_direction(Vector2(0.0, 0.26), DEAD_ZONE)).is_equal(Vector2i.DOWN)
	assert_that(NavRepeat.stick_direction(Vector2(-0.3, 0.1), DEAD_ZONE)).is_equal(Vector2i.LEFT)
	assert_that(NavRepeat.stick_direction(Vector2(0.2, -0.9), DEAD_ZONE)).is_equal(Vector2i.UP)


func test_a_diagonal_keeps_the_held_direction_until_clearly_past() -> void:
	# Rolling from down towards right: still down at 45 degrees...
	assert_that(NavRepeat.stick_direction(Vector2(0.6, 0.6), DEAD_ZONE, Vector2i.DOWN)).is_equal(Vector2i.DOWN)
	# ...and right once x leads by more than the stickiness.
	assert_that(NavRepeat.stick_direction(Vector2(0.8, 0.5), DEAD_ZONE, Vector2i.DOWN)).is_equal(Vector2i.RIGHT)


func test_stick_fires_once_on_press_then_waits_for_the_delay() -> void:
	var rep := NavRepeat.new(0.4, 0.1)
	assert_bool(rep.step(Vector2i.DOWN, DT, true)).is_true()
	# Nothing more until 0.4 s have passed.
	assert_int(_hold(rep, Vector2i.DOWN, 0.38)).is_equal(0)


func test_held_direction_repeats_every_rate_after_the_delay() -> void:
	var rep := NavRepeat.new(0.4, 0.1)
	rep.step(Vector2i.DOWN, DT, true)
	# 1.0 s held in all: repeats at 0.4, 0.5, 0.6, 0.7, 0.8, 0.9 and 1.0 s.
	var fired: int = _hold(rep, Vector2i.DOWN, 1.0 - DT)
	assert_int(fired).is_between(6, 7)


func test_dpad_does_not_fire_on_press() -> void:
	var rep := NavRepeat.new(0.4, 0.1)
	assert_bool(rep.step(Vector2i.RIGHT, DT, false)).is_false()
	assert_int(_hold(rep, Vector2i.RIGHT, 0.3, false)).is_equal(0)
	assert_int(_hold(rep, Vector2i.RIGHT, 0.2, false)).is_greater_equal(1)


func test_changing_direction_restarts_the_delay() -> void:
	var rep := NavRepeat.new(0.4, 0.1)
	rep.step(Vector2i.DOWN, DT, true)
	_hold(rep, Vector2i.DOWN, 0.6)
	assert_bool(rep.step(Vector2i.UP, DT, true)).is_true()
	assert_int(_hold(rep, Vector2i.UP, 0.3)).is_equal(0)


func test_release_stops_and_a_long_frame_never_bursts() -> void:
	var rep := NavRepeat.new(0.4, 0.1)
	rep.step(Vector2i.LEFT, DT, true)
	assert_bool(rep.step(Vector2i.ZERO, DT, true)).is_false()
	assert_that(rep.direction()).is_equal(Vector2i.ZERO)
	rep.step(Vector2i.LEFT, DT, true)
	# One 2 s hitch fires one step, not twenty.
	assert_bool(rep.step(Vector2i.LEFT, 2.0, true)).is_true()
	assert_bool(rep.step(Vector2i.LEFT, DT, true)).is_false()


func test_directions_map_to_ui_actions() -> void:
	assert_str(String(NavRepeat.action_for(Vector2i.UP))).is_equal("ui_up")
	assert_str(String(NavRepeat.action_for(Vector2i.RIGHT))).is_equal("ui_right")
	assert_str(String(NavRepeat.action_for(Vector2i.ZERO))).is_empty()
