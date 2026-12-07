class_name CameraPush
extends RefCounted
## The zoom-and-lean of a camera push (the "push in" on a kill, a death or a
## boss): a weight that eases 0 to 1 over the way in, holds, and eases back
## to 0 over the way out. [RoomCamera] turns the weight into zoom and a lean
## towards the point of interest. Pure logic, advanced with real time.
##
## Usage:
## [codeblock]
## var push := CameraPush.new()
## push.start(1.08, 0.1, 0.2, 0.35)
## var k: float = push.advance(delta)   # 0..1
## camera.zoom = Vector2.ONE * push.zoom()
## [/codeblock]

enum Phase { IDLE, IN, HOLD, OUT }

var phase: Phase = Phase.IDLE
## Zoom reached at full weight.
var zoom_to: float = 1.0
var in_s: float = 0.0
## Seconds held at full weight; negative holds until [method release].
var hold_s: float = 0.0
var out_s: float = 0.0

var _t: float = 0.0
var _weight: float = 0.0
## Weight when the way out began (a push released early eases from there).
var _out_from: float = 1.0
## Weight when the way in began (a push started over another one).
var _in_from: float = 0.0


## Starts a push to [param p_zoom] : [param p_in_s] in, [param p_hold_s] held
## (negative: until [method release]), [param p_out_s] back out. A push
## started over a running one carries on from the current weight.
func start(p_zoom: float, p_in_s: float, p_hold_s: float, p_out_s: float) -> void:
	zoom_to = maxf(p_zoom, 0.01)
	in_s = maxf(p_in_s, 0.0)
	hold_s = p_hold_s
	out_s = maxf(p_out_s, 0.0)
	_in_from = _weight
	_t = 0.0
	phase = Phase.IN


## Begins the way out now, over [param p_out_s] seconds (negative keeps the
## length given to [method start]).
func release(p_out_s: float = -1.0) -> void:
	if phase == Phase.IDLE or phase == Phase.OUT:
		return
	if p_out_s >= 0.0:
		out_s = p_out_s
	_out_from = _weight
	_t = 0.0
	phase = Phase.OUT


## Drops the push at once.
func cancel() -> void:
	phase = Phase.IDLE
	_weight = 0.0
	_t = 0.0


## True while the camera is pushed at all.
func is_active() -> bool:
	return phase != Phase.IDLE


## Advances [param dt] real seconds and returns the weight, 0 to 1.
func advance(dt: float) -> float:
	var left: float = maxf(dt, 0.0)
	# One step may cross several phases (a long frame, or lengths of zero).
	for _i: int in 4:
		match phase:
			Phase.IDLE:
				_weight = 0.0
				return 0.0
			Phase.IN:
				_t += left
				if _t < in_s:
					_weight = lerpf(_in_from, 1.0, ease_out(_t / in_s))
					return _weight
				left = _t - in_s
				_weight = 1.0
				_t = 0.0
				phase = Phase.HOLD
			Phase.HOLD:
				if hold_s < 0.0:
					return _weight
				_t += left
				if _t < hold_s:
					return _weight
				left = _t - hold_s
				_out_from = _weight
				_t = 0.0
				phase = Phase.OUT
			Phase.OUT:
				_t += left
				if _t < out_s:
					_weight = _out_from * (1.0 - ease_in_out(_t / out_s))
					return _weight
				cancel()
				return 0.0
	return _weight


## The weight after the last [method advance].
func weight() -> float:
	return _weight


## The zoom for the current weight (1 at rest).
func zoom() -> float:
	return lerpf(1.0, zoom_to, _weight)


## Cubic ease out: fast start, soft landing.
static func ease_out(k: float) -> float:
	var u: float = 1.0 - clampf(k, 0.0, 1.0)
	return 1.0 - u * u * u


## Smoothstep: soft at both ends.
static func ease_in_out(k: float) -> float:
	var u: float = clampf(k, 0.0, 1.0)
	return u * u * (3.0 - 2.0 * u)
