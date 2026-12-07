extends GdUnitTestSuite
## EventPageLayout: the text column starts level with the plate's top and
## fills to the page's right inset, the act line hides while a roll panel is
## open, and the footer's Luck slots fill from the left up to the cap.

const PAGE := Rect2(8, 4, 624, 328)
const PLATE := Rect2(20, 69, 262, 198)
const BOTTOM: float = 314.0
const GAP: float = 14.0
const PAD: float = 12.0


func test_text_column_top_is_level_with_the_plate() -> void:
	var col: Rect2 = EventPageLayout.text_column(PLATE, PAGE, BOTTOM, GAP, PAD)
	assert_float(col.position.y).is_equal(PLATE.position.y)


func test_text_column_sits_beside_the_plate_inside_the_page() -> void:
	var col: Rect2 = EventPageLayout.text_column(PLATE, PAGE, BOTTOM, GAP, PAD)
	assert_float(col.position.x).is_equal(PLATE.end.x + GAP)
	assert_float(col.end.x).is_equal(PAGE.end.x - PAD)
	assert_float(col.end.y).is_equal(BOTTOM)


func test_text_column_never_has_a_negative_size() -> void:
	var col: Rect2 = EventPageLayout.text_column(Rect2(600, 320, 50, 50), PAGE, BOTTOM, GAP, PAD)
	assert_float(col.size.x).is_equal(0.0)
	assert_float(col.size.y).is_equal(0.0)


func test_act_line_hides_while_the_roll_panel_is_open() -> void:
	assert_bool(EventPageLayout.act_line_visible(true)).is_false()
	assert_bool(EventPageLayout.act_line_visible(false)).is_true()


func test_luck_slots_fill_from_the_left_up_to_the_cap() -> void:
	var slots: Array[bool] = EventPageLayout.luck_slots(2, 3)
	assert_int(slots.size()).is_equal(3)
	assert_bool(slots[0]).is_true()
	assert_bool(slots[1]).is_true()
	assert_bool(slots[2]).is_false()


func test_luck_slots_clamp_out_of_range_luck() -> void:
	assert_int(EventPageLayout.luck_slots(5, 3).count(true)).is_equal(3)
	assert_int(EventPageLayout.luck_slots(-1, 3).count(true)).is_equal(0)
	assert_int(EventPageLayout.luck_slots(1, 0).size()).is_equal(0)
