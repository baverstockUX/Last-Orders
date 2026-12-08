@tool
class_name PixelNumerals
extends RefCounted
## Characters: 0-9 + - x / % and space. 5 x 7 px glyphs, 1 px gap, 1 px Ink outline included in sizes.
##
## The bible's custom bitmap numerals (art-bible.md section 7, typography
## table): damage numbers, die faces and any number that must sit on the
## art pixel grid whatever the font switch says. Glyphs are hand drawn on a
## 5 x 7 grid with 2 px upright stems and 1 px bars, so they stay readable at
## 1x inside their Ink outline. The outline is the 8-way grow of the fill, so
## a whole string reads as one dark slug with Candle (or any fill) inside.
##
## Sizes are in game pixels at the 640 x 360 grid: a string of n glyphs is
## (6n + 1) x 9 at scale 1, and every size is multiplied by the integer
## [param scale] (1x normal numbers, 2x crits and the 64 px die).
## [codeblock]
## PixelNumerals.draw(self, Vector2(4, 4), "-12", UiPalette.EMBER_RED)
## var tex: ImageTexture = PixelNumerals.make_texture("20", UiPalette.GOLD, 2)
## [/codeblock]
## "X", "*" and the multiplication sign map to "x". Any other character
## draws as a space.

## Glyph cell width and height in game pixels (fill only, no outline).
const GLYPH_W: int = 5
const GLYPH_H: int = 7
## Empty columns between two glyph cells (filled by the shared outline).
const GAP: int = 1
## Outline thickness around the whole string.
const OUTLINE: int = 1

## Mask values in [method mask].
const EMPTY: int = 0
const EDGE: int = 1
const FILL: int = 2

## Hand-drawn glyph rows, 7 per glyph, "#" is fill.
const GLYPHS: Dictionary = {
	"0": [".###.", "##.##", "##.##", "##.##", "##.##", "##.##", ".###."],
	"1": ["..##.", ".###.", "..##.", "..##.", "..##.", "..##.", "..##."],  # [lane:combat] art round 5: no foot serif
	"2": [".###.", "##.##", "...##", "..##.", ".##..", "##...", "#####"],
	"3": [".###.", "##.##", "...##", "..##.", "...##", "##.##", ".###."],
	"4": ["##.##", "##.##", "##.##", "#####", "...##", "...##", "...##"],
	"5": ["#####", "##...", "####.", "...##", "...##", "##.##", ".###."],
	"6": [".###.", "##...", "##...", "####.", "##.##", "##.##", ".###."],
	"7": ["#####", "...##", "...##", "..##.", "..##.", ".##..", ".##.."],
	"8": [".###.", "##.##", "##.##", ".###.", "##.##", "##.##", ".###."],
	"9": [".###.", "##.##", "##.##", ".####", "...##", "...##", ".###."],
	"+": [".....", "..#..", "..#..", "#####", "..#..", "..#..", "....."],
	"-": [".....", ".....", ".....", "#####", ".....", ".....", "....."],
	"x": [".....", ".....", "##.##", ".###.", "..#..", ".###.", "##.##"],
	"/": ["...##", "...##", "..##.", "..##.", ".##..", ".##..", "##..."],
	"%": ["##..#", "##.##", "..##.", "..#..", ".##..", "##.##", "#..##"],
	" ": [".....", ".....", ".....", ".....", ".....", ".....", "....."],
}

const _ALIASES: Dictionary = {"X": "x", "*": "x", "×": "x"}

## Built masks keyed by text, so per-frame [method draw] calls stay cheap.
static var _mask_cache: Dictionary = {}


## The glyph key [param ch] draws as: itself, its alias, or a space.
static func glyph_for(ch: String) -> String:
	if GLYPHS.has(ch):
		return ch
	return String(_ALIASES.get(ch, " "))


## True when every character of [param text] has a glyph of its own (or an
## alias); false when some would fall back to a space.
static func supports(text: String) -> bool:
	for i: int in text.length():
		var ch: String = text[i]
		if not GLYPHS.has(ch) and not _ALIASES.has(ch):
			return false
	return true


## Size of [param text] in game pixels at integer [param scale], outline
## included: ((6n + 1) x 9) times scale. Empty text is Vector2i.ZERO.
static func text_size(text: String, scale: int = 1) -> Vector2i:
	if text.is_empty():
		return Vector2i.ZERO
	var s: int = maxi(1, scale)
	var n: int = text.length()
	var w: int = n * GLYPH_W + (n - 1) * GAP + OUTLINE * 2
	var h: int = GLYPH_H + OUTLINE * 2
	return Vector2i(w * s, h * s)


## The 1x mask of [param text]: one byte per pixel, row major, sized
## [code]text_size(text, 1)[/code]; [constant EMPTY], [constant EDGE]
## (outline) or [constant FILL].
static func mask(text: String) -> PackedByteArray:
	if _mask_cache.has(text):
		return _mask_cache[text]
	var size: Vector2i = text_size(text, 1)
	var out := PackedByteArray()
	out.resize(size.x * size.y)
	out.fill(EMPTY)
	if text.is_empty():
		return out
	for i: int in text.length():
		var rows: Array = GLYPHS[glyph_for(text[i])]
		var ox: int = OUTLINE + i * (GLYPH_W + GAP)
		for gy: int in GLYPH_H:
			var row: String = rows[gy]
			for gx: int in GLYPH_W:
				if row[gx] == "#":
					out[(OUTLINE + gy) * size.x + ox + gx] = FILL
	# Outline: every empty pixel touching a fill pixel in any of 8 directions.
	var grown: PackedByteArray = out.duplicate()
	for y: int in size.y:
		for x: int in size.x:
			if out[y * size.x + x] != EMPTY:
				continue
			var touches: bool = false
			for dy: int in range(-1, 2):
				for dx: int in range(-1, 2):
					var nx: int = x + dx
					var ny: int = y + dy
					if nx < 0 or ny < 0 or nx >= size.x or ny >= size.y:
						continue
					if out[ny * size.x + nx] == FILL:
						touches = true
			if touches:
				grown[y * size.x + x] = EDGE
	if _mask_cache.size() > 256:
		_mask_cache.clear()
	_mask_cache[text] = grown
	return grown


## Draws [param text] with its top-left corner at [param top_left] (rounded
## to whole pixels) inside [param ci]'s draw call, each glyph pixel a
## [param scale] x [param scale] square. Call from [method CanvasItem._draw].
## Horizontal runs are merged so a string costs a few dozen rects.
static func draw(ci: CanvasItem, top_left: Vector2, text: String, fill: Color, scale: int = 1, outline: Color = Color.BLACK) -> void:
	if text.is_empty() or ci == null:
		return
	var s: int = maxi(1, scale)
	var size: Vector2i = text_size(text, 1)
	var m: PackedByteArray = mask(text)
	var origin := Vector2(roundf(top_left.x), roundf(top_left.y))
	for y: int in size.y:
		var x: int = 0
		while x < size.x:
			var v: int = m[y * size.x + x]
			if v == EMPTY:
				x += 1
				continue
			var run: int = 1
			while x + run < size.x and m[y * size.x + x + run] == v:
				run += 1
			var col: Color = fill if v == FILL else outline
			ci.draw_rect(Rect2(origin + Vector2(x * s, y * s), Vector2(run * s, s)), col)
			x += run


## [param text] baked into an RGBA8 texture at integer [param scale]: fill
## and outline fully opaque, the rest fully transparent. Show it with
## nearest filtering at a whole-pixel position.
static func make_texture(text: String, fill: Color, scale: int = 1, outline: Color = Color.BLACK) -> ImageTexture:
	var s: int = maxi(1, scale)
	var size1: Vector2i = text_size(text, 1)
	var img: Image = Image.create_empty(maxi(1, size1.x * s), maxi(1, size1.y * s), false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	if not text.is_empty():
		var m: PackedByteArray = mask(text)
		var f := Color(fill, 1.0)
		var o := Color(outline, 1.0)
		for y: int in size1.y:
			for x: int in size1.x:
				var v: int = m[y * size1.x + x]
				if v == EMPTY:
					continue
				img.fill_rect(Rect2i(x * s, y * s, s, s), f if v == FILL else o)
	return ImageTexture.create_from_image(img)
