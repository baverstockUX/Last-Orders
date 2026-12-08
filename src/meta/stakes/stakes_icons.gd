class_name StakesIcons
extends RefCounted
## The House Stakes wager glyphs (design/gdd/scorecard/house-stakes.md): 12 x 12
## pixel icons, filled silhouettes in 2 to 3 tones of one material each, in
## the [PaletteGrid] legend (art bible 4.1; the 1 px Ink outline is added;
## "," keeps a pixel clear with no outline, for steam and smoke). Redrawn for
## art critique round 2: every glyph says its wager, not a HUD meaning. The
## champion shield bears a Gold elite star; Boss Forms is a crown with a Wine
## gem; Champion Escort is the champion flanked by two Dusk escort shields;
## Thick Hides is a pegged pelt with an Oak spine; Dear Merchants is a rimmed
## coin with a rising price arrow beside it (not the HUD gold coin, never a
## bomb); Cold Hearths is a hearth under an Oak mantel with dead crossed logs
## and Frost icicles; Thin Broth steams one thin wisp; Lean Purses is a
## slumped drawstring purse dropping its last coin; Ill Omen is the HUD's luck
## horseshoe turned heels down with an Arcane drip; The House's Cut is a coin
## split by a blade. Ids the board does not draw here (the promise star)
## come from [PixelIcon].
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
		"..F...E...E.",
		"..E..EAE..E.",
		"..EE.EEE.EE.",
		"..EEEEEEEEE.",
		"..EfEEEEEdE.",
		"..EEEEEEEEE.",
		"..DDDDDDDDD.",
		"............",
		"............",
		"............",
	],
	&"escort": [
		"............",
		"...CBBBBA...",
		"...BBEBBA...",
		"...BEFEBA...",
		"...BBEBBA...",
		".51BBBBBA15.",
		".451BBBA154.",
		".441BBBA144.",
		".4441AA1444.",
		".4444..4444.",
		"..44....44..",
		"............",
	],
	&"hide": [
		"............",
		".....dc.....",
		".c...dc...c.",
		"..ee.dc.dd..",
		"..eeedcddd..",
		"...ebdcbd...",
		"...eedcdd...",
		"...ebdcbd...",
		"..eeedcddd..",
		"..ee.dc.dd..",
		".c...cc...c.",
		"............",
	],
	&"coin": [
		"............",
		"........888.",
		".........88.",
		"........8.8.",
		".......8....",
		"..EEEE......",
		".EFeeeE.....",
		".EeEEdE.....",
		".EeEEdE.....",
		".EedddE.....",
		"..EEEE......",
		"............",
	],
	&"hearth": [
		",,,,,,6,,,,,",
		"....,6,.....",
		".dddddddddd.",
		".cccccccccc.",
		"..77777765..",
		"..6k2222k5..",
		"..65222255..",
		"..62522525..",
		"..62256225..",
		".7777777776.",
		".5555555555.",
		"............",
	],
	&"broth": [
		",,,,,,,,,,,,",
		",,,,,7,,,,,,",
		",,,,6,,,,,,,",
		",,,,,7,,6,,,",
		",,,,,6,,,7,,",
		"............",
		".7777777777.",
		".5ee5555e55.",
		".cdddddddc..",
		"..cdddddc...",
		"...cccccc...",
		"............",
	],
	&"purse": [
		"............",
		"....b..b....",
		".....bb.....",
		".....cd.....",
		"....dcdd....",
		"...edbddc...",
		"...edddcc...",
		"...ebddbc...",
		"...eedddc...",
		"...ccccccc..",
		".........EE.",
		"............",
	],
	&"omen": [
		"............",
		"...56665....",
		"..6777766...",
		".677,,,766..",
		".67,...,76..",
		".65.....65..",
		".67.....76..",
		".65.....65..",
		".66.....66..",
		".55.....5q..",
		".........q..",
		"............",
	],
	&"cut": [
		"............",
		".......7....",
		"..EEE.76....",
		".EFEE.75EE..",
		".EEEE,6EEE..",
		".EEdE,6EdE..",
		".EEdE.EEdE..",
		".eEEE.EEdE..",
		"..eEE.eEE...",
		".......ee...",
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
