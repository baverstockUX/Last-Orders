class_name BondGlyphs
extends RefCounted
## Pixel icons of bonds and keepsakes, authored as character rows in the
## [PixelIcon] palette (art bible 4.1 colours, 1 px Ink outline, 12 x 12 for
## keepsakes as on the HUD glyphs, 8 x 8 for the tankard pips).
## [codeblock]
## var tex: Texture2D = BondGlyphs.texture(&"bone_die")
## var pip: Texture2D = BondGlyphs.pip_texture(true)
## [/codeblock]

## Keepsake icons by the [code]icon[/code] field of keepsakes.json.
const ICONS: Dictionary = {
	&"towel": [
		"............",
		".kkkkkkkkkk.",
		".kbbbbbbbbk.",
		".kbbbbbbbak.",
		".kRRRRRRRrk.",
		".kbbbbbbbak.",
		".kbbbbbbbak.",
		".kRRRRRRRrk.",
		".kbbbbbbbak.",
		".kkkkkkkkkk.",
		".kbk.kbk.kb.",
		"..k...k...k.",
	],
	&"whetstone": [
		"..........S.",
		".........SwS",
		"..........S.",
		"............",
		"..kkkkkkkk..",
		".kppppppppk.",
		"kpsssssssspk",
		"kssssssssssk",
		"kaaaaaaaaaak",
		".kaaaaaaaak.",
		"..kkkkkkkk..",
		"............",
	],
	&"bone_die": [
		"............",
		".kkkkkkkkkk.",
		".kbbbbbbbak.",
		".kbrrbbbbak.",
		".kbrrbbbbak.",
		".kbbbrrbbak.",
		".kbbbrrbbak.",
		".kbbbbbrrak.",
		".kbbbbbrrak.",
		".kaaaaaaaak.",
		".kkkkkkkkkk.",
		"............",
	],
	&"lockpick": [
		"........kkk.",
		".......kssk.",
		"........kssk",
		".......ksk..",
		"......ksk...",
		".....ksk....",
		"....ksk.....",
		"..kkkkk.....",
		".kooook.....",
		".kohook.....",
		".kooonk.....",
		"..kkkk......",
	],
	&"tuning_fork": [
		"............",
		"..kk....kk..",
		".kpwk..kpwk.",
		".kppk..kpkk.",
		".kppk..kkpk.",
		".kppk..kppk.",
		".kpppkkpppk.",
		"..kppppppk..",
		"...kkppkk...",
		"....kppk....",
		"....kppk....",
		".....kk.....",
	],
	&"cinder_mitt": [
		"....kkkk..S.",
		"...kooook.F.",
		"..koooooak..",
		"..koooooak.S",
		"kkkoooooak..",
		"koookoooak..",
		"kooookooak..",
		".koooooonk..",
		"..koooonnk..",
		"..kHHHHHHk..",
		"..kOOOOOOk..",
		"...kkkkkk...",
	],
	&"travel_light": [
		"............",
		"....aaaa....",
		"...a....a...",
		"..a......a..",
		".a........a.",
		".a........a.",
		".a........a.",
		".a........a.",
		"..a......a..",
		"...a....a...",
		"....aaaa....",
		"............",
	],
}

## The tankard pip: a filled one per bond step reached, empty ones after.
const PIP_FULL: Array = [
	".wwww...",
	"wwwwwwk.",
	"khhhhkkk",
	"khGhhk.k",
	"khGhhk.k",
	"khhhhkkk",
	"kOOOOk..",
	".kkkk...",
]
const PIP_EMPTY: Array = [
	".aaaa...",
	"a....aa.",
	"axxxxaaa",
	"axxxxa.a",
	"axxxxa.a",
	"axxxxaaa",
	"axxxxa..",
	".aaaa...",
]

static var _cache: Dictionary = {}


## The image of [param rows] in the [PixelIcon] palette.
static func image_of(rows: Array) -> Image:
	var h: int = rows.size()
	var w: int = 0
	for r: Variant in rows:
		w = maxi(w, str(r).length())
	var img: Image = Image.create_empty(maxi(w, 1), maxi(h, 1), false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y: int in h:
		var row: String = rows[y]
		for x: int in row.length():
			var c: Variant = PixelIcon.COLOURS.get(row[x])
			if c is Color:
				img.set_pixel(x, y, c)
	return img


## The keepsake icon [param id] (an [constant ICONS] key), or the
## travel-light ring for an unknown id. Cached.
static func texture(id: StringName) -> Texture2D:
	var key: StringName = id if ICONS.has(id) else &"travel_light"
	if not _cache.has(key):
		_cache[key] = ImageTexture.create_from_image(image_of(ICONS[key]))
	return _cache[key]


## The icon of keepsake entry [param entry] (keepsakes.json), or the travel-light ring.
static func keepsake_texture(entry: Dictionary) -> Texture2D:
	return texture(StringName(str(entry.get("icon", ""))))


## A tankard pip: [param full] for a reached step. Cached.
static func pip_texture(full: bool) -> Texture2D:
	var key: StringName = &"pip_full" if full else &"pip_empty"
	if not _cache.has(key):
		_cache[key] = ImageTexture.create_from_image(image_of(PIP_FULL if full else PIP_EMPTY))
	return _cache[key]


## Draws [param step] filled and the rest empty tankards (four in all) in a
## row centred on [param centre] at whole-number [param scale].
static func draw_pips(ci: CanvasItem, centre: Vector2, step: int, scale: int = 1, gap: int = 1) -> void:
	var s: int = maxi(1, scale)
	var w: int = 8 * s
	var total: int = 4 * w + 3 * gap * s
	var x0: float = roundf(centre.x - float(total) * 0.5)
	var y0: float = roundf(centre.y - 4.0 * float(s))
	for i: int in 4:
		var tex: Texture2D = pip_texture(i < step)
		ci.draw_texture_rect(tex, Rect2(Vector2(x0 + float(i * (w + gap * s)), y0), Vector2(w, 8 * s)), false)
