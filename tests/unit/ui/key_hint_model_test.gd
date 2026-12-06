extends GdUnitTestSuite
## KeyHintModel: which hints show where, key naming, fitting, the gamepad
## glyph mapping and the shipped config in data/balance/ui.json.

const UI_JSON: String = "res://data/balance/ui.json"
const CONTROLS_JSON: String = "res://data/controls.json"


func _cfg() -> Dictionary:
	return {
		"enabled": true,
		"paused_context": "menu",
		"defaults": {"align": "center", "bottom_px": 3, "side_px": 8},
		"scenes": {
			"tavern": {"context": "tavern", "focus_context": "menu"},
			"event": {"context": "run_menu", "align": "right", "bottom_px": 8},
		},
		"contexts": {
			"tavern": [
				{"actions": ["move_left", "move_right"], "text": "Move"},
				{"actions": ["interact"], "prefer": "E", "text": "Talk"},
				{"actions": ["unbound"], "text": "Gone"},
			],
			"menu": [{"keys": ["Up", "Down"], "text": "Choose"}, {"keys": ["Escape"], "text": "Back"}],
			"dialogue": [{"keys": ["Enter"], "text": "Next"}],
		},
	}


## A fake key resolver: fixed names, prefer honoured, "unbound" has no key.
func _keys(action: StringName, prefer: String) -> String:
	var table: Dictionary = {&"move_left": ["A", "Left"], &"move_right": ["D", "Right"], &"interact": ["W", "E", "Up"]}
	var list: Array = table.get(action, [])
	if list.is_empty():
		return ""
	if not prefer.is_empty() and list.has(prefer):
		return prefer
	return str(list[0])


func test_context_follows_scene_pause_dialogue_and_focus() -> void:
	var m := KeyHintModel.new(_cfg())
	assert_str(m.context_for(&"tavern", false, false, false)).is_equal("tavern")
	assert_str(m.context_for(&"tavern", false, false, true)).is_equal("menu")
	assert_str(m.context_for(&"tavern", true, false, false)).is_equal("menu")
	assert_str(m.context_for(&"tavern", true, true, true)).is_equal("dialogue")
	# A scene without focus_context keeps its own hints while a control has focus.
	assert_str(m.context_for(&"event", false, false, true)).is_equal("run_menu")
	assert_str(m.context_for(&"nowhere", false, false, false)).is_equal("")


func test_hints_use_live_keys_prefer_and_drop_unbound() -> void:
	var m := KeyHintModel.new(_cfg())
	var hints: Array[Dictionary] = m.hints_for("tavern", _keys)
	assert_int(hints.size()).is_equal(2)
	assert_array(hints[0]["keys"]).is_equal(["A", "D"])
	assert_str(str(hints[0]["text"])).is_equal("Move")
	assert_array(hints[1]["keys"]).is_equal(["E"])


func test_fixed_keys_are_shortened() -> void:
	var m := KeyHintModel.new(_cfg())
	var hints: Array[Dictionary] = m.hints_for("menu", _keys)
	assert_array(hints[0]["keys"]).is_equal(["Up", "Down"])
	assert_array(hints[1]["keys"]).is_equal(["Esc"])
	assert_bool(KeyHintModel.is_arrow("Up")).is_true()
	assert_bool(KeyHintModel.is_arrow("Esc")).is_false()


func test_unknown_context_is_empty() -> void:
	assert_int(KeyHintModel.new(_cfg()).hints_for("nope", _keys).size()).is_equal(0)
	assert_int(KeyHintModel.new({}).hints_for("tavern", _keys).size()).is_equal(0)


func test_fit_count_drops_from_the_end() -> void:
	var w := PackedFloat32Array([50.0, 50.0, 50.0])
	assert_int(KeyHintModel.fit_count(w, 10.0, 170.0)).is_equal(3)
	assert_int(KeyHintModel.fit_count(w, 10.0, 169.0)).is_equal(2)
	assert_int(KeyHintModel.fit_count(w, 10.0, 49.0)).is_equal(0)
	assert_int(KeyHintModel.fit_count(PackedFloat32Array(), 10.0, 100.0)).is_equal(0)


func test_placement_merges_scene_over_defaults() -> void:
	var m := KeyHintModel.new(_cfg())
	var p: Dictionary = m.placement(&"event")
	assert_str(str(p["align"])).is_equal("right")
	assert_float(float(p["bottom_px"])).is_equal(8.0)
	assert_float(float(p["side_px"])).is_equal(8.0)
	assert_str(str(m.placement(&"tavern")["align"])).is_equal("center")


func test_key_for_action_reads_the_input_map() -> void:
	var action := &"__key_hint_test"
	InputMap.add_action(action)
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_A
	InputMap.action_add_event(action, pad)
	var w := InputEventKey.new()
	w.keycode = KEY_W
	InputMap.action_add_event(action, w)
	var e := InputEventKey.new()
	e.keycode = KEY_E
	InputMap.action_add_event(action, e)
	assert_str(KeyHintModel.key_for_action(action)).is_equal("W")
	assert_str(KeyHintModel.key_for_action(action, "E")).is_equal("E")
	assert_str(KeyHintModel.key_for_action(action, "Q")).is_equal("W")
	assert_str(KeyHintModel.key_for_action(&"__missing_action")).is_equal("")
	InputMap.erase_action(action)


func test_shipped_config_covers_every_scene_context() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(UI_JSON)) as Dictionary
	var cfg: Dictionary = (data["ui"] as Dictionary)["key_hints"] as Dictionary
	var contexts: Dictionary = cfg["contexts"] as Dictionary
	for scene: String in (cfg["scenes"] as Dictionary):
		var s: Dictionary = (cfg["scenes"] as Dictionary)[scene] as Dictionary
		assert_bool(contexts.has(str(s["context"]))).override_failure_message("scene %s context" % scene).is_true()
		if s.has("focus_context"):
			assert_bool(contexts.has(str(s["focus_context"]))).is_true()
	assert_bool(contexts.has(str(cfg["paused_context"]))).is_true()
	assert_bool(contexts.has("dialogue")).is_true()
	for scene: String in ["title", "tavern", "run_map", "combat_room", "boss_room", "event", "merchant", "hearth", "treasure", "run_results", "ending"]:
		assert_bool((cfg["scenes"] as Dictionary).has(scene)).override_failure_message("missing scene %s" % scene).is_true()


## A fake pad resolver: the default pad positions, "unbound" has none.
func _pads(action: StringName) -> String:
	var table: Dictionary = {
		&"move_left": "dpad_left", &"move_right": "dpad_right", &"interact": "dpad_up",
		&"ui_accept": "south", &"ui_cancel": "east", &"pause": "start",
	}
	return str(table.get(action, ""))


func test_pad_hints_map_fixed_keys_to_dpad_and_menu_buttons() -> void:
	var m := KeyHintModel.new(_cfg())
	var hints: Array[Dictionary] = m.pad_hints_for("menu", _pads)
	assert_int(hints.size()).is_equal(2)
	assert_array(hints[0]["pad"]).is_equal(["dpad"])
	assert_str(str(hints[0]["text"])).is_equal("Choose")
	assert_array(hints[1]["pad"]).is_equal(["east"])
	var dialogue: Array[Dictionary] = m.pad_hints_for("dialogue", _pads)
	assert_array(dialogue[0]["pad"]).is_equal(["south"])


func test_pad_hints_read_actions_fold_dpad_and_drop_unbound() -> void:
	var m := KeyHintModel.new(_cfg())
	var hints: Array[Dictionary] = m.pad_hints_for("tavern", _pads)
	assert_int(hints.size()).is_equal(2)
	# Left and right on the d-pad fold into the whole d-pad.
	assert_array(hints[0]["pad"]).is_equal(["dpad"])
	assert_array(hints[1]["pad"]).is_equal(["dpad_up"])
	assert_str(str(hints[1]["text"])).is_equal("Talk")


func test_pad_override_names_positions_or_hides_the_hint() -> void:
	var cfg: Dictionary = {"contexts": {"play": [
		{"actions": ["move_left", "move_right"], "pad": ["stick_left"], "text": "Move"},
		{"keys": ["Escape"], "pad": [], "text": "Keyboard only"},
		{"keys": ["F12"], "text": "No pad twin"},
		{"actions": ["pause"], "text": "Pause"},
	]}}
	var hints: Array[Dictionary] = KeyHintModel.new(cfg).pad_hints_for("play", _pads)
	assert_int(hints.size()).is_equal(2)
	assert_array(hints[0]["pad"]).is_equal(["stick_left"])
	assert_array(hints[1]["pad"]).is_equal(["start"])
	# The keyboard view keeps every hint that has a key.
	assert_int(KeyHintModel.new(cfg).hints_for("play", _keys).size()).is_equal(3)


func test_collapse_pads_drops_blanks_and_repeats() -> void:
	var a: Array[String] = ["dpad_up", "", "dpad_up", "south"]
	assert_array(KeyHintModel.collapse_pads(a)).is_equal(["dpad_up", "south"])
	var b: Array[String] = ["dpad_left", "dpad_right", "south"]
	assert_array(KeyHintModel.collapse_pads(b)).is_equal(["dpad", "south"])
	var c: Array[String] = []
	assert_array(KeyHintModel.collapse_pads(c)).is_empty()


func test_visibility_follows_the_device() -> void:
	var m := KeyHintModel.new(_cfg())
	assert_bool(m.visible_for(InputService.SCHEME_KEYBOARD_MOUSE, false, false)).is_true()
	assert_bool(m.visible_for(InputService.SCHEME_GAMEPAD, false, false)).is_true()
	assert_bool(m.visible_for(InputService.SCHEME_GAMEPAD, true, false)).is_true()
	assert_bool(m.visible_for(InputService.SCHEME_TOUCH, true, true)).is_false()
	# A touchscreen device waits for a key before showing keycaps.
	assert_bool(m.visible_for(InputService.SCHEME_KEYBOARD_MOUSE, true, false)).is_false()
	assert_bool(m.visible_for(InputService.SCHEME_KEYBOARD_MOUSE, true, true)).is_true()
	var off_pad := KeyHintModel.new({"show_on_pad": false})
	assert_bool(off_pad.visible_for(InputService.SCHEME_GAMEPAD, false, false)).is_false()
	var off := KeyHintModel.new({"enabled": false})
	assert_bool(off.visible_for(InputService.SCHEME_KEYBOARD_MOUSE, false, false)).is_false()
	assert_bool(off.visible_for(InputService.SCHEME_GAMEPAD, false, false)).is_false()


func test_pad_cap_uses_the_family_glyph_and_label() -> void:
	var xb: Dictionary = KeyHintModel.pad_cap("south", PadGlyphs.XBOX)
	assert_str(str(xb["glyph"])).is_equal("res://assets/art/input/icon_pad-south_xbox_14x14.png")
	assert_str(str(xb["label"])).is_equal("A")
	var ps: Dictionary = KeyHintModel.pad_cap("east", PadGlyphs.PLAYSTATION)
	assert_str(str(ps["glyph"])).is_equal("res://assets/art/input/icon_pad-east_playstation_14x14.png")
	assert_str(str(ps["label"])).is_equal("Circle")
	assert_str(str(KeyHintModel.pad_cap("dpad", PadGlyphs.NINTENDO)["glyph"])).is_equal("res://assets/art/input/icon_pad-dpad_any_14x14.png")


func test_pad_for_action_reads_the_input_map() -> void:
	var action := &"__key_hint_pad_test"
	InputMap.add_action(action)
	var key := InputEventKey.new()
	key.keycode = KEY_J
	InputMap.action_add_event(action, key)
	var trig := InputEventJoypadMotion.new()
	trig.axis = JOY_AXIS_TRIGGER_RIGHT
	trig.axis_value = 1.0
	InputMap.action_add_event(action, trig)
	assert_str(KeyHintModel.pad_for_action(action)).is_equal("right_trigger")
	var west := InputEventJoypadButton.new()
	west.button_index = JOY_BUTTON_X
	InputMap.action_add_event(action, west)
	# A button wins over an axis.
	assert_str(KeyHintModel.pad_for_action(action)).is_equal("west")
	InputMap.erase_action(action)
	assert_str(KeyHintModel.pad_for_action(&"__missing_action")).is_equal("")


## Every shipped hint has a pad twin under the default bindings, and every
## glyph it needs exists for each family.
func test_shipped_config_shows_every_hint_on_a_pad() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(UI_JSON)) as Dictionary
	var cfg: Dictionary = (data["ui"] as Dictionary)["key_hints"] as Dictionary
	var controls: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CONTROLS_JSON)) as Dictionary
	var defaults: Dictionary = {}
	for list: String in ["actions", "menu"]:
		for b: Variant in controls.get(list, []):
			var events: Array = InputService.events_for_binding(b as Dictionary)
			defaults[StringName(str((b as Dictionary)["id"]))] = InputPrompts.position_for(InputPrompts.pick_pad_event(events))
	var resolve: Callable = func(action: StringName) -> String: return str(defaults.get(action, ""))
	var m := KeyHintModel.new(cfg)
	assert_bool(m.show_on_pad()).is_true()
	for ctx: String in (cfg["contexts"] as Dictionary):
		var on_pad: Array[Dictionary] = m.pad_hints_for(ctx, resolve)
		var raw: Array = (cfg["contexts"] as Dictionary)[ctx] as Array
		assert_int(on_pad.size()).override_failure_message("context %s lost a hint on a pad" % ctx).is_equal(raw.size())
		for h: Dictionary in on_pad:
			for pos: String in h["pad"]:
				for fam: StringName in [PadGlyphs.XBOX, PadGlyphs.PLAYSTATION, PadGlyphs.NINTENDO]:
					var path: String = str(KeyHintModel.pad_cap(pos, fam)["glyph"])
					assert_bool(ResourceLoader.exists(path)).override_failure_message("missing glyph %s" % path).is_true()
