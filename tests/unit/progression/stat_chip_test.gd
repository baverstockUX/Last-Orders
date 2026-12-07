extends GdUnitTestSuite
## The stat chip (hud-and-menus.md rule 16): a neutral item shows no chip,
## one stat shows its name (or the gain in words), two stats show both, and
## the compact chip's width is known before it is in the tree.


func _chip(stats: Array[StringName], text: String = "", compact: bool = false) -> StatChip:
	var chip: StatChip = auto_free(StatChip.new())
	chip.setup(stats, text, compact)
	return chip


func test_a_neutral_item_hides_the_chip() -> void:
	var none: Array[StringName] = []
	var chip: StatChip = _chip(none)
	assert_bool(chip.visible).is_false()
	assert_str(chip.text_shown()).is_empty()


func test_one_stat_shows_its_name() -> void:
	var might: Array[StringName] = [&"might"]
	var chip: StatChip = _chip(might)
	assert_bool(chip.visible).is_true()
	assert_str(chip.text_shown()).is_equal("Might")


func test_the_gain_in_words_replaces_the_name() -> void:
	var might: Array[StringName] = [&"might"]
	assert_str(_chip(might, "+1 Might").text_shown()).is_equal("+1 Might")


func test_two_stats_show_both_names_in_order() -> void:
	var two: Array[StringName] = [&"finesse", &"might"]
	var chip: StatChip = _chip(two, "+1 Finesse")
	# The gain text only stands in for a lone stat.
	assert_str(chip.text_shown()).is_equal("Finesse and Might")


func test_compact_chip_still_names_its_stats_for_accessibility() -> void:
	var two: Array[StringName] = [&"might", &"finesse"]
	var chip: StatChip = _chip(two, "", true)
	assert_bool(chip.compact).is_true()
	assert_str(chip.text_shown()).is_equal("Might and Finesse")


func test_setup_again_replaces_the_stats() -> void:
	var wits: Array[StringName] = [&"wits"]
	var charm: Array[StringName] = [&"charm"]
	var chip: StatChip = _chip(wits)
	chip.setup(charm)
	assert_array(chip.stats).contains_exactly([&"charm"])
	assert_str(chip.text_shown()).is_equal("Charm")


func test_compact_width_matches_the_drawn_layout() -> void:
	# The exact pixel widths are the point: the merchant tile lays its note
	# out beside the chip before the chip is in the tree.
	assert_int(StatChip.compact_width(0)).is_equal(0)
	assert_int(StatChip.compact_width(1)).is_equal(1 + StatChip.BAND_W + StatChip.GAP + StatIcons.SIZE + StatChip.GAP)
	assert_int(StatChip.compact_width(2)).is_equal(
		1 + 2 * (StatChip.BAND_W + StatChip.GAP + StatIcons.SIZE) + StatChip.SEGMENT_GAP + StatChip.GAP)


func test_dimmed_chip_fades_with_its_card() -> void:
	var might: Array[StringName] = [&"might"]
	var chip: StatChip = _chip(might)
	chip.dimmed = true
	assert_float(chip.modulate.a).is_less(1.0)
	chip.dimmed = false
	assert_float(chip.modulate.a).is_equal(1.0)


func test_stat_names_are_capitalised() -> void:
	assert_str(StatChip.stat_name(&"finesse")).is_equal("Finesse")
	assert_str(StatChip.stat_name(&"wits")).is_equal("Wits")


func test_slim_chip_keeps_its_stats_and_counts_as_compact() -> void:
	var two: Array[StringName] = [&"might", &"finesse"]
	var chip: StatChip = auto_free(StatChip.new())
	chip.setup(two, "", true, true)
	assert_bool(chip.slim).is_true()
	assert_bool(chip.compact).is_true()
	assert_str(chip.text_shown()).is_equal("Might and Finesse")


func test_slim_width_is_the_bands_and_their_seam() -> void:
	# Exact widths: the merchant tile gives the note what the chip leaves.
	assert_int(StatChip.slim_width(0)).is_equal(0)
	assert_int(StatChip.slim_width(1)).is_equal(1 + StatChip.BAND_W + 1)
	assert_int(StatChip.slim_width(2)).is_equal(1 + StatChip.BAND_W * 2 + 1 + 1)
	assert_int(StatChip.slim_width(2)).is_less(StatChip.compact_width(1))
