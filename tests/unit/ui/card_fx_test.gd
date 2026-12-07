extends GdUnitTestSuite
## CardFx (src/ui/common/cards): the burn is a fixed pattern (no
## randomness), it chars from the bottom up, shows the ember ramp at its
## front, and has crumbled away entirely by the end.

const ROWS: int = 33
const COLS: int = 25


func test_the_cell_hash_is_stable_and_in_range() -> void:
	for cy: int in ROWS:
		for cx: int in COLS:
			var h: float = CardFx.cell_hash(cx, cy, 2)
			assert_float(h).is_between(0.0, 1.0)
			assert_float(CardFx.cell_hash(cx, cy, 2)).is_equal(h)


func test_cards_and_salts_get_different_patterns() -> void:
	var same: int = 0
	for cx: int in COLS:
		if is_equal_approx(CardFx.cell_hash(cx, 3, 0), CardFx.cell_hash(cx, 3, 1)):
			same += 1
		if is_equal_approx(CardFx.cell_hash(cx, 3, 0), CardFx.cell_hash(cx, 3, 0, 1)):
			same += 1
	assert_int(same).is_less(4)


func test_the_bottom_row_chars_before_the_top() -> void:
	assert_float(CardFx.char_at(ROWS - 1, ROWS, 1.0)).is_less(CardFx.char_at(0, ROWS, 0.0))
	assert_float(CardFx.char_at(ROWS - 1, ROWS, 0.0)).is_equal(0.0)
	assert_float(CardFx.char_at(0, ROWS, 1.0)).is_equal(1.0)


func test_a_cell_goes_card_ember_char_gone_in_order() -> void:
	var last: int = 0
	var seen: Dictionary = {}
	for i: int in 201:
		var stage: int = CardFx.cell_stage(i / 200.0, 0.5, 0.5)
		assert_int(stage).is_greater_equal(last)
		last = stage
		seen[stage] = true
	assert_array(seen.keys()).contains_exactly([0, 1, 2, 3, 4, 5])


func test_nothing_is_touched_at_the_start_and_nothing_is_left_at_the_end() -> void:
	for cy: int in ROWS:
		for cx: int in COLS:
			var char_t: float = CardFx.char_at(cy, ROWS, CardFx.cell_hash(cx, cy, 0))
			var gone_t: float = CardFx.char_at(cy, ROWS, CardFx.cell_hash(cx, cy, 0, 1))
			if char_t > 0.0:
				assert_int(CardFx.cell_stage(0.0, char_t, gone_t)).is_equal(0)
			assert_int(CardFx.cell_stage(1.0, char_t, gone_t)).is_equal(5)


func test_the_card_is_covered_before_any_cell_crumbles() -> void:
	assert_bool(CardFx.covered(CardFx.CHAR_SHARE - 0.01)).is_false()
	assert_bool(CardFx.covered(CardFx.CHAR_SHARE)).is_true()
	# Just before the cover is whole no cell has gone, so the card never
	# shows through a hole.
	for cy: int in ROWS:
		var stage: int = CardFx.cell_stage(CardFx.CHAR_SHARE - 0.001, CardFx.char_at(cy, ROWS, 0.5), 0.0)
		assert_int(stage).is_less(5)
