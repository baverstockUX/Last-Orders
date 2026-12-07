class_name XpRing
extends Control
## The level badge with an XP ring (hud-and-menus.md rule 3, Level and XP;
## art bible 7): a brass medallion drawn at 1x on the pixel grid, an Ink
## outline, a brass rim lit from the top left like the kit's bar caps, an Ink
## line, then a 2 px groove that fills clockwise from twelve o'clock in Straw
## over Honey, one whole pixel at a time, round a Soot centre holding the
## level number in [PixelNumerals]. Every band follows the outline's even
## steps ([constant EDGE_24]).
## The pixel art is rebuilt only when the filled pixel count changes.
## [codeblock]
## var ring := XpRing.new()
## ring.level = 3
## ring.progress = 0.4
## [/codeblock]

## Ring progress 0..1.
var progress: float = 0.0:
	set(v):
		progress = clampf(v, 0.0, 1.0)
		_refresh()
## The level shown in the middle.
var level: int = 1:
	set(v):
		level = v
		queue_redraw()
## Level-up flash 0..1: above 0.5 the whole groove lights in Straw over Honey,
## whatever the progress. It keeps off Candle and Spark, which belong to the
## crit (Reduce flashing keeps it at 0).
var flash: float = 0.0:
	set(v):
		flash = v
		_refresh()

## Badge diameter in px.
const SIZE: int = 24
## Pixel classes of [method pixel_class].
const PX_CLEAR: int = 0
const PX_OUTLINE: int = 1
const PX_RIM_LIT: int = 2
const PX_RIM: int = 3
const PX_RIM_DARK: int = 4
const PX_GROOVE_OUTER: int = 5
const PX_GROOVE_INNER: int = 6
const PX_INNER_INK: int = 7
const PX_CENTRE: int = 8
const PX_SEPARATOR: int = 9

## Radii (px from the centre to a pixel's centre) where each band ends.
const R_OUTLINE: float = 12.0
const R_RIM: float = 11.0
const R_SEPARATOR: float = 10.0
const R_GROOVE_OUTER: float = 9.0
const R_GROOVE_INNER: float = 8.0
const R_INNER_INK: float = 7.0

## The badge's outline at [constant SIZE]: the first opaque column of each
## row of the top-left quarter (rows 0 to 11; the other quarters mirror it).
## Its steps run 6, 3, 2, 1, 1, 2, 3, 6 around each quarter, an even curve;
## every band inside follows it 1 px in (art bible 8.2, no jagged arcs).
const EDGE_24: Array[int] = [9, 6, 4, 3, 2, 2, 1, 1, 1, 0, 0, 0]
## Band of each 1 px layer in from the outline (layer 0 is the outline).
const LAYER_CLASSES: Array[int] = [PX_OUTLINE, PX_RIM, PX_SEPARATOR, PX_GROOVE_OUTER, PX_GROOVE_INNER, PX_INNER_INK]

var _tex: Texture2D
var _key: String = ""
# Layers in from the outline at SIZE, row major; -1 outside (built once).
static var _layers: PackedInt32Array = PackedInt32Array()


func _init() -> void:
	custom_minimum_size = Vector2(SIZE, SIZE)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_refresh()


## The filled arc for [param fraction] as (start, end) angles in radians,
## clockwise from twelve o'clock (Godot's y axis points down).
static func arc_angles(fraction: float) -> Vector2:
	var f: float = clampf(fraction, 0.0, 1.0)
	return Vector2(-PI / 2.0, -PI / 2.0 + TAU * f)


## Where pixel ([param x], [param y]) of a [param s] px badge lies round the
## ring, 0..1 clockwise from twelve o'clock (by the pixel's centre).
static func pixel_fraction(x: int, y: int, s: int = SIZE) -> float:
	var c: float = s / 2.0
	var a: float = atan2(y + 0.5 - c, x + 0.5 - c) - arc_angles(0.0).x
	return fposmod(a, TAU) / TAU


## The class of pixel ([param x], [param y]) of a [param s] px badge (one
## of the PX_ constants), by its centre's distance from the badge centre.
static func pixel_class(x: int, y: int, s: int = SIZE) -> int:
	var c: float = s / 2.0
	var d: Vector2 = Vector2(x + 0.5 - c, y + 0.5 - c)
	if s == SIZE:
		var layer: int = layer_at(x, y)
		if layer < 0:
			return PX_CLEAR
		if layer >= LAYER_CLASSES.size():
			return PX_CENTRE
		var band: int = LAYER_CLASSES[layer]
		if band == PX_RIM:
			return _rim_shade(d)
		return band
	var r: float = d.length() * (SIZE / float(s))
	if r > R_OUTLINE:
		return PX_CLEAR
	if r > R_RIM:
		return PX_OUTLINE
	if r > R_SEPARATOR:
		return _rim_shade(d)
	if r > R_GROOVE_OUTER:
		return PX_SEPARATOR
	if r > R_GROOVE_INNER:
		return PX_GROOVE_OUTER
	if r > R_INNER_INK:
		return PX_GROOVE_INNER
	if r > R_INNER_INK - 1.0:
		return PX_INNER_INK
	return PX_CENTRE


## How many 1 px layers pixel ([param x], [param y]) of the [constant SIZE]
## badge lies in from its outline (0 on the outline), or -1 outside it.
static func layer_at(x: int, y: int) -> int:
	if x < 0 or y < 0 or x >= SIZE or y >= SIZE:
		return -1
	if _layers.is_empty():
		_layers = _build_layers()
	return _layers[y * SIZE + x]


## True when pixel ([param x], [param y]) is inside the [constant SIZE]
## badge's outline ([constant EDGE_24], mirrored into all four quarters).
static func inside(x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= SIZE or y >= SIZE:
		return false
	var half: int = SIZE / 2
	var ry: int = y if y < half else SIZE - 1 - y
	var rx: int = x if x < half else SIZE - 1 - x
	return rx >= EDGE_24[ry]


# Lit from the top left, like the kit's brass caps.
static func _rim_shade(d: Vector2) -> int:
	var lit: float = (-d.x - d.y) / maxf(d.length(), 0.001)
	if lit > 0.8:
		return PX_RIM_LIT
	return PX_RIM if lit > -0.45 else PX_RIM_DARK


# Breadth-first layers in from the outline, 4-connected, so every band is
# one clean pixel thick and steps the way the outline does.
static func _build_layers() -> PackedInt32Array:
	var out := PackedInt32Array()
	out.resize(SIZE * SIZE)
	out.fill(-1)
	var queue: Array[Vector2i] = []
	var steps: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	for y: int in SIZE:
		for x: int in SIZE:
			if not inside(x, y):
				continue
			for st: Vector2i in steps:
				if not inside(x + st.x, y + st.y):
					out[y * SIZE + x] = 0
					queue.append(Vector2i(x, y))
					break
	var head: int = 0
	while head < queue.size():
		var p: Vector2i = queue[head]
		head += 1
		var next: int = out[p.y * SIZE + p.x] + 1
		for st: Vector2i in steps:
			var q: Vector2i = p + st
			if inside(q.x, q.y) and out[q.y * SIZE + q.x] < 0:
				out[q.y * SIZE + q.x] = next
				queue.append(q)
	return out


## True when the groove pixel ([param x], [param y]) is filled at
## [param fraction] (always false for pixels off the groove).
static func is_filled(x: int, y: int, fraction: float, s: int = SIZE) -> bool:
	var k: int = pixel_class(x, y, s)
	if k != PX_GROOVE_OUTER and k != PX_GROOVE_INNER:
		return false
	if fraction >= 1.0:
		return true
	return pixel_fraction(x, y, s) < fraction


## Number of filled groove pixels at [param fraction] (the art only changes
## when this does).
static func filled_count(fraction: float, s: int = SIZE) -> int:
	var n: int = 0
	for y: int in s:
		for x: int in s:
			if is_filled(x, y, fraction, s):
				n += 1
	return n


## The badge as an [param s] px RGBA image at [param fraction], master
## palette only, alpha 0 or 1. [param lit] lights the whole groove in Straw
## over Honey (the level-up flash), so it never borrows the crit colours.
static func image(fraction: float, lit: bool = false, s: int = SIZE) -> Image:
	var img := Image.create_empty(s, s, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y: int in s:
		for x: int in s:
			var k: int = pixel_class(x, y, s)
			var c: Color = Color(0, 0, 0, 0)
			match k:
				PX_OUTLINE, PX_INNER_INK, PX_SEPARATOR:
					c = UiPalette.INK
				PX_RIM_LIT:
					c = UiPalette.SPARK
				PX_RIM:
					c = UiPalette.GOLD
				PX_RIM_DARK:
					c = UiPalette.HEARTH_3
				PX_GROOVE_OUTER:
					if lit or is_filled(x, y, fraction, s):
						c = UiPalette.STRAW
					else:
						c = UiPalette.UMBRA
				PX_GROOVE_INNER:
					if lit or is_filled(x, y, fraction, s):
						c = UiPalette.HONEY
					else:
						c = UiPalette.SOOT
				PX_CENTRE:
					c = UiPalette.SOOT
			if c.a > 0.0:
				img.set_pixel(x, y, c)
	return img


func _refresh() -> void:
	var lit: bool = flash > 0.5
	var key: String = "%d|%d" % [filled_count(progress), int(lit)]
	if key == _key:
		return
	_key = key
	_tex = ImageTexture.create_from_image(image(progress, lit))
	queue_redraw()


func _draw() -> void:
	if _tex != null:
		draw_texture(_tex, Vector2.ZERO)
	# The level in the bible's pixel numerals, on the badge's own grid.
	var text: String = str(level)
	var tsz: Vector2i = PixelNumerals.text_size(text, 1)
	PixelNumerals.draw(self, Vector2((SIZE - tsz.x) / 2, (SIZE - tsz.y) / 2), text, UiPalette.STRAW, 1, UiPalette.INK)
