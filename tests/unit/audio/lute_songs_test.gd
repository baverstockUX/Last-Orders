extends GdUnitTestSuite
## LutePlayer song choice: Tobin's songs come from balance.audio.lute.songs,
## the pick is uniform on the RNG it is given (the tavern's cosmetic stream),
## the same seed gives the same songs, and each song strums to its own beat.

const CFG: Dictionary = {
	"songs": [{"cue": "music_tavern", "beat_s": 0.3413}, {"cue": "music_tavern_2", "beat_s": 0.3404}, {"beat_s": 0.5}],
}


func _rng(seed_value: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = seed_value
	return r


func test_songs_are_read_and_entries_without_a_cue_skipped() -> void:
	var songs: Array[Dictionary] = LutePlayer.songs_from(CFG)
	assert_int(songs.size()).is_equal(2)
	assert_str(String(songs[0]["cue"])).is_equal("music_tavern")
	assert_float(float(songs[1]["beat_s"])).is_equal_approx(0.3404, 0.00001)


func test_missing_songs_list_gives_none() -> void:
	assert_int(LutePlayer.songs_from({}).size()).is_equal(0)
	assert_int(LutePlayer.songs_from({"songs": "nope"}).size()).is_equal(0)
	assert_str(String(LutePlayer.choose_song([], _rng(1)))).is_equal("")


func test_same_seed_same_songs() -> void:
	var songs: Array[Dictionary] = LutePlayer.songs_from(CFG)
	var a := _rng(4242)
	var b := _rng(4242)
	for i: int in 20:
		assert_str(String(LutePlayer.choose_song(songs, a))).is_equal(String(LutePlayer.choose_song(songs, b)))


func test_both_songs_come_up_about_evenly() -> void:
	var songs: Array[Dictionary] = LutePlayer.songs_from(CFG)
	var r := _rng(7)
	var second: int = 0
	var draws: int = 400
	for i: int in draws:
		if LutePlayer.choose_song(songs, r) == &"music_tavern_2":
			second += 1
	assert_int(second).is_between(160, 240)


func test_each_song_has_its_own_beat_and_a_transition_keeps_the_last() -> void:
	var songs: Array[Dictionary] = LutePlayer.songs_from(CFG)
	assert_float(LutePlayer.beat_for(songs, &"music_tavern", 0.5)).is_equal_approx(0.3413, 0.00001)
	assert_float(LutePlayer.beat_for(songs, &"music_tavern_2", 0.5)).is_equal_approx(0.3404, 0.00001)
	assert_float(LutePlayer.beat_for(songs, &"music_tavern_1to2", 0.3413)).is_equal_approx(0.3413, 0.00001)


func test_song_cues_lists_the_songs_then_their_transitions_once() -> void:
	var songs: Array[Dictionary] = LutePlayer.songs_from(CFG)
	var loop_cfg: Dictionary = {"exits": {
		"music_tavern": {"music_tavern_2": {"at_s": 155.0, "via": "music_tavern_1to2"}},
		"music_tavern_2": {"music_tavern": {"at_s": 129.0, "via": "music_tavern_2to1"}},
	}}
	var cues: Array[StringName] = LutePlayer.song_cues(songs, loop_cfg)
	assert_array(cues).contains_exactly([&"music_tavern", &"music_tavern_2", &"music_tavern_1to2", &"music_tavern_2to1"])
	assert_array(LutePlayer.song_cues(songs, {})).contains_exactly([&"music_tavern", &"music_tavern_2"])
