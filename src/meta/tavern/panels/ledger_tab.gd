class_name LedgerTab
extends Control
## A leather bookmark on the fore edge of the tavern Ledger: one per section
## (design/gdd/ledger.md, The Book). The open section's tab stands further
## out and is lit. Click or tap opens its section. Drawn in code on whole
## pixels in the art bible palette.

## The tab was clicked or tapped.
signal picked(section: String)

## Glyphs, 12 wide, "#" is ink.
const GLYPHS: Dictionary = {
	"foes": [
		"..########..",
		".##########.",
		"############",
		"##..####..##",
		"##..####..##",
		"############",
		".####..####.",
		"..########..",
		"..#.#..#.#..",
		"..#.#..#.#..",
	],
	"relics": [
		"............",
		"..########..",
		".#..#..#..#.",
		"############",
		".#...##...#.",
		"..#..##..#..",
		"...#.##.#...",
		"....####....",
		".....##.....",
		"............",
	],
	"tales": [
		"............",
		".####..####.",
		"#....##....#",
		"#.##.##.##.#",
		"#....##....#",
		"#.##.##.##.#",
		"#....##....#",
		"#.##.##.##.#",
		"############",
		".....##.....",
	],
	"nights": [
		"....#####...",
		"..####......",
		".###........",
		".###........",
		"###.........",
		"###.........",
		".###........",
		".###.....#..",
		"..####..##..",
		"....#####...",
	],
	"stats": [
		"#..#..#..#..",
		"#..#..#..#.#",
		"#..#..#..##.",
		"#..#..#.##..",
		"#..#..###...",
		"#..#.###....",
		"#..###.#....",
		"#.###..#....",
		"###.#..#....",
		"#..#..#..#..",
	],
}
## How far the open tab stands out past the others, px.
const OPEN_OUT: float = 5.0

var section: String = ""
## The open section's tab.
var open: bool = false:
	set(v):
		open = v
		queue_redraw()

var _hover: bool = false


func _init(p_section: String = "", label: String = "") -> void:
	section = p_section
	tooltip_text = label
	accessibility_name = label
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_entered.connect(func() -> void:
		_hover = true
		queue_redraw())
	mouse_exited.connect(func() -> void:
		_hover = false
		queue_redraw())


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed \
			and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		picked.emit(section)


func _draw() -> void:
	# The tab's root is hidden under the book's cover; it ends in a rounded tongue.
	var w: float = size.x - (0.0 if open else OPEN_OUT)
	var h: float = size.y
	var face: Color = UiPalette.BLOOD if open else UiPalette.WINE
	if _hover and not open:
		face = UiPalette.WINE.lerp(UiPalette.BLOOD, 0.6)
	var edge: Color = UiPalette.INK
	draw_rect(Rect2(0, 0, w - 2.0, h), edge)
	draw_rect(Rect2(0, 1, w - 1.0, h - 2.0), edge)
	draw_rect(Rect2(0, 2, w, h - 4.0), edge)
	draw_rect(Rect2(0, 1, w - 2.0, h - 2.0), face)
	draw_rect(Rect2(0, 2, w - 1.0, h - 4.0), face)
	# Stitching along the top and a lit lip on the open tab.
	draw_rect(Rect2(0, 2, w - 3.0, 1), Color(UiPalette.EMBER_RED, 0.9 if open else 0.45))
	draw_rect(Rect2(0, h - 3.0, w - 3.0, 1), Color(UiPalette.INK, 0.35))
	var ink: Color = UiPalette.SPARK if open else UiPalette.HONEY
	var rows: Array = GLYPHS.get(section, [])
	var gx: float = roundf(w - 16.0)
	var gy: float = floorf((h - float(rows.size())) / 2.0)
	for y: int in rows.size():
		var line: String = rows[y]
		for x: int in line.length():
			if line[x] == "#":
				draw_rect(Rect2(gx + float(x), gy + float(y), 1, 1), ink)
