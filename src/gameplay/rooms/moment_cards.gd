class_name MomentCards
extends Control
## The screen-space parts of the staged moments, on their own CanvasLayer
## above the HUD: the letterbox bars and the boss name card (boss entrance),
## and the "The night ends" title card (player death). [RoomMoments] drives
## the weights each frame; this class only lays out and draws. Text uses the
## title font role at the player's Text size, with the Ink outline. The
## boss card sits in a column at one side of the screen, opposite the boss,
## so the name never covers it; a long name wraps onto a second line.

## Side margin kept clear around card text, in px.
const MARGIN_PX: float = 24.0
## Share of the view width the boss card's column takes.
const COLUMN_SHARE: float = 0.56
## Gap between the boss name, its rule and the caption, in px.
const RULE_GAP_PX: float = 5.0
## Where the death title sits, as a fraction of the view height.
const DEATH_TITLE_Y: float = 0.36

var _top: ColorRect
var _bottom: ColorRect
var _boss_name: Label
var _boss_rule: ColorRect
var _boss_caption: Label
var _death_title: Label
var _death_rule: ColorRect


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top = _bar()
	_bottom = _bar()
	_boss_name = _label(&"title", RoomPalette.CANDLE)
	_boss_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_boss_rule = _rule(RoomPalette.EMBER_RED)
	_boss_caption = _label(&"body", RoomPalette.STRAW)
	_boss_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_boss_caption.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_death_title = _label(&"title", RoomPalette.CANDLE)
	_death_rule = _rule(RoomPalette.HONEY)
	set_bars(0.0, 0.0)
	set_boss_card(0.0, 1.0)
	set_death_title(0.0)


## The two bar rectangles (top, bottom) for a view of [param view] px, bars
## [param bar_px] tall and slid in by [param k] (0 off screen, 1 fully in).
## Whole pixels, so the edges never shimmer.
static func bar_rects(view: Vector2, bar_px: float, k: float) -> Array[Rect2]:
	var h: float = roundf(bar_px * clampf(k, 0.0, 1.0))
	var out: Array[Rect2] = [Rect2(0.0, 0.0, view.x, h), Rect2(0.0, view.y - h, view.x, h)]
	return out


## Slides the letterbox bars to weight [param k].
func set_bars(k: float, bar_px: float) -> void:
	KeyHintBar.cinematic = k > 0.0
	var rects: Array[Rect2] = bar_rects(_view(), bar_px, k)
	_top.position = rects[0].position
	_top.size = rects[0].size
	_bottom.position = rects[1].position
	_bottom.size = rects[1].size
	_top.visible = rects[0].size.y > 0.0
	_bottom.visible = _top.visible


## The column the boss card sits in: [param side] -1 is the left of the
## view, 1 the right (the room puts the boss on the other side).
static func card_column(view: Vector2, side: int) -> Rect2:
	var w: float = roundf(view.x * COLUMN_SHARE) - MARGIN_PX
	var x: float = MARGIN_PX if side < 0 else view.x - MARGIN_PX - w
	return Rect2(x, 0.0, w, view.y)


## Sets the boss name and the Tale caption (may be empty) and lays them out
## in the column on [param side] (-1 left, 1 right), aligned to the screen
## edge. A long name wraps onto a second line rather than shrinking.
func show_boss_card(title: String, caption: String, side: int = -1) -> void:
	var view: Vector2 = _view()
	var col: Rect2 = card_column(view, side)
	var align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT if side < 0 else HORIZONTAL_ALIGNMENT_RIGHT
	_boss_name.horizontal_alignment = align
	_boss_name.text = title
	_boss_name.size = Vector2(col.size.x, 0.0)
	var name_h: float = float(_boss_name.get_line_count() * _boss_name.get_line_height())
	_boss_caption.horizontal_alignment = align
	_boss_caption.text = "\"%s\"" % caption if caption != "" else ""
	_boss_caption.size = Vector2(col.size.x, 0.0)
	var caption_h: float = float(_boss_caption.get_line_count() * _boss_caption.get_line_height()) if caption != "" else 0.0
	var y: float = roundf((view.y - (name_h + RULE_GAP_PX * 2.0 + caption_h)) * 0.5)
	_boss_name.position = Vector2(col.position.x, y)
	_boss_name.size = Vector2(col.size.x, name_h)
	_boss_name.pivot_offset = _boss_name.size * 0.5
	var rule_w: float = roundf(col.size.x * 0.5)
	_boss_rule.size = Vector2(rule_w, 2.0)
	_boss_rule.position = Vector2(col.position.x if side < 0 else col.end.x - rule_w, y + name_h + RULE_GAP_PX - 1.0)
	_boss_caption.position = Vector2(col.position.x, y + name_h + RULE_GAP_PX * 2.0)
	_boss_caption.size = Vector2(col.size.x, caption_h)


## The boss card's opacity (0 hides it) and the name's slam scale.
func set_boss_card(alpha: float, name_scale: float) -> void:
	var a: float = clampf(alpha, 0.0, 1.0)
	_boss_name.visible = a > 0.0
	_boss_rule.visible = a > 0.0
	_boss_caption.visible = a > 0.0 and _boss_caption.text != ""
	_boss_name.modulate.a = a
	_boss_name.scale = Vector2(name_scale, name_scale)
	# The rule and caption arrive once the name has landed.
	var settled: float = a if name_scale <= 1.01 else 0.0
	_boss_rule.modulate.a = settled
	_boss_caption.modulate.a = settled


## Sets the death title text and lays it out.
func show_death_title(title: String) -> void:
	var view: Vector2 = _view()
	_death_title.text = title
	_fit(_death_title, view.x - MARGIN_PX * 2.0)
	var size_px: Vector2 = _death_title.get_minimum_size()
	var y: float = roundf(view.y * DEATH_TITLE_Y)
	_place(_death_title, Vector2(view.x * 0.5, y + size_px.y * 0.5), Vector2(view.x - MARGIN_PX * 2.0, size_px.y))
	var rule_w: float = clampf(size_px.x * 0.5, 48.0, view.x - MARGIN_PX * 2.0)
	_death_rule.size = Vector2(roundf(rule_w), 2.0)
	_death_rule.position = Vector2(roundf((view.x - rule_w) * 0.5), y + size_px.y + 3.0)


## The death title's opacity (0 hides it).
func set_death_title(alpha: float) -> void:
	var a: float = clampf(alpha, 0.0, 1.0)
	_death_title.visible = a > 0.0
	_death_rule.visible = a > 0.0
	_death_title.modulate.a = a
	_death_rule.modulate.a = a


func _view() -> Vector2:
	return get_viewport_rect().size if is_inside_tree() else Vector2(640, 360)


# A name wider than the space left drops from the title to the heading role.
func _fit(label: Label, max_w: float) -> void:
	UiThemeBuilder.style_world_label(label, &"title", label.get_theme_color(&"font_color"))
	if label.get_minimum_size().x > max_w:
		UiThemeBuilder.style_world_label(label, &"heading", label.get_theme_color(&"font_color"))


func _place(label: Label, centre: Vector2, size_px: Vector2) -> void:
	label.size = size_px
	label.position = (centre - size_px * 0.5).round()


func _bar() -> ColorRect:
	var r := ColorRect.new()
	r.color = RoomPalette.INK
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	return r


func _rule(colour: Color) -> ColorRect:
	var r := ColorRect.new()
	r.color = colour
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	return r


func _label(role: StringName, colour: Color) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UiThemeBuilder.style_world_label(l, role, colour)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _exit_tree() -> void:
	KeyHintBar.cinematic = false
