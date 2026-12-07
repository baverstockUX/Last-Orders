extends Node
## Debug gallery for the Screens lane's evidence (production/qa/evidence/ui/screens/):
## shows one screen on its own over a stand-in backdrop and saves a shot.
## Not routed and not shipped: run it directly.
## [codeblock]
## godot --path . res://src/ui/menus/dev/screens_gallery.tscn -- --screen=levelup_perk --gallery-shot=/tmp/x.png
## [/codeblock]
## Screens: levelup_perk, levelup_training, levelup_relic, levelup_seasoned,
## pause, abandon, settings, rebind, roll_fail (a failed check with Luck to
## spend), roll_pass, confirm (a ConfirmDialog on its own), buttons (plank
## buttons at rest, focused and pressed), class_select (with
## --legacy=locked|unlocked|open: the second class locked, on offer as a new
## story, or selectable each night; --choose=<class id> presses that card).
## Options: --settle=<seconds> (wait before the shot, default 0.6),
## --on=<setting>[,<setting>] (switch toggles on first, e.g. reduce_motion),
## --text=125|150, --focus=<n> (focus card n), --hover (hover the focused card),
## --motion-at=<0..1> (hold every panel's swing that share of the way open).

var _args: Dictionary = {}


func _ready() -> void:
	if not OS.is_debug_build():
		queue_free()
		return
	for a: String in OS.get_cmdline_user_args():
		var kv: PackedStringArray = a.trim_prefix("--").split("=", true, 1)
		_args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_boot()
	get_tree().create_timer(20.0, true, false, true).timeout.connect(get_tree().quit)
	UiShell.install(SceneRouter)
	await get_tree().process_frame
	await _show(str(_args.get("screen", "levelup_perk")))
	if _args.has("gallery-shot"):
		await get_tree().create_timer(float(_args.get("settle", "0.6")), true, false, true).timeout
		if _args.has("motion-at"):
			# Hold every panel's swing part-way open (the newest panel is the
			# one on show), so the entrance itself can be captured.
			for n: Node in get_tree().root.find_children("*", "PanelMotion", true, false):
				PanelMotion.hold_at(n.get_parent() as Control, float(_args["motion-at"]))
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var shot := UiShot.new()
		add_child(shot)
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
	if _args.has("on"):
		for key: String in str(_args["on"]).split(",", false):
			Profile.data.set_setting(key, true)
	AccessibilityApplier.new(preload("res://assets/ui/theme.tres")).apply(Profile.data.effective_settings())
	var run := RunData.new()
	run.run_id = 7
	run.run_seed = 20261206
	run.status = RunData.STATUS_ACTIVE
	run.act = 1
	run.row = 4
	run.level = 3
	run.gold = 87
	run.hp = 84
	run.max_hp = 110
	run.stat_mods = {"might": 2, "finesse": 1, "wits": 5, "charm": 0}
	RunState.begin(run)


func _show(screen: String) -> void:
	match screen:
		"levelup_perk", "levelup_training", "levelup_relic", "levelup_seasoned":
			_backdrop("res://assets/art/backgrounds/act1/far.png")
			var panel: LevelUpPanel = preload("res://src/run/progression/level_up_panel.tscn").instantiate()
			add_child(panel)
			await get_tree().process_frame
			var choice: Dictionary = {}
			match screen:
				"levelup_perk":
					choice = {"kind": "perk", "level": 2, "options": ["eagle_eye", "graceful_recovery", "keen_edge"]}
				"levelup_seasoned":
					choice = {"kind": "perk", "level": 9, "options": []}
				"levelup_training":
					choice = {"kind": "training", "level": 3, "options": ["might", "finesse", "wits", "charm"], "available": ["might", "finesse", "charm"]}
				"levelup_relic":
					choice = {"kind": "boss_relic", "options": ["silver_tongue_lozenge", "the_loaded_die"], "skip_gold": 40}
			panel.open(choice, GameData.db, RunState.data)
			await _focus_card(panel)


		"pause", "abandon", "settings", "rebind":
			_backdrop("res://assets/art/backgrounds/act1/far.png")
			var menu: PauseMenu = PauseMenu.attach(self)
			await get_tree().process_frame
			menu.open()
			await get_tree().create_timer(0.3, true, false, true).timeout
			match screen:
				"abandon":
					menu.call(&"_on_abandon")
				"settings", "rebind":
					menu.call(&"_on_settings")
					if _args.has("tab"):
						await get_tree().create_timer(0.3, true, false, true).timeout
						var tabbed: Node = menu.get(&"_sub") as Node
						if tabbed != null:
							tabbed.call(&"_show_tab", int(_args["tab"]))
							await _focus_row(tabbed)
					if screen == "rebind":
						await get_tree().create_timer(0.3, true, false, true).timeout
						var settings: Node = menu.get(&"_sub") as Node
						if settings != null:
							settings.call(&"_on_rebind")
		"confirm":
			_backdrop("res://assets/art/backgrounds/act1/far.png")
			var layer := _overlay()
			var d := ConfirmDialog.new()
			layer.add_child(d)
			d.ask("Pour the last of the good ale down the drain?", "Pour it", "Keep the ale")
		"buttons":
			_backdrop("res://assets/art/backgrounds/act1/far.png")
			_show_buttons(_overlay())
		"class_select":
			_backdrop("res://assets/art/backgrounds/act1/far.png")
			match str(_args.get("legacy", "locked")):
				"unlocked":
					Profile.data.legacy = {"classes_unlocked": ["hedge_witch"], "stories_completed": 1, "veteran_seen": true}
				"open":
					Profile.data.legacy = {"classes_unlocked": ["hedge_witch"], "stories_completed": 1, "veteran_seen": true, "class_select_open": true}
					Profile.data.tavern[PlayerClasses.TAVERN_KEY] = "hedge_witch"
			var select := ClassSelectScreen.new()
			select.setup(GameData.db, Profile.data)
			_overlay().add_child(select)
			select.finished.connect(func(id: String) -> void: print("class_select: finished '%s'" % id))
			await get_tree().process_frame
			await get_tree().process_frame
			if _args.has("focus"):
				var cards: Array[ClassCard] = select.cards()
				cards[clampi(int(_args["focus"]), 0, cards.size() - 1)].grab_focus()
			if _args.has("choose"):
				await get_tree().create_timer(0.4, true, false, true).timeout
				select.choose(str(_args["choose"]))
		"roll_fail", "roll_pass":
			_backdrop("res://assets/art/backgrounds/act1/far.png")
			var roll: RollPanel = preload("res://src/ui/roll_panel/roll_panel.tscn").instantiate()
			add_child(roll)
			var r := RollResult.new()
			r.stat = &"finesse"
			r.dc = 12
			r.natural = 7 if screen == "roll_fail" else 15
			r.dice = [r.natural]
			r.modifier = 2
			r.modifier_parts = [{"label": "Finesse", "value": 2}]
			r.success = r.natural + r.modifier >= r.dc
			roll.present(r, 2, func() -> RollResult: return r)


# --row=<n>: moves focus down n times from the tab's first row (scrolls the
# list the way a player would).
func _focus_row(settings: Node) -> void:
	for i: int in int(_args.get("row", "0")):
		await get_tree().process_frame
		var at: Control = settings.get_viewport().gui_get_focus_owner()
		if at == null:
			return
		var next: Control = at.find_valid_focus_neighbor(SIDE_BOTTOM)
		if next != null:
			next.grab_focus()
	await get_tree().process_frame


func _focus_card(panel: LevelUpPanel) -> void:
	if not _args.has("focus"):
		return
	await get_tree().process_frame
	var cards: Array[ChoiceCard] = panel.cards()
	var i: int = clampi(int(_args["focus"]), 0, cards.size() - 1)
	cards[i].grab_focus()


# A themed full-screen layer for a screen shown on its own.
func _overlay() -> Control:
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = preload("res://assets/ui/theme.tres")
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	return root


# Three of each plank button: at rest, focused (or hovered) and pressed,
# so the 1 px lift and sink (ButtonFeel) show side by side.
func _show_buttons(root: Control) -> void:
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(centre)
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"PanelOak"
	centre.add_child(panel)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override(&"h_separation", 10)
	grid.add_theme_constant_override(&"v_separation", 8)
	panel.add_child(grid)
	for head: String in ["At rest", "Focused", "Pressed"]:
		var l := Label.new()
		l.text = head
		l.theme_type_variation = &"LabelMicro"
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		grid.add_child(l)
	var to_focus: Button = null
	for variation: StringName in [&"", &"ButtonPrimary", &"ButtonDanger"]:
		for state: int in 3:
			var b := Button.new()
			b.text = ["Pour a pint", "Open the cellar", "Abandon night"][[&"", &"ButtonPrimary", &"ButtonDanger"].find(variation)]
			b.theme_type_variation = variation
			b.custom_minimum_size = Vector2(120, 20)
			grid.add_child(b)
			if state == 1:
				# Focus lends the hover face: show it on every row.
				b.add_theme_stylebox_override(&"normal", b.get_theme_stylebox(&"hover"))
				b.add_theme_color_override(&"font_color", b.get_theme_color(&"font_hover_color"))
				if to_focus == null:
					to_focus = b
			elif state == 2:
				b.toggle_mode = true
				b.button_pressed = true
				b.focus_mode = Control.FOCUS_NONE
	if to_focus != null:
		to_focus.grab_focus.call_deferred()


func _backdrop(path: String) -> void:
	var bg := CanvasLayer.new()
	bg.layer = -10
	add_child(bg)
	if ResourceLoader.exists(path):
		var t := TextureRect.new()
		t.texture = load(path)
		t.set_anchors_preset(Control.PRESET_FULL_RECT)
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.add_child(t)
