extends GdUnitTestSuite
## Fumble modes (d20-resolution.md R4, combat.md R5; design/gdd/scorecard/
## dice-tray.md): stagger keeps the old fumble, glance lands a glancing blow.

const GLANCE: Dictionary = {"damage_mult": 0.5, "knock_mult": 0.0, "poise_mult": 0.5, "hit_stop_mult": 0.5, "shake_mult": 0.0, "text": "Glancing blow"}


func _cfg(mode: String) -> Dictionary:
	var c: Dictionary = CombatTestData.d20_balance()
	if not mode.is_empty():
		c["fumble_mode"] = mode
	c["glance"] = GLANCE.duplicate()
	return c


func _db(mode: String) -> GameDb:
	var combat: Dictionary = CombatTestData.combat_balance()
	return DataFactory.db({
		"balance/combat.json": DataFactory.balance_file("combat", combat),
		"balance/d20.json": DataFactory.balance_file("d20", _cfg(mode)),
	})


func _roll(natural: int, fumble: bool, crit: bool = false) -> RollResult:
	var r := RollResult.new()
	r.kind = &"attack"
	r.natural = natural
	r.is_fumble = fumble
	r.is_crit = crit
	r.dice = [natural]
	return r


func test_mode_defaults_to_stagger_and_reads_glance() -> void:
	assert_str(String(FumbleRules.mode({}))).is_equal("stagger")
	assert_str(String(FumbleRules.mode({"fumble_mode": "nonsense"}))).is_equal("stagger")
	assert_str(String(FumbleRules.mode(_cfg("glance")))).is_equal("glance")


func test_glance_keeps_the_roll_a_fumble_but_not_the_hit() -> void:
	var r := _roll(1, true)
	var hit := HitInfo.new()
	FumbleRules.mark_hit(hit, r, _cfg("glance"))
	assert_bool(r.is_fumble).is_true()
	assert_bool(hit.is_fumble).is_false()
	assert_bool(hit.is_glance).is_true()


func test_stagger_mode_keeps_the_old_fumble_hit() -> void:
	var hit := HitInfo.new()
	FumbleRules.mark_hit(hit, _roll(1, true), _cfg("stagger"))
	assert_bool(hit.is_fumble).is_true()
	assert_bool(hit.is_glance).is_false()


func test_normal_roll_is_neither() -> void:
	var hit := HitInfo.new()
	FumbleRules.mark_hit(hit, _roll(12, false), _cfg("glance"))
	assert_bool(hit.is_fumble).is_false()
	assert_bool(hit.is_glance).is_false()


func test_damage_factor_per_mode_and_full_damage_perks() -> void:
	var r := _roll(1, true)
	assert_float(FumbleRules.damage_mult(r, {}, _cfg("stagger"))).is_equal(0.5)
	assert_float(FumbleRules.damage_mult(r, {}, _cfg("glance"))).is_equal(0.5)
	var g: Dictionary = _cfg("glance")
	g["glance"]["damage_mult"] = 0.75
	assert_float(FumbleRules.damage_mult(r, {}, g)).is_equal(0.75)
	# Graceful Recovery and Steady Grip (fumble_full_damage) in both modes.
	assert_float(FumbleRules.damage_mult(r, {"fumble_full_damage": true}, _cfg("stagger"))).is_equal(1.0)
	assert_float(FumbleRules.damage_mult(r, {"fumble_full_damage": true}, g)).is_equal(1.0)
	assert_float(FumbleRules.damage_mult(r, {"fumble_full_damage": false}, g)).is_equal(0.75)


func test_damage_calc_applies_the_mode() -> void:
	var calc := DamageCalc.new(_db("glance"))
	var r := _roll(1, true)
	assert_float(calc.roll_factor(r, {})).is_equal(0.5)
	assert_float(calc.knock_factor(r)).is_equal(0.0)
	# Poise: a glance keeps half (the foe can still flinch); the old fumble none.
	assert_float(calc.poise_points(20.0, false, r)).is_equal(10.0)
	assert_float(calc.poise_points(20.0, true, r)).is_equal(15.0)
	var old := DamageCalc.new(_db("stagger"))
	assert_float(old.poise_points(20.0, false, r)).is_equal(0.0)
	assert_float(old.knock_factor(r)).is_equal(0.0)


func test_glance_feel_is_softer_than_a_hit_and_never_zooms() -> void:
	var fb := HitFeedback.new(_db("glance"), null)
	var hit := HitInfo.new()
	hit.hit_stop_s = 0.08
	hit.shake = 3.0
	hit.roll = _roll(1, true)
	FumbleRules.mark_hit(hit, hit.roll, _cfg("glance"))
	hit.tags = [&"heavy"]
	assert_float(fb.stop_for(hit)).is_equal_approx(0.04, 0.0001)
	assert_float(fb.shake_for(hit)).is_equal(0.0)
	assert_bool(fb.wants_zoom_punch(hit)).is_false()
	assert_str(String(HitFeedback.moment_kind(hit))).is_equal(String(NaturalMoment.NAT1))
	assert_str(String(HitFeedback.spark_style(hit))).is_equal(String(HitFeedback.STYLE_NAT1))


func test_old_fumble_feel_unchanged() -> void:
	var fb := HitFeedback.new(_db("stagger"), null)
	var hit := HitInfo.new()
	hit.hit_stop_s = 0.08
	hit.shake = 3.0
	hit.roll = _roll(1, true)
	FumbleRules.mark_hit(hit, hit.roll, _cfg("stagger"))
	assert_float(fb.stop_for(hit)).is_equal(0.0)
	assert_float(fb.shake_for(hit)).is_equal(0.0)


func test_roll_text_names_the_glance() -> void:
	var r := _roll(1, true)
	assert_str(HitFeedback.roll_text(r)).is_equal("Fumble...")
	assert_str(HitFeedback.roll_text(r, FumbleRules.glance_text(_cfg("glance")))).is_equal("Glancing blow")
	assert_str(HitFeedback.roll_text(_roll(20, false, true), "Glancing blow")).is_equal("NAT 20! CRIT")


func test_poise_share_by_mode() -> void:
	var r := _roll(1, true)
	assert_float(FumbleRules.poise_mult(r, _cfg("glance"))).is_equal(0.5)
	assert_float(FumbleRules.poise_mult(r, _cfg("stagger"))).is_equal(0.0)
	assert_float(FumbleRules.poise_mult(_roll(9, false), _cfg("glance"))).is_equal(0.0)


func test_burst_reach_and_hit() -> void:
	assert_bool(FumbleBurst.in_reach(Vector2.ZERO, Vector2(96, 0), 96.0)).is_true()
	assert_bool(FumbleBurst.in_reach(Vector2.ZERO, Vector2(97, 0), 96.0)).is_false()
	var h: HitInfo = FumbleBurst.hit(null, 26)
	assert_int(h.damage).is_equal(26)
	assert_bool(h.can_stagger).is_false()
	assert_bool(h.has_tag(FumbleBurst.TAG)).is_true()
	assert_object(h.roll).is_null()
