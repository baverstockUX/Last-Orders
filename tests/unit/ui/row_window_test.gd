extends GdUnitTestSuite
## RowWindow: whole-row scrolling for the settings list (polish round 3).
## The view holds whole rows only and focus scrolls just far enough.

const PITCH: float = 25.0
const SEP: float = 3.0
const PAD: float = 3.0


func test_rows_fit_counts_whole_rows_only() -> void:
	# 8 rows need 8 * 25 - 3 + 6 = 203 px.
	assert_int(RowWindow.rows_fit(203.0, PITCH, SEP, PAD)).is_equal(8)
	assert_int(RowWindow.rows_fit(202.0, PITCH, SEP, PAD)).is_equal(7)
	assert_int(RowWindow.rows_fit(5.0, PITCH, SEP, PAD)).is_equal(1)


func test_window_height_matches_rows_fit() -> void:
	for rows: int in range(1, 12):
		var h: float = RowWindow.window_height(rows, PITCH, SEP, PAD)
		assert_int(RowWindow.rows_fit(h, PITCH, SEP, PAD)).is_equal(rows)


func test_first_for_keeps_the_view_when_the_row_is_shown() -> void:
	assert_int(RowWindow.first_for(3, 2, 5, 12)).is_equal(2)


func test_first_for_scrolls_down_just_enough() -> void:
	assert_int(RowWindow.first_for(7, 0, 5, 12)).is_equal(3)


func test_first_for_scrolls_up_to_the_row() -> void:
	assert_int(RowWindow.first_for(1, 4, 5, 12)).is_equal(1)


func test_first_for_never_runs_past_the_list() -> void:
	assert_int(RowWindow.first_for(11, 9, 5, 12)).is_equal(7)
	assert_int(RowWindow.first_for(2, 0, 8, 4)).is_equal(0)


func test_snap_moves_to_whole_rows_in_the_direction_of_travel() -> void:
	assert_int(RowWindow.snap(30.0, PITCH, true)).is_equal(50)
	assert_int(RowWindow.snap(30.0, PITCH, false)).is_equal(25)
	assert_int(RowWindow.snap(50.0, PITCH, true)).is_equal(50)
	assert_int(RowWindow.snap(-4.0, PITCH, false)).is_equal(0)
