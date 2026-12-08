class_name TalkCamera
extends RefCounted
## While a conversation is open the tavern camera looks a few rows lower
## (screens round 7, critic round 6: the dialogue box cut the hearth fire
## to flame tips sitting on its top edge). The room rises by
## [constant DROP_PX] so the hearth's grate clears the box; the rows that
## leave the bottom of the room sit under the box and the letterbox bar,
## and the top letterbox bar covers the rows that come in at the top.
## [codeblock]
## camera.offset.y = TalkCamera.step(camera.offset.y, view.is_open(), delta)
## [/codeblock]

## Rows the camera looks lower while the dialogue box is open (at most
## the letterbox bar's height, so no edge of the room ever shows).
const DROP_PX: float = 16.0
## How fast it eases there and back, px per second (about the letterbox's
## own 0.25 s slide).
const SPEED_PX_S: float = 64.0


## The camera's vertical offset one frame on from [param current]: heading
## to [param drop] while [param talking], else to 0, at [param speed] px a
## second over [param delta] seconds. Whole pixels once it arrives, so the
## pixel art never rests on a half row.
static func step(current: float, talking: bool, delta: float, drop: float = DROP_PX, speed: float = SPEED_PX_S) -> float:
	var target: float = maxf(0.0, drop) if talking else 0.0
	var next: float = move_toward(current, target, maxf(0.0, speed) * maxf(0.0, delta))
	return roundf(next) if is_equal_approx(next, target) else next
