extends GdUnitTestSuite
## House Stakes on the night-ends page (design/gdd/scorecard/house-stakes.md;
## recap-restart.md "Extension points"): the result block and its lines.


func _db() -> GameDb:
	return VeteranTestData.db()


func _run(sel: Dictionary) -> RunData:
	var run := RunData.new()
	run.class_id = "newcomer"
	Stakes.begin_run(run, _db(), {"stakes": sel}, true)
	return run


func test_no_wagers_stamps_nothing_and_shows_nothing() -> void:
	var p: ProfileData = VeteranTestData.profile(5)
	assert_dict(StakesResults.stamp(_run({}), _db(), p, true)).is_empty()
	assert_array(StakesResults.results_lines({}, _db(), p)).is_empty()
	assert_array(StakesResults.results_lines({"stakes": {}}, _db(), p)).is_empty()


func test_bold_win_stamp_and_lines() -> void:
	var p: ProfileData = VeteranTestData.profile(5)
	var run: RunData = _run({"champions": 2, "boss_forms": 1, "ill_omen": 1})
	Stakes.scale_embers(run, _db(), 100)
	var block: Dictionary = StakesResults.stamp(run, _db(), p, true)
	assert_int(int(block["points"])).is_equal(8)
	assert_bool(bool(block["double_hand"])).is_true()
	assert_int(int(block["bonus_embers"])).is_equal(40)
	assert_int((block["prizes"] as Array).size()).is_equal(2)
	var lines: Array = StakesResults.results_lines({"stakes": block}, _db(), p)
	assert_int(lines.size()).is_equal(2)
	assert_str(str(lines[0]["label"])).is_equal("Stakes")
	assert_str(str(lines[0]["value"])).is_equal("8 pts, Embers ×1.4 (+40)")
	assert_str(str(lines[1]["value"])).contains("High Roller")
	assert_str(str(lines[1]["value"])).contains("+150 Embers")


func test_second_bold_win_names_the_two_hands() -> void:
	var p: ProfileData = VeteranTestData.profile(5)
	StakesResults.stamp(_run({"champions": 2, "boss_forms": 1, "ill_omen": 1}), _db(), p, true)
	var block: Dictionary = StakesResults.stamp(_run({"champions": 2, "boss_forms": 1, "ill_omen": 1}), _db(), p, true)
	var lines: Array = StakesResults.results_lines({"stakes": block}, _db(), p)
	assert_str(str(lines[1]["label"])).is_equal("Bold hand")


func test_a_loss_still_shows_the_stake_but_no_bold_hand() -> void:
	var p: ProfileData = VeteranTestData.profile(5)
	var block: Dictionary = StakesResults.stamp(_run({"champions": 2, "boss_forms": 1, "ill_omen": 1}), _db(), p, false)
	assert_bool(bool(block["double_hand"])).is_false()
	var lines: Array = StakesResults.results_lines({"stakes": block}, _db(), p)
	assert_int(lines.size()).is_equal(1)


func test_lines_reach_the_page_through_the_extension_point() -> void:
	var p: ProfileData = VeteranTestData.profile(5)
	var block: Dictionary = StakesResults.stamp(_run({"thick_hides": 1}), _db(), p, false)
	var all: Array[Dictionary] = ResultsExtras.collect({"stakes": block}, _db(), p)
	var found: bool = false
	for l: Dictionary in all:
		found = found or str(l["label"]) == "Stakes"
	assert_bool(found).is_true()
