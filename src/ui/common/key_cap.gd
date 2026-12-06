class_name KeyCap
extends Control
## One small keyboard key drawn in code for [KeyHintBar]: a dark rounded cap
## with a thin rim and a deeper bottom edge, and the key's name on it, or an
## arrow for the arrow keys (the default font has no arrow glyphs).
## [codeblock]
## var cap := KeyCap.make("Esc", 10, UiPalette.BONE)
## row.add_child(cap)
## [/codeblock]

## Text on the cap, or "Up", "Down", "Left", "Right" for an arrow.
var key_text: String = ""
## Font size of the key name.
var font_size: int = 10
## Colour of the rim and the name.
var colour: Color = UiPalette.BONE

const PAD_X: float = 3.0
const PAD_Y: float = 1.0
const DEPTH: float = 1.0


## A cap reading [param text] at [param size] px in [param p_colour].
static func make(text: String, size: int, p_colour: Color) -> KeyCap:
	var cap := KeyCap.new()
	cap.key_text = text
	cap.font_size = size
	cap.colour = p_colour
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return cap


## Width and height of a cap for [param text] at [param size] in [param font].
static func cap_size(text: String, size: int, font: Font) -> Vector2:
	var h: float = float(size) + PAD_Y * 2.0 + DEPTH + 2.0
	if KeyHintModel.is_arrow(text) or font == null:
		return Vector2(h, h)
	var w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + PAD_X * 2.0 + 2.0
	return Vector2(maxf(w, h), h)


func _get_minimum_size() -> Vector2:
	return cap_size(key_text, font_size, _font())


func _draw() -> void:
	var s: Vector2 = cap_size(key_text, font_size, _font())
	var r := Rect2(Vector2.ZERO, s)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UiPalette.INK, 0.72)
	sb.border_color = Color(colour, 0.55)
	sb.set_border_width_all(1)
	sb.border_width_bottom = 1 + int(DEPTH)
	sb.set_corner_radius_all(2)
	draw_style_box(sb, r)
	var inner := Rect2(r.position + Vector2(1, 1), r.size - Vector2(2, 2 + DEPTH))
	if KeyHintModel.is_arrow(key_text):
		_draw_arrow(inner)
		return
	var f: Font = _font()
	if f == null:
		return
	var tw: float = f.get_string_size(key_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var asc: float = f.get_ascent(font_size)
	var desc: float = f.get_descent(font_size)
	var base := Vector2(inner.position.x + (inner.size.x - tw) * 0.5,
		inner.position.y + (inner.size.y - (asc + desc)) * 0.5 + asc)
	draw_string(f, base.round(), key_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, colour)


func _draw_arrow(inner: Rect2) -> void:
	var c: Vector2 = inner.get_center()
	var k: float = minf(inner.size.x, inner.size.y) * 0.3
	var pts: PackedVector2Array
	match key_text:
		"Up":
			pts = [c + Vector2(0, -k), c + Vector2(k, k * 0.7), c + Vector2(-k, k * 0.7)]
		"Down":
			pts = [c + Vector2(0, k), c + Vector2(-k, -k * 0.7), c + Vector2(k, -k * 0.7)]
		"Left":
			pts = [c + Vector2(-k, 0), c + Vector2(k * 0.7, -k), c + Vector2(k * 0.7, k)]
		_:
			pts = [c + Vector2(k, 0), c + Vector2(-k * 0.7, k), c + Vector2(-k * 0.7, -k)]
	draw_colored_polygon(pts, colour)


func _font() -> Font:
	var f: Font = get_theme_font(&"font", &"Label") if is_inside_tree() else null
	return f if f != null else ThemeDB.fallback_font
