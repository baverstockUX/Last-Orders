@tool
class_name D20Glyph
extends Control
## A face-on d20 (art bible 7 "The d20"): hexagonal outline, point up, a
## central triangular face bearing the numeral and six facets in three
## tones, 1 px Ink outline. At the bible's sizes (16, 32 and 64 px) the body
## is a hand-painted sprite from res://assets/art/ui/dice/
## (assets/art/ui/_source/paint_dice.py); any other size is rasterised as
## pixel art in code with the same tones. The numeral is the bible's 5 x 7
## bitmap set ([PixelNumerals]) at 1x, or 2x on a 64 px die, outlined in
## the face colour so facet lines never cut a digit.
##
## Whole pixels only: the landing squash drops rows from the die's straight
## sides (it never scales), the numeral flash lays a Candle face over the
## die for one frame, and if a parent scales or turns the die by a
## fraction, [method _draw] undoes the fraction so the die is always drawn
## at a whole-number scale, upright, on the pixel grid.
##
## Looks: [code]&"bone"[/code] (checks and swings: Bone with Soot numerals),
## [code]&"crit"[/code] (Gold and Spark, natural 20), [code]&"fumble"[/code]
## (Pewter and Ash with a crack), [code]&"dropped"[/code] (the greyed die of
## advantage), [code]&"velvet"[/code] (Ysolde's Fortune die: Velvet with Gold
## numerals), [code]&"hollow"[/code] (an empty Luck pip). Set [member face]
## to 0 to hide the numeral.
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
## Sets the numeral's scale: 0 picks it from [member die_size] (2x on a
## 64 px die, else 1x); otherwise a font-like size, 12 px per step
## (24 gives 2x).
var numeral_size: int = 0

## Sizes painted as sprites (art bible 7), and where they live.
const SPRITE_SIZES: Array[int] = [16, 32, 64]
const SPRITE_DIR: String = "res://assets/art/ui/dice/"
## The central face of each sprite size: its top and bottom rows (the
## painter's triangle; one pixel across per two rows).
const SPRITE_FACE: Dictionary = {16: [3, 11], 32: [6, 24], 64: [11, 49]}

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
	if not _snap_transform():
		return
	draw_texture(body_texture(die_size, look, squash_px, flash), Vector2.ZERO)
	if face > 0 and die_size >= MIN_NUMERAL_DIE:
		var colours: Array = LOOKS.get(look, LOOKS[&"bone"])
		_draw_numeral(colours[4])


# Draws in a frame whose net scale is a whole number and unrotated, on whole
# pixels, whatever a parent tween does; false when the die is scaled below
# half size (it is not drawn then).
func _snap_transform() -> bool:
	var g: Transform2D = get_global_transform()
	var sc: Vector2 = g.get_scale()
	var k := Vector2(roundf(absf(sc.x)), roundf(absf(sc.y)))
	if k.x < 1.0 or k.y < 1.0:
		return false
	var whole := Transform2D(0.0, k, 0.0, g.origin.round())
	if not g.is_equal_approx(whole):
		draw_set_transform_matrix(g.affine_inverse() * whole)
	return true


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
	var sprite: Image = sprite_image(s, p_look)
	if sprite != null:
		var body: Image = squashed(sprite, sq)
		if p_flash:
			var mask: Image = sprite_image(s, &"face-mask")
			if mask != null:
				var m: Image = squashed(mask, sq)
				body.blend_rect(m, Rect2i(Vector2i.ZERO, m.get_size()), Vector2i.ZERO)
		return body
	return raster_image(s, p_look, sq, p_flash)


## The painted sprite of [param p_look] (or &"face-mask") at size
## [param s] as an RGBA8 image, or null when that size or look has none.
static func sprite_image(s: int, p_look: StringName) -> Image:
	if not SPRITE_SIZES.has(s):
		return null
	var path: String = "%sui_d20_%s_%dx%d.png" % [SPRITE_DIR, p_look, s, s]
	if not ResourceLoader.exists(path):
		return null
	var tex: Texture2D = load(path) as Texture2D
	if tex == null:
		return null
	var img: Image = tex.get_image()
	if img == null:
		return null
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	return img


## [param img] squashed by [param sq] px: that many rows taken out of the
## middle of the die's straight sides, the rest moved down so the die still
## stands on its bottom row. Same size as [param img]; whole pixels only.
static func squashed(img: Image, sq: int) -> Image:
	var s: int = img.get_height()
	var w: int = img.get_width()
	var out := Image.create_empty(w, s, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	sq = clampi(sq, 0, maxi((s >> 1) - 2, 0))
	var drop: Dictionary = {}
	var mid: int = s >> 1
	for i: int in sq:
		# alternate either side of the middle row: mid, mid - 1, mid + 1, ...
		var off: int = ((i + 1) >> 1) * (1 if i % 2 == 1 else -1)
		drop[mid - 1 + off] = true
	var y_out: int = sq
	for y: int in s:
		if drop.has(y):
			continue
		out.blit_rect(img, Rect2i(0, y, w, 1), Vector2i(0, y_out))
		y_out += 1
	return out


## The die body rasterised in code (for sizes with no sprite): an [s] x [s]
## RGBA [Image], palette colours only, alpha 0 or 1.
static func raster_image(s: int, p_look: StringName, sq: int = 0, p_flash: bool = false) -> Image:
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


func _draw_numeral(colour: Color) -> void:
	var text: String = str(face)
	var k: int = numeral_scale()
	var box: Vector2i = PixelNumerals.text_size(text, k)
	var rows: Vector2i = face_rows(die_size, squash_px)
	var y0: int = maxi(rows.x, rows.y - box.y - k)
	var x0: int = (die_size - box.x + 1) >> 1
	var face_col: Color = UiPalette.CANDLE if flash else (LOOKS.get(look, LOOKS[&"bone"]) as Array)[3]
	PixelNumerals.draw(self, Vector2(x0, y0), text, colour, k, face_col)


## The numeral's whole-pixel scale: from [member numeral_size] when set,
## else 2x on a 64 px die and 1x below.
func numeral_scale() -> int:
	if numeral_size > 0:
		return clampi(roundi(numeral_size / 12.0), 1, 3)
	return 2 if die_size >= 64 else 1


## Top and bottom rows of the central face for a die of size [param s]
## squashed by [param sq] px.
static func face_rows(s: int, sq: int = 0) -> Vector2i:
	if SPRITE_FACE.has(s):
		var r: Array = SPRITE_FACE[s]
		return Vector2i(int(r[0]) + sq, int(r[1]))
	var tri: PackedVector2Array = face_points(s, sq)
	return Vector2i(int(tri[0].y), int(tri[1].y))


## The font size a numeral had for a die of [param die_px] before the bitmap
## numerals (a third of the die, never under
## [constant UiThemeBuilder.MIN_FONT_SIZE]); layouts that size text beside a
## die still use it.
static func numeral_size_for(die_px: int) -> int:
	return maxi(UiThemeBuilder.MIN_FONT_SIZE, floori(die_px * 0.36))
