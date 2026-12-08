class_name StakesIcons
extends RefCounted
## The House Stakes wager glyphs (design/gdd/scorecard/house-stakes.md): 12 x 12
## pixel icons, filled silhouettes in 2 to 3 tones of one material each, in
## the [PaletteGrid] legend (art bible 4.1; the 1 px Ink outline is added;
## "," keeps a pixel clear with no outline, for steam and smoke). Redrawn for
## art critiques rounds 3 to 9: every glyph says its wager, matches no
## real-world mark and keeps its contrast on the oak list row as well as on
## Soot. The champion shield bears a Gold elite star; Boss Forms is a crown
## with a Spark left point and a 2 x 2 gem (Spark glint, Blood and Wine) set
## in its Gold; Champion Escort is the champion banner with the Champions
## star copied exactly, flanked by two iron heater shields (3 px of fill
## inside their own Ink outline, a flat Bone top edge, Pewter sides
## tapering to a 1 px point, a Gold elite boss)
## standing in front of its bottom third with 1 px of Ink between each
## shield and the banner, so three objects read and never wings; Thick Hides
## is a hide stretched on a frame: a wide Tan hide (short corners, a full
## middle) with a Honey rim on its top and left edges, an Oak spine and the
## Ink outline all round, its four corners pulled out on Dark oak cords to
## Pewter pegs (no head or tail); Dear Merchants is a round Gold coin (Spark glint,
## Honey rim) raised level with the base of a tall up arrow's head, the arrow
## Candle with a Honey shade on its right, a price going up (never an arrow
## on a circle); Cold Hearths is a fireplace wider than tall, Ink outlined
## all round, a Bone mantel that overhangs the Ash stone columns by 1 px
## each side (Ink under its ends), each column broken by one staggered
## Dusk mortar pixel, round an arched
## opening (top corners rounded by 1 px) filled with Ink and Soot, a cold
## black mouth; a 5 px Dark oak log with an Oak top edge lies on the hearth
## stone, which steps out past the columns like the mantel; 2 Frost ash
## pixels above the log and beside it (never a matched pair, which read
## as eyes), and no smoke; Thin Broth steams one thin wisp; Lean Purses is a
## money sack (a solid gathered ruffle above the neck, a 4 px Honey cord
## with one Honey tie end hanging down and to the right, a Honey rim on its
## left, Ink outline all round) hanging as one slack bag whose belly is
## wider than its rounded base, with a 2 px Oak fold,
## and its last coin (2 x 2, Spark top left, Gold, Ink
## outline) falling clear of it below and to the right; Ill Omen is a thick iron horseshoe heels down (Bone top edge
## on Pewter, as the HUD luck tokens), short arms flaring at the heels, Ink
## nail holes and an Arcane drip; The House's Cut is a coin cut in two: two
## round D-shaped halves (a Honey rim and 2 px of Gold, a Spark glint
## top left, straight Ink cut edge, Ink on the outer curve inside the
## 12 px cell) with their centres on one line, and a
## knife (Bone blade, Candle glint, a Dark oak handle above right) driven
## diagonally down through the gap, tip down. Ids the board does not draw
## here (the promise star) come from [PixelIcon].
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
		"............",
		"..CBBBBBA...",
		"..BBBEBBA...",
		"..BBEFEBA...",
		"..BEEFEEA...",
		"..BBEEEBA...",
		"..BBEBEBA...",
		".777.BB.777.",
		".6E5.BA.6E5.",
		".665.A..665.",
		"..6......6..",
		"............",
	],
	&"hide": [
		"6..........6",
		".b........b.",
		"..ee....ec..",
		"..eeeeeeedc.",
		"..eddddcddc.",
		"...edddcdc..",
		"..eddddcddc.",
		"..edddcdddc.",
		"..eddddcddc.",
		"..dc.cc..cc.",
		".b........b.",
		"6..........6",
	],
	&"coin": [
		"............",
		"........8...",
		"..FE...888..",
		".FEEe.88888.",
		".EEEe..8e...",
		".EEee..8e...",
		"..ee...8e...",
		".......8e...",
		".......8e...",
		".......8e...",
		".......ed...",
		"............",
	],
	&"hearth": [
		"............",
		"............",
		"............",
		".7777777777.",
		"..65545556..",
		"..55111155..",
		"..41222215..",
		"..522k2225..",
		"..5ccccc24..",
		"..5bbbbbk5..",
		".4444444444.",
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
		"....edc.....",
		"...eddcc....",
		"...eeeeee...",
		"....edc.e...",
		"..eddddc....",
		".edddddccc..",
		".edddddc1c..",
		"..cccccc1...",
		".........FE.",
		".........EE.",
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
		"........bb..",
		"........b...",
		".......8....",
		"..ee1.71ee..",
		".eFE1.71FEe.",
		".eEE1.71EEe.",
		".eEE17.1EEe.",
		".eEE17.1EEe.",
		"..ee17.1ee..",
		".....8......",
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
