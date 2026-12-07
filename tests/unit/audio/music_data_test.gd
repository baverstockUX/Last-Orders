extends GdUnitTestSuite
## The shipped music data (data/audio.json, data/balance/audio.json and the
## built files): which track plays where per act and node kind, Tobin's two
## songs and the changes between them, and the loop facts MusicLoop relies
## on (a twin before loop_offset and at the file end; exits inside the song).

const Director := preload("res://src/audio/audio_director.gd")
const CUES_PATH: String = "res://data/audio.json"
const BALANCE_PATH: String = "res://data/balance/audio.json"
const MUSIC: String = "res://assets/audio/music/"

var _cues: Dictionary = {}
var _audio: Dictionary = {}


func before() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(CUES_PATH))
	for c: Variant in (data as Dictionary)["cues"]:
		_cues[str(c["id"])] = c
	_audio = (JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH)) as Dictionary)["audio"]


func _stream_of(scene: StringName, act: int, kind: String) -> String:
	var cue: String = Director.resolve_scene_cue(_audio, scene, act, kind)
	if cue.is_empty() or cue == Director.KEEP:
		return cue
	return str(_cues[cue]["stream"]).get_file()


func _twin() -> float:
	return float(_audio["music_loop"]["twin_s"])


func test_title_plays_the_title_track() -> void:
	assert_str(_stream_of(&"title", 1, "")).is_equal("title.ogg")


func test_tavern_leaves_the_music_to_tobin() -> void:
	assert_str(_stream_of(&"tavern", 1, "")).is_equal("")


func test_act_two_dungeon_plays_the_drowned_cellar_everywhere() -> void:
	for scene: StringName in [&"run_map", &"combat_room", &"event", &"merchant", &"hearth", &"treasure"]:
		assert_str(_stream_of(scene, 2, "fight")).is_equal("drowned_cellar.ogg")


func test_act_one_dungeon_keeps_the_cellar() -> void:
	assert_str(_stream_of(&"run_map", 1, "")).is_equal("cellar.ogg")
	assert_str(_stream_of(&"combat_room", 1, "fight")).is_equal("cellar.ogg")


func test_act_three_dungeon_plays_battling_the_shadow_everywhere() -> void:
	for scene: StringName in [&"run_map", &"combat_room", &"event", &"merchant", &"hearth", &"treasure"]:
		assert_str(_stream_of(scene, 3, "fight")).is_equal("battling_the_shadow.ogg")


func test_elite_fights_per_act() -> void:
	assert_str(_stream_of(&"combat_room", 1, "elite")).is_equal("elites.ogg")
	assert_str(_stream_of(&"combat_room", 2, "elite")).is_equal("last_stand.ogg")
	assert_str(_stream_of(&"combat_room", 3, "elite")).is_equal("dark_lords_tavern.ogg")


func test_bosses_per_act() -> void:
	assert_str(_stream_of(&"boss_room", 1, "boss")).is_equal("elites.ogg")
	assert_str(_stream_of(&"boss_room", 2, "boss")).is_equal("last_stand.ogg")
	assert_str(_stream_of(&"boss_room", 3, "boss")).is_equal("dark_lords_tavern.ogg")


func test_combat_room_boss_request_in_act_three_plays_the_dark_lords_tavern() -> void:
	# combat_room.gd asks for music_boss_act{act} itself on a boss node; the
	# director leaves that request alone (only elite fights are remapped).
	var got: String = Director.remap_request(_audio, &"boss_room", 3, "boss", "music_boss_act3")
	assert_str(got).is_equal("music_boss_act3")
	assert_str(str(_cues[got]["stream"]).get_file()).is_equal("dark_lords_tavern.ogg")


func test_act_three_music_is_its_own() -> void:
	var others: Array[String] = []
	for id: String in ["music_act1", "music_elite_act1", "music_boss_act1", "music_act2", "music_elite_act2", "music_boss_act2"]:
		others.append(str(_cues[id]["stream"]))
	for id: String in ["music_act3", "music_elite_act3", "music_boss_act3"]:
		assert_bool(others.has(str(_cues[id]["stream"]))).is_false()


func test_act_three_cues_sit_at_the_level_of_their_counterparts() -> void:
	# The files are all baked to the same loudness; the cue trims match the
	# other acts' dungeon (-1.5 dB) and elite or boss (-1.0 dB) cues.
	assert_float(float(_cues["music_act3"]["volume_db"])).is_equal(float(_cues["music_act2"]["volume_db"]))
	assert_float(float(_cues["music_elite_act3"]["volume_db"])).is_equal(float(_cues["music_elite_act2"]["volume_db"]))
	assert_float(float(_cues["music_boss_act3"]["volume_db"])).is_equal(float(_cues["music_boss_act2"]["volume_db"]))


func test_elite_room_request_for_act_music_keeps_the_elite_track_in_shipped_data() -> void:
	for act: int in [1, 2, 3]:
		var asked: String = "music_act%d" % act
		var got: String = Director.remap_request(_audio, &"combat_room", act, "elite", asked)
		assert_str(got).is_equal("music_elite_act%d" % act)


func test_tobin_has_two_songs_at_the_same_level() -> void:
	var songs: Array[Dictionary] = LutePlayer.songs_from(_audio["lute"])
	assert_int(songs.size()).is_equal(2)
	var a: Dictionary = _cues[String(songs[0]["cue"])]
	var b: Dictionary = _cues[String(songs[1]["cue"])]
	assert_float(float(a["volume_db"])).is_equal(float(b["volume_db"]))
	assert_str(str(a["stream"])).is_not_equal(str(b["stream"]))
	for s: Dictionary in songs:
		assert_float(float(s["beat_s"])).is_between(0.3, 0.4)


func test_each_song_can_change_into_the_other_through_a_transition() -> void:
	var songs: Array[Dictionary] = LutePlayer.songs_from(_audio["lute"])
	var exits: Dictionary = _audio["music_loop"]["exits"]
	var then: Dictionary = _audio["music_loop"]["then"]
	for s: Dictionary in songs:
		for o: Dictionary in songs:
			if s["cue"] == o["cue"]:
				continue
			var ex: Dictionary = exits[String(s["cue"])][String(o["cue"])]
			var via: String = str(ex["via"])
			assert_bool(_cues.has(via)).is_true()
			assert_bool(bool(_cues[via]["loop"])).is_false()
			assert_float(float(_cues[via]["volume_db"])).is_equal(float(_cues[String(s["cue"])]["volume_db"]))
			assert_str(str(then[via])).is_equal(String(o["cue"]))


func test_looping_tracks_have_a_twin_before_loop_offset_and_at_the_end() -> void:
	for id: String in _cues:
		var c: Dictionary = _cues[id]
		if str(c["bus"]) != "Music" or not bool(c.get("loop", true)):
			continue
		var s: AudioStreamOggVorbis = load(str(c["stream"])) as AudioStreamOggVorbis
		assert_object(s).is_not_null()
		assert_bool(s.loop).is_true()
		assert_float(s.loop_offset).is_greater(_twin())
		assert_float(s.get_length()).is_greater(s.loop_offset + 60.0)


func test_exits_sit_inside_the_song_away_from_its_twins() -> void:
	var exits: Dictionary = _audio["music_loop"]["exits"]
	for from: String in exits:
		var s: AudioStreamOggVorbis = load(str(_cues[from]["stream"])) as AudioStreamOggVorbis
		for to: String in exits[from]:
			var at: float = float(exits[from][to]["at_s"])
			assert_float(at).is_greater(s.loop_offset)
			assert_float(at + _twin()).is_less(s.get_length() - _twin())
			var via: AudioStreamOggVorbis = load(str(_cues[str(exits[from][to]["via"])]["stream"])) as AudioStreamOggVorbis
			assert_float(via.get_length()).is_greater(2.0 * _twin())


func test_every_music_file_is_in_the_music_folder() -> void:
	for id: String in _cues:
		if str(_cues[id]["bus"]) == "Music":
			assert_str(str(_cues[id]["stream"])).starts_with(MUSIC)
			assert_bool(ResourceLoader.exists(str(_cues[id]["stream"]))).is_true()
