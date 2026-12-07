class_name HowToPlayScreen
extends Control
## The How to Play screen (hud-and-menus.md, How to Play), opened from the
## title menu: an oak panel of short pages on the game's rules for a new
## player (the night, fighting, the d20, the tavern, the cellars, growing
## stronger, elites and bosses, and a controls table for keyboard,
## controller and touch). Words live in data/balance/how_to_play.json;
## [HowToPlayModel] picks the page and fills in each {action} with the input
## on the player's current device, so the text follows rebinds and switches
## between keys, pad buttons and touch buttons as the player does.
##
## Input: left and right, Q and E or the bumpers change page; up and down
## (or the stick, or a drag on touch, or the wheel) scroll; Esc, gamepad B,
## pause, the corner close button, a tap outside the panel and the phone's
## back gesture all close it. The footer's Previous, Next and Back buttons
## are for mouse and touch and never take focus, so the arrows always mean
## "page" and "scroll" here.
## [codeblock]
## var s := HowToPlayScreen.new()
## add_child(s)
## await s.closed
## [/codeblock]

## The player left the screen.
signal closed

const THEME: Theme = preload("res://assets/ui/theme.tres")
## Colour of key and button names inside the text.
const KEY_COLOUR: Color = UiPalette.STRAW
## Colour of section headings and list terms.
const HEAD_COLOUR: Color = UiPalette.HONEY

var model: HowToPlayModel

var _cfg: Dictionary = {}
var _ui: Dictionary = {}
var _touch: bool = false
var _tabs: TabBar
var _scroll: ScrollContainer
var _list: VBoxContainer
var _page_label: Label
var _prev: Button
var _next: Button
var _back: Button
var _hint: Label
var _closing: bool = false
var _panel: PanelContainer
var _dim: ColorRect


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = THEME
	_cfg = GameData.db.balance("how_to_play") if GameData.db != null else {}
	_ui = GameData.db.balance("ui") if GameData.db != null else {}
	model = HowToPlayModel.new(_cfg)
	_touch = _scheme() == HowToPlayModel.SCHEME_TOUCH or OS.get_cmdline_user_args().has("--touch")
	SceneRouter.input_service.mouse_motion_switches = true
	_build()
	_show_page(0)
	# The page's key names follow the device the player last touched.
	Bus.input_scheme_changed.connect(_on_scheme_changed)


func _unhandled_input(event: InputEvent) -> void:
	if _closing:
		return
	if event.is_action_pressed(&"ui_tab_next") or event.is_action_pressed(&"ui_right", true):
		_turn(1)
	elif event.is_action_pressed(&"ui_tab_prev") or event.is_action_pressed(&"ui_left", true):
		_turn(-1)
	elif event.is_action_pressed(&"ui_down", true):
		_scroll_by(1)
	elif event.is_action_pressed(&"ui_up", true):
		_scroll_by(-1)
	elif event.is_action_pressed(&"ui_accept"):
		# Confirm reads on: next page, and on the last page it closes.
		if model.page >= model.page_count() - 1:
			_close()
		else:
			_turn(1)
	elif event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		_close()
	else:
		return
	get_viewport().set_input_as_handled()


# ------------------------------------------------------------------ actions

func _turn(dir: int) -> void:
	var changed: bool = model.next_page() if dir > 0 else model.prev_page()
	if changed:
		AudioDirector.play_sfx(&"ui_move")
		_show_page(model.page)


func _scroll_by(dir: int) -> void:
	var step: int = int(_cfg.get("scroll_step_px", 28))
	_scroll.scroll_vertical = maxi(0, _scroll.scroll_vertical + dir * step)


func _close() -> void:
	if _closing:
		return
	_closing = true
	AudioDirector.play_sfx(&"ui_back")
	PanelMotion.close(_panel, queue_free, self, _dim)
	closed.emit()


func _on_scheme_changed(_s: StringName) -> void:
	if not is_inside_tree():
		return
	var touch: bool = _scheme() == HowToPlayModel.SCHEME_TOUCH
	if touch != _touch:
		_touch = touch
		for b: Button in [_prev, _next, _back]:
			b.custom_minimum_size.y = _row_h()
	_hint.visible = not _touch
	_hint.text = _hint_text()
	var keep: int = _scroll.scroll_vertical
	_show_page(model.page)
	_scroll.set_deferred(&"scroll_vertical", keep)


func _hint_text() -> String:
	if _scheme() == HowToPlayModel.SCHEME_GAMEPAD:
		return tr("LB / RB change page   Stick scrolls   B closes")
	return tr("Left / Right change page   Up / Down scroll   Esc closes")


func _scheme() -> StringName:
	return SceneRouter.input_service.scheme if SceneRouter.input_service != null else HowToPlayModel.SCHEME_KEYBOARD


# ------------------------------------------------------------------ build

func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(UiPalette.INK, 0.75)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	_dim = dim
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, int(_cfg.get("panel_margin_x", 34)))
	# The bottom margin leaves the keyboard hint strip clear of the footer.
	for side: String in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, int(_cfg.get("panel_margin_" + side, 10)))
	add_child(margin)
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"PanelOak"
	margin.add_child(panel)
	_panel = panel
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 4)
	panel.add_child(box)
	var head := HBoxContainer.new()
	box.add_child(head)
	var title := Label.new()
	title.theme_type_variation = &"LabelHeading"
	title.text = tr("How to Play")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	_hint = Label.new()
	_hint.theme_type_variation = &"LabelMicro"
	_hint.text = _hint_text()
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint.visible = not _touch
	# Clear of the corner close button.
	_hint.custom_minimum_size.x = 0
	head.add_child(_hint)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(30, 0)
	head.add_child(spacer)
	_tabs = TabBar.new()
	for t: String in model.tabs():
		_tabs.add_tab(tr(t))
	_tabs.focus_mode = Control.FOCUS_NONE
	_tabs.clip_tabs = false
	_tabs.tab_clicked.connect(func(i: int) -> void:
		if model.go_to(i):
			AudioDirector.play_sfx(&"ui_move")
			_show_page(i))
	box.add_child(_tabs)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override(&"separation", 3)
	_scroll.add_child(_list)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override(&"separation", 6)
	box.add_child(foot)
	_page_label = Label.new()
	_page_label.theme_type_variation = &"LabelMicro"
	_page_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	foot.add_child(_page_label)
	_prev = _footer_button(tr("Previous"), func() -> void: _turn(-1))
	foot.add_child(_prev)
	_next = _footer_button(tr("Next"), func() -> void: _turn(1))
	foot.add_child(_next)
	_back = _footer_button(tr("Back"), _close)
	foot.add_child(_back)
	# Corner close button, a tap outside the panel and the back gesture.
	# Cancel and pause are handled above.
	var closer: ModalCloser = ModalCloser.attach(self, panel, _close)
	closer.handle_cancel = false
	PanelMotion.open(panel, dim)


func _footer_button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.accessibility_name = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(72, _row_h())
	b.pressed.connect(cb)
	return b


## Shows page [param i] (the model's page should already be [param i]).
func show_page(i: int) -> void:
	_show_page(i)


func _show_page(i: int) -> void:
	_tabs.current_tab = i
	for c: Node in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	var scheme: StringName = HowToPlayModel.SCHEME_TOUCH if _touch else _scheme()
	for sec: Dictionary in model.sections(i):
		_add_section(sec, scheme)
	if model.is_controls_page(i):
		_add_controls_table()
	_page_label.text = tr("Page %d of %d") % [i + 1, model.page_count()]
	_scroll.scroll_vertical = 0


func _add_section(sec: Dictionary, scheme: StringName) -> void:
	var heading: String = str(sec.get("heading", ""))
	if not heading.is_empty():
		var h := Label.new()
		h.theme_type_variation = &"LabelBody"
		h.add_theme_color_override(&"font_color", HEAD_COLOUR)
		h.text = tr(heading)
		_list.add_child(h)
	var text: String = str(sec.get("text", ""))
	if not text.is_empty():
		_list.add_child(_rich(_expand(tr(text), scheme)))
	var items: Variant = sec.get("items", [])
	if items is Array:
		for it: Variant in items:
			if not (it is Array) or (it as Array).size() < 2:
				continue
			var row := HBoxContainer.new()
			row.add_theme_constant_override(&"separation", 6)
			# A RichTextLabel like the body, so the two share a baseline.
			var term: RichTextLabel = _rich("[color=#%s]%s[/color]" % [KEY_COLOUR.to_html(false), tr(str(it[0])).replace("[", "[lb]")])
			term.autowrap_mode = TextServer.AUTOWRAP_OFF
			term.size_flags_horizontal = Control.SIZE_FILL
			term.custom_minimum_size.x = _term_w(items as Array)
			row.add_child(term)
			var body: RichTextLabel = _rich(_expand(tr(str(it[1])), scheme))
			row.add_child(body)
			_list.add_child(row)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 2)
	_list.add_child(gap)


# Term column wide enough for the longest term in the list.
func _term_w(items: Array) -> float:
	var font: Font = THEME.default_font if THEME.default_font != null else ThemeDB.fallback_font
	var size: int = THEME.get_font_size(&"normal_font_size", &"RichTextLabel")
	var w: float = 0.0
	for it: Variant in items:
		if it is Array and (it as Array).size() >= 2:
			w = maxf(w, font.get_string_size(tr(str(it[0])), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x)
	return ceilf(w) + 4.0


func _rich(bb: String) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.mouse_filter = Control.MOUSE_FILTER_PASS
	r.text = bb
	return r


func _expand(text: String, scheme: StringName) -> String:
	var wrap: String = "[color=#%s]%%s[/color]" % KEY_COLOUR.to_html(false)
	return model.expand(text.replace("[", "[lb]"), scheme, KeyHintModel.key_for_action, wrap)


func _add_controls_table() -> void:
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override(&"h_separation", 10)
	grid.add_theme_constant_override(&"v_separation", 3)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_child(grid)
	for head: String in ["Action", "Keyboard", "Controller", "Touch"]:
		var h := Label.new()
		h.theme_type_variation = &"LabelBody"
		h.add_theme_color_override(&"font_color", HEAD_COLOUR)
		h.text = tr(head)
		grid.add_child(h)
	var cap_size: int = THEME.get_font_size(&"font_size", &"LabelMicro")
	for row: Dictionary in model.control_rows():
		grid.add_child(_cell(tr(str(row["label"]))))
		var keys := HBoxContainer.new()
		keys.add_theme_constant_override(&"separation", 3)
		var acts: Variant = row.get("actions", [])
		# A combined row ("Drop down": down + jump) shows one key per action
		# with a plus between; any other row shows every key bound.
		var combo: bool = str(row.get("join", "")).strip_edges() == "+"
		var names: PackedStringArray = []
		if acts is Array:
			for a: Variant in acts:
				var bound: PackedStringArray = _keys_for(StringName(str(a)))
				if combo and not bound.is_empty():
					names.append(bound[0])
					continue
				for n: String in bound:
					if not names.has(n):
						names.append(n)
		for j: int in names.size():
			if combo and j > 0:
				keys.add_child(_cell("+"))
			var cap: KeyCap = KeyCap.make(names[j], maxi(8, cap_size), UiPalette.BONE)
			cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			keys.add_child(cap)
		if names.is_empty():
			keys.add_child(_cell(tr("Unbound")))
		grid.add_child(keys)
		grid.add_child(_cell(tr(str(row.get("pad", "")))))
		grid.add_child(_cell(tr(str(row.get("touch", "")))))


func _cell(text: String) -> Label:
	var l := Label.new()
	l.theme_type_variation = &"LabelBody"
	l.text = text
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


# Every key bound to [param action], in binding order (live InputMap).
func _keys_for(action: StringName) -> PackedStringArray:
	var out := PackedStringArray()
	if not InputMap.has_action(action):
		return out
	for ev: InputEvent in InputMap.action_get_events(action):
		if ev is InputEventKey:
			var n: String = KeyHintModel.key_label(ev as InputEventKey)
			n = str(KeyHintModel.SHORT.get(n, n))
			if not n.is_empty() and not out.has(n):
				out.append(n)
	return out


# Footer button height: the body line plus padding, and on touch at least
# the 44 CSS px target.
func _row_h() -> int:
	var font: Font = THEME.default_font if THEME.default_font != null else ThemeDB.fallback_font
	var h: int = maxi(20, ceili(font.get_height(THEME.get_font_size(&"font_size", &"Button"))) + 7)
	if not _touch:
		return h
	return maxi(h, UiFormat.touch_target(float(get_window().size.y) / 360.0, float(_ui.get("touch_min_target_css", 44))))
