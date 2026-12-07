extends GdUnitTestSuite
## House Stakes catalogue and formulas (design/gdd/scorecard/house-stakes.md,
## Formulas): the shipped board, sanitising, stake points, the Ember
## multiplier and its cap, the debug argument and the fairness rule.


func _db() -> GameDb:
	return VeteranTestData.db()


func test_board_has_ten_wagers_including_both_veteran_rules() -> void:
	var ids: Array[String] = Stakes.ids(_db())
	assert_int(ids.size()).is_equal(10)
	for id: String in Stakes.veteran_ids(_db()):
		assert_bool(ids.has(id)).is_true()
	assert_array(Stakes.veteran_ids(_db())).contains_exactly([Stakes.CHAMPIONS, Stakes.BOSS_FORMS])


func test_every_wager_has_points_and_a_line_per_rank() -> void:
	for w: Dictionary in Stakes.wagers(_db()):
		var pts: Array = w["points"]
		var lines: Array = w["lines"]
		assert_int(pts.size()).is_greater(0)
		assert_int(lines.size()).is_equal(pts.size())
		var last: int = 0
		for p: Variant in pts:
			assert_int(int(p)).is_greater(last)
			last = int(p)
		for line: Variant in lines:
			assert_bool(str(line).contains("—") or str(line).contains("--")).is_false()


func test_no_wager_touches_a_telegraph_or_a_tell() -> void:
	for w: Dictionary in Stakes.wagers(_db()):
		for key: Variant in w:
			var k: String = str(key)
			assert_bool(k.contains("telegraph") or k.contains("windup") or k.contains("tell") or k.contains("cooldown")).is_false()


func test_sanitize_drops_unknown_and_clamps_ranks() -> void:
	var clean: Dictionary = Stakes.sanitize(_db(), {"thick_hides": 9, "nope": 1, "ill_omen": 0, "champions": true, "boss_forms": "x"})
	assert_dict(clean).is_equal({"thick_hides": 3, "champions": 1})
	assert_dict(Stakes.sanitize(_db(), null)).is_empty()
	assert_dict(Stakes.sanitize(_db(), [1, 2])).is_empty()


func test_points_are_the_rank_totals() -> void:
	var db: GameDb = _db()
	assert_int(Stakes.points_at(db, "champions", 1)).is_equal(2)
	assert_int(Stakes.points_at(db, "champions", 2)).is_equal(4)
	assert_int(Stakes.points_at(db, "thick_hides", 0)).is_equal(0)
	assert_int(Stakes.points_of(db, {"champions": 2, "boss_forms": 1, "thick_hides": 1})).is_equal(8)
	assert_int(Stakes.max_points(db)).is_equal(24)


func test_ember_multiplier_formula_and_cap() -> void:
	var db: GameDb = _db()
	assert_float(Stakes.ember_mult_for(db, 0)).is_equal_approx(1.0, 0.0001)
	assert_float(Stakes.ember_mult_for(db, 9)).is_equal_approx(1.45, 0.0001)
	assert_float(Stakes.ember_mult_for(db, 20)).is_equal_approx(2.0, 0.0001)
	assert_float(Stakes.ember_mult_for(db, 24)).is_equal_approx(2.0, 0.0001)
	assert_float(Stakes.ember_mult_for(db, -4)).is_equal_approx(1.0, 0.0001)


func test_multiplier_text() -> void:
	assert_str(Stakes.mult_text(1.45)).is_equal("1.45")
	assert_str(Stakes.mult_text(1.5)).is_equal("1.5")
	assert_str(Stakes.mult_text(2.0)).is_equal("2")


func test_parse_debug_argument() -> void:
	assert_dict(Stakes.parse_arg(_db(), "champions:2,thick_hides,bogus:3")).is_equal({"champions": 2, "thick_hides": 1})


func test_words_fill_their_keys() -> void:
	assert_str(Stakes.word(_db(), "points", {"points": 7})).is_equal("7 pts")
	assert_str(Stakes.word(_db(), "promise", {"need": 8})).contains("8 points")
