class_name NavRepeat
extends RefCounted
## Menu navigation from a held direction (input-and-controls.md rule 5:
## "holding a direction repeats after 0.4 s every 0.1 s"). Pure timing, fed a
## direction each frame; [PadRouter] owns one for the d-pad and one for the
## left stick. Also turns a stick vector into one menu direction with a
## radial dead zone, so a diagonal never moves focus twice.
## [codeblock]
## var rep := NavRepeat.new(0.4, 0.1)
## var dir: Vector2i = NavRepeat.stick_direction(Vector2(0.1, 0.9), 0.25)  # (0, 1)
## if rep.step(dir, delta, true):
##     push_nav(dir)
## [/codeblock]

## Seconds a direction is held before it starts to repeat.
var delay_s: float = 0.4
## Seconds between repeats once repeating.
var rate_s: float = 0.1

var _dir: Vector2i = Vector2i.ZERO
var _held_s: float = 0.0
var _next_s: float = 0.0


func _init(p_delay_s: float = 0.4, p_rate_s: float = 0.1) -> void:
	delay_s = maxf(p_delay_s, 0.0)
	rate_s = maxf(p_rate_s, 0.016)


## The held direction now.
func direction() -> Vector2i:
	return _dir


## Advances by [param dt] with [param dir] held (Vector2i.ZERO when
## released). Returns true when a navigation step should fire this frame:
## on a fresh direction when [param fire_on_press] is true (the stick; the
## d-pad's own press already moved focus), then after [member delay_s], then
## every [member rate_s]. A new direction restarts the delay.
func step(dir: Vector2i, dt: float, fire_on_press: bool = true) -> bool:
	if dir != _dir:
		_dir = dir
		_held_s = 0.0
		_next_s = delay_s
		return dir != Vector2i.ZERO and fire_on_press
	if dir == Vector2i.ZERO:
		return false
	_held_s += dt
	if _held_s + 0.000001 < _next_s:
		return false
	_next_s += rate_s
	# A long frame never fires a burst: it skips the missed repeats.
	if _next_s < _held_s:
		_next_s = _held_s + rate_s
	return true


## Forgets the held direction (a menu opened or closed).
func reset() -> void:
	_dir = Vector2i.ZERO
	_held_s = 0.0
	_next_s = delay_s


## One menu direction for a stick at [param v] (x right, y down), or ZERO
## inside the radial [param dead_zone]. The longer axis wins; while
## [param current] is held it keeps winning until the other axis is longer by
## [param stickiness], so a stick rolled round a diagonal does not flicker.
static func stick_direction(v: Vector2, dead_zone: float, current: Vector2i = Vector2i.ZERO, stickiness: float = 0.15) -> Vector2i:
	if v.length() < dead_zone:
		return Vector2i.ZERO
	var ax: float = absf(v.x)
	var ay: float = absf(v.y)
	var horizontal: bool = ax >= ay
	if current.x != 0 and current.y == 0:
		horizontal = ax + stickiness >= ay
	elif current.y != 0 and current.x == 0:
		horizontal = ax > ay + stickiness
	if horizontal:
		return Vector2i(1 if v.x > 0.0 else -1, 0)
	return Vector2i(0, 1 if v.y > 0.0 else -1)


## The ui_* action for a direction, or &"" for ZERO.
static func action_for(dir: Vector2i) -> StringName:
	if dir == Vector2i.UP:
		return &"ui_up"
	if dir == Vector2i.DOWN:
		return &"ui_down"
	if dir == Vector2i.LEFT:
		return &"ui_left"
	if dir == Vector2i.RIGHT:
		return &"ui_right"
	return &""
