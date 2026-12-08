extends GdUnitTestSuite
## RollModifiers.save_bonus and save_advantage: real-time saves read the
## combat mods' stat-keyed dictionaries (ModifierStack.combat_mods), not an
## int (bug: int(mods["save_bonus"]) received a Dictionary).


func test_save_bonus_sums_the_stat_and_all_entries() -> void:
	var mods: Dictionary = {"save_bonus": {"finesse": 2, "all": 1, "might": 5}}
	assert_int(RollModifiers.save_bonus(mods, &"finesse")).is_equal(3)


func test_trap_bonus_counts_only_against_traps() -> void:
	var mods: Dictionary = {"save_bonus": {"trap": 2}}
	assert_int(RollModifiers.save_bonus(mods, &"finesse")).is_equal(0)
	assert_int(RollModifiers.save_bonus(mods, &"finesse", true)).is_equal(2)


func test_a_plain_number_or_nothing_still_reads() -> void:
	assert_int(RollModifiers.save_bonus({"save_bonus": 3}, &"wits")).is_equal(3)
	assert_int(RollModifiers.save_bonus({}, &"wits")).is_equal(0)


func test_shipped_combat_mods_shape_gives_an_int_bonus() -> void:
	# The Cellar Lantern's +2 against traps, through the real ModifierStack.
	var db: GameDb = BuildsFixture.db()
	var run: RunData = BuildsFixture.run(["cellar_lantern"])
	var mods: Dictionary = ModifierStack.combat_mods(run, db)
	assert_bool(mods["save_bonus"] is Dictionary).is_true()
	assert_int(RollModifiers.save_bonus(mods, &"finesse", true)).is_equal(2)


func test_save_advantage_maps_and_sources_cancel() -> void:
	assert_int(RollModifiers.save_advantage({"save_advantage": {"wits": true}}, &"wits")).is_equal(1)
	assert_int(RollModifiers.save_advantage({"save_advantage": {"wits": true}}, &"might")).is_equal(0)
	assert_int(RollModifiers.save_advantage({"save_disadvantage": {"all": true}}, &"might")).is_equal(-1)
	assert_int(RollModifiers.save_advantage({"save_advantage": {"all": true}, "save_disadvantage": {"all": true}}, &"might")).is_equal(0)
	assert_int(RollModifiers.save_advantage({"advantage_sources": [{"category": "save", "value": 1}]}, &"might")).is_equal(1)
