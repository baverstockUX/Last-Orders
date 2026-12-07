extends GdUnitTestSuite
## DialogueBlips: which cue a speaker's text plays, the off switch, and the
## shipped blip cues (one per patron, quiet, rate-limited, files present).

const AUDIO_PATH: String = "res://data/audio.json"
const PATRONS: Array[String] = ["mara", "tobin", "hal", "brenna", "pip", "ysolde"]


func _cues() -> Dictionary:
	var out: Dictionary = {}
	for c: Dictionary in (JSON.parse_string(FileAccess.get_file_as_string(AUDIO_PATH)) as Dictionary)["cues"]:
		out[StringName(str(c["id"]))] = c
	return out


func test_each_speaker_gets_their_own_cue() -> void:
	assert_str(String(DialogueBlips.cue_for("mara", 0))).is_equal("blip_mara")
	assert_str(String(DialogueBlips.cue_for("pip", 3))).is_equal("blip_pip")
	assert_str(String(DialogueBlips.cue_for("", 0))).is_equal("blip")


func test_tobin_whispers_until_a_hand_is_won_then_gains_pitch() -> void:
	assert_str(String(DialogueBlips.cue_for("tobin", 0))).is_equal("blip_tobin")
	assert_str(String(DialogueBlips.cue_for("tobin", 1))).is_equal("blip_tobin_voiced")
	assert_str(String(DialogueBlips.cue_for("tobin_tales", 2))).is_equal("blip_tobin_voiced")
	assert_str(String(DialogueBlips.cue_for("tobin_tales", 0))).is_equal("blip_tobin_tales")


func test_the_setting_turns_blips_off_and_defaults_on() -> void:
	assert_bool(DialogueBlips.enabled({})).is_true()
	assert_bool(DialogueBlips.enabled({"dialogue_blips": "yes"})).is_true()
	assert_bool(DialogueBlips.enabled({"dialogue_blips": false})).is_false()
	assert_str(String(DialogueBlips.cue_for("mara", 0, {"dialogue_blips": false}))).is_equal("")
	assert_str(String(DialogueBlips.cue_for("mara", 0, {"dialogue_blips": true}))).is_equal("blip_mara")


func test_due_counts_revealed_characters() -> void:
	assert_bool(DialogueBlips.due(2, 0, 3)).is_false()
	assert_bool(DialogueBlips.due(3, 0, 3)).is_true()
	assert_bool(DialogueBlips.due(5, 3, 3)).is_false()
	assert_bool(DialogueBlips.due(1, 0, 0)).is_true()


func test_every_patron_has_a_voiced_cue_with_variants() -> void:
	var cues: Dictionary = _cues()
	var streams: Dictionary = {}
	for id: String in PATRONS + ["tobin_voiced"]:
		var key := StringName("blip_" + id)
		assert_bool(cues.has(key)).override_failure_message("no cue %s" % key).is_true()
		var c: Dictionary = cues[key]
		assert_bool(ResourceLoader.exists(str(c["stream"]))).is_true()
		assert_array(c.get("variants", [])).has_size(2)
		for v: String in c["variants"]:
			assert_bool(ResourceLoader.exists(v)).is_true()
		# Distinct per speaker: nobody shares a file.
		assert_bool(streams.has(c["stream"])).is_false()
		streams[c["stream"]] = true


func test_blips_are_quiet_and_rate_limited() -> void:
	var cues: Dictionary = _cues()
	for key: StringName in cues:
		if not String(key).begins_with("blip"):
			continue
		var c: Dictionary = cues[key]
		assert_str(str(c["bus"])).is_equal("SFX")
		assert_float(float(c["volume_db"])).is_less_equal(-4.0)
		assert_float(float(c.get("min_interval_s", 0.0))).is_between(0.04, 0.2)
		assert_float(float(c.get("pitch_jitter", 0.0))).is_between(0.01, 0.1)


func test_an_unknown_speaker_falls_back_to_the_plain_blip() -> void:
	var cues: Dictionary = _cues()
	var has := func(id: StringName) -> bool: return cues.has(id)
	assert_str(String(SfxPicker.resolve(DialogueBlips.cue_for("ending", 0), has))).is_equal("blip")
	assert_str(String(SfxPicker.resolve(DialogueBlips.cue_for("tobin_tales", 0), has))).is_equal("blip_tobin")
	assert_str(String(SfxPicker.resolve(DialogueBlips.cue_for("brenna", 0), has))).is_equal("blip_brenna")
