class_name ChargeAction
extends EnemyAction
## Body attacks (charge) and the full-arena dash slash (line_dash): the tell
## lays Ember red chevrons along the floor ahead (charge) or flashes a line
## across the arena (line_dash); live, the body runs at [code]speed[/code]
## with its hitbox on until the active time ends or it meets a wall, which
## stuns it for [code]wall_stun_s[/code] when authored (Barrel Brute 1.2 s).

var _dir: float = 1.0
var _line_y: float = 0.0
var _stopped: bool = false
## Art round 6: how far above the floor line the charge chevrons reach, px
## (shin height; their tips rest on the floor).
const CHEVRON_TOP_PX: float = 12.0


func _on_tell() -> void:
	_dir = float(body.facing)
	# Art round 6 ([lane:combat]): the chevrons are a ground mark (art bible
	# 4.3): they sit on the floor under the charger, at shin height, even
	# when the tell starts with the body off the ground.
	global_position = Vector2(body.global_position.x, ShotAction.floor_under(body, body.global_position.x) if attack.kind == &"charge" else body.global_position.y)
	_line_y = -attack.pv("box", Vector2(64, 64)).y * 0.5


func _on_release() -> void:
	if not _body_ok():
		return
	var info: HitInfo = body.make_hit(attack.damage, Vector2(_dir * attack.pf("knock_x", 360.0), -220.0), [&"body_attack"])
	var box: Vector2 = attack.pv("box", Vector2(64, 64))
	body.swing(box, Vector2(box.x * 0.25, -box.y * 0.5), info, attack.active_s)
	if attack.params.has("shake"):
		body.shake(attack.pf("shake") * 0.5, 0.2)


func steer_body(_delta: float) -> void:
	if released and not finished and not _stopped and _body_ok():
		body.velocity.x = _dir * attack.pf("speed", 440.0) * body.brain.speed_mult


func body_moved(_delta: float) -> void:
	if not released or finished or _stopped or not _body_ok():
		return
	var x: float = body.global_position.x
	var at_edge: bool = (x <= ctx.arena.position.x + 8.0 and _dir < 0.0) or (x >= ctx.arena.end.x - 8.0 and _dir > 0.0)
	if body.is_on_wall() or at_edge:
		_stopped = true
		body.velocity.x = -_dir * 120.0
		body.stop_swing()
		var stun: float = attack.pf("wall_stun_s", 0.0)
		body.shake(attack.pf("shake", 4.0), 0.3)
		body.spawn_world(EnemyFx.spark(body.global_position + Vector2(_dir * body.def.body_size.x * 0.5, -body.def.body_size.y * 0.5), P.CANDLE, 10.0))
		if stun > 0.0:
			body.brain.stun_after_attack(stun)
			done()
		else:
			body.velocity.x = 0.0


func _on_finish() -> void:
	if body != null and is_instance_valid(body):
		body.stop_swing()


func _on_cancel() -> void:
	_on_finish()


## Art round 6: spacing of the ticks on a line dash's bar, px.
const LINE_TICK_PX: float = 16.0


## Art round 6: the x of each tick on a line dash bar from [param x0] to
## [param x1]: whole pixels, [constant LINE_TICK_PX] apart, clear of both ends.
static func line_ticks(x0: float, x1: float) -> Array[float]:
	var out: Array[float] = []
	var x: float = roundf(x0 + LINE_TICK_PX * 0.5)
	while x < x1 - 2.0:
		out.append(x)
		x += LINE_TICK_PX
	return out


func _draw() -> void:
	if released:
		return
	if material == null:
		material = TellMarks.unshaded_material()  # [lane:combat] art round 6: marks sample their palette colour
	var k: float = tell_k()
	if attack.kind == &"line_dash":
		# Art round 6 ([lane:combat]): a ground-style hazard bar (art bible
		# 4.3): steady Ember red F3 on an Ink edge, drawn unshaded so it
		# samples F3, with an upright tick every LINE_TICK_PX that grows in
		# the last part of the tell (imminence by shape, not colour).
		var a: Rect2 = ctx.arena
		var y: float = roundf(_line_y)
		var x0: float = roundf(a.position.x - global_position.x)
		var x1: float = roundf(a.end.x - global_position.x)
		var bar_h: float = 2.0 if k < 0.7 else 3.0
		var tick_h: float = 4.0 if k < 0.7 else 6.0
		draw_rect(Rect2(x0, y - 1.0, x1 - x0, bar_h + 2.0), P.INK)
		for x: float in line_ticks(x0, x1):
			draw_rect(Rect2(x - 1.0, y - tick_h - 1.0, 3.0, tick_h + 1.0), P.INK)
		draw_rect(Rect2(x0, y, x1 - x0, bar_h), P.TELL)
		for x: float in line_ticks(x0, x1):
			draw_rect(Rect2(x, y - tick_h, 1.0, tick_h), P.TELL)
		return
	# Art round 7 ([lane:combat]): the chevrons are a ground mark like the
	# moth ring and the sweep bar: whole pixels, full strength, unshaded
	# Ember red F3 on a 1 px Ink edge, pulsing to Flame F4 on the rim's
	# imminent light beat. They march the way the charge runs (still under
	# Reduce motion).
	var tel: Telegraph = body.telegraph if body != null and is_instance_valid(body) else null
	var still: bool = tel != null and tel.style != null and tel.style.reduce_motion
	var march: float = 0.0 if still else floorf(fmod(t * 120.0, float(CHEVRON_STEP_PX)))
	var c: Color = chevron_colour(tel.tell_colour() if tel != null and tel.is_active() else P.TELL)
	var thick: int = 2 if k < 0.65 else 3
	var pix: Array[Vector2i] = chevron_pixels(thick)
	for i: int in CHEVRON_COUNT:
		var x0: float = roundf(_dir * (24.0 + float(i) * float(CHEVRON_STEP_PX) + march))
		for q: Vector2i in pix:
			draw_rect(Rect2(x0 + float(q.x) * _dir - 1.0, float(q.y) - 1.0, 3.0, 3.0), P.INK)
		for q: Vector2i in pix:
			draw_rect(Rect2(x0 + float(q.x) * _dir, float(q.y), 1.0, 1.0), c)


## Art round 7: chevrons in a charge trail, and the px between them.
const CHEVRON_COUNT: int = 5
const CHEVRON_STEP_PX: int = 22


## Art round 7: the colour a chevron is drawn in from the tell colour
## [param tell]: Flame F4 on the imminent light beat, else Ember red F3
## (never faded, never another colour).
static func chevron_colour(tell: Color) -> Color:
	return P.FLAME if tell.is_equal_approx(P.FLAME) else P.TELL


## Art round 7: the lit pixels of one chevron pointing right (x grows the
## way the charge runs), [param thick] px thick, tips at y 0 (the floor)
## and -CHEVRON_TOP_PX, nose at half height, 8 px ahead.
static func chevron_pixels(thick: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var h: int = int(CHEVRON_TOP_PX)
	var half: int = h / 2
	for y: int in range(-h, 1):
		var d: int = absi(y + half)
		var x: int = int(roundf(8.0 * float(half - d) / float(half)))
		for w: int in maxi(thick, 1):
			var p := Vector2i(x - w, y - 1)
			if not out.has(p):
				out.append(p)
	return out
