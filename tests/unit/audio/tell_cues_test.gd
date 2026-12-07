extends GdUnitTestSuite
## Pass 4 cues in data/audio.json: every enemy in data/enemies.json resolves
## a wind-up ("tell") cue for each of its attacks, the shared family
## wind-ups stay subtle (a minimum interval, never louder than the enemies'
## own tells), and the new HUD and combat cues point at files that exist.

const AUDIO_JSON: String = "res://data/audio.json"
const ENEMIES_JSON: String = "res://data/enemies.json"
const NEW_CUES: Array[String] = ["boss_dazed", "cast_start", "low_hp_heartbeat", "xp_mote"]
const FAMILY_PREFIX: String = "res://assets/audio/sfx/oneshots/tell_fam_"

var _cues: Dictionary = {}


func before() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(AUDIO_JSON)) as Dictionary
	for c: Dictionary in data["cues"]:
		_cues[StringName(str(c["id"]))] = c


func _has(cue: StringName) -> bool:
	return _cues.has(cue)


func _enemies() -> Array:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ENEMIES_JSON)) as Dictionary
	return data["enemies"] as Array


func _files(cue: Dictionary) -> Array[String]:
	var out: Array[String] = [str(cue.get("stream", ""))]
	for v: Variant in cue.get("variants", []):
		out.append(str(v))
	return out


func test_every_enemy_resolves_a_tell_cue_of_its_own() -> void:
	for e: Dictionary in _enemies():
		var id: String = str(e["id"])
		var cue: StringName = SfxPicker.resolve(StringName("tell_" + id), _has)
		assert_str(String(cue)).override_failure_message("enemy %s has no tell cue" % id).is_equal("tell_" + id)


func test_every_attack_of_every_enemy_resolves_to_its_enemys_tell() -> void:
	for e: Dictionary in _enemies():
		var id: String = str(e["id"])
		for a: Dictionary in e.get("attacks", []):
			# EnemyBody fires the attack's own tell_cue, else tell_<enemy>_<attack>.
			var params: Dictionary = a.get("params", {}) if a.get("params") is Dictionary else {}
			var asked: String = str(params.get("tell_cue", "tell_%s_%s" % [id, a["id"]]))
			var cue: String = String(SfxPicker.resolve(StringName(asked), _has))
			assert_bool(cue.begins_with("tell_" + id)).override_failure_message("%s resolves to '%s'" % [asked, cue]).is_true()


func test_tell_cue_files_exist() -> void:
	for id: StringName in _cues:
		if not String(id).begins_with("tell_"):
			continue
		for path: String in _files(_cues[id]):
			assert_bool(FileAccess.file_exists(path)).override_failure_message("%s: missing %s" % [id, path]).is_true()


func test_family_tells_are_subtle() -> void:
	var families: Dictionary = {}
	for id: StringName in _cues:
		var cue: Dictionary = _cues[id]
		if not str(cue.get("stream", "")).begins_with(FAMILY_PREFIX):
			continue
		families[str(cue["stream"])] = true
		assert_str(str(cue.get("bus", ""))).is_equal("SFX")
		# They play a lot: a repeat guard, and never above the bespoke tells (-5 dB).
		assert_float(float(cue.get("min_interval_s", 0.0))).override_failure_message("%s needs a min_interval_s" % id).is_greater_equal(0.3)
		assert_float(float(cue.get("volume_db", 0.0))).override_failure_message("%s is too loud" % id).is_less_equal(-3.0)
		var pitch: float = float(cue.get("pitch", 1.0))
		assert_bool(pitch >= 0.75 and pitch <= 1.3).override_failure_message("%s pitch %s" % [id, pitch]).is_true()
	# about six shared wind-ups, not one per enemy
	assert_int(families.size()).is_between(5, 7)


func test_no_generic_tell_entry_swallows_unknown_enemies() -> void:
	# A plain "tell" entry would give every future enemy the same wind-up
	# without anyone choosing it.
	assert_bool(_cues.has(&"tell")).is_false()
	assert_str(String(SfxPicker.resolve(&"tell_some_new_enemy_bite", _has))).is_equal("")


func test_new_hud_and_combat_cues_resolve_to_existing_files() -> void:
	for id: String in NEW_CUES:
		assert_str(String(SfxPicker.resolve(StringName(id), _has))).override_failure_message("no cue %s" % id).is_equal(id)
		var cue: Dictionary = _cues[StringName(id)]
		assert_str(str(cue.get("bus", ""))).is_equal("SFX")
		for path: String in _files(cue):
			assert_bool(FileAccess.file_exists(path)).override_failure_message("%s: missing %s" % [id, path]).is_true()


func test_xp_mote_tick_is_guarded_against_stacking() -> void:
	var cue: Dictionary = _cues[&"xp_mote"]
	assert_float(float(cue.get("min_interval_s", 0.0))).is_greater_equal(0.05)
	assert_float(float(cue.get("pitch_jitter", 0.0))).is_greater(0.0)
	assert_float(float(_cues[&"low_hp_heartbeat"].get("min_interval_s", 0.0))).is_greater(0.0)
