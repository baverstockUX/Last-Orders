class_name TitleCellarArt
extends RefCounted
## The pixels of the title's cellar threat as character maps on the art's
## own 640 x 360 grid: the bulkhead doors beside the outbuilding, their
## stone side wall, the barred cellar window, the light that leaks out,
## what looks out, eyes and rats. Master palette plus the Cellar Mould ramp
## (art bible 4.1, 4.2). Written by
## assets/art/title/_source/paint_cellar_threat.py: change the art there and
## run it again. [TitleCellarLayer] bakes the maps into textures.
## [codeblock]
## var tex: ImageTexture = TitleCellarArt.texture(TitleCellarArt.GRATE, 3)
## [/codeblock]

## Palette character to colour ('.' is transparent).
const PALETTE: Dictionary[String, Color] = {
	"1": Color("#25381F"),  # Moss dark
	"2": Color("#4F6B2E"),  # Moss
	"3": Color("#94B04A"),  # Lichen
	"4": Color("#B8B254"),  # Cellar Mould 5
	"5": Color("#DCD98E"),  # Cellar Mould 6
	"A": Color("#6A5E6E"),  # Ash
	"B": Color("#CBBFB8"),  # Bone
	"C": Color("#3A1F1A"),  # Char
	"D": Color("#463B4F"),  # Dusk
	"F": Color("#E0602F"),  # Flame
	"K": Color("#0E0A12"),  # Ink
	"O": Color("#5C3324"),  # Dark oak
	"P": Color("#988C94"),  # Pewter
	"R": Color("#B3322F"),  # Ember red
	"S": Color("#1C1622"),  # Soot
	"T": Color("#B07444"),  # Tan
	"U": Color("#2E2536"),  # Umbra
	"V": Color("#4A1420"),  # Wine
	"W": Color("#85502F"),  # Oak
	"Z": Color("#FFE27A"),  # Spark
}
## Glow character to the palette character it takes at glow level 0 to
## [constant MAX_GLOW] ('.' unlit): g the seam and sill gap, b the plank
## gaps, i the cellar window, G the cellar behind the doors, w x y z the
## light on the ground (w lights first).
const GLOW: Dictionary[String, String] = {
	"g": "K1234",
	"b": "KKK12",
	"i": "KK112",
	"G": "12345",
	"w": ".2345",
	"x": "..123",
	"y": "...12",
	"z": "....1",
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
	"OOOObOOOObOOO",
	"SCCCbCCCCbCCC",
	"SCCCbCCCCbCSC",
	"SCCCbCCCCbCSC",
	"SCCCbCCCCbCCC",
	"SCCCbCCCCbCCC",
	"SCCCbCCCSbSCC",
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
	"OOOObOO",
	"SCCCbCC",
	"SCCCbCC",
	"SCCCbCC",
	"SCCCbCC",
	"SCCCbCC",
	"SCCCbCC",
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
	"...KKKKKKKK....",
	"...KKKKKKKKK...",
	"...KKKKKKKKKK..",
	"..KKKKKKKKKKK..",
	"..KKKKKKKKKKKK.",
	".KKKKKKKKKKKKK.",
	".KKKKKKKKKKKKK.",
	".KKKKKKKKKKKKK.",
	".KKKKRRRRRKKK..",
	".KKKRFZKZFRKKK.",
	"..KKRFFKFFRKKK.",
	".KKKKRRRRRKKKK.",
	".KKKKKKKKKKKKK.",
	".KKKKKKKKKKKKK.",
	".KKKKKKKKKKKKK.",
	".KKKKKKKKKKKK..",
	".KKKKKKKKKKKKK.",
	"..KKKKKKKKKKKK.",
	".KKKKKKKKKKKKK.",
	".KKKKKKKKKKKKK.",
	".KKKKKKKKKKKKK.",
	".KKKKKKKKKKKKK.",
	"..KKKKKKKKKKKK.",
	".KKKKKKKKKKKK..",
	".KKKKKKKKKKKKK.",
	".KKKKKKKKKKKKK.",
	".KKKKKKKKKKKKK.",
	".KKKKKKKKKKKKK.",
	".KKKKKKKKKKKKK.",
	".KKKKKKKKKKKKK.",
	".KKKKKKKKKKKKK.",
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
## Cellar light spilled on the grass under the doors. 44 x 8.
const POOL: PackedStringArray = [
	"......wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww......",
	".....wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww.....",
	"....w.w.wwwwwwwwwwwwwwwwwwwwwwwwwwwww.w.....",
	"...x.x.x.w.w.wwwwwwwwwwwwwwwwwww.w.x.x.x....",
	"....y.y.x.x.x.x.x.x.x.x.x.x.x.x.x.x.y.y.....",
	".......y.y.y.x.x.x.x.x.x.x.x.x.x.y.y.y......",
	"..........z.z.y.y.y.y.y.y.y.y.z.z.z.........",
	".............z.z.z.z.z.z.z.z.z..............",
]
## The same light on the wet road. 24 x 16.
const REFLECTION: PackedStringArray = [
	"....wwwwwwwwwwwwwwww....",
	"......wwwwwwwwwwww......",
	"........................",
	"..xxxxxxxxxxxxxxxxxx....",
	".......wwwwwwwwww.......",
	"........................",
	".....xxxxxxxxxxxxxx.....",
	"........xxxxxxxx........",
	"........................",
	"...yyyyyyyyyyyyyyyy.....",
	".........xxxxxxx........",
	"........................",
	"......yyyyyyyyyyy.......",
	"........................",
	"........zzzzzzzz........",
	"..........zzzz..........",
]
## The barred cellar window in the footing. 20 x 13.
const GRATE: PackedStringArray = [
	"...KKKKKKKKKKKKKK...",
	".KKDDADDDDADDDADDKK.",
	"KUDDDDDDDDDDDDDDDDUK",
	"KDUKKKKKKKKKKKKKKUUK",
	"KDUKKiDiiDiiDiiKKUUK",
	"KDUKiiAiiAiiAiiiKUUK",
	"KDUKiiDiiDiiDiiiKUUK",
	"KDUKiiDiiDiiDiiiKUUK",
	"KDUKiiDiiDiiDiiiKUUK",
	"KDUKiiDiiDiiDiiiKUUK",
	"KDUKiiDiiDiiDiiiKUUK",
	"KUSSiiDiiDiiDiiiSSUK",
	"KKKKKKKKKKKKKKKKKKKK",
]
## A pair of eyes half open. 5 x 2.
const EYES_HALF: PackedStringArray = [
	"RR.RR",
	"V...V",
]
## A pair of eyes. 5 x 2.
const EYES_OPEN: PackedStringArray = [
	"FZ.ZF",
	"RF.FR",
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
