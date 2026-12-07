class_name TitleCellarArt
extends RefCounted
## The pixels of the title's cellar threat as character maps on the art's
## own 640 x 360 grid: the bulkhead doors beside the outbuilding (two planks
## broken out of the left one), their stone side wall, the light that leaks
## through them, what looks out, eyes and rats. Master palette plus the
## Cellar Mould ramp (art bible 4.1, 4.2). Written by
## assets/art/title/_source/paint_cellar_threat.py: change the art there and
## run it again. [TitleCellarLayer] bakes the maps into textures.
## [codeblock]
## var tex: ImageTexture = TitleCellarArt.texture(TitleCellarArt.HATCH_FRAME, 3)
## [/codeblock]

## Palette character to colour ('.' is transparent).
const PALETTE: Dictionary[String, Color] = {
	"4": Color("#B8B254"),  # Cellar Mould 5
	"5": Color("#DCD98E"),  # Cellar Mould 6
	"A": Color("#6A5E6E"),  # Ash
	"B": Color("#CBBFB8"),  # Bone
	"C": Color("#3A1F1A"),  # Char
	"D": Color("#463B4F"),  # Dusk
	"K": Color("#0E0A12"),  # Ink
	"M": Color("#5C5A2A"),  # Cellar Mould 3
	"O": Color("#5C3324"),  # Dark oak
	"P": Color("#988C94"),  # Pewter
	"R": Color("#B3322F"),  # Ember red
	"S": Color("#1C1622"),  # Soot
	"T": Color("#B07444"),  # Tan
	"U": Color("#2E2536"),  # Umbra
	"W": Color("#85502F"),  # Oak
	"m": Color("#36341C"),  # Cellar Mould 2
	"n": Color("#8A8638"),  # Cellar Mould 4
	"q": Color("#1B1A10"),  # Cellar Mould 1
}
## Glow character to the palette character it takes at glow level 0 to
## [constant MAX_GLOW]: g the seam and sill gap, b the plank gaps, G the
## cellar behind the doors.
const GLOW: Dictionary[String, String] = {
	"g": "KmMn4",
	"b": "KKqmM",
	"G": "mMn45",
}
## The brightest glow level.
const MAX_GLOW: int = 4

## The bulkhead: lintel, posts, the lit cellar behind the doors and the sill. 36 x 38.
const HATCH_FRAME: PackedStringArray = [
	".KKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKK.",
	"KWWWWWTWWWWWWTWWWWWWWWTWWWWWWTWWWWWK",
	"KOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOK",
	".KKKKbbbbbbbbbbbbbbbbbbbbbbbbbbKKKK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKTK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKTK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKTK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKTK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKTK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKGGGGGGGGGGGGGGGGGGGGGGGGGGGGKOK.",
	".KCKggggggggggggggggggggggggggggKOK.",
	"KUUUDUUUUDDUUUUUUDUUUUUUDDUUUUDUUUUK",
	".KKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKK.",
]
## The left door. 13 x 31.
const LEAF_LEFT: PackedStringArray = [
	"OWWWWWWWWWWOO",
	"OOKKKKOKKKOOC",
	"OKKKKKWKKKKOC",
	"OKKKKKKKKKKOC",
	"OKKKKKKKKKKOC",
	"OKKKWKKKKWKOC",
	"OKKOOKKKKOKOC",
	"DADDDDADDDDAD",
	"UUUUUUUUUUUUU",
	"KKKKKKKKKKKKK",
	"SCSCbCCSSbCCC",
	"SCCCbCCSCbCCC",
	"SCCCbCCCCbCCC",
	"SCCCbCCCCbCCC",
	"SCCCbCCCSAAAC",
	"SCCCbCCCSAKAC",
	"SCCCbCCCCAKAC",
	"SCCCbCCCSAAAC",
	"SCCCbCCCSKKKC",
	"SCCCbCCSCbCCC",
	"SCCSbCCSCbCCC",
	"SCCSbSCCCbCCC",
	"SCCCbSSSCbCCC",
	"SCCCbCSSCbCCC",
	"DADDDDADDDDAD",
	"UUUUUUUUUUUUU",
	"KKKKKKKKKKKKK",
	"SCCCbCCCCbCCC",
	"SCCCbCCCCbCCC",
	"SCCCbCCCCbCCC",
	"SCCCbCCCCbCCC",
]
## The right door, nearer the lantern. 13 x 31.
const LEAF_RIGHT: PackedStringArray = [
	"WWWWbWWWWbWWW",
	"OOOObOOOObOOW",
	"OOOObOOOObOOO",
	"OOOCbOOOObOOT",
	"COOCbOCOObOOT",
	"COOCbOCOCbOOW",
	"OOOObCOOCbOOW",
	"DADDDDADDDDAD",
	"UUUUUUUUUUUUU",
	"KKKKKKKKKKKKK",
	"OOOObOOOObOOW",
	"OOOObOOOObOOW",
	"OOOObOOOObOOO",
	"OOOObOOOObOOW",
	"OAAAbOOOObOOT",
	"OAKAbOOOCbOOT",
	"OAKAbOOOCbOOW",
	"OAAAbOOOObOOO",
	"CKKKbOOOObOOW",
	"COOObOOOObOOW",
	"COOObCOOObCOW",
	"COOObCOOObCOW",
	"OOOCbOCOObOOT",
	"OOOCbOCOObOOW",
	"DADDDDADDDDAD",
	"UUUUUUUUUUUUU",
	"KKKKKKKKKKKKK",
	"OOOObOOOObOOO",
	"COOObOOOObOOW",
	"COOObOOOObOOW",
	"OOOObOOOObOOW",
]
## The left door swung ajar (its outer planks). 7 x 31.
const PEEK_LEFT: PackedStringArray = [
	"OWWWWWW",
	"OOKKKKO",
	"OKKKKKW",
	"OKKKKKK",
	"OKKKKKK",
	"OKKKWKK",
	"OKKOOKK",
	"DADDDDA",
	"UUUUUUU",
	"KKKKKKK",
	"SCSCbCC",
	"SCCCbCC",
	"SCCCbCC",
	"SCCCbCC",
	"SCCCbCC",
	"SCCCbCC",
	"SCCCbCC",
	"SCCCbCC",
	"SCCCbCC",
	"SCCCbCC",
	"SCCSbCC",
	"SCCSbSC",
	"SCCCbSS",
	"SCCCbCS",
	"DADDDDA",
	"UUUUUUU",
	"KKKKKKK",
	"SCCCbCC",
	"SCCCbCC",
	"SCCCbCC",
	"SCCCbCC",
]
## The right door swung ajar. 7 x 31.
const PEEK_RIGHT: PackedStringArray = [
	"WWWbWWW",
	"OOObOOW",
	"OOObOOO",
	"OOObOOT",
	"COObOOT",
	"COCbOOW",
	"OOCbOOW",
	"ADDDDAD",
	"UUUUUUU",
	"KKKKKKK",
	"OOObOOW",
	"OOObOOW",
	"OOObOOO",
	"OOObOOW",
	"OOObOOT",
	"OOCbOOT",
	"OOCbOOW",
	"OOObOOO",
	"OOObOOW",
	"OOObOOW",
	"OOObCOW",
	"OOObCOW",
	"COObOOT",
	"COObOOW",
	"ADDDDAD",
	"UUUUUUU",
	"KKKKKKK",
	"OOObOOO",
	"OOObOOW",
	"OOObOOW",
	"OOObOOW",
]
## What looks out between the parted doors. 15 x 31.
const LURKER: PackedStringArray = [
	"MMMMMMMMMMMMMMM",
	"MMMMMMMMMMMMMMM",
	"MMMMMMMMMMMMMMM",
	"MMMMMBBBBBMMMMM",
	"MMMMBKKKKKBMMMM",
	"MMMBKKKKKKKBMMM",
	"MMMKKKKKKKKKMMM",
	"MMMK5R5K5R5KMMM",
	"nnnK444K444Knnn",
	"nnnKKKKKKKKKnnn",
	"nnnKKKKKKKKKnnn",
	"nnnnKKKKKKKnnnn",
	"nnnnnKKKKKnnnnn",
	"nnBBKKKKKKKBBnn",
	"nBKKKKKKKKKKKBn",
	"BKKKKKKKKKKKKKB",
	"KKKKKKKKKKKKKKK",
	"KKKSSSKKKSSSKKK",
	"KKKSSSKKKSSSKKK",
	"KKKSSSKKKSSSKKK",
	"KKKSSSKKKSSSKKK",
	"KKKSSSKKKSSSKKK",
	"KKKSSSKKKSSSKKK",
	"KKKSSSKKKSSSKKK",
	"KKKSSSKKKSSSKKK",
	"KKKSSSKKKSSSKKK",
	"KKKSSSKKKSSSKKK",
	"KKKSSSKKKSSSKKK",
	"KKKSSSKKKSSSKKK",
	"KKKKKKKKKKKKKKK",
	"KKKKKKKKKKKKKKK",
]
## Fingers hooked round the left door. 6 x 14.
const CLAWS_LEFT: PackedStringArray = [
	"KKKKKK",
	"BPKKKK",
	"BKKKKK",
	"K.....",
	"......",
	"KKKKKK",
	"BPKKKK",
	"BKKKKK",
	"K.....",
	"......",
	"KKKKKK",
	"BPKKKK",
	"BKKKKK",
	"K.....",
]
## Fingers hooked round the right door. 6 x 14.
const CLAWS_RIGHT: PackedStringArray = [
	"KKKKKK",
	"KKKKPB",
	"KKKKKB",
	".....K",
	"......",
	"KKKKKK",
	"KKKKPB",
	"KKKKKB",
	".....K",
	"......",
	"KKKKKK",
	"KKKKPB",
	"KKKKKB",
	".....K",
]
## The bulkhead's stone side wall. 7 x 36.
const CHEEK: PackedStringArray = [
	"......K",
	"......K",
	"......K",
	"......K",
	"......K",
	"......K",
	".....KU",
	".....KU",
	".....KU",
	".....KU",
	".....KU",
	".....KU",
	"....KUU",
	"....KUU",
	"....KUU",
	"....KUU",
	"....KDU",
	"....KDU",
	"...KUUU",
	"...KUUU",
	"...KUUU",
	"...KUUU",
	"...KUUU",
	"...KDSS",
	"..KDUUU",
	"..KUUUU",
	"..KUUUU",
	"..KUUUU",
	"..KUUUU",
	"..KUUUU",
	".KDUUUU",
	".KDUUUU",
	".KUSSUU",
	".KUUUUU",
	".KUUUUU",
	"KUUUUUU",
]
## A pair of eyes half open. 7 x 2.
const EYES_HALF: PackedStringArray = [
	"KKKKKKK",
	"444K444",
]
## A pair of eyes. 7 x 2.
const EYES_OPEN: PackedStringArray = [
	"5R5K5R5",
	"K4KKK4K",
]
## The pair glancing left. 7 x 2.
const EYES_LEFT: PackedStringArray = [
	"R55KR55",
	"K4KKK4K",
]
## The pair glancing right. 7 x 2.
const EYES_RIGHT: PackedStringArray = [
	"55RK55R",
	"K4KKK4K",
]
## A rat running left, frame 1. 10 x 4.
const RAT_A: PackedStringArray = [
	"...AAAA...",
	"PAAAAAAA..",
	"RADDDDDDTT",
	"K..K...K..",
]
## A rat running left, frame 2. 10 x 4.
const RAT_B: PackedStringArray = [
	"...AAAA...",
	"PAAAAAAAT.",
	"RADDDDDD.T",
	".K..K.K...",
]

## [param map] as an image at glow [param level] (0 to [constant MAX_GLOW]).
static func image(map: PackedStringArray, level: int = 0) -> Image:
	var w: int = map[0].length() if not map.is_empty() else 1
	var img: Image = Image.create_empty(maxi(w, 1), maxi(map.size(), 1), false, Image.FORMAT_RGBA8)
	var lv: int = clampi(level, 0, MAX_GLOW)
	for y: int in map.size():
		var row: String = map[y]
		for x: int in row.length():
			var c: String = row[x]
			if GLOW.has(c):
				c = GLOW[c][lv]
			if PALETTE.has(c):
				img.set_pixel(x, y, PALETTE[c])
	return img


## [param map] as a texture at glow [param level].
static func texture(map: PackedStringArray, level: int = 0) -> ImageTexture:
	return ImageTexture.create_from_image(image(map, level))


## True when [param map] changes with the glow level.
static func glows(map: PackedStringArray) -> bool:
	for row: String in map:
		for i: int in row.length():
			if GLOW.has(row[i]):
				return true
	return false
