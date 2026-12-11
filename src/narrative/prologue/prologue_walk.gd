class_name PrologueWalk
extends RefCounted
## The walked scenes' rules (design/gdd/opening-story.md rule 5 and Scene
## 3): the traveller walks forward with the walk input, back but never past
## the start, and stops on release. Captions fire once at distances. After
## [member auto_after_s] with no input the walk goes by itself, so the
## prologue cannot stall. On the road the rain starts in a single step at
## [member rain_x] and the far light rises from [member light_x]. Pure:
## the view feeds it input and draws what it says.
##
## Usage:
## [codeblock]
## var w := PrologueWalk.new(1500.0, 64.0, 6.0, [0.0, 280.0], 1150.0, 1260.0)
## for idx: int in w.step(delta, axis):
##     show_caption(idx)
## [/codeblock]

## Road length in px: reaching it ends the walk.
var length: float = 1000.0
## Walk speed, px per second.
var speed: float = 64.0
## Seconds with no input before the walk goes by itself (0: never).
var auto_after_s: float = 6.0
## Distances of the caption triggers, in caption order.
var triggers: Array[float] = []
## Distance where the rain starts (INF: never).
var rain_x: float = INF
## Distance where the far light starts to rise (INF: never).
var light_x: float = INF
## Distance walked from the start.
var x: float = 0.0
## True once the rain has started; it never stops again.
var raining: bool = false
## True while the walk goes by itself.
var auto: bool = false
## Seconds since the last input.
var idle_s: float = 0.0
## Facing: +1 forward, -1 back.
var facing: int = 1
## Speed this step (px per second, signed).
var velocity: float = 0.0
var _fired: Dictionary = {}


func _init(p_length: float, p_speed: float, p_auto_after_s: float, p_triggers: Array = [], p_rain_x: float = INF, p_light_x: float = INF) -> void:
	length = maxf(1.0, p_length)
	speed = maxf(1.0, p_speed)
	auto_after_s = p_auto_after_s
	for t: Variant in p_triggers:
		triggers.append(float(t))
	rain_x = p_rain_x
	light_x = p_light_x


## True when the end has been reached.
func done() -> bool:
	return x >= length


## How far the far light has risen, 0 to 1, over the stretch from
## [member light_x] to the end.
func light() -> float:
	if light_x == INF or x <= light_x:
		return 0.0
	return clampf((x - light_x) / maxf(1.0, length - light_x), 0.0, 1.0)


## Advances by [param delta] seconds with walk input [param axis] (-1 to 1;
## 0 none). Returns the indices of the captions whose distance was reached
## this step, in order.
func step(delta: float, axis: float) -> Array[int]:
	if absf(axis) > 0.1:
		idle_s = 0.0
		auto = false
	else:
		idle_s += delta
		if auto_after_s > 0.0 and idle_s >= auto_after_s:
			auto = true
	var a: float = clampf(axis, -1.0, 1.0)
	if auto and absf(axis) <= 0.1:
		a = 1.0
	velocity = a * speed
	if absf(a) > 0.1:
		facing = 1 if a > 0.0 else -1
	x = clampf(x + velocity * delta, 0.0, length)
	if x <= 0.0 and velocity < 0.0:
		velocity = 0.0
	if not raining and x >= rain_x:
		raining = true
	var out: Array[int] = []
	for i: int in triggers.size():
		if not _fired.has(i) and x >= triggers[i]:
			_fired[i] = true
			out.append(i)
	return out
