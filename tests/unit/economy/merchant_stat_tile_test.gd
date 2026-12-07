extends GdUnitTestSuite
## Merchant stock tiles carry the stat mark of what they sell
## (hud-and-menus.md rule 16): wares take their own data's stat, whetting
## takes the carried weapon's, a Luck token is neutral.

const Merchant = preload("res://src/run/economy/merchant_screen.gd")

var _db: GameDb


func _shipped() -> GameDb:
	if _db == null:
		_db = GameDb.new()
		_db.load_from_dir()
	return _db


func _item(kind: String, id: String = "") -> Dictionary:
	return {"kind": kind, "id": id, "price": 1}


func test_wares_take_the_stat_of_their_entry() -> void:
	var db: GameDb = _shipped()
	var tags: StatTags = StatTags.of(db)
	var cases: Array = [
		[MerchantStock.KIND_RELIC, &"relics", "cellar_lantern"],
		[MerchantStock.KIND_SCROLL, &"spells", "frost_nova"],
		[MerchantStock.KIND_CONSUMABLE, &"consumables", "mana_tonic"],
		[MerchantStock.KIND_WEAPON, &"weapons", "spear"],
	]
	for c: Array in cases:
		var got: Array[StringName] = Merchant.tile_stats(db, null, _item(c[0], c[2]))
		assert_array(got).contains_exactly(tags.for_id(db, c[1], c[2]))


func test_a_wits_scroll_is_marked_wits() -> void:
	var got: Array[StringName] = Merchant.tile_stats(_shipped(), null, _item(MerchantStock.KIND_SCROLL, "frost_nova"))
	assert_array(got).contains_exactly([&"wits"])


func test_whetting_takes_the_carried_weapon() -> void:
	var db: GameDb = _shipped()
	var run := RunData.new()
	run.weapon_id = "shortsword"
	var got: Array[StringName] = Merchant.tile_stats(db, run, _item(MerchantStock.KIND_WHET))
	assert_array(got).contains_exactly(StatTags.of(db).for_id(db, &"weapons", "shortsword"))
	assert_array(got).is_not_empty()


func test_whetting_with_no_run_is_neutral() -> void:
	assert_array(Merchant.tile_stats(_shipped(), null, _item(MerchantStock.KIND_WHET))).is_empty()


func test_a_luck_token_is_neutral() -> void:
	assert_array(Merchant.tile_stats(_shipped(), null, _item(MerchantStock.KIND_LUCK))).is_empty()


func test_an_unknown_ware_is_neutral() -> void:
	assert_array(Merchant.tile_stats(_shipped(), null, _item("mystery", "nothing"))).is_empty()
