extends GdUnitTestSuite
## AudioDirector.resolve_scene_cue: elite fights get their own track (per
## act), other fights keep the act music, and unlisted scenes leave the music
## alone. AudioDirector.remap_request: a room that asks for the plain act cue
## during an elite fight keeps the elite track (the combat room used to ask
## for the act music after the scene change and so replaced the elite track).
## scene_sfx_trim_db: per-scene SFX trim, 0 when unlisted.

const Director := preload("res://src/audio/audio_director.gd")
const CFG: Dictionary = {
	"scene_music": {"title": "music_title", "tavern": "", "combat_room": "music_act{act}", "run_results": "keep"},
	"scene_music_by_kind": {"combat_room": {"elite": "music_elite_act{act}"}},
}


func test_elite_fight_plays_the_elite_cue_of_its_act() -> void:
	assert_str(Director.resolve_scene_cue(CFG, &"combat_room", 2, "elite")).is_equal("music_elite_act2")
	assert_str(Director.resolve_scene_cue(CFG, &"combat_room", 1, "elite")).is_equal("music_elite_act1")
	assert_str(Director.resolve_scene_cue(CFG, &"combat_room", 3, "elite")).is_equal("music_elite_act3")


func test_ordinary_fight_plays_the_act_cue() -> void:
	assert_str(Director.resolve_scene_cue(CFG, &"combat_room", 2, "fight")).is_equal("music_act2")
	assert_str(Director.resolve_scene_cue(CFG, &"combat_room", 1, "")).is_equal("music_act1")
	assert_str(Director.resolve_scene_cue(CFG, &"combat_room", 3, "fight")).is_equal("music_act3")


func test_kind_table_only_applies_to_its_scene() -> void:
	assert_str(Director.resolve_scene_cue(CFG, &"title", 1, "elite")).is_equal("music_title")


func test_unlisted_scene_keeps_the_music() -> void:
	assert_str(Director.resolve_scene_cue(CFG, &"merchant", 1, "elite")).is_equal(Director.KEEP)


func test_empty_cue_means_silence() -> void:
	assert_str(Director.resolve_scene_cue(CFG, &"tavern", 1, "")).is_equal("")


func test_act_is_never_below_one() -> void:
	assert_str(Director.resolve_scene_cue(CFG, &"combat_room", 0, "fight")).is_equal("music_act1")


func test_missing_kind_table_falls_back() -> void:
	var cfg: Dictionary = {"scene_music": {"combat_room": "music_act{act}"}}
	assert_str(Director.resolve_scene_cue(cfg, &"combat_room", 3, "elite")).is_equal("music_act3")


func test_elite_room_asking_for_act_music_keeps_the_elite_track() -> void:
	assert_str(Director.remap_request(CFG, &"combat_room", 1, "elite", "music_act1")).is_equal("music_elite_act1")
	assert_str(Director.remap_request(CFG, &"combat_room", 2, "elite", "music_act2")).is_equal("music_elite_act2")
	assert_str(Director.remap_request(CFG, &"combat_room", 3, "elite", "music_act3")).is_equal("music_elite_act3")


func test_ordinary_fight_request_is_left_alone() -> void:
	assert_str(Director.remap_request(CFG, &"combat_room", 1, "fight", "music_act1")).is_equal("music_act1")


func test_request_for_another_cue_is_left_alone() -> void:
	assert_str(Director.remap_request(CFG, &"combat_room", 1, "elite", "music_title")).is_equal("music_title")
	assert_str(Director.remap_request(CFG, &"combat_room", 1, "elite", "music_act2")).is_equal("music_act2")


func test_scene_without_a_kind_table_is_left_alone() -> void:
	assert_str(Director.remap_request(CFG, &"title", 1, "elite", "music_title")).is_equal("music_title")
	var cfg: Dictionary = {"scene_music": {"combat_room": "music_act{act}"}}
	assert_str(Director.remap_request(cfg, &"combat_room", 1, "elite", "music_act1")).is_equal("music_act1")


func test_listed_scene_trims_sfx() -> void:
	var cfg: Dictionary = {"sfx_trim_db": {"_comment": "x", "combat_room": -4.0}}
	assert_float(Director.scene_sfx_trim_db(cfg, &"combat_room")).is_equal(-4.0)


func test_unlisted_scene_leaves_sfx_alone() -> void:
	var cfg: Dictionary = {"sfx_trim_db": {"combat_room": -4.0}}
	assert_float(Director.scene_sfx_trim_db(cfg, &"tavern")).is_equal(0.0)
	assert_float(Director.scene_sfx_trim_db({}, &"combat_room")).is_equal(0.0)
	assert_float(Director.scene_sfx_trim_db({"sfx_trim_db": "bad"}, &"combat_room")).is_equal(0.0)
