class_name TellMarks
extends RefCounted
## World marks of a ranged or thrown tell (scorecard lane room-readability,
## art round 2): the archer's aim line ending in four corner brackets that
## close on the hero's box (outside it, so the hero's silhouette stays
## clean), and the drop marker of a Tallow Moth (or any non-boss lob): a
## dotted arc along the throw's real path that comes down onto a ground ring
## with inward ticks, the hazard telegraph of art bible 4.3. Everything is
## Ember red F3 (Flame F4 on the light beat of the pulse) on an Ink
## under-stroke, so it reads on any wall and never borrows a player colour.
##
## Two archers aiming at one hero share one set of brackets with a pip per
## archer ([method stack]), not two sets. Static drawing on the caller's
## canvas item, plus the pure maths the tests check.

const P = preload("res://src/gameplay/enemies/visuals/enemy_palette.gd")

## Share of the aim line (from the archer) drawn light: thin broken dashes.
## The last part, towards the hero, is drawn at full weight.
const LIGHT_SHARE: float = 0.66
## Physics frames an aim note stays fresh ([method note_aim]).
const AIM_FRESH_FRAMES: int = 3
## Bracket arm length, world px.
const BRACKET_ARM_PX: float = 6.0
## How far the brackets start outside their tightest place (k = 0), world px.
const BRACKET_OPEN_PX: float = 12.0
## Height of the arc a lob is thrown on (LobAction's flight), world px.
const LOB_ARC_PX: float = 140.0

## target id -> {owner id: {"k": float, "frame": int}}: who aims at whom.
static var _aims: Dictionary = {}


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


## Gap between the hero's box and the aim brackets at tell progress
## [param k]: [constant BRACKET_OPEN_PX] past [param tight] at the start,
## [param tight] at the end.
static func bracket_gap(k: float, tight: float) -> float:
	return tight + BRACKET_OPEN_PX * (1.0 - clampf(k, 0.0, 1.0))


## Where a ray from [param from] along unit [param dir] first enters
## [param box] (distance), or -1 when it misses. A ray starting inside
## enters at 0.
static func ray_enter(from: Vector2, dir: Vector2, box: Rect2) -> float:
	var t_min: float = 0.0
	var t_max: float = INF
	for axis: int in 2:
		var o: float = from[axis]
		var d: float = dir[axis]
		var lo: float = box.position[axis]
		var hi: float = box.end[axis]
		if absf(d) < 0.000001:
			if o < lo or o > hi:
				return -1.0
			continue
		var t1: float = (lo - o) / d
		var t2: float = (hi - o) / d
		if t1 > t2:
			var sw: float = t1
			t1 = t2
			t2 = sw
		t_min = maxf(t_min, t1)
		t_max = minf(t_max, t2)
		if t_min > t_max:
			return -1.0
	return t_min


## Length of an aim line that reaches [param reach] px before a wall, cut
## where it meets the bracket box [param box] (so it ends at the brackets,
## never over the hero or past him into the wall).
static func aim_length(from: Vector2, dir: Vector2, reach: float, box: Rect2) -> float:
	var enter: float = ray_enter(from, dir, box)
	return clampf(enter, 0.0, reach) if enter >= 0.0 else reach


## Notes that [param owner_id] aims at [param target_id] at tell progress
## [param k] on physics frame [param frame] (call each physics tick of the
## tell).
static func note_aim(target_id: int, owner_id: int, k: float, frame: int) -> void:
	var row: Dictionary = _aims.get(target_id, {})
	row[owner_id] = {"k": k, "frame": frame}
	_aims[target_id] = row


## Forgets [param owner_id]'s aim at [param target_id] (release or cancel).
static func drop_aim(target_id: int, owner_id: int) -> void:
	if _aims.has(target_id):
		(_aims[target_id] as Dictionary).erase(owner_id)
		if (_aims[target_id] as Dictionary).is_empty():
			_aims.erase(target_id)


## The shared aim at [param target_id] as [param owner_id] sees it now
## (see [method stack]).
static func aim_group(target_id: int, owner_id: int, frame: int) -> Dictionary:
	return stack(_aims.get(target_id, {}), owner_id, frame, AIM_FRESH_FRAMES)


## Pure: of the aims in [param row] (owner id -> {"k", "frame"}) noted within
## [param fresh] frames of [param frame], the leader (lowest id) draws the
## brackets, once, at the most advanced k, with one pip per archer.
## Returns {"lead": bool, "count": int, "k": float}. An owner not in the row
## leads alone.
static func stack(row: Dictionary, owner_id: int, frame: int, fresh: int) -> Dictionary:
	var count: int = 0
	var lead: int = owner_id
	var k: float = 0.0
	var seen_self: bool = false
	for id: Variant in row:
		var e: Dictionary = row[id]
		if frame - int(e.get("frame", -9999)) > fresh:
			continue
		count += 1
		k = maxf(k, float(e.get("k", 0.0)))
		lead = mini(lead, int(id))
		if int(id) == owner_id:
			seen_self = true
	if not seen_self:
		return {"lead": true, "count": 1, "k": k}
	return {"lead": lead == owner_id, "count": count, "k": k}


## Draws an aim line on [param ci] from local [param from] in direction
## [param dir] for [param length] px (already cut at the brackets, see
## [method aim_length]): thin broken dashes near the archer, full weight on
## the last third, solid when [param imminent]; then the brackets round
## [param box] (local) closing over [param k] when [param group] says this
## archer leads.
static func draw_aim(ci: CanvasItem, from: Vector2, dir: Vector2, length: float, box: Rect2, k: float, col: Color, style: TellStyle, time_s: float, imminent: bool = false, group: Dictionary = {}) -> void:
	var w: float = style.aim_line_px
	var march: float = 0.0 if style.reduce_motion else time_s * style.aim_dash_speed
	var split: float = length * LIGHT_SHARE
	# Art round 8: full strength, so the line samples its palette colour
	# (the caller draws it unshaded); weight and dashes carry the build-up.
	var c := Color(col, 1.0)
	# Light part: 1 px dashes with gaps twice as long, on a 3 px Ink stroke.
	var light: Array[Vector2] = _solid(split) if imminent else dash_segments(split, style.aim_dash_px * 0.5, march)
	for seg: Vector2 in light:
		ci.draw_line(from + dir * seg.x, from + dir * seg.y, P.INK, 3.0)
	for seg: Vector2 in light:
		ci.draw_line(from + dir * seg.x, from + dir * seg.y, c, 1.0)
	# Full weight towards the hero.
	var heavy_len: float = maxf(length - split, 0.0)
	var base: Vector2 = from + dir * split
	ci.draw_line(base, base + dir * heavy_len, P.INK, w + 2.0)
	var heavy: Array[Vector2] = _solid(heavy_len) if imminent else dash_segments(heavy_len, style.aim_dash_px, march)
	for seg: Vector2 in heavy:
		ci.draw_line(base + dir * seg.x, base + dir * seg.y, c, w)
	ci.draw_rect(Rect2(from - Vector2(2, 2), Vector2(4, 4)), P.INK)
	ci.draw_rect(Rect2(from - Vector2(1, 1), Vector2(2, 2)), col)
	if bool(group.get("lead", true)):
		draw_brackets(ci, box, float(group.get("k", k)), col, style, int(group.get("count", 1)), imminent)


## Four corner brackets round [param box] (local), [method bracket_gap]
## outside it at progress [param k], Ink backed, on whole pixels; with
## [param count] archers above one a pip each over the top. Imminent
## brackets are drawn one pixel heavier.
static func draw_brackets(ci: CanvasItem, box: Rect2, k: float, col: Color, style: TellStyle, count: int = 1, imminent: bool = false) -> void:
	var g: float = roundf(bracket_gap(k, style.bracket_px))
	var r := Rect2(box.position.round() - Vector2(g, g), box.size.round() + Vector2(g, g) * 2.0)
	var arm: float = BRACKET_ARM_PX
	# Art round 8: the lower brackets (and their Ink) stop 2 px above the
	# key hint strip, never under it.
	r = clamp_box_bottom(r, floorf(hint_strip_top(ci)) - STRIP_CLEAR_PX - 1.0, arm * 2.0 + 2.0)
	var t: float = 2.0 if imminent else 1.0
	for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		var at := Vector2(r.position.x + r.size.x * corner.x, r.position.y + r.size.y * corner.y)
		var sx: float = 1.0 if corner.x == 0.0 else -1.0
		var sy: float = 1.0 if corner.y == 0.0 else -1.0
		# Horizontal and vertical arms from the corner, inwards.
		var h := Rect2(at.x if sx > 0.0 else at.x - arm, at.y if sy > 0.0 else at.y - t, arm, t)
		var v := Rect2(at.x if sx > 0.0 else at.x - t, at.y if sy > 0.0 else at.y - arm, t, arm)
		ci.draw_rect(h.grow(1.0), P.INK)
		ci.draw_rect(v.grow(1.0), P.INK)
	for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		var at := Vector2(r.position.x + r.size.x * corner.x, r.position.y + r.size.y * corner.y)
		var sx: float = 1.0 if corner.x == 0.0 else -1.0
		var sy: float = 1.0 if corner.y == 0.0 else -1.0
		ci.draw_rect(Rect2(at.x if sx > 0.0 else at.x - arm, at.y if sy > 0.0 else at.y - t, arm, t), col)
		ci.draw_rect(Rect2(at.x if sx > 0.0 else at.x - t, at.y if sy > 0.0 else at.y - arm, t, arm), col)
	if count > 1:
		var n: int = mini(count, 4)
		var span: float = float(n) * 4.0 - 2.0
		var x0: float = roundf(r.get_center().x - span * 0.5)
		for i: int in n:
			var pip := Rect2(Vector2(x0 + float(i) * 4.0, r.position.y - 5.0), Vector2(2, 2))
			ci.draw_rect(pip.grow(1.0), P.INK)
			ci.draw_rect(pip, col)


## Point at progress [param f] (0 to 1) along a lob thrown from
## [param from] to land at [param ground] on an arc [param arc_h] px high
## (LobAction's flight path).
static func lob_point(from: Vector2, ground: Vector2, f: float, arc_h: float) -> Vector2:
	var ff: float = clampf(f, 0.0, 1.0)
	return from.lerp(ground, ff) + Vector2(0.0, -sin(ff * PI) * arc_h)


## Length of the inward ticks on a drop ring of [param radius] at tell
## progress [param k]: they close in from a stub to 45 % of the radius.
static func tick_length(k: float, radius: float) -> float:
	return lerpf(2.0, radius * 0.45, clampf(k, 0.0, 1.0))


## Where on the throw the drop preview starts: its apex (art round 3: the
## mark shows the fall onto the hero, not the throw up from the moth).
const DROP_FROM_SHARE: float = 0.5
## The ticks of a drop ring, as angles on its upper (far) half: both ends,
## the far middle and the two quarters between.
const DROP_TICK_ANGLES: Array[float] = [PI, PI * 1.25, PI * 1.5, PI * 1.75, TAU]


## A drop marker on [param ci]: a dotted line down the second half of the
## throw's path (from its apex) onto [param ground], and a ground ring of
## [param radius] lying flat on the floor's top surface: only its far half
## shows above the floor line (so it never paints over the floor's front
## face), Ink backed, with inward ticks that close over tell progress
## [param k] (art bible 4.3: hazard telegraphs carry ticks; inward only, so
## they read as closing on you). [param time_s] runs the light dot down.
static func draw_drop(ci: CanvasItem, from: Vector2, ground: Vector2, radius: float, k: float, col: Color, style: TellStyle, arc_h: float = LOB_ARC_PX, time_s: float = 0.0) -> void:
	draw_drop_arc(ci, from, ground, col, style, arc_h, time_s)
	draw_drop_ring(ci, ground, radius, k, col, style)


## Art round 4: the drop's dotted path. The rise from the thrower
## ([param from]) to the apex is drawn in a dimmer step (Blood F2, sparser
## dots), so the drop has a visible source; the fall from the apex to the
## ring is the full Ember red line, with a light dot running down it (none
## under Reduce motion).
static func draw_drop_arc(ci: CanvasItem, from: Vector2, ground: Vector2, col: Color, style: TellStyle, arc_h: float = LOB_ARC_PX, time_s: float = 0.0) -> void:
	# Art round 6: the rise reads as a path, not embers: 2 px Ember red F3
	# dots on a 1 px Ink edge, RISE_SPACING_PX apart along the real arc
	# (the fall keeps its running light dot, so it is still the louder half).
	for p: Vector2 in rise_points(from, ground, arc_h):
		ci.draw_rect(Rect2(p - Vector2(2, 2), Vector2(4, 4)), P.INK)
		ci.draw_rect(Rect2(p - Vector2(1, 1), Vector2(2, 2)), P.TELL)
	var dots: int = clampi(int(from.distance_to(ground) / 14.0) + 5, 6, 40)
	var lit: int = -1 if style.reduce_motion else posmod(int(time_s / 0.07), 4)
	for i: int in range(0, dots):
		var f: float = lerpf(DROP_FROM_SHARE, 1.0, float(i) / float(dots))
		var p: Vector2 = lob_point(from, ground, f, arc_h).round()
		ci.draw_rect(Rect2(p - Vector2(2, 2), Vector2(4, 4)), P.INK)
		ci.draw_rect(Rect2(p - Vector2(1, 1), Vector2(2, 2)), style.pulse_colour if i % 4 == lit else col)


## Art round 5: spacing of the rising dots of a drop arc, px (art round
## 6: measured along the arc, so they never bunch or thin out).
const RISE_SPACING_PX: float = 8.0


## Art round 6: the rising dots of a drop arc from [param from] to its apex
## (towards [param ground]), whole pixels, about [constant RISE_SPACING_PX]
## apart along the curve, the first one clear of the thrower.
static func rise_points(from: Vector2, ground: Vector2, arc_h: float = LOB_ARC_PX) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var steps: int = 96
	var last: Vector2 = from
	var run: float = 0.0
	for i: int in range(1, steps + 1):
		var p: Vector2 = lob_point(from, ground, DROP_FROM_SHARE * float(i) / float(steps), arc_h)
		run += p.distance_to(last)
		last = p
		if run >= RISE_SPACING_PX:
			run = 0.0
			out.append(p.round())
	return out
## Art round 5: the falling hostile drop's outer radius and its points.
const DROP_R_PX: float = 5.0
const DROP_POINTS: int = 6


## Art round 5: the outline of a falling hostile drop at [param at] with
## body radius [param r]: a teardrop whose tail trails up behind it, its
## edge notched every other point to 78 % so it reads jagged (art bible
## 4.3), not as a round player orb or a crit starburst. [param flick]
## swaps which points are notched (a two-frame flicker). Whole pixels.
static func drop_outline(at: Vector2, r: float, flick: bool = false) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var n: int = DROP_POINTS * 2
	for i: int in n:
		var a: float = -PI * 0.5 + TAU * float(i) / float(n)
		var tail: float = 1.0 + 0.9 * pow(maxf(-sin(a), 0.0), 3.0)
		var notch: bool = (i % 2 == 1) != flick and i != 0
		pts.append((at + Vector2(cos(a), sin(a)) * r * tail * (0.78 if notch else 1.0)).round())
	return pts


## Art round 5: a falling hostile drop (the Tallow Moth's wax) at
## [param at], [param k] of the way down: a jagged teardrop with an Ink
## edge, an Ember red F3 rim and a Honey wax core with a Flame heart (4.3:
## a hostile projectile is an F3 rim round any core, with a spiky edge).
static func draw_hostile_drop(ci: CanvasItem, at: Vector2, k: float = 0.0) -> void:
	var flick: bool = int(k * 12.0) % 2 == 1
	ci.draw_colored_polygon(drop_outline(at, DROP_R_PX + 1.0, flick), P.INK)
	ci.draw_colored_polygon(drop_outline(at, DROP_R_PX, flick), P.TELL)
	ci.draw_colored_polygon(drop_outline(at + Vector2(0, 1), DROP_R_PX - 2.5, flick), P.HONEY)
	ci.draw_rect(Rect2(at - Vector2(1, -1), Vector2(2, 2)), P.FLAME)


static var _unshaded: CanvasItemMaterial = null


## Art round 6: one shared unshaded material: marks drawn with it show
## their exact palette colours (no room light adds to them and the room
## tint does not darken them), so an F3 ring samples F3.
static func unshaded_material() -> CanvasItemMaterial:
	if _unshaded == null:
		_unshaded = CanvasItemMaterial.new()
		_unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return _unshaded


## Art round 6: the landing ring's half height, px: a flat ellipse lying
## on the floor line (4 to 6 px tall), not a dome standing over the boots.
const RING_HALF_H_PX: int = 2
## Art round 6: the landing ring's ticks: one pair each side, upright
## strokes that close in from the rim towards the middle over the tell.
const RING_TICK_H_PX: int = 4
## Where the ticks sit at tell start and end, as shares of the radius.
const RING_TICK_FROM: float = 0.85
const RING_TICK_TO: float = 0.35


## Art round 6: the whole-pixel outline of a flat landing ellipse of
## [param radius] and half height [param half_h], centred on (0, 0): one
## pixel per column on the top and bottom arcs, plus the end columns
## filled, so the ring is closed and never more than 2 x [param half_h] + 1
## px tall.
static func ring_pixels(radius: int, half_h: int) -> Array[Vector2i]:
	var seen: Dictionary = {}
	var out: Array[Vector2i] = []
	var r: int = maxi(radius, 2)
	var h: int = maxi(half_h, 1)
	for x: int in range(-r, r + 1):
		var t: float = float(x) / float(r)
		var y: int = int(roundf(float(h) * sqrt(maxf(1.0 - t * t, 0.0))))
		var cells: Array[Vector2i] = [Vector2i(x, -y), Vector2i(x, y)]
		if absi(x) == r:
			for yy: int in range(-h + 1, h):
				cells.append(Vector2i(x, yy))
		for c: Vector2i in cells:
			if not seen.has(c):
				seen[c] = true
				out.append(c)
	return out


## Art round 6: the x offsets (from the centre, both sides) of the landing
## ring's ticks at tell progress [param k]: from [constant RING_TICK_FROM]
## of [param radius] in to [constant RING_TICK_TO], whole pixels.
static func ring_tick_x(radius: int, k: float) -> int:
	return int(roundf(float(radius) * lerpf(RING_TICK_FROM, RING_TICK_TO, clampf(k, 0.0, 1.0))))


## Art round 4, redrawn in art round 6: the landing ring at [param ground]
## (drawn by the caller under the hero's figure, unshaded): a flat ellipse
## on the floor line, [constant RING_HALF_H_PX] px each way, in flat
## [param col] (Ember red F3) on a 1 px Ink edge, with a pair of upright
## ticks each side closing in over tell progress [param k] (art bible 4.3:
## hazard telegraphs carry ticks).
static func draw_drop_ring(ci: CanvasItem, ground: Vector2, radius: float, k: float, col: Color, _style: TellStyle = null) -> void:
	var g: Vector2 = ground.round()
	var r: int = maxi(int(roundf(radius)), 4)
	var pix: Array[Vector2i] = ring_pixels(r, RING_HALF_H_PX)
	var tx: int = ring_tick_x(r, k)
	var ticks: Array[Rect2] = []
	for side: int in [-1, 1]:
		for dx: int in [0, 3]:
			var x: float = float(side * (tx + dx))
			ticks.append(Rect2(g + Vector2(x, -float(RING_TICK_H_PX)), Vector2(1, RING_TICK_H_PX + 1)))
	for p: Vector2i in pix:
		ci.draw_rect(Rect2(g + Vector2(p) - Vector2(1, 1), Vector2(3, 3)), P.INK)
	for t: Rect2 in ticks:
		ci.draw_rect(t.grow(1.0), P.INK)
	for p: Vector2i in pix:
		ci.draw_rect(Rect2(g + Vector2(p), Vector2(1, 1)), col)
	for t: Rect2 in ticks:
		ci.draw_rect(t, col)


## Art round 4: the z a canvas item [param node] is drawn at, its own
## z_index plus its parents' while they are relative.
static func absolute_z(node: Node) -> int:
	var z: int = 0
	var n: Node = node
	while n is CanvasItem:
		var ci: CanvasItem = n
		z += ci.z_index
		if not ci.z_as_relative:
			break
		n = n.get_parent()
	return z


## The inward ticks of a drop ring centred on [param ground]: for each of
## [constant DROP_TICK_ANGLES], [from, to] starting at the ring's inner edge
## (half of [param ring_w] in) and running [param tick] px towards the
## centre, flattened by [param flat]. Never outside the ring.
static func drop_ticks(ground: Vector2, radius: float, ring_w: float, tick: float, flat: Vector2 = Vector2(1.0, 0.35)) -> Array:
	var out: Array = []
	var r0: float = maxf(radius - ring_w * 0.5 - 1.0, 0.0)
	var r1: float = maxf(r0 - tick, 0.0)
	for a: float in DROP_TICK_ANGLES:
		var dir := Vector2(cos(a) * flat.x, sin(a) * flat.y)
		out.append([(ground + dir * r0).round(), (ground + dir * r1).round()])
	return out


## Art round 3 ([lane:combat]): dresses a spike trap's resting floor
## plate (a [Polygon2D] bar [param width] px long at local y 15 to 17) as
## a hazard telegraph (art bible 4.3: a bar with tick marks): the bar goes
## Ink and carries an Ember red F3 tooth every [constant PLATE_TOOTH_PX]
## px, each 3 px wide and 2 px tall on a 1 px Ink edge, so the mark reads
## as "spikes here" rather than a stray dash.
static func dress_hazard_plate(plate: Polygon2D, width: float) -> void:
	if plate == null:
		return
	# Art round 9: the fire patch's treatment, drawn unshaded so it samples
	# exact palette in every act: an Ink bar with an F3 bar inside it, Ink
	# ticks between the teeth, and F3 teeth each edged in Ink.
	plate.material = unshaded_material()
	plate.color = P.INK
	plate.polygon = _rect_poly(Rect2(0, PLATE_TOP_Y, width, PLATE_BOTTOM_Y - PLATE_TOP_Y))
	var t: float = PLATE_TOP_Y
	for x: float in plate_teeth(width):
		_plate_part(plate, Rect2(x + 1.0, t - 4.0, 1.0, 1.0), P.INK)
		_plate_part(plate, Rect2(x, t - 3.0, 3.0, 1.0), P.INK)
		_plate_part(plate, Rect2(x - 1.0, t - 2.0, 5.0, 2.0), P.INK)
	_plate_part(plate, Rect2(1, t + 1.0, width - 2.0, 2.0), P.TELL)
	for x: float in plate_teeth(width):
		_plate_part(plate, Rect2(x + 1.0, t - 3.0, 1.0, 1.0), P.TELL)
		_plate_part(plate, Rect2(x, t - 2.0, 3.0, 3.0), P.TELL)
	for x: float in plate_ticks(width):
		_plate_part(plate, Rect2(x, PLATE_TOP_Y + 1.0, 1.0, 2.0), P.INK)


## Art round 9: the hazard plate's top (its Ink edge) and bottom, px from
## the trap's origin; the floor's top is at 16, so the plate sits on it.
const PLATE_TOP_Y: float = 13.0
const PLATE_BOTTOM_Y: float = 17.0


## Art round 9: the x of each Ink tick in a hazard plate's F3 bar: one in
## each gap between two teeth, whole px.
static func plate_ticks(width: float) -> Array[float]:
	var out: Array[float] = []
	var teeth: Array[float] = plate_teeth(width)
	for i: int in range(1, teeth.size()):
		out.append(teeth[i] - 1.0)
	return out


static func _rect_poly(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


static func _plate_part(plate: Polygon2D, r: Rect2, col: Color) -> void:
	if r.size.x <= 0.0 or r.size.y <= 0.0:
		return
	var part := Polygon2D.new()
	part.polygon = _rect_poly(r)
	part.color = col
	part.use_parent_material = true
	plate.add_child(part)


static var _spike_tex: Dictionary = {}


## Art round 9: a spike trap's spikes, one 16 px cell: four flat needles
## (F3, or Flame F4 on the trigger beat when [param imminent]) each edged
## in Ink, on an Ink edged F3 base. Unshaded, so no room light lifts them.
static func spike_texture(imminent: bool) -> ImageTexture:
	if _spike_tex.has(imminent):
		return _spike_tex[imminent]
	var img: Image = spike_image(imminent)
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_spike_tex[imminent] = tex
	return tex


## Art round 9: the pixels of [method spike_texture] (for tests).
static func spike_image(imminent: bool) -> Image:
	var img: Image = Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var fill: Color = P.FLAME if imminent else P.TELL
	var solid: Dictionary = {}
	for s: int in 4:
		var cx: int = 2 + s * 4
		for y: int in range(4, 13):
			var half: int = 0 if y < 8 else 1
			for x: int in range(cx - half, cx + half + 1):
				solid[Vector2i(x, y)] = fill
	for x: int in range(0, 16):
		solid[Vector2i(x, 13)] = P.INK
		solid[Vector2i(x, 14)] = P.TELL
		solid[Vector2i(x, 15)] = P.INK
	for q: Vector2i in solid:
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = q + d
			if n.x >= 0 and n.y >= 0 and n.x < 16 and n.y < 16 and not solid.has(n):
				img.set_pixelv(n, P.INK)
	for q: Vector2i in solid:
		if q.x >= 0 and q.x < 16:
			img.set_pixelv(q, solid[q])
	return img


## Art round 9: dresses one spike sprite of a trap: the flat Ink edged
## needles of [method spike_texture], unshaded.
static func dress_spike(spike: Sprite2D, imminent: bool) -> void:
	if spike == null:
		return
	spike.texture = spike_texture(imminent)
	spike.material = unshaded_material()


## Spacing of the teeth on a hazard plate, px.
const PLATE_TOOTH_PX: float = 5.0


## The left x of each tooth on a hazard plate [param width] px long: whole
## px, [constant PLATE_TOOTH_PX] apart, centred, clear of both ends.
static func plate_teeth(width: float) -> Array[float]:
	var out: Array[float] = []
	var n: int = maxi(int(floorf((width - 4.0) / PLATE_TOOTH_PX)), 1)
	var span: float = float(n - 1) * PLATE_TOOTH_PX + 3.0
	var x0: float = roundf((width - span) * 0.5)
	for i: int in n:
		out.append(x0 + float(i) * PLATE_TOOTH_PX)
	return out


## Art round 8: px kept clear between the bracket Ink and the hint strip.
const STRIP_CLEAR_PX: float = 2.0
static var _band_ref: WeakRef = null
static var _band_looked: int = -1000


## Art round 8: [param box] with its bottom raised to [param limit_y] when
## it reaches past it, never shorter than [param min_h] (the box keeps its
## top). Unchanged when it already ends above the limit.
static func clamp_box_bottom(box: Rect2, limit_y: float, min_h: float) -> Rect2:
	if box.end.y <= limit_y:
		return box
	return Rect2(box.position, Vector2(box.size.x, maxf(limit_y - box.position.y, min_h)))


## Art round 8: the top of the key hint strip's band in [param ci]'s local
## y; INF when no strip shows (looked up at most twice a second).
static func hint_strip_top(ci: CanvasItem) -> float:
	if ci == null or not ci.is_inside_tree():
		return INF
	var band: Control = _band_ref.get_ref() as Control if _band_ref != null else null
	if band == null or not band.is_inside_tree():
		var frame: int = Engine.get_process_frames()
		if frame - _band_looked < 30:
			return INF
		_band_looked = frame
		band = _find_band(ci.get_tree().root)
		_band_ref = weakref(band) if band != null else null
		if band == null:
			return INF
	if not band.is_visible_in_tree():
		return INF
	var layer: CanvasLayer = band.get_canvas_layer_node()
	var top: Vector2 = band.get_global_rect().position
	if layer != null:
		top = layer.get_final_transform() * top
	return (ci.get_global_transform_with_canvas().affine_inverse() * top).y


static func _find_band(root: Node) -> Control:
	for n: Node in root.find_children("Band", "Control", true, false):
		var p: Node = n.get_parent()
		while p != null and not p is KeyHintBar:
			p = p.get_parent()
		if p != null:
			return n as Control
	return null


## Art round 8: [param pts] grown by [param d] px on every side (mitred),
## for the Ink edge under a hostile shape; [param pts] when it cannot grow.
static func grow_polygon(pts: PackedVector2Array, d: float) -> PackedVector2Array:
	var grown: Array[PackedVector2Array] = Geometry2D.offset_polygon(pts, d, Geometry2D.JOIN_MITER)
	return grown[0] if not grown.is_empty() else pts


static func _solid(length: float) -> Array[Vector2]:
	var out: Array[Vector2] = [Vector2(0.0, length)]
	return out


static func _ellipse(ci: CanvasItem, c: Vector2, r: float, flat: Vector2, col: Color, width: float) -> void:
	var pts := PackedVector2Array()
	for i: int in 33:
		var a: float = TAU * float(i) / 32.0
		pts.append(c + Vector2(cos(a) * flat.x, sin(a) * flat.y) * r)
	ci.draw_polyline(pts, col, width)


# The far (upper) half of a flattened ring, the part above the floor line.
static func _half_ellipse(ci: CanvasItem, c: Vector2, r: float, flat: Vector2, col: Color, width: float) -> void:
	var pts := PackedVector2Array()
	for i: int in 17:
		var a: float = PI + PI * float(i) / 16.0
		pts.append(c + Vector2(cos(a) * flat.x, sin(a) * flat.y) * r)
	ci.draw_polyline(pts, col, width)
