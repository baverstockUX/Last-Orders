class_name PrologueLedger
extends Control
## A Ledger page of the opening story (design/gdd/opening-story.md, Page 0
## and Page 6): Tobin's book open full screen, drawn with the tale book's
## spread ([TalePanel]). The heading sits on the left page in his hand;
## the narration types on the right page ([member body], typed by
## [PrologueView]). Page 6 then draws the Newcomer's line in red, left
## unfinished, and his initial.

## The narration label (typed by the view).
var body: Label
## How much of the red line is drawn, 0 to 1.
var red_line: float = 0.0:
	set(v):
		red_line = clampf(v, 0.0, 1.0)
		if _line != null:
			_line.queue_redraw()
var _line: Control
var _sign: Label
var _book: TextureRect


## Builds the page. [param heading] goes on the left page; [param sign]
## (empty: none) shows under the narration once [method show_sign] runs.
func build(heading: String, sign: String) -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var shade := ColorRect.new()
	shade.color = UiPalette.INK
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	_book = TextureRect.new()
	_book.texture = TalePanel.SPREAD
	_book.position = TalePanel.BOOK_POS
	_book.size = TalePanel.BOOK_SIZE
	_book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_book)
	UiKit.use_ink(_book)
	var left: Rect2 = TalePanel.LEFT_PAGE
	var right: Rect2 = TalePanel.RIGHT_PAGE
	var head := _ink(heading, &"LabelInkTitle", UiPalette.CHAR, left.size.x - 24.0)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.position = left.position + Vector2(12, 96)
	_book.add_child(head)
	var rule := TextureRect.new()
	rule.texture = TalePanel.RULE
	rule.position = Vector2(roundf(left.position.x + (left.size.x - TalePanel.RULE.get_width()) / 2.0), left.position.y + 150.0)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book.add_child(rule)
	body = _ink("", &"LabelInk", UiPalette.SOOT, right.size.x - 24.0)
	body.position = right.position + Vector2(12, 40)
	_book.add_child(body)
	_line = Control.new()
	_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_line.set_anchors_preset(Control.PRESET_FULL_RECT)
	_line.draw.connect(_draw_line)
	_book.add_child(_line)
	_sign = _ink(sign, &"LabelInk", UiPalette.CHAR, 0.0)
	_sign.visible = false
	_book.add_child(_sign)


## Shows Tobin's initial under the narration (and under the red line).
func show_sign() -> void:
	if _sign.text.is_empty():
		return
	_sign.position = Vector2(TalePanel.RIGHT_PAGE.end.x - 12.0 - _sign.get_minimum_size().x, _line_y() + 10.0)
	_sign.visible = true


func _line_y() -> float:
	return body.position.y + maxf(body.size.y, body.get_minimum_size().y) + 12.0


# The Newcomer's line in red ink (book px): a stroke that stops short of
# the margin, unfinished, with the nib's last blot.
func _draw_line() -> void:
	if red_line <= 0.0 or body == null:
		return
	var x0: float = body.position.x
	var y: float = roundf(_line_y())
	var full: float = TalePanel.RIGHT_PAGE.size.x * 0.62
	var w: float = roundf(full * red_line)
	_line.draw_rect(Rect2(x0, y, w, 2), UiPalette.BLOOD)
	_line.draw_rect(Rect2(x0 + 2.0, y + 2.0, maxf(0.0, w - 6.0), 1), UiPalette.WINE)
	if red_line >= 1.0:
		_line.draw_rect(Rect2(x0 + w, y - 1.0, 2, 4), UiPalette.BLOOD)


func _ink(text: String, variation: StringName, colour: Color, width: float) -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = variation
	l.add_theme_color_override(&"font_color", colour)
	if width > 0.0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(width, 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
