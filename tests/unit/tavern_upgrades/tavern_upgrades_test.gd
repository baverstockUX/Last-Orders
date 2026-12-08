extends GdUnitTestSuite
## TavernUpgrades (design/gdd/tavern-upgrades.md, Detailed Rules and
## Acceptance Criteria 1 to 6): states, tiers, the "requires" gate, paying,
## old saves, and the pieces the room draws.


func _profile(embers: int) -> ProfileData:
	var p := ProfileData.new()
	p.ember_cap = 99999
	p.embers = embers
	return p


func test_catalogue_skips_junk_and_duplicate_ids() -> void:
	var l := UpgradesFixture.list()
	assert_array(l.ordered()).is_equal(["window", "rug", "beam", "bunting"])
	assert_int(l.total()).is_equal(4)
	assert_int(l.price("window")).is_equal(30)
	assert_int(l.total_cost()).is_equal(265)
	assert_int(l.price("nope")).is_equal(0)


func test_states_follow_purse_tier_and_requirement() -> void:
	var l := UpgradesFixture.list()
	assert_int(l.state("window", 30)).is_equal(TavernUpgrades.State.AVAILABLE)
	assert_int(l.state("window", 29)).is_equal(TavernUpgrades.State.SHORT)
	assert_int(l.state("beam", 999)).is_equal(TavernUpgrades.State.TIER_LOCKED)
	assert_int(l.jobs_until_open("beam")).is_equal(2)
	l.grant("window")
	l.grant("rug")
	assert_int(l.state("beam", 999)).is_equal(TavernUpgrades.State.AVAILABLE)
	assert_int(l.state("bunting", 999)).is_equal(TavernUpgrades.State.REQ_LOCKED)
	assert_int(l.state("window", 0)).is_equal(TavernUpgrades.State.DONE)


func test_requirement_reads_the_flag() -> void:
	var store: Dictionary = {"bought": ["window", "rug"]}
	assert_bool(UpgradesFixture.list(store, {"hands_won": 0}).requirement_met("bunting")).is_false()
	assert_bool(UpgradesFixture.list(store, {"hands_won": 1}).requirement_met("bunting")).is_true()
	assert_int(UpgradesFixture.list(store, {"hands_won": 1}).state("bunting", 100)).is_equal(TavernUpgrades.State.AVAILABLE)
	# Without a flag reader every condition fails closed.
	assert_bool(TavernUpgrades.new(UpgradesFixture.config(), store).requirement_met("bunting")).is_false()


func test_buy_spends_once_and_refuses_what_it_cannot() -> void:
	var store: Dictionary = {}
	var l := UpgradesFixture.list(store)
	var p := _profile(80)
	assert_bool(l.buy("window", p)).is_true()
	assert_int(p.embers).is_equal(50)
	assert_bool(l.is_bought("window")).is_true()
	assert_array(store["bought"]).is_equal(["window"])
	assert_bool(l.buy("window", p)).is_false()
	assert_bool(l.buy("rug", p)).is_false()
	assert_int(p.embers).is_equal(50)
	assert_bool(l.buy("beam", _profile(999))).is_false()
	assert_bool(l.buy("nope", p)).is_false()
	assert_int(l.spent()).is_equal(30)


func test_next_affordable_is_the_cheapest_open_job() -> void:
	var l := UpgradesFixture.list()
	assert_str(l.next_affordable(100)).is_equal("window")
	assert_str(l.next_affordable(10)).is_equal("")
	l.grant("window")
	assert_str(l.next_affordable(100)).is_equal("rug")


func test_old_and_broken_saves_load_as_nothing_bought() -> void:
	var l := UpgradesFixture.list({})
	assert_int(l.bought_count()).is_equal(0)
	var junk: Dictionary = {"bought": ["window", 7, "window", null], "trophies_seen": "x"}
	var fixed := UpgradesFixture.list(junk)
	assert_array(junk["bought"]).is_equal(["window"])
	assert_array(junk["trophies_seen"]).is_empty()
	assert_int(junk["v"]).is_equal(TavernUpgrades.VERSION)
	assert_int(fixed.bought_count()).is_equal(1)
	# An id no longer in the data is kept but not counted.
	assert_int(UpgradesFixture.list({"bought": ["gone"]}).bought_count()).is_equal(0)


func test_pieces_swap_from_before_to_after() -> void:
	var l := UpgradesFixture.list()
	var back: Array[Dictionary] = l.pieces("back")
	assert_int(back.size()).is_equal(2)
	assert_str(str(back[0]["sprite"])).is_equal("cracked")
	assert_str(str(back[0]["upgrade"])).is_equal("window")
	assert_int(l.pieces("mid").size()).is_equal(1)
	assert_int(l.pieces("front").size()).is_equal(0)
	l.grant("window")
	l.grant("rug")
	l.grant("beam")
	assert_str(str(l.pieces("back")[0]["sprite"])).is_equal("mended")
	assert_int(l.pieces("front").size()).is_equal(1)
	# An unknown layer falls back to the back wall; the bucket goes with the drip.
	assert_str(str(l.pieces_of("beam", true)[0]["layer"])).is_equal("back")
	assert_int(l.pieces("mid").size()).is_equal(0)


func test_text_and_state_lines() -> void:
	var l := UpgradesFixture.list()
	assert_str(l.state_text("rug", 40)).is_equal("20 Embers short")
	assert_str(l.state_text("beam", 999)).is_equal("2 more jobs first")
	l.grant("window")
	l.grant("rug")
	assert_str(l.state_text("bunting", 999)).is_equal("Win a Hand.")
	assert_str(l.text("missing", "fallback")).is_equal("fallback")
	assert_float(l.ui_num("pop_s", 1.0)).is_equal(0.2)
	assert_str(l.ui_str("sfx_tap", "")).is_equal("tap")
	assert_vector(l.focus("window")).is_equal(Vector2(60, 100))
	assert_str(l.sprite_file("rug")).is_equal("c.png")


func test_camera_and_screen_maths() -> void:
	assert_float(UpgradesStage.camera_for(Vector2(100, 0), 1280.0)).is_equal(320.0)
	assert_float(UpgradesStage.camera_for(Vector2(700, 0), 1280.0)).is_equal(700.0)
	assert_float(UpgradesStage.camera_for(Vector2(1250, 0), 1280.0)).is_equal(960.0)
	assert_vector(UpgradesStage.screen_of(Vector2(438, 100), 438.0)).is_equal(Vector2(320, 100))


func test_debug_fakes_grant_by_spec() -> void:
	var l := UpgradesFixture.list()
	UpgradesDebug.apply_fake(l, "half")
	assert_int(l.bought_count()).is_equal(2)
	var m := UpgradesFixture.list()
	UpgradesDebug.apply_fake(m, "rug, beam")
	assert_array(m.store()["bought"]).is_equal(["rug", "beam"])
	var n := UpgradesFixture.list()
	UpgradesDebug.apply_fake(n, "all")
	assert_int(n.bought_count()).is_equal(4)
