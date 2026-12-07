class_name LedgerTile
extends Control
## One square in a Ledger grid (design/gdd/ledger.md): a foe's figure or a
## relic's icon inked onto the page, with a ring when it is the one being
## read. Click or tap picks it. Something never met or found is drawn darker
## and keeps its secret.

## The tile was clicked or tapped.
signal picked(index: int)

## Position in the section's list.
var index: int = 0
## The one being read (ring drawn).
var selected: bool = false:
	set(v):
		selected = v
		queue_redraw()
## Met or found.
var known: bool = true
## A relic icon drawn in the middle (optional).
var icon: Texture2D = null
## Rarity colour of the corner pip (transparent: none).
var pip: Color = Color.TRANSPARENT

var _hover: bool = false


func _init() -> void:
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
		picked.emit(index)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	# A shallow well pressed into the parchment.
	draw_rect(r, UiPalette.OAK if known else UiPalette.TAN)
	draw_rect(r.grow(-1.0), UiPalette.HONEY if known else UiPalette.HONEY.lerp(UiPalette.TAN, 0.55))
	draw_rect(Rect2(1, 1, size.x - 2.0, 1), Color(UiPalette.TAN, 0.8))
	if _hover and not selected:
		draw_rect(r.grow(-1.0), Color(UiPalette.STRAW, 0.35))
	if icon != null:
		var s: Vector2 = icon.get_size()
		var at: Vector2 = ((size - s) / 2.0).round()
		draw_texture(icon, at, Color.WHITE if known else Color(0, 0, 0, 0))
		if not known:
			_question()
	if pip.a > 0.0 and known:
		draw_rect(Rect2(size.x - 5.0, 2.0, 3.0, 3.0), UiPalette.CHAR)
		draw_rect(Rect2(size.x - 4.0, 3.0, 1.0, 1.0), pip)


## The ring is drawn over the children (the figure), by the panel calling
## this from a child overlay; kept here so the look lives in one place.
func draw_ring(ci: CanvasItem) -> void:
	if not selected:
		return
	var r := Rect2(Vector2.ZERO, size)
	ci.draw_rect(r.grow(1.0), UiPalette.CHAR, false, 1.0)
	ci.draw_rect(r, UiPalette.EMBER_RED, false, 1.0)
	ci.draw_rect(r.grow(-1.0), UiPalette.BLOOD, false, 1.0)
	for c: Vector2 in [Vector2(-1, -1), Vector2(size.x - 1.0, -1), Vector2(-1, size.y - 1.0), Vector2(size.x - 1.0, size.y - 1.0)]:
		ci.draw_rect(Rect2(c, Vector2(2, 2)), UiPalette.GOLD)


# A small ink question mark for a relic not yet found.
func _question() -> void:
	var c: Vector2 = (size / 2.0).floor()
	var ink: Color = UiPalette.OAK
	for px: Vector2 in [Vector2(-2, -5), Vector2(-1, -6), Vector2(0, -6), Vector2(1, -6), Vector2(2, -5), Vector2(2, -4),
			Vector2(1, -3), Vector2(0, -2), Vector2(0, -1), Vector2(0, 0), Vector2(0, 3), Vector2(0, 4), Vector2(-2, -4)]:
		draw_rect(Rect2(c + px, Vector2.ONE), ink)
		draw_rect(Rect2(c + px + Vector2(1, 0), Vector2.ONE), ink)


## The overlay that draws a tile's ring above its figure.
class Ring:
	extends Control
	var tile: LedgerTile

	func _init(p_tile: LedgerTile) -> void:
		tile = p_tile
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		tile.draw_ring(self)
