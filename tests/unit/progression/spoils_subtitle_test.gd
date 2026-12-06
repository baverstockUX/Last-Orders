extends GdUnitTestSuite
## The Spoils subtitle names what is really on offer (a common relic is not
## a "boss relic") and offers gold only when skipping pays.


func test_all_boss_relics_say_boss_relic() -> void:
	var tiers: Array[String] = ["boss", "boss"]
	assert_str(LevelUpPanel.spoils_subtitle(tiers, 40)).is_equal("Take one boss relic for the road, or skip it for gold")


func test_mixed_tiers_say_relic() -> void:
	var tiers: Array[String] = ["common", "boss"]
	assert_str(LevelUpPanel.spoils_subtitle(tiers, 40)).is_equal("Take one relic for the road, or skip it for gold")


func test_skip_worth_nothing_offers_no_gold() -> void:
	var tiers: Array[String] = ["boss"]
	assert_str(LevelUpPanel.spoils_subtitle(tiers, 0)).not_contains("gold")
