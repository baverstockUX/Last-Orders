extends GdUnitTestSuite
## Event outcomes on the page (polish A p3): the stamp for each tier, what
## each log line is about, and the order and timing of the sequence.

const CFG: Dictionary = {"stamp_s": 0.2, "stamp_hold_s": 0.3, "line_step_s": 0.4, "reduced_step_s": 0.1}


func test_checks_are_stamped_passed_or_failed() -> void:
	for tier: String in ["great", "success"]:
		var s: Dictionary = EventOutcomeLines.stamp_for(tier)
		assert_str(s["text"]).is_equal("PASSED")
		assert_bool(s["pass"]).is_true()
		assert_bool(s["seal"]).is_false()
		assert_str(s["cue"]).is_equal("event_stamp_pass")
	for tier: String in ["failure", "fumble"]:
		var s: Dictionary = EventOutcomeLines.stamp_for(tier)
		assert_str(s["text"]).is_equal("FAILED")
		assert_bool(s["pass"]).is_false()
		assert_str(s["cue"]).is_equal("event_stamp_fail")


func test_a_certain_choice_gets_a_plain_seal_and_a_reloaded_page_none() -> void:
	var s: Dictionary = EventOutcomeLines.stamp_for("result")
	assert_bool(s["seal"]).is_true()
	assert_str(s["text"]).is_equal("")
	assert_bool(EventOutcomeLines.stamp_for("").is_empty()).is_true()
	assert_bool(EventOutcomeLines.stamp_for("nonsense").is_empty()).is_true()


func test_parse_counts_gold_hp_luck_xp_and_embers() -> void:
	var cases: Dictionary = {
		"+45 gold": ["gold", 45, "coin", true], "-30 gold": ["gold", -30, "coin", true],
		"+36 HP": ["hp", 36, "heart", true], "-12 HP": ["hp", -12, "heart_cracked", true],
		"+1 Luck": ["luck", 1, "luck", true], "-1 Luck": ["luck", -1, "luck", true],
		"+20 XP": ["xp", 20, "star", false], "-20 max HP": ["max_hp", -20, "heart_cracked", false],
		"+3 Embers": ["embers", 3, "ember", false],
	}
	for text: String in cases:
		var p: Dictionary = EventOutcomeLines.parse(text)
		var want: Array = cases[text]
		assert_str(p["stat"]).override_failure_message(text).is_equal(want[0])
		assert_int(p["amount"]).override_failure_message(text).is_equal(want[1])
		assert_str(p["icon"]).override_failure_message(text).is_equal(want[2])
		assert_bool(p["fly"]).override_failure_message(text).is_equal(want[3])
		assert_str(p["text"]).is_equal(text)


func test_parse_names_relics_gained_and_lost() -> void:
	var gain: Dictionary = EventOutcomeLines.parse("Relic: Chipped Whetstone")
	assert_str(gain["stat"]).is_equal("relic")
	assert_str(gain["name"]).is_equal("Chipped Whetstone")
	assert_int(gain["amount"]).is_equal(1)
	assert_bool(gain["fly"]).is_false()
	assert_int(EventOutcomeLines.parse("Lost: Weighted Die")["amount"]).is_equal(-1)


func test_plain_lines_have_no_icon_and_do_not_fly() -> void:
	for text: String in ["A fight!", "Luck full", "The next door opens freely", "+1 Healing Draught", "+1 Might for this night", "New spell: Blink", "", "+", "-x gold"]:
		var p: Dictionary = EventOutcomeLines.parse(text)
		assert_str(p["stat"]).override_failure_message(text).is_equal("")
		assert_str(p["icon"]).override_failure_message(text).is_equal("")
		assert_bool(p["fly"]).is_false()
		assert_int(p["amount"]).is_equal(0)


func test_the_stamp_comes_first_then_the_lines_one_at_a_time() -> void:
	var plan: Array[Dictionary] = EventOutcomeLines.plan(["+45 gold", "-9 HP", "A fight!"], "success", CFG)
	assert_int(plan.size()).is_equal(4)
	assert_str(plan[0]["kind"]).is_equal(EventOutcomeLines.KIND_STAMP)
	assert_float(plan[0]["at"]).is_equal(0.0)
	for i: int in 3:
		var step: Dictionary = plan[i + 1]
		assert_str(step["kind"]).is_equal(EventOutcomeLines.KIND_LINE)
		assert_int(step["index"]).is_equal(i)
		assert_float(step["at"]).is_equal_approx(0.5 + 0.4 * i, 0.0001)
	assert_float(EventOutcomeLines.duration(plan)).is_equal_approx(1.3, 0.0001)


func test_no_tier_means_no_stamp_and_lines_from_zero() -> void:
	var plan: Array[Dictionary] = EventOutcomeLines.plan(["+45 gold", "+1 Luck"], "", CFG)
	assert_int(plan.size()).is_equal(2)
	assert_float(plan[0]["at"]).is_equal(0.0)
	assert_float(plan[1]["at"]).is_equal_approx(0.4, 0.0001)


func test_an_outcome_with_no_lines_is_only_its_stamp() -> void:
	var plan: Array[Dictionary] = EventOutcomeLines.plan([], "failure", CFG)
	assert_int(plan.size()).is_equal(1)
	assert_str(plan[0]["text"]).is_equal("FAILED")
	assert_float(EventOutcomeLines.duration(plan)).is_equal(0.0)
	assert_bool(EventOutcomeLines.plan([], "", CFG).is_empty()).is_true()


func test_reduce_motion_flies_nothing_and_steps_faster() -> void:
	var plan: Array[Dictionary] = EventOutcomeLines.plan(["+45 gold", "-9 HP"], "success", CFG, true)
	for step: Dictionary in plan:
		if step["kind"] == EventOutcomeLines.KIND_LINE:
			assert_bool(step["fly"]).is_false()
	assert_float(float(plan[2]["at"]) - float(plan[1]["at"])).is_equal_approx(0.1, 0.0001)


func test_missing_or_negative_timing_falls_back_and_never_runs_backwards() -> void:
	var plan: Array[Dictionary] = EventOutcomeLines.plan(["+1 gold", "+2 gold"], "success", {})
	assert_float(plan[1]["at"]).is_equal_approx(0.43, 0.0001)
	assert_float(plan[2]["at"]).is_equal_approx(0.78, 0.0001)
	var odd: Array[Dictionary] = EventOutcomeLines.plan(["+1 gold", "+2 gold"], "success", {"stamp_s": -1.0, "stamp_hold_s": -1.0, "line_step_s": -5.0})
	assert_float(odd[1]["at"]).is_equal(0.0)
	assert_float(odd[2]["at"]).is_greater_equal(float(odd[1]["at"]))


func test_tick_values_run_from_old_to_new_and_end_exactly() -> void:
	assert_int(EventOutcomeLines.tick_value(140, 185, 0, 6)).is_equal(140)
	assert_int(EventOutcomeLines.tick_value(140, 185, 6, 6)).is_equal(185)
	assert_int(EventOutcomeLines.tick_value(84, 72, 3, 6)).is_equal(78)
	assert_int(EventOutcomeLines.tick_value(84, 72, 99, 6)).is_equal(72)
	assert_int(EventOutcomeLines.tick_value(5, 9, 1, 0)).is_equal(9)
	var last: int = 140
	for i: int in range(1, 7):
		var v: int = EventOutcomeLines.tick_value(140, 185, i, 6)
		assert_int(v).is_greater_equal(last)
		last = v


func test_ui_json_carries_the_outcome_timing() -> void:
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/ui.json"))
	var cfg: Dictionary = doc["ui"]["events"]["outcome"]
	for key: String in ["stamp_s", "stamp_hold_s", "line_step_s", "fly_s", "fly_arc_px", "fly_steps", "tick_s", "tick_steps", "reduced_step_s", "reduced_fade_s"]:
		assert_bool(cfg.has(key)).override_failure_message(key).is_true()
		assert_float(float(cfg[key])).is_greater(0.0)
