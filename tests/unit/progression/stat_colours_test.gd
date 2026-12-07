extends GdUnitTestSuite
## Stat colours (UiPalette.STAT_COLOURS, hud-and-menus.md rule 16): one
## master palette colour per stat, readable on the chip, never a reserved
## meaning, and an unknown stat falls back to the neutral Bone.


func test_every_stat_has_its_own_colour() -> void:
	var seen: Dictionary = {}
	for stat: StringName in StatTags.STATS:
		assert_bool(UiPalette.STAT_COLOURS.has(stat)).is_true()
		var c: Color = UiPalette.stat(stat)
		assert_bool(seen.has(c.to_html())).override_failure_message("%s repeats a colour" % stat).is_false()
		seen[c.to_html()] = true
	assert_int(UiPalette.STAT_COLOURS.size()).is_equal(StatTags.STATS.size())


func test_finesse_keeps_frost_and_the_others_are_the_art_bible_picks() -> void:
	assert_object(UiPalette.stat(&"finesse")).is_equal(UiPalette.FROST)
	assert_object(UiPalette.stat(&"might")).is_equal(UiPalette.FLAME)
	assert_object(UiPalette.stat(&"wits")).is_equal(UiPalette.ARCANE_LIGHT)
	assert_object(UiPalette.stat(&"charm")).is_equal(UiPalette.HONEY)


func test_unknown_stat_is_neutral_bone() -> void:
	assert_object(UiPalette.stat(&"luck")).is_equal(UiPalette.BONE)
	assert_object(UiPalette.stat(&"")).is_equal(UiPalette.BONE)


func test_stat_colours_pass_aa_body_text_on_their_ground() -> void:
	for stat: StringName in StatTags.STATS:
		var ratio: float = UiPalette.contrast_ratio(UiPalette.stat(stat), UiPalette.STAT_GROUND)
		assert_float(ratio).override_failure_message("%s on Soot %.2f" % [stat, ratio]).is_greater_equal(UiPalette.AA_BODY)


func test_no_stat_takes_a_reserved_colour() -> void:
	var reserved: Array[Color] = [UiPalette.GOLD, UiPalette.SPARK, UiPalette.CANDLE, UiPalette.EMBER_RED, UiPalette.LICHEN]
	for key: StringName in [&"crit", &"crit_hi", &"failure", &"success", &"hostile", &"damage_taken"]:
		reserved.append(UiPalette.semantic(key))
	for stat: StringName in StatTags.STATS:
		for c: Color in reserved:
			assert_bool(UiPalette.stat(stat).is_equal_approx(c)).override_failure_message("%s uses a reserved colour" % stat).is_false()


func test_stat_colours_are_master_palette_colours() -> void:
	var master: Array[Color] = []
	for ramp: PackedColorArray in UiPalette.ramps:
		for c: Color in ramp:
			master.append(c)
	for stat: StringName in StatTags.STATS:
		assert_bool(master.has(UiPalette.stat(stat))).is_true()
