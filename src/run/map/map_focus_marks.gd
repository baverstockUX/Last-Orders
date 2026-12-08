class_name MapFocusMarks
extends RefCounted
## The map's focus marks on the selected chamber (screens round 6, critic
## round 5 cross-cutting 1): art bible 7 says focus is always a Candle N8
## mark outside a Hearthlight H4 ring, and 4.3 keeps Gold for coins, crits
## and the elite rim, so the focused chamber no longer wears Gold. Its rim
## is H4 over an Ink stroke; the four corner brackets and the bobbing arrow
## are Candle with an Ink edge and a Bone shade, drawn pixel by pixel from
## the same shapes as the old marks sheet cells, so their size and
## placement are unchanged. Reachable chambers of the lane keep their Gold
## outline.
##
## [codeblock]
## MapFocusMarks.draw_ring(ci, outline)
## MapFocusMarks.draw_corner(ci, Vector2(10, 20), false, false)
## MapFocusMarks.draw_arrow(ci, Vector2(30, 12))
## [/codeblock]

## The ring on the focused chamber (Hearthlight H4) and its Ink under-stroke.
const RING: Color = UiPalette.HEARTH_4
const RING_UNDER: Color = RunPalette.N1
## The marks' body (Candle N8), shade (Bone N7) and edge (Ink N1).
const BODY: Color = RunPalette.N8
const SHADE: Color = RunPalette.N7
const EDGE: Color = RunPalette.N1

## A corner bracket, 5 x 5, its arms along the top and left: "#" edge,
## "o" body, "." clear.
const CORNER: PackedStringArray = [
	"#####",
	"#ooo#",
	"#o###",
	"#o#..",
	"###..",
]
## The arrow over the chamber, 9 x 6, pointing down; "s" is the shade.
const ARROW: PackedStringArray = [
	"#########",
	"#oooooos#",
	".#oooos#.",
	"..#oos#..",
	"...#o#...",
	"....#....",
]


## The colour a pattern cell [param ch] is drawn in (transparent for ".").
static func cell_colour(ch: String) -> Color:
	match ch:
		"#":
			return EDGE
		"o":
			return BODY
		"s":
			return SHADE
	return Color(0, 0, 0, 0)


## Draws the focused chamber's rim along [param outline] (closed): a 3 px
## Ink stroke under a 1 px Hearthlight H4 line.
static func draw_ring(ci: CanvasItem, outline: PackedVector2Array) -> void:
	ci.draw_polyline(outline, Color(RING_UNDER, 0.85), 3.0)
	ci.draw_polyline(outline, RING, 1.0)


## Draws a corner bracket with its top-left at [param pos], mirrored by
## [param flip_h] and [param flip_v] for the other three corners.
static func draw_corner(ci: CanvasItem, pos: Vector2, flip_h: bool, flip_v: bool) -> void:
	_draw_pattern(ci, CORNER, pos.round(), flip_h, flip_v)


## Draws the focus arrow with its top-left at [param pos].
static func draw_arrow(ci: CanvasItem, pos: Vector2) -> void:
	_draw_pattern(ci, ARROW, pos.round(), false, false)


static func _draw_pattern(ci: CanvasItem, rows: PackedStringArray, pos: Vector2, flip_h: bool, flip_v: bool) -> void:
	var h: int = rows.size()
	for y: int in h:
		var row: String = rows[y]
		var w: int = row.length()
		for x: int in w:
			var c: Color = cell_colour(row[x])
			if c.a <= 0.0:
				continue
			var dx: int = (w - 1 - x) if flip_h else x
			var dy: int = (h - 1 - y) if flip_v else y
			ci.draw_rect(Rect2(pos + Vector2(dx, dy), Vector2.ONE), c)
