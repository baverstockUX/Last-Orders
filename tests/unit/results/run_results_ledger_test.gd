extends GdUnitTestSuite
## The run results ledger page (ResultsLedger): heading by outcome, the depth
## line, the Tale row only when a Tale was told, untracked stats left out,
## the count-up text and the Embers breakdown with any bonus as the remainder.

const WORDS: Dictionary = {
	"heading": {"death": "The night ends", "victory": "The hand is won", "abandon": "You leave the table"},
	"sub": {"death": "You fell in {act}", "victory": "The House pays out, for once", "abandon": "You walked out of {act}"},
	"depth": "Act {act}, row {row}", "depth_stairs": "Act {act}, the stairs",
	"rows": {"depth": "Depth", "kills": "Foes felled", "nat20s": "Natural 20s", "time": "Time below", "tale": "Tonight's Tale"},
	"tale_told": "{tale}, told",
	"embers_parts": "Rooms {rooms}   Gold {gold}   Mara's tip {tip}", "embers_bonus": "   Bonus {bonus}", "embers_stakes": "   House Stakes {stakes}",
}


func _result(outcome: String) -> Dictionary:
	return {"outcome": outcome, "act": 2, "row": 4, "nodes": 12, "level": 5, "kills": 46, "gold": 148,
		"embers": 52, "embers_rooms": 40, "embers_gold": 7, "embers_tip": 5, "relic_ids": ["a", "b"], "bosses": 1}


func _rows(result: Dictionary, tale: String = "") -> Array:
	return ResultsLedger.build(result, WORDS, "The Cellars", tale, "II")["rows"]


func _row(rows: Array, key: String) -> Dictionary:
	for r: Dictionary in rows:
		if r["key"] == key:
			return r
	return {}


func test_heading_follows_the_outcome() -> void:
	assert_str(str(ResultsLedger.build(_result("death"), WORDS, "", "", "I")["heading"])).is_equal("The night ends")
	assert_str(str(ResultsLedger.build(_result("victory"), WORDS, "", "", "I")["heading"])).is_equal("The hand is won")
	assert_str(str(ResultsLedger.build(_result("abandon"), WORDS, "", "", "I")["heading"])).is_equal("You leave the table")


func test_unknown_outcome_reads_as_death() -> void:
	assert_str(ResultsLedger.outcome_of({"outcome": "eaten"})).is_equal("death")
	assert_str(ResultsLedger.outcome_of({})).is_equal("death")


func test_death_names_the_act() -> void:
	assert_str(str(ResultsLedger.build(_result("death"), WORDS, "The Drowned Cistern", "", "II")["sub"])).is_equal("You fell in The Drowned Cistern")


func test_depth_row_and_stairs() -> void:
	assert_str(str(_row(_rows(_result("death")), "depth")["value"])).is_equal("Act II, row 4")
	var stairs: Dictionary = _result("death")
	stairs["row"] = 0
	assert_str(str(_row(_rows(stairs), "depth")["value"])).is_equal("Act II, the stairs")


func test_number_rows_count_and_word_rows_do_not() -> void:
	var rows: Array = _rows(_result("death"))
	assert_int(int(_row(rows, "kills")["count"])).is_equal(46)
	assert_str(str(_row(rows, "kills")["label"])).is_equal("Foes felled")
	assert_int(int(_row(rows, "relics")["count"])).is_equal(2)
	assert_int(int(_row(rows, "depth")["count"])).is_equal(-1)


func test_tale_row_only_when_a_tale_was_told() -> void:
	assert_int(_rows(_result("death")).size()).is_equal(7)
	var told: Dictionary = _result("victory")
	told["tale_completed"] = true
	var rows: Array = _rows(told, "The Missing Brewer")
	assert_int(rows.size()).is_equal(8)
	assert_str(str(rows[7]["value"])).is_equal("The Missing Brewer, told")
	assert_str(str(_row(_rows(_result("death"), "The Missing Brewer"), "tale")["value"])).is_equal("The Missing Brewer")


func test_untracked_stats_are_left_out_and_tracked_ones_shown() -> void:
	assert_bool(_row(_rows(_result("death")), "nat20s").is_empty()).is_true()
	assert_bool(_row(_rows(_result("death")), "time").is_empty()).is_true()
	var r: Dictionary = _result("death")
	r["nat20s"] = 3
	r["time_s"] = 425
	assert_int(int(_row(_rows(r), "nat20s")["count"])).is_equal(3)
	assert_str(str(_row(_rows(r), "time")["value"])).is_equal("7:05")


func test_clock() -> void:
	assert_str(ResultsLedger.clock(59)).is_equal("0:59")
	assert_str(ResultsLedger.clock(3729)).is_equal("1:02:09")
	assert_str(ResultsLedger.clock(-4)).is_equal("0:00")


func test_counted_runs_from_nought_to_the_value() -> void:
	var kills: Dictionary = _row(_rows(_result("death")), "kills")
	assert_str(ResultsLedger.counted(kills, 0.0)).is_equal("0")
	assert_str(ResultsLedger.counted(kills, 0.5)).is_equal("23")
	assert_str(ResultsLedger.counted(kills, 1.0)).is_equal("46")
	assert_str(ResultsLedger.counted(_row(_rows(_result("death")), "depth"), 0.2)).is_equal("Act II, row 4")


func test_embers_parts_without_bonus() -> void:
	assert_str(ResultsLedger.embers_parts(_result("death"), WORDS)).is_equal("Rooms 40   Gold 7   Mara's tip 5")


func test_embers_parts_shows_the_remainder_as_bonus() -> void:
	var r: Dictionary = _result("victory")
	r["embers"] = 77
	assert_str(ResultsLedger.embers_parts(r, WORDS)).ends_with("Bonus 25")


func test_embers_parts_lists_the_house_stakes_bonus_apart_from_other_bonus() -> void:
	# Arrange: 52 base plus a 10 Ember tale bonus, scaled up by 16 at stakes.
	var r: Dictionary = _result("death")
	r["embers"] = 78
	r["stakes"] = {"points": 3, "mult": 1.25, "bonus_embers": 16}
	# Act
	var line: String = ResultsLedger.embers_parts(r, WORDS)
	# Assert
	assert_str(line).is_equal("Rooms 40   Gold 7   Mara's tip 5   Bonus 10   House Stakes 16")


func test_embers_parts_skips_stakes_without_a_bonus() -> void:
	var r: Dictionary = _result("death")
	r["stakes"] = {}
	assert_str(ResultsLedger.embers_parts(r, WORDS)).is_equal("Rooms 40   Gold 7   Mara's tip 5")


func test_embers_total_adds_house_stakes_prize_embers() -> void:
	# Arrange: the prize is credited to the profile on its own, so the page's
	# total must add it to agree with its prize line (screens round 2).
	var r: Dictionary = _result("victory")
	r["stakes"] = {"points": 9, "mult": 1.45, "bonus_embers": 0, "prizes": [{"points": 8, "embers": 100}]}
	# Act and assert
	assert_int(ResultsLedger.embers_total(r)).is_equal(152)
	assert_str(ResultsLedger.embers_parts(r, WORDS)).ends_with("Prize +100")


func test_embers_total_without_stakes_is_the_run_embers() -> void:
	assert_int(ResultsLedger.embers_total(_result("death"))).is_equal(52)
