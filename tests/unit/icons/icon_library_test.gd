extends GdUnitTestSuite
## IconLibrary: kind aliases, art bible 8.4 file names, item keys, and the
## fallbacks callers rely on when an icon file is missing.


func test_kind_of_keeps_known_kinds() -> void:
	for k: StringName in IconLibrary.KINDS:
		assert_str(String(IconLibrary.kind_of(k))).is_equal(String(k))


func test_kind_of_resolves_screen_aliases() -> void:
	assert_str(String(IconLibrary.kind_of(&"spell_scroll"))).is_equal("spell")
	assert_str(String(IconLibrary.kind_of(&"boss_relic"))).is_equal("relic")
	assert_str(String(IconLibrary.kind_of(&"consumables"))).is_equal("consumable")


func test_kind_of_unknown_kind_is_empty() -> void:
	assert_str(String(IconLibrary.kind_of(&"luck_token"))).is_empty()
	assert_str(String(IconLibrary.kind_of(&"debt"))).is_empty()


func test_file_name_follows_art_bible_naming() -> void:
	assert_str(IconLibrary.file_name(&"relic", "weighted_die", 24)).is_equal("icon_relic-weighted-die_24x24.png")
	assert_str(IconLibrary.file_name(&"relic", "the_loaded_die", 16)).is_equal("icon_relic-the-loaded-die_16x16.png")


func test_path_for_puts_each_kind_in_its_folder() -> void:
	assert_str(IconLibrary.path_for(&"spell_scroll", "frost_nova")).is_equal("res://assets/art/icons/spells/icon_spell-frost-nova_24x24.png")
	assert_str(IconLibrary.path_for(&"weapon", "oak_staff", 24)).is_equal("res://assets/art/icons/weapons/icon_weapon-oak-staff_24x24.png")


func test_path_for_unknown_kind_or_empty_id_is_empty() -> void:
	assert_str(IconLibrary.path_for(&"luck_token", "x")).is_empty()
	assert_str(IconLibrary.path_for(&"relic", "")).is_empty()


func test_parse_key_splits_item_keys() -> void:
	var parts: Array = IconLibrary.parse_key("relic:weighted_die")
	assert_int(parts.size()).is_equal(2)
	assert_str(String(parts[0])).is_equal("relic")
	assert_str(str(parts[1])).is_equal("weighted_die")


func test_parse_key_rejects_plain_glyph_names() -> void:
	assert_array(IconLibrary.parse_key("heart")).is_empty()
	assert_array(IconLibrary.parse_key("relic:")).is_empty()
	assert_array(IconLibrary.parse_key(":die")).is_empty()
	assert_array(IconLibrary.parse_key("whet:stone")).is_empty()


func test_missing_icon_gives_null_so_callers_keep_their_shape() -> void:
	assert_bool(IconLibrary.has_icon(&"relic", "no_such_relic")).is_false()
	assert_object(IconLibrary.texture(&"relic", "no_such_relic")).is_null()


func test_missing_icon_falls_back_to_the_kind_glyph() -> void:
	var tex: Texture2D = IconLibrary.texture_or_fallback(&"perk", "no_such_perk")
	assert_object(tex).is_not_null()
	var glyph: Image = PixelIcon.make_image(IconLibrary.FALLBACK_GLYPHS[&"perk"])
	assert_vector(Vector2(tex.get_size())).is_equal(Vector2(glyph.get_size()))


func test_fallback_for_kind_without_art_is_null() -> void:
	assert_object(IconLibrary.texture_or_fallback(&"luck_token", "token")).is_null()


func test_every_kind_has_a_fallback_glyph() -> void:
	for k: StringName in IconLibrary.KINDS:
		assert_bool(PixelIcon.ICONS.has(IconLibrary.FALLBACK_GLYPHS[k])).override_failure_message("no glyph for %s" % k).is_true()


func test_pixel_icon_takes_item_keys() -> void:
	var img: Image = PixelIcon.make_image(&"relic:no_such_relic")
	assert_object(img).is_not_null()
	assert_object(PixelIcon.make_image(&"heart")).is_not_null()
