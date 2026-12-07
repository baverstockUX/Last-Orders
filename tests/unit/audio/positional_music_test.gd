extends GdUnitTestSuite
## PositionalMusic: its partner voice sits at the same spot with the same
## settings (so a splice cannot move or colour the sound), a song starts on
## the first voice through MusicLoop, and a fade-out stops both voices.

const SONG: String = "res://assets/audio/music/tavern_lute.ogg"


func _music() -> PositionalMusic:
	var m: PositionalMusic = auto_free(PositionalMusic.new())
	add_child(m)
	m.configure({"panning_strength": 0.7, "makeup_db": 2.0}, null, null)
	return m


func test_partner_voice_matches_the_player() -> void:
	var m := _music()
	var partner: AudioStreamPlayer2D = m.get_node(^"Partner") as AudioStreamPlayer2D
	assert_object(partner).is_not_null()
	assert_str(String(partner.bus)).is_equal("Music")
	assert_float(partner.attenuation).is_equal(m.attenuation)
	assert_float(partner.max_distance).is_equal(m.max_distance)
	assert_float(partner.panning_strength).is_equal_approx(0.7, 0.0001)
	assert_vector(partner.position).is_equal(Vector2.ZERO)


func test_start_plays_the_song_on_the_first_voice() -> void:
	var m := _music()
	m.start(load(SONG) as AudioStream, 0.0, 0.0)
	assert_bool(m.is_sounding()).is_true()
	assert_bool(m.playing).is_true()
	assert_int(m.music_loop().active_slot()).is_equal(0)
	assert_str(String(m.current_cue())).is_equal("stream")


func test_missing_stream_plays_nothing() -> void:
	var m := _music()
	m.start(null, 0.0, 0.0)
	assert_bool(m.is_sounding()).is_false()


func test_fade_out_to_nothing_stops_both_voices() -> void:
	var m := _music()
	m.start(load(SONG) as AudioStream, 0.0, 0.0)
	m.fade_out(0.0)
	assert_bool(m.is_sounding()).is_false()
	assert_int(m.music_loop().state()).is_equal(MusicLoop.IDLE)
