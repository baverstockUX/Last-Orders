extends GdUnitTestSuite
## RelicRevealQueue (src/ui/common/cards): one relic on show at a time,
## rise, hold, fly, land; confirm hurries it; two relics queue; Reduce
## motion fades.

const CFG: Dictionary = {"rise_s": 0.2, "hold_s": 1.6, "fly_s": 0.3, "land_s": 0.2, "reduced_fade_s": 0.15}
const A: String = "weighted_die"
const B: String = "tavern_tankard"
const P := RelicRevealQueue.Phase


func _queue(reduced: bool = false) -> RelicRevealQueue:
	return RelicRevealQueue.from_config(CFG, reduced)


func test_an_empty_queue_is_idle() -> void:
	var q := _queue()
	assert_bool(q.is_idle()).is_true()
	assert_str(q.current()).is_equal("")
	assert_array(q.advance(1.0)).is_empty()
	assert_array(q.confirm()).is_empty()


func test_a_relic_rises_holds_flies_and_lands_by_itself() -> void:
	var q := _queue()
	assert_bool(q.push(A)).is_true()
	assert_int(q.phase()).is_equal(P.RISE)
	assert_array(q.advance(0.2)).contains_exactly([P.HOLD])
	assert_array(q.advance(1.5)).is_empty()
	assert_array(q.advance(0.1)).contains_exactly([P.FLY])
	assert_str(q.current()).is_equal(A)
	assert_array(q.advance(0.3)).contains_exactly([P.LAND])
	assert_array(q.advance(0.2)).contains_exactly([P.IDLE])
	assert_bool(q.is_idle()).is_true()
	assert_str(q.current()).is_equal("")
	assert_float(q.total_s()).is_equal_approx(2.3, 0.0001)


func test_confirm_sends_a_held_relic_on_its_way() -> void:
	var q := _queue()
	q.push(A)
	q.advance(0.5)
	assert_array(q.confirm()).contains_exactly([P.FLY])
	assert_float(q.phase_u()).is_equal(0.0)


func test_confirm_during_the_rise_also_sends_it() -> void:
	var q := _queue()
	q.push(A)
	q.advance(0.05)
	assert_array(q.confirm()).contains_exactly([P.FLY])


func test_confirm_during_the_flight_lands_it_at_once() -> void:
	var q := _queue()
	q.push(A)
	q.confirm()
	assert_array(q.confirm()).contains_exactly([P.LAND])
	# Nothing more to hurry: the landing pulse plays out.
	assert_array(q.confirm()).is_empty()
	assert_array(q.advance(0.2)).contains_exactly([P.IDLE])


func test_two_relics_queue_and_show_in_order() -> void:
	var q := _queue()
	q.push(A)
	q.push(B)
	assert_int(q.size()).is_equal(2)
	assert_str(q.current()).is_equal(A)
	assert_bool(q.has(B)).is_true()
	var seen: Array = q.advance(2.35)
	assert_array(seen).contains_exactly([P.HOLD, P.FLY, P.LAND, P.RISE])
	assert_str(q.current()).is_equal(B)
	assert_int(q.phase()).is_equal(P.RISE)
	seen = q.advance(2.35)
	assert_array(seen).contains_exactly([P.HOLD, P.FLY, P.LAND, P.IDLE])
	assert_int(q.size()).is_equal(0)


func test_the_same_relic_is_not_queued_twice() -> void:
	var q := _queue()
	assert_bool(q.push(A)).is_true()
	assert_bool(q.push(A)).is_false()
	assert_bool(q.push("")).is_false()
	assert_int(q.size()).is_equal(1)


func test_a_relic_pushed_mid_reveal_waits_its_turn() -> void:
	var q := _queue()
	q.push(A)
	q.advance(1.0)
	q.push(B)
	assert_str(q.current()).is_equal(A)
	assert_int(q.phase()).is_equal(P.HOLD)


func test_clear_drops_everything_so_a_scene_change_cannot_lock() -> void:
	var q := _queue()
	q.push(A)
	q.push(B)
	q.advance(0.4)
	q.clear()
	assert_bool(q.is_idle()).is_true()
	assert_int(q.size()).is_equal(0)
	assert_array(q.advance(10.0)).is_empty()
	# And it works again afterwards.
	assert_bool(q.push(A)).is_true()
	assert_int(q.phase()).is_equal(P.RISE)


func test_one_huge_frame_still_ends_idle() -> void:
	var q := _queue()
	q.push(A)
	q.push(B)
	var seen: Array = q.advance(999.0)
	assert_int(seen.count(P.LAND)).is_equal(2)
	assert_bool(q.is_idle()).is_true()


func test_reduce_motion_fades_in_and_out_with_no_landing_pulse() -> void:
	var q := _queue(true)
	q.push(A)
	assert_array(q.advance(0.15)).contains_exactly([P.HOLD])
	assert_array(q.advance(1.6)).contains_exactly([P.FLY])
	# The fade out ends in the landing at once.
	assert_array(q.advance(0.15)).contains_exactly([P.LAND, P.IDLE])
	assert_float(q.total_s()).is_equal_approx(1.9, 0.0001)
