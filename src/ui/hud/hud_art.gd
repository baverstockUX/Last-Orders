class_name HudArt
extends RefCounted
## Pixel art for the combat HUD, built at 1x on the 640x360 grid from the UI
## kit's pieces (art bible 7 "HUD visuals"; the kit lives in
## res://assets/art/ui/ and belongs to [UiKit]). Bars are the kit's
## brass-capped bar frames and fills, sliced to any width (caps kept, the
## middle tiled, never stretched) and, for the slim mana bar, to 6 rows.
## Colour variants (boss, colour-blind safe, the low-health beat) are palette
## steps along the art bible's ramps, so every pixel stays on the master
## palette. Images are cached per look and width.
## [codeblock]
## var frame: Texture2D = HudArt.bar_frame(&"hp", 120, false, false)
## var fill: Texture2D = HudArt.bar_fill(&"hp", 120, false, false, 0)
## [/codeblock]

## Bar looks and the kit pieces they are cut from: [frame piece, fill piece].
const BAR_PIECES: Dictionary[StringName, Array] = {
	&"hp": [&"bar-frame_hp", &"bar-fill_hp"],
	&"mana": [&"bar-frame_mana", &"bar-fill_mana"],
	&"boss": [&"bar-frame_hp", &"bar-fill_hp"],
	&"chip": [&"bar-frame_xp", &"bar-fill_xp"],
}

## The Ember ramp, dark to light (art bible 4.1 F1 to F6).
const EMBER_RAMP: Array[Color] = [UiPalette.WINE, UiPalette.BLOOD, UiPalette.EMBER_RED, UiPalette.FLAME, UiPalette.GOLD, UiPalette.SPARK]
## The Stone and night ramp, dark to light (C1 to C6).
const STONE_RAMP: Array[Color] = [UiPalette.DEEP, UiPalette.SLATE, UiPalette.STEEL, UiPalette.DAMP, UiPalette.FROST, UiPalette.ICE]
## The Oak and skin ramp, dark to light (W1 to W6).
const OAK_RAMP: Array[Color] = [UiPalette.CHAR, UiPalette.DARK_OAK, UiPalette.OAK, UiPalette.TAN, UiPalette.HONEY, UiPalette.STRAW]

## Rows of a slim bar (mana, 6 px): the outer Ink rows and four of the
## fill rows (highlight, two body rows, shadow).
const SLIM_ROWS: int = 6

static var _cache: Dictionary = {}


## The smallest rectangle holding every opaque pixel of [param img]
## (an empty rect for a fully clear image).
static func opaque_rect(img: Image) -> Rect2i:
	var used: Rect2i = img.get_used_rect()
	return used


## Source rows for a bar cut from a [param src_h] row piece whose fill sits in
## rows [param inner_y] to [param inner_y] + [param inner_h] - 1: every row
## for a full bar, or for a [param slim] bar the first and last rows (the Ink
## outline) around the top two and bottom two fill rows.
static func bar_rows(src_h: int, inner_y: int, inner_h: int, slim: bool) -> PackedInt32Array:
	var out := PackedInt32Array()
	if not slim or inner_h < 4:
		for y: int in src_h:
			out.append(y)
		return out
	out.append(0)
	out.append(inner_y)
	out.append(inner_y + 1)
	out.append(inner_y + inner_h - 2)
	out.append(inner_y + inner_h - 1)
	out.append(src_h - 1)
	return out


## A copy of [param src] [param width] px wide made of the source rows
## [param rows]: the first [param left] and last [param right] columns are
## kept as they are (the brass caps), the columns between are tiled across
## the middle (wood grain keeps its pixel size; nothing is stretched).
static func compose(src: Image, width: int, left: int, right: int, rows: PackedInt32Array) -> Image:
	var sw: int = src.get_width()
	var mid_src: int = maxi(sw - left - right, 1)
	var w: int = maxi(width, left + right + 1)
	var img := Image.create_empty(w, rows.size(), false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var s: Image = src.duplicate() as Image
	if s.get_format() != Image.FORMAT_RGBA8:
		s.convert(Image.FORMAT_RGBA8)
	for oy: int in rows.size():
		var sy: int = rows[oy]
		img.blit_rect(s, Rect2i(0, sy, left, 1), Vector2i(0, oy))
		img.blit_rect(s, Rect2i(sw - right, sy, right, 1), Vector2i(w - right, oy))
		var x: int = left
		while x < w - right:
			var n: int = mini(mid_src, w - right - x)
			img.blit_rect(s, Rect2i(left, sy, n, 1), Vector2i(x, oy))
			x += n
	return img


## Moves every pixel of [param img] whose colour is on [param ramp] by
## [param steps] along it (clamped at the ends). Other colours are kept.
static func shift(img: Image, ramp: Array[Color], steps: int) -> Image:
	if steps == 0:
		return img
	var out: Image = img.duplicate() as Image
	for y: int in out.get_height():
		for x: int in out.get_width():
			var c: Color = out.get_pixel(x, y)
			if c.a <= 0.0:
				continue
			var i: int = _ramp_index(ramp, c)
			if i >= 0:
				out.set_pixel(x, y, ramp[clampi(i + steps, 0, ramp.size() - 1)])
	return out


## Replaces colours of [param img] by the map [param swaps] (Color to Color,
## exact RGB match). Other colours are kept.
static func swap(img: Image, swaps: Dictionary) -> Image:
	if swaps.is_empty():
		return img
	var out: Image = img.duplicate() as Image
	for y: int in out.get_height():
		for x: int in out.get_width():
			var c: Color = out.get_pixel(x, y)
			if c.a <= 0.0:
				continue
			for k: Variant in swaps:
				if _same(c, k as Color):
					out.set_pixel(x, y, swaps[k] as Color)
					break
	return out


## The fill area of bar look [param look] in its kit piece: x, y, width and
## height of the opaque part of the fill (the frame's caps lie outside it).
static func fill_area(look: StringName) -> Rect2i:
	var fill: Image = _piece_image(BAR_PIECES.get(look, BAR_PIECES[&"hp"])[1])
	var r: Rect2i = opaque_rect(fill)
	if r.size.x <= 0 or r.size.y <= 0:
		return Rect2i(3, 3, maxi(fill.get_width() - 6, 1), maxi(fill.get_height() - 6, 1))
	return r


## Height in px of a bar of look [param look], full or [param slim].
static func bar_height(look: StringName, slim: bool) -> int:
	var area: Rect2i = fill_area(look)
	return bar_rows(_piece_image(BAR_PIECES.get(look, BAR_PIECES[&"hp"])[0]).get_height(), area.position.y, area.size.y, slim).size()


## The rows of a bar of look [param look] that hold the fill, as
## Vector2i(first row, row count) in the composed bar.
static func inner_rows(look: StringName, slim: bool) -> Vector2i:
	var area: Rect2i = fill_area(look)
	if slim and area.size.y >= 4:
		return Vector2i(1, 4)
	return Vector2i(area.position.y, area.size.y)


## Columns left and right of the fill (the caps), as Vector2i(left, right).
static func caps(look: StringName) -> Vector2i:
	var area: Rect2i = fill_area(look)
	var w: int = _piece_image(BAR_PIECES.get(look, BAR_PIECES[&"hp"])[1]).get_width()
	return Vector2i(area.position.x, w - area.position.x - area.size.x)


## The frame of bar look [param look] at [param width] px, full or
## [param slim]; [param safe] is the colour-blind safe palette (a Char
## backing behind the health bar).
static func bar_frame(look: StringName, width: int, slim: bool, safe: bool) -> Texture2D:
	var key: String = "frame|%s|%d|%d|%d" % [look, width, int(slim), int(safe)]
	if _cache.has(key):
		return _cache[key]
	var src: Image = _piece_image(BAR_PIECES.get(look, BAR_PIECES[&"hp"])[0])
	var area: Rect2i = fill_area(look)
	var cap: Vector2i = caps(look)
	var img: Image = compose(src, width, cap.x, cap.y, bar_rows(src.get_height(), area.position.y, area.size.y, slim))
	if safe and (look == &"hp" or look == &"boss"):
		img = swap(img, {UiPalette.WINE: UiPalette.CHAR})
	return _store(key, img)


## The fill of bar look [param look] at [param width] px (the whole bar's
## width: draw only the part you need), full or [param slim]. [param bright]
## steps the colours up the ramp (the low-health beat, a hit flash).
static func bar_fill(look: StringName, width: int, slim: bool, safe: bool, bright: int = 0) -> Texture2D:
	var key: String = "fill|%s|%d|%d|%d|%d" % [look, width, int(slim), int(safe), bright]
	if _cache.has(key):
		return _cache[key]
	var src: Image = _piece_image(BAR_PIECES.get(look, BAR_PIECES[&"hp"])[1])
	var area: Rect2i = fill_area(look)
	var cap: Vector2i = caps(look)
	var frame_h: int = _piece_image(BAR_PIECES.get(look, BAR_PIECES[&"hp"])[0]).get_height()
	var img: Image = compose(src, width, cap.x, cap.y, bar_rows(frame_h, area.position.y, area.size.y, slim))
	match look:
		&"hp":
			img = shift(img, EMBER_RAMP, (2 if safe else 0) + bright)
		&"boss":
			img = shift(img, EMBER_RAMP, 1 + bright)
		&"mana":
			img = shift(img, STONE_RAMP, (1 if safe else 0) + bright)
		&"chip":
			img = shift(img, OAK_RAMP, bright)
	return _store(key, img)


## A 7 x 7 round brass stud (art bible 7: Gold with a Spark highlight, Ink
## outline), or an empty Umbra socket when not [param lit]. Boss phase pips.
static func stud(lit: bool) -> Texture2D:
	var key: String = "stud|%d" % int(lit)
	if _cache.has(key):
		return _cache[key]
	var rows := PackedStringArray(["..kkk..", ".kSGGk.", "kSGGGOk", "kGGGOOk", "kGGOOOk", ".kOOOk.", "..kkk.."])
	if not lit:
		rows = PackedStringArray(["..kkk..", ".kaddk.", "kadduuk", "kdduuuk", "kduuuxk", ".kuuxk.", "..kkk.."])
	return _store(key, from_rows(rows))


## An image from rows of characters, one per pixel ("." clear), coloured by
## [constant ROW_COLOURS].
static func from_rows(rows: PackedStringArray) -> Image:
	var h: int = rows.size()
	var w: int = rows[0].length() if h > 0 else 0
	var img := Image.create_empty(maxi(w, 1), maxi(h, 1), false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y: int in h:
		var row: String = rows[y]
		for x: int in mini(w, row.length()):
			var ch: String = row[x]
			if ROW_COLOURS.has(ch):
				img.set_pixel(x, y, ROW_COLOURS[ch])
	return img


## Characters used by [method from_rows] and the HUD's small hand-placed
## sprites (master palette only).
const ROW_COLOURS: Dictionary = {
	"k": UiPalette.INK, "x": UiPalette.SOOT, "u": UiPalette.UMBRA, "d": UiPalette.DUSK,
	"a": UiPalette.ASH, "p": UiPalette.PEWTER, "b": UiPalette.BONE, "w": UiPalette.CANDLE,
	"c": UiPalette.CHAR, "n": UiPalette.DARK_OAK, "o": UiPalette.OAK, "t": UiPalette.TAN,
	"h": UiPalette.HONEY, "s": UiPalette.STRAW, "F": UiPalette.FLAME, "G": UiPalette.GOLD,
	"S": UiPalette.SPARK, "O": UiPalette.HEARTH_3, "R": UiPalette.EMBER_RED, "r": UiPalette.BLOOD,
}


## Drops every cached image (after the kit's art is reimported).
static func clear_cache() -> void:
	_cache.clear()


static func _store(key: String, img: Image) -> Texture2D:
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


static func _piece_image(piece: StringName) -> Image:
	var key: String = "img|%s" % piece
	if _cache.has(key):
		return _cache[key]
	var img: Image = UiKit.texture(piece).get_image()
	if img == null:
		img = Image.create_empty(24, 10, false, Image.FORMAT_RGBA8)
		img.fill(UiPalette.INK)
	if img.is_compressed():
		img.decompress()
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	_cache[key] = img
	return img


static func _ramp_index(ramp: Array[Color], c: Color) -> int:
	for i: int in ramp.size():
		if _same(c, ramp[i]):
			return i
	return -1


static func _same(a: Color, b: Color) -> bool:
	return a.r8 == b.r8 and a.g8 == b.g8 and a.b8 == b.b8
