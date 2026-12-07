extends GdUnitTestSuite
## House Stakes on a night (design/gdd/scorecard/house-stakes.md, Detailed
## Rules): wagers are read once at run start, Veteran Nights follow the
## Veteran wagers, old saves keep their flag, and each wager's rule.


class Hp:
	extends RefCounted
	var health := Health.new()


func _db() -> GameDb:
	return VeteranTestData.db()


func _run(sel: Dictionary, gate_open: bool = true, options: Dictionary = {}) -> RunData:
	var run := RunData.new()
	run.luck = 1
	run.gold = 100
	var opts: Dictionary = {"stakes": sel}
	opts.merge(options, true)
	Stakes.begin_run(run, _db(), opts, gate_open)
	return run


func test_begin_run_stores_wagers_points_and_veteran() -> void:
	var run: RunData = _run({"champions": 1, "thick_hides": 2})
	assert_dict(Stakes.active(run)).is_equal({"champions": 1, "thick_hides": 2})
	assert_int(Stakes.points(run)).is_equal(4)
	assert_bool(bool(run.run_flags[VeteranGate.RUN_FLAG])).is_true()
	assert_bool(VeteranGate.run_is_veteran(run, false)).is_true()
	assert_bool(Stakes.champions_on(run, false)).is_true()
	assert_bool(Stakes.boss_forms_on(run, false)).is_false()


func test_open_gate_alone_is_not_a_veteran_night() -> void:
	var run: RunData = _run({})
	assert_bool(VeteranGate.run_is_veteran(run, false)).is_false()
	assert_bool(Stakes.champions_on(run, false)).is_false()
	assert_int(Stakes.points(run)).is_equal(0)


func test_shut_board_ignores_wagers() -> void:
	var run: RunData = _run({"champions": 1, "house_cut": 2}, false)
	assert_dict(Stakes.active(run)).is_empty()
	assert_bool(VeteranGate.run_is_veteran(run, false)).is_false()


func test_veteran_option_adds_both_veteran_wagers() -> void:
	var run: RunData = _run({"thick_hides": 1}, true, {"veteran": true})
	assert_int(Stakes.rank(run, "champions")).is_equal(1)
	assert_int(Stakes.rank(run, "boss_forms")).is_equal(1)
	assert_int(Stakes.rank(run, "thick_hides")).is_equal(1)


func test_old_save_without_stakes_keeps_its_veteran_flag() -> void:
	var run := RunData.new()
	run.run_flags[VeteranGate.RUN_FLAG] = true
	assert_bool(Stakes.champions_on(run, false)).is_true()
	assert_bool(Stakes.boss_forms_on(run, false)).is_true()
	assert_dict(Stakes.active(run)).is_empty()
	assert_int(Stakes.points(run)).is_equal(0)
	var plain := RunData.new()
	assert_bool(Stakes.champions_on(plain, false)).is_false()
	assert_bool(Stakes.champions_on(null, false)).is_false()


func test_saved_run_round_trips_its_wagers() -> void:
	var run: RunData = _run({"dear_merchants": 2})
	var back := RunData.new()
	back.from_dict(JSON.parse_string(JSON.stringify(run.to_dict())))
	assert_int(Stakes.rank(back, "dear_merchants")).is_equal(2)
	assert_int(Stakes.points(back)).is_equal(2)


func test_ill_omen_takes_the_luck_token() -> void:
	assert_int(_run({"ill_omen": 1}).luck).is_equal(0)
	assert_int(_run({}).luck).is_equal(1)


func test_thick_hides_scales_health() -> void:
	var run: RunData = _run({"thick_hides": 3})
	var a := Hp.new()
	a.health.set_max(100)
	a.health.hp = 100
	Stakes.toughen([a, null], run, _db())
	assert_int(a.health.max_hp).is_equal(130)
	assert_int(a.health.hp).is_equal(130)
	assert_int(Stakes.hp_for(7, 1.1)).is_equal(8)
	assert_int(Stakes.hp_for(0, 1.3)).is_equal(1)


func test_dear_merchants_prices() -> void:
	var db: GameDb = _db()
	assert_int(Stakes.merchant_price(_run({"dear_merchants": 1}), db, 100)).is_equal(115)
	assert_int(Stakes.merchant_price(_run({"dear_merchants": 2}), db, 100)).is_equal(130)
	assert_int(Stakes.merchant_price(_run({}), db, 100)).is_equal(100)
	assert_array(Array(Stakes.price_note(_run({"dear_merchants": 1}), db))).contains_exactly(["Stakes +15%"])
	assert_int(Stakes.price_note(_run({}), db).size()).is_equal(0)


func test_thin_broth_rest_share() -> void:
	assert_float(Stakes.rest_pct(_run({"thin_broth": 1}), _db(), 0.3)).is_equal_approx(0.225, 0.0001)
	assert_float(Stakes.rest_pct(_run({"thin_broth": 2}), _db(), 0.3)).is_equal_approx(0.15, 0.0001)
	assert_float(Stakes.rest_pct(_run({}), _db(), 0.3)).is_equal_approx(0.3, 0.0001)


func test_lean_purses_enemy_gold() -> void:
	assert_int(Stakes.enemy_gold(_run({"lean_purses": 1}), _db(), 10)).is_equal(8)
	assert_int(Stakes.enemy_gold(_run({"lean_purses": 2}), _db(), 7)).is_equal(4)
	assert_int(Stakes.enemy_gold(_run({}), _db(), 7)).is_equal(7)


func test_cold_hearths_map_option() -> void:
	assert_int(int(Stakes.map_options(_run({"fewer_hearths": 1}), _db())["fewer_hearths"])).is_equal(1)
	assert_int(int(Stakes.map_options(_run({"fewer_hearths": 2}), _db())["fewer_hearths"])).is_equal(2)
	assert_int(int(Stakes.map_options(_run({}), _db())["fewer_hearths"])).is_equal(0)


func test_house_cut_takes_its_share_and_tells_the_player() -> void:
	var run: RunData = _run({"house_cut": 2})
	run.gold = 175
	var told: Array = []
	var took: int = Stakes.house_cut(run, _db(), func(sig: StringName, args: Array) -> void: told.append([sig, args]))
	assert_int(took).is_equal(35)
	assert_int(run.gold).is_equal(140)
	assert_int(int(run.run_stats[Stakes.STAT_CUT])).is_equal(35)
	assert_int(told.size()).is_equal(1)
	assert_str(str(told[0][1][0])).contains("35 gold")
	var none: RunData = _run({})
	none.gold = 175
	assert_int(Stakes.house_cut(none, _db())).is_equal(0)
	assert_int(none.gold).is_equal(175)
	assert_int(Stakes.cut_for(9, 0.1)).is_equal(0)
	assert_int(Stakes.cut_for(-5, 0.2)).is_equal(0)


func test_embers_scale_with_points() -> void:
	var run: RunData = _run({"champions": 2, "boss_forms": 1, "thick_hides": 2})
	assert_int(Stakes.points(run)).is_equal(9)
	assert_int(Stakes.scale_embers(run, _db(), 100)).is_equal(145)
	assert_int(int(run.run_stats[Stakes.STAT_BONUS])).is_equal(45)
	assert_int(Stakes.scale_embers(_run({}), _db(), 100)).is_equal(100)


func test_bold_win_counts_two_hands() -> void:
	var db: GameDb = _db()
	assert_int(Stakes.double_hand_points(db)).is_equal(8)
	assert_int(Stakes.hands_for_win(_run({"champions": 2, "boss_forms": 1, "ill_omen": 1}), db)).is_equal(2)
	assert_int(Stakes.hands_for_win(_run({"champions": 2, "boss_forms": 1}), db)).is_equal(1)
	assert_int(Stakes.hands_for_win(_run({}), db)).is_equal(1)
