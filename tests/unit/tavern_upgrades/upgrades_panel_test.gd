extends GdUnitTestSuite
## UpgradesPanel (design/gdd/tavern-upgrades.md, UI and Acceptance
## Criteria 3 and 4): one line per job under its tier, paying closes the
## panel with [signal UpgradesPanel.bought], a short purse is refused.


func _panel(embers: int, store: Dictionary = {}) -> UpgradesPanel:
	var p := ProfileData.new()
	p.ember_cap = 99999
	p.embers = embers
	var panel := UpgradesPanel.new(UpgradesFixture.list(store), UpgradesFixture.trophies(store, {"king": 1}), p)
	panel.reduced_motion = true
	add_child(panel)
	return panel


func test_one_row_per_job_and_focus_on_what_can_be_bought() -> void:
	var panel: UpgradesPanel = auto_free(_panel(40))
	for id: String in ["window", "rug", "beam", "bunting"]:
		assert_object(panel.row(id)).is_not_null()
	assert_int(panel.row("window").state).is_equal(TavernUpgrades.State.AVAILABLE)
	assert_int(panel.row("rug").state).is_equal(TavernUpgrades.State.SHORT)
	assert_int(panel.row("beam").state).is_equal(TavernUpgrades.State.TIER_LOCKED)
	assert_object(panel._first_focus()).is_same(panel.row("window"))


func test_paying_emits_bought_and_closes() -> void:
	var store: Dictionary = {}
	var panel: UpgradesPanel = _panel(40, store)
	var got: Array[String] = []
	panel.bought.connect(func(id: String) -> void: got.append(id))
	assert_bool(panel.buy("window")).is_true()
	assert_array(got).is_equal(["window"])
	assert_array(store["bought"]).is_equal(["window"])
	assert_int(panel.profile.embers).is_equal(10)
	assert_bool(panel.is_queued_for_deletion()).is_true()


func test_a_short_purse_is_refused_and_stays_open() -> void:
	var panel: UpgradesPanel = auto_free(_panel(10))
	var got: Array[String] = []
	panel.bought.connect(func(id: String) -> void: got.append(id))
	assert_bool(panel.buy("window")).is_false()
	assert_array(got).is_empty()
	assert_int(panel.profile.embers).is_equal(10)
	assert_bool(panel.is_queued_for_deletion()).is_false()


func test_note_follows_progress() -> void:
	var l := UpgradesFixture.list()
	var cfg_text: Dictionary = UpgradesFixture.config()["text"]
	assert_str(UpgradesPanel.upgrades_note(l)).is_equal(str(cfg_text.get("note_start", "")))
