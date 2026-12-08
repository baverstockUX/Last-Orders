extends GdUnitTestSuite
## Assist: the Gentle Nights formulas (gentle-nights.md Formulas).


func _a(settings: Dictionary, state: Dictionary = {}) -> Assist:
	return Assist.new(settings, state, AssistFixture.cfg())


func test_neutral_settings_change_nothing() -> void:
	var a: Assist = _a(Assist.neutral(AssistFixture.cfg()))
	assert_bool(a.is_on()).is_false()
	assert_float(a.damage_taken_mult()).is_equal(1.0)
	assert_float(a.telegraph_mult()).is_equal(1.0)
	assert_int(a.starting_luck()).is_equal(0)
	assert_float(a.steadying_resist()).is_equal(0.0)
	assert_float(a.time_scale()).is_equal(1.0)
	assert_int(a.scale_damage(17)).is_equal(17)


func test_empty_settings_are_neutral() -> void:
	var a: Assist = _a({})
	assert_bool(a.is_on()).is_false()
	assert_int(a.scale_damage(9)).is_equal(9)


func test_damage_taken_steps() -> void:
	for pair: Array in [[80, 16], [60, 12], [40, 8]]:
		var a: Assist = _a({Assist.KEY_DAMAGE: pair[0]})
		assert_int(a.scale_damage(20)).is_equal(pair[1])
		assert_bool(a.is_on()).is_true()


func test_damage_never_drops_below_one_and_zero_passes_through() -> void:
	var a: Assist = _a({Assist.KEY_DAMAGE: 40})
	assert_int(a.scale_damage(1)).is_equal(1)
	assert_int(a.scale_damage(0)).is_equal(0)


func test_illegal_damage_value_counts_as_neutral() -> void:
	assert_int(_a({Assist.KEY_DAMAGE: 5}).scale_damage(20)).is_equal(20)
	assert_bool(_a({Assist.KEY_DAMAGE: 5}).is_on()).is_false()


func test_tells_only_ever_get_longer() -> void:
	assert_float(_a({Assist.KEY_TELL: 125}).telegraph_mult()).is_equal_approx(1.25, 0.0001)
	assert_float(_a({Assist.KEY_TELL: 150}).telegraph_mult()).is_equal_approx(1.5, 0.0001)
	assert_float(_a({Assist.KEY_TELL: 50}).telegraph_mult()).is_equal(1.0)


func test_starting_luck() -> void:
	assert_int(_a({Assist.KEY_LUCK: 2}).starting_luck()).is_equal(2)
	assert_int(_a({Assist.KEY_LUCK: 9}).starting_luck()).is_equal(0)


func test_steadying_counts_falls_up_to_the_cap() -> void:
	var on := {Assist.KEY_STEADYING: true}
	assert_float(_a(on, {Assist.STEADYING_FALLS: 3}).steadying_resist()).is_equal_approx(3 * AssistFixture.STEADY_PER_FALL / 100.0, 0.0001)
	assert_int(_a(on, {Assist.STEADYING_FALLS: 50}).steadying_pct()).is_equal(AssistFixture.STEADY_CAP)
	assert_float(_a({}, {Assist.STEADYING_FALLS: 3}).steadying_resist()).is_equal(0.0)
	assert_int(_a({}, {Assist.STEADYING_FALLS: 3}).steadying_pct()).is_equal(6)


func test_damage_and_steadying_multiply() -> void:
	var a: Assist = _a({Assist.KEY_DAMAGE: 60, Assist.KEY_STEADYING: true}, {Assist.STEADYING_FALLS: 5})
	assert_float(a.damage_taken_mult()).is_equal_approx(0.6 * 0.9, 0.0001)
	assert_int(a.scale_damage(50)).is_equal(27)


func test_master_values_preset_and_neutral() -> void:
	var on: Dictionary = Assist.master_values(AssistFixture.cfg(), true)
	assert_int(int(on[Assist.KEY_DAMAGE])).is_equal(60)
	assert_int(int(on[Assist.KEY_TELL])).is_equal(125)
	assert_int(int(on[Assist.KEY_LUCK])).is_equal(1)
	assert_bool(on[Assist.KEY_STEADYING]).is_true()
	assert_bool(on[Assist.KEY_GENTLE]).is_true()
	var off: Dictionary = Assist.master_values(AssistFixture.cfg(), false)
	assert_bool(Assist.any_help(off, AssistFixture.cfg())).is_false()
	assert_bool(off[Assist.KEY_GENTLE]).is_false()


func test_setting_specs_follow_the_data() -> void:
	var cfg: Dictionary = AssistFixture.cfg()
	(cfg["options"] as Dictionary)["assist_luck"] = [[0, "None"], [3, "+3"]]
	var specs: Array[Dictionary] = Assist.setting_specs(cfg)
	assert_int(specs.size()).is_equal(Assist.KEYS.size())
	for s: Dictionary in specs:
		if s["key"] == Assist.KEY_LUCK:
			assert_int((s["options"] as Array).size()).is_equal(2)
		assert_str(String(s["tab"])).is_equal("assist")


func test_missing_config_falls_back() -> void:
	var a := Assist.new({Assist.KEY_DAMAGE: 60}, {}, {})
	assert_int(a.scale_damage(10)).is_equal(6)
