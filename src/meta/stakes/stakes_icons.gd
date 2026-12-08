class_name StakesIcons
extends RefCounted
## The House Stakes wager glyphs (design/gdd/scorecard/house-stakes.md): 12 x 12
## pixel icons, filled silhouettes in 2 to 3 tones of one material each, in
## the [PaletteGrid] legend (art bible 4.1; the 1 px Ink outline is added;
## "," keeps a pixel clear with no outline, for steam and smoke). Redrawn for
## art critiques rounds 3 to 5: every glyph says its wager and matches no
## real-world mark. The champion shield bears a Gold elite star; Boss Forms is
## a crown with a Spark left point and a 2 x 2 gem (Spark glint, Blood and
## Wine) set in its Gold; Champion Escort is the champion shield with the
## Champions star copied exactly, and two small iron escort shields below it
## to the left and right, apart from it and from each other by a 1 px gap;
## Thick Hides is a flayed pelt (a pinched waist, diagonal leg stubs pegged
## with Ink pegs at the 4 corners, a Honey top edge, an Oak spine, a neck 2 px
## longer than any leg and a tail); Dear Merchants is a round Gold coin
## (Spark glint, Honey rim) level with the top of a tall Bone up arrow's
## shaft (never an arrow on a circle); Cold Hearths is a fireplace wider than
## tall, Ash stone blocks with 2 joints and a Pewter mantel, two dead Ash logs
## on the hearth floor crossing at one end, Frost on cold ash, and a curved
## smoke wisp rising from the chimney side; Thin Broth steams one thin wisp;
## Lean Purses is an empty pear-shaped sack with 2 creases and its last coin
## falling clear below; Ill Omen is a thick iron horseshoe heels down (Bone
## top edge on Pewter, as the HUD luck tokens), short arms flaring at the
## heels, Ink nail holes and an Arcane drip; The House's Cut is a coin split
## in two (a Honey rim outside, an Ink cut edge) by a standing blade with a
## Candle glint. Ids the board does not draw here (the promise star) come
## from [PixelIcon].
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
		".F...EE...E.",
		".EE..EE..EE.",
		".EEE.EE.EEE.",
		".EEEEEEEEEE.",
		".EEEEFBEEEE.",
		".EEEEBAEEEE.",
		".EEEEEEEEEE.",
		".DDDDDDDDDD.",
		"............",
		"............",
	],
	&"escort": [
		"..CBBBBBA...",
		"..BBBEBBA...",
		"..BBEFEBA...",
		"..BEEFEEA...",
		"..BBEEEBA...",
		"..BBEBEAA...",
		"...ABBBA....",
		"....ABA.....",
		".776.A.776..",
		".766...766..",
		".665...665..",
		"..5.....5...",
	],
	&"hide": [
		",....dc....,",
		"1,...dc...,1",
		".d...dc...c.",
		"..deeeeeec..",
		"..dddddddc..",
		"...ddbcbc...",
		"...dddcdc...",
		"..ddbdcbdc..",
		"..ddddcddc..",
		".d..dcccd.c.",
		"1,...,c,..,1",
		",....,c,...,",
	],
	&"coin": [
		"............",
		"........8...",
		".......878..",
		"......87778.",
		"..FEE..77...",
		".FEEEe.77...",
		".EEEEe.77...",
		".EEEee.77...",
		"..eee..77...",
		".......77...",
		".......66...",
		"............",
	],
	&"hearth": [
		",,,,,,,,,5,,",
		",,,,,,,,5,,,",
		",,,,,,,,5,,,",
		",,,,,,,,,6,,",
		",,,,,,,,,,,,",
		".6666666666.",
		"..55545555..",
		"..55222255..",
		"..52222224..",
		"..52556225..",
		"..5kk55625..",
		".4444444444.",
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
		"....b.b.....",
		".....b......",
		"....ecdc....",
		"...edbdbc...",
		"...edbddc...",
		"....cccc....",
		"............",
		",,,,,,,,,,,,",
		"............",
		"......FE....",
		"......Ee....",
		"............",
	],
	&"omen": [
		"............",
		"...777777...",
		"..76666665..",
		".766....665.",
		".616....615.",
		".666....665.",
		".616....615.",
		"7666....6655",
		"5555....5555",
		"..........q.",
		"..........q.",
		"..........p.",
	],
	&"cut": [
		"......7.....",
		".....786....",
		".....76.....",
		"..eE176Ee...",
		".eFE176EEe..",
		".eEE1.1EEe..",
		".eEE1.1EEe..",
		".eEE1.1EEe..",
		"..ee1.1ee...",
		"............",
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
