extends GdUnitTestSuite
## Dice tray (d20-resolution.md R14; design/gdd/scorecard/dice-tray.md):
## determinism, distribution, pity, Luck rerolls, saves and the off switch.

const SEED: int = 4815162342
## Naturals, dice counts, crit and fumble flags of the first 40 attack rolls
## for SEED with crit_min 19 and advantage cycling 0, 0, +1, 0, -1, captured
## from D20 before the tray existed (2026-12-07). tray off must match it.
const GOLDEN: Array = [[3,1,false,false],[18,1,false,false],[11,2,false,false],[18,1,false,false],[6,2,false,false],[16,1,false,false],[5,1,false,false],[6,2,false,false],[18,1,false,false],[4,2,false,false],[13,1,false,false],[19,1,true,false],[7,2,false,false],[13,1,false,false],[3,2,false,false],[8,1,false,false],[3,1,false,false],[9,2,false,false],[3,1,false,false],[7,2,false,false],[1,1,false,true],[5,1,false,false],[10,2,false,false],[3,1,false,false],[4,2,false,false],[2,1,false,false],[3,1,false,false],[13,2,false,false],[5,1,false,false],[3,2,false,false],[3,1,false,false],[10,1,false,false],[8,2,false,false],[17,1,false,false],[4,2,false,false],[9,1,false,false],[2,1,false,false],[13,2,false,false],[11,1,false,false],[7,2,false,false]]


func _cfg(enabled: bool = true, dice: int = 1) -> Dictionary:
	var c: Dictionary = CombatTestData.d20_balance()
	c["tray"] = {"enabled": enabled, "dice": dice, "max_dice": 2, "luck_cost": 1}
	return c


func _streams(seed_value: int = SEED) -> RngStreams:
	var s := RngStreams.new()
	s.begin_run(seed_value)
	return s


func _d20(streams: RngStreams, cfg: Dictionary, store: Dictionary, tray: bool) -> D20:
	var d := D20.new(streams)
	d.configure(cfg)
	d.use_pity_store(store)
	if tray:
		d.use_tray(DiceTray.new(streams, cfg, store))
	return d


func test_tray_off_matches_the_pre_tray_rolls_exactly() -> void:
	for cfg: Dictionary in [{}, _cfg(false)]:
		var s := _streams()
		var d := D20.new(s)
		d.configure(cfg)
		# A bound but disabled tray must change nothing either.
		d.use_tray(DiceTray.new(s, cfg, {}))
		for i: int in GOLDEN.size():
			var adv: int = [0, 0, 1, 0, -1][i % 5]
			var r: RollResult = d.roll_attack({"crit_min": 19, "advantage": adv})
			var g: Array = GOLDEN[i]
			assert_int(r.natural).is_equal(int(g[0]))
			assert_int(r.dice.size()).is_equal(int(g[1]))
			assert_bool(r.is_crit).is_equal(bool(g[2]))
			assert_bool(r.is_fumble).is_equal(bool(g[3]))
			assert_bool(r.from_tray).is_false()


func test_without_advantage_the_tray_rolls_the_same_naturals_as_no_tray() -> void:
	var cfg: Dictionary = _cfg()
	var plain := _d20(_streams(), cfg, {}, false)
	var trayed := _d20(_streams(), cfg, {}, true)
	for i: int in 3000:
		var a: RollResult = plain.roll_attack({"crit_min": 20})
		var b: RollResult = trayed.roll_attack({"crit_min": 20})
		assert_int(b.natural).is_equal(a.natural)
		assert_bool(b.from_tray).is_true()


func test_the_shown_die_is_the_one_used() -> void:
	var cfg: Dictionary = _cfg()
	var store: Dictionary = {}
	var s := _streams()
	var d := _d20(s, cfg, store, true)
	for i: int in 500:
		var shown: int = d.tray.front()
		var r: RollResult = d.roll_attack({"crit_min": 20})
		assert_int(r.tray_natural).is_equal(shown)
		assert_int(r.dice[0]).is_equal(shown)
		if not r.pity_redrawn:
			assert_int(r.natural).is_equal(shown)


func test_same_seed_same_tray() -> void:
	var a := DiceTray.new(_streams(77), _cfg(true, 2), {})
	var b := DiceTray.new(_streams(77), _cfg(true, 2), {})
	for i: int in 200:
		assert_array(a.dice()).is_equal(b.dice())
		assert_int(a.take()).is_equal(b.take())


func test_long_run_crit_and_fumble_rates_with_the_tray() -> void:
	var d := _d20(_streams(), _cfg(), {}, true)
	var n: int = 100000
	var fumbles: int = 0
	var twenties: int = 0
	var doubles: int = 0
	var prev: int = 0
	for i: int in n:
		var r: RollResult = d.roll_attack({"crit_min": 20})
		if r.is_fumble:
			fumbles += 1
			if prev == 1:
				doubles += 1
		if r.is_crit:
			twenties += 1
		prev = r.natural
	assert_int(doubles).is_equal(0)
	# Pity: f = 1/21; a 20 is 1/20 after a normal roll and 1/19 after a 1.
	var f: float = 1.0 / 21.0
	assert_float(float(fumbles) / n).is_equal_approx(f, 0.002)
	assert_float(float(twenties) / n).is_equal_approx((1.0 - f) / 20.0 + f / 19.0, 0.002)


func test_advantage_applies_when_the_die_is_used() -> void:
	var d := _d20(_streams(), _cfg(), {}, true)
	for i: int in 300:
		var shown: int = d.tray.front()
		var r: RollResult = d.roll_attack({"crit_min": 20, "advantage": 1 if i % 2 == 0 else -1})
		if r.pity_redrawn:
			continue
		assert_int(r.dice.size()).is_equal(2)
		assert_int(r.dice[0]).is_equal(shown)
		var want: int = maxi(r.dice[0], r.dice[1]) if i % 2 == 0 else mini(r.dice[0], r.dice[1])
		assert_int(r.natural).is_equal(want)


func test_crit_range_applies_at_use_time() -> void:
	var d := _d20(_streams(), _cfg(), {}, true)
	d.tray.set_dice([18])
	var r: RollResult = d.roll_attack({"crit_min": 18})
	assert_int(r.natural).is_equal(18)
	assert_bool(r.is_crit).is_true()
	d.tray.set_dice([18])
	assert_bool(d.roll_attack({"crit_min": 20}).is_crit).is_false()


func test_fill_pity_never_shows_a_one_after_a_one() -> void:
	var store: Dictionary = {}
	var tray := DiceTray.new(_streams(), _cfg(true, 2), store)
	for i: int in 20000:
		var q: Array[int] = tray.dice()
		assert_bool(q[0] == 1 and q[1] == 1).is_false()
		tray.take()


func test_pity_still_redraws_at_use_time() -> void:
	var store: Dictionary = {}
	var d := _d20(_streams(), _cfg(), store, true)
	d.tray.set_dice([1])
	d.last_attack_natural = 1
	var r: RollResult = d.roll_attack({"crit_min": 20})
	assert_bool(r.pity_redrawn).is_true()
	assert_int(r.natural).is_not_equal(1)
	assert_int(r.tray_natural).is_equal(1)


func test_loaded_die_fumbles_on_two_and_pity_covers_it() -> void:
	var d := _d20(_streams(), _cfg(), {}, true)
	d.tray.set_dice([2])
	var r: RollResult = d.roll_attack({"crit_min": 18, "fumble_max": 2})
	assert_bool(r.is_fumble).is_true()
	assert_int(d.tray.fumble_max).is_equal(2)
	for i: int in 2000:
		var shown: Array[int] = d.tray.dice()
		var prev_fumble: bool = d.last_attack_natural <= 2
		var r2: RollResult = d.roll_attack({"crit_min": 18, "fumble_max": 2})
		if prev_fumble:
			assert_bool(r2.is_fumble).is_false()
		assert_int(shown.size()).is_equal(1)


func test_combat_mods_fumble_max_reaches_the_attack_mods() -> void:
	var m: Dictionary = RollModifiers.attack_mods({"fumble_max": 2, "crit_range_bonus": 2}, 0, CombatTestData.d20_balance())
	assert_int(int(m["fumble_max"])).is_equal(2)
	assert_int(int(RollModifiers.attack_mods({}, 0, CombatTestData.d20_balance())["fumble_max"])).is_equal(1)


func test_luck_reroll_spends_one_and_redraws_the_front() -> void:
	var run := RunData.new()
	run.luck = 2
	var tray := DiceTray.new(_streams(), _cfg(), run.pity)
	var before: int = tray.front()
	var seen_change: bool = false
	for i: int in 2:
		assert_bool(tray.spend_luck(run)).is_true()
		if tray.front() != before:
			seen_change = true
	assert_int(run.luck).is_equal(0)
	assert_int(int(run.run_stats[DiceTray.STAT_LUCK])).is_equal(2)
	assert_bool(seen_change).is_true()
	var held: int = tray.front()
	assert_bool(tray.spend_luck(run)).is_false()
	assert_int(tray.front()).is_equal(held)
	assert_int(run.luck).is_equal(0)


func test_luck_reroll_respects_pity() -> void:
	var run := RunData.new()
	var tray := DiceTray.new(_streams(), _cfg(true, 2), run.pity)
	for i: int in 3000:
		run.pity[D20.PITY_KEY] = 1
		tray.reroll_front()
		assert_int(tray.front()).is_not_equal(1)
	for i: int in 3000:
		run.pity[D20.PITY_KEY] = 9
		tray.set_dice([5, 1])
		tray.reroll_front()
		assert_int(tray.front()).is_not_equal(1)


func test_luck_reroll_emits_luck_and_use_emits_used() -> void:
	var run := RunData.new()
	run.luck = 1
	var tray := DiceTray.new(_streams(), _cfg(), run.pity)
	tray.dice()
	var reasons: Array[StringName] = []
	tray.changed.connect(func(reason: StringName) -> void: reasons.append(reason))
	tray.spend_luck(run)
	tray.take()
	assert_array(reasons).is_equal([DiceTray.REASON_LUCK, DiceTray.REASON_USED])


func test_two_dice_show_and_advance_in_order() -> void:
	var tray := DiceTray.new(_streams(), _cfg(true, 2), {})
	var q: Array[int] = tray.dice()
	assert_int(q.size()).is_equal(2)
	assert_int(tray.take()).is_equal(q[0])
	assert_int(tray.front()).is_equal(q[1])
	assert_int(tray.dice().size()).is_equal(2)


func test_dice_count_is_clamped() -> void:
	assert_int(DiceTray.size_of(_cfg(true, 5))).is_equal(2)
	assert_int(DiceTray.size_of(_cfg(true, 0))).is_equal(1)
	assert_int(DiceTray.size_of({})).is_equal(1)


func test_inactive_without_a_run_seed_or_when_off() -> void:
	assert_bool(DiceTray.new(RngStreams.new(), _cfg(), {}).is_active()).is_false()
	assert_bool(DiceTray.new(_streams(), _cfg(false), {}).is_active()).is_false()
	assert_bool(DiceTray.new(_streams(), {}, {}).is_active()).is_false()
	var off := DiceTray.new(_streams(), _cfg(false), {})
	assert_array(off.dice()).is_empty()
	assert_int(off.take()).is_equal(0)


func test_queue_saves_with_the_run_and_reload_never_rerolls() -> void:
	var run := RunData.new()
	run.run_seed = SEED
	var tray := DiceTray.new(_streams(), _cfg(true, 2), run.pity)
	var shown: Array[int] = tray.dice()
	var loaded := RunData.new()
	loaded.from_dict(JSON.parse_string(JSON.stringify(run.to_dict())))
	var again := DiceTray.new(_streams(999), _cfg(true, 2), loaded.pity)
	assert_array(again.dice()).is_equal(shown)


func test_an_old_save_without_a_tray_fills_a_fresh_one() -> void:
	var run := RunData.new()
	var d: Dictionary = run.to_dict()
	(d["pity"] as Dictionary).erase(DiceTray.STORE_KEY)
	d.erase("pity")
	var loaded := RunData.new()
	loaded.from_dict(d)
	var tray := DiceTray.new(_streams(), _cfg(), loaded.pity)
	assert_int(tray.dice().size()).is_equal(1)
	assert_int(tray.front()).is_between(1, 20)


func test_corrupt_stored_queue_is_cleaned() -> void:
	var store: Dictionary = {DiceTray.STORE_KEY: ["x", 0, 25, 7, 8, 9]}
	var tray := DiceTray.new(_streams(), _cfg(true, 2), store)
	assert_array(tray.dice()).is_equal([7, 8])


func test_relic_reroll_is_fresh_and_leaves_the_tray_alone() -> void:
	var d := _d20(_streams(), _cfg(), {}, true)
	d.tray.set_dice([1])
	var first: RollResult = d.roll_attack({"crit_min": 20})
	assert_bool(first.is_fumble).is_true()
	var waiting: int = d.tray.front()
	var again: RollResult = d.reroll_attack({"crit_min": 20}, first)
	assert_bool(again.rerolled).is_true()
	assert_bool(again.from_tray).is_false()
	assert_int(d.tray.front()).is_equal(waiting)
