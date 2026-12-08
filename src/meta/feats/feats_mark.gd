class_name FeatsMark
extends Node2D
## Mara's "something to claim" sign: a small chalk slate with a lit ember
## that stands over her head while a done feat is unpaid
## (design/gdd/feats.md rule 6). Code-drawn from the tavern palette, whole
## pixels; it bobs gently unless Reduce motion is on.
##
## Usage:
## [codeblock]
## FeatsMark.sync(patrons["mara"], book.claimable().size(), book, reduced)
## [/codeblock]

const P = preload("res://src/meta/tavern/tavern_palette.gd")
const NODE_NAME: StringName = &"FeatsMark"
## Where the slate stands beside the "something new to say" candle.
const BESIDE_MARKER: Vector2 = Vector2(-14, 6)  # [lane:screens] left of the candle, which now stands beside the name plate (screens round 5)

## Lines waiting to be claimed (the slate hides at 0).
var count: int = 0
var bob_px: float = 1.5
var bob_hz: float = 0.9
var still: bool = false
var _home: Vector2 = Vector2.ZERO
var _t: float = 0.0


## Shows, updates or hides the slate on [param patron] (Mara's view) for
## [param count] claimable feats. Safe to call on every refresh.
static func sync(patron: Node2D, count: int, book: FeatBook, reduced_motion: bool = false) -> FeatsMark:
	if patron == null:
		return null
	var mark: FeatsMark = patron.get_node_or_null(NodePath(NODE_NAME)) as FeatsMark
	if mark == null:
		if count <= 0:
			return null
		mark = FeatsMark.new()
		mark.name = NODE_NAME
		mark.z_index = 2
		patron.add_child(mark)
	mark.count = count
	mark.visible = count > 0
	mark.still = reduced_motion
	if book != null:
		mark.bob_px = book.ui_num("mark_bob_px", mark.bob_px)
		mark.bob_hz = book.ui_num("mark_bob_hz", mark.bob_hz)
	var at: Vector2 = Vector2(0, -96)
	if patron.has_method(&"marker_position"):
		at = patron.call(&"marker_position")
	mark._home = (at + BESIDE_MARKER).round()
	mark.position = mark._home
	mark.queue_redraw()
	return mark


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	var lift: float = 0.0 if still else roundf(sin(_t * TAU * bob_hz) * bob_px)
	position = _home + Vector2(0, lift)
	queue_redraw()


func _draw() -> void:
	# An oak-framed slate, 11 by 13, standing on the marker's base line.
	draw_rect(Rect2(-6, -14, 12, 14), P.N1)
	draw_rect(Rect2(-5, -13, 10, 12), P.W5)
	draw_rect(Rect2(-4, -12, 8, 10), P.N3)
	# Two chalk lines, the first one struck.
	draw_rect(Rect2(-3, -10, 5, 1), P.N8)
	draw_rect(Rect2(-3, -8, 4, 1), P.N8)
	draw_rect(Rect2(-3, -6, 6, 1), P.N8)
	draw_rect(Rect2(-3, -4, 3, 1), P.N8)
	# The ember owed, glowing at the corner.
	var glow: float = 1.0 if still else 0.5 + 0.5 * sin(_t * 7.0)
	draw_circle(Vector2(5, -13), 7.0, Color(P.H5, 0.22 + 0.16 * glow))
	draw_rect(Rect2(2, -16, 6, 6), P.N1)
	draw_rect(Rect2(3, -15, 4, 4), P.F6 if glow > 0.4 else P.F5)
	draw_rect(Rect2(4, -15, 2, 2), P.N8)
