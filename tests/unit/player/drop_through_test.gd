extends GdUnitTestSuite
## Drop-through (player-controller.md R6, acceptance 9 and 14): the pure
## DropThrough rules, then the PlayerMotor stepped at a fixed 60 Hz over a
## simulated one-way plank with a floor below it.
##
## There are no ladders in rooms or the tavern (ladders exist only as map art,
## src/run/map/), so there is no ladder case to give way to.

const DT: float = 1.0 / 60.0
## Simulated floor under the plank, px below the plank's top (rooms keep
## stacked surfaces at least 5 tiles apart, rooms-and-floors.md).
const FLOOR_BELOW_PX: float = 80.0
const ONEWAY: int = PhysicsLayers.WORLD_ONEWAY
const SOLID: int = PhysicsLayers.WORLD_SOLID

var motor: PlayerMotor
var f: PlayerInputFrame
## Feet height: 0 is the plank's top, positive is down.
var y: float
var floor_on: bool
## What the surface at height 0 is: true for a plank, false for solid stone.
var surface_is_plank: bool


func before_test() -> void:
	motor = PlayerMotor.new(CombatTestData.params(), AttackRunner.new())
	f = PlayerInputFrame.new()
	y = 0.0
	floor_on = true
	surface_is_plank = true
	_tick()


## One tick: motor step, then a minimal move_and_slide against the surface at
## height 0 (a plank lets the feet through while a drop runs) and the solid
## floor below it.
func _tick() -> int:
	var on_one_way: bool = floor_on and y == 0.0 and surface_is_plank
	var ev: int = motor.step(f, floor_on, on_one_way, DT)
	f.consume()
	var prev: float = y
	y += motor.move_velocity.y * DT
	var passes: bool = surface_is_plank and motor.drop_timer > 0.0
	if prev <= 0.0 and y >= 0.0 and not passes:
		y = 0.0
		motor.velocity.y = 0.0
		floor_on = true
	elif y >= FLOOR_BELOW_PX:
		y = FLOOR_BELOW_PX
		motor.velocity.y = 0.0
		floor_on = true
	else:
		floor_on = false
	return ev


func _ticks(n: int) -> int:
	var ev: int = 0
	for i: int in n:
		ev |= _tick()
	return ev


# ---------------------------------------------------------------- pure rules

func test_keys_and_dpad_down_always_count_even_while_running() -> void:
	assert_bool(DropThrough.is_down(true, 1.0, 0.0, 1.0)).is_true()
	assert_bool(DropThrough.is_down(true, 1.0, 1.0, 1.0)).is_true()
	assert_bool(DropThrough.is_down(true, 1.0, -1.0, 1.0)).is_true()


func test_stick_must_point_at_least_45_degrees_down() -> void:
	# Strengths past the 0.4 dead zone, rescaled as Input does: 30 degrees
	# below level is (0.87, 0.5) raw, (0.78, 0.17) rescaled.
	assert_bool(DropThrough.is_down(true, 0.17, 0.78, 1.0)).is_false()
	# 60 degrees below level: (0.5, 0.87) raw, (0.17, 0.78) rescaled.
	assert_bool(DropThrough.is_down(true, 0.78, 0.17, 1.0)).is_true()


func test_no_down_never_counts_and_a_scripted_down_counts_in_full() -> void:
	assert_bool(DropThrough.is_down(false, 1.0, 0.0, 1.0)).is_false()
	assert_bool(DropThrough.is_down(true, 0.0, 0.5, 1.0)).is_true()


func test_floor_is_one_way_only_when_every_contact_is_a_plank() -> void:
	assert_bool(DropThrough.floor_is_one_way(PackedInt32Array([ONEWAY]))).is_true()
	assert_bool(DropThrough.floor_is_one_way(PackedInt32Array([ONEWAY, ONEWAY]))).is_true()
	assert_bool(DropThrough.floor_is_one_way(PackedInt32Array([SOLID]))).is_false()
	assert_bool(DropThrough.floor_is_one_way(PackedInt32Array([ONEWAY, SOLID]))).is_false()
	assert_bool(DropThrough.floor_is_one_way(PackedInt32Array([ONEWAY | SOLID]))).is_false()
	assert_bool(DropThrough.floor_is_one_way(PackedInt32Array())).is_false()


func test_latch_holds_a_down_from_the_air_until_released() -> void:
	assert_bool(DropThrough.latch(false, true, false)).is_true()
	assert_bool(DropThrough.latch(true, true, true)).is_true()
	assert_bool(DropThrough.latch(true, false, true)).is_false()
	assert_bool(DropThrough.latch(false, true, true)).is_false()


func test_wants_drop_on_one_way_only() -> void:
	assert_bool(DropThrough.wants_drop(true, true, true, true, false, false, false)).is_true()
	# Solid floor, mid-air, a latched down, no down, a locked hero.
	assert_bool(DropThrough.wants_drop(true, false, true, true, false, false, false)).is_false()
	assert_bool(DropThrough.wants_drop(false, true, true, true, false, false, false)).is_false()
	assert_bool(DropThrough.wants_drop(true, true, true, true, true, false, false)).is_false()
	assert_bool(DropThrough.wants_drop(true, true, true, false, false, false, false)).is_false()
	assert_bool(DropThrough.wants_drop(true, true, false, true, false, false, false)).is_false()


func test_down_plus_jump_and_the_drop_action_ignore_the_latch() -> void:
	assert_bool(DropThrough.wants_drop(true, true, true, true, true, true, false)).is_true()
	assert_bool(DropThrough.wants_drop(true, true, true, false, false, false, true)).is_true()
	assert_bool(DropThrough.wants_drop(true, false, true, true, true, true, true)).is_false()


func test_jump_is_swallowed_only_while_falling_through_with_down_held() -> void:
	assert_bool(DropThrough.swallows_jump(0.1, true, false)).is_true()
	assert_bool(DropThrough.swallows_jump(0.1, false, false)).is_false()
	assert_bool(DropThrough.swallows_jump(0.0, true, false)).is_false()
	assert_bool(DropThrough.swallows_jump(0.1, true, true)).is_false()


# ---------------------------------------------------------------- motor

func test_down_alone_on_one_way_drops_to_the_floor_below() -> void:
	f.down = true
	var ev: int = _tick()
	assert_int(ev & PlayerMotor.EV_DROP_STARTED).is_not_zero()
	assert_int(ev & PlayerMotor.EV_JUMPED).is_zero()
	assert_float(motor.drop_timer).is_equal_approx(motor.params.drop_through_time, 0.0001)
	assert_int(motor.state).is_equal(PlayerMotor.State.FALL)
	for i: int in 90:
		f.down = true
		_tick()
		if floor_on:
			break
	assert_bool(floor_on).is_true()
	assert_float(y).is_equal(FLOOR_BELOW_PX)


func test_down_alone_on_solid_floor_does_nothing() -> void:
	surface_is_plank = false
	f.down = true
	var ev: int = _ticks(10)
	assert_int(ev & PlayerMotor.EV_DROP_STARTED).is_zero()
	assert_float(y).is_equal(0.0)
	assert_int(motor.state).is_equal(PlayerMotor.State.IDLE)


func test_down_plus_jump_on_solid_floor_jumps() -> void:
	surface_is_plank = false
	f.down = true
	f.jump_pressed = true
	var ev: int = _tick()
	assert_int(ev & PlayerMotor.EV_JUMPED).is_not_zero()
	assert_int(ev & PlayerMotor.EV_DROP_STARTED).is_zero()


func test_down_plus_jump_on_one_way_still_drops() -> void:
	f.down = true
	f.jump_pressed = true
	var ev: int = _tick()
	assert_int(ev & PlayerMotor.EV_DROP_STARTED).is_not_zero()
	assert_int(ev & PlayerMotor.EV_JUMPED).is_zero()
	assert_float(motor.jump_buffer).is_equal(0.0)


func test_down_in_mid_air_does_not_drop() -> void:
	f.jump_pressed = true
	f.jump_held = true
	_tick()
	f.down = true
	f.jump_held = true
	var ev: int = _ticks(5)
	assert_int(ev & PlayerMotor.EV_DROP_STARTED).is_zero()
	assert_float(motor.drop_timer).is_equal(0.0)


func test_drop_window_expires_after_drop_through_time() -> void:
	f.down = true
	_tick()
	var t: float = 0.0
	var ended_at: float = -1.0
	for i: int in 40:
		f.down = true
		var ev: int = _tick()
		t += DT
		if ev & PlayerMotor.EV_DROP_ENDED:
			ended_at = t
			break
	assert_float(ended_at).is_equal_approx(motor.params.drop_through_time, DT)
	assert_float(motor.drop_timer).is_equal(0.0)


func test_down_held_when_landing_on_a_plank_does_not_drop_until_pressed_again() -> void:
	f.jump_pressed = true
	f.jump_held = true
	_tick()
	var ev: int = 0
	for i: int in 60:
		f.down = true
		f.jump_held = true
		ev |= _tick()
	assert_bool(floor_on).is_true()
	assert_float(y).is_equal(0.0)
	assert_int(ev & PlayerMotor.EV_DROP_STARTED).is_zero()
	# Let go, press again: now it drops.
	f.down = false
	_tick()
	f.down = true
	assert_int(_tick() & PlayerMotor.EV_DROP_STARTED).is_not_zero()


func test_jump_pressed_while_falling_through_with_down_held_is_not_a_double_jump() -> void:
	f.down = true
	_tick()
	for i: int in 5:
		f.down = true
		_tick()
	f.down = true
	f.jump_pressed = true
	var ev: int = _tick()
	assert_int(ev & (PlayerMotor.EV_JUMPED | PlayerMotor.EV_DOUBLE_JUMPED)).is_zero()
	assert_int(motor.air_jumps_left).is_equal(motor.params.air_jumps)


func test_jump_after_letting_go_of_down_is_the_double_jump() -> void:
	f.down = true
	_tick()
	f.down = false
	_ticks(3)
	f.jump_pressed = true
	var ev: int = _tick()
	# The drop used up coyote time, as a jump does.
	assert_int(ev & PlayerMotor.EV_DOUBLE_JUMPED).is_not_zero()
	assert_int(ev & PlayerMotor.EV_JUMPED).is_zero()


func test_shallow_stick_while_running_on_a_plank_does_not_drop() -> void:
	f.move_x = 0.78
	f.down = true
	f.down_strength = 0.17
	var ev: int = _ticks(10)
	assert_int(ev & PlayerMotor.EV_DROP_STARTED).is_zero()
	assert_float(y).is_equal(0.0)


func test_drop_waits_out_attack_startup_then_fires_with_down_still_held() -> void:
	motor.runner.load_weapon(CombatTestData.shortsword())
	f.attack_pressed = true
	_tick()
	f.down = true
	assert_int(_tick() & PlayerMotor.EV_DROP_STARTED).is_zero()
	var ev: int = 0
	for i: int in 20:
		f.down = true
		ev = _tick()
		if ev & PlayerMotor.EV_DROP_STARTED:
			break
	assert_int(ev & PlayerMotor.EV_DROP_STARTED).is_not_zero()
	assert_int(motor.runner.phase).is_equal(AttackRunner.Phase.RECOVERY)


func test_hurt_stun_blocks_the_drop() -> void:
	motor.hurt(1)
	floor_on = true
	f.down = true
	assert_int(motor.step(f, true, true, DT) & PlayerMotor.EV_DROP_STARTED).is_zero()


func test_down_held_through_a_menu_must_be_pressed_again() -> void:
	f.down = true
	motor.clear_buffers()
	f.down = true
	assert_int(motor.step(f, true, true, DT) & PlayerMotor.EV_DROP_STARTED).is_zero()
	f.down = false
	motor.step(f, true, true, DT)
	f.down = true
	assert_int(motor.step(f, true, true, DT) & PlayerMotor.EV_DROP_STARTED).is_not_zero()


func test_roll_on_a_plank_with_down_held_drops_when_the_roll_ends() -> void:
	f.dash_pressed = true
	f.down = true
	var ev: int = _tick()
	assert_int(ev & PlayerMotor.EV_ROLLED).is_not_zero()
	assert_int(ev & PlayerMotor.EV_DROP_STARTED).is_zero()
	ev = 0
	for i: int in 30:
		f.down = true
		ev |= _tick()
	assert_int(ev & PlayerMotor.EV_DROP_STARTED).is_not_zero()
