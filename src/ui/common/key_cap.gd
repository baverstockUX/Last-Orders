class_name KeyCap
extends Control
## One keyboard key, for [KeyHintBar] and the menus' key glyphs: the kit's
## chamfered pixel keycap ([code]ui_keycap_normal_12x12.png[/code], a 9-slice
## with an Ink outline, an Ash top rail, a Dusk face and an Umbra and Soot
## front edge, lit from the top) with the key's name on it in the UI font,
## or a pixel arrow for the arrow keys. The name is drawn in capitals, as
## a keyboard prints it ([method legend]), so no descender (the p of
## "Space") runs into the front edge. Every edge, the name and the arrow
## sit on whole pixels; with a pixel font the name is drawn at a whole
## multiple of the font's native size ([method UiFonts.crisp_size]).
## A strip keeps the cap quiet by modulate, never by a different shape.
## [codeblock]
## var cap := KeyCap.make("Esc", UiThemeBuilder.role_size(&"micro"), UiPalette.BONE)
## row.add_child(cap)
## [/codeblock]

## Text on the cap, or "Up", "Down", "Left", "Right" for an arrow.
var key_text: String = ""
## Font size of the key name (snapped to a crisp size when drawn).
var font_size: int = 10
## Colour of the name or arrow.
var colour: Color = UiPalette.BONE
## The font for the key name; the theme's Label font when null.
var font_override: Font = null

## Face pixels either side of the name, inside the Ink outline.
const PAD_X: int = 3
## Rows above the capitals: the Ink outline, the rail and one face row.
const PAD_TOP: int = 3
## Rows below the capitals: one face row, the two-row front edge and Ink.
const PAD_BOTTOM: int = 4
## Arrow bitmaps pointing up and left, one string per row ("#" is a pixel);
## down and right are their mirrors.
const ARROW_UP: PackedStringArray = ["...#...", "..###..", ".#####.", "#######"]
const ARROW_LEFT: PackedStringArray = ["...#", "..##", ".###", "####", ".###", "..##", "...#"]

static var _box: StyleBoxTexture


## A cap reading [param text] at [param size] px in [param p_colour].
static func make(text: String, size: int, p_colour: Color, p_font: Font = null) -> KeyCap:
	var cap := KeyCap.new()
	cap.font_override = p_font
	cap.key_text = text
	cap.font_size = size
	cap.colour = p_colour
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return cap


## Width and height, in whole pixels, of a cap for [param text] at
## [param size] in [param font]: the name's cap height plus
## [constant PAD_TOP] and [constant PAD_BOTTOM]; at least square.
static func cap_size(text: String, size: int, font: Font) -> Vector2:
	if font == null:
		font = ThemeDB.fallback_font
	var px: int = UiFonts.crisp_size(font, size)
	var h: int = PAD_TOP + roundi(UiFonts.font_cap(font, size)) + PAD_BOTTOM
	if KeyHintModel.is_arrow(text):
		return Vector2(h, h)
	var tw: int = ceili(font.get_string_size(legend(text), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)
	return Vector2(maxi(h, tw + 2 * (PAD_X + 1)), h)


## What the cap prints for key [param text]: its name in capitals.
static func legend(text: String) -> String:
	return text.to_upper()


## The kit keycap 9-slice every cap draws (shared).
static func box() -> StyleBoxTexture:
	if _box == null:
		_box = UiKit.nine(&"keycap_normal")
	return _box


## Whole-pixel scale of the arrow for a name of cap height [param cap].
static func arrow_scale(cap: float) -> int:
	return maxi(1, floori(cap / 7.0 + 0.25))


func _get_minimum_size() -> Vector2:
	return cap_size(key_text, font_size, _font())


func _draw() -> void:
	var f: Font = _font()
	var s: Vector2 = cap_size(key_text, font_size, f)
	draw_style_box(box(), Rect2(Vector2.ZERO, s))
	var cap: int = roundi(UiFonts.font_cap(f, font_size))
	if KeyHintModel.is_arrow(key_text):
		_draw_arrow(s, cap)
		return
	var px: int = UiFonts.crisp_size(f, font_size)
	var shown: String = legend(key_text)
	var tw: int = ceili(f.get_string_size(shown, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)
	var base := Vector2(floorf((s.x - tw) * 0.5), PAD_TOP + cap)
	draw_string(f, base, shown, HORIZONTAL_ALIGNMENT_LEFT, -1, px, colour)


func _draw_arrow(s: Vector2, cap: int) -> void:
	var k: int = arrow_scale(cap)
	var rows: PackedStringArray = ARROW_LEFT if key_text in ["Left", "Right"] else ARROW_UP
	var flip_x: bool = key_text == "Right"
	var flip_y: bool = key_text == "Down"
	var bw: int = rows[0].length() * k
	var bh: int = rows.size() * k
	var face_top: int = PAD_TOP - 1
	var face_h: int = int(s.y) - face_top - (PAD_BOTTOM - 1)
	var origin := Vector2(floorf((s.x - bw) * 0.5), face_top + floorf((face_h - bh) * 0.5))
	for y: int in rows.size():
		var row: String = rows[rows.size() - 1 - y] if flip_y else rows[y]
		for x: int in row.length():
			var ch: String = row[row.length() - 1 - x] if flip_x else row[x]
			if ch == "#":
				draw_rect(Rect2(origin + Vector2(x * k, y * k), Vector2(k, k)), colour)


func _font() -> Font:
	if font_override != null:
		return font_override
	var f: Font = get_theme_font(&"font", &"Label") if is_inside_tree() else null
	return f if f != null else ThemeDB.fallback_font
