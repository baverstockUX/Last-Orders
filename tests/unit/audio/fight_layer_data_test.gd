extends GdUnitTestSuite
## The shipped fight layer data (balance.audio.fight_layer, data/audio.json
## and the built files): every act track is listed, every layer named has a
## cue and a file with its track's exact length and loop point, and a track
## listed without a layer says why.

const CUES_PATH: String = "res://data/audio.json"
const BALANCE_PATH: String = "res://data/balance/audio.json"
const ACT_CUES: Array[String] = ["music_act1", "music_act2", "music_act3"]

var _cues: Dictionary = {}
var _cfg: Dictionary = {}


func before() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(CUES_PATH))
	for c: Variant in (data as Dictionary)["cues"]:
		_cues[str(c["id"])] = c
	_cfg = ((JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH)) as Dictionary)["audio"] as Dictionary)["fight_layer"]


func _tracks() -> Dictionary:
	return _cfg["tracks"]


func test_every_act_track_is_listed() -> void:
	for cue: String in ACT_CUES:
		assert_bool(_tracks().has(cue)).override_failure_message("%s is not in fight_layer.tracks" % cue).is_true()


func test_listed_tracks_are_music_cues() -> void:
	for cue: String in _tracks():
		assert_bool(_cues.has(cue)).override_failure_message("%s is not a cue" % cue).is_true()


func test_a_track_without_a_layer_says_why() -> void:
	for cue: String in _tracks():
		var t: Dictionary = _tracks()[cue]
		if str(t.get("layer", "")).is_empty():
			assert_str(str(t.get("reason", ""))).override_failure_message("%s has no layer and no reason" % cue).is_not_empty()
			assert_dict(FightLayerState.track(_cfg, StringName(cue))).is_empty()


func test_every_layer_has_a_cue_and_a_file() -> void:
	for cue: String in _tracks():
		var layer: String = str((_tracks()[cue] as Dictionary).get("layer", ""))
		if layer.is_empty():
			continue
		assert_bool(_cues.has(layer)).override_failure_message("layer cue %s is missing" % layer).is_true()
		var e: Dictionary = _cues[layer]
		assert_str(str(e["bus"])).is_equal("Music")
		assert_bool(bool(e.get("loop", false))).is_true()
		assert_bool(ResourceLoader.exists(str(e["stream"]))).override_failure_message("%s is missing" % e["stream"]).is_true()


func test_every_layer_matches_its_track_length_and_loop_point() -> void:
	var checked: int = 0
	for cue: String in _tracks():
		var layer: String = str((_tracks()[cue] as Dictionary).get("layer", ""))
		if layer.is_empty():
			continue
		var track := load(str(_cues[cue]["stream"])) as AudioStreamOggVorbis
		var over := load(str(_cues[layer]["stream"])) as AudioStreamOggVorbis
		assert_object(track).is_not_null()
		assert_object(over).is_not_null()
		# Same sample count at the same rate: the lengths are equal to the sample.
		assert_float(over.get_length()).override_failure_message("%s: %f s against %f s" % [layer, over.get_length(), track.get_length()]) \
			.is_equal_approx(track.get_length(), 0.5 / 48000.0)
		assert_float(over.loop_offset).is_equal_approx(track.loop_offset, 0.000001)
		assert_bool(over.loop).is_equal(track.loop)
		checked += 1
	assert_int(checked).is_greater(0)


func test_the_layer_sits_under_its_track() -> void:
	for cue: String in _tracks():
		var layer: String = str((_tracks()[cue] as Dictionary).get("layer", ""))
		if layer.is_empty():
			continue
		assert_float(float(_cues[layer]["volume_db"])).is_less(float(_cues[cue]["volume_db"]))


func test_bar_lengths_and_fades_are_sane() -> void:
	for cue: String in _tracks():
		assert_float(float((_tracks()[cue] as Dictionary)["bar_s"])).is_between(0.8, 4.0)
	var fl := FightLayerState.new(_cfg)
	assert_float(fl.fade_in_s).is_between(0.1, 2.0)
	assert_float(fl.fade_out_bars).is_between(0.25, 2.0)
	assert_float(fl.hold_s).is_between(0.5, 6.0)
