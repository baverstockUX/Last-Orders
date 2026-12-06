class_name EventPageDressing
extends Control
## The ledger dressing on the event page, drawn under the page's text: a
## 1 px Honey ruled margin between the plate column and the text column, one
## dried ale ring off the page's axis, and four brass tacks that pin
## the leaf at its corners (each on a small clean patch of the leaf's Straw,
## so the parchment's own corner marks read as pinned, not spilt). Every
## mark is a whole game pixel in a master palette colour (art bible 4.1 and
## 7). The places come from [method setup]; nothing here is random.
## [codeblock]
## var d := EventPageDressing.new()
## d.setup(Rect2(8, 4, 624, 328), 300.0, [Vector2(560, 296)])
## page.add_child(d)
## [/codeblock]

## A brass tack, 5 x 5 (k Dark oak rim, G Gold, S Spark, o Oak shade).
const TACK: Array[String] = [
	".kkk.",
	"kSGGk",
	"kGGok",
	"kGook",
	".kkk.",
]
## A dried ale ring where a tankard stood (round 3 critics: the old solid
## stains read as bread rolls): an irregular open ellipse, 19 x 10, in a
## 1 px Tan tide line with a Honey inner edge on its lower half, the centre
## left as page, and a gap at the upper right where the ring dried thin.
const STAIN: Array[String] = [
	"......tttttt.......",
	"...ttt......t......",
	".tt................",
	"t..................",
	"t.................t",
	"th...............ht",
	".th.............ht.",
	"..tth.........htt..",
	"....tthhhhhhhtt....",
	"......ttttttt......",
]
## Character colours of [constant TACK] and [constant STAIN].
const COLOURS: Dictionary[String, Color] = {
	"k": UiPalette.DARK_OAK, "G": UiPalette.GOLD, "S": UiPalette.SPARK, "o": UiPalette.OAK,
	"h": UiPalette.HONEY, "t": UiPalette.TAN,
}
## Tack centre inset from each leaf corner, and the clean patch's half size.
const TACK_INSET := Vector2i(8, 9)
const PATCH_HALF: int = 5

var _leaf: Rect2i = Rect2i()
var _margin_x: int = -1
var _margin_y: Vector2i = Vector2i.ZERO
var _stains: Array[Vector2i] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Places the dressing: [param leaf] is the parchment leaf in this control's
## coordinates, [param margin_x] the x of the ruled margin (below 0: none),
## and [param stains] the top-left corners of the ale rings.
func setup(leaf: Rect2, margin_x: float, stains: Array, margin_top: float = -1.0, margin_bottom: float = -1.0) -> void:
	_leaf = Rect2i(leaf)
	_margin_x = floori(margin_x)
	var top: int = floori(margin_top) if margin_top >= 0.0 else _leaf.position.y + 50
	var bottom: int = floori(margin_bottom) if margin_bottom >= 0.0 else _leaf.end.y - 12
	_margin_y = Vector2i(top, bottom)
	_stains.clear()
	for s: Variant in stains:
		if s is Vector2 or s is Vector2i:
			_stains.append(Vector2i(s))
	size = Vector2(_leaf.end)
	queue_redraw()


## Tack centres, top left first, clockwise.
func tack_centres() -> Array[Vector2i]:
	var l: int = _leaf.position.x + TACK_INSET.x
	var r: int = _leaf.end.x - 1 - TACK_INSET.x
	var t: int = _leaf.position.y + TACK_INSET.y
	var b: int = _leaf.end.y - 1 - TACK_INSET.y
	return [Vector2i(l, t), Vector2i(r, t), Vector2i(r, b), Vector2i(l, b)]


func _draw() -> void:
	if _leaf.size == Vector2i.ZERO:
		return
	if _margin_x >= 0:
		draw_rect(Rect2(_margin_x, _margin_y.x, 1, _margin_y.y - _margin_y.x), UiPalette.HONEY)
	for s: Vector2i in _stains:
		_sprite(STAIN, s)
	for c: Vector2i in tack_centres():
		_patch(c)
		_sprite(TACK, c - Vector2i(2, 2))


# A clean patch of leaf under a tack: an octagon of Straw, whole pixels.
func _patch(c: Vector2i) -> void:
	var h: int = PATCH_HALF
	draw_rect(Rect2(c.x - h + 2, c.y - h, h * 2 - 3, h * 2 + 1), UiPalette.STRAW)
	draw_rect(Rect2(c.x - h, c.y - h + 2, h * 2 + 1, h * 2 - 3), UiPalette.STRAW)
	draw_rect(Rect2(c.x - h + 1, c.y - h + 1, h * 2 - 1, h * 2 - 1), UiPalette.STRAW)


func _sprite(rows: Array[String], at: Vector2i) -> void:
	for y: int in rows.size():
		var row: String = rows[y]
		for x: int in row.length():
			var ch: String = row[x]
			if COLOURS.has(ch):
				draw_rect(Rect2(at.x + x, at.y + y, 1, 1), COLOURS[ch])
