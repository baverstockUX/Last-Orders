class_name SettingsScreen
extends Control
## The settings screen (hud-and-menus.md rule 10, save-and-settings.md
## Settings). Tabs Gameplay, Display, Audio and Controls; Q and E (or the
## bumpers) change tab. Every change previews at once: it is written to
## [code]Profile.data[/code], applied (display, audio and bindings through
## [SettingsApplier], text size through [AccessibilityApplier]) and announced
## with [code]Bus.settings_changed[/code]. Cancel reverts the tab; Back (or
## cancel, the corner close button, a tap outside the panel or the phone's
## back gesture) keeps everything, saves and closes. Controls opens the
## [RebindScreen]. Works at 640x360, at 150% text, with touch.
## [codeblock]
## var s: SettingsScreen = preload("res://src/ui/menus/settings_screen.tscn").instantiate()
## add_child(s)
## await s.closed
## [/codeblock]

## The player left the screen.
signal closed

const REBIND_SCENE: String = "res://src/ui/menus/rebind_screen.tscn"
const THEME: Theme = preload("res://assets/ui/theme.tres")
## Width of every value control, so the column lines up.
const VALUE_W: int = 170
## Viewport px kept free under the frame for the key hint strip (its keycaps
## are about 14 px tall, 3 px off the bottom edge).
const KEY_HINT_CLEARANCE_PX: int = 23
## Gap between setting rows, viewport px: room for the focus ring, which
## reaches 2 px past a row.
const ROW_SEP: int = 3
## Air above the first row and below the last inside the scroll view, the
## same as the gap between rows, so the band at either edge of the view
## shows only a gap, never a sliver of the next row (see [RowWindow]).
const LIST_PAD: int = ROW_SEP

var model: SettingsModel

var _ui: Dictionary = {}
var _tab: int = 0
var _applier: SettingsApplier
var _access: AccessibilityApplier
var _tabs: TabBar
var _list: VBoxContainer
var _scroll: ScrollContainer
var _view: Control
var _first_row: int = 0
var _rows_shown: int = 1
var _last_offset: int = 0
var _cancel: Button
var _back: Button
var _rebind: Button
var _rows: Dictionary = {}   # key -> Control (the value control)
var _sub: Control
var _touch: bool = false
var _panel: PanelContainer
var _dim: ColorRect
var _closing: bool = false
var _assist_cfg: Dictionary = {}
var _note: Label
var _note_row: HBoxContainer
var _reset_steadying: Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = THEME
	_ui = GameData.db.balance("ui") if GameData.db != null else {}
	var ui_defaults: Variant = _ui.get("settings_defaults", {})
	_assist_cfg = Assist.config(GentleNights.cfg_of(GameData.db))
	SettingsModel.use_assist_config(_assist_cfg)
	if OS.is_debug_build():
		# Evidence: -- --gentle-preset turns Gentle Nights on before the
		# screen opens; --steadying-falls=N banks N Steadying falls.
		for arg: String in OS.get_cmdline_user_args():
			if arg == "--gentle-preset":
				GentleNights.set_master(Profile.data, GameData.db, true)
			elif arg.begins_with("--steadying-falls="):
				Profile.data.assist[Assist.STEADYING_FALLS] = arg.trim_prefix("--steadying-falls=").to_int()
	model = SettingsModel.new(Profile.data.effective_settings(), ui_defaults if ui_defaults is Dictionary else {})
	_applier = SettingsApplier.new(get_window(), AudioDirector, SceneRouter.input_service)
	if OS.has_feature("web"):
		# The browser can leave fullscreen by itself (Esc): show the real state.
		model.set_value("display_mode", "fullscreen" if SettingsApplier.is_fullscreen(get_window()) else "windowed")
	_access = AccessibilityApplier.new(THEME)
	_touch = SceneRouter.input_service.scheme == InputService.SCHEME_TOUCH or DisplayServer.is_touchscreen_available() or OS.get_cmdline_user_args().has("--touch")
	SceneRouter.input_service.mouse_motion_switches = true
	_build()
	_show_tab(0)


func _unhandled_input(event: InputEvent) -> void:
	if _sub != null:
		return
	if event.is_action_pressed(&"ui_tab_next"):
		_show_tab((_tab + 1) % SettingsModel.TABS.size())
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"ui_tab_prev"):
		_show_tab((_tab - 1 + SettingsModel.TABS.size()) % SettingsModel.TABS.size())
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		_on_back()


# --------------------------------------------------------------- changes

func _change(key: String, v: Variant) -> void:
	if not model.set_value(key, v):
		_refresh_row(key)
		return
	_commit(key)


## [param from_user] false when Cancel restores a value: the Gentle Nights
## switch then restores only itself instead of applying its preset again.
func _commit(key: String, from_user: bool = true) -> void:
	var v: Variant = model.value(key)
	Profile.data.set_setting(key, v)
	var all: Dictionary = Profile.data.effective_settings()
	match key:
		"display_mode":
			_applier.apply_fullscreen_now(str(v) == "fullscreen")
		"pixel_perfect":
			get_window().content_scale_stretch = AccessibilityApplier.content_stretch(v, AccessibilityApplier.project_stretch_mode())
		"volume_master", "volume_music", "volume_sfx", "volume_ambience":
			AudioDirector.set_volume_pct(_bus_for(key), int(v))
			if key != "volume_master":
				AudioDirector.play_sfx(&"ui_tick")
		"text_scale_pct":
			_access.apply(all)
			# Rows size from the text: rebuild the tab after this input event.
			_rebuild_tab.call_deferred(key)
	_refresh_row(key)
	Bus.settings_changed.emit(StringName(key))
	if Assist.KEYS.has(key):
		_after_assist(key, from_user)


# Gentle Nights: the master switch applies its preset (or clears every
# option); any single option keeps the switch showing whether help is on.
# A night in progress becomes a Gentle Night as soon as help is on.
func _after_assist(key: String, from_user: bool) -> void:
	if from_user:
		var follow: Dictionary = {}
		if key == Assist.KEY_GENTLE:
			follow = Assist.master_values(_assist_cfg, bool(model.value(key)))
			follow.erase(Assist.KEY_GENTLE)
		else:
			follow[Assist.KEY_GENTLE] = Assist.any_help(model.values, _assist_cfg)
		for k: String in follow.keys():
			if model.set_value(k, follow[k]):
				Profile.data.set_setting(k, model.value(k))
				_refresh_row(k)
				Bus.settings_changed.emit(StringName(k))
	GentleNights.note_settings(RunState.data, Profile.data, GameData.db)
	_refresh_steadying()


# Rebuilds the current tab and puts focus back on [param key]'s control.
func _rebuild_tab(key: String) -> void:
	if not is_inside_tree():
		return
	_show_tab(_tab)
	var ctl: Control = _rows.get(key)
	if ctl != null:
		ctl.grab_focus()


func _bus_for(key: String) -> StringName:
	for bus: StringName in AudioDirector.VOLUME_KEYS:
		if AudioDirector.VOLUME_KEYS[bus] == key:
			return bus
	return &"Master"


func _on_cancel() -> void:
	for key: String in model.revert(SettingsModel.TABS[_tab]):
		_commit(key, false)
	AudioDirector.play_sfx(&"ui_back")


func _on_back() -> void:
	if _closing:
		return
	_closing = true
	model.mark_clean()
	SaveService.request_save(&"settings")
	AudioDirector.play_sfx(&"ui_back")
	PanelMotion.close(_panel, queue_free, self, _dim)
	closed.emit()


func _on_rebind() -> void:
	var packed: PackedScene = load(REBIND_SCENE)
	var screen: Control = packed.instantiate()
	_sub = screen
	add_child(screen)
	screen.connect(&"closed", func() -> void:
		_sub = null
		_rebind.grab_focus())


# ------------------------------------------------------------------ build

func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(UiPalette.INK, 0.7)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	_dim = dim
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 40)
	# The bottom margin leaves the key hint strip its own row under the
	# frame (the hints used to sit on the frame's bottom edge); the top one
	# leaves room for the title ribbon that rises above the frame.
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", KEY_HINT_CLEARANCE_PX)
	add_child(margin)
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"PanelOak"
	margin.add_child(panel)
	_panel = panel
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 4)
	panel.add_child(box)
	# The one title style: the kit's ribbon across the frame's top rail.
	var ribbon: PanelContainer = ScreenTitle.crown(panel, box, tr("Settings"))
	margin.add_theme_constant_override("margin_top", maxi(8, ScreenTitle.rise(ribbon) + 2))
	# The tab keys sit at the ends of the tab bar as key caps (bumper glyphs
	# on a pad), not as a bracketed line: the strip below names the rest.
	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override(&"separation", 4)
	box.add_child(tab_row)
	var cap_px: int = THEME.get_font_size(&"font_size", &"LabelMicro")
	tab_row.add_child(TabKeyGlyph.make(&"ui_tab_prev", cap_px, UiPalette.BONE))
	_tabs = TabBar.new()
	for tab: StringName in SettingsModel.TABS:
		_tabs.add_tab(tr(SettingsModel.TAB_NAMES[tab]))
	_tabs.focus_mode = Control.FOCUS_NONE
	# Every tab shows: no clipping into scroll arrows.
	_tabs.clip_tabs = false
	_tabs.tab_clicked.connect(_show_tab)
	tab_row.add_child(_tabs)
	tab_row.add_child(TabKeyGlyph.make(&"ui_tab_next", cap_px, UiPalette.BONE))
	# The rows sit in a recessed kit well, in a view sized to whole rows and
	# scrolled a whole row at a time (RowWindow): no row is cut in half at
	# either edge, and the padding keeps the focus ring inside the view.
	var well := PanelContainer.new()
	well.theme_type_variation = &"PanelInset"
	well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(well)
	_view = Control.new()
	_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_view.mouse_filter = Control.MOUSE_FILTER_PASS
	well.add_child(_view)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = false
	_view.add_child(_scroll)
	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side: String in ["left", "top", "right", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, LIST_PAD)
	_scroll.add_child(pad)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override(&"separation", ROW_SEP)
	pad.add_child(_list)
	_view.resized.connect(_fit_view)
	_scroll.get_v_scroll_bar().value_changed.connect(_on_scrolled)
	# The Assist tab's warm note, under the rows (it wraps, so it stays out
	# of the whole-row scroll list).
	_note_row = HBoxContainer.new()
	_note_row.add_theme_constant_override(&"separation", 6)
	_note_row.visible = false
	box.add_child(_note_row)
	var moon := GentleMoonIcon.new()
	moon.custom_minimum_size = Vector2(24, 24)
	moon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_note_row.add_child(moon)
	_note = Label.new()
	_note.theme_type_variation = &"LabelMicro"
	_note.add_theme_color_override(&"font_color", UiPalette.STRAW)
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_note.text = tr(str((_assist_cfg.get("text", {}) as Dictionary).get("tab_note", "")))
	_note_row.add_child(_note)
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override(&"separation", 6)
	box.add_child(foot)
	_cancel = _footer_button(tr("Cancel"), _on_cancel)
	foot.add_child(_cancel)
	_back = _footer_button(tr("Back"), _on_back)
	foot.add_child(_back)
	# Corner close button and a tap outside the panel do what Back does
	# (keep everything, save, close). Cancel and pause stay handled above.
	var closer: ModalCloser = ModalCloser.attach(self, panel, _on_back)
	closer.handle_cancel = false
	PanelMotion.open(panel, dim)


func _footer_button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.accessibility_name = text
	b.custom_minimum_size = Vector2(80, _row_h())
	b.pressed.connect(cb)
	b.focus_entered.connect(func() -> void: AudioDirector.play_sfx(&"ui_move"))
	return b


func _show_tab(i: int) -> void:
	_tab = i
	_tabs.current_tab = i
	for c: Node in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	_rows.clear()
	var desktop: bool = not (OS.has_feature("web") or OS.has_feature("mobile"))
	var focusables: Array = []
	var pad: bool = SceneRouter.input_service.scheme == InputService.SCHEME_GAMEPAD or not Input.get_connected_joypads().is_empty()
	for key: String in SettingsModel.keys_in_tab(SettingsModel.TABS[i], desktop, _touch, pad):
		focusables.append(_add_row(key))
	_rebind = null
	if SettingsModel.TABS[i] == &"controls":
		_rebind = Button.new()
		_rebind.text = tr("Rebind keys and buttons")
		_rebind.accessibility_name = _rebind.text
		_rebind.custom_minimum_size = Vector2(0, _row_h())
		_rebind.pressed.connect(_on_rebind)
		_rebind.focus_entered.connect(_reveal.bind(_rebind))
		_list.add_child(_rebind)
		# Chained where it sits (below the rows), so up and down on a pad
		# move the way the screen reads; it still takes the first focus.
		focusables.append(_rebind)
	_reset_steadying = null
	_note_row.visible = SettingsModel.TABS[i] == &"assist" and not _note.text.is_empty()
	if SettingsModel.TABS[i] == &"assist":
		_reset_steadying = Button.new()
		_reset_steadying.custom_minimum_size = Vector2(0, _row_h())
		_reset_steadying.pressed.connect(_on_reset_steadying)
		_reset_steadying.focus_entered.connect(_reveal.bind(_reset_steadying))
		_reset_steadying.focus_entered.connect(func() -> void: AudioDirector.play_sfx(&"ui_move"))
		_list.add_child(_reset_steadying)
		focusables.append(_reset_steadying)
		_refresh_steadying()
	focusables.append(_cancel)
	focusables.append(_back)
	_first_row = 0
	_fit_view()
	var chain: Array[Control] = UiFocus.chain(focusables)
	if _rebind != null:
		_rebind.grab_focus()
	elif not chain.is_empty():
		chain[0].grab_focus()


func _add_row(key: String) -> Control:
	var spec: Dictionary = SettingsModel.spec(key)
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, _row_h())
	row.add_theme_constant_override(&"separation", 8)
	_list.add_child(row)
	var label := Label.new()
	label.theme_type_variation = &"LabelBody"
	label.text = tr(spec["label"])
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(label)
	var ctl: Control
	match spec["kind"]:
		&"slider":
			var holder := HBoxContainer.new()
			holder.add_theme_constant_override(&"separation", 6)
			var slider := HSlider.new()
			slider.min_value = spec["min"]
			slider.max_value = spec["max"]
			slider.step = spec["step"]
			slider.tick_count = int((int(spec["max"]) - int(spec["min"])) / int(spec["step"])) + 1 if int(spec["step"]) >= 25 else 0
			slider.ticks_on_borders = true
			slider.custom_minimum_size = Vector2(128, _row_h())
			slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			slider.value = float(model.value(key))
			slider.accessibility_name = label.text
			slider.value_changed.connect(func(v: float) -> void: _change(key, int(v)))
			var value := Label.new()
			value.theme_type_variation = &"LabelBody"
			value.custom_minimum_size = Vector2(36, 0)
			value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			value.text = model.display(key)
			holder.add_child(slider)
			holder.add_child(value)
			row.add_child(holder)
			ctl = slider
		&"toggle":
			var check := CheckButton.new()
			check.button_pressed = bool(model.value(key))
			check.text = model.display(key)
			check.accessibility_name = label.text
			check.custom_minimum_size = Vector2(VALUE_W, _row_h())
			check.toggled.connect(func(on: bool) -> void: _change(key, on))
			row.add_child(check)
			ctl = check
		_:
			var stepper := Button.new()
			stepper.text = "< %s >" % model.display(key)
			stepper.accessibility_name = label.text
			stepper.custom_minimum_size = Vector2(VALUE_W, _row_h())
			stepper.pressed.connect(func() -> void:
				model.step(key, 1)
				_commit(key))
			stepper.gui_input.connect(func(e: InputEvent) -> void: _stepper_input(key, stepper, e))
			row.add_child(stepper)
			ctl = stepper
	ctl.focus_entered.connect(func() -> void: AudioDirector.play_sfx(&"ui_move"))
	ctl.focus_entered.connect(_reveal.bind(row))
	_rows[key] = ctl
	return ctl


# Row pitch: one row and the gap under it.
func _pitch() -> int:
	return _row_h() + ROW_SEP


# Sizes the scroll view to the whole rows that fit in the well.
func _fit_view() -> void:
	if _view == null or _scroll == null:
		return
	_rows_shown = RowWindow.rows_fit(_view.size.y, float(_pitch()), float(ROW_SEP), float(LIST_PAD))
	var h: float = minf(RowWindow.window_height(_rows_shown, float(_pitch()), float(ROW_SEP), float(LIST_PAD)), _view.size.y)
	_scroll.position = Vector2.ZERO
	_scroll.size = Vector2(_view.size.x, h)
	_scroll_to_first()


# Scrolls just far enough to show [param row] (a direct child of the list).
func _reveal(row: Control) -> void:
	if row == null or row.get_parent() != _list:
		return
	_first_row = RowWindow.first_for(row.get_index(), _first_row, _rows_shown, _list.get_child_count())
	_scroll_to_first()


func _scroll_to_first() -> void:
	_last_offset = _first_row * _pitch()
	_scroll.scroll_vertical = _last_offset


# A wheel or a drag of the bar lands between rows: snap it to a whole row
# in the direction it moved.
func _on_scrolled(value: float) -> void:
	var snapped_px: int = RowWindow.snap(value, float(_pitch()), value > float(_last_offset))
	_last_offset = snapped_px
	_first_row = floori(float(snapped_px) / float(maxi(_pitch(), 1)))
	if absf(float(snapped_px) - value) >= 0.5:
		_scroll.scroll_vertical = snapped_px


# The Steadying reset button names the resistance banked so far.
func _refresh_steadying() -> void:
	if _reset_steadying == null or not is_instance_valid(_reset_steadying):
		return
	var pct: int = Assist.new(Profile.data.effective_settings(), Profile.data.assist, _assist_cfg).steadying_pct()
	var text: Dictionary = _assist_cfg.get("text", {})
	_reset_steadying.text = (tr(str(text.get("steadying_reset", "Reset Steadying ({pct}% now)"))).replace("{pct}", str(pct))
		if pct > 0 else tr(str(text.get("steadying_reset_empty", "Steadying is at 0%"))))
	_reset_steadying.accessibility_name = _reset_steadying.text
	_reset_steadying.disabled = pct <= 0


func _on_reset_steadying() -> void:
	GentleNights.reset_steadying(Profile.data)
	SaveService.request_save(&"settings")
	AudioDirector.play_sfx(&"ui_back")
	Bus.toast_requested.emit(tr(str((_assist_cfg.get("text", {}) as Dictionary).get("steadying_reset_toast", "Steadying starts afresh."))))
	_refresh_steadying()
	_back.grab_focus()


func _stepper_input(key: String, stepper: Button, e: InputEvent) -> void:
	var dir: int = 0
	if e.is_action_pressed(&"ui_left", true):
		dir = -1
	elif e.is_action_pressed(&"ui_right", true):
		dir = 1
	if dir != 0:
		stepper.accept_event()
		if model.step(key, dir):
			_commit(key)


func _refresh_row(key: String) -> void:
	var ctl: Control = _rows.get(key)
	if ctl == null:
		return
	if ctl is HSlider:
		(ctl as HSlider).set_value_no_signal(float(model.value(key)))
		var value: Label = ctl.get_parent().get_child(1)
		value.text = model.display(key)
	elif ctl is CheckButton:
		(ctl as CheckButton).set_pressed_no_signal(bool(model.value(key)))
		(ctl as CheckButton).text = model.display(key)
	elif ctl is Button:
		(ctl as Button).text = "< %s >" % model.display(key)


# Row height: the body line plus button padding (grows with Text size),
# and on touch at least the 44 CSS px target.
func _row_h() -> int:
	var font: Font = THEME.default_font if THEME.default_font != null else ThemeDB.fallback_font
	var h: int = maxi(20, ceili(font.get_height(THEME.get_font_size(&"font_size", &"Button"))) + 7)
	if not _touch:
		return h
	return maxi(h, UiFormat.touch_target(float(get_window().size.y) / 360.0, float(_ui.get("touch_min_target_css", 44))))
