extends GdUnitTestSuite
## ResultsBests: which stats a night beats, how the block is brought up to
## date, and that a night is settled once.

const OLD: Dictionary = {"best": {"depth": 203, "rooms": 14, "level": 5, "kills": 30, "gold": 400, "embers": 45}, "nights": 6}


func _night(outcome: String = "death", run_id: int = 9) -> Dictionary:
	return {"outcome": outcome, "run_id": run_id, "act": 2, "row": 4, "nodes": 12, "level": 5, "kills": 46, "gold": 148, "embers": 52}


func test_depth_score_puts_any_act_above_any_row() -> void:
	assert_bool(ResultsBests.depth_score(2, 0) > ResultsBests.depth_score(1, 12)).is_true()
	assert_bool(ResultsBests.depth_score(2, 4) > ResultsBests.depth_score(2, 3)).is_true()


func test_marks_only_what_was_beaten_in_key_order() -> void:
	assert_array(ResultsBests.marks(OLD, _night())).is_equal(["depth", "kills", "embers"])


func test_an_equal_value_is_not_a_new_best() -> void:
	assert_bool(ResultsBests.marks(OLD, _night()).has("level")).is_false()


func test_first_night_beats_nothing() -> void:
	assert_array(ResultsBests.marks({}, _night())).is_empty()
	assert_array(ResultsBests.marks({"best": {}, "nights": 1}, _night(), ResultsBests.KEYS, 2)).is_empty()


func test_only_listed_keys_are_marked() -> void:
	assert_array(ResultsBests.marks(OLD, _night(), ["kills"])).is_equal(["kills"])


func test_a_zero_is_never_a_best() -> void:
	var night: Dictionary = _night()
	night["gold"] = 0
	assert_bool(ResultsBests.marks({"best": {}, "nights": 3}, night).has("gold")).is_false()


func test_abandon_marks_and_records_nothing() -> void:
	assert_array(ResultsBests.marks(OLD, _night("abandon"))).is_empty()
	assert_dict(ResultsBests.record(OLD, _night("abandon"))).is_equal(OLD)
	var out: Dictionary = ResultsBests.settle(OLD, _night("abandon"))
	assert_bool(out["changed"]).is_false()


func test_record_raises_bests_and_counts_the_night() -> void:
	var out: Dictionary = ResultsBests.record(OLD, _night())
	assert_int(int(out["nights"])).is_equal(7)
	assert_int(int(out["best"]["kills"])).is_equal(46)
	assert_int(int(out["best"]["gold"])).is_equal(400)
	assert_int(int(out["best"]["depth"])).is_equal(204)
	# The input is left alone.
	assert_int(int(OLD["best"]["kills"])).is_equal(30)


func test_settle_is_idempotent_per_run() -> void:
	var first: Dictionary = ResultsBests.settle(OLD, _night())
	assert_bool(first["changed"]).is_true()
	assert_array(first["marks"]).is_equal(["depth", "kills", "embers"])
	var again: Dictionary = ResultsBests.settle(first["bests"], _night())
	assert_bool(again["changed"]).is_false()
	assert_array(again["marks"]).is_equal(["depth", "kills", "embers"])
	assert_int(int(again["bests"]["nights"])).is_equal(7)


func test_the_night_after_a_best_must_beat_it() -> void:
	var first: Dictionary = ResultsBests.settle(OLD, _night())
	var next: Dictionary = ResultsBests.settle(first["bests"], _night("death", 10))
	assert_array(next["marks"]).is_empty()
	assert_int(int(next["bests"]["nights"])).is_equal(8)


func test_block_survives_the_profile_round_trip_and_a_new_story() -> void:
	var p := ProfileData.new()
	p.bests = ResultsBests.settle(OLD, _night())["bests"]
	var copy := ProfileData.new()
	copy.from_dict(p.to_dict())
	assert_dict(copy.bests).is_equal(p.bests)
	copy.reset()
	assert_int(int(copy.bests["nights"])).is_equal(7)
	copy.wipe_all()
	assert_dict(copy.bests).is_empty()
	# A save from before the block existed.
	var old := ProfileData.new()
	old.from_dict({"meta": {"embers": 4}})
	assert_dict(old.bests).is_empty()
