extends GdUnitTestSuite
## PowerReadout (design/gdd/build-progression.md A5): hits per kill on
## ordinary enemies per act, the night-ends line, and the one-blow rule.


func _act(flags: Dictionary, act: int, hits: int, kills: int) -> void:
	for i: int in hits:
		PowerReadout.record(flags, act, i < kills)


func test_hits_per_kill_needs_enough_kills() -> void:
	var flags: Dictionary = {}
	_act(flags, 1, 20, 5)
	_act(flags, 2, 8, 4)
	var hpk: Dictionary = PowerReadout.hits_per_kill(flags)
	assert_float(float(hpk[1])).is_equal_approx(4.0, 0.0001)
	assert_bool(hpk.has(2)).is_false()


func test_line_compares_first_and_last_acts() -> void:
	var flags: Dictionary = {}
	_act(flags, 1, 20, 5)
	_act(flags, 2, 15, 5)
	_act(flags, 3, 8, 5)
	var snap: Dictionary = PowerReadout.snapshot(flags)
	var text: String = PowerReadout.line_value(snap, "Act {first} {first_n}, Act {last} {last_n}", func(n: int) -> String: return ["", "I", "II", "III"][n])
	assert_str(text).is_equal("Act I 4.0, Act III 1.6")


func test_no_line_with_one_act() -> void:
	var flags: Dictionary = {}
	_act(flags, 1, 20, 5)
	assert_str(PowerReadout.line_value(PowerReadout.snapshot(flags), "{first}", func(n: int) -> String: return str(n))).is_empty()


func test_overkill_only_for_a_one_blow_kill_from_full() -> void:
	assert_bool(PowerReadout.is_overkill(40, 30, 30)).is_true()
	assert_bool(PowerReadout.is_overkill(40, 20, 30)).is_false()
	assert_bool(PowerReadout.is_overkill(20, 30, 30)).is_false()
