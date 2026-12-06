class_name StatIcons
extends RefCounted
## The four stat icons as 16 x 16 pixel art (art bible 4.3 and 7: fist,
## feather, eye and tankard; 1 px Ink outline, at most 8 colours, master
## palette only). Each icon carries its stat colour (Might Flame, Finesse
## Frost, Wits Arcane, Charm Honey), so a Training card can keep the plain
## Common frame and still read by stat. Rows are authored as characters
## below so no source file is needed; textures are built once and cached.
## [codeblock]
## slot_icon.texture = StatIcons.texture(&"might")
## [/codeblock]

## Icon edge in game px.
const SIZE: int = 16

## Character to colour ("." is transparent).
const COLOURS: Dictionary[String, Color] = {
	"k": UiPalette.INK, "w": UiPalette.CANDLE, "b": UiPalette.BONE,
	"F": UiPalette.FLAME, "R": UiPalette.EMBER_RED, "G": UiPalette.GOLD,
	"i": UiPalette.ICE, "f": UiPalette.FROST, "d": UiPalette.DAMP,
	"A": UiPalette.ARCANE_LIGHT, "a": UiPalette.ARCANE,
	"h": UiPalette.HONEY, "t": UiPalette.STRAW, "T": UiPalette.TAN, "o": UiPalette.OAK,
}

const ROWS: Dictionary[StringName, Array] = {
	&"might": [
		"................",
		"................",
		"..kkkkkkkkkkk...",
		".kGGkGGkGGkGGk..",
		".kFFkFFkFFkFFk..",
		".kFFkFFkFFkFFk..",
		".kRFkRFkRFkRFk..",
		".kkkkkkkkkkkkk..",
		"kGGGGGGGkFFFFFk.",
		"kFFFFFFFFkFFFRk.",
		".kRRRRRRRkFFFRk.",
		"..kkkkkkkkFFRk..",
		"...kFFFFFFFFRk..",
		"...kRRRRRRRRRk..",
		"...kkkkkkkkkkk..",
		"................",
	],
	&"finesse": [
		"...........kkkk.",
		".........kkiiffk",
		"........kiiiwfdk",
		".......kiiiwffdk",
		"......kiiiwffdk.",
		".....kkiiwffdk..",
		"....kfkkwffdk...",
		"....kiiwffdkk...",
		"...kiiwffddk....",
		"...kiwffddk.....",
		"..kfwfddkk......",
		"..kwkddk........",
		".kwkkk..........",
		"kwk.............",
		"kk..............",
		"................",
	],
	&"wits": [
		"................",
		"................",
		"................",
		".....kkkkkk.....",
		"...kkbbbbbbkk...",
		"..kbbbkkkkbbbk..",
		".kbbbkAAAakbbbk.",
		"kbbbkAAkkaakbbbk",
		"kbbbkAAkkaakbbbk",
		".kbbbkaaaakbbbk.",
		"..kbbbkkkkbbbk..",
		"...kkbbbbbbkk...",
		".....kkkkkk.....",
		"................",
		"................",
		"................",
	],
	&"charm": [
		"................",
		"..kkkkkkkkk.....",
		".kwwwwwwwwwk....",
		".kwwbwwwbwwk....",
		"..kkkkkkkkk.....",
		"..khhthhhTkkkk..",
		"..kooooooookTTk.",
		"..khhthhhhTk.kTk",
		"..khhthhhhTk.kTk",
		"..khhthhhhTk.kTk",
		"..kooooooookTTk.",
		"..khhthhhhTkkk..",
		"..khhhhhhhTk....",
		"..kTTTTTTTTk....",
		"...kkkkkkkk.....",
		"................",
	],
}

static var _cache: Dictionary[StringName, Texture2D] = {}


## The icon of [param stat] (&"might", &"finesse", &"wits", &"charm") as a
## texture, or null for an unknown stat.
static func texture(stat: StringName) -> Texture2D:
	if _cache.has(stat):
		return _cache[stat]
	var img: Image = image(stat)
	if img == null:
		return null
	var tex := ImageTexture.create_from_image(img)
	_cache[stat] = tex
	return tex


## The icon of [param stat] as a 16 x 16 RGBA image (null when unknown).
static func image(stat: StringName) -> Image:
	if not ROWS.has(stat):
		return null
	var rows: Array = ROWS[stat]
	var img: Image = Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y: int in mini(rows.size(), SIZE):
		var row: String = rows[y]
		for x: int in mini(row.length(), SIZE):
			var ch: String = row[x]
			if ch != "." and COLOURS.has(ch):
				img.set_pixel(x, y, COLOURS[ch])
	return img
