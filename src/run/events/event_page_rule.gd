class_name EventPageRule
extends Control
## A printer's rule under the event page's title: a 1 px ink line with a
## small diamond in the middle (the dice-and-cards motif), drawn on whole
## pixels in the theme's [code]LabelInk[/code] colour so the UI kit's ink
## reaches it.


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var ink: Color = get_theme_color(&"font_color", &"LabelInk")
	var w: float = floorf(size.x)
	var cy: float = floorf(size.y / 2.0)
	var cx: float = floorf(w / 2.0)
	draw_rect(Rect2(0, cy, cx - 6, 1), ink)
	draw_rect(Rect2(cx + 7, cy, w - cx - 7, 1), ink)
	# diamond, 5 px tall, built from rows so it stays crisp
	for r: int in 3:
		draw_rect(Rect2(cx - r, cy - 2 + r, 1 + r * 2, 1), ink)
	for r: int in 2:
		draw_rect(Rect2(cx - 1 + r, cy + 1 + r, 3 - r * 2, 1), ink)
	# end dots
	draw_rect(Rect2(cx - 4, cy, 1, 1), ink)
	draw_rect(Rect2(cx + 4, cy, 1, 1), ink)
