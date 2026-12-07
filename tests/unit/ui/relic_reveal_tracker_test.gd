extends GdUnitTestSuite
## RelicRevealTracker (src/ui/common/cards): what counts as a newly gained
## relic, across screens, for one run.

const RUN: String = "7:20261206"
const OTHER: String = "8:99"


func before_test() -> void:
	RelicRevealTracker.reset()


func after_test() -> void:
	RelicRevealTracker.reset()


func _ids(list: Array) -> PackedStringArray:
	return PackedStringArray(list)


func test_the_first_look_at_a_run_only_takes_stock() -> void:
	assert_array(RelicRevealTracker.sync(RUN, _ids(["weighted_die", "tavern_tankard"]))).is_empty()
	assert_array(RelicRevealTracker.sync(RUN, _ids(["weighted_die", "tavern_tankard"]))).is_empty()


func test_a_relic_gained_later_is_new_once() -> void:
	RelicRevealTracker.sync(RUN, _ids(["weighted_die"]))
	assert_array(RelicRevealTracker.sync(RUN, _ids(["weighted_die", "tavern_tankard"]))).contains_exactly(["tavern_tankard"])
	assert_array(RelicRevealTracker.sync(RUN, _ids(["weighted_die", "tavern_tankard"]))).is_empty()


func test_two_relics_gained_together_come_oldest_first() -> void:
	RelicRevealTracker.sync(RUN, _ids([]))
	assert_array(RelicRevealTracker.sync(RUN, _ids(["a", "b"]))).contains_exactly(["a", "b"])


func test_another_run_starts_afresh() -> void:
	RelicRevealTracker.sync(RUN, _ids(["a"]))
	assert_array(RelicRevealTracker.sync(OTHER, _ids(["a", "b"]))).is_empty()
	assert_array(RelicRevealTracker.sync(OTHER, _ids(["a", "b", "c"]))).contains_exactly(["c"])


func test_a_relic_lost_and_gained_again_is_new_again() -> void:
	RelicRevealTracker.sync(RUN, _ids(["a"]))
	RelicRevealTracker.sync(RUN, _ids([]))
	assert_array(RelicRevealTracker.sync(RUN, _ids(["a"]))).contains_exactly(["a"])


func test_pending_marks_a_relic_until_it_lands() -> void:
	RelicRevealTracker.sync(RUN, _ids([]))
	RelicRevealTracker.set_pending("a", true)
	assert_bool(RelicRevealTracker.is_pending("a")).is_true()
	RelicRevealTracker.set_pending("a", false)
	assert_bool(RelicRevealTracker.is_pending("a")).is_false()


func test_ids_are_read_from_run_relic_entries() -> void:
	var relics: Array[Dictionary] = [{"id": "a", "state": {}}, {"id": "b", "state": {}}]
	assert_array(RelicRevealTracker.ids_of(relics)).contains_exactly(["a", "b"])
