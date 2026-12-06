extends GdUnitTestSuite
## Content gate for the icon set (brief: every id in relics, perks,
## consumables, spells and weapons resolves to an icon file). Reads the five
## shipped content files, so it is the icon lane's one test that touches
## res://data; the icon files are checked for size and binary alpha.

const FILES: Dictionary[StringName, String] = {
	&"relic": "res://data/relics.json",
	&"perk": "res://data/perks.json",
	&"consumable": "res://data/consumables.json",
	&"spell": "res://data/spells.json",
	&"weapon": "res://data/weapons.json",
}


func _ids(kind: StringName) -> PackedStringArray:
	var out := PackedStringArray()
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILES[kind]))
	if not (parsed is Dictionary):
		return out
	var list: Variant = (parsed as Dictionary).get(String(kind) + "s", [])
	if list is Array:
		for e: Variant in list:
			if e is Dictionary and (e as Dictionary).has("id"):
				out.append(str((e as Dictionary)["id"]))
	return out


func _assert_icon(kind: StringName, id: String, size: int) -> void:
	var path: String = IconLibrary.path_for(kind, id, size)
	assert_bool(IconLibrary.has_icon(kind, id, size)).override_failure_message("missing icon %s" % path).is_true()
	var tex: Texture2D = IconLibrary.texture(kind, id, size)
	if tex == null:
		return
	assert_vector(Vector2(tex.get_size())).override_failure_message("%s is not %dx%d" % [path, size, size]).is_equal(Vector2(size, size))


func test_every_content_file_lists_items() -> void:
	for kind: StringName in FILES:
		assert_int(_ids(kind).size()).override_failure_message("no ids read from %s" % FILES[kind]).is_greater(0)


func test_every_item_has_a_24px_icon() -> void:
	for kind: StringName in FILES:
		for id: String in _ids(kind):
			_assert_icon(kind, id, IconLibrary.SIZE_CARD)


func test_every_relic_has_a_16px_hud_icon() -> void:
	for id: String in _ids(&"relic"):
		_assert_icon(&"relic", id, IconLibrary.SIZE_HUD)


func test_icons_have_binary_alpha() -> void:
	for kind: StringName in FILES:
		for id: String in _ids(kind):
			var tex: Texture2D = IconLibrary.texture(kind, id)
			if tex == null:
				continue
			var img: Image = tex.get_image()
			var soft: int = 0
			for y: int in img.get_height():
				for x: int in img.get_width():
					var a: float = img.get_pixel(x, y).a
					if a > 0.01 and a < 0.99:
						soft += 1
			assert_int(soft).override_failure_message("%s has %d half-transparent pixels" % [id, soft]).is_equal(0)


func test_relic_slot_grows_to_hold_its_art() -> void:
	var with_art: RelicIcon = auto_free(RelicIcon.new())
	with_art.setup("weighted_die", {"name": "Weighted Die", "rarity": "uncommon"}, false)
	assert_vector(with_art.custom_minimum_size).is_equal(Vector2(RelicIcon.SLOT_ART, RelicIcon.SLOT_ART))
	var plain: RelicIcon = auto_free(RelicIcon.new())
	plain.setup("no_such_relic", {"name": "Nothing"}, false)
	assert_vector(plain.custom_minimum_size).is_equal(Vector2(RelicIcon.SLOT_PLAIN, RelicIcon.SLOT_PLAIN))


func test_every_merchant_entry_kind_has_an_icon() -> void:
	# Debts carry a relic id; luck tokens and whets carry none and borrow a stand-in.
	var entries: Array = [
		[MerchantStock.KIND_RELIC, "weighted_die"],
		[MerchantStock.KIND_SCROLL, "firebolt"],
		[MerchantStock.KIND_CONSUMABLE, "firepot"],
		[MerchantStock.KIND_WEAPON, "spear"],
		[MerchantStock.KIND_LUCK, ""],
		[MerchantStock.KIND_WHET, ""],
		[MerchantStock.KIND_DEBT, "receipt_in_full"],
	]
	for e: Array in entries:
		var tex: Texture2D = IconLibrary.entry_texture(StringName(e[0]), String(e[1]))
		assert_object(tex).override_failure_message("no icon for merchant kind %s" % e[0]).is_not_null()


func test_every_treasure_offer_kind_has_an_icon() -> void:
	for e: Array in [[&"relic", "gnawed_crown"], [&"scroll", "ward"], [&"weapon", "oak_staff"]]:
		assert_object(IconLibrary.entry_texture(e[0], String(e[1]))).override_failure_message("no icon for offer %s" % e[0]).is_not_null()


func test_stand_ins_point_at_real_icons() -> void:
	for k: StringName in IconLibrary.STAND_INS:
		var pair: Array = IconLibrary.STAND_INS[k]
		assert_bool(IconLibrary.has_icon(StringName(pair[0]), String(pair[1]))).override_failure_message("stand-in for %s is missing" % k).is_true()


func test_unknown_entry_kind_gives_null() -> void:
	assert_object(IconLibrary.entry_texture(&"mystery", "box")).is_null()


func test_icons_are_held_so_draw_calls_never_lose_them() -> void:
	# A texture loaded inside _draw and dropped is freed under its draw command
	# (a white square in game); the library holds each icon after the first load.
	var first: Texture2D = IconLibrary.texture(&"perk", "deflection")
	var again: Texture2D = IconLibrary.texture(&"perk", "deflection")
	assert_object(first).is_not_null()
	assert_object(again).is_same(first)
