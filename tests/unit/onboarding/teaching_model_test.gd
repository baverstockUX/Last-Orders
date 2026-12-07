extends GdUnitTestSuite
## TeachingModel: when the first-night teaching room is owed, which chalk
## prompts hang on its wall, and when its door opens (hud-and-menus.md rule
## 16a). The last tests check the shipped block in data/balance/onboarding.json
## against the room in data/rooms.json and the bindings in data/controls.json.

const ONBOARDING_PATH: String = "res://data/balance/onboarding.json"
const ROOMS_PATH: String = "res://data/rooms.json"
const CONTROLS_PATH: String = "res://data/controls.json"
const UI_PATH: String = "res://data/balance/ui.json"
const TIMEOUT_S: float = 30.0
const SKIP_S: float = 1.0
const MOVE_PX: float = 40.0


static func _cfg() -> Dictionary:
	return {
		"enabled": true, "room_id": "teach", "timeout_s": TIMEOUT_S, "skip_hold_s": SKIP_S, "move_px": MOVE_PX,
		"steps": [
			{"id": "move", "actions": ["move_left"], "text": "Move", "core": true},
			{"id": "jump", "actions": ["jump"], "text": "Jump", "core": true},
			{"id": "drop", "actions": ["move_down"], "text": "Drop"},
			{"id": "cast", "actions": ["cast"], "text": "Cast", "when": "spell"},
			{"actions": ["attack"], "text": "No id"},
		],
	}


func test_due_for_a_new_player_with_tips_on() -> void:
	assert_bool(TeachingModel.due(_cfg(), {}, true, false)).is_true()


func test_not_due_when_tips_are_off_or_past_the_first_nights() -> void:
	assert_bool(TeachingModel.due(_cfg(), {}, false, false)).is_false()


func test_never_due_on_a_veteran_night() -> void:
	assert_bool(TeachingModel.due(_cfg(), {}, true, true)).is_false()


func test_not_due_once_finished_and_due_again_after_replay() -> void:
	var record: Dictionary = {}
	TeachingModel.finish(record, TeachingModel.OPEN_SKIP)
	assert_bool(TeachingModel.is_finished(record)).is_true()
	assert_bool(TeachingModel.due(_cfg(), record, true, false)).is_false()
	TeachingModel.replay(record)
	assert_bool(TeachingModel.due(_cfg(), record, true, false)).is_true()


func test_not_due_when_switched_off_or_without_a_room() -> void:
	var off: Dictionary = _cfg()
	off["enabled"] = false
	assert_bool(TeachingModel.due(off, {}, true, false)).is_false()
	var no_room: Dictionary = _cfg()
	no_room["room_id"] = ""
	assert_bool(TeachingModel.due(no_room, {}, true, false)).is_false()
	assert_bool(TeachingModel.due({}, {}, true, false)).is_false()


func test_only_the_first_act_one_fight_matches() -> void:
	assert_bool(TeachingModel.node_matches(1, "fight", 1)).is_true()
	assert_bool(TeachingModel.node_matches(1, "fight", 2)).is_false()
	assert_bool(TeachingModel.node_matches(2, "fight", 1)).is_false()
	assert_bool(TeachingModel.node_matches(1, "event", 1)).is_false()


func test_apply_to_state_names_the_room_and_never_flips_it() -> void:
	var state: Dictionary = {"room_id": "cellar_a", "flipped": true, "seed": 7}
	TeachingModel.apply_to_state(state, _cfg())
	assert_str(str(state["room_id"])).is_equal("teach")
	assert_bool(bool(state[TeachingModel.STATE_KEY])).is_true()
	assert_bool(bool(state["flipped"])).is_false()
	assert_int(int(state["seed"])).is_equal(7)


func test_the_cast_prompt_shows_only_with_a_spell() -> void:
	assert_int(TeachingModel.new(_cfg(), {"spell": false}).steps().size()).is_equal(3)
	assert_int(TeachingModel.new(_cfg(), {"spell": true}).steps().size()).is_equal(4)


func test_a_step_ticks_once() -> void:
	var m := TeachingModel.new(_cfg(), {"spell": false})
	assert_bool(m.mark("jump")).is_true()
	assert_bool(m.mark("jump")).is_false()
	assert_bool(m.is_marked("jump")).is_true()
	# Not on the wall: no spell held, and an unknown id.
	assert_bool(m.mark("cast")).is_false()
	assert_bool(m.mark("fly")).is_false()
	assert_that(m.progress()).is_equal(Vector2i(1, 3))


func test_move_ticks_after_enough_walking_either_way() -> void:
	var m := TeachingModel.new(_cfg())
	assert_bool(m.add_movement(MOVE_PX * 0.5)).is_false()
	assert_bool(m.add_movement(-MOVE_PX * 0.5)).is_true()
	assert_bool(m.add_movement(MOVE_PX)).is_false()


func test_the_door_opens_once_when_the_core_steps_are_ticked() -> void:
	var m := TeachingModel.new(_cfg())
	m.mark("move")
	assert_that(m.tick(0.1, false)).is_equal(&"")
	m.mark("jump")
	assert_bool(m.core_done()).is_true()
	assert_that(m.tick(0.1, false)).is_equal(TeachingModel.OPEN_CORE)
	assert_that(m.tick(0.1, false)).is_equal(&"")
	assert_bool(m.is_open()).is_true()
	assert_that(m.opened_by()).is_equal(TeachingModel.OPEN_CORE)


func test_holding_skip_opens_the_door_and_letting_go_resets_it() -> void:
	var m := TeachingModel.new(_cfg())
	assert_that(m.tick(SKIP_S * 0.6, true)).is_equal(&"")
	assert_float(m.skip_progress()).is_equal_approx(0.6, 0.001)
	assert_that(m.tick(0.1, false)).is_equal(&"")
	assert_float(m.skip_progress()).is_equal(0.0)
	assert_that(m.tick(SKIP_S * 0.6, true)).is_equal(&"")
	assert_that(m.tick(SKIP_S * 0.6, true)).is_equal(TeachingModel.OPEN_SKIP)


func test_nobody_is_stuck_the_door_opens_after_the_wait() -> void:
	var m := TeachingModel.new(_cfg())
	assert_that(m.tick(TIMEOUT_S - 1.0, false)).is_equal(&"")
	assert_that(m.tick(1.0, false)).is_equal(TeachingModel.OPEN_TIMEOUT)


func test_a_heavy_move_ticks_heavy_and_any_other_ticks_attack() -> void:
	assert_str(TeachingModel.step_for_move(&"heavy")).is_equal("heavy")
	assert_str(TeachingModel.step_for_move(&"light_2")).is_equal("attack")


func test_switching_tips_back_on_owes_the_room_again() -> void:
	var record: Dictionary = {}
	var onboarding := OnboardingModel.new({}, record)
	TeachingModel.finish(record, TeachingModel.OPEN_CORE)
	onboarding.replay()
	assert_bool(TeachingModel.is_finished(record)).is_false()


func test_shipped_block_fits_the_shipped_room() -> void:
	var block: Dictionary = TeachingModel.block(_shipped(ONBOARDING_PATH).get("onboarding", {}))
	assert_bool(bool(block.get("enabled", false))).is_true()
	var room: Dictionary = {}
	for r: Variant in _shipped(ROOMS_PATH).get("rooms", []):
		if str((r as Dictionary).get("id", "")) == str(block.get("room_id", "")):
			room = r
	assert_str(str(room.get("kind", ""))).is_equal(TeachingLesson.ROOM_KIND)
	assert_int(int(room.get("act", 0))).is_equal(1)
	assert_bool(room.has("waves")).is_false()
	var layout: RoomLayout = RoomParser.parse(room)
	assert_array(layout.errors).is_empty()
	# One screen: nothing to scroll to, every prompt in view from the door.
	assert_int(layout.width * RoomLayout.TILE_PX).is_equal(640)
	assert_bool(layout.exit_cells.is_empty()).is_false()
	var actions: Array = []
	for a: Variant in _shipped(CONTROLS_PATH).get("actions", []):
		actions.append(str((a as Dictionary).get("id", "")))
	assert_bool(actions.has(str(block.get("skip_action", "")))).is_true()
	var marks: Array = (block.get("steps", []) as Array).duplicate()
	marks.append(block.get("skip", {}))
	var ids: Array = []
	var core: int = 0
	for s: Variant in block.get("steps", []):
		var step: Dictionary = s
		ids.append(str(step.get("id", "")))
		core += 1 if bool(step.get("core", false)) else 0
		for a: Variant in step.get("actions", []):
			assert_bool(actions.has(str(a))).override_failure_message("unknown action %s" % str(a)).is_true()
	for want: String in ["move", "jump", "drop", "attack", "heavy", "dash", "cast"]:
		assert_bool(ids.has(want)).override_failure_message("no %s prompt" % want).is_true()
	assert_int(core).is_greater_equal(3)
	for mk: Variant in marks:
		var cell: Array = (mk as Dictionary).get("cell", [])
		var at := Vector2i(int(floorf(float(cell[0]))), int(floorf(float(cell[1]))))
		assert_bool(layout.tile_at(at) == RoomLayout.TILE_AIR).override_failure_message("mark at %s is not on open wall" % str(cell)).is_true()
		_assert_plain(str((mk as Dictionary).get("text", "")))
	var d: Array = (block.get("dummy", {}) as Dictionary).get("cell", [])
	assert_bool(layout.tile_at(Vector2i(int(d[0]), int(d[1]))) == RoomLayout.TILE_AIR).is_true()
	assert_bool(layout.tile_at(Vector2i(int(d[0]), int(d[1]) + 1)) == RoomLayout.TILE_SOLID).is_true()
	for line: Variant in (block.get("lines", {}) as Dictionary).values():
		_assert_plain(str(line))
	# The key hint strip has the lesson's context.
	var contexts: Dictionary = _shipped(UI_PATH).get("ui", {}).get("key_hints", {}).get("contexts", {})
	assert_bool(contexts.has(str(block.get("key_hint_context", "")))).is_true()


func test_every_shipped_room_outside_the_lesson_still_has_waves() -> void:
	# rooms_schema.gd made "waves" optional for the teaching room only.
	for r: Variant in _shipped(ROOMS_PATH).get("rooms", []):
		var room: Dictionary = r
		if str(room.get("kind", "")) == TeachingLesson.ROOM_KIND:
			continue
		assert_bool(room.get("waves") is Array and not (room["waves"] as Array).is_empty()) \
			.override_failure_message("%s has no waves" % str(room.get("id", ""))).is_true()


func _assert_plain(text: String) -> void:
	assert_bool(text.is_empty()).is_false()
	assert_bool(text.contains("—") or text.contains("--")).override_failure_message("dash in: %s" % text).is_false()


static func _shipped(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}
