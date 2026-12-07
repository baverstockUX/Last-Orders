extends GdUnitTestSuite
## CreditsScreen data: data/balance/credits.json parses into the lines the
## screen shows, names what the brief asks for, and broken data is survived.

const PATH: String = "res://data/balance/credits.json"


func _texts(rows: Array[Dictionary]) -> String:
	var out: PackedStringArray = []
	for r: Dictionary in rows:
		out.append(str(r["text"]))
	return "\n".join(out)


func test_file_parses_and_names_everything() -> void:
	var cfg: Dictionary = CreditsScreen.load_cfg(PATH)
	var rows: Array[Dictionary] = CreditsScreen.entries(cfg)
	assert_int(rows.size()).is_greater(12)
	assert_that(rows[0]["kind"]).is_equal(CreditsScreen.TITLE)
	assert_str(str(rows[0]["text"])).is_equal("Last Orders")
	var all: String = _texts(rows)
	for wanted: String in ["A game by", "Godot", "Suno", "ElevenLabs", "Jersey 10", "Pixelify Sans", "Jacquard 12",
			"New Rocker", "SIL Open Font License", "Soft Type Project Authors", "Pixelify Sans Project Authors", "Thank you"]:
		assert_bool(all.contains(wanted)).override_failure_message("credits lack '%s'" % wanted).is_true()


func test_no_dashes_in_the_words() -> void:
	var all: String = _texts(CreditsScreen.entries(CreditsScreen.load_cfg(PATH)))
	assert_bool(all.contains("—")).is_false()
	assert_bool(all.contains("--")).is_false()


func test_sections_become_heading_lines_and_gaps() -> void:
	var rows: Array[Dictionary] = CreditsScreen.entries({"sections": [
		{"style": "title", "lines": ["Game"]},
		{"heading": "Music", "lines": ["One", "  ", 7, "Two"]},
		{"heading": "Empty"},
		"nonsense",
		{"style": "wrong", "lines": ["Plain"]},
	]})
	var kinds: Array[StringName] = []
	for r: Dictionary in rows:
		kinds.append(r["kind"])
	assert_array(kinds).is_equal([
		CreditsScreen.TITLE, CreditsScreen.GAP, CreditsScreen.HEADING, CreditsScreen.BODY, CreditsScreen.BODY,
		CreditsScreen.GAP, CreditsScreen.HEADING, CreditsScreen.GAP, CreditsScreen.BODY])
	assert_str(str(rows[3]["text"])).is_equal("One")


func test_broken_or_missing_data_falls_back() -> void:
	assert_array(CreditsScreen.entries({})).is_empty()
	assert_array(CreditsScreen.entries({"sections": "oops"})).is_empty()
	var fallback: Dictionary = CreditsScreen.load_cfg("res://data/balance/no_such_file.json")
	assert_str(_texts(CreditsScreen.entries(fallback))).is_equal("Last Orders")
