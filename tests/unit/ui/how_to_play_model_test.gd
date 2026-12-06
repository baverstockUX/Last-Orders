extends GdUnitTestSuite
## HowToPlayModel: page turning, the controls rows, and {action} tokens
## filled in per device (hud-and-menus.md, How to Play). The last two tests
## check the shipped words in data/balance/how_to_play.json against the
## real action list in data/controls.json, so a renamed action cannot leave
## a page showing a raw token.

const HOW_TO_PLAY_PATH: String = "res://data/balance/how_to_play.json"
const CONTROLS_PATH: String = "res://data/controls.json"


static func _cfg() -> Dictionary:
	return {
		"pages": [
			{"id": "a", "tab": "Basics", "sections": [{"heading": "H", "text": "Press {jump} then {attack}."}]},
			{"id": "b", "tab": "Dice", "sections": [{"items": [["20", "Crit"]]}]},
			{"id": "c", "tab": "Controls", "kind": "controls", "sections": []},
			{"id": "broken"},
		],
		"controls": [
			{"id": "drop", "label": "Drop down", "join": " + ", "actions": ["move_down", "jump"], "pad": "Down + A", "touch": "Down + JUMP"},
			{"label": "Jump", "actions": ["jump"], "pad": "A / Cross", "touch": "JUMP"},
			{"label": "Light attack", "actions": ["attack"], "pad": "X / Square", "touch": "ATK"},
		],
	}


static func _keys(action: StringName, _prefer: String = "") -> String:
	return {&"jump": "Space", &"attack": "J", &"move_down": "S"}.get(action, "")


func test_pages_without_a_tab_are_skipped() -> void:
	var m := HowToPlayModel.new(_cfg())
	assert_int(m.page_count()).is_equal(3)
	assert_array(Array(m.tabs())).contains_exactly(["Basics", "Dice", "Controls"])


func test_next_and_previous_wrap_round() -> void:
	var m := HowToPlayModel.new(_cfg())
	assert_bool(m.prev_page()).is_true()
	assert_int(m.page).is_equal(2)
	assert_bool(m.next_page()).is_true()
	assert_int(m.page).is_equal(0)


func test_go_to_clamps_and_reports_no_change() -> void:
	var m := HowToPlayModel.new(_cfg())
	assert_bool(m.go_to(99)).is_true()
	assert_int(m.page).is_equal(2)
	assert_bool(m.go_to(2)).is_false()
	assert_bool(m.go_to(-5)).is_true()
	assert_int(m.page).is_equal(0)


func test_one_page_never_turns() -> void:
	var m := HowToPlayModel.new({"pages": [{"tab": "Only"}]})
	assert_bool(m.next_page()).is_false()
	assert_bool(m.prev_page()).is_false()


func test_empty_config_is_safe() -> void:
	var m := HowToPlayModel.new({})
	assert_int(m.page_count()).is_equal(0)
	assert_bool(m.next_page()).is_false()
	assert_array(m.sections()).is_empty()
	assert_bool(m.is_controls_page()).is_false()


func test_controls_page_is_flagged() -> void:
	var m := HowToPlayModel.new(_cfg())
	assert_bool(m.is_controls_page(2)).is_true()
	assert_bool(m.is_controls_page(0)).is_false()


func test_tokens_name_keys_on_keyboard() -> void:
	var m := HowToPlayModel.new(_cfg())
	var text: String = m.expand("Press {jump} then {attack}.", HowToPlayModel.SCHEME_KEYBOARD, _keys)
	assert_str(text).is_equal("Press Space then J.")


func test_tokens_name_pad_buttons_on_gamepad() -> void:
	var m := HowToPlayModel.new(_cfg())
	var text: String = m.expand("{jump}", HowToPlayModel.SCHEME_GAMEPAD, _keys, "<%s>")
	assert_str(text).is_equal("<A / Cross>")


func test_tokens_name_touch_buttons_on_touch() -> void:
	var m := HowToPlayModel.new(_cfg())
	assert_str(m.expand("{attack}", HowToPlayModel.SCHEME_TOUCH, _keys)).is_equal("ATK")


func test_a_row_token_joins_its_keys() -> void:
	var m := HowToPlayModel.new(_cfg())
	assert_str(m.expand("{drop}", HowToPlayModel.SCHEME_KEYBOARD, _keys)).is_equal("S + Space")
	assert_str(m.expand("{drop}", HowToPlayModel.SCHEME_GAMEPAD, _keys)).is_equal("Down + A")


func test_an_action_token_prefers_its_own_row() -> void:
	# "jump" is listed by the drop row too; the Jump row wins on pad.
	var m := HowToPlayModel.new(_cfg())
	assert_str(m.expand("{jump}", HowToPlayModel.SCHEME_GAMEPAD, _keys)).is_equal("A / Cross")


func test_an_unbound_key_falls_back_to_the_label() -> void:
	var m := HowToPlayModel.new(_cfg())
	var none: Callable = func(_a: StringName, _p: String = "") -> String: return ""
	assert_str(m.expand("{attack}", HowToPlayModel.SCHEME_KEYBOARD, none)).is_equal("Light attack")


func test_an_unknown_token_never_shows_braces() -> void:
	var m := HowToPlayModel.new(_cfg())
	var text: String = m.expand("{use_item} and {", HowToPlayModel.SCHEME_GAMEPAD, _keys)
	assert_str(text).is_equal("Use Item and {")


func test_shipped_pages_only_name_real_actions() -> void:
	var cfg: Dictionary = _shipped(HOW_TO_PLAY_PATH).get("how_to_play", {})
	var actions: Array = _shipped_actions()
	var m := HowToPlayModel.new(cfg)
	assert_int(m.page_count()).is_greater_equal(8)
	var re := RegEx.create_from_string("\\{([a-z_]+)\\}")
	for i: int in m.page_count():
		for sec: Dictionary in m.sections(i):
			var texts: Array = [str(sec.get("text", ""))]
			for it: Variant in sec.get("items", []):
				texts.append(str((it as Array)[1]))
			for t: String in texts:
				for hit: RegExMatch in re.search_all(t):
					var a: String = hit.get_string(1)
					var row: Dictionary = m.row_for_action(a)
					assert_bool(actions.has(a) or str(row.get("id", "")) == a).override_failure_message("unknown token {%s} in %s" % [a, m.page_at(i)["id"]]).is_true()
					assert_bool(row.is_empty()).override_failure_message("no controls row for {%s}" % a).is_false()


func test_shipped_controls_rows_name_real_actions() -> void:
	var cfg: Dictionary = _shipped(HOW_TO_PLAY_PATH).get("how_to_play", {})
	var actions: Array = _shipped_actions()
	var m := HowToPlayModel.new(cfg)
	assert_int(m.control_rows().size()).is_greater(0)
	for row: Dictionary in m.control_rows():
		assert_str(str(row.get("pad", ""))).is_not_empty()
		assert_str(str(row.get("touch", ""))).is_not_empty()
		for a: Variant in row.get("actions", []):
			assert_bool(actions.has(str(a))).override_failure_message("unknown action %s" % a).is_true()


static func _shipped(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


static func _shipped_actions() -> Array:
	var out: Array = []
	for a: Variant in _shipped(CONTROLS_PATH).get("actions", []):
		out.append(str((a as Dictionary).get("id", "")))
	return out
