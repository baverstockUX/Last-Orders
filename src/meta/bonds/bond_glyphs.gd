class_name BondGlyphs
extends RefCounted
## Pixel icons of bonds and keepsakes (art critique round 2): hand-drawn in
## the [PaletteGrid] legend (art bible 4.1 colours, 1 px Ink outline added),
## each keepsake a 3/4 object lit from the top with 3 tones, at two hand-drawn
## sizes: 16 x 16 for the HUD locket, the pause page and review sheets, and
## 12 x 12 for the tavern panels (drawn at whole-number scales there).
## [codeblock]
## var tex: Texture2D = BondGlyphs.texture(&"bone_die")        # 12 px
## var big: Texture2D = BondGlyphs.texture(&"bone_die", 16)
## var pip: Texture2D = BondGlyphs.pip_texture(true)
## [/codeblock]

## Keepsake icons by the [code]icon[/code] field of keepsakes.json, each at
## "16" and "12" px. "travel_light" (no keepsake carried) is a Candle
## feather: travelling light by choice, not a missing item.
const ICONS: Dictionary = {
	&"towel": {
		"16": [
			"................",
			"................",
			".....888888.....",
			"....87777776....",
			".dd877777777dd..",
			".bb666666665bb..",
			"....77777776....",
			"....BBBBBBBB....",
			"....77777776....",
			"....77777776....",
			"....55555555....",
			"....66666665....",
			"....6BBBBBB5....",
			"....66666665....",
			"....6.6.6.6.....",
			"................",
		],
		"12": [
			"............",
			"...888886...",
			".d87777776d.",
			".b66666665b.",
			"...7777776..",
			"...BBBBBBB..",
			"...7777776..",
			"...5555555..",
			"...6BBBBB5..",
			"...6666665..",
			"...6.6.6.6..",
			"............",
		],
	},
	&"whetstone": {
		"16": [
			"................",
			"................",
			"................",
			"................",
			"................",
			"....777777777...",
			"...77888877775..",
			"..7788887777755.",
			".6666666666655..",
			".666566666665...",
			".56666666566....",
			"................",
			"................",
			"................",
			"................",
			"................",
		],
		"12": [
			"............",
			"............",
			"............",
			"....77.777..",
			"..8777777776",
			".87777777766",
			".66666666665",
			".55555555555",
			"............",
			"............",
			"............",
			"............",
		],
	},
	&"bone_die": {
		"16": [
			"................",
			"................",
			"................",
			"......8777......",
			"....77777777....",
			"..77777OO77777..",
			"..557777777766..",
			"..555577776666..",
			"..525555626666..",
			"..555555662666..",
			"..555525666626..",
			"..555555666666..",
			"....55556666....",
			"......5566......",
			"................",
			"................",
		],
		"12": [
			"............",
			"....8777....",
			"..777OO777..",
			".5577777766.",
			".5555776666.",
			".5255566266.",
			".5555566626.",
			".5525566666.",
			"...555666...",
			"....5566....",
			"............",
			"............",
		],
	},
	&"lockpick": {
		"16": [
			"................",
			"................",
			"..6776..........",
			"..7..6..........",
			"..6..5..........",
			"..5665..........",
			"......7.........",
			".......7........",
			"........6.......",
			".........6......",
			".........6......",
			".........5......",
			".........566....",
			"...........6....",
			"................",
			"................",
		],
		"12": [
			"............",
			".676........",
			".7.6........",
			".5665.......",
			"....7.......",
			".....6......",
			"......6.....",
			"......6.....",
			"......566...",
			"........6...",
			"............",
			"............",
		],
	},
	&"tuning_fork": {
		"16": [
			"................",
			"....76..........",
			"....76...6......",
			"....76...76.....",
			"....76...15.....",
			"....76...61.....",
			"....76...15.....",
			"....76...65.....",
			"....7666665.....",
			".....66665......",
			"......75........",
			"......ed........",
			"......ed........",
			"......ed........",
			"......65........",
			"................",
		],
		"12": [
			"............",
			"...76.......",
			"...76..6....",
			"...76..65...",
			"...76..15...",
			"...76..61...",
			"...766665...",
			"....6665....",
			".....ed.....",
			".....ed.....",
			".....65.....",
			"............",
		],
	},
	&"cinder_mitt": {
		"16": [
			"................",
			".......D...E....",
			"......E...D.....",
			".....dc.dc......",
			"...dcdc.dcdc....",
			"...dcdcadcdc....",
			"...dcdadcdcc.dc.",
			"...dadDdddcdccc.",
			"...ddaadddddcc..",
			"...dddddDadc....",
			"...cccccccccc...",
			"...eeeeeeeeee...",
			"...dddddddddd...",
			"................",
			"................",
			"................",
		],
		"12": [
			"....E..D....",
			".....D......",
			"....dcdc....",
			"..dcdcdcd...",
			"..dadDdcd.d.",
			"..ddaaddcdc.",
			"..dddddDdc..",
			"..ccccccccc.",
			"..eeeeeeeee.",
			"..ddddddddd.",
			"............",
			"............",
		],
	},
	&"travel_light": {
		"16": [
			"................",
			"................",
			"...........78...",
			".........7788...",
			"........77886...",
			".......7787.6...",
			"......77876.....",
			".....7787.6.....",
			"......776.......",
			".....786........",
			"....78..........",
			"...7............",
			"................",
			"................",
			"................",
			"................",
		],
		"12": [
			"............",
			"........78..",
			".......786..",
			"......7876..",
			".....786.6..",
			"....786.....",
			"....76......",
			"...78.......",
			"..7.........",
			"............",
			"............",
			"............",
		],
	},
}

## Sizes the keepsake icons come in, px.
const SIZE_BIG: int = 16
const SIZE_SMALL: int = 12

## The tankard pip: a filled one per bond step reached, empty ones after.
## 9 x 9 with its outline: a 5 x 6 Honey body lit on the left, Candle foam,
## an Oak handle with an open loop.
const PIP_FULL: Array = [
	".........",
	".88888...",
	".f8eed...",
	".feeedcc.",
	".feeed.c.",
	".feeed.c.",
	".feeedcc.",
	".ddddd...",
	".........",
]
## Pip size and the gap between pips, px.
const PIP_PX: int = 9
const PIP_GAP: int = 1

static var _cache: Dictionary = {}


## The image of [param rows] in the [PaletteGrid] legend, Ink outlined.
static func image_of(rows: Array) -> Image:
	return PaletteGrid.image(rows)


## The keepsake icon [param id] (an [constant ICONS] key) at [param px]
## (12 or 16), or the travel-light feather for an unknown id. Cached.
static func texture(id: StringName, px: int = SIZE_SMALL) -> Texture2D:
	var key: StringName = id if ICONS.has(id) else &"travel_light"
	var size_key: String = "16" if px >= SIZE_BIG else "12"
	var ck: String = "%s:%s" % [key, size_key]
	if not _cache.has(ck):
		_cache[ck] = ImageTexture.create_from_image(image_of(ICONS[key][size_key]))
	return _cache[ck]


## The icon of keepsake entry [param entry] (keepsakes.json) at [param px],
## or the travel-light feather.
static func keepsake_texture(entry: Dictionary, px: int = SIZE_SMALL) -> Texture2D:
	return texture(StringName(str(entry.get("icon", ""))), px)


## The full tankard pip as an image; the empty one keeps the same silhouette
## in Umbra with a Pewter outline, so the shape never changes between states.
static func pip_image(full: bool) -> Image:
	var img: Image = image_of(PIP_FULL)
	if full:
		return img
	for y: int in img.get_height():
		for x: int in img.get_width():
			var c: Color = img.get_pixel(x, y)
			if c.a > 0.5:
				img.set_pixel(x, y, UiPalette.PEWTER if c.is_equal_approx(PaletteGrid.INK) else UiPalette.UMBRA)  # [lane:screens] Umbra-filled empties read as empty mugs
	return img


## A tankard pip: [param full] for a reached step. Cached.
static func pip_texture(full: bool) -> Texture2D:
	var key: StringName = &"pip_full" if full else &"pip_empty"
	if not _cache.has(key):
		_cache[key] = ImageTexture.create_from_image(pip_image(full))
	return _cache[key]


## Total width of a row of four pips at [param scale], px.
static func pips_width(scale: int = 1) -> int:
	return (4 * PIP_PX + 3 * PIP_GAP) * maxi(1, scale)


## Draws [param step] filled and the rest empty tankards (four in all),
## evenly spaced, in a row centred on [param centre] at whole-number
## [param scale]. [param _gap] is kept for callers and ignored (the gap is
## [constant PIP_GAP]).
static func draw_pips(ci: CanvasItem, centre: Vector2, step: int, scale: int = 1, _gap: int = 1) -> void:
	var s: int = maxi(1, scale)
	var w: int = PIP_PX * s
	var x0: float = roundf(centre.x - float(pips_width(s)) * 0.5)
	var y0: float = roundf(centre.y - float(w) * 0.5)
	for i: int in 4:
		var tex: Texture2D = pip_texture(i < step)
		ci.draw_texture_rect(tex, Rect2(Vector2(x0 + float(i * (w + PIP_GAP * s)), y0), Vector2(w, w)), false)
