extends GdUnitTestSuite
## Content gate for the event plates (events lane brief: every event id in
## data/events.json has its painted vignette). Reads the shipped events file
## and the ui balance file, so it is the lane's one test that touches
## res://data; the plates are checked for their native size and full opacity.

const EVENTS_FILE: String = "res://data/events.json"
const UI_FILE: String = "res://data/balance/ui.json"


func _event_ids() -> PackedStringArray:
	var out := PackedStringArray()
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(EVENTS_FILE))
	if not (parsed is Dictionary):
		return out
	var list: Variant = (parsed as Dictionary).get("events", [])
	if list is Array:
		for e: Variant in list:
			if e is Dictionary and (e as Dictionary).has("id"):
				out.append(str((e as Dictionary)["id"]))
	return out


func _plate_lights() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(UI_FILE))
	if not (parsed is Dictionary):
		return {}
	var ui: Variant = (parsed as Dictionary).get("ui", {})
	var events: Variant = (ui as Dictionary).get("events", {}) if ui is Dictionary else {}
	var lights: Variant = (events as Dictionary).get("plate_lights", {}) if events is Dictionary else {}
	return lights if lights is Dictionary else {}


func test_events_file_lists_events() -> void:
	assert_int(_event_ids().size()).override_failure_message("no ids read from %s" % EVENTS_FILE).is_greater(0)


func test_every_event_has_a_plate() -> void:
	for id: String in _event_ids():
		assert_bool(EventArt.has_art(id)).override_failure_message("missing plate %s" % EventArt.path(id)).is_true()


func test_every_plate_is_native_size() -> void:
	for id: String in _event_ids():
		var tex: Texture2D = load(EventArt.path(id)) as Texture2D
		if tex == null:
			continue
		assert_vector(Vector2(tex.get_size())).override_failure_message("%s is not 256x192" % id) \
			.is_equal(Vector2(EventArt.PLATE_SIZE))


func test_every_plate_is_fully_opaque() -> void:
	for id: String in _event_ids():
		var tex: Texture2D = load(EventArt.path(id)) as Texture2D
		if tex == null:
			continue
		assert_int(tex.get_image().detect_alpha()).override_failure_message("%s has transparent pixels" % id) \
			.is_equal(Image.ALPHA_NONE)


func test_plate_lights_name_real_events_inside_their_plate() -> void:
	var ids: PackedStringArray = _event_ids()
	var table: Dictionary = _plate_lights()
	assert_int(table.size()).override_failure_message("ui.events.plate_lights is empty").is_greater(0)
	for id: Variant in table:
		assert_bool(ids.has(str(id))).override_failure_message("plate_lights names unknown event %s" % id).is_true()
		var raw: Array = table[id]
		assert_int(EventArt.lights_from(table, str(id)).size()) \
			.override_failure_message("%s has a light outside its plate" % id).is_equal(raw.size())
