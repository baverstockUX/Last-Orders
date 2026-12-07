class_name StakesIcons
extends RefCounted
## The House Stakes wager glyphs (design/gdd/scorecard/house-stakes.md): 12 x 12
## pixel icons, redrawn for art critique round 2 as filled silhouettes in
## 2 to 3 tones of one material each, in the [PaletteGrid] legend (art bible
## 4.1; the 1 px Ink outline is added). Every glyph says its wager, not a
## HUD meaning: the champion shield bears a Gold elite star (no medkit
## cross), Dear Merchants is a coin with a rising price arrow (not the HUD
## gold coin), Cold Hearths is a hearth arch with a dead fire (not the mana
## drop), Ill Omen is the HUD's luck horseshoe turned over. Ids the board
## does not draw here (the promise star) come from [PixelIcon].
##
## Usage:
## [codeblock]
## var tex: Texture2D = StakesIcons.texture(&"hearth")
## [/codeblock]

const ICONS: Dictionary = {
	&"champion": [
		"............",
		".CBBBBBBBBA.",
		".BBBBEBBBBA.",
		".BBBEFEBBBA.",
		".BBEEFEEBBA.",
		".BBBEEEBBBA.",
		".BBBEBEBBAA.",
		"..BBBBBBBA..",
		"..ABBBBBAA..",
		"...ABBBAA...",
		"....AAAA....",
		"............",
	],
	&"crown": [
		"............",
		"............",
		".F...F...F..",
		".E..EFE..E..",
		".EE.EEE.EE..",
		".EEEEAEEEE..",
		".EEEEEEEEE..",
		".EFEEEEEFE..",
		".DDDDDDDDD..",
		"............",
		"............",
		"............",
	],
	&"escort": [
		"............",
		"5555.5555...",
		"5555.5555...",
		"555BBBB55...",
		"55BCBBBA5...",
		"55BBEBBA5...",
		".5BEFEBA5...",
		".5BBEBBA....",
		"..BBBBA.....",
		"...BBA......",
		"....A.......",
		"............",
	],
	&"hide": [
		"............",
		".c.......c..",
		"..ceeeeec...",
		"..efffeee...",
		".cefffeeec..",
		"..eefeeee...",
		"..eeeeedd...",
		".ceeeedddc..",
		"..edddddd...",
		".c.......c..",
		"............",
		"............",
	],
	&"coin": [
		"............",
		".........88.",
		"........8888",
		".........88.",
		"...EEE...88.",
		"..EFEEE..88.",
		".EFEEEEE....",
		".EEEEEEc....",
		".EEEEEEc....",
		"..EEEEc.....",
		"...ccc......",
		"............",
	],
	&"hearth": [
		"............",
		"...6666.....",
		"..677776....",
		".67.....6...",
		".6.......6..",
		".6.......5..",
		".6..5k5..5..",
		".6.55555.5..",
		".6.44444.5..",
		".55555555555",
		"............",
		"............",
	],
	&"broth": [
		"............",
		"....8....8..",
		"...8....8...",
		"....8....8..",
		"...8....8...",
		"............",
		".7777777777.",
		".5e555555e5.",
		".cdddddddc..",
		"..cdddddc...",
		"...cccccc...",
		"............",
	],
	&"purse": [
		"............",
		"....c.......",
		"....cc......",
		".....cec....",
		".....ddd....",
		"....edddc...",
		"....eddcc...",
		"...edddccc..",
		"...eddddcc..",
		"....cccc.E..",
		"............",
		"............",
	],
	&"omen": [
		"............",
		"..5,.....5,.",
		".6665...6665",
		".656.....656",
		".665.....665",
		".656.....656",
		".6665...6665",
		"..66665666q.",
		"...6666666q.",
		"....55555...",
		"............",
		"............",
	],
	&"cut": [
		"............",
		"..........7.",
		".........76.",
		"..EE.E..76..",
		".EFE.EE76...",
		".EEE.E765...",
		".EEE.765E...",
		".EEE765EE...",
		"..Ed65.E....",
		"...665......",
		"............",
		"............",
	],
}


## The glyph [param id] as an image: one of [constant ICONS], else a
## [PixelIcon] id; null when neither knows it.
static func image(id: StringName) -> Image:
	if not ICONS.has(id):
		return PixelIcon.make_image(id)
	return PaletteGrid.image(ICONS[id])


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
