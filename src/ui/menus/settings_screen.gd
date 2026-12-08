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
## The Assist tab's help line: what the focused row does.
var _help: Label
## The row whose help shows ("" for none).  # [lane:screens]
var _help_key: String = ""
## The "more below" cue under the rows when the list scrolls.
var _more: Label
var _well: PanelContainer
## Takes the spare height under the help line when the Assist rows all fit.
var _spare: Control
## Viewport px kept clear under the last whole row, above the well's rim.
const LIST_FOOT_PX: int = 4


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
	tab_row.alignment = BoxContainer.ALIGNMENT_CENTER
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
	_well = well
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
	_style_scroll_bar(_scroll.get_v_scroll_bar())
	_more = Label.new()
	_more.theme_type_variation = &"LabelMicro"
	_more.add_theme_color_override(&"font_color", UiPalette.HONEY)
	_more.text = tr("more")
	_more.visible = false
	_more.draw.connect(_draw_more_arrow)
	_view.add_child(_more)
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
	# The moon sits in from the well's left rim like the rows' text, at
	# every Text size (screens round 3: it touched the edge at 150%).
	var inset := Control.new()
	inset.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_note_row.add_child(inset)
	_note_row.move_child(inset, 0)
	_note_row.add_child(moon)
	var words := VBoxContainer.new()
	words.add_theme_constant_override(&"separation", 1)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_note_row.add_child(words)
	# And the same air on the right, so a long help line wraps before the rim.
	var inset_r := Control.new()
	inset_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_note_row.add_child(inset_r)
	# The focused row explained (Straw), then the standing promise (Pewter).
	# Two lines are kept for the help so the rows above never jump.
	_help = Label.new()
	_help.theme_type_variation = &"LabelMicro"
	_help.add_theme_color_override(&"font_color", UiPalette.STRAW)
	_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_help.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_child(_help)
	_note = Label.new()
	_note.theme_type_variation = &"LabelMicro"
	_note.add_theme_color_override(&"font_color", UiPalette.PEWTER)
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_note.text = tr(str((_assist_cfg.get("text", {}) as Dictionary).get("tab_note", "")))
	# The promise is the help line itself when no row has focus (and part of
	# the Gentle Nights help), so it costs the rows no extra line.
	_note.visible = false
	words.add_child(_note)
	_spare = Control.new()
	_spare.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_spare.visible = false
	box.add_child(_spare)
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override(&"separation", 6)
	box.add_child(foot)
	_cancel = _footer_button(tr("Cancel"), _on_cancel)
	foot.add_child(_cancel)
	# "Back" beside "Cancel" read as two ways out; this one keeps the changes.
	_back = _footer_button(tr("Save"), _on_back)
	foot.add_child(_back)
	# Corner close button and a tap outside the panel do what Back does
	# (keep everything, save, close). Cancel and pause stay handled above.
	var closer: ModalCloser = ModalCloser.attach(self, panel, _on_back)
	closer.handle_cancel = false
	# Art bible 7 close rule: at a large Text size the tab row reaches the
	# corner, so the X rides the frame's top rail instead (screens round 3).
	closer.on_rail = AccessibilityApplier.text_scale_pct(Profile.data.effective_settings()) >= 150 if Profile.data != null else false
	PanelMotion.open(panel, dim)


func _footer_button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.accessibility_name = text
	b.custom_minimum_size = Vector2(80, _row_h())
	b.pressed.connect(cb)
	b.focus_entered.connect(func() -> void: AudioDirector.play_sfx(&"ui_move"))
	b.focus_entered.connect(_show_help.bind(""))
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
	_note_row.visible = SettingsModel.TABS[i] == &"assist" and not str((_assist_cfg.get("text", {}) as Dictionary).get("tab_note", "")).is_empty()  # [lane:screens]
	if SettingsModel.TABS[i] == &"assist":
		# The reset sits in the value column under Steadying, so the
		# label and value columns run unbroken down the tab.
		var reset_row := HBoxContainer.new()
		reset_row.custom_minimum_size = Vector2(0, _row_h())
		reset_row.add_theme_constant_override(&"separation", 8)
		var gap := Control.new()
		gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		reset_row.add_child(gap)
		_reset_steadying = Button.new()
		_reset_steadying.custom_minimum_size = Vector2(VALUE_W, _row_h())
		_reset_steadying.pressed.connect(_on_reset_steadying)
		_reset_steadying.focus_entered.connect(_reveal.bind(reset_row))
		_reset_steadying.focus_entered.connect(func() -> void: AudioDirector.play_sfx(&"ui_move"))
		_reset_steadying.focus_entered.connect(_show_help.bind("steadying_reset"))
		reset_row.add_child(_reset_steadying)
		_list.add_child(reset_row)
		focusables.append(_reset_steadying)
		_refresh_steadying()
	focusables.append(_cancel)
	focusables.append(_back)
	_show_help("")
	_fit_well.call_deferred()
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
			check.alignment = HORIZONTAL_ALIGNMENT_CENTER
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
	ctl.focus_entered.connect(_show_help.bind(key))
	_rows[key] = ctl
	return ctl


# Row pitch: one row and the gap under it.
func _pitch() -> int:
	return _row_h() + ROW_SEP


# Sizes the scroll view to the whole rows that fit in the well.
func _fit_view() -> void:
	if _view == null or _scroll == null or _more == null:
		return
	# A clear band under the last whole row, above the well's rim.
	var room: float = _view.size.y - LIST_FOOT_PX
	_rows_shown = RowWindow.rows_fit(room, float(_pitch()), float(ROW_SEP), float(LIST_PAD))
	var h: float = minf(RowWindow.window_height(_rows_shown, float(_pitch()), float(ROW_SEP), float(LIST_PAD)), room)
	_scroll.position = Vector2.ZERO
	_scroll.size = Vector2(_view.size.x, h)
	var cue: Vector2 = _more.get_minimum_size()
	_more.size = cue
	# Centred under the last whole row, in the band above the well's rim, so
	# it reads as the list's own "more below" and not part of a row
	# (screens round 3). The arrow is drawn 9 px left of the word.
	var band: float = maxf(0.0, _view.size.y - h)
	var y: float = h + floorf((band - cue.y) * 0.5) if band >= cue.y else _view.size.y - cue.y
	_more.position = Vector2(roundf((_view.size.x - cue.x) * 0.5) + 5.0, y)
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
	_update_more()


# A wheel or a drag of the bar lands between rows: snap it to a whole row
# in the direction it moved.
func _on_scrolled(value: float) -> void:
	var snapped_px: int = RowWindow.snap(value, float(_pitch()), value > float(_last_offset))
	_last_offset = snapped_px
	_first_row = floori(float(snapped_px) / float(maxi(_pitch(), 1)))
	if absf(float(snapped_px) - value) >= 0.5:
		_scroll.scroll_vertical = snapped_px
	_update_more()


# On the Assist tab the well shrinks to its rows when they all fit, so the
# help line sits right under them; the spare height goes below the help.
# Other tabs keep the full well.
func _fit_well() -> void:
	if _well == null or not is_instance_valid(_well):
		return
	_well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_well.custom_minimum_size.y = 0
	_spare.visible = false
	_note.visible = false
	if SettingsModel.TABS[_tab] != &"assist":
		return
	await get_tree().process_frame
	var rows: int = _list.get_child_count()
	var need: float = RowWindow.window_height(rows, float(_pitch()), float(ROW_SEP), float(LIST_PAD)) + LIST_FOOT_PX + (_well.size.y - _view.size.y)
	if need < _well.size.y - 1.0:
		_well.size_flags_vertical = Control.SIZE_FILL
		_well.custom_minimum_size.y = ceilf(need)
		_spare.visible = true
	_show_help(_help_key)  # [lane:screens] the lines follow the room found


# Shows the "more" cue while rows lie below the window.
func _update_more() -> void:
	if _more != null and _list != null:
		_more.visible = _first_row + _rows_shown < _list.get_child_count()


# A small down arrow to the left of the "more" word.
func _draw_more_arrow() -> void:
	var h: float = _more.size.y
	var c := Vector2(-5.0, roundf(h * 0.5))
	_more.draw_colored_polygon(PackedVector2Array([c + Vector2(-4, -2), c + Vector2(4, -2), c + Vector2(0, 3)]), UiPalette.HONEY)


# A wider bar with a Honey thumb, so the scroll state reads at a glance.
func _style_scroll_bar(bar: VScrollBar) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = UiPalette.UMBRA
	track.content_margin_left = 3
	track.content_margin_right = 3
	bar.add_theme_stylebox_override(&"scroll", track)
	for state: StringName in [&"grabber", &"grabber_highlight", &"grabber_pressed"]:
		var thumb := StyleBoxFlat.new()
		thumb.bg_color = UiPalette.HONEY if state == &"grabber" else UiPalette.STRAW
		thumb.content_margin_left = 3
		thumb.content_margin_right = 3
		bar.add_theme_stylebox_override(state, thumb)


# The Assist tab's help line: what [param key] does, from balance.assist
# text.help ("" shows none; the promise line stays either way).
func _show_help(key: String) -> void:
	if _help == null:
		return
	_help_key = key  # [lane:screens]
	var text: Dictionary = _assist_cfg.get("text", {})
	var steady: Dictionary = _assist_cfg.get("steadying", {})
	# Screens round 6: with no spare room (150% Text) the short help and the
	# short promise share the two lines, so the promise is never dropped.  # [lane:screens]
	var roomy: bool = _spare != null and _spare.visible
	var tr_text: Dictionary = AssistHelpLines.translated(text, func(s: String) -> String: return tr(s))  # [lane:screens]
	var l: Dictionary = AssistHelpLines.lines(tr_text, key, roomy, int(steady.get("per_fall_pct", 2)), int(steady.get("cap_pct", 20)))  # [lane:screens]
	_help.text = str(l["help"])
	_help.visible = not _help.text.is_empty()
	_note.text = str(l["note"])  # [lane:screens]
	_note.visible = not _note.text.is_empty()  # [lane:screens]
	# Two lines held, whichever row has focus (one each when the promise
	# takes the second).
	var font: Font = _help.get_theme_font(&"font")
	var line_h: float = font.get_height(_help.get_theme_font_size(&"font_size")) if font != null else 8.0
	_help.custom_minimum_size = Vector2(0, ceilf(line_h * float(l["help_rows"])))  # [lane:screens]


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
