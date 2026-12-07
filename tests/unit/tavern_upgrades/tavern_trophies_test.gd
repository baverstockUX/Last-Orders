extends GdUnitTestSuite
## TavernTrophies (design/gdd/tavern-upgrades.md, Trophies): earned from
## Ledger kills, one ceremony each, Veteran dress after a Veteran form.


func test_bosses_follow_the_order_and_skip_unknown_mounts() -> void:
	var t := UpgradesFixture.trophies({}, {})
	assert_array(t.bosses()).is_equal(["warden", "king"])
	assert_array(t.earned()).is_empty()
	assert_array(t.unseen()).is_empty()


func test_a_kill_earns_a_trophy_that_waits_for_its_ceremony() -> void:
	var store: Dictionary = {}
	var t := UpgradesFixture.trophies(store, {"king": 1})
	assert_array(t.earned()).is_equal(["king"])
	assert_array(t.unseen()).is_equal(["king"])
	assert_array(t.hung()).is_empty()
	assert_str(t.line("king")).is_equal("Mara: \"Tin.\"")
	t.mark_seen("king")
	assert_array(t.unseen()).is_empty()
	assert_array(t.hung()).is_equal(["king"])
	assert_bool(t.hung_veteran("king")).is_false()
	assert_array(store["trophies_seen"]).is_equal(["king"])


func test_veteran_dress_after_the_plain_trophy() -> void:
	var store: Dictionary = {"trophies_seen": ["warden"]}
	var t := UpgradesFixture.trophies(store, {"warden": 2, "rat_warden": 1})
	assert_bool(t.is_veteran("warden")).is_true()
	assert_array(t.unseen()).is_equal(["warden+veteran"])
	# The plain trophy stays up while its gilding waits.
	assert_array(t.hung()).is_equal(["warden"])
	assert_bool(t.hung_veteran("warden")).is_false()
	assert_str(t.line("warden+veteran")).is_equal("Mara: \"Gilt.\"")
	t.mark_seen("warden+veteran")
	assert_bool(t.hung_veteran("warden")).is_true()
	assert_str(t.file("warden", true)).is_equal("wv.png")


func test_first_felled_as_a_veteran_is_one_ceremony() -> void:
	var store: Dictionary = {}
	var t := UpgradesFixture.trophies(store, {"iron_warden": 1})
	assert_bool(t.is_earned("warden")).is_true()
	assert_array(t.unseen()).is_equal(["warden+veteran"])
	# Its own line, not the "gilded" one, since nothing hung before.
	assert_str(t.line("warden+veteran")).is_equal("Mara: \"Keys.\"")
	t.mark_seen("warden+veteran")
	assert_array(t.unseen()).is_empty()
	assert_array(store["trophies_seen"]).contains(["warden", "warden+veteran"])


func test_mounts_and_marks() -> void:
	var t := UpgradesFixture.trophies({}, {"warden": 1})
	assert_vector(t.at("warden")).is_equal(Vector2(325, 30))
	assert_str(t.trophy_name("king")).is_equal("Crown")
	assert_str(t.boss_of("king+veteran")).is_equal("king")
	assert_bool(t.is_veteran_mark("king+veteran")).is_true()
	t.mark_all_seen()
	assert_array(t.hung()).is_equal(["warden"])


func test_debug_kills_reach_the_ledger() -> void:
	var p := ProfileData.new()
	var log := LedgerLog.of(p)
	var t := UpgradesFixture.trophies({}, {})
	UpgradesDebug.fake_kills(log, t, {"warden": ["iron_warden"]}, "warden+veteran,king")
	assert_int(log.foe_felled("warden")).is_equal(1)
	assert_int(log.foe_felled("iron_warden")).is_equal(1)
	assert_int(log.foe_felled("king")).is_equal(1)


func test_an_old_save_gets_at_most_the_capped_ceremonies() -> void:
	var cfg: Dictionary = UpgradesFixture.config()
	cfg["ui"]["trophy_ceremony_max"] = 1
	var store: Dictionary = {}
	var t := TavernTrophies.new(cfg["trophies"], store, {}, func(_f: String) -> int: return 1)
	var stage := UpgradesStage.build(TavernUpgrades.new(cfg, store), t, null, 1280.0)
	var marks: Array[String] = stage.hide_unseen()
	assert_array(marks).is_equal(["warden"])
	assert_array(t.hung()).is_equal(["king"])
	stage.free()
