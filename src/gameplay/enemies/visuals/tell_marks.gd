class_name TellMarks
extends RefCounted
## World marks of a ranged or flying tell (scorecard lane room-readability):
## the archer's aim line with a reticle closing on its mark, and the drop
## marker under a Tallow Moth (or any non-boss lob): a dotted fall line from
## the thrower down to a ground ring where the wax will land. Both draw for
## the whole telegraph in the tell's threat colour on an Ink under-stroke,
## so they read on any wall, and the drop ring follows the target until the
## release fixes the landing point (the lob lands where the target stood).
## Static drawing on the caller's canvas item, plus the pure maths the tests
## check.

const P = preload("res://src/gameplay/enemies/visuals/enemy_palette.gd")


## Dash segments along a line of [param length] px: [code][from, to][/code]
## distances, [param dash] px on and [param dash] px off, shifted forward by
## [param offset] px (a marching line), clipped to 0 .. length.
static func dash_segments(length: float, dash: float, offset: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var d: float = maxf(dash, 1.0)
	if length <= 0.0:
		return out
	var period: float = d * 2.0
	var start: float = fposmod(offset, period) - period
	while start < length:
		var a: float = maxf(start, 0.0)
		var b: float = minf(start + d, length)
		if b > a:
			out.append(Vector2(a, b))
		start += period
	return out


## Radius of a closing reticle at tell progress [param k] (0 to 1): from
## twice [param base] down to [param base].
static func reticle_radius(k: float, base: float) -> float:
	return base * (2.0 - clampf(k, 0.0, 1.0))


## Draws an aim line on [param ci] from local [param from] in direction
## [param dir] for [param length] px with marching dashes, and a reticle at
## local [param mark] closing over tell progress [param k].
static func draw_aim(ci: CanvasItem, from: Vector2, dir: Vector2, length: float, mark: Vector2, k: float, col: Color, style: TellStyle, time_s: float) -> void:
	var w: float = style.aim_line_px
	var to: Vector2 = from + dir * length
	ci.draw_line(from, to, Color(P.INK, 0.55 + 0.35 * k), w + 2.0)
	var march: float = 0.0 if style.reduce_motion else time_s * style.aim_dash_speed
	for seg: Vector2 in dash_segments(length, style.aim_dash_px, march):
		ci.draw_line(from + dir * seg.x, from + dir * seg.y, Color(col, 0.55 + 0.45 * k), w)
	draw_reticle(ci, mark, reticle_radius(k, style.reticle_px), col)
	ci.draw_circle(from, 2.0 + 2.0 * k, P.INK)
	ci.draw_circle(from, 1.0 + 2.0 * k, col)


## A reticle of radius [param r] at local [param c]: Ink backed ring and
## four ticks pointing in.
static func draw_reticle(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	ci.draw_arc(c, r, 0.0, TAU, 24, P.INK, 3.0)
	ci.draw_arc(c, r, 0.0, TAU, 24, col, 1.0)
	for d: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		ci.draw_line(c + d * (r + 4.0), c + d * (r - 3.0), P.INK, 3.0)
		ci.draw_line(c + d * (r + 3.0), c + d * (r - 2.0), col, 1.0)


## A drop marker on [param ci]: a dotted fall line from local [param from]
## to the ground point [param ground], and a ground ring of [param radius]
## whose inner ring closes over tell progress [param k].
static func draw_drop(ci: CanvasItem, from: Vector2, ground: Vector2, radius: float, k: float, col: Color, style: TellStyle) -> void:
	var span: Vector2 = ground - from
	var length: float = span.length()
	if length > 1.0:
		var dir: Vector2 = span / length
		for seg: Vector2 in dash_segments(length, 3.0, 0.0):
			ci.draw_line(from + dir * seg.x, from + dir * seg.y, P.INK, 3.0)
		for seg: Vector2 in dash_segments(length, 3.0, 0.0):
			ci.draw_line(from + dir * seg.x, from + dir * seg.y, Color(col, 0.5 + 0.4 * k), 1.0)
	var flat := Vector2(1.0, 0.3)
	_ellipse(ci, ground, radius, flat, P.INK, style.drop_ring_px + 2.0)
	_ellipse(ci, ground, radius, flat, col, style.drop_ring_px)
	_ellipse(ci, ground, radius * (1.0 - clampf(k, 0.0, 1.0)) + 2.0, flat, Color(P.CANDLE, 0.8), 1.0)
	for i: int in 2:
		var tip: Vector2 = ground + Vector2(0, -14.0 - 7.0 * i)
		ci.draw_colored_polygon(PackedVector2Array([tip + Vector2(-6, -5), tip + Vector2(6, -5), tip + Vector2(0, 1)]), P.INK)
		ci.draw_colored_polygon(PackedVector2Array([tip + Vector2(-4, -4), tip + Vector2(4, -4), tip + Vector2(0, -1)]), col)


static func _ellipse(ci: CanvasItem, c: Vector2, r: float, flat: Vector2, col: Color, width: float) -> void:
	var pts := PackedVector2Array()
	for i: int in 25:
		var a: float = TAU * float(i) / 24.0
		pts.append(c + Vector2(cos(a) * flat.x, sin(a) * flat.y) * r)
	ci.draw_polyline(pts, col, width)
