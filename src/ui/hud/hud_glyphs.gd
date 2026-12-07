class_name HudGlyphs
extends RefCounted
## The HUD's 12 px status and spell glyphs (art bible 7: 1 px Ink outline,
## master palette only), authored as rows of characters like [PixelIcon]'s
## and sharing its character to colour map. A glyph can be drawn lit, dimmed
## (every colour dropped to the neutral ramp: a spell that cannot be cast)
## or as a solid Candle shape (the one-off ready glint).
## [codeblock]
## var tex: Texture2D = HudGlyphs.texture(&"shield")
## var off: Texture2D = HudGlyphs.texture(&"flame", HudGlyphs.DIM)
## [/codeblock]

## Glyph edge in px.
const SIZE: int = 12
## Looks of [method texture].
const LIT: int = 0
const DIM: int = 1
const SOLID: int = 2

const GLYPHS: Dictionary = {
	# Ward: a brass-rimmed shield.
	&"shield": [
		"............",
		".kkkkkkkkkk.",
		".ktttttthhk.",
		".kthhhhhhOk.",
		".kthhtthhOk.",
		".kthhtthhOk.",
		".kthhhhhhOk.",
		"..kthhhhOk..",
		"..kthhhhOk..",
		"...kthhOk...",
		"....kOOk....",
		".....kk.....",
	],
	# Mana Tonic: a droplet with a rising chevron.
	&"regen": [
		".....kk.....",
		"....kiik....",
		"....kifk....",
		"...kiffdk...",
		"...kfikdk...",
		"..kfikikdk..",
		"..kfkfdkdk..",
		"..kffikddk..",
		"..kfikikdk..",
		"..kdkddkdk..",
		"...kddddk...",
		"....kkkk....",
	],
	# Tipsy: a foaming tankard.
	&"tankard": [
		"............",
		"..kkkkkk....",
		".kwwbwwwk...",
		".kbwwwbwkk..",
		".khhhhhOkok.",
		".khthhhOk.ok",
		".khthhhOk.ok",
		".khthhhOk.ok",
		".khthhhOkok.",
		".khhhhhOkk..",
		".kOOOOOOk...",
		"..kkkkkk....",
	],
	# Firebolt.
	&"flame": [
		".....k......",
		"....kFk.....",
		"....kFFk....",
		"...kFGFk.k..",
		"..kFGGFkkFk.",
		"..kFGSGFFFk.",
		".kFGSSGGFFk.",
		".kFGSwSGFRk.",
		".kRGSwSGFRk.",
		"..kRGSSGRk..",
		"...kRRRRk...",
		"....kkkk....",
	],
	# Frost Nova: a six-point frost star.
	&"frost": [
		".....kk.....",
		".kk.kiik.kk.",
		"kifkkifkkfik",
		".kfikifkifk.",
		"..kfiiiifk..",
		"kkkiiwwiikkk",
		"kkkiiwwiikkk",
		"..kfiiiifk..",
		".kfikifkifk.",
		"kifkkifkkfik",
		".kk.kiik.kk.",
		".....kk.....",
	],
	# Blink: a step through the air.
	&"blink": [
		"............",
		"..kk....kk..",
		".kAAk..kLLk.",
		".kAAkkkLLLk.",
		"..kAAkLLLk..",
		"...kAkLLk...",
		"..kAAkLLLk..",
		".kAAkkkLLLk.",
		".kAAk..kLLk.",
		"..kk....kk..",
		"............",
		"............",
	],
	# Any other spell: a four-point spark.
	&"spark": [
		".....kk.....",
		"....kSSk....",
		"....kSSk....",
		"...kSwwSk...",
		".kkSwwwwSkk.",
		"kSSwwwwwwSSk",
		"kSSwwwwwwSSk",
		".kkSwwwwSkk.",
		"...kSwwSk...",
		"....kSSk....",
		"....kSSk....",
		".....kk.....",
	],
}

## Colours of this file's own characters (the rest are [constant PixelIcon.COLOURS]).
const EXTRA_COLOURS: Dictionary = {"A": UiPalette.ARCANE, "L": UiPalette.ARCANE_LIGHT}
## The neutral ramp a dimmed glyph is drawn on, dark to light.
const DIM_RAMP: Array[Color] = [UiPalette.SOOT, UiPalette.UMBRA, UiPalette.DUSK, UiPalette.ASH]

static var _cache: Dictionary = {}


## True when [param id] is a glyph this file draws.
static func has(id: StringName) -> bool:
	return GLYPHS.has(id)


## The palette colour of glyph character [param ch] (transparent for ".").
static func colour_of(ch: String) -> Color:
	if EXTRA_COLOURS.has(ch):
		return EXTRA_COLOURS[ch]
	var c: Variant = PixelIcon.COLOURS.get(ch)
	return c if c is Color else Color(0, 0, 0, 0)


## The step of [constant DIM_RAMP] standing in for [param c] on a dimmed
## glyph: darker colours take darker steps, so the shape still reads.
static func dimmed(c: Color) -> Color:
	var lum: float = UiPalette.luminance(c)
	if lum < 0.08:
		return DIM_RAMP[1]
	if lum < 0.35:
		return DIM_RAMP[2]
	return DIM_RAMP[3]


## Glyph [param id] as an image in [param look] ([constant LIT],
## [constant DIM] or [constant SOLID]); unknown ids draw the spark. The Ink
## outline is kept in every look.
static func image(id: StringName, look: int = LIT) -> Image:
	var rows: Array = GLYPHS.get(id, GLYPHS[&"spark"])
	var img := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y: int in mini(SIZE, rows.size()):
		var row: String = rows[y]
		for x: int in mini(SIZE, row.length()):
			var ch: String = row[x]
			if ch == ".":
				continue
			var c: Color = colour_of(ch)
			if ch != "k":
				match look:
					DIM:
						c = dimmed(c)
					SOLID:
						c = UiPalette.CANDLE
			img.set_pixel(x, y, c)
	return img


## Glyph [param id] in [param look] as a cached texture.
static func texture(id: StringName, look: int = LIT) -> Texture2D:
	var key: String = "%s|%d" % [id, look]
	if not _cache.has(key):
		_cache[key] = ImageTexture.create_from_image(image(id, look))
	return _cache[key]


## Drops the cached textures (the HUD calls it as its room closes).
static func clear_cache() -> void:
	_cache.clear()
