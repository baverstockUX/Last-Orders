extends GdUnitTestSuite
## ResultsReveal: the order of the staged reveal, the steps that begin on a
## tick, skipping and reduced motion.

const CFG: Dictionary = {"open_s": 0.5, "killer_s": 0.4, "killer_gap_s": 0.5, "row_stagger_s": 0.2, "row_count_s": 0.3,
	"embers_gap_s": 0.2, "embers_count_s": 1.0, "seal_s": 0.25, "verdict_gap_s": 0.15, "verdict_cps": 40}


func _reveal(rows: int = 3, chars: int = 80, reduced: bool = false) -> ResultsReveal:
	var r := ResultsReveal.new()
	r.plan(CFG, rows, chars, reduced)
	return r


func test_steps_come_in_page_order() -> void:
	var r: ResultsReveal = _reveal()
	var order: Array[String] = ["killer", "row0", "row1", "row2", "embers", "seal", "verdict"]
	for i: int in order.size() - 1:
		assert_bool(r.start_of(order[i]) < r.start_of(order[i + 1])).override_failure_message(order[i]).is_true()
	assert_float(r.start_of("killer")).is_equal_approx(0.5, 0.0001)
	assert_float(r.start_of("row1") - r.start_of("row0")).is_equal_approx(0.2, 0.0001)


func test_the_seal_waits_for_the_embers_and_the_verdict_for_the_seal() -> void:
	var r: ResultsReveal = _reveal()
	assert_float(r.start_of("seal")).is_equal_approx(r.start_of("embers") + 1.0, 0.0001)
	assert_float(r.start_of("verdict")).is_equal_approx(r.start_of("seal") + 0.25 + 0.15, 0.0001)
	assert_float(r.length()).is_equal_approx(r.start_of("verdict") + 2.0, 0.0001)


func test_advance_returns_each_step_once_as_it_begins() -> void:
	var r: ResultsReveal = _reveal()
	assert_array(r.advance(0.4)).is_empty()
	assert_array(r.advance(0.2)).is_equal(["killer"])
	assert_array(r.advance(0.0)).is_empty()
	assert_array(r.advance(0.7)).is_equal(["row0", "row1"])
	var rest: Array[String] = r.advance(100.0)
	assert_array(rest).is_equal(["row2", "embers", "seal", "verdict"])
	assert_bool(r.is_done()).is_true()


func test_progress_runs_nought_to_one() -> void:
	var r: ResultsReveal = _reveal()
	assert_float(r.progress("row0")).is_equal(0.0)
	assert_bool(r.started("row0")).is_false()
	r.seek(r.start_of("row0") + 0.15)
	assert_float(r.progress("row0")).is_equal_approx(0.5, 0.001)
	assert_bool(r.finished("row0")).is_false()
	r.seek(r.start_of("row0") + 0.4)
	assert_float(r.progress("row0")).is_equal(1.0)
	assert_bool(r.finished("row0")).is_true()
	assert_float(r.since_finished("row0")).is_equal_approx(0.1, 0.001)
	assert_float(r.progress("nonsense")).is_equal(0.0)


func test_seek_never_goes_backwards() -> void:
	var r: ResultsReveal = _reveal()
	r.seek(2.0)
	r.seek(1.0)
	assert_float(r.time).is_equal(2.0)


func test_skip_lands_everything_silently() -> void:
	var r: ResultsReveal = _reveal()
	r.advance(0.6)
	assert_bool(r.skip()).is_true()
	assert_bool(r.is_done()).is_true()
	assert_float(r.progress("verdict")).is_equal(1.0)
	assert_array(r.advance(1.0)).is_empty()
	assert_bool(r.skip()).is_false()


func test_reduced_motion_is_over_before_it_starts() -> void:
	var r: ResultsReveal = _reveal(3, 80, true)
	assert_bool(r.is_done()).is_true()
	assert_float(r.length()).is_equal(0.0)
	assert_float(r.progress("row2")).is_equal(1.0)
	assert_float(r.progress("verdict")).is_equal(1.0)
	assert_array(r.advance(0.1)).is_empty()


func test_no_rows_and_no_words_still_ends() -> void:
	var r: ResultsReveal = _reveal(0, 0)
	r.advance(100.0)
	assert_bool(r.is_done()).is_true()
	assert_float(r.progress("verdict")).is_equal(1.0)


func test_replanning_starts_again() -> void:
	var r: ResultsReveal = _reveal()
	r.skip()
	r.plan(CFG, 2, 10)
	assert_float(r.time).is_equal(0.0)
	assert_array(r.advance(0.6)).is_equal(["killer"])
