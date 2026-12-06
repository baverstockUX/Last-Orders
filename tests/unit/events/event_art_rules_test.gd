extends GdUnitTestSuite
## EventArt: plate paths, the ambience kind per act and Tale, and the flame
## points read from the ui.events.plate_lights table (fixtures, no files).

const LIGHTS: Dictionary = {
	"lit": [[10, 20, 8], [128, 96, 30], [255, 191, 12]],
	"outside": [[-1, 10, 8], [256, 10, 8], [10, 192, 8], [40, 40, 16]],
	"malformed": [[10, 20], "candle", 7, [12, 14, 9]],
	"not_a_list": {"x": 1},
}


func test_path_is_the_bible_name_in_the_events_folder() -> void:
	assert_str(EventArt.path("a1_rat_dice")).is_equal("res://assets/art/events/ui_event-a1-rat-dice_256x192.png")


func test_file_name_hyphenates_the_id_and_carries_the_plate_size() -> void:
	assert_str(EventArt.file_name("song_drowned_hymn")).is_equal("ui_event-song-drowned-hymn_256x192.png")
	assert_str(EventArt.file_name("song_drowned_hymn")).is_equal(EventArt.file_name("song_drowned_hymn").to_lower())


func test_the_two_smiths_mark_plates_have_distinct_descriptive_names() -> void:
	assert_str(EventArt.file_name("smiths_mark")).is_equal("ui_event-tale-smiths-mark-pillar_256x192.png")
	assert_str(EventArt.file_name("a3_smiths_mark")).is_equal("ui_event-a3-smiths-mark-chain_256x192.png")


func test_has_art_is_false_for_an_empty_or_unknown_id() -> void:
	assert_bool(EventArt.has_art("")).is_false()
	assert_bool(EventArt.has_art("no_such_event_here")).is_false()


func test_ambience_follows_the_act() -> void:
	assert_str(String(EventArt.ambience_kind(1, {}))).is_equal("dust")
	assert_str(String(EventArt.ambience_kind(2, {}))).is_equal("drip")
	assert_str(String(EventArt.ambience_kind(3, {}))).is_equal("gilt")


func test_ambience_clamps_an_act_out_of_range() -> void:
	assert_str(String(EventArt.ambience_kind(0, {}))).is_equal("dust")
	assert_str(String(EventArt.ambience_kind(7, {}))).is_equal("gilt")


func test_ember_wedding_events_carry_embers_in_any_act() -> void:
	var ev: Dictionary = {"id": "brides_ring", "tale_only": EventArt.EMBER_TALE}
	for act: int in [1, 2, 3]:
		assert_str(String(EventArt.ambience_kind(act, ev))).is_equal("ember")


func test_other_tales_keep_their_act_ambience() -> void:
	assert_str(String(EventArt.ambience_kind(2, {"tale_only": "drowned_choir"}))).is_equal("drip")


func test_lights_from_reads_every_point_inside_the_plate() -> void:
	var pts: Array[Vector3] = EventArt.lights_from(LIGHTS, "lit")
	assert_int(pts.size()).is_equal(3)
	assert_vector(pts[1]).is_equal(Vector3(128, 96, 30))


func test_lights_from_drops_points_outside_the_plate() -> void:
	var pts: Array[Vector3] = EventArt.lights_from(LIGHTS, "outside")
	assert_int(pts.size()).is_equal(1)
	assert_vector(pts[0]).is_equal(Vector3(40, 40, 16))


func test_lights_from_skips_malformed_entries() -> void:
	var pts: Array[Vector3] = EventArt.lights_from(LIGHTS, "malformed")
	assert_int(pts.size()).is_equal(1)
	assert_vector(pts[0]).is_equal(Vector3(12, 14, 9))


func test_lights_from_is_empty_for_a_missing_or_bad_entry() -> void:
	assert_int(EventArt.lights_from(LIGHTS, "absent").size()).is_equal(0)
	assert_int(EventArt.lights_from(LIGHTS, "not_a_list").size()).is_equal(0)
	assert_int(EventArt.lights_from({}, "lit").size()).is_equal(0)
