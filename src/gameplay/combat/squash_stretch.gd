class_name SquashStretch
extends RefCounted
## Squash and stretch for a drawn figure: a visual-only scale that is kicked
## to a shape (wide and short, or thin and tall), held for a moment, then
## eased back to rest. The view applies [method value] to its sprite or
## puppet about the feet; the collision body never changes. Pure logic,
## advanced with world time so it freezes with a hit-stop.
##
## With [member enabled] false (Reduce motion) every kick is ignored and the
## scale stays at rest.
##
## Usage:
## [codeblock]
## var squash := SquashStretch.new()
## squash.kick(Vector2(1.25, 0.78), 0.03, 0.12)   # a hard landing
## sprite.scale = SquashStretch.snapped_scale(squash.advance(dt), Vector2(24, 48))
## [/codeblock]

## False ignores kicks and rests the scale (Reduce motion).
var enabled: bool = true:
	set(value):
		enabled = value
		if not value:
			reset()

var _shape: Vector2 = Vector2.ONE
var _hold_s: float = 0.0
var _return_s: float = 0.0
var _t: float = 0.0
var _active: bool = false
var _value: Vector2 = Vector2.ONE


## Sets the scale to [param shape] now, holds it [param hold_s] seconds and
## eases back to rest over [param return_s]. A new kick replaces a running one.
func kick(shape: Vector2, hold_s: float, return_s: float) -> void:
	if not enabled:
		return
	_shape = Vector2(maxf(shape.x, 0.1), maxf(shape.y, 0.1))
	_hold_s = maxf(hold_s, 0.0)
	_return_s = maxf(return_s, 0.0)
	_t = 0.0
	_active = true
	_value = _shape


## Advances [param dt] seconds and returns the scale (1, 1 at rest).
func advance(dt: float) -> Vector2:
	if not _active:
		return _value
	_t += maxf(dt, 0.0)
	_value = shape_at(_shape, _hold_s, _return_s, _t)
	if _t >= _hold_s + _return_s:
		_active = false
		_value = Vector2.ONE
	return _value


## The scale after the last [method advance] or [method kick].
func value() -> Vector2:
	return _value


## True while away from rest.
func is_active() -> bool:
	return _active


## Back to rest at once.
func reset() -> void:
	_active = false
	_value = Vector2.ONE


## The scale [param t] seconds after a kick to [param shape]: the shape for
## [param hold_s], then a cubic ease out to rest over [param return_s].
static func shape_at(shape: Vector2, hold_s: float, return_s: float, t: float) -> Vector2:
	if t <= hold_s:
		return shape
	if return_s <= 0.0 or t >= hold_s + return_s:
		return Vector2.ONE
	var u: float = 1.0 - (t - hold_s) / return_s
	return Vector2.ONE.lerp(shape, u * u * u)


## The landing shape for a fall at [param fall_speed] px/s: [param light] at
## or below [param speed_min], [param heavy] at or above [param speed_max],
## a straight blend between.
static func landing(fall_speed: float, light: Vector2, heavy: Vector2, speed_min: float, speed_max: float) -> Vector2:
	var k: float = clampf((fall_speed - speed_min) / maxf(speed_max - speed_min, 1.0), 0.0, 1.0)
	return light.lerp(heavy, k)


## [param shape] pulled towards rest by [param factor] (0 rest, 1 as given):
## big bodies squash less.
static func softened(shape: Vector2, factor: float) -> Vector2:
	return Vector2.ONE.lerp(shape, clampf(factor, 0.0, 1.0))


## [param scale] moved to the nearest scale that keeps a figure of
## [param size_px] on whole pixels (a 48 px hero squashes to 37 px, not 37.4).
static func snapped_scale(scale: Vector2, size_px: Vector2) -> Vector2:
	var w: float = maxf(size_px.x, 1.0)
	var h: float = maxf(size_px.y, 1.0)
	return Vector2(maxf(roundf(w * scale.x), 1.0) / w, maxf(roundf(h * scale.y), 1.0) / h)


## A two-number list from config as a scale, or [param fallback].
static func pair(v: Variant, fallback: Vector2) -> Vector2:
	if v is Array and (v as Array).size() >= 2:
		return Vector2(float(v[0]), float(v[1]))
	return fallback
