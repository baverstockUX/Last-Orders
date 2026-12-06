@tool
class_name D20Glyph
extends Control
## A face-on d20 drawn in code (art bible 7 "The d20"): hexagonal outline,
## point up, a central triangular face bearing the numeral and six facets in
## three tones, 1 px Ink outline. The body is rasterised as pixel art at
## game-pixel scale (cached per size, look, squash and flash): stepped
## edges, facet lines in the material's darkest tone, a rim light along the
## top edges and a glint on the upper facet; the numeral is text at full
## resolution. Every vertex lands on a whole pixel.
##
## Looks: [code]&"bone"[/code] (checks and swings), [code]&"crit"[/code]
## (Gold and Spark, natural 20), [code]&"fumble"[/code] (Pewter and Ash with a
## crack), [code]&"dropped"[/code] (the greyed die of advantage),
## [code]&"velvet"[/code] (Ysolde's Fortune die), [code]&"hollow"[/code]
## (an empty Luck pip). Set [member face] to 0 to hide the numeral.
## [codeblock]
## var die := D20Glyph.new()
## die.die_size = 64
## die.face = 17
## [/codeblock]

## Edge length of the square the die fills, in viewport px (16, 32 or 64).
@export var die_size: int = 32:
	set(v):
		die_size = maxi(v, 6)
		custom_minimum_size = Vector2(die_size, die_size)
		queue_redraw()
## The numeral on the central face (0 hides it).
@export var face: int = 20:
	set(v):
		face = v
		queue_redraw()
## Colour set; see the class description.
@export var look: StringName = &"bone":
	set(v):
		look = v
		queue_redraw()
## Pixels the die is squashed by (landing squash, art bible 7 UI motion).
var squash_px: int = 0:
	set(v):
		squash_px = v
		queue_redraw()
## A one-frame Candle flash over the face (numeral reveal).
var flash: bool = false:
	set(v):
		flash = v
		queue_redraw()
## Font size of the numeral; 0 picks one from [member die_size].
var numeral_size: int = 0

## Smallest die that shows its numeral: below this the face is too small
## for a 10 px numeral (hud-and-menus.md: nothing under 10 px is drawn).
const MIN_NUMERAL_DIE: int = 16

const LOOKS: Dictionary[StringName, Array] = {
	# light, mid, dark, face, numeral
	&"bone": [UiPalette.CANDLE, UiPalette.BONE, UiPalette.PEWTER, UiPalette.CANDLE, UiPalette.SOOT],
	&"crit": [UiPalette.SPARK, UiPalette.GOLD, UiPalette.HEARTH_3, UiPalette.SPARK, UiPalette.CHAR],
	&"fumble": [UiPalette.PEWTER, UiPalette.ASH, UiPalette.DUSK, UiPalette.PEWTER, UiPalette.INK],
	&"dropped": [UiPalette.ASH, UiPalette.DUSK, UiPalette.UMBRA, UiPalette.DUSK, UiPalette.BONE],
	&"velvet": [Color("#8E2C6E"), Color("#631C55"), Color("#3A1238"), Color("#8E2C6E"), UiPalette.GOLD],
	&"hollow": [UiPalette.UMBRA, UiPalette.SOOT, UiPalette.INK, UiPalette.SOOT, UiPalette.ASH],
}


func _init() -> void:
	custom_minimum_size = Vector2(die_size, die_size)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## The six hexagon corners for a die of size [param s] squashed by [param sq]
## px, whole pixels only (top, upper right, lower right, bottom, lower left,
## upper left).
static func hex_points(s: int, sq: int = 0) -> PackedVector2Array:
	var top: int = sq
	var h: int = s - 1 - top
	var q: int = floori(h / 4.0)
	var w: int = s - 1
	var mid: int = floori(w / 2.0)
	return PackedVector2Array([
		Vector2(mid, top), Vector2(w, top + q), Vector2(w, top + h - q),
		Vector2(mid, top + h), Vector2(0, top + h - q), Vector2(0, top + q),
	])


## The central face triangle (point up) for a die of size [param s].
static func face_points(s: int, sq: int = 0) -> PackedVector2Array:
	var hex: PackedVector2Array = hex_points(s, sq)
	var top: float = hex[0].y
	var h: float = hex[3].y - top
	var w: float = s - 1
	return PackedVector2Array([
		Vector2(floorf(w / 2.0), top + floorf(h * 0.22)),
		Vector2(floorf(w * 0.84), top + floorf(h * 0.70)),
		Vector2(ceilf(w * 0.16), top + floorf(h * 0.70)),
	])


## Pixel tones per look: top-right facet, top-left facet, side facets,
## bottom facets, facet lines, rim light (or transparent for none), glint.
## Master palette only, except Ysolde's Velvet die (art bible 4.2, 7).
const TONES: Dictionary[StringName, Array] = {
	&"bone": [UiPalette.CANDLE, UiPalette.BONE, UiPalette.BONE, UiPalette.PEWTER, UiPalette.ASH, UiPalette.CANDLE, UiPalette.CANDLE],
	&"crit": [UiPalette.SPARK, UiPalette.SPARK, UiPalette.GOLD, UiPalette.FLAME, UiPalette.OAK, UiPalette.CANDLE, UiPalette.CANDLE],
	&"fumble": [UiPalette.PEWTER, UiPalette.PEWTER, UiPalette.ASH, UiPalette.DUSK, UiPalette.UMBRA, Color(0, 0, 0, 0), UiPalette.BONE],
	&"dropped": [UiPalette.ASH, UiPalette.ASH, UiPalette.DUSK, UiPalette.UMBRA, UiPalette.SOOT, Color(0, 0, 0, 0), UiPalette.PEWTER],
	&"velvet": [Color("#8E2C6E"), Color("#8E2C6E"), Color("#631C55"), Color("#3A1238"), Color("#1A0B1E"), Color("#C04F8A"), Color("#F08CB4")],
	&"hollow": [UiPalette.UMBRA, UiPalette.UMBRA, UiPalette.SOOT, UiPalette.INK, UiPalette.INK, Color(0, 0, 0, 0), UiPalette.DUSK],
}

static var _bodies: Dictionary = {}


func _draw() -> void:
	draw_texture(body_texture(die_size, look, squash_px, flash), Vector2.ZERO)
	if face > 0 and die_size >= MIN_NUMERAL_DIE:
		var colours: Array = LOOKS.get(look, LOOKS[&"bone"])
		_draw_numeral(face_points(die_size, squash_px), colours[4])


## The die body for size [param s], [param p_look], squash [param sq] and
## [param p_flash] as a cached texture.
static func body_texture(s: int, p_look: StringName, sq: int = 0, p_flash: bool = false) -> Texture2D:
	var key: String = "%d|%s|%d|%d" % [s, p_look, sq, int(p_flash)]
	if _bodies.has(key):
		return _bodies[key]
	var tex := ImageTexture.create_from_image(body_image(s, p_look, sq, p_flash))
	_bodies[key] = tex
	return tex


## The die body as pixel art (an [s] x [s] RGBA [Image], palette colours
## only, alpha 0 or 1): facets filled by the pixel-centre rule, facet lines
## and the Ink outline traced through whole pixels, a rim light inside the
## top edges, a glint on the upper facet, a crack on a fumble.
static func body_image(s: int, p_look: StringName, sq: int = 0, p_flash: bool = false) -> Image:
	var size_px: int = maxi(s, 6)
	var tones: Array = TONES.get(p_look, TONES[&"bone"])
	var colours: Array = LOOKS.get(p_look, LOOKS[&"bone"])
	var hex: PackedVector2Array = hex_points(size_px, sq)
	var tri: PackedVector2Array = face_points(size_px, sq)
	var img := Image.create_empty(size_px, size_px, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var facets: Array = [
		[PackedVector2Array([hex[0], hex[1], tri[1], tri[0]]), tones[0]],
		[PackedVector2Array([hex[0], tri[0], tri[2], hex[5]]), tones[1]],
		[PackedVector2Array([hex[1], hex[2], tri[1]]), tones[2]],
		[PackedVector2Array([hex[5], tri[2], hex[4]]), tones[2]],
		[PackedVector2Array([hex[2], hex[3], tri[1]]), tones[3]],
		[PackedVector2Array([hex[3], hex[4], tri[2], tri[1]]), tones[3]],
		[tri, UiPalette.CANDLE if p_flash else colours[3]],
	]
	for y: int in size_px:
		for x: int in size_px:
			var pt := Vector2(x, y)
			if not Geometry2D.is_point_in_polygon(pt, hex) and not _on_outline(pt, hex):
				continue
			var c: Color = tones[3]
			for f: Array in facets:
				if Geometry2D.is_point_in_polygon(pt, f[0]):
					c = f[1]
			img.set_pixel(x, y, c)
	if size_px >= 12:
		var edge: Color = tones[4]
		for e: Array in [[tri[0], tri[1]], [tri[1], tri[2]], [tri[2], tri[0]], [hex[0], tri[0]], [hex[1], tri[1]],
				[hex[2], tri[1]], [hex[3], tri[1]], [hex[4], tri[2]], [hex[5], tri[2]]]:
			for p: Vector2i in line_pixels(Vector2i(e[0]), Vector2i(e[1])):
				img.set_pixelv(p, edge)
	# Rim light: one pixel inside the two upper edges.
	var rim: Color = tones[5]
	if rim.a > 0.0 and size_px >= 12:
		for e: Array in [[hex[5], hex[0]], [hex[0], hex[1]]]:
			for p: Vector2i in line_pixels(Vector2i(e[0]), Vector2i(e[1])):
				var q := Vector2i(p.x, p.y + 1)
				if q.y < size_px and img.get_pixelv(q).a > 0.0 and img.get_pixelv(q) != tones[4]:
					img.set_pixelv(q, rim)
	# The Ink outline through the hexagon's whole-pixel corners.
	for i: int in 6:
		for p: Vector2i in line_pixels(Vector2i(hex[i]), Vector2i(hex[(i + 1) % 6])):
			img.set_pixelv(p, UiPalette.INK)
	# A glint on the upper right facet, near the top corner.
	if size_px >= 14:
		var g := Vector2i(int(hex[0].x) + maxi(2, floori(size_px / 8.0)), int(hex[0].y) + maxi(3, floori(size_px / 7.0)))
		var glints: Array[Vector2i] = [g]
		if size_px >= 32:
			glints.append(g + Vector2i(1, 0))
		for p: Vector2i in glints:
			if p.x < size_px and p.y < size_px and img.get_pixelv(p) == tones[0]:
				img.set_pixelv(p, tones[6])
	if p_look == &"fumble":
		var pts: Array[Vector2i] = [
			Vector2i(floori(size_px * 0.3), floori(size_px * 0.18)), Vector2i(floori(size_px * 0.45), floori(size_px * 0.42)),
			Vector2i(floori(size_px * 0.38), floori(size_px * 0.55)), Vector2i(floori(size_px * 0.58), floori(size_px * 0.86)),
		]
		for i: int in pts.size() - 1:
			for p: Vector2i in line_pixels(pts[i], pts[i + 1]):
				if img.get_pixelv(p).a > 0.0:
					img.set_pixelv(p, UiPalette.INK)
	return img


## Whole pixels on the line from [param a] to [param b] (Bresenham), both
## ends included.
static func line_pixels(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var dx: int = absi(b.x - a.x)
	var dy: int = -absi(b.y - a.y)
	var sx: int = 1 if a.x < b.x else -1
	var sy: int = 1 if a.y < b.y else -1
	var err: int = dx + dy
	var p: Vector2i = a
	while true:
		out.append(p)
		if p == b:
			break
		var e2: int = 2 * err
		if e2 >= dy:
			err += dy
			p.x += sx
		if e2 <= dx:
			err += dx
			p.y += sy
	return out


static func _on_outline(pt: Vector2, hex: PackedVector2Array) -> bool:
	for i: int in 6:
		var a: Vector2 = hex[i]
		var b: Vector2 = hex[(i + 1) % 6]
		if Geometry2D.get_closest_point_to_segment(pt, a, b).distance_to(pt) < 0.5:
			return true
	return false


func _draw_numeral(tri: PackedVector2Array, colour: Color) -> void:
	var font: Font = get_theme_default_font()
	var px: int = numeral_size if numeral_size > 0 else numeral_size_for(die_size)
	var text: String = str(face)
	var text_size: Vector2 = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px)
	var cx: float = tri[0].x + 0.5
	var cy: float = (tri[0].y + tri[1].y * 2.0) / 3.0 + 1.0
	var pos := Vector2(roundf(cx - text_size.x / 2.0), roundf(cy + font.get_ascent(px) / 2.0 - 1.0))
	# A halo in the face colour keeps facet lines from cutting through the
	# digits; at full resolution those crossings were the die's noisiest detail.
	var face_col: Color = UiPalette.CANDLE if flash else (LOOKS.get(look, LOOKS[&"bone"]) as Array)[3]
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, maxi(2, floori(px / 8.0)), face_col)
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, colour)


## Numeral font size for a die of [param die_px]: a third of the die, never
## under [constant UiThemeBuilder.MIN_FONT_SIZE].
static func numeral_size_for(die_px: int) -> int:
	return maxi(UiThemeBuilder.MIN_FONT_SIZE, floori(die_px * 0.36))
