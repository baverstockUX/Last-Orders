extends GdUnitTestSuite
## The act boss's teaser on the run map (polish A p3): what the boss is
## called before and after it has been met, when the pinned silhouette
## shows, and where it stands.

const CFG: Dictionary = {"unmet_label": "Something waits below", "unmet_blurb": "It can wait.", "met_blurb": "Still there."}
const VIEW := Vector2(466.0, 338.0)
const BAND: float = 20.0
const HALF: float = 64.0


func test_an_unmet_boss_has_no_name() -> void:
	assert_str(BossTeaser.label("The Cellar Warden", false, CFG)).is_equal("Something waits below")


func test_a_met_boss_goes_by_its_name() -> void:
	assert_str(BossTeaser.label("The Cellar Warden", true, CFG)).is_equal("The Cellar Warden")


func test_a_met_boss_with_no_name_in_data_keeps_the_unmet_label() -> void:
	assert_str(BossTeaser.label("", true, CFG)).is_equal("Something waits below")
	assert_str(BossTeaser.label("  ", true, CFG)).is_equal("Something waits below")


func test_missing_or_blank_config_falls_back_to_the_default_label() -> void:
	assert_str(BossTeaser.label("X", false)).is_equal(BossTeaser.DEFAULT_UNMET_LABEL)
	assert_str(BossTeaser.label("X", false, {"unmet_label": ""})).is_equal(BossTeaser.DEFAULT_UNMET_LABEL)


func test_met_reads_a_win_or_a_death_from_the_profile_flags() -> void:
	assert_bool(BossTeaser.met({}, "cellar_warden")).is_false()
	assert_bool(BossTeaser.met({"bosses_beaten.cellar_warden": 1}, "cellar_warden")).is_true()
	assert_bool(BossTeaser.met({"deaths_by_enemy.cellar_warden": 2}, "cellar_warden")).is_true()
	assert_bool(BossTeaser.met({"bosses_beaten.cellar_warden": 0, "deaths_by_enemy.cellar_warden": 0}, "cellar_warden")).is_false()
	assert_bool(BossTeaser.met({"bosses_beaten.cellar_warden": 1.0}, "cellar_warden")).is_true()
	assert_bool(BossTeaser.met({"bosses_beaten.cellar_warden": true}, "cellar_warden")).is_true()


func test_another_boss_or_a_broken_flag_does_not_count() -> void:
	assert_bool(BossTeaser.met({"bosses_beaten.choirmaster": 3}, "cellar_warden")).is_false()
	assert_bool(BossTeaser.met({"bosses_beaten.cellar_warden": "yes"}, "cellar_warden")).is_false()
	assert_bool(BossTeaser.met({"bosses_beaten.": 1}, "")).is_false()


func test_blurb_follows_met() -> void:
	assert_str(BossTeaser.blurb(false, CFG)).is_equal("It can wait.")
	assert_str(BossTeaser.blurb(true, CFG)).is_equal("Still there.")
	assert_str(BossTeaser.blurb(true)).is_equal("")


func test_the_silhouette_is_pinned_only_while_the_lair_is_below_the_view() -> void:
	assert_bool(BossTeaser.pinned(900.0, VIEW.y, BAND, CFG)).is_true()
	assert_bool(BossTeaser.pinned(VIEW.y - BAND + 1.0, VIEW.y, BAND, CFG)).is_true()
	assert_bool(BossTeaser.pinned(VIEW.y - BAND, VIEW.y, BAND, CFG)).is_false()
	assert_bool(BossTeaser.pinned(120.0, VIEW.y, BAND, CFG)).is_false()


func test_the_teaser_can_be_switched_off() -> void:
	assert_bool(BossTeaser.pinned(900.0, VIEW.y, BAND, {"enabled": false})).is_false()


func test_the_silhouette_stands_under_the_lair_but_clear_of_the_key_hints() -> void:
	# A lair in the middle of the cutaway would sit under the hints: it moves right.
	assert_float(BossTeaser.anchor_x(233.0, VIEW.x, HALF, 296.0)).is_equal(360.0)
	# A lair already on the right keeps its place.
	assert_float(BossTeaser.anchor_x(380.0, VIEW.x, HALF, 296.0)).is_equal(380.0)
	# Never past the right edge.
	assert_float(BossTeaser.anchor_x(900.0, VIEW.x, HALF, 296.0)).is_equal(VIEW.x - HALF - 2.0)
	# A view too narrow for both rules keeps the silhouette inside it.
	assert_float(BossTeaser.anchor_x(100.0, 200.0, HALF, 296.0)).is_equal(200.0 - HALF - 2.0)


func test_ui_json_carries_the_teaser_and_the_brighter_map() -> void:
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/ui.json"))
	var map: Dictionary = doc["ui"]["map"]
	var cfg: Dictionary = map["boss_teaser"]
	assert_str(BossTeaser.label("X", false, cfg)).is_equal("Something waits below")
	for key: String in ["unmet_blurb", "met_blurb"]:
		var line: String = str(cfg[key])
		assert_bool(line.is_empty() or line.contains("—") or line.contains("--")).override_failure_message(key).is_false()
	# One step brighter than the 0.86 the shader shipped with, still dark.
	assert_float(float(map["max_dark"])).is_between(0.7, 0.85)
	assert_float(float(map["lantern_pool_px"])).is_between(118.0, 150.0)


func test_the_map_view_pins_the_teaser_at_the_first_row_and_drops_it_at_the_lair() -> void:
	var graph: MapGraph = MapGenerator.new(RunFixture.db()).generate(20261205, 1)
	var view: MapView = auto_free(MapView.new())
	view.size = VIEW
	add_child(view)
	var reach: Array[MapNode] = []
	for n: MapNode in graph.row_nodes(1):
		reach.append(n)
	var visited: Array[String] = []
	view.setup(graph, visited, "", reach, {"act": 1, "boss_label": "Something waits below",
		"boss_teaser": {"enabled": true, "peek_px": 40, "left_clear_px": 296}, "hint_clear_px": BAND})
	var r: Rect2 = view.boss_teaser_rect()
	assert_float(r.size.x).is_equal(float(MapArt.LAIR_SIZE.x))
	assert_float(r.end.y).is_equal(VIEW.y)
	assert_float(r.position.x).is_greater_equal(296.0)
	assert_float(r.end.x).is_less_equal(VIEW.x)
