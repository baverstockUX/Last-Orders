class_name LuckToken
extends Control
## One Luck slot in the HUD (art bible 7: "Luck tokens as up to 3 small
## horseshoes"; hud-and-menus.md rule 3): a 13 x 12 iron horseshoe at 1x
## (round toe, heels turned in, two nail holes a side), Bone and Pewter lit
## from the top left with a Candle glint, or, for an empty slot, the same
## silhouette as a dark Dusk socket. Filled and empty differ by value, not by
## hue, so they read in greyscale; iron keeps them apart from the gold coin
## and the gold d20 of the Loaded Die relic.
## [codeblock]
## var t := LuckToken.new()
## t.filled = true
## [/codeblock]

## True for a Luck token, false for an empty slot.
var filled: bool = true:
	set(v):
		filled = v
		queue_redraw()

## The token's pixel rows (HudArt.ROW_COLOURS); the empty slot recolours them.
const SHOE: PackedStringArray = [
	"..kkk...kkk..",
	".kwbpk.kbbak.",
	"kbbbpk.kpbbak",
	"kbkbk...kbkak",
	"kbbpk...kpbak",
	"kbkbk...kbkak",
	"kbbbpk.kpbbak",
	".kbbbpkpbbak.",
	".kpbbbbbbbak.",
	"..kppbbbppk..",
	"...kkaaakk...",
	".....kkk.....",
]
## Filled colour to empty-socket colour.
const EMPTY_SWAP: Dictionary = {"w": "a", "b": "d", "p": "d", "a": "u"}

static var _textures: Dictionary = {}


func _init() -> void:
	custom_minimum_size = Vector2(SHOE[0].length(), SHOE.size())
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## The rows of the token, filled or as an empty socket.
static func rows(is_filled: bool) -> PackedStringArray:
	if is_filled:
		return SHOE
	var out := PackedStringArray()
	for r: String in SHOE:
		var s: String = ""
		for ch: String in r:
			s += str(EMPTY_SWAP.get(ch, ch))
		out.append(s)
	return out


## Drops the cached token textures (see [method RollPopup.clear_cache]).
static func clear_cache() -> void:
	_textures.clear()


## The token as a cached texture.
static func texture(is_filled: bool) -> Texture2D:
	if not _textures.has(is_filled):
		_textures[is_filled] = ImageTexture.create_from_image(HudArt.from_rows(rows(is_filled)))
	return _textures[is_filled]


func _draw() -> void:
	draw_texture(texture(filled), Vector2.ZERO)
