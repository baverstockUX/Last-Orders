extends GdUnitTestSuite
## The Ledger's words against the game data (design/gdd/ledger.md,
## Acceptance Criteria): every enemy and every Veteran boss form has its
## line, and the book's layout numbers are sane. Reads the shipped data (VeteranTestData.db).

func _cat() -> LedgerCatalogue:
	return LedgerCatalogue.from_db(VeteranTestData.db(), LedgerLog.new())


func test_every_enemy_and_veteran_form_has_a_ledger_line() -> void:
	assert_array(_cat().foes_without_line()).is_empty()


func test_no_ledger_line_is_written_for_an_id_the_game_lacks() -> void:
	var known: Array = _cat().foe_ids()
	var lines: Dictionary = VeteranTestData.db().balance("ledger")["text"]["foes"]
	for id: String in lines:
		assert_bool(known.has(id)).override_failure_message("ledger.text.foes has a line for unknown id '%s'" % id).is_true()


func test_ledger_words_hold_no_em_dashes_or_double_dashes() -> void:
	var text: String = JSON.stringify(VeteranTestData.db().balance("ledger")["text"])
	assert_bool(text.contains("—")).is_false()
	assert_bool(text.contains("--")).is_false()


func test_the_book_lists_every_section_with_a_tab_and_heading() -> void:
	var cat: LedgerCatalogue = _cat()
	for section: String in LedgerCatalogue.SECTIONS:
		assert_str(cat.text("sections.%s.tab" % section)).is_not_empty()
		assert_str(cat.text("sections.%s.heading" % section)).is_not_empty()


func test_the_layout_numbers_are_positive() -> void:
	var cat: LedgerCatalogue = _cat()
	assert_int(VeteranTestData.db().balance_int("ledger", "nights_kept", 0)).is_greater(0)
	for path: String in ["turn_s", "foes.columns", "foes.rows", "relics.columns", "relics.rows", "tales.rows", "nights.rows", "stats.rows"]:
		assert_float(cat.book_num(path, 0.0)).is_greater(0.0)


func test_the_real_catalogue_lists_foes_relics_and_tales() -> void:
	var cat: LedgerCatalogue = _cat()
	assert_int(cat.foes().size()).is_equal(cat.foe_ids().size())
	assert_int(cat.relics().size()).is_equal(VeteranTestData.db().entries(&"relics").size())
	assert_int(cat.tales().size()).is_equal(VeteranTestData.db().entries(&"tales").size())
	assert_int(cat.stat_rows("left").size()).is_less_equal(int(cat.book_num("stats.rows", 0.0)))
	assert_int(cat.stat_rows("right").size()).is_less_equal(int(cat.book_num("stats.rows", 0.0)))
