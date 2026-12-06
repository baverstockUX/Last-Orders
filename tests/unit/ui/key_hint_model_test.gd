extends GdUnitTestSuite
## KeyHintModel: which hints show where, key naming, fitting and the
## shipped config in data/balance/ui.json.

const UI_JSON: String = "res://data/balance/ui.json"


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
