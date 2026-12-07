class_name TalePageBullet
extends Control
## A small ink diamond that marks one change on a tale page.

const P = preload("res://src/meta/tavern/tavern_palette.gd")

## Ink colour of the diamond.
var colour: Color = P.F2


func _init() -> void:
	custom_minimum_size = Vector2(6, 12)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	# A 5 x 5 diamond centred on the first line of text.
	var cx: float = 2.0
	var cy: float = 6.0
	draw_rect(Rect2(cx, cy - 2.0, 1.0, 5.0), colour)
	draw_rect(Rect2(cx - 1.0, cy - 1.0, 3.0, 3.0), colour)
	draw_rect(Rect2(cx - 2.0, cy, 5.0, 1.0), colour)
