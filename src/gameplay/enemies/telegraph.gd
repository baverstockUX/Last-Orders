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
## Art round 4: the lowest y the class glyph's bottom may sit at (above the
## health bar; the body sets it), so a glint at the bow never puts the
## glyph under the bar.
var glyph_floor_y: float = 1.0e9
## Art round 5 ([lane:combat]): the least gap, px, between the class
## glyph's bottom and the top of the enemy's drawn art (a hovering moth's
## art rises well over its body box).
const GLYPH_ART_GAP_PX: float = 12.0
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
## Glyph over the head of the current or last tell ([method TellStyle.glyph_for]).
var glyph: StringName = TellStyle.GLYPH_BANG  # [lane:combat]


## Starts a tell of [param seconds]; [param save_stat] tints the save ring.
## [param kind] is the attack kind, which picks the threat type.
func begin(seconds: float, save_stat: StringName = &"", kind: StringName = &"melee") -> void:
	_active = true
	_t = 0.0
	_len = maxf(0.05, seconds)
	light_mask = 0  # [lane:combat] the glyph keeps Ember red under candle and figure lights
	if material == null:
		material = TellMarks.unshaded_material()  # [lane:combat] art round 7: glyphs sample exact F3 and F4, as the ring does
	_save_color = P.stat_color(save_stat) if save_stat != &"" else Color.TRANSPARENT
	threat = TellStyle.threat_type(kind)
	glyph = TellStyle.glyph_for(kind)  # [lane:combat]
	if styled():
		if rim == null:
			rim = TellRim.new(style)
		rim.begin(seconds, threat)
		_push_rim()
	queue_redraw()


## True when the readability style is on for this body.
func styled() -> bool:
	return style != null and style.enabled


## The colour this tell reads in: Ember red (Flame on the light beat of the
## rim's pulse), or Ember red when unstyled.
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


## Art round 4: the y of the class glyph's bottom: 16 px over the glint,
## never lower than [member glyph_floor_y] (over the health bar).
func glyph_y() -> float:
	return minf(glint.y - 16.0, glyph_floor_y)


## Art round 7 ([lane:combat]): the styled glyph's bottom y. A shot's
## reticle sits right over the head (on [member glyph_floor_y]), not 16 px
## over a glint at the raised bow, where it floated on the aim line ahead
## of the archer; the other glyphs keep [method glyph_y].
func styled_glyph_y() -> float:
	if glyph == TellStyle.GLYPH_RETICLE:
		var top: float = drawn_top_y()
		if top < 1.0e8:
			return roundf(top - RETICLE_HEAD_GAP_PX)
		if glyph_floor_y < 1.0e8:
			return glyph_floor_y
	return glyph_y()


## Art round 7: the clear px between the reticle's box and the head.
const RETICLE_HEAD_GAP_PX: float = 4.0
static var _tops: Dictionary = {}


## Art round 7 ([lane:combat]): the local y of the top of the enemy art as
## drawn right now (its current frame's opaque pixels, cached per frame
## texture), or 1e9 with no sprite.
func drawn_top_y() -> float:
	if visual == null or not is_instance_valid(visual) or visual.sprite == null:
		return 1.0e9
	var spr: AnimatedSprite2D = visual.sprite
	if spr.sprite_frames == null or not spr.sprite_frames.has_animation(spr.animation):
		return 1.0e9
	var tex: Texture2D = spr.sprite_frames.get_frame_texture(spr.animation, spr.frame)
	if tex == null:
		return 1.0e9
	var key: int = tex.get_instance_id()
	if not _tops.has(key):
		var img: Image = tex.get_image()
		_tops[key] = img.get_used_rect().position.y if img != null and not img.is_empty() else -1
	var row: int = int(_tops[key])
	if row < 0:
		return 1.0e9
	var origin: Vector2 = (-Vector2(tex.get_size()) * 0.5 if spr.centered else Vector2.ZERO) + spr.offset
	return to_local(spr.to_global(origin + Vector2(0.0, float(row)))).y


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
	if styled():
		_draw_styled()  # [lane:combat]
		return
	# Art round 4 ([lane:combat]): an unstyled tell (a boss) shows one
	# glyph per attack, its class glyph, over the head: no glint star and
	# closing ring beside it to read as a second reticle. A save attack
	# keeps its save-colour ring, drawn round the glyph.
	var k: float = clampf(_t / _len, 0.0, 1.0)
	var at := Vector2(0, glyph_y())
	if _save_color.a > 0.0:
		var c: Vector2 = at + Vector2(0, -float(GLYPH_BOX_PX) * 0.5)
		draw_arc(c, 11.0, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - k), 24, _save_color, 2.0)
	draw_class_glyph(self, glyph, at, P.TELL, 1.0, facing, fmod(_t, 0.2) < 0.1 and k > 0.6)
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


# Art round 2 ([lane:combat]): one mark per tell, by attack class. The
# class glyph sits over the head; a melee swing adds a swing arc at the
# weapon that sweeps open over the tell. A shot carries its timing on the
# aim line and brackets (art round 3: the head reticle is its only
# reticle); drops and charges on their ground marks, so nothing else sits
# on the body. A save attack keeps its save-colour ring.
func _draw_styled() -> void:
	var k: float = clampf(_t / _len, 0.0, 1.0)
	var g := Vector2(glint.x * float(facing), glint.y)
	var tc: Color = tell_colour()
	var heavy: bool = imminent()
	match glyph:
		TellStyle.GLYPH_BANG:
			var f: float = float(facing)
			var r: float = 12.0
			var sweep: float = lerpf(0.35, 1.6, k)
			var mid: float = 0.0 if facing > 0 else PI
			var c: Vector2 = g + Vector2(-4.0 * f, 6.0)
			draw_arc(c, r, mid - sweep * 0.5, mid + sweep * 0.5, 12, P.INK, 4.0 if heavy else 3.0)
			draw_arc(c, r, mid - sweep * 0.5, mid + sweep * 0.5, 12, tc, 2.0 if heavy else 1.0)
	if _save_color.a > 0.0:
		var sr: float = lerpf(18.0, 6.0, k) + 4.0
		draw_arc(g, sr, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - k), 24, _save_color, 2.0)
	# Art round 4: a charge's glyph is its ground chevron trail
	# ([ChargeAction]); a second "<<" over the head made two sets.
	if glyph != TellStyle.GLYPH_CHARGE:
		draw_class_glyph(self, glyph, Vector2(0, styled_glyph_y()), tc, 1.0, facing, heavy)
	if show_edge_arrow:
		_edge_arrow()


## Height and width of the box every class glyph fits, Ink outline
## included, in art px (art round 3: one size for "!", reticle and
## chevrons).
const GLYPH_BOX_PX: int = 12
## The class glyphs as pixel rows ("#" lit, "." clear), 10 x 10 at most,
## inside the 1 px Ink outline that [method draw_class_glyph] adds. The
## charge glyph is the drop glyph turned to point the way it runs.
const GLYPH_ROWS: Dictionary = {
	&"bang": [
		"....##....", "....##....", "....##....", "....##....", "....##....",
		"....##....", "....##....", "..........", "....##....", "....##....",
	],
	&"reticle": [
		"....##....", "...####...", "..#.##.#..", ".#......#.", "###.##.###",
		"###.##.###", ".#......#.", "..#.##.#..", "...####...", "....##....",
	],
	&"drop": [
		"##......##", ".##....##.", "..##..##..", "...####...", "....##....",
		"##......##", ".##....##.", "..##..##..", "...####...", "....##....",
	],
}


## The lit pixels of class glyph [param kind] facing [param dir] (charge
## only), as offsets from the glyph's top left inside its outline.
static func glyph_pixels(kind: StringName, dir: int = 1) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var key: StringName = kind
	if kind == TellStyle.GLYPH_CHARGE:
		key = &"drop"
	elif kind == TellStyle.GLYPH_RETICLE:
		key = &"reticle"
	elif kind == TellStyle.GLYPH_DROP:
		key = &"drop"
	else:
		key = &"bang"
	var rows: Array = GLYPH_ROWS[key]
	var n: int = rows.size()
	for y: int in n:
		var row: String = rows[y]
		for x: int in row.length():
			if row[x] != "#":
				continue
			if kind == TellStyle.GLYPH_CHARGE:
				# Turned a quarter: the chevrons point right, mirrored for left.
				var cx: int = y if dir >= 0 else n - 1 - y
				out.append(Vector2i(cx, x))
			else:
				out.append(Vector2i(x, y))
	return out


## Draws attack-class glyph [param kind] ([constant TellStyle.GLYPH_BANG]
## and so on) on [param ci] with its box's bottom centre at [param at],
## Ink backed, on whole pixels at [param size] times its art size: "!" for
## a swing, a reticle for a shot, two chevrons pointing [param dir] for a
## charge, two down chevrons for a drop. Every glyph fits the one
## [constant GLYPH_BOX_PX] box. [param heavy] (imminent) widens the "!"
## by a pixel (the rim and its pulse carry imminence for the others). Shared with the room overlay's edge arrows.
## ([lane:combat])
static func draw_class_glyph(ci: CanvasItem, kind: StringName, at: Vector2, col: Color, size: float, dir: int = 1, heavy: bool = false) -> void:
	var s: float = maxf(roundf(size), 1.0)
	var pix: Array[Vector2i] = glyph_pixels(kind, dir)
	var lit: Dictionary = {}
	for p: Vector2i in pix:
		lit[p] = true
		if heavy and kind == TellStyle.GLYPH_BANG:
			lit[p + Vector2i(1, 0)] = true
	# Top left of the 10 x 10 lit area, so the 12 px box sits on [param at].
	var o: Vector2 = at.round() + Vector2(-5.0, -float(GLYPH_BOX_PX) + 1.0) * s
	for p: Variant in lit:
		var q: Vector2i = p
		ci.draw_rect(Rect2(o + Vector2(q.x - 1, q.y - 1) * s, Vector2(3, 3) * s), P.INK)
	for p: Variant in lit:
		var q: Vector2i = p
		ci.draw_rect(Rect2(o + Vector2(q) * s, Vector2(s, s)), col)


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
