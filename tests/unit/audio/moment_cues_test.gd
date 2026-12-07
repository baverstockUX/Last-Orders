extends GdUnitTestSuite
## The dice moment, stinger and transition cues other lanes fire: each id
## has its own entry and file in data/audio.json, sits on the SFX bus (no
## run-time buses, web safe), keeps to its length, and none can fall back
## to an unrelated sound through SfxPicker's "drop the last _word" rule.

const AUDIO_JSON: String = "res://data/audio.json"
const PROMPTS_JSON: String = "res://tools/audio/sfx_prompts.json"
const ONESHOTS: String = "res://assets/audio/sfx/oneshots/"

const MOMENTS: Array[StringName] = [&"nat20", &"nat1", &"moment_last_kill", &"moment_death", &"moment_boss_card", &"moment_levelup"]
const STINGERS: Array[StringName] = [&"stinger_victory", &"stinger_defeat"]
const TRANSITIONS: Array[StringName] = [&"transition_iris", &"transition_page", &"transition_shutter", &"transition_ember", &"transition_stairs"]
## Family stems: an entry with one of these ids would catch every
## misspelt or future "moment_x" and play it for the wrong beat.
const STEMS: Array[StringName] = [&"moment", &"transition", &"stinger", &"nat", &"moment_last"]
## Each transition is a short tactile tick (the brief: under half a second).
const TRANSITION_MAX_S: float = 0.5
const STINGER_RANGE_S := Vector2(2.0, 4.0)

var _cues: Dictionary = {}


func before() -> void:
	for c: Variant in (JSON.parse_string(FileAccess.get_file_as_string(AUDIO_JSON)) as Dictionary)["cues"]:
		_cues[str(c["id"])] = c


func _has(cue: StringName) -> bool:
	return _cues.has(String(cue))


func _all() -> Array[StringName]:
	var out: Array[StringName] = []
	out.append_array(MOMENTS)
	out.append_array(STINGERS)
	out.append_array(TRANSITIONS)
	return out


func _length(id: StringName) -> float:
	return (load(str(_cues[String(id)]["stream"])) as AudioStream).get_length()


func test_every_new_cue_resolves_to_itself_and_an_existing_file() -> void:
	for id: StringName in _all():
		assert_str(String(SfxPicker.resolve(id, _has))).override_failure_message("%s has no entry" % id).is_equal(String(id))
		var path: String = str(_cues[String(id)]["stream"])
		assert_bool(ResourceLoader.exists(path)).override_failure_message("%s: %s missing" % [id, path]).is_true()
		assert_object(load(path) as AudioStream).is_not_null()


func test_every_new_cue_has_its_own_sound() -> void:
	# No temporary aliases: each id plays a file named after it.
	for id: StringName in _all():
		assert_str(str(_cues[String(id)]["stream"])).is_equal("%s%s.ogg" % [ONESHOTS, id])


func test_new_cues_play_on_the_sfx_bus_of_the_bus_layout() -> void:
	for id: StringName in _all():
		assert_str(str(_cues[String(id)]["bus"])).is_equal("SFX")


func test_family_stems_have_no_entry_so_nothing_falls_back_to_them() -> void:
	for stem: StringName in STEMS:
		assert_bool(_has(stem)).override_failure_message("'%s' must not be a cue" % stem).is_false()


func test_an_unknown_moment_or_transition_is_silent_not_silly() -> void:
	for id: StringName in [&"moment_victory_lap", &"moment_last_stand", &"transition_wipe", &"transition_iris_out_fast_x",
			&"stinger_draw", &"nat_20", &"nat2"]:
		var got: StringName = SfxPicker.resolve(id, _has)
		# Either nothing, or a longer id of the same family it was built on.
		assert_bool(got == &"" or String(id).begins_with(String(got) + "_")).override_failure_message("%s fell back to %s" % [id, got]).is_true()
		if got != &"":
			assert_bool(_all().has(got)).is_true()
	assert_str(String(SfxPicker.resolve(&"moment_victory_lap", _has))).is_equal("")
	assert_str(String(SfxPicker.resolve(&"transition_wipe", _has))).is_equal("")


func test_a_more_specific_id_falls_back_inside_its_own_family() -> void:
	assert_str(String(SfxPicker.resolve(&"moment_boss_card_croupier", _has))).is_equal("moment_boss_card")
	assert_str(String(SfxPicker.resolve(&"transition_iris_out", _has))).is_equal("transition_iris")
	assert_str(String(SfxPicker.resolve(&"nat20_fortune", _has))).is_equal("nat20")


func test_combat_variants_are_the_same_sound_played_quieter() -> void:
	for id: String in ["nat20", "nat1"]:
		var quiet: Dictionary = _cues[id + "_combat"]
		assert_str(str(quiet["stream"])).is_equal(str(_cues[id]["stream"]))
		assert_float(float(quiet["volume_db"])).is_less(float(_cues[id]["volume_db"]))


func test_transitions_are_short_and_quiet() -> void:
	for id: StringName in TRANSITIONS:
		assert_float(_length(id)).override_failure_message("%s is %.2f s" % [id, _length(id)]).is_less(TRANSITION_MAX_S)
		assert_float(float(_cues[String(id)]["volume_db"])).is_less_equal(-4.0)


func test_stingers_run_two_to_four_seconds() -> void:
	for id: StringName in STINGERS:
		assert_float(_length(id)).is_between(STINGER_RANGE_S.x, STINGER_RANGE_S.y)


func test_moment_sounds_are_short() -> void:
	for id: StringName in MOMENTS:
		assert_float(_length(id)).is_between(0.2, 3.2)


func test_every_new_file_has_its_prompt_and_generation_recorded() -> void:
	var sounds: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(PROMPTS_JSON)) as Dictionary)["sounds"]
	for id: StringName in _all():
		assert_bool(sounds.has(String(id))).override_failure_message("%s has no prompt entry" % id).is_true()
		var e: Dictionary = sounds[String(id)]
		assert_str(str(e["prompt"])).is_not_empty()
		assert_str(str((e["files"] as Array)[0]["file"])).is_equal("%s.ogg" % id)
		assert_str(str((e["files"] as Array)[0]["generation"])).is_not_empty()
