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
## "16" and "12" px (art critique rounds 2 and 3 fixes): Mara's towel hangs off
## centre over an Oak rod that runs past it, its back flap shorter; Brenna's
## whetstone is a solid block with both ends cut square, a flat top edge
## with a Bone bevel end to end, a Candle streak in the middle of the top
## face, a Dusk underside along its whole length, and a 3 px leather strap
## (lit edge, hanging tie) set in toward the middle, never at an end where it
## would read as a scroll cap (rounds 5 and 6);
## Ysolde's bone die is a square-cornered cube with Velvet pips (1 top, 2
## right, 3 front); Pip's lockpick is a Honey ring with a round Ink hole (never
## a "+") and a straight 2 px shaft whose one bend is at the tip, which turns
## up in 2 steps, 1 px wider than the shaft, so it reads as a tool and not a
## worm or a key (round 5); Tobin's
## tuning fork has its right tine snapped short on a jagged Candle break; Hal's
## cinder mitt is an oven mitt (thumb lobe, scorched Char tip, quilted cuff)
## with embers rising at staggered heights and an Ash smoke wisp. "travel_light"
## (no keepsake carried) is a soft down feather drifting with Candle motion
## ticks and a Honey shaft: travelling light by choice, not a missing item, and
## never the Blood-Ink Quill's drawing.
const ICONS: Dictionary = {
	&"towel": {
		"16": [
			"................",
			"................",
			".....888888.....",
			".1ddd877776ddd1.",
			".1ccc666665ccc1.",
			"....55555565....",
			"....87777654....",
			"....BBBBBA54....",
			"....87777654....",
			"....87777654....",
			"....BBBBBA54....",
			"....87777644....",
			"....877776......",
			"....666665......",
			"....5,5,5,5.....",
			"................",
		],
		"12": [
			"............",
			"....8888....",
			"1dd877776dd1",
			"1cc66665cc1.",
			"...5555565..",
			"...8777654..",
			"...BBBBA54..",
			"...8777644..",
			"...BBBBA....",
			"...877765...",
			"...5,5,5....",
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
			".7777edc7777777.",
			".6666edc6888666.",
			".6666dcb6666665.",
			".5555dcb5555555.",
			".4444cba4444444.",
			"......b.........",
			".....b..........",
			"................",
			"................",
			"................",
			"................",
		],
		"12": [
			"............",
			"............",
			"............",
			".77edc77777.",
			".66edc68866.",
			".66dcb66665.",
			".55cba55555.",
			".44cba44444.",
			"....b.......",
			"...b........",
			"............",
			"............",
		],
	},

	&"bone_die": {
		"16": [
			"................",
			"................",
			".....88888888...",
			"....8888OO887...",
			"...88888888876..",
			"..888888888766..",
			".7777777776666..",
			".7OO7777775O66..",
			".7OO7777775O66..",
			".7777OO777566O6.",
			".7777OO777566O6.",
			".77777777OO566..",
			".77777777OO566..",
			".7777777775665..",
			"..777777775,....",
			"................",
		],
		"12": [
			"............",
			"....88888...",
			"...88OO887..",
			"..88888886..",
			".777777756..",
			".OO77775O6..",
			".7777O75666.",
			".77777OO56..",
			".7777777565.",
			"..77777755..",
			"............",
			"............",
		],
	},
	&"lockpick": {
		"16": [
			"................",
			"................",
			"................",
			"................",
			"................",
			".............7..",
			"..eeee......765.",
			".ef11e666666665.",
			".ec11c55555555..",
			"..cccc..........",
			"................",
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
			".........7..",
			"..ee....765.",
			".e11e666665.",
			".c11c55555..",
			"..cc........",
			"............",
			"............",
			"............",
			"............",
		],
	},

	&"tuning_fork": {
		"16": [
			"................",
			"....76..........",
			"....76..........",
			"....76..........",
			"....76....8.....",
			"....76...87.....",
			"....76...76.....",
			"....76...76.....",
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
			"...76.......",
			"...76...8...",
			"...76..87...",
			"...76..76...",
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
			",,,,,,,D,,,,,,,,",
			",,,,,5,,,,,,,,,,",
			",,,,,,5,,,E,,,,,",
			"................",
			"......aaDaa.....",
			".....abbbbba....",
			".....bccccdb....",
			"..ee1cdeddddc...",
			".edd1deddddcc...",
			".edd1dddddddc...",
			"..edd1ddddddc...",
			"...edd1dddddc...",
			".....edddddc....",
			"....feefeefe....",
			"....deedeede....",
			"................",
		],
		"12": [
			",,,,,,,,E,,,",
			",,,5,,,,,,,,",
			"....,5,.....",
			".....aDaa...",
			"....abbbba..",
			".ee1cccccc..",
			"edd1deddc...",
			"edd1dddddc..",
			".edd1ddddc..",
			"..eddddddc..",
			"...feefeef..",
			"...deedeed..",
		],
	},

	&"travel_light": {
		"16": [
			"................",
			"................",
			"..788...........",
			".78887..........",
			".788887.....,,,,",
			"..7e8887....,8,,",
			"..78e8887...,,,,",
			"...78e8876..,,8,",
			"....78e8876.,,,,",
			".....78e876.....",
			"......77e76.....",
			".......76e6.....",
			".........6e.....",
			"..........e.....",
			"...........e....",
			"................",
		],
		"12": [
			"............",
			".788........",
			".78887......",
			"..7e887.,8,,",
			"..78e887,,,,",
			"...78e876,8,",
			"....77e76,,,",
			".....76e6...",
			".......6e...",
			"........e...",
			"............",
			"............",
		],
	},
}

## Sizes the keepsake icons come in, px.
const SIZE_BIG: int = 16
const SIZE_SMALL: int = 12

## The tankard pip: a filled one per bond step reached, empty ones after.
## 9 x 9 with its outline: a 5 x 6 Honey body lit on the left, a domed Candle
## foam head with one pixel spilling over the lip, an Oak handle with an open
## loop.
const PIP_FULL: Array = [
	".........",
	"..888....",
	".88888...",
	".f888dcc.",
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
## in Dusk with a Pewter outline, so the shape never changes between states.
static func pip_image(full: bool) -> Image:
	var img: Image = image_of(PIP_FULL)
	if full:
		return img
	for y: int in img.get_height():
		for x: int in img.get_width():
			var c: Color = img.get_pixel(x, y)
			if c.a > 0.5:
				img.set_pixel(x, y, UiPalette.PEWTER if c.is_equal_approx(PaletteGrid.INK) else UiPalette.DUSK)  # [lane:screens] filled empties read as empty mugs; Dusk, not Umbra (icons round 3: Umbra read as a hole at 1x)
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
