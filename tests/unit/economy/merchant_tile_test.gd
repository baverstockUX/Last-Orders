extends GdUnitTestSuite
## Merchant tiles (polish round 3): relics wear their rarity frame, wares
## with no rarity wear the neutral oak card.

const Merchant = preload("res://src/run/economy/merchant_screen.gd")


func test_relic_tiles_keep_their_rarity() -> void:
	for r: String in ["common", "uncommon", "rare", "boss"]:
		assert_str(Merchant.tile_rarity("relic", r)).is_equal(r)


func test_non_relic_wares_take_the_oak_card() -> void:
	for kind: String in ["consumable", "scroll", "luck", "service", "weapon"]:
		assert_str(Merchant.tile_rarity(kind, "")).is_equal(OakCard.RARITY)


func test_relic_without_a_rarity_falls_back_to_common() -> void:
	assert_str(Merchant.tile_rarity("relic", "")).is_equal("common")
