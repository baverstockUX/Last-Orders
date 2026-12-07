extends GdUnitTestSuite
## StingerChoice: which stinger a finished run plays, and the shipped data
## that goes with it (the cues exist, the music ducks by volume for the
## length of the stinger, a win's flourish cannot play twice running).

const CUES_PATH: String = "res://data/audio.json"
const BALANCE_PATH: String = "res://data/balance/audio.json"

var _cues: Dictionary = {}
var _audio: Dictionary = {}


func before() -> void:
	for c: Variant in (JSON.parse_string(FileAccess.get_file_as_string(CUES_PATH)) as Dictionary)["cues"]:
		_cues[str(c["id"])] = c
	_audio = (JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH)) as Dictionary)["audio"]


func test_a_death_plays_the_defeat_stinger() -> void:
	assert_str(String(StingerChoice.for_outcome("death"))).is_equal("stinger_defeat")


func test_a_won_run_plays_the_victory_stinger() -> void:
	assert_str(String(StingerChoice.for_outcome("victory"))).is_equal("stinger_victory")


func test_an_abandoned_or_unknown_run_plays_nothing() -> void:
	assert_str(String(StingerChoice.for_outcome("abandon"))).is_equal("")
	assert_str(String(StingerChoice.for_outcome(""))).is_equal("")
	assert_str(String(StingerChoice.for_outcome("something_else"))).is_equal("")


func test_both_stingers_have_cues_and_files() -> void:
	for id: StringName in [StingerChoice.VICTORY, StingerChoice.DEFEAT]:
		assert_bool(_cues.has(String(id))).is_true()
		assert_bool(ResourceLoader.exists(str(_cues[String(id)]["stream"]))).is_true()
		assert_str(str(_cues[String(id)]["bus"])).is_equal("SFX")


func test_the_music_ducks_by_volume_for_about_the_stinger() -> void:
	assert_float(float(_audio["duck"]["stinger_db"])).is_between(-18.0, -3.0)
	var duck_s: float = StingerChoice.duck_seconds(_audio["stinger"])
	assert_float(duck_s).is_between(2.0, 4.5)
	for id: StringName in [StingerChoice.VICTORY, StingerChoice.DEFEAT]:
		var stream: AudioStream = load(str(_cues[String(id)]["stream"])) as AudioStream
		assert_float(stream.get_length()).is_between(2.0, 4.0)
		assert_float(duck_s).is_greater_equal(stream.get_length() - 0.5)


func test_duck_seconds_defaults_and_never_goes_negative() -> void:
	assert_float(StingerChoice.duck_seconds({})).is_greater(0.0)
	assert_float(StingerChoice.duck_seconds({"duck_s": -2.0})).is_equal(0.0)
	assert_float(StingerChoice.duck_seconds({"duck_s": 0})).is_equal(0.0)


func test_results_and_ending_keep_the_music_so_the_duck_has_something_to_duck() -> void:
	assert_str(str(_audio["scene_music"]["run_results"])).is_equal("keep")
	assert_str(str(_audio["scene_music"]["ending"])).is_equal("keep")


func test_the_victory_flourish_cannot_play_twice_running() -> void:
	# The ending plays it under the title card, then the results screen asks
	# again a few seconds later: the cue's own gap drops the repeat.
	assert_float(float(_cues["stinger_victory"].get("min_interval_s", 0.0))).is_greater_equal(10.0)
	var picker := SfxPicker.new()
	var gap: float = float(_cues["stinger_victory"]["min_interval_s"])
	assert_bool(picker.allow(&"stinger_victory", 100.0, gap)).is_true()
	assert_bool(picker.allow(&"stinger_victory", 106.0, gap)).is_false()
