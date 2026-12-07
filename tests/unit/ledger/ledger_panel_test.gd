extends GdUnitTestSuite
## LedgerPanel (design/gdd/ledger.md, The Book): sections, page turns and the
## pick, driven the way keys, tabs and corners drive them. Built over the
## shipped data with a fake history, under Reduce motion so nothing waits on
## a turning leaf.

func _panel(fake: bool = true, settings: Dictionary = {"reduce_motion": true}) -> LedgerPanel:
	var db: GameDb = VeteranTestData.db()
	var log := LedgerLog.new({}, 20)
	var cat: LedgerCatalogue = LedgerCatalogue.from_db(db, log)
	if fake:
		LedgerFake.fill(log, cat)
	var panel: LedgerPanel = auto_free(LedgerPanel.new(db, cat, settings))
	add_child(panel)
	return panel


func _press(action: StringName) -> InputEventAction:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	return e


func test_the_book_opens_on_foes_with_the_first_entry_picked() -> void:
	var panel: LedgerPanel = _panel()
	assert_str(panel.section).is_equal("foes")
	assert_int(panel.page).is_equal(0)
	assert_int(panel.selected("foes")).is_equal(0)
	assert_int(panel.spread_count("foes")).is_equal(2)


func test_every_section_opens_and_lists_something_with_a_fake_history() -> void:
	var panel: LedgerPanel = _panel()
	for section: String in LedgerCatalogue.SECTIONS:
		if section != panel.section:
			assert_bool(panel.open_section(section)).is_true()
		assert_str(panel.section).is_equal(section)
		assert_int(panel.list_of(section).size()).is_greater(0)
	assert_bool(panel.open_section("stats")).is_false()
	assert_bool(panel.open_section("no_such_section")).is_false()


func test_every_section_opens_on_an_empty_book() -> void:
	var panel: LedgerPanel = _panel(false)
	for section: String in LedgerCatalogue.SECTIONS:
		panel.open_section(section)
		assert_int(panel.spread_count(section)).is_greater_equal(1)
	assert_int(panel.list_of("nights").size()).is_equal(0)


func test_step_section_stops_at_both_ends() -> void:
	var panel: LedgerPanel = _panel()
	assert_bool(panel.step_section(-1)).is_false()
	for i: int in LedgerCatalogue.SECTIONS.size() - 1:
		assert_bool(panel.step_section(1)).is_true()
	assert_str(panel.section).is_equal("stats")
	assert_bool(panel.step_section(1)).is_false()


func test_turn_moves_the_spread_and_carries_the_pick() -> void:
	var panel: LedgerPanel = _panel()
	panel.select(7)
	assert_bool(panel.turn(1)).is_true()
	assert_int(panel.page).is_equal(1)
	assert_int(panel.selected("foes")).is_equal(panel.left_capacity("foes") + 7)
	assert_bool(panel.turn(1)).is_false()
	assert_bool(panel.turn(-1)).is_true()
	assert_int(panel.selected("foes")).is_equal(7)
	assert_bool(panel.turn(-1)).is_false()


func test_select_on_another_page_turns_to_it() -> void:
	var panel: LedgerPanel = _panel()
	var last: int = panel.list_of("foes").size() - 1
	panel.select(last)
	assert_int(panel.page).is_equal(1)
	assert_int(panel.selected("foes")).is_equal(last)
	panel.select(9999)
	assert_int(panel.selected("foes")).is_equal(last)


func test_a_section_remembers_its_pick_when_reopened() -> void:
	var panel: LedgerPanel = _panel()
	panel.select(panel.left_capacity("foes") + 2)
	panel.open_section("relics")
	panel.open_section("foes")
	assert_int(panel.page).is_equal(1)
	assert_int(panel.selected("foes")).is_equal(panel.left_capacity("foes") + 2)


func test_arrow_keys_move_the_pick_in_a_grid() -> void:
	var panel: LedgerPanel = _panel()
	panel._input(_press(&"ui_right"))
	assert_int(panel.selected("foes")).is_equal(1)
	panel._input(_press(&"ui_down"))
	assert_int(panel.selected("foes")).is_equal(6)
	panel._input(_press(&"ui_left"))
	panel._input(_press(&"ui_up"))
	assert_int(panel.selected("foes")).is_equal(0)


func test_arrow_keys_turn_pages_where_nothing_is_picked() -> void:
	var panel: LedgerPanel = _panel()
	panel.open_section("nights")
	assert_int(panel.spread_count("nights")).is_greater(1)
	panel._input(_press(&"ui_right"))
	assert_int(panel.page).is_equal(1)
	panel._input(_press(&"ui_left"))
	assert_int(panel.page).is_equal(0)


func test_tab_keys_change_section() -> void:
	# The tab actions come from data/controls.json at boot; a bare test run has none.
	var added: Array[StringName] = []
	for action: StringName in [&"ui_tab_next", &"ui_tab_prev"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			added.append(action)
	var panel: LedgerPanel = _panel()
	panel._input(_press(&"ui_tab_next"))
	assert_str(panel.section).is_equal("relics")
	panel._input(_press(&"ui_tab_prev"))
	assert_str(panel.section).is_equal("foes")
	for action: StringName in added:
		InputMap.erase_action(action)


func test_larger_text_puts_fewer_rows_on_a_page() -> void:
	var normal: LedgerPanel = _panel()
	var large: LedgerPanel = _panel(true, {"reduce_motion": true, "text_scale_pct": 150})
	assert_int(large.left_capacity("nights")).is_less(normal.left_capacity("nights"))
	assert_int(large.spread_count("nights")).is_greater(normal.spread_count("nights"))
	assert_int(normal.right_capacity("foes")).is_equal(0)
	assert_int(normal.right_capacity("nights")).is_greater(normal.left_capacity("nights"))


func test_the_fake_history_fits_the_cap_and_leaves_gaps() -> void:
	var panel: LedgerPanel = _panel()
	var log: LedgerLog = panel.catalogue.log
	assert_int(log.nights().size()).is_equal(20)
	assert_int(log.nights_total()).is_equal(LedgerFake.NIGHTS)
	var foes: Array = panel.catalogue.foe_ids()
	assert_int(log.foes_seen_in(foes)).is_between(1, foes.size() - 1)


func test_figure_fit_scale_keeps_small_foes_whole_and_shrinks_tall_ones() -> void:
	assert_float(LedgerFoeFigure.fit_scale(Vector2(28, 44), Vector2(42, 42))).is_equal(1.0)
	assert_float(LedgerFoeFigure.fit_scale(Vector2(64, 72), Vector2(42, 42))).is_equal(0.5)
	assert_float(LedgerFoeFigure.fit_scale(Vector2(72, 192), Vector2(42, 42))).is_equal(0.25)
	assert_float(LedgerFoeFigure.fit_scale(Vector2(80, 144), Vector2(234, 120))).is_equal(0.5)
	assert_float(LedgerFoeFigure.fit_scale(Vector2(900, 900), Vector2(42, 42))).is_equal(0.25)
