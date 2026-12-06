extends GdUnitTestSuite
## The run results ledger page: heading by outcome, the depth line, the
## Tale row only when a Tale was told, and the Embers breakdown with any
## bonus as the remainder.

const RunResults := preload("res://src/run/results/run_results.gd")


func _result(outcome: String) -> Dictionary:
	return {"outcome": outcome, "act": 2, "row": 4, "nodes": 12, "level": 5, "kills": 46, "gold": 148,
		"embers": 52, "embers_rooms": 40, "embers_gold": 7, "embers_tip": 5, "relic_ids": ["a", "b"], "bosses": 1}


func test_heading_follows_the_outcome() -> void:
	assert_str(str(RunResults.ledger(_result("death"), "The Cellars", "")["heading"])).is_equal("The night ends")
	assert_str(str(RunResults.ledger(_result("victory"), "The Cellars", "")["heading"])).is_equal("The hand is won")
	assert_str(str(RunResults.ledger(_result("abandon"), "The Cellars", "")["heading"])).is_equal("You leave the table")


func test_death_names_the_act() -> void:
	assert_str(str(RunResults.ledger(_result("death"), "The Drowned Cistern", "")["sub"])).is_equal("You fell in The Drowned Cistern")


func test_depth_row_and_stairs() -> void:
	var rows: Array = RunResults.ledger(_result("death"), "", "")["rows"]
	assert_str(str(rows[0][1])).is_equal("Act II, row 4")
	var stairs: Dictionary = _result("death")
	stairs["row"] = 0
	assert_str(str((RunResults.ledger(stairs, "", "")["rows"] as Array)[0][1])).is_equal("Act II, the stairs")


func test_tale_row_only_when_a_tale_was_told() -> void:
	assert_int((RunResults.ledger(_result("death"), "", "")["rows"] as Array).size()).is_equal(7)
	var told: Dictionary = _result("victory")
	told["tale_completed"] = true
	var rows: Array = RunResults.ledger(told, "", "The Missing Brewer")["rows"]
	assert_int(rows.size()).is_equal(8)
	assert_str(str(rows[7][1])).is_equal("The Missing Brewer, told")


func test_embers_parts_without_bonus() -> void:
	assert_str(RunResults.embers_parts(_result("death"))).is_equal("Rooms 40   Gold 7   Mara's tip 5")


func test_embers_parts_shows_the_remainder_as_bonus() -> void:
	var r: Dictionary = _result("victory")
	r["embers"] = 77
	assert_str(RunResults.embers_parts(r)).ends_with("Bonus 25")
