extends GdUnitTestSuite
## SfxPicker: how a one-shot cue request resolves to a data entry (specific to
## generic), never repeats the same variant twice running, spreads pitch and
## drops repeats that come too fast. Also checks every one-shot entry in
## data/audio.json points at files that exist.

const AUDIO_JSON: String = "res://data/audio.json"

var _known: Dictionary = {}
var _rng: RandomNumberGenerator


func before_test() -> void:
	_known = {&"death": true, &"death_rat_king": true, &"swing": true, &"swing_warhammer": true}
	_rng = RandomNumberGenerator.new()
	_rng.seed = 1234


func _has(cue: StringName) -> bool:
	return _known.has(cue)


func test_exact_cue_wins() -> void:
	assert_str(String(SfxPicker.resolve(&"death_rat_king", _has))).is_equal("death_rat_king")


func test_specific_cue_falls_back_to_generic_parent() -> void:
	assert_str(String(SfxPicker.resolve(&"death_cellar_grunt", _has))).is_equal("death")
	assert_str(String(SfxPicker.resolve(&"swing_twin_daggers", _has))).is_equal("swing")
	assert_str(String(SfxPicker.resolve(&"swing_warhammer", _has))).is_equal("swing_warhammer")


func test_unknown_cue_resolves_to_nothing() -> void:
	assert_str(String(SfxPicker.resolve(&"tell_rat_king_bite", _has))).is_equal("")
	assert_str(String(SfxPicker.resolve(&"", _has))).is_equal("")


func test_variant_never_repeats_back_to_back() -> void:
	var picker := SfxPicker.new()
	var last: int = -1
	for i: int in 200:
		var v: int = picker.variant(&"hit", 4, _rng)
		assert_bool(v >= 0 and v < 4).is_true()
		assert_bool(v != last).is_true()
		last = v


func test_variant_uses_every_file() -> void:
	var picker := SfxPicker.new()
	var seen: Dictionary = {}
	for i: int in 200:
		seen[picker.variant(&"hit", 3, _rng)] = true
	assert_int(seen.size()).is_equal(3)


func test_single_file_is_always_index_zero() -> void:
	var picker := SfxPicker.new()
	for i: int in 5:
		assert_int(picker.variant(&"door", 1, _rng)).is_equal(0)


func test_pitch_stays_inside_jitter() -> void:
	for i: int in 200:
		var p: float = SfxPicker.pitch(0.08, _rng)
		assert_bool(p >= 0.92 and p <= 1.08).is_true()
	assert_float(SfxPicker.pitch(0.0, _rng)).is_equal(1.0)


func test_repeats_inside_min_interval_are_dropped() -> void:
	var picker := SfxPicker.new()
	assert_bool(picker.allow(&"hurt", 10.0, 0.1)).is_true()
	assert_bool(picker.allow(&"hurt", 10.05, 0.1)).is_false()
	assert_bool(picker.allow(&"hurt", 10.11, 0.1)).is_true()
	# Another cue has its own clock.
	assert_bool(picker.allow(&"hit", 10.11, 0.1)).is_true()


func test_zero_interval_never_drops() -> void:
	var picker := SfxPicker.new()
	for i: int in 3:
		assert_bool(picker.allow(&"hit", 1.0, 0.0)).is_true()


func test_every_one_shot_file_exists() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(AUDIO_JSON))
	var checked: int = 0
	for e: Dictionary in data["cues"]:
		if str(e.get("bus", "")) != "SFX":
			continue
		var paths: Array = [e["stream"]]
		paths.append_array(e.get("variants", []))
		for p: Variant in paths:
			assert_bool(ResourceLoader.exists(str(p))).override_failure_message("%s: %s missing" % [e["id"], p]).is_true()
			checked += 1
	assert_int(checked).is_greater(50)
