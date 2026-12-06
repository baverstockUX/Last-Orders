class_name HudArt
extends RefCounted
## Pixel art for the combat HUD at 1x on the 640x360 grid (art bible 7 "HUD
## visuals" and "Feedback VFX"). The pieces are hand-placed PNGs in
## res://assets/art/hud/ and res://assets/art/vfx/:
## - bars: an oak frame (Tan lit top, Oak face, Dark oak underside) with
##   mirrored brass caps, an Ink backing with a 1 px Wine lip, and an Ember
##   red fill with a Flame top row and a Blood bottom row (the GDD's 3:1 bar
##   contrast, hud-and-menus.md rule 1); the slim mana bar keeps its Tan lip;
##   the damage trail is Oak.
## - the save card (a chamfered oak tag with wide oak ends for brass studs),
##   its 2 px tick and cross, the crit star and the LEVEL UP chevron, the
##   small stat icons for modifier tags, and the crit starburst strip.
## Bars are cut to any width (caps kept, the middle tiled, never stretched).
## Colour variants (colour-blind safe, the low-health beat, the Candle hit
## flash) are palette steps or swaps, so every pixel stays on the master
## palette. Images are cached per look and width.
## [codeblock]
## var frame: Texture2D = HudArt.bar_frame(&"hp", 120, false, false)
## var fill: Texture2D = HudArt.bar_fill(&"hp", 120, false, false, 0)
## [/codeblock]

## Folder of the HUD's own pixel art.
const ART_DIR: String = "res://assets/art/hud/"
## The crit starburst strip (art bible 7: 48 x 48, 7 frames at 40 ms).
const CRIT_STRIP: String = "res://assets/art/vfx/vfx_hit-spark_crit_strip07.png"
## Crit starburst frame size and count.
const CRIT_FRAME_PX: int = 48
const CRIT_FRAMES: int = 7

## Bar pieces per look and cut: [frame file, fill file]. The slim cut (6 px)
## is the mana bar's; the full cut (10 px) the health and boss bars'.
const BAR_PIECES: Dictionary[StringName, Array] = {
	&"hp": ["ui_hud-bar-frame_hp_24x10", "ui_hud-bar-fill_hp_24x10"],
	&"boss": ["ui_hud-bar-frame_hp_24x10", "ui_hud-bar-fill_hp_24x10"],
	&"mana": ["ui_hud-bar-frame_mana_24x6", "ui_hud-bar-fill_mana_24x6"],
	&"chip": ["ui_hud-bar-frame_hp_24x10", "ui_hud-bar-fill_chip_24x10"],
}
const SLIM_PIECES: Dictionary[StringName, Array] = {
	&"mana": ["ui_hud-bar-frame_mana_24x6", "ui_hud-bar-fill_mana_24x6"],
	&"chip": ["ui_hud-bar-frame_mana_24x6", "ui_hud-bar-fill_chip_24x6"],
}
## Columns of each brass cap in the bar pieces.
const CAP_PX: int = 3

## The Ember ramp, dark to light (art bible 4.1 F1 to F6).
const EMBER_RAMP: Array[Color] = [UiPalette.WINE, UiPalette.BLOOD, UiPalette.EMBER_RED, UiPalette.FLAME, UiPalette.GOLD, UiPalette.SPARK]
## The Stone and night ramp, dark to light (C1 to C6).
const STONE_RAMP: Array[Color] = [UiPalette.DEEP, UiPalette.SLATE, UiPalette.STEEL, UiPalette.DAMP, UiPalette.FROST, UiPalette.ICE]
## The Oak and skin ramp, dark to light (W1 to W6).
const OAK_RAMP: Array[Color] = [UiPalette.CHAR, UiPalette.DARK_OAK, UiPalette.OAK, UiPalette.TAN, UiPalette.HONEY, UiPalette.STRAW]

## Rows of the slim (mana) bar.
const SLIM_ROWS: int = 6

static var _cache: Dictionary = {}


## The smallest rectangle holding every opaque pixel of [param img]
## (an empty rect for a fully clear image).
static func opaque_rect(img: Image) -> Rect2i:
	return img.get_used_rect()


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


## Every row index of an image [param h] rows tall (for [method compose]).
static func all_rows(h: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	for y: int in h:
		out.append(y)
	return out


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


## Every opaque pixel of [param img] in [param colour] (the 1-frame Candle
## hit flash, art bible 4.1).
static func solid(img: Image, colour: Color) -> Image:
	var out: Image = img.duplicate() as Image
	for y: int in out.get_height():
		for x: int in out.get_width():
			if out.get_pixel(x, y).a > 0.0:
				out.set_pixel(x, y, colour)
	return out


## The fill area of bar look [param look] (full or [param slim]): x, y,
## width and height of the opaque part of its fill piece.
static func fill_area(look: StringName, slim: bool = false) -> Rect2i:
	var fill: Image = _piece_image(_pieces(look, slim)[1])
	var r: Rect2i = opaque_rect(fill)
	if r.size.x <= 0 or r.size.y <= 0:
		return Rect2i(CAP_PX, 2, maxi(fill.get_width() - CAP_PX * 2, 1), maxi(fill.get_height() - 4, 1))
	return r


## Height in px of a bar of look [param look], full or [param slim]
## (hud-and-menus.md rule 2: health 10, mana 6).
static func bar_height(look: StringName, slim: bool) -> int:
	return _piece_image(_pieces(look, slim)[0]).get_height()


## The rows of a bar of look [param look] that hold the fill, as
## Vector2i(first row, row count).
static func inner_rows(look: StringName, slim: bool) -> Vector2i:
	var area: Rect2i = fill_area(look, slim)
	return Vector2i(area.position.y, area.size.y)


## Columns left and right of the fill (the caps), as Vector2i(left, right).
static func caps(look: StringName, slim: bool = false) -> Vector2i:
	var area: Rect2i = fill_area(look, slim)
	var w: int = _piece_image(_pieces(look, slim)[1]).get_width()
	return Vector2i(area.position.x, w - area.position.x - area.size.x)


## The frame of bar look [param look] at [param width] px, full or
## [param slim]; [param safe] is the colour-blind safe palette (a Char lip
## behind the health bar instead of Wine).
static func bar_frame(look: StringName, width: int, slim: bool, safe: bool) -> Texture2D:
	var key: String = "frame|%s|%d|%d|%d" % [look, width, int(slim), int(safe)]
	if _cache.has(key):
		return _cache[key]
	var src: Image = _piece_image(_pieces(look, slim)[0])
	var img: Image = compose(src, width, CAP_PX, CAP_PX, all_rows(src.get_height()))
	if safe and (look == &"hp" or look == &"boss"):
		img = swap(img, {UiPalette.WINE: UiPalette.CHAR})
	return _store(key, img)


## The fill of bar look [param look] at [param width] px (the whole bar's
## width: draw only the part you need), full or [param slim].
## [param bright] steps the colours up the ramp (the low-health beat);
## [param flash] draws every fill pixel Candle (the hit and phase flash).
## Health and boss bars share one fill (decision 3, round 3).
static func bar_fill(look: StringName, width: int, slim: bool, safe: bool, bright: int = 0, flash: bool = false) -> Texture2D:
	var key: String = "fill|%s|%d|%d|%d|%d|%d" % [look, width, int(slim), int(safe), bright, int(flash)]
	if _cache.has(key):
		return _cache[key]
	var src: Image = _piece_image(_pieces(look, slim)[1])
	var img: Image = compose(src, width, CAP_PX, CAP_PX, all_rows(src.get_height()))
	if flash:
		img = solid(img, UiPalette.CANDLE)
	else:
		match look:
			&"hp", &"boss":
				img = shift(img, EMBER_RAMP, (1 if safe else 0) + bright)
			&"mana":
				img = shift(img, STONE_RAMP, (1 if safe else 0) + bright)
			&"chip":
				img = shift(img, OAK_RAMP, bright)
	return _store(key, img)


## One of the HUD's still sprites by file stem (for example
## [code]"icon_crit-star_16x16"[/code]), with optional colour [param swaps]
## (Color to Color) for the colour-blind palette or Reduce flashing.
static func sprite(stem: String, swaps: Dictionary = {}) -> Texture2D:
	var key: String = "sprite|%s|%s" % [stem, str(swaps)]
	if _cache.has(key):
		return _cache[key]
	return _store(key, swap(_piece_image(stem), swaps))


## The save card's 9-slice (the oak tag with wide oak ends), margins 5, 3,
## 5, 3 like its art.
static func card_style() -> StyleBoxTexture:
	var key: String = "card_style"
	if _cache.has(key):
		return _cache[key]
	var sb := StyleBoxTexture.new()
	sb.texture = sprite("ui_hud-card-save_normal_24x16")
	sb.texture_margin_left = 5
	sb.texture_margin_right = 5
	sb.texture_margin_top = 3
	sb.texture_margin_bottom = 3
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	_cache[key] = sb
	return sb


## Frame [param frame] (0 to [constant CRIT_FRAMES] - 1) of the crit
## starburst strip. [param no_flash] (Reduce flashing) draws its Candle
## pixels in Spark.
static func crit_frame(frame: int, no_flash: bool = false) -> Texture2D:
	var f: int = clampi(frame, 0, CRIT_FRAMES - 1)
	var key: String = "crit|%d|%d" % [f, int(no_flash)]
	if _cache.has(key):
		return _cache[key]
	var strip: Image = _image_at(CRIT_STRIP)
	var img: Image = strip.get_region(Rect2i(f * CRIT_FRAME_PX, 0, CRIT_FRAME_PX, CRIT_FRAME_PX))
	if no_flash:
		img = swap(img, {UiPalette.CANDLE: UiPalette.SPARK})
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


## A 3 x 3 brass stud for the ends of the save card (art bible 7 panels:
## Gold with a Spark pixel, a Hearth shade at the lower right).
static func card_stud() -> Texture2D:
	var key: String = "card_stud"
	if _cache.has(key):
		return _cache[key]
	return _store(key, from_rows(PackedStringArray(["SGG", "GGG", "GGO"])))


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


static func _pieces(look: StringName, slim: bool) -> Array:
	if slim:
		return SLIM_PIECES.get(look, SLIM_PIECES[&"mana"])
	return BAR_PIECES.get(look, BAR_PIECES[&"hp"])


static func _piece_image(stem: String) -> Image:
	return _image_at(ART_DIR + stem + ".png")


static func _image_at(path: String) -> Image:
	var key: String = "img|%s" % path
	if _cache.has(key):
		return _cache[key]
	var tex: Texture2D = load(path) as Texture2D if ResourceLoader.exists(path) else null
	var img: Image = tex.get_image() if tex != null else null
	if img == null:
		push_warning("HudArt: missing %s" % path)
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
