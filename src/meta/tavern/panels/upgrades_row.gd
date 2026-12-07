class_name UpgradesRow
extends Button
## One job on Mara's "Fix up the place" list (design/gdd/tavern-upgrades.md,
## UI): a tick box, the job's name, and its price on an Ember tag. A job
## that can be paid for now glows, a short one shows its price dimmed, a
## locked one is greyed with a padlock, a done one is ticked, struck and
## stamped. Text sizes come from the shared theme (the Text size setting
## reaches every line).

const P = preload("res://src/meta/tavern/tavern_palette.gd")
## The board the list is written on (the colour behind the text).
const BOARD: Color = P.N2

var upgrade_id: String = ""
var state: TavernUpgrades.State = TavernUpgrades.State.AVAILABLE
## Reduce motion: no pulse.
var still: bool = false
var _list: TavernUpgrades
var _box: Control
var _title: Label
var _strike: Control
var _stamp: PanelContainer
var _amount: Label
var _icon: PixelIcon
var _t: float = 0.0


func _init(list: TavernUpgrades, id: String) -> void:
	_list = list
	upgrade_id = id
	focus_mode = Control.FOCUS_ALL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var clear := StyleBoxEmpty.new()
	var lit := StyleBoxFlat.new()
	lit.bg_color = P.N3
	var down := StyleBoxFlat.new()
	down.bg_color = P.N4
	add_theme_stylebox_override(&"normal", clear)
	add_theme_stylebox_override(&"hover", lit)
	add_theme_stylebox_override(&"pressed", down)
	add_theme_stylebox_override(&"hover_pressed", down)
	add_theme_stylebox_override(&"disabled", clear)
	add_theme_stylebox_override(&"focus", UiKit.focus_ring())
	focus_entered.connect(func() -> void: add_theme_stylebox_override(&"normal", lit))
	focus_exited.connect(func() -> void: add_theme_stylebox_override(&"normal", clear))
	var line := HBoxContainer.new()
	line.set_anchors_preset(Control.PRESET_FULL_RECT)
	line.offset_left = 4
	line.offset_right = -4
	line.add_theme_constant_override("separation", 5)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(line)
	_box = Control.new()
	_box.custom_minimum_size = Vector2(9, 9)
	_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.draw.connect(_draw_box)
	line.add_child(_box)
	_title = Label.new()
	_title.theme_type_variation = &"LabelBody"
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.clip_text = true
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(_title)
	_strike = Control.new()
	_strike.set_anchors_preset(Control.PRESET_FULL_RECT)
	_strike.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_strike.draw.connect(_draw_strike)
	_title.add_child(_strike)
	_stamp = PanelContainer.new()
	_stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stamp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var ink: Color = UiPalette.readable_on(P.L3, BOARD)
	var edge := StyleBoxFlat.new()
	edge.bg_color = Color(BOARD, 0.9)
	edge.border_color = ink
	edge.set_border_width_all(1)
	edge.content_margin_left = 3
	edge.content_margin_right = 3
	_stamp.add_theme_stylebox_override(&"panel", edge)
	var word := Label.new()
	word.text = list.text("stamp", "DONE")
	word.theme_type_variation = &"LabelMicro"
	word.add_theme_color_override(&"font_color", ink)
	word.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stamp.add_child(word)
	line.add_child(_stamp)
	var tag := PanelContainer.new()
	tag.add_theme_stylebox_override(&"panel", UiKit.nine(&"panel-tag_normal", Vector4(3, 0, 4, 0)))
	tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inner := HBoxContainer.new()
	inner.add_theme_constant_override("separation", 2)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_child(inner)
	_icon = PixelIcon.new()
	_icon.icon = &"ember"
	_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(_icon)
	_amount = Label.new()
	_amount.theme_type_variation = &"LabelMicro"
	_amount.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(_amount)
	line.add_child(tag)


func _ready() -> void:
	_fit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED and is_inside_tree():
		_fit()


func _process(delta: float) -> void:
	_t += delta
	_box.queue_redraw()


## Re-reads the job's state for a purse of [param embers] and redraws.
func refresh(embers: int) -> void:
	state = _list.state(upgrade_id, embers)
	var locked: bool = state == TavernUpgrades.State.TIER_LOCKED or state == TavernUpgrades.State.REQ_LOCKED
	_title.text = str(_list.def(upgrade_id).get("name", upgrade_id))
	tooltip_text = _title.text
	_amount.text = str(_list.price(upgrade_id))
	_stamp.visible = state == TavernUpgrades.State.DONE
	var ink: Color = P.N7
	match state:
		TavernUpgrades.State.AVAILABLE:
			ink = P.H6
		TavernUpgrades.State.DONE:
			ink = UiPalette.readable_on(P.N6, BOARD)
		TavernUpgrades.State.SHORT:
			ink = P.N7
		_:
			ink = UiPalette.readable_on(P.N5, BOARD)
	_title.add_theme_color_override(&"font_color", ink)
	var on_tag: Color = UiKit.surface(&"tag")
	_amount.add_theme_color_override(&"font_color", UiPalette.readable_on(P.F4 if state == TavernUpgrades.State.AVAILABLE else P.N6, on_tag))
	_icon.modulate = Color(1, 1, 1, 0.5) if locked or state == TavernUpgrades.State.DONE else Color.WHITE
	set_process(state == TavernUpgrades.State.AVAILABLE and not still)
	_box.queue_redraw()
	_strike.queue_redraw()


# The line is as tall as its text, never under 17 px.
func _fit() -> void:
	var font: Font = get_theme_font(&"font", &"LabelBody")
	var fs: int = get_theme_font_size(&"font_size", &"LabelBody")
	var h: float = font.get_height(fs) if font != null else 13.0
	custom_minimum_size.y = maxf(17.0, ceilf(h) + 4.0)


func _draw_box() -> void:
	var r := Rect2(0, 0, 9, 9)
	match state:
		TavernUpgrades.State.AVAILABLE:
			var glow: float = 1.0 if still else 0.5 + 0.5 * sin(_t * 5.0)
			_box.draw_rect(r.grow(1), Color(P.F5, 0.25 + 0.3 * glow), false, 1.0)
			_box.draw_rect(r, P.H5, false, 1.0)
			_box.draw_rect(Rect2(3, 3, 4, 4), P.F5 if glow > 0.35 else P.F4)
		TavernUpgrades.State.DONE:
			_box.draw_rect(r, P.N5, false, 1.0)
			for p: Vector2i in [Vector2i(2, 5), Vector2i(3, 6), Vector2i(4, 7), Vector2i(5, 6), Vector2i(6, 5), Vector2i(7, 4), Vector2i(8, 3)]:
				_box.draw_rect(Rect2(p.x - 1, p.y - 1, 1, 2), P.L3)
		TavernUpgrades.State.SHORT:
			_box.draw_rect(r, P.N6, false, 1.0)
		_:
			# A small padlock.
			_box.draw_rect(Rect2(2, 4, 5, 5), P.N5)
			_box.draw_rect(Rect2(3, 1, 3, 1), P.N5)
			_box.draw_rect(Rect2(2, 2, 1, 2), P.N5)
			_box.draw_rect(Rect2(6, 2, 1, 2), P.N5)
			_box.draw_rect(Rect2(4, 6, 1, 2), P.N2)


func _draw_strike() -> void:
	if state != TavernUpgrades.State.DONE:
		return
	var font: Font = _title.get_theme_font(&"font")
	var fs: int = _title.get_theme_font_size(&"font_size")
	var w: float = minf(font.get_string_size(_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 4.0, _strike.size.x)
	var y: float = roundf(_strike.size.y / 2.0) + 1.0
	var x: int = 0
	while x < int(w):
		var seg: int = mini(6, int(w) - x)
		var dy: float = 1.0 if (x / 6) % 3 == 1 else 0.0
		_strike.draw_rect(Rect2(x - 1, y - dy, seg, 1), P.N6)
		x += seg
