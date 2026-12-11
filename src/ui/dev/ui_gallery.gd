extends Node
## Debug gallery for UI evidence screenshots (production/qa/evidence/ui/).
## Not routed and not shipped: run it directly.
## [codeblock]
## godot --path . res://src/ui/dev/ui_gallery.tscn -- --screen=hud --gallery-shot=production/qa/evidence/ui/hud.png
## [/codeblock]
## Screens: title, title_run, hud, hud_low, hud_scaled, roll, roll_tumble, roll_offer, roll_adv,
## pause, abandon, restart, settings, settings_display, settings_audio, settings_controls,
## rebind, rebind_swap, toasts, errors, fader, kit (panels, buttons in every
## state, widgets), kit_cards (rarity cards, felt tables, dice), kit_focus
## (the focus ring on every kind of background), kit_pages (full-size
## parchment and burnt pages, both header ribbons, the shared divider),
## kit_type (every label variation by name at its live size, keycaps at 1x
## and 2x with the arrows, the d20 sprites at 16, 32 and 64 px with their
## numerals, PixelNumerals samples). --font-style=pixel|mixed|smooth picks the
## font switch for a comparison shot. Options: --text=125|150,
## --hud-scale=125|150, --touch, --settle=<seconds> (wait before the shot),
## --pixel-perfect=auto|on|off (window stretch; "off" is what the browser
## build does on a phone), --on=<setting>[,<setting>] (switch toggles on
## first, e.g. reduce_motion), --focus=<setting> (focus that row on a
## settings tab, so it is scrolled into view and highlighted).

const DUMMY: Script = preload("res://src/ui/dev/dummy_body.gd")

var _args: Dictionary = {}
var _hud: Hud
var _player: CharacterBody2D


func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		var kv: PackedStringArray = a.trim_prefix("--").split("=", true, 1)
		_args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_boot()
	if _args.has("pixel-perfect"):
		var pp: String = str(_args["pixel-perfect"])
		var v: Variant = true if pp == "on" else (false if pp == "off" else "auto")
		get_window().content_scale_stretch = AccessibilityApplier.content_stretch(v, AccessibilityApplier.project_stretch_mode())
	# Never hang a capture run.
	get_tree().create_timer(20.0, true, false, true).timeout.connect(get_tree().quit)
	UiShell.install(SceneRouter)
	# The gallery times its own capture (--gallery-shot=), after the screen settles.
	var shot: UiShot = null
	if _args.has("gallery-shot"):
		shot = UiShot.new()
		shot.path = ""
		add_child(shot)
	if _args.has("touch"):
		SceneRouter.input_service.scheme = InputService.SCHEME_TOUCH
	await get_tree().process_frame
	await _show(str(_args.get("screen", "hud")))
	if shot != null:
		await get_tree().create_timer(float(_args.get("settle", "0.25")), true, false, true).timeout
		await RenderingServer.frame_post_draw
		shot.save_now(str(_args["gallery-shot"]))
		get_tree().quit()


func _boot() -> void:
	Composition.register_effects(GameData.effects)
	GameData.load_all()
	var db: GameDb = GameData.db
	var defaults: Variant = db.balance_value("settings", "defaults", {})
	Profile.data.setting_defaults = defaults if defaults is Dictionary else {}
	SceneRouter.input_service.apply_controls(db.controls())
	if _args.has("text"):
		Profile.data.set_setting("text_scale_pct", int(_args["text"]))
	if _args.has("hud-scale"):
		Profile.data.set_setting("ui_scale_pct", int(_args["hud-scale"]))
	if _args.has("on"):
		for key: String in str(_args["on"]).split(",", false):
			Profile.data.set_setting(key, true)
	AccessibilityApplier.new(preload("res://assets/ui/theme.tres")).apply(Profile.data.effective_settings())
	var run := RunData.new()
	run.run_id = 7
	run.status = RunData.STATUS_ACTIVE
	run.act = 1
	run.row = 4
	run.level = 3
	run.xp = 61
	run.gold = 87
	run.embers_pending = 12
	run.luck = 2
	run.hp = 84
	run.max_hp = 110
	run.relics = [{"id": "lucky_coin", "state": {}}, {"id": "brass_knuckles", "state": {}},
		{"id": "pip_s_ledger", "state": {}}, {"id": "old_hand", "state": {}}, {"id": "candle_stub", "state": {}}]
	RunState.begin(run)


func _show(screen: String) -> void:
	match screen:
		"title", "title_run":
			if screen == "title":
				RunState.clear()
			add_child(preload("res://src/ui/title/title_screen.tscn").instantiate())
		"hud", "hud_low", "hud_scaled", "toasts":
			_scene_backdrop()
			await _hud_screen(screen)
		"roll", "roll_tumble", "roll_offer", "roll_adv":
			_scene_backdrop()
			await _hud_screen("hud_plain")
			await _roll_screen(screen)
		"pause", "abandon", "restart":
			_scene_backdrop()
			await _hud_screen("hud_plain")
			if Profile.data != null and str(Profile.data.get_flag("background", "")).is_empty():
				Profile.data.set_flag("background", "brawler")
			var pause: PauseMenu = preload("res://src/ui/menus/pause_menu.tscn").instantiate()
			add_child(pause)
			await get_tree().process_frame
			pause.open()
			if screen == "abandon":
				await get_tree().create_timer(0.3, true, false, true).timeout
				pause.call(&"_on_abandon")
			elif screen == "restart":
				await get_tree().create_timer(0.3, true, false, true).timeout
				pause.call(&"_on_restart")
		"settings", "settings_display", "settings_audio", "settings_controls", "settings_assist":  # [lane:screens] assist tab
			_title_backdrop()
			var layer := CanvasLayer.new()
			layer.layer = 20
			add_child(layer)
			var s: SettingsScreen = preload("res://src/ui/menus/settings_screen.tscn").instantiate()
			layer.add_child(s)
			await get_tree().process_frame
			var tab: int = ["settings", "settings_display", "settings_audio", "settings_controls", "settings_assist"].find(screen)  # [lane:screens]
			if tab > 0:
				s.call(&"_show_tab", tab)
			if _args.has("focus"):
				var row: Variant = (s.get(&"_rows") as Dictionary).get(str(_args["focus"]))
				if row is Control:
					await get_tree().process_frame
					(row as Control).grab_focus()
		"rebind", "rebind_swap":
			_title_backdrop()
			var layer := CanvasLayer.new()
			layer.layer = 20
			add_child(layer)
			var r: RebindScreen = preload("res://src/ui/menus/rebind_screen.tscn").instantiate()
			layer.add_child(r)
			if screen == "rebind_swap":
				await get_tree().process_frame
				r.call(&"_begin_capture", "jump", RebindModel.KEYBOARD, 0, null)
				r.call(&"_try_assign", "K")
		"errors":
			_title_backdrop()
			var o: DataErrorOverlay = preload("res://src/ui/common/data_error_overlay.tscn").instantiate()
			add_child(o)
			o.show_errors(PackedStringArray([
				'DATA ERROR [rooms.json] rooms[7] id=cellar_03 waves[1].spawns[0]: enemy_id "cellar_grunnt" not found in enemies.json',
				'DATA ERROR [relics.json] relics[2] id=lucky_coin effects[0]: unknown effect type "luck_add"',
				'DATA WARNING [events.json] events[4] id=dice_game: unknown field "odds"',
			]), 2, 50)
		"kit", "kit_cards", "kit_focus", "kit_pages", "kit_type":
			if screen == "kit_focus":
				_tavern_backdrop()
			else:
				_title_backdrop()
			await _kit(screen)
		"fader":
			_title_backdrop()
			var black := ColorRect.new()
			black.color = Color(0, 0, 0, 1)
			black.set_anchors_preset(Control.PRESET_FULL_RECT)
			var l := CanvasLayer.new()
			l.layer = 100
			add_child(l)
			l.add_child(black)
			var f: Node = SceneRouter.get_node(NodePath(UiShell.FADER_NAME))
			f.call(&"_begin")


func _scene_backdrop() -> void:
	var bg := CanvasLayer.new()
	bg.layer = -10
	add_child(bg)
	for part: String in ["far", "mid"]:
		var path: String = "res://assets/art/backgrounds/act1/%s.png" % part
		if ResourceLoader.exists(path):
			var t := TextureRect.new()
			t.texture = load(path)
			t.set_anchors_preset(Control.PRESET_FULL_RECT)
			t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			bg.add_child(t)
	var floor_rect := ColorRect.new()
	floor_rect.color = UiPalette.UMBRA
	floor_rect.position = Vector2(0, 300)
	floor_rect.size = Vector2(640, 60)
	bg.add_child(floor_rect)
	_player = DUMMY.new()
	_player.position = Vector2(240, 300)
	add_child(_player)


func _title_backdrop() -> void:
	var bg := CanvasLayer.new()
	bg.layer = -10
	add_child(bg)
	var t := TextureRect.new()
	t.texture = load("res://assets/art/backgrounds/title/far.png")
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.add_child(t)


func _hud_screen(screen: String) -> void:
	_hud = preload("res://src/ui/hud/hud.tscn").instantiate()
	add_child(_hud)
	_hud.bind_player(_player)
	_hud.set_wave(2, 3)
	if screen == "hud_plain":
		return
	await get_tree().create_timer(0.2).timeout
	match screen:
		"hud":
			var boss: CharacterBody2D = DUMMY.new()
			boss.set(&"is_boss", true)
			boss.set(&"display_name", "The Cellar Warden")
			boss.set(&"phase_thresholds", [0.66, 0.33])
			boss.set(&"health", Health.new(400))
			boss.position = Vector2(470, 300)
			add_child(boss)
			_hud.show_boss(boss)
			(boss.get(&"health") as Health).apply(150)
			boss.emit_signal(&"phase_changed", 2)
			_damage(26)
			RunState.data.gold = 112
			RunState.data.luck = 3
			await get_tree().create_timer(0.5).timeout
			_crit()
		"hud_low":
			_damage(84)
			await get_tree().create_timer(0.6).timeout
			var f := RollResult.new()
			f.kind = &"attack"
			f.natural = 1
			f.is_fumble = true
			Bus.roll_presented.emit(f)
			var s := RollResult.new()
			s.kind = &"save"
			s.natural = 13
			s.stat = &"wits"
			s.modifier = 2
			s.modifier_parts = [{"label": "Wits", "value": 2}]
			s.dc = 12
			s.success = true
			_player.position.x = 420
			Bus.roll_presented.emit(s)
		"hud_scaled":
			_damage(30)
			await get_tree().create_timer(0.5).timeout
			_crit()
		"toasts":
			Bus.toast_requested.emit("Saved")
			Bus.toast_requested.emit("Luck full")
			Bus.toast_requested.emit("Your save was restored from a backup.")


func _damage(amount: int) -> void:
	(_player.get(&"health") as Health).apply(amount)
	_player.emit_signal(&"mana_changed", 18, 50)


func _crit() -> void:
	var r := RollResult.new()
	r.kind = &"attack"
	r.natural = 20
	r.is_crit = true
	Bus.roll_presented.emit(r)


func _roll_screen(screen: String) -> void:
	var panel: RollPanel = preload("res://src/ui/roll_panel/roll_panel.tscn").instantiate()
	add_child(panel)
	await get_tree().process_frame
	var r := RollResult.new()
	r.kind = &"check"
	r.stat = &"charm"
	r.natural = 14
	r.dice = [14]
	r.modifier_parts = [{"label": "Charm", "value": 2}, {"label": "Lucky Coin", "value": 1}]
	r.modifier = 3
	r.dc = 16
	r.success = true
	var reroll := Callable()
	if screen == "roll_offer":
		r.natural = 9
		r.dice = [9]
		r.stat = &"wits"
		r.modifier_parts = [{"label": "Wits", "value": 1}]
		r.modifier = 1
		r.success = false
		reroll = func() -> RollResult:
			var n := RollResult.new()
			n.kind = &"check"
			n.natural = 18
			n.dice = [18]
			n.modifier = 1
			n.dc = 16
			n.success = true
			return n
	elif screen == "roll_adv":
		r.natural = 20
		r.dice = [6, 20]
	panel.present(r, 2, reroll)


# ------------------------------------------------------------- UI kit sheets

const KIT_THEME: Theme = preload("res://assets/ui/theme.tres")


func _tavern_backdrop() -> void:
	var bg := CanvasLayer.new()
	bg.layer = -10
	add_child(bg)
	for part: String in ["far", "mid", "near"]:
		var path: String = "res://assets/art/backgrounds/tavern/%s.png" % part
		if ResourceLoader.exists(path):
			var t := TextureRect.new()
			t.texture = load(path)
			t.set_anchors_preset(Control.PRESET_FULL_RECT)
			t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			bg.add_child(t)


func _kit(screen: String) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	var root := MarginContainer.new()
	root.theme = KIT_THEME
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		root.add_theme_constant_override("margin_" + side, 6)
	layer.add_child(root)
	match screen:
		"kit":
			_kit_main(root)
		"kit_cards":
			_kit_cards(root)
		"kit_focus":
			_kit_focus(root)
		"kit_pages":
			_kit_pages(root)
		"kit_type":
			_kit_type(root)
	await get_tree().process_frame


func _kit_label(text: String, variation: StringName = &"LabelMicro") -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = variation
	return l


## A button made to look like [param state] (hover is forced by swapping
## the normal box, pressed by toggling, focus by a real grab).
func _kit_button(text: String, variation: StringName, state: String) -> Button:
	var b := Button.new()
	b.text = text
	b.theme_type_variation = variation
	b.focus_mode = Control.FOCUS_ALL
	var type_name: StringName = variation if variation != &"" else &"Button"
	match state:
		"hover":
			b.add_theme_stylebox_override(&"normal", KIT_THEME.get_stylebox(&"hover", type_name))
			b.add_theme_color_override(&"font_color", KIT_THEME.get_color(&"font_hover_color", type_name))
		"pressed":
			b.toggle_mode = true
			b.button_pressed = true
		"disabled":
			b.disabled = true
		"focus":
			b.ready.connect(b.grab_focus, CONNECT_DEFERRED)
	return b


func _kit_row(parent: Control, sep: int = 4) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", sep)
	parent.add_child(row)
	return row


func _kit_col(parent: Control, sep: int = 3) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", sep)
	parent.add_child(col)
	return col


func _kit_main(root: Control) -> void:
	var cols := _kit_row(root, 6)
	# Left: the oak panel with buttons in every state and a nested inset.
	var oak := PanelContainer.new()
	oak.theme_type_variation = &"PanelOak"
	oak.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(oak)
	var left := _kit_col(oak, 4)
	left.add_child(_kit_label("Oak panel: buttons", &"LabelHeading"))
	for variation: StringName in [&"", &"ButtonPrimary", &"ButtonDanger"]:
		var row := _kit_row(left, 5)
		var name_text: String = {&"": "Plain", &"ButtonPrimary": "Primary", &"ButtonDanger": "Danger"}[variation]
		for state: String in ["normal", "hover", "pressed", "disabled"]:
			row.add_child(_kit_button("%s" % state.capitalize(), variation, state))
		row.add_child(_kit_label(name_text))
	var focus_row := _kit_row(left, 5)
	focus_row.add_child(_kit_button("Focused", &"", "focus"))
	var small := _kit_button("Small", &"ButtonSmall", "normal")
	focus_row.add_child(small)
	var opt := OptionButton.new()
	for item: String in ["Normal", "Fast", "Instant"]:
		opt.add_item(item)
	focus_row.add_child(opt)
	left.add_child(HSeparator.new())
	var inset := PanelContainer.new()
	inset.theme_type_variation = &"PanelInset"
	left.add_child(inset)
	var inner := _kit_col(inset, 3)
	inner.add_child(_kit_label("Inset panel (nested)", &"LabelBody"))
	var toggles := _kit_row(inner, 6)
	var group := ButtonGroup.new()
	for i: int in 2:
		var c := CheckBox.new()
		c.text = "On" if i == 0 else "Off"
		c.button_pressed = i == 0
		toggles.add_child(c)
	for i: int in 2:
		var r := CheckBox.new()
		r.button_group = group
		r.text = "Pick %d" % (i + 1)
		r.button_pressed = i == 0
		toggles.add_child(r)
	var dis := CheckBox.new()
	dis.text = "Locked"
	dis.disabled = true
	dis.button_pressed = true
	toggles.add_child(dis)
	var switches := _kit_row(inner, 6)
	for i: int in 3:
		var sw := CheckButton.new()
		sw.text = ["On", "Off", "Locked"][i]
		sw.button_pressed = i == 0
		sw.disabled = i == 2
		switches.add_child(sw)
	var slider_row := _kit_row(inner, 6)
	slider_row.add_child(_kit_label("Volume"))
	var slider := HSlider.new()
	slider.custom_minimum_size = Vector2(110, 0)
	slider.value = 62
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider_row.add_child(slider)
	var slider2 := HSlider.new()
	slider2.custom_minimum_size = Vector2(70, 0)
	slider2.value = 30
	slider2.editable = false
	slider2.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider_row.add_child(slider2)
	left.add_child(UiKit.divider())
	var ribbons := _kit_row(left, 8)
	for mood: StringName in [&"blood", &"hearth"]:
		var rb := PanelContainer.new()
		rb.theme_type_variation = UiKit.ribbon_type(mood)
		rb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var rbl := _kit_label("Spoils" if mood == &"blood" else "Level 2", &"LabelRibbon")
		rbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rb.add_child(rbl)
		ribbons.add_child(rb)
	var xp_row := _kit_row(left, 6)
	xp_row.add_child(_kit_label("XP line"))
	var xp_line := ProgressBar.new()
	xp_line.theme_type_variation = UiKit.bar_type(&"xp_line")
	xp_line.custom_minimum_size = Vector2(160, 4)
	xp_line.show_percentage = false
	xp_line.value = 61
	xp_line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	xp_row.add_child(xp_line)
	# Right: parchment, ribbon, tabs, scroll, bars, tooltip, close discs.
	var right := _kit_col(cols, 5)
	right.custom_minimum_size = Vector2(228, 0)
	var ribbon := PanelContainer.new()
	ribbon.theme_type_variation = &"PanelRibbon"
	var rl := _kit_label("Header Ribbon", &"LabelRibbon")
	rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ribbon.add_child(rl)
	right.add_child(ribbon)
	var tabs := TabBar.new()
	for t: String in ["Gameplay", "Display", "Audio"]:
		tabs.add_tab(t)
	tabs.set_tab_disabled(2, true)
	right.add_child(tabs)
	var page := PanelContainer.new()
	page.theme_type_variation = &"PanelParchment"
	UiKit.use_ink(page)
	right.add_child(page)
	var pv := _kit_col(page, 2)
	pv.add_child(_kit_label("The Ledger", &"LabelHeading"))
	var body := _kit_label("Dark ink on parchment: labels inside a parchment page read in Soot.", &"LabelBody")
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(200, 0)
	pv.add_child(body)
	pv.add_child(_kit_label("Micro text in Dark oak", &"LabelMicro"))
	var mid := _kit_row(right, 6)
	var well := PanelContainer.new()
	well.theme_type_variation = &"PanelInset"
	mid.add_child(well)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(84, 46)
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list := _kit_col(scroll, 1)
	for i: int in 8:
		list.add_child(_kit_label("Row %d" % (i + 1), &"LabelMicro"))
	well.add_child(scroll)
	var bars := _kit_col(mid, 4)
	for kind: StringName in [&"hp", &"mana", &"xp"]:
		var bar := ProgressBar.new()
		bar.theme_type_variation = UiKit.bar_type(kind)
		bar.custom_minimum_size = Vector2(96, 10 if kind == &"hp" else 8)
		bar.show_percentage = false
		bar.value = {&"hp": 72.0, &"mana": 40.0, &"xp": 85.0}[kind]
		bars.add_child(bar)
	var tip := PanelContainer.new()
	tip.add_theme_stylebox_override(&"panel", KIT_THEME.get_stylebox(&"panel", &"TooltipPanel"))
	var tl := _kit_label("Tooltip note", &"")
	tl.add_theme_color_override(&"font_color", KIT_THEME.get_color(&"font_color", &"TooltipLabel"))
	tl.add_theme_font_size_override(&"font_size", UiThemeBuilder.role_size(&"micro"))
	tip.add_child(tl)
	bars.add_child(tip)
	var discs := _kit_row(right, 6)
	for state: StringName in [&"normal", &"hover", &"pressed", &"disabled"]:
		var tr := TextureRect.new()
		tr.texture = ModalCloseButton.disc_texture(24, state)
		tr.stretch_mode = TextureRect.STRETCH_KEEP
		discs.add_child(tr)
	var tag := PanelContainer.new()
	tag.theme_type_variation = &"PanelTag"
	tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var tag_l := _kit_label("+2 Charm", &"LabelBody")
	tag_l.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.LICHEN, UiKit.surface(&"tag")))
	tag.add_child(tag_l)
	discs.add_child(tag)


func _kit_cards(root: Control) -> void:
	var col := _kit_col(root, 6)
	var cards := _kit_row(col, 6)
	for r: StringName in UiKit.RARITIES:
		var pair := _kit_col(cards, 4)
		for lit: bool in [false, true]:
			var c := Button.new()
			c.theme_type_variation = UiKit.card_type(r)
			c.custom_minimum_size = Vector2(72, 66)
			c.text = "%s\n%s" % [String(r).capitalize(), "lit" if lit else "card"]
			if lit:
				c.add_theme_stylebox_override(&"normal", KIT_THEME.get_stylebox(&"hover", c.theme_type_variation))
			pair.add_child(c)
	var dis_col := _kit_col(cards, 4)
	var dis := Button.new()
	dis.theme_type_variation = UiKit.card_type("common")
	dis.custom_minimum_size = Vector2(72, 66)
	dis.text = "Disabled"
	dis.disabled = true
	dis_col.add_child(dis)
	var focused := Button.new()
	focused.theme_type_variation = UiKit.card_type("rare")
	focused.custom_minimum_size = Vector2(72, 66)
	focused.text = "Focused"
	focused.ready.connect(focused.grab_focus, CONNECT_DEFERRED)
	dis_col.add_child(focused)
	var tables := _kit_row(col, 8)
	for v: StringName in [&"PanelFelt", &"PanelFeltMoss"]:
		var felt := PanelContainer.new()
		felt.theme_type_variation = v
		tables.add_child(felt)
		var dice := _kit_row(felt, 6)
		var looks: Array = [&"velvet", &"crit", &"fumble"] if v == &"PanelFelt" else [&"bone", &"dropped", &"hollow"]
		for i: int in looks.size():
			var die := D20Glyph.new()
			# The bible's three sprite sizes (assets/art/ui/dice/).
			die.die_size = [64, 32, 16][i]
			die.look = looks[i]
			die.face = [17, 20, 1][i] if v == &"PanelFelt" else [12, 6, 0][i]
			die.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			dice.add_child(die)
	var pips := _kit_col(tables, 4)
	var pip_row := _kit_row(pips, 3)
	for look: StringName in [&"crit", &"crit", &"hollow"]:
		var pip := D20Glyph.new()
		pip.die_size = 14
		pip.face = 0
		pip.look = look
		pip_row.add_child(pip)
	pips.add_child(_kit_label("Luck pips (14 px)"))
	var squash := D20Glyph.new()
	squash.die_size = 32
	squash.face = 9
	squash.squash_px = 2
	pips.add_child(squash)
	pips.add_child(_kit_label("Landing squash"))
	var flash := D20Glyph.new()
	flash.die_size = 32
	flash.face = 14
	flash.flash = true
	pips.add_child(flash)
	pips.add_child(_kit_label("Reveal flash"))


func _kit_focus(root: Control) -> void:
	var col := _kit_col(root, 10)
	col.add_child(_kit_label("Focus ring on every background (gamepad and keyboard)", &"LabelHud"))
	var row := _kit_row(col, 18)
	# 1: on an oak panel
	var oak := PanelContainer.new()
	oak.theme_type_variation = &"PanelOak"
	row.add_child(oak)
	var ov := _kit_col(oak, 8)
	ov.add_child(_kit_ring(_kit_button("On oak", &"", "normal")))
	ov.add_child(_kit_ring(_kit_button("Primary", &"ButtonPrimary", "normal")))
	ov.add_child(_kit_ring(_kit_button("Danger", &"ButtonDanger", "normal")))
	# 2: on parchment
	var page := PanelContainer.new()
	page.theme_type_variation = &"PanelParchment"
	row.add_child(page)
	var pv := _kit_col(page, 8)
	pv.add_child(_kit_ring(_kit_button("On parchment", &"", "normal")))
	var c := Button.new()
	c.theme_type_variation = UiKit.card_type("uncommon")
	c.custom_minimum_size = Vector2(70, 40)
	c.text = "Card"
	pv.add_child(_kit_ring(c))
	# 3: straight over bright scene art (no panel)
	var bare := _kit_col(row, 10)
	bare.add_child(_kit_ring(_kit_button("Over the hearth", &"", "normal")))
	var sw := CheckButton.new()
	sw.text = "Switch"
	sw.button_pressed = true
	bare.add_child(_kit_ring(sw))
	var sl := HSlider.new()
	sl.custom_minimum_size = Vector2(100, 0)
	sl.value = 50
	bare.add_child(_kit_ring(sl))
	# The live one: real focus, breathing (FocusPulse).
	var live := _kit_button("Live focus (breathes)", &"", "focus")
	col.add_child(live)


func _kit_pages(root: Control) -> void:
	var cols := _kit_row(root, 10)
	# An event-sized parchment page: fibres, torn edge, the shared divider,
	# oak buttons pinned to it, a focused one.
	var page := PanelContainer.new()
	page.theme_type_variation = &"PanelParchment"
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiKit.use_ink(page)
	cols.add_child(page)
	var pv := _kit_col(page, 5)
	var rb := PanelContainer.new()
	rb.theme_type_variation = UiKit.ribbon_type(&"hearth")
	var rbl := _kit_label("Level 2", &"LabelRibbon")
	rbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rb.add_child(rbl)
	pv.add_child(rb)
	pv.add_child(_kit_label("The Dice Game", &"LabelHeading"))
	var body := _kit_label("Three cellar hands crouch over a barrel lid. One of them slides a die towards you and grins: double or nothing, newcomer.", &"LabelBody")
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(250, 0)
	pv.add_child(body)
	pv.add_child(UiKit.divider())
	var opts := _kit_col(pv, 6)
	opts.add_child(_kit_button("Roll with them (Charm 14)", &"", "focus"))
	opts.add_child(_kit_button("Pay them off: 12 gold", &"ButtonPrimary", "normal"))
	opts.add_child(_kit_button("Walk away", &"", "normal"))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pv.add_child(spacer)
	pv.add_child(_kit_label("Ledger, page 7", &"LabelMicro"))
	# The burnt page: what the run results are built from.
	var right := _kit_col(cols, 8)
	right.custom_minimum_size = Vector2(260, 0)
	var burnt := PanelContainer.new()
	burnt.theme_type_variation = &"PanelParchmentBurnt"
	burnt.size_flags_vertical = Control.SIZE_EXPAND_FILL
	UiKit.use_ink(burnt)
	right.add_child(burnt)
	var bv := _kit_col(burnt, 5)
	var red := PanelContainer.new()
	red.theme_type_variation = UiKit.ribbon_type(&"blood")
	var redl := _kit_label("The Night Is Over", &"LabelRibbon")
	redl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	red.add_child(redl)
	bv.add_child(red)
	bv.add_child(_kit_label("Fell in the cellars, row 6", &"LabelBody"))
	bv.add_child(UiKit.divider(false))
	var well := PanelContainer.new()
	well.theme_type_variation = &"PanelInset"
	var wl := _kit_label("Embers earned: 31", &"LabelBody")
	wl.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.FLAME, UiKit.surface(&"inset")))
	well.add_child(wl)
	bv.add_child(well)
	var bspace := Control.new()
	bspace.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bv.add_child(bspace)
	bv.add_child(_kit_button("Back to the tavern", &"ButtonPrimary", "normal"))
	var notes := _kit_row(right, 8)
	var tip := PanelContainer.new()
	tip.add_theme_stylebox_override(&"panel", KIT_THEME.get_stylebox(&"panel", &"TooltipPanel"))
	var tl := _kit_label("Tooltip: +2 on Charm checks", &"")
	tl.add_theme_color_override(&"font_color", KIT_THEME.get_color(&"font_color", &"TooltipLabel"))
	tl.add_theme_font_size_override(&"font_size", UiThemeBuilder.role_size(&"micro"))
	tip.add_child(tl)
	notes.add_child(tip)
	var tag := PanelContainer.new()
	tag.theme_type_variation = &"PanelTag"
	var tag_l := _kit_label("-1 Luck", &"LabelBody")
	tag_l.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.EMBER_RED, UiKit.surface(&"tag")))
	tag.add_child(tag_l)
	notes.add_child(tag)


## The type and keys sheet: each label variation set in itself and named
## with its live font size, keycaps, dice and pixel numerals.
func _kit_type(root: Control) -> void:
	var cols := _kit_row(root, 6)
	# 1: the variations used on dark wood and over the world.
	var oak := PanelContainer.new()
	oak.theme_type_variation = &"PanelOak"
	oak.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	cols.add_child(oak)
	var ov := _kit_col(oak, 3)
	var ribbon := PanelContainer.new()
	ribbon.theme_type_variation = &"PanelRibbon"
	var rl := _kit_label("Spoils", &"LabelRibbon")
	rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ribbon.add_child(rl)
	ov.add_child(ribbon)
	ov.add_child(_kit_label("LabelRibbon %d px" % _kit_px(&"LabelRibbon"), &"LabelMicro"))
	var specimens: Array = [
		[&"LabelTitle", "Last Orders"], [&"LabelHeading", "The Cellars"],
		[&"LabelCallout", "Level 3"], [&"LabelNumber", "87"],
		[&"LabelHud", "Gold 87  Luck 2"], [&"LabelBody", "Roll with them (Charm 14)"],
		[&"LabelMicro", "Press any key"],
	]
	for pair: Array in specimens:
		var row := _kit_row(ov, 6)
		var sample := _kit_label(pair[1], pair[0])
		sample.size_flags_vertical = Control.SIZE_SHRINK_END
		row.add_child(sample)
		var tag := _kit_label("%s %d px" % [pair[0], _kit_px(pair[0])], &"LabelMicro")
		tag.add_theme_color_override(&"font_color", UiPalette.ASH)
		tag.size_flags_vertical = Control.SIZE_SHRINK_END
		row.add_child(tag)
	# 2: ink on parchment.
	var mid := _kit_col(cols, 6)
	var page := PanelContainer.new()
	page.theme_type_variation = &"PanelParchment"
	UiKit.use_ink(page)
	mid.add_child(page)
	var pv := _kit_col(page, 3)
	var ink: Array = [
		[&"LabelInkTitle", "The Ledger"], [&"LabelInkHeading", "Pip's Ledger, Page 7"],
		[&"LabelInk", "Three cellar hands crouch over a barrel lid."],
		[&"LabelInkMicro", "Ink micro: 12 gold owed"],
	]
	for pair: Array in ink:
		pv.add_child(_kit_label(pair[1], pair[0]))
		pv.add_child(_kit_label("%s %d px" % [pair[0], _kit_px(pair[0])], &"LabelInkMicro"))
	# Keycaps at 1x and 2x, arrows included.
	var keys := PanelContainer.new()
	keys.theme_type_variation = &"PanelInset"
	mid.add_child(keys)
	var kv := _kit_col(keys, 4)
	kv.add_child(_kit_label("Keycaps, 1x and 2x", &"LabelMicro"))
	for size_px: int in [UiFonts.NATIVE[UiFonts.BODY], UiFonts.NATIVE[UiFonts.BODY] * 2]:
		var kr := _kit_row(kv, 3)
		for key: String in ["E", "Esc", "Space", "Tab", "Up", "Down", "Left", "Right"]:
			kr.add_child(KeyCap.make(key, size_px, UiPalette.BONE))
	# Dice and pixel numerals, under the keycaps.
	var right := _kit_row(mid, 6)
	var felt := PanelContainer.new()
	felt.theme_type_variation = &"PanelFelt"
	right.add_child(felt)
	var fv := _kit_col(felt, 2)
	var dr := _kit_row(fv, 6)
	var dice: Array = [[16, &"bone", 7], [32, &"bone", 13], [64, &"bone", 20], [32, &"velvet", 9]]
	for spec: Array in dice:
		var die := D20Glyph.new()
		die.die_size = spec[0]
		die.look = spec[1]
		die.face = spec[2]
		die.size_flags_vertical = Control.SIZE_SHRINK_END
		dr.add_child(die)
	fv.add_child(_kit_label("d20 sprites: 16, 32, 64 px", &"LabelMicro"))
	var nums := PanelContainer.new()
	nums.theme_type_variation = &"PanelInset"
	right.add_child(nums)
	var nv := _kit_col(nums, 4)
	nv.add_child(_kit_label("PixelNumerals, 1x 2x 3x", &"LabelMicro"))
	var samples: Array = [["0123456789", UiPalette.BONE, 1], ["+12 -3", UiPalette.STRAW, 2],
		["x2", UiPalette.CANDLE, 3]]
	for sample: Array in samples:
		var tr := TextureRect.new()
		tr.texture = PixelNumerals.make_texture(sample[0], sample[1], sample[2], UiPalette.INK)
		tr.stretch_mode = TextureRect.STRETCH_KEEP
		tr.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		nv.add_child(tr)


## The live font size of label variation [param v] in the shared theme.
func _kit_px(v: StringName) -> int:
	return KIT_THEME.get_font_size(&"font_size", v)


## Draws the theme's focus ring over [param ctrl] as if it had focus.
func _kit_ring(ctrl: Control) -> Control:
	var ring := Panel.new()
	ring.add_theme_stylebox_override(&"panel", KIT_THEME.get_stylebox(&"focus", &"Button"))
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.set_anchors_preset(Control.PRESET_FULL_RECT)
	ctrl.add_child(ring)
	return ctrl
