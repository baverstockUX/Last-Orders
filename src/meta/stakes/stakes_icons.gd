class_name StakesIcons
extends RefCounted
## The House Stakes wager glyphs (design/gdd/scorecard/house-stakes.md): 12 x 12
## pixel icons, filled silhouettes in 2 to 3 tones of one material each, in
## the [PaletteGrid] legend (art bible 4.1; the 1 px Ink outline is added;
## "," keeps a pixel clear with no outline, for steam and smoke). Redrawn for
## art critiques rounds 3 to 6: every glyph says its wager, matches no
## real-world mark and keeps its contrast on the oak list row as well as on
## Soot. The champion shield bears a Gold elite star; Boss Forms is a crown
## with a Spark left point and a 2 x 2 gem (Spark glint, Blood and Wine) set
## in its Gold; Champion Escort is the champion banner with the Champions
## star copied exactly, flanked by two small iron heater shields (4 x 5,
## flat top, point down, Pewter with a Bone top edge, the Champions shield in
## miniature) whose tops sit level with the banner's bottom third, set behind
## it with an Ink edge; Thick Hides is a hide stretched on a frame: a
## leathery Tan hide with a Honey top edge, an Oak spine and one notch on
## each side, its four corners pulled out on Dark oak cords to Ink pegs 2 px
## away (no head or tail); Dear Merchants is a round Gold coin (Spark glint,
## Honey rim) raised level with the base of a tall up arrow's head, the arrow
## Candle with a Honey shade on its right, a price going up (never an arrow
## on a circle); Cold Hearths is a fireplace wider than tall, Ink outlined
## all round, a Bone mantel, Ash stone side columns with one Dusk joint each
## round a Soot firebox, a burnt log over 3 Frost cold-ash pixels on Dusk,
## and a smoke wisp rising in 2 curved steps (Pewter, then Ash) from the
## mantel's right end; Thin Broth steams one thin wisp; Lean Purses is a
## money sack (a gathered ruffle above the neck, a Honey rim on its left and
## top, Ink outline all round) tied with a 4 px Honey cord whose two ends
## splay out and up, and its last coin (2 x 2, Spark top left, Gold, Ink
## outline) falling clear of it below and to the right; Ill Omen is a thick iron horseshoe heels down (Bone top edge
## on Pewter, as the HUD luck tokens), short arms flaring at the heels, Ink
## nail holes and an Arcane drip; The House's Cut is a coin cut in two: two
## D-shaped halves (Gold face, Honey rim, Spark glint, straight Ink cut
## edge) 2 px apart, the left dropped 1 px and the right raised 1 px, with a
## knife (Bone blade, Candle glint, a 2 px Dark oak handle above) driven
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
		".1BBEBEAA17.",
		".61ABBBA165.",
		".661ABA1665.",
		".6651A.6655.",
		"..55....55..",
		"............",
	],
	&"hide": [
		"1..........1",
		".b........b.",
		"..ee....ed..",
		"..deeeeeedc.",
		"...ddcdddc..",
		"....dcddc...",
		"...dddcddc..",
		"..ddddcdddc.",
		"..dddcddddc.",
		"..dc.cc.cb..",
		".b........b.",
		"1..........1",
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
		",,,,,,,,,5,,",
		",,,,,,,,,,5,",
		",,,,,,,,,6,,",
		".........,6,",
		".7777777777.",
		".6555455556.",
		"..55222255..",
		"..54222245..",
		"..55abba55..",
		"..55k4kk55..",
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
		"...ed.dc....",
		"..e.eeee.e..",
		"....edcc....",
		"...eddbdc...",
		"..eddddbdc..",
		".edddbdddc..",
		".eddddddbc..",
		"..cdcccdc...",
		"............",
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
		"......b.....",
		"......b.....",
		"......81Fe..",
		".....871EEe.",
		"..ee17.1EEe.",
		".eFE17.1EEe.",
		".eEE7..1EEe.",
		".eEE7..1EEe.",
		".eEE1..1ee..",
		".eEE1.......",
		"..ee1.......",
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
