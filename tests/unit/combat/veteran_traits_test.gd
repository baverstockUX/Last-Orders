extends GdUnitTestSuite
## Weapon traits of the Veteran weapons and the Hedgecraft spell cost
## (veterans-and-classes.md rules 7 and 8, Formulas).


func _calc(floor_v: float = 0.5) -> DamageCalc:
	var db: GameDb = DataFactory.db({"balance/combat.json": DataFactory.balance_file("combat", {
		"spell_cost_step": 0.2, "spell_cost_floor": floor_v})})
	return DamageCalc.new(db)


func test_chop_every_third_hit() -> void:
	var got: Array[int] = []
	for i: int in range(1, 7):
		got.append(DamageCalc.chop_damage(i, 3, 0.5, 20))
	assert_array(got).is_equal([20, 20, 30, 20, 20, 30])
	assert_int(DamageCalc.chop_damage(3, 0, 0.5, 20)).is_equal(20)


func test_flail_ignores_half_the_poise_threshold() -> void:
	assert_float(DamageCalc.poise_through(15.0, 0.5)).is_equal(30.0)
	assert_float(DamageCalc.poise_through(15.0, 1.0)).is_equal(15.0)


func test_hedgecraft_cost_formula() -> void:
	var c: DamageCalc = _calc()
	# max(cost_floor, round(cost x (1 - 0.15))): Firebolt 25 -> 21, Frost Nova 40 -> 34.
	assert_int(c.class_spell_cost(25, c.spell_cost(25), -15)).is_equal(21)
	assert_int(c.class_spell_cost(40, c.spell_cost(40), -15)).is_equal(34)
	assert_int(c.class_spell_cost(25, c.spell_cost(25), 0)).is_equal(25)


func test_hedgecraft_never_goes_below_the_floor() -> void:
	var c: DamageCalc = _calc()
	# Two Arcane Echo stacks already sit on the 50% floor (13 of 25); the
	# reduction cannot push below ceil(25 x 0.5) = 13.
	var echoed: int = c.spell_cost(25, 3)
	assert_int(echoed).is_equal(13)
	assert_int(c.class_spell_cost(25, echoed, -15)).is_equal(13)
	assert_int(c.class_spell_cost(40, c.spell_cost(40, 1), -15)).is_equal(27)


func test_combat_mods_carry_the_run_modifiers() -> void:
	var run := RunData.new()
	run.run_flags["mod.kill_mana"] = {"value": 5, "act": 0, "uses": 0}
	run.run_flags["mod.spell_cost_pct"] = {"value": -15, "act": 0, "uses": 0}
	var mods: Dictionary = ModifierStack.combat_mods(run, RunFixture.db())
	assert_int(int(mods["kill_mana"])).is_equal(5)
	assert_int(int(mods["class_spell_cost_pct"])).is_equal(-15)
	assert_int(int(ModifierStack.combat_mods(RunData.new(), RunFixture.db())["kill_mana"])).is_equal(0)
