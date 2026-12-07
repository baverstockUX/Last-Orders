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


func test_full_list_for_the_first_nights_and_while_tips_are_on() -> void:
	var m := KeyHintModel.new({"full_nights": 1})
	assert_bool(m.wants_full(0, false)).is_true()
	assert_bool(m.wants_full(1, false)).is_true()
	assert_bool(m.wants_full(2, false)).is_false()
	assert_bool(m.wants_full(9, true)).is_true()
	# the default keeps the full list for the first night
	assert_int(KeyHintModel.new({}).full_nights()).is_equal(1)
	assert_bool(KeyHintModel.new({"full_nights": 3}).wants_full(3, false)).is_true()


func test_short_context_takes_over_only_for_the_scene_itself() -> void:
	var cfg: Dictionary = _cfg()
	(cfg["scenes"] as Dictionary)["combat_room"] = {"context": "combat", "short_context": "combat_short", "focus_context": "menu"}
	var m := KeyHintModel.new(cfg)
	assert_str(m.context_for(&"combat_room", false, false, false)).is_equal("combat")
	assert_str(m.context_for(&"combat_room", false, false, false, true)).is_equal("combat")
	assert_str(m.context_for(&"combat_room", false, false, false, false)).is_equal("combat_short")
	# menus, pause and dialogue keep their own lists
	assert_str(m.context_for(&"combat_room", false, false, true, false)).is_equal("menu")
	assert_str(m.context_for(&"combat_room", true, false, false, false)).is_equal("menu")
	assert_str(m.context_for(&"combat_room", false, true, false, false)).is_equal("dialogue")
	# a scene with no short list keeps its full one
	assert_str(m.context_for(&"tavern", false, false, false, false)).is_equal("tavern")


func test_when_hints_show_only_while_the_thing_is_held() -> void:
	var cfg: Dictionary = {"contexts": {"c": [
		{"actions": ["move_left"], "text": "Attack"},
		{"actions": ["move_right"], "text": "Cast", "when": "spell"},
		{"actions": ["interact"], "text": "Item", "when": "item"},
	]}}
	var m := KeyHintModel.new(cfg)
	var texts: Callable = func(hints: Array[Dictionary]) -> Array:
		return hints.map(func(h: Dictionary) -> String: return str(h["text"]))
	assert_array(texts.call(m.hints_for("c", _keys, {"spell": false, "item": false}))).is_equal(["Attack"])
	assert_array(texts.call(m.hints_for("c", _keys, {"spell": true, "item": false}))).is_equal(["Attack", "Cast"])
	assert_array(texts.call(m.hints_for("c", _keys, {"spell": false, "item": true}))).is_equal(["Attack", "Item"])
	# nothing said about what is held: every hint shows
	assert_array(texts.call(m.hints_for("c", _keys))).is_equal(["Attack", "Cast", "Item"])
	var pads: Callable = func(_a: StringName) -> String: return "south"
	assert_int(m.pad_hints_for("c", pads, {"spell": false, "item": false}).size()).is_equal(1)
	assert_int(m.pad_hints_for("c", pads).size()).is_equal(3)


## The combat strip after the first night: only the contextual essentials.
func test_shipped_combat_short_list_is_the_essentials() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(UI_JSON)) as Dictionary
	var cfg: Dictionary = (data["ui"] as Dictionary)["key_hints"] as Dictionary
	var m := KeyHintModel.new(cfg)
	var any_key: Callable = func(_a: StringName, _p: String) -> String: return "J"
	var texts: Callable = func(hints: Array[Dictionary]) -> Array:
		return hints.map(func(h: Dictionary) -> String: return str(h["text"]))
	for scene: StringName in [&"combat_room", &"boss_room"]:
		var ctx: String = m.context_for(scene, false, false, false, false)
		assert_str(ctx).is_equal("combat_short")
		assert_array(texts.call(m.hints_for(ctx, any_key, {"spell": false, "item": false}))).is_equal(["Attack", "Heavy", "Dash"])
		assert_array(texts.call(m.hints_for(ctx, any_key, {"spell": true, "item": true}))).is_equal(["Attack", "Heavy", "Dash", "Cast", "Item"])
		var full: Array = texts.call(m.hints_for(m.context_for(scene, false, false, false, true), any_key, {"spell": true, "item": true}))
		for word: String in ["Move", "Jump", "Drop", "Attack", "Heavy", "Dash", "Cast", "Item", "Map", "Pause"]:
			assert_bool(full.has(word)).override_failure_message("full list lost %s" % word).is_true()


## The short combat strip fits one row at 640 x 360 in Jersey, at the normal
## gap, with the default keys and everything held.
func test_shipped_combat_short_list_fits_one_row_in_jersey() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(UI_JSON)) as Dictionary
	var cfg: Dictionary = (data["ui"] as Dictionary)["key_hints"] as Dictionary
	var controls: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CONTROLS_JSON)) as Dictionary
	var keys: Dictionary = {}
	for b: Variant in controls.get("actions", []):
		for ev: InputEvent in InputService.events_for_binding(b as Dictionary):
			if ev is InputEventKey and not keys.has(StringName(str((b as Dictionary)["id"]))):
				var k := ev as InputEventKey
				keys[StringName(str((b as Dictionary)["id"]))] = OS.get_keycode_string(k.physical_keycode if k.physical_keycode != KEY_NONE else k.keycode)
	var resolve: Callable = func(action: StringName, _prefer: String) -> String: return str(keys.get(action, ""))
	var m := KeyHintModel.new(cfg)
	var hints: Array[Dictionary] = m.hints_for("combat_short", resolve, {"spell": true, "item": true})
	assert_int(hints.size()).is_equal(5)
	var font: Font = UiFonts.font_for(&"micro", UiFonts.JERSEY_STYLE, 100)
	var word_px: int = UiThemeBuilder.role_size(&"micro", 100, UiFonts.JERSEY_STYLE)
	var cap_px: int = UiFonts.crisp_size(font, maxi(UiThemeBuilder.MIN_FONT_SIZE, word_px - 1))
	var widths := PackedFloat32Array()
	for h: Dictionary in hints:
		var w: float = float(cfg.get("cap_gap_px", 3))
		for k: String in h["keys"]:
			w += KeyCap.cap_size(k, cap_px, font).x + 1.0
		w += ceilf(font.get_string_size(str(h["text"]), HORIZONTAL_ALIGNMENT_LEFT, -1, word_px).x)
		widths.append(w)
	var side: float = float(m.placement(&"combat_room")["side_px"])
	var plan: Dictionary = KeyHintBar.plan(widths, float(m.gap_px()), float(cfg.get("tight_gap_px", 4)), 640.0 - side * 2.0, int(cfg.get("max_rows", 2)))
	assert_array(Array(plan["rows"])).is_equal([5])
	assert_float(float(plan["gap"])).is_equal(float(m.gap_px()))


# Art round 2 (lane combat): fights keep the strip to one row in the bottom
# band (under the floor); other scenes keep the shared max_rows.
func test_fights_keep_one_row() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(UI_JSON)) as Dictionary
	var m := KeyHintModel.new((data["ui"] as Dictionary)["key_hints"] as Dictionary)
	assert_int(int(m.placement(&"combat_room").get("max_rows", 0))).is_equal(1)
	assert_int(int(m.placement(&"boss_room").get("max_rows", 0))).is_equal(1)
	assert_bool(m.placement(&"tavern").has("max_rows")).is_false()
