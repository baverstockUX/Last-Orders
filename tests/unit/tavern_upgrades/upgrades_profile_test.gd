extends GdUnitTestSuite
## The tavern_upgrades block on the profile (design/gdd/tavern-upgrades.md,
## Edge Cases): saved, old saves load empty, kept by a new story, cleared
## only by wiping everything.


func test_round_trip_keeps_the_block() -> void:
	var p := ProfileData.new()
	p.tavern_upgrades = {"v": 1, "bought": ["sconces"], "trophies_seen": ["rat_king"]}
	var q := ProfileData.new()
	q.from_dict(p.to_dict())
	assert_dict(q.tavern_upgrades).is_equal(p.tavern_upgrades)


func test_an_old_save_loads_as_nothing_bought() -> void:
	var p := ProfileData.new()
	var d: Dictionary = p.to_dict()
	d.erase("tavern_upgrades")
	p.from_dict(d)
	assert_dict(p.tavern_upgrades).is_empty()
	var cfg: Dictionary = UpgradesFixture.config()
	assert_int(TavernUpgrades.new(cfg, p.tavern_upgrades).bought_count()).is_equal(0)


func test_new_story_keeps_it_and_wipe_clears_it() -> void:
	var p := ProfileData.new()
	p.tavern_upgrades = {"bought": ["rug"]}
	p.reset()
	assert_array(p.tavern_upgrades["bought"]).is_equal(["rug"])
	p.wipe_all()
	assert_dict(p.tavern_upgrades).is_empty()
