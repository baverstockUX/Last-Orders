class_name StakesIcons
extends RefCounted
## The House Stakes wager glyphs (design/gdd/scorecard/house-stakes.md): 12 x 12
## pixel icons, filled silhouettes in 2 to 3 tones of one material each, in
## the [PaletteGrid] legend (art bible 4.1; the 1 px Ink outline is added;
## "," keeps a pixel clear with no outline, for steam and smoke). Redrawn for
## art critique round 3: every glyph says its wager and matches no real-world
## mark. The champion shield bears a Gold elite star; Boss Forms is a crown
## with a Wine gem set in Gold and a Spark left point; Champion Escort is the
## champion shield (the same star, small) leading two whole iron escort
## shields below it; Thick Hides is a wide flayed pelt (a rug, never pegged at
## the corners) with an Oak spine, a neck longer than its leg stubs and a tail; Dear Merchants is a Gold coin beside a tall
## Bone up arrow (never an arrow on a circle); Cold Hearths is a stone arch on
## a wider base with crossed dead Ash logs, Frost rime and a curling wisp;
## Thin Broth steams one thin wisp; Lean Purses is a thin creased purse with
## its last coin falling below; Ill Omen is an iron horseshoe heels down, flared,
## with nail holes and an Arcane drip; The House's Cut is a coin split by a
## standing blade. Ids the board does not draw here (the promise star) come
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
		"..F...E...E.",
		"..E..EFE..E.",
		"..EE.EEE.EE.",
		"..EEEEEEEEE.",
		"..EEEEAEEEE.",
		"..EEEEEEEEE.",
		"..DDDDDDDDD.",
		"............",
		"............",
		"............",
	],
	&"escort": [
		"...CBBBBA...",
		"...BBEBBA...",
		"...BEFEBA...",
		"...BEBEBA...",
		"....BBBA....",
		".7776BA7776.",
		".7666,,7665.",
		".7665..7665.",
		".6665..6655.",
		"..65....65..",
		"...5....5...",
		"............",
	],
	&"hide": [
		"............",
		".....dd.....",
		".....dc.....",
		".eeeedcdddd.",
		"..eeedcddd..",
		"..eebdcbdd..",
		"..eeedcddd..",
		"..eebdcbdd..",
		".eeeedcdddd.",
		".....cc.....",
		"............",
		"............",
	],
	&"coin": [
		"............",
		"........8...",
		".......878..",
		"......87778.",
		".......77...",
		"..EEE..77...",
		".EFEEe.77...",
		".EEEEe.77...",
		".EEEEe.77...",
		".eEEee.77...",
		"..eee..66...",
		"............",
	],
	&"hearth": [
		",,,,,,,,6,,,",
		",,,,,,,,,6,,",
		",,,,,,,,6,,,",
		"....7776....",
		"...7kkkk5...",
		"..7k2222k5..",
		"..72222225..",
		"..72522525..",
		"..72255225..",
		"..72522525..",
		".7777777766.",
		".5555555555.",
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
		"....b..b....",
		".....bb.....",
		".....cd.....",
		"....ecdd....",
		"....ebdc....",
		"....edbc....",
		"....ebdc....",
		"....eedc....",
		"....cccc....",
		"............",
		".....EF.....",
		".....EE.....",
	],
	&"omen": [
		"............",
		"...67776....",
		"..761,,166..",
		".71,....,17.",
		".76......67.",
		".71......17.",
		".76......67.",
		".71......17.",
		"776......677",
		"555.......q5",
		"..........q.",
		"..........p.",
	],
	&"cut": [
		".....,8.....",
		".....87.....",
		".....76.....",
		"..EEE76eEE..",
		".EFEe75eEEE.",
		".EEEe.,eEdE.",
		".EEde..eEdE.",
		".EEde..edEE.",
		".eEEe..eEEe.",
		"..eee..eee..",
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
