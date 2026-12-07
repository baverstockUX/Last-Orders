class_name StakesIcons
extends RefCounted
## The House Stakes wager glyphs (design/gdd/scorecard/house-stakes.md): 12 x 12
## pixel icons in the art bible palette, authored as character rows with
## the same colour key as [PixelIcon] (1 px Ink outline). Ids the board
## shares with the kit (crown, coin, heart) come from [PixelIcon] itself.
##
## Usage:
## [codeblock]
## var tex: Texture2D = StakesIcons.texture(&"hearth")
## [/codeblock]

const ICONS: Dictionary = {
	&"champion": [
		"............",
		".kkkkkkkkkk.",
		".kGGGGGGGGk.",
		".kGRRRRRRGk.",
		".kGRRwRRRGk.",
		".kGRwwwRRGk.",
		".kGRRwRRrGk.",
		".kGRRRRRrGk.",
		"..kGRRRrGk..",
		"...kGRrGk...",
		"....kGGk....",
		".....kk.....",
	],
	&"escort": [
		"kkkkk.......",
		"kpppk.kkkkkk",
		"kpspk.kGGGGk",
		"kpspk.kGRRGk",
		".kpk..kGRwGk",
		"..k...kGRRGk",
		"......kGRrGk",
		"......kGRrGk",
		".......kGGk.",
		"........kk..",
		"............",
		"............",
	],
	&"hide": [
		"............",
		".kkk....kkk.",
		"ksssk..ksssk",
		"ksissk.ksssk",
		"ksisssksssak",
		"ksssssssssak",
		".ksssssssak.",
		"..ksssssak..",
		"...ksssak...",
		"....ksak....",
		".....kk.....",
		"............",
	],
	&"hearth": [
		".....k......",
		"....kik.....",
		"....kiik....",
		"...kfiik....",
		"...kfiiik...",
		"..kffiiik...",
		"..kfdfiifk..",
		".kfddffiifk.",
		".kfddddffik.",
		".kfdddddfik.",
		"..kkddddkk..",
		"....kkkk....",
	],
	&"broth": [
		"....w..w....",
		"...w..w.....",
		"....w..w....",
		"............",
		"kkkkkkkkkkkk",
		"kttttttttttk",
		"kohhhhhhhhok",
		".kooooooook.",
		"..kooooook..",
		"...knnnnk...",
		"..kkkkkkkk..",
		"............",
	],
	&"purse": [
		"....kkkk....",
		"...kttttk...",
		"....kkkk....",
		"...kooook...",
		"..koooooook.",
		".kooookGGkk.",
		".kooookGSGk.",
		".koooookGGk.",
		".knooooookk.",
		"..knnnnnk...",
		"...kkkkk....",
		"............",
	],
	&"omen": [
		"............",
		"..kkkkkkkk..",
		".kppppppppk.",
		"kppkkkkkkppk",
		"kpk......kpk",
		"kpk......kpk",
		"kpk......kpk",
		"kpk......kpk",
		"kak......kak",
		"kak......kak",
		"kkk......kkk",
		"............",
	],
	&"cut": [
		"..........kk",
		".........ksk",
		"........kssk",
		".......kssk.",
		"......kssk..",
		".....kssk...",
		"....kssk....",
		"...kbsk.....",
		"..knnk......",
		".knnk.......",
		"knnk........",
		"kkk.........",
	],
}


## The glyph [param id] as an image: one of [constant ICONS], else a
## [PixelIcon] id; null when neither knows it.
static func image(id: StringName) -> Image:
	if not ICONS.has(id):
		return PixelIcon.make_image(id)
	var rows: Array = ICONS[id]
	var h: int = rows.size()
	var w: int = str(rows[0]).length()
	var img: Image = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y: int in h:
		var row: String = rows[y]
		for x: int in mini(w, row.length()):
			var ch: String = row[x]
			if ch != "." and PixelIcon.COLOURS.has(ch):
				img.set_pixel(x, y, PixelIcon.COLOURS[ch])
	return img


## The glyph [param id] as a texture (null when unknown).
static func texture(id: StringName) -> ImageTexture:
	var img: Image = image(id)
	return ImageTexture.create_from_image(img) if img != null else null


## A [TextureRect] showing glyph [param id] at whole-pixel [param scale].
static func rect(id: StringName, scale: int = 1) -> TextureRect:
	var t := TextureRect.new()
	t.texture = texture(id)
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.custom_minimum_size = Vector2(12, 12) * float(scale)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return t
