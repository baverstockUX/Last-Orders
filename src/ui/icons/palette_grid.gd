class_name PaletteGrid
extends RefCounted
## Hand-drawn pixel art authored as character rows in the art bible 4.1
## master palette, with the 1 px Ink outer outline added for you (art bible
## 8.2). The legend matches the relic icon grids (tools/builds/relic_icons.py
## and assets/art/icons/_wip/scripts/grid.py), so one artist's grid reads the
## same in Python and GDScript:
## [codeblock]
## 1-8  N1 Ink .. N8 Candle        a-f  W1 Char .. W6 Straw
## A-F  F1 Wine .. F6 Spark        g-l  C1 Deep .. C6 Ice
## m n o  L1 Moss dark, L2, L3     p q r  A1 Arcane deep, A2, A3
## G-L  H1 .. H6 Hearthlight       M-R  V1 .. V6 Velvet
## [/codeblock]
## [code].[/code] is clear and turns Ink where it touches a filled pixel (4
## neighbours) when [param outline] is on; [code],[/code] is clear and never
## outlined (a hole or gap that must stay open). [param extra] adds or
## overrides characters, for example [code]{"X": family_colour}[/code].
## [codeblock]
## var img: Image = PaletteGrid.image(["..66..", ".6776.", "..66.."])
## var tex: ImageTexture = PaletteGrid.texture(rows, true, {"X": colour})
## [/codeblock]

const LEGEND: Dictionary = {
	"1": Color("#0E0A12"), "2": Color("#1C1622"), "3": Color("#2E2536"), "4": Color("#463B4F"),
	"5": Color("#6A5E6E"), "6": Color("#988C94"), "7": Color("#CBBFB8"), "8": Color("#F4EDE1"),
	"a": Color("#3A1F1A"), "b": Color("#5C3324"), "c": Color("#85502F"), "d": Color("#B07444"),
	"e": Color("#D9A066"), "f": Color("#F2CF8C"),
	"A": Color("#4A1420"), "B": Color("#7A1F2B"), "C": Color("#B3322F"), "D": Color("#E0602F"),
	"E": Color("#F7A13B"), "F": Color("#FFE27A"),
	"g": Color("#142033"), "h": Color("#1F3550"), "i": Color("#2F5470"), "j": Color("#4C7F94"),
	"k": Color("#7FB3B8"), "l": Color("#C2E3DC"),
	"m": Color("#25381F"), "n": Color("#4F6B2E"), "o": Color("#94B04A"),
	"p": Color("#3D2459"), "q": Color("#6B3F8C"), "r": Color("#A574C9"),
	"G": Color("#2A140F"), "H": Color("#5E2A12"), "I": Color("#A84A18"), "J": Color("#E07B23"),
	"K": Color("#FFB54D"), "L": Color("#FFE8B0"),
	"M": Color("#1A0B1E"), "N": Color("#3A1238"), "O": Color("#631C55"), "P": Color("#8E2C6E"),
	"Q": Color("#C04F8A"), "R": Color("#F08CB4"),
}
const INK := Color("#0E0A12")
const _N4: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]


## The image of [param rows] (width of the longest row), outlined in Ink when
## [param outline] is on. Unknown characters are left clear.
static func image(rows: Array, outline: bool = true, extra: Dictionary = {}) -> Image:
	var h: int = maxi(rows.size(), 1)
	var w: int = 1
	for r: Variant in rows:
		w = maxi(w, str(r).length())
	var img: Image = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var filled: Dictionary = {}
	for y: int in rows.size():
		var row: String = str(rows[y])
		for x: int in row.length():
			var ch: String = row[x]
			var c: Variant = extra.get(ch, LEGEND.get(ch))
			if c is Color:
				img.set_pixel(x, y, c)
				filled[Vector2i(x, y)] = true
	if outline:
		for y: int in h:
			var row: String = str(rows[y]) if y < rows.size() else ""
			for x: int in w:
				var ch: String = row[x] if x < row.length() else "."
				if ch != "." or filled.has(Vector2i(x, y)):
					continue
				for d: Vector2i in _N4:
					if filled.has(Vector2i(x, y) + d):
						img.set_pixel(x, y, INK)
						break
	return img


## [method image] as a texture.
static func texture(rows: Array, outline: bool = true, extra: Dictionary = {}) -> ImageTexture:
	return ImageTexture.create_from_image(image(rows, outline, extra))


## Copies the opaque pixels of [param src] onto [param dst] at [param at]
## (alpha is 0 or 255 in every source, so this is a plain overwrite).
static func stamp(dst: Image, src: Image, at: Vector2i) -> void:
	for y: int in src.get_height():
		for x: int in src.get_width():
			var c: Color = src.get_pixel(x, y)
			var p: Vector2i = at + Vector2i(x, y)
			if c.a > 0.5 and p.x >= 0 and p.y >= 0 and p.x < dst.get_width() and p.y < dst.get_height():
				dst.set_pixel(p.x, p.y, c)
