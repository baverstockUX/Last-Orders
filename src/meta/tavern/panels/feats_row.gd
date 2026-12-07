class_name FeatsRow
extends Button
## One chalked line on Mara's tab (design/gdd/feats.md, UI): a tick box,
## the feat's title, and its Embers on the right. An open line is plain
## chalk, a claimable one glows with a lit box and a Flame tag, a claimed
## one is struck through and stamped. [method play_claim] plays the strike
## and the stamp. Text sizes come from the shared theme, so the Text size
## setting reaches every line.

const P = preload("res://src/meta/tavern/tavern_palette.gd")
## The slate the lines are chalked on (the colour behind the text).
const SLATE: Color = P.N2

enum State { OPEN, CLAIMABLE, CLAIMED }

var feat_id: String = ""
var state: State = State.OPEN
## Strike progress 0 to 1 (1 on a claimed line).
var strike_u: float = 0.0
## Reduce motion: no pulse, no stamp slam.
var still: bool = false
var _book: FeatBook
var _box: Control
var _title: Label
var _strike: Control
var _amount: Label
var _tag: PanelContainer
var _icon: PixelIcon
var _stamp: PanelContainer
var _stamp_slot: Control
var _turn_deg: float = -8.0
## The Gentle Nights moon beside the title, shown by [method mark_gentle].
var _moon: GentleMoonIcon
## "Earned on a Gentle Night", or "" on an ordinary feat.
var gentle_text: String = ""
var _t: float = 0.0


func _init(book: FeatBook, id: String) -> void:
	_book = book
	feat_id = id
	_turn_deg = book.ui_num("stamp_turn_deg", _turn_deg)
	focus_mode = Control.FOCUS_ALL
	clip_contents = false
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
	_moon = GentleMoonIcon.new()
	_moon.custom_minimum_size = Vector2(12, 12)
	_moon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_moon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_moon.visible = false
	line.add_child(_moon)
	# The stamp sits in a plain holder: a container would square it up
	# again every time the line is laid out.
	_stamp_slot = Control.new()
	_stamp_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stamp_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_stamp = PanelContainer.new()
	_stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ink: Color = UiPalette.readable_on(P.F4, SLATE)
	var edge := StyleBoxFlat.new()
	edge.bg_color = Color(SLATE, 0.9)
	edge.border_color = ink
	edge.set_border_width_all(1)
	edge.content_margin_left = 3
	edge.content_margin_right = 3
	_stamp.add_theme_stylebox_override(&"panel", edge)
	var word := Label.new()
	word.text = book.text("stamp", "PAID")
	word.theme_type_variation = &"LabelMicro"
	word.add_theme_color_override(&"font_color", ink)
	word.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stamp.add_child(word)
	_stamp_slot.add_child(_stamp)
	_stamp.minimum_size_changed.connect(_seat_stamp)
	line.add_child(_stamp_slot)
	_tag = PanelContainer.new()
	_tag.add_theme_stylebox_override(&"panel", UiKit.nine(&"panel-tag_normal", Vector4(3, 0, 4, 0)))
	_tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inner := HBoxContainer.new()
	inner.add_theme_constant_override("separation", 2)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tag.add_child(inner)
	_icon = PixelIcon.new()
	_icon.icon = &"ember"
	_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(_icon)
	_amount = Label.new()
	_amount.theme_type_variation = &"LabelMicro"
	_amount.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(_amount)
	line.add_child(_tag)
	refresh()


func _ready() -> void:
	_fit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED and is_inside_tree():
		_fit()


func _process(delta: float) -> void:
	if state == State.CLAIMABLE and not still:
		_t += delta
		_box.queue_redraw()


## Re-reads the feat from the book and redraws the line.
func refresh() -> void:
	state = State.CLAIMED if _book.is_claimed(feat_id) else (State.CLAIMABLE if _book.is_claimable(feat_id) else State.OPEN)
	_title.text = _book.title(feat_id)
	tooltip_text = _title.text if gentle_text.is_empty() else "%s\n%s" % [_title.text, gentle_text]
	_moon.visible = not gentle_text.is_empty()
	_amount.text = str(_book.reward(feat_id))
	_stamp_slot.visible = state == State.CLAIMED
	_seat_stamp()
	strike_u = 1.0 if state == State.CLAIMED else 0.0
	var chalk: Color = P.N7
	match state:
		State.CLAIMABLE:
			chalk = P.H6
		State.CLAIMED:
			chalk = UiPalette.readable_on(P.N6, SLATE)
	_title.add_theme_color_override(&"font_color", chalk)
	var on_tag: Color = UiKit.surface(&"tag")
	_amount.add_theme_color_override(&"font_color", UiPalette.readable_on(P.F4 if state == State.CLAIMABLE else P.N6, on_tag))
	_icon.modulate = Color.WHITE if state != State.CLAIMED else Color(1, 1, 1, 0.55)
	set_process(state == State.CLAIMABLE)
	_box.queue_redraw()
	_strike.queue_redraw()


## Marks the line as earned on a Gentle Night: a small moon beside the
## title and [param text] in the tooltip ("" clears the mark).
func mark_gentle(text: String) -> void:
	gentle_text = text
	refresh()


## Where the Embers leave from (global), the middle of the Ember tag.
func tag_centre() -> Vector2:
	return _tag.get_global_rect().get_center()


## Plays the claim on a line the book already holds as claimed: the chalk
## strike over [param strike_s], then the stamp landing from
## [param stamp_scale] at [param turn_deg] over [param stamp_s]. With
## [member still] the line simply shows as paid.
func play_claim(strike_s: float, stamp_s: float, stamp_scale: float, turn_deg: float) -> void:
	refresh()
	if still:
		return
	strike_u = 0.0
	_stamp.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_method(_set_strike, 0.0, 1.0, maxf(strike_s, 0.01))
	_turn_deg = turn_deg
	tw.tween_callback(func() -> void:
		_seat_stamp()
		_stamp.scale = Vector2.ONE * stamp_scale
		_stamp.modulate.a = 1.0)
	tw.tween_property(_stamp, "scale", Vector2.ONE, maxf(stamp_s, 0.01)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Holds the claim motion at [param u] (0 to 1) for evidence captures.
func hold_claim(u: float, stamp_scale: float, turn_deg: float) -> void:
	refresh()
	_set_strike(clampf(u * 2.0, 0.0, 1.0))
	_turn_deg = turn_deg
	_seat_stamp()
	_stamp.modulate.a = 1.0 if u > 0.5 else 0.0
	_stamp.scale = Vector2.ONE * lerpf(stamp_scale, 1.0, clampf(u * 2.0 - 1.0, 0.0, 1.0))


# Sizes the stamp to its word, turned a little about its middle.
func _seat_stamp() -> void:
	var s: Vector2 = _stamp.get_combined_minimum_size()
	_stamp_slot.custom_minimum_size = s
	_stamp.size = s
	_stamp.position = Vector2.ZERO
	_stamp.pivot_offset = (s / 2.0).round()
	_stamp.rotation_degrees = _turn_deg


func _set_strike(u: float) -> void:
	strike_u = u
	_strike.queue_redraw()


# The line is as tall as its text, never under the 17 px plank rows.
func _fit() -> void:
	var font: Font = get_theme_font(&"font", &"LabelBody")
	var fs: int = get_theme_font_size(&"font_size", &"LabelBody")
	var h: float = font.get_height(fs) if font != null else 13.0
	custom_minimum_size.y = maxf(17.0, ceilf(h) + 4.0)


func _draw_box() -> void:
	var r := Rect2(0, 0, 9, 9)
	match state:
		State.OPEN:
			_box.draw_rect(r, P.N6, false, 1.0)
		State.CLAIMABLE:
			var glow: float = 1.0 if still else 0.5 + 0.5 * sin(_t * 5.0)
			_box.draw_rect(r.grow(1), Color(P.F5, 0.25 + 0.3 * glow), false, 1.0)
			_box.draw_rect(r, P.H5, false, 1.0)
			_box.draw_rect(Rect2(3, 3, 4, 4), P.F5 if glow > 0.35 else P.F4)
			_box.draw_rect(Rect2(4, 3, 2, 2), P.F6)
		State.CLAIMED:
			_box.draw_rect(r, P.N5, false, 1.0)
			# A chalk tick.
			for p: Vector2i in [Vector2i(2, 5), Vector2i(3, 6), Vector2i(4, 7), Vector2i(5, 6), Vector2i(6, 5), Vector2i(7, 4), Vector2i(8, 3)]:
				_box.draw_rect(Rect2(p.x - 1, p.y - 1, 1, 2), P.L3)


func _draw_strike() -> void:
	if strike_u <= 0.0:
		return
	var font: Font = _title.get_theme_font(&"font")
	var fs: int = _title.get_theme_font_size(&"font_size")
	var w: float = minf(font.get_string_size(_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 4.0, _strike.size.x)
	var y: float = roundf(_strike.size.y / 2.0) + 1.0
	var reach: int = int(w * clampf(strike_u, 0.0, 1.0))
	# A hand-drawn chalk line: 1 px, stepping a pixel now and then.
	var x: int = 0
	while x < reach:
		var seg: int = mini(6, reach - x)
		var dy: float = 1.0 if (x / 6) % 3 == 1 else 0.0
		_strike.draw_rect(Rect2(x - 1, y - dy, seg, 1), P.N8)
		x += seg
