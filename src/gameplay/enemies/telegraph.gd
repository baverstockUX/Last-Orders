class_name Telegraph
extends Node2D
## The on-body half of every tell (enemies.md Core Rule 3, art bible 4.3):
## after the body's 2-frame Candle flash, an Ember red glint with a "!" shape
## pulses at the weapon, a ring closes in over the tell's length so the
## timing reads, save attacks add a ring in the save stat's colour, and an
## attacker outside the camera gets an edge arrow for the tell's duration.
## Ground markers belong to the attack's [EnemyAction].
##
## Scorecard readability: with a [member style] (non-boss bodies), the tell
## also drives a [TellRim] on the [member visual] for the whole telegraph,
## and the "!" becomes the threat type's shape in its colour ("!" melee,
## reticle ranged, down chevrons area; [TellStyle]). The rim follows the
## real tell: it starts on [method begin] and stops on [method end].
## [member show_edge_arrow] false leaves the edge arrow to the room overlay.

const P = preload("res://src/gameplay/enemies/visuals/enemy_palette.gd")

## Glint position relative to the feet, facing right.
var glint: Vector2 = Vector2(0, -48)
## Facing of the owner (1 or -1).
var facing: int = 1
## Screen margin for the edge arrow.
var edge_margin: float = 12.0
var _active: bool = false
var _t: float = 0.0
var _len: float = 0.4
var _save_color: Color = Color.TRANSPARENT
## The readability style (null: the tell draws as before the pass).
var style: TellStyle = null
## The body's look, which wears the tell rim (may be null).
var visual: EnemyVisual = null
## False: no edge arrow from here (the room overlay draws one with tell state).
var show_edge_arrow: bool = true
## The rim state machine, made with the style.
var rim: TellRim = null
## Threat type of the current or last tell ([TellStyle]).
var threat: StringName = TellStyle.MELEE


## Starts a tell of [param seconds]; [param save_stat] tints the save ring.
## [param kind] is the attack kind, which picks the threat type.
func begin(seconds: float, save_stat: StringName = &"", kind: StringName = &"melee") -> void:
	_active = true
	_t = 0.0
	_len = maxf(0.05, seconds)
	_save_color = P.stat_color(save_stat) if save_stat != &"" else Color.TRANSPARENT
	threat = TellStyle.threat_type(kind)
	if styled():
		if rim == null:
			rim = TellRim.new(style)
		rim.begin(seconds, threat)
		_push_rim()
	queue_redraw()


## True when the readability style is on for this body.
func styled() -> bool:
	return style != null and style.enabled


## The colour this tell reads in: the threat colour (Candle on the bright
## beat of the imminent pulse), or Ember red when unstyled.
func tell_colour() -> Color:
	if not styled():
		return P.TELL
	return rim.colour() if rim != null and rim.is_active() else style.colour(threat)


## True in the last, imminent part of a styled tell.
func imminent() -> bool:
	return rim != null and rim.phase == TellRim.Phase.IMMINENT


## Ends the tell (released or cancelled).
func end() -> void:
	_active = false
	if rim != null:
		rim.end()
		_push_rim()
	queue_redraw()


## True during a tell.
func is_active() -> bool:
	return _active


## Advances by [param delta] world seconds.
func tick(delta: float) -> void:
	if _active:
		_t += delta
		if rim != null and rim.is_active():
			rim.tick(delta)
			_push_rim()
		queue_redraw()


func _push_rim() -> void:
	if visual != null and is_instance_valid(visual):
		visual.set_tell_rim(rim.colour(), rim.width_px())


func _draw() -> void:
	if not _active:
		return
	var k: float = clampf(_t / _len, 0.0, 1.0)
	var g := Vector2(glint.x * float(facing), glint.y)
	var pulse: float = 0.5 + 0.5 * sin(_t * 30.0)
	var size: float = 4.0 + 3.0 * pulse
	var tc: Color = tell_colour()
	_star(g, size + 1.0, P.INK)
	_star(g, size, tc)
	draw_rect(Rect2(g - Vector2(1, 1), Vector2(2, 2)), P.CANDLE)
	var ring_r: float = lerpf(18.0, 6.0, k)
	if styled():
		draw_arc(g, ring_r, 0.0, TAU, 20, P.INK, 3.0)
	draw_arc(g, ring_r, 0.0, TAU, 20, Color(tc, 0.85 if not styled() else 1.0), 1.0)
	if _save_color.a > 0.0:
		draw_arc(g, ring_r + 4.0, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - k), 24, _save_color, 2.0)
	var bang := g + Vector2(0, -16)
	if styled():
		draw_glyph(self, threat, bang, tell_colour(), 1.0)
	else:
		draw_rect(Rect2(bang + Vector2(-2, -9), Vector2(4, 8)), P.INK)
		draw_rect(Rect2(bang + Vector2(-1, -8), Vector2(2, 6)), P.TELL)
		draw_rect(Rect2(bang + Vector2(-2, 0), Vector2(4, 3)), P.INK)
		draw_rect(Rect2(bang + Vector2(-1, 1), Vector2(2, 1)), P.TELL)
	if show_edge_arrow:
		_edge_arrow()


## Draws the threat type's shape (colour-blind safe backup of the rim
## colour) on [param ci] centred above [param at], Ink backed, at
## [param size] times its art size: "!" melee, a reticle ranged, two down
## chevrons area. Shared with the room overlay's edge arrows.
static func draw_glyph(ci: CanvasItem, kind: StringName, at: Vector2, col: Color, size: float) -> void:
	var s: float = maxf(size, 0.5)
	match kind:
		TellStyle.RANGED:
			var c: Vector2 = at + Vector2(0, -4) * s
			ci.draw_arc(c, 5.0 * s, 0.0, TAU, 16, P.INK, 3.0 * s)
			ci.draw_arc(c, 5.0 * s, 0.0, TAU, 16, col, 1.0 * s)
			for d: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
				ci.draw_line(c + d * 3.0 * s, c + d * 9.0 * s, P.INK, 3.0 * s)
			for d: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
				ci.draw_line(c + d * 3.5 * s, c + d * 8.5 * s, col, 1.0 * s)
			ci.draw_rect(Rect2(c - Vector2(1, 1) * s, Vector2(2, 2) * s), col)
		TellStyle.AREA:
			for i: int in 2:
				var tip: Vector2 = at + Vector2(0, (-5.0 + 6.0 * i)) * s
				var outer := PackedVector2Array([tip + Vector2(-7, -5) * s, tip + Vector2(7, -5) * s, tip + Vector2(0, 2) * s])
				ci.draw_colored_polygon(outer, P.INK)
				var inner := PackedVector2Array([tip + Vector2(-5, -4) * s, tip + Vector2(5, -4) * s, tip + Vector2(0, 0) * s])
				ci.draw_colored_polygon(inner, col)
		_:
			ci.draw_rect(Rect2(at + Vector2(-2, -9) * s, Vector2(4, 8) * s), P.INK)
			ci.draw_rect(Rect2(at + Vector2(-1, -8) * s, Vector2(2, 6) * s), col)
			ci.draw_rect(Rect2(at + Vector2(-2, 0) * s, Vector2(4, 3) * s), P.INK)
			ci.draw_rect(Rect2(at + Vector2(-1, 1) * s, Vector2(2, 1) * s), col)


func _star(c: Vector2, s: float, col: Color) -> void:
	var w: float = s * 0.35
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -s), c + Vector2(w, -w), c + Vector2(s, 0), c + Vector2(w, w),
		c + Vector2(0, s), c + Vector2(-w, w), c + Vector2(-s, 0), c + Vector2(-w, -w)]), col)


func _edge_arrow() -> void:
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var xf: Transform2D = get_global_transform_with_canvas()
	var screen: Vector2 = xf.origin + Vector2(0, glint.y)
	var rect := Rect2(Vector2.ZERO, vp.get_visible_rect().size)
	if rect.has_point(screen):
		return
	var m: float = edge_margin
	var at := Vector2(clampf(screen.x, m, rect.size.x - m), clampf(screen.y, m, rect.size.y - m))
	var dir: Vector2 = (screen - at).normalized()
	draw_set_transform_matrix(xf.affine_inverse())
	var side := Vector2(-dir.y, dir.x)
	var tip: Vector2 = at + dir * 6.0
	var pts := PackedVector2Array([tip, at - dir * 4.0 + side * 6.0, at - dir * 4.0 - side * 6.0])
	draw_colored_polygon(pts, P.INK)
	var inner := PackedVector2Array([at + dir * 4.0, at - dir * 2.0 + side * 4.0, at - dir * 2.0 - side * 4.0])
	draw_colored_polygon(inner, P.TELL if fmod(_t, 0.2) < 0.12 else P.CANDLE)
	draw_set_transform_matrix(Transform2D.IDENTITY)
