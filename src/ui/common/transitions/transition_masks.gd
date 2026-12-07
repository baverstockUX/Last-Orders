class_name TransitionMasks
extends RefCounted
## Pure geometry for the themed scene transitions: for a shape, a phase and a
## coverage [code]t[/code] (0 open, 1 fully covered) it returns whole-pixel
## rectangles in base-viewport pixels. No nodes, no drawing: [TransitionOverlay]
## paints the result and the unit tests measure it.
##
## Everything is on the pixel grid (art bible 7: no easing or scaling that
## produces non-integer pixel sizes): curves are cut into [code]block_px[/code]
## bands and every edge is a whole pixel.
##
## Usage:
## [codeblock]
## var m: Dictionary = TransitionMasks.build(&"door", false, 0.5, Vector2i(640, 360), Vector2i(320, 180), {"aspect": 0.62})
## for r: Rect2i in m[TransitionMasks.COVER]:
##     draw_rect(Rect2(r), cover_colour)
## [/codeblock]

## Key of the opaque rectangles that hide the scene.
const COVER: StringName = &"cover"
## Key of the edge dressing (door frame, parchment edge, slat lips, step lips).
const TRIM: StringName = &"trim"
## Key of the second dressing colour (inner frame line, shade line, glint).
const ACCENT: StringName = &"accent"

## A plain colour fade: no geometry, the caller fades one full-screen colour.
const SHAPE_FADE: StringName = &"fade"
## An arched doorway closing on the focus point.
const SHAPE_DOOR: StringName = &"door"
## A round iris closing on the focus point, with an optional glint.
const SHAPE_IRIS: StringName = &"iris"
## A curved vertical edge sweeping from right to left (a turning page).
const SHAPE_PAGE: StringName = &"page"
## A slatted shutter that drops from the top and lifts again.
const SHAPE_SHUTTER: StringName = &"shutter"
## Blocky diagonal steps wiping downwards.
const SHAPE_STAIRS: StringName = &"stairs"

## Every shape that has geometry (all but [constant SHAPE_FADE]).
const MASK_SHAPES: Array[StringName] = [SHAPE_DOOR, SHAPE_IRIS, SHAPE_PAGE, SHAPE_SHUTTER, SHAPE_STAIRS]

const _S_LIMIT: int = 8192


## [param t] snapped to one of [param steps] equal steps, so motion is stepped
## and both ends (0 and 1) are always reached exactly.
static func quantise(t: float, steps: int) -> float:
	var n: int = maxi(1, steps)
	return clampf(roundf(clampf(t, 0.0, 1.0) * n) / n, 0.0, 1.0)


## How many steps a move of [param duration_s] gets at [param frame_s] a step
## (at least one).
static func steps_for(duration_s: float, frame_s: float) -> int:
	if frame_s <= 0.0:
		return 1
	return maxi(1, roundi(duration_s / frame_s))


## The rectangles for [param shape] at coverage [param t] (0 open, 1 covered)
## on a screen of [param size], as a Dictionary with [constant COVER],
## [constant TRIM] and [constant ACCENT] arrays of [Rect2i]. [param opening]
## is false on the way out (covering the old scene) and true on the way in
## (uncovering the new one); the wipes keep travelling the same way in both
## halves. [param focus] is the point the door and iris close on. [param p]
## holds the style's numbers from balance.ui.transitions.styles.
static func build(shape: StringName, opening: bool, t: float, size: Vector2i, focus: Vector2i, p: Dictionary) -> Dictionary:
	var out: Dictionary = {COVER: [] as Array[Rect2i], TRIM: [] as Array[Rect2i], ACCENT: [] as Array[Rect2i]}
	var tt: float = clampf(t, 0.0, 1.0)
	if tt <= 0.0 or size.x <= 0 or size.y <= 0 or not MASK_SHAPES.has(shape):
		return out
	var f: Vector2i = Vector2i(clampi(focus.x, 0, size.x), clampi(focus.y, 0, size.y))
	match shape:
		SHAPE_DOOR, SHAPE_IRIS:
			_build_hole(out, shape, tt, size, f, p)
		SHAPE_PAGE:
			_build_page(out, opening, tt, size, p)
		SHAPE_SHUTTER:
			_build_shutter(out, tt, size, p)
		SHAPE_STAIRS:
			_build_stairs(out, opening, tt, size, p)
	return out


## Total area in pixels of [param rects] (they never overlap within one list).
static func area(rects: Array[Rect2i]) -> int:
	var total: int = 0
	for r: Rect2i in rects:
		total += r.size.x * r.size.y
	return total


## True when [param point] lies in one of [param rects].
static func has_point(rects: Array[Rect2i], point: Vector2i) -> bool:
	for r: Rect2i in rects:
		if r.has_point(point):
			return true
	return false


## Half the door's width in pixels on the row [param dy] below the focus
## (negative above), for a door reaching [param s] pixels up and down from
## the focus with jambs [param half_w] either side: straight jambs below the
## spring line, a round arch above it. -1 where the row misses the door.
static func door_half(dy: float, s: int, half_w: int) -> int:
	if s <= 0 or half_w <= 0 or dy < -s or dy >= s:
		return -1
	var spring: float = -s + half_w
	if dy >= spring:
		return half_w
	var d: float = spring - dy
	return int(floor(sqrt(maxf(0.0, float(half_w) * half_w - d * d))))


## Half the iris's width on the row [param dy] from its centre for radius
## [param r], or -1 where the row misses it.
static func iris_half(dy: float, r: int) -> int:
	if r <= 0 or absf(dy) >= r:
		return -1
	return int(floor(sqrt(float(r) * r - dy * dy)))


## The opening size (door: reach above and below the focus; iris: radius) at
## coverage [param t]: [param s_max] when open, 0 when covered, following
## [code](1 - t) ^ ease[/code] and rounded to whole pixels.
static func hole_size(t: float, s_max: int, ease: float) -> int:
	return roundi(s_max * pow(1.0 - clampf(t, 0.0, 1.0), maxf(0.01, ease)))


## The smallest opening of [param shape] around [param focus] that shows the
## whole screen of [param size] (so coverage 0 hides nothing wherever the
## focus is). [param aspect] is the door's width over its height.
static func hole_max(shape: StringName, size: Vector2i, focus: Vector2i, aspect: float) -> int:
	var corners: Array[Vector2i] = [Vector2i(0, 0), Vector2i(size.x, 0), Vector2i(0, size.y), size]
	if shape == SHAPE_IRIS:
		var far: float = 0.0
		for c: Vector2i in corners:
			far = maxf(far, Vector2(c - focus).length())
		return int(ceil(far)) + 1
	var s: int = 2
	while s < _S_LIMIT:
		var hw: int = _door_half_w(s, aspect)
		var ok: bool = true
		for c: Vector2i in corners:
			var dy: float = float(c.y - focus.y)
			# The bottom edge is exclusive, so test just inside it.
			if dy < -s or dy > s or door_half(minf(dy, s - 0.5), s, hw) < absi(c.x - focus.x):
				ok = false
				break
		if ok:
			return s
		s += 2
	return _S_LIMIT


static func _door_half_w(s: int, aspect: float) -> int:
	return maxi(1, roundi(s * clampf(aspect, 0.1, 2.0)))


static func _build_hole(out: Dictionary, shape: StringName, t: float, size: Vector2i, focus: Vector2i, p: Dictionary) -> void:
	var block: int = maxi(1, int(p.get("block_px", 2)))
	var trim_px: int = maxi(0, int(p.get("trim_px", 0)))
	var accent_px: int = maxi(0, int(p.get("accent_px", 0)))
	var aspect: float = float(p.get("aspect", 0.62))
	var s_max: int = hole_max(shape, size, focus, aspect)
	var s: int = hole_size(t, s_max, float(p.get("ease", 1.0)))
	var cover: Array[Rect2i] = out[COVER]
	var trim: Array[Rect2i] = out[TRIM]
	var accent: Array[Rect2i] = out[ACCENT]
	if s <= 0:
		cover.append(Rect2i(Vector2i.ZERO, size))
		_add_glint(accent, t, focus, p)
		return
	var y: int = 0
	while y < size.y:
		var h: int = mini(block, size.y - y)
		var dy: float = y + h * 0.5 - focus.y
		# Three nested outlines: the opening, the accent line round it, the frame.
		var inner: int = _snap(_hole_half(shape, dy, s, aspect, 0), block)
		var mid: int = _snap(_hole_half(shape, dy, s, aspect, accent_px), block)
		var outer: int = _snap(_hole_half(shape, dy, s, aspect, accent_px + trim_px), block)
		_row(cover, 0, focus.x - outer, y, h, size.x)
		_row(cover, focus.x + outer, size.x, y, h, size.x)
		_row(trim, focus.x - outer, focus.x - mid, y, h, size.x)
		_row(trim, focus.x + mid, focus.x + outer, y, h, size.x)
		_row(accent, focus.x - mid, focus.x - inner, y, h, size.x)
		_row(accent, focus.x + inner, focus.x + mid, y, h, size.x)
		y += h
	_add_glint(accent, t, focus, p)


# Half-width of the opening grown by [param grow] pixels all round; 0 where
# the row misses it.
static func _hole_half(shape: StringName, dy: float, s: int, aspect: float, grow: int) -> int:
	var half: int
	if shape == SHAPE_IRIS:
		half = iris_half(dy, s + grow)
	else:
		half = door_half(dy, s + grow, _door_half_w(s, aspect) + grow)
	return maxi(0, half)


static func _snap(v: int, block: int) -> int:
	return (v / block) * block


# The treasure glint: a four-point sparkle on the focus that grows as the
# iris closes (from glint_from to full cover), in whole 2 px arms.
static func _add_glint(accent: Array[Rect2i], t: float, focus: Vector2i, p: Dictionary) -> void:
	var reach: int = int(p.get("glint_px", 0))
	var from: float = clampf(float(p.get("glint_from", 0.5)), 0.0, 0.99)
	if reach <= 0 or t < from:
		return
	var arm: int = _snap(roundi(reach * (t - from) / (1.0 - from)), 2)
	if arm < 2:
		return
	var core: int = maxi(2, _snap(arm / 3, 2))
	accent.append(Rect2i(focus.x - arm, focus.y - 1, arm * 2, 2))
	accent.append(Rect2i(focus.x - 1, focus.y - arm, 2, arm - 1))
	accent.append(Rect2i(focus.x - 1, focus.y + 1, 2, arm - 1))
	accent.append(Rect2i(focus.x - core, focus.y - core, core * 2, core - 1))
	accent.append(Rect2i(focus.x - core, focus.y + 1, core * 2, core - 1))


static func _build_page(out: Dictionary, opening: bool, t: float, size: Vector2i, p: Dictionary) -> void:
	var block: int = maxi(1, int(p.get("block_px", 4)))
	var bulge: int = maxi(0, int(p.get("bulge_px", 24)))
	var band: int = maxi(0, int(p.get("trim_px", 10)))
	var shade: int = maxi(0, int(p.get("accent_px", 2)))
	# The edge leads at mid height and lags by bulge_px at the top and bottom.
	# Out: the cover is everything right of the edge. In: everything left of it.
	# The edge starts far enough right that its dressing is off screen too.
	var dress: int = band + shade
	var front: int
	if opening:
		front = roundi(lerpf(float(-bulge), float(size.x + dress), t))
	else:
		front = roundi(lerpf(float(size.x), float(-bulge - dress), t))
	var cover: Array[Rect2i] = out[COVER]
	var trim: Array[Rect2i] = out[TRIM]
	var accent: Array[Rect2i] = out[ACCENT]
	var y: int = 0
	while y < size.y:
		var h: int = mini(block, size.y - y)
		var u: float = (y + h * 0.5) / size.y * 2.0 - 1.0
		var edge: int = front + _snap(roundi(bulge * u * u), block)
		if opening:
			_row(cover, 0, edge - band - shade, y, h, size.x)
			_row(accent, edge - band - shade, edge - band, y, h, size.x)
			_row(trim, edge - band, edge, y, h, size.x)
		else:
			_row(trim, edge, edge + band, y, h, size.x)
			_row(accent, edge + band, edge + band + shade, y, h, size.x)
			_row(cover, edge + band + shade, size.x, y, h, size.x)
		y += h


static func _build_shutter(out: Dictionary, t: float, size: Vector2i, p: Dictionary) -> void:
	var slat: int = maxi(2, int(p.get("slat_px", 12)))
	var lip: int = clampi(int(p.get("trim_px", 2)), 0, slat - 1)
	var bar: int = maxi(0, int(p.get("accent_px", 4)))
	# The shutter is one rigid sheet: its bottom rail sits at `bottom` and the
	# slats hang above it, so the lips travel with it.
	var bottom: int = roundi(size.y * t)
	if bottom <= 0:
		return
	var cover: Array[Rect2i] = out[COVER]
	var trim: Array[Rect2i] = out[TRIM]
	var accent: Array[Rect2i] = out[ACCENT]
	var rail_top: int = maxi(0, bottom - bar)
	if bottom > rail_top:
		accent.append(Rect2i(0, rail_top, size.x, bottom - rail_top))
	var y1: int = rail_top
	while y1 > 0:
		var y0: int = maxi(0, y1 - slat)
		var lip_top: int = maxi(y0, y1 - lip)
		if lip_top > y0:
			cover.append(Rect2i(0, y0, size.x, lip_top - y0))
		if y1 > lip_top:
			trim.append(Rect2i(0, lip_top, size.x, y1 - lip_top))
		y1 = y0


static func _build_stairs(out: Dictionary, opening: bool, t: float, size: Vector2i, p: Dictionary) -> void:
	var step_w: int = maxi(1, int(p.get("step_w_px", 64)))
	var step_h: int = maxi(1, int(p.get("step_h_px", 24)))
	var lip: int = maxi(0, int(p.get("trim_px", 2)))
	var cols: int = int(ceil(float(size.x) / step_w))
	var travel: int = size.y + (cols - 1) * step_h + lip
	var cover: Array[Rect2i] = out[COVER]
	var trim: Array[Rect2i] = out[TRIM]
	# Both halves move down the screen. Out: the cover grows from the top, its
	# stepped lower edge (with a lit lip) leading. In: its stepped upper edge
	# follows it down. The right-hand column leads, so the steps run down to
	# the right.
	var lead: int = roundi(travel * (1.0 - t if opening else t))
	for i: int in cols:
		var x0: int = i * step_w
		var w: int = mini(step_w, size.x - x0)
		var edge: int = lead - (cols - 1 - i) * step_h
		var lip_y0: int = clampi(edge - lip, 0, size.y)
		var lip_y1: int = clampi(edge, 0, size.y)
		if lip_y1 > lip_y0:
			trim.append(Rect2i(x0, lip_y0, w, lip_y1 - lip_y0))
		if opening:
			if lip_y1 < size.y:
				cover.append(Rect2i(x0, lip_y1, w, size.y - lip_y1))
		elif lip_y0 > 0:
			cover.append(Rect2i(x0, 0, w, lip_y0))


# Appends the span [x0, x1) of the row band at [param y] (clipped to the
# screen), merging it into the previous rectangle when that sits directly
# above with the same span.
static func _row(list: Array[Rect2i], x0: int, x1: int, y: int, h: int, width: int) -> void:
	var a: int = clampi(x0, 0, width)
	var b: int = clampi(x1, 0, width)
	if b <= a:
		return
	# The two sides of an opening alternate, so look back two entries.
	for back: int in [1, 2]:
		var i: int = list.size() - back
		if i < 0:
			break
		var last: Rect2i = list[i]
		if last.position.x == a and last.size.x == b - a and last.end.y == y:
			list[i] = Rect2i(last.position, Vector2i(last.size.x, last.size.y + h))
			return
	list.append(Rect2i(a, y, b - a, h))
