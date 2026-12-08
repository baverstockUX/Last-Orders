extends GdUnitTestSuite
## Every room hazard that can end a night has a name on the night-ends page
## (data/balance/ui.json results.words.hazards), so "Felled by" never shows
## a raw id. The room hazards are the recap entries with a rule
## (data/balance/recap.json). Reads the shipped data on purpose.


func _json(path: String) -> Dictionary:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return v if v is Dictionary else {}


func test_every_room_hazard_has_a_results_name() -> void:
	# Arrange
	var recap: Dictionary = _json("res://data/balance/recap.json").get("recap", {})
	var names: Dictionary = _json("res://data/balance/ui.json")["ui"]["results"]["words"]["hazards"]
	var room_hazards: Array = []
	for id: String in recap.get("hazards", {}):
		if str(recap["hazards"][id].get("rule", "")) != "":
			room_hazards.append(id)
	# Act and assert
	assert_array(room_hazards).contains(["barrel_rack", "ember", "spikes", "mould"])
	for id: String in room_hazards:
		assert_str(str(names.get(id, ""))).override_failure_message("no results name for hazard %s" % id).is_not_empty()
