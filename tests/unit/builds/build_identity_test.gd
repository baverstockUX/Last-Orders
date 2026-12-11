extends GdUnitTestSuite
## BuildIdentity (design/gdd/scorecard/builds.md rules 1 to 4): family
## counts, set bonus thresholds, the leading family, the badge summary,
## card progress lines, and the set effects reaching combat mods.

var _db: GameDb


func before_test() -> void:
	_db = BuildsFixture.db()


func test_counts_add_relics_and_distinct_perks_per_family() -> void:
	# Arrange: two gambler relics, a gambler perk taken twice, a bruiser relic.
	var run: RunData = BuildsFixture.run(["gamblers_thumb_ring", "rattling_cup", "chipped_whetstone"], ["eagle_eye", "eagle_eye"])
	# Act
	var c: Dictionary = BuildIdentity.counts(run, _db)
	# Assert
	assert_int(int(c["gambler"])).is_equal(3)
	assert_int(int(c["bruiser"])).is_equal(1)
	assert_int(int(c["purse"])).is_equal(0)


func test_spent_relics_still_count_towards_their_family() -> void:
	var run: RunData = BuildsFixture.run(["heart_of_the_hearth", "tavern_tankard"])
	run.relics[0]["state"] = {"inert": true}
	assert_int(int(BuildIdentity.counts(run, _db)["bulwark"])).is_equal(2)


func test_no_badge_until_a_family_holds_two_items() -> void:
	var run: RunData = BuildsFixture.run(["gamblers_thumb_ring", "chipped_whetstone"])
	var s: Dictionary = BuildIdentity.summary(run, _db)
	assert_str(str(s["family_id"])).is_equal("")
	assert_array(s["set_bonuses_active"]).is_empty()


func test_two_items_name_the_build_and_switch_on_the_first_set() -> void:
	var run: RunData = BuildsFixture.run(["gamblers_thumb_ring"], ["lucky_charm"])
	var s: Dictionary = BuildIdentity.summary(run, _db)
	assert_str(str(s["family_id"])).is_equal("gambler")
	assert_str(str(s["name"])).is_equal("The Gambler")
	assert_int(int(s["count"])).is_equal(2)
	assert_int((s["set_bonuses_active"] as Array).size()).is_equal(1)
	assert_int(int(s["set_bonuses_active"][0]["tier"])).is_equal(2)
	assert_int(int(s["next"]["tier"])).is_equal(3)
	assert_int(int(s["next"]["need"])).is_equal(1)


func test_three_items_keep_both_sets_on_and_the_signature_is_next() -> void:
	var run: RunData = BuildsFixture.run(["gamblers_thumb_ring", "rattling_cup"], ["lucky_charm"])
	var s: Dictionary = BuildIdentity.summary(run, _db)
	var tiers: Array = []
	for b: Dictionary in s["set_bonuses_active"]:
		tiers.append(int(b["tier"]))
	assert_array(tiers).contains_exactly([2, 3])
	assert_int(int(s["next"]["tier"])).is_equal(5)
	assert_int(int(s["next"]["need"])).is_equal(2)


func test_five_items_switch_on_the_signature_and_nothing_is_next() -> void:
	var run: RunData = BuildsFixture.run(["gamblers_thumb_ring", "rattling_cup", "counting_board"], ["lucky_charm", "eagle_eye"])
	var s: Dictionary = BuildIdentity.summary(run, _db)
	var tiers: Array = []
	for b: Dictionary in s["set_bonuses_active"]:
		tiers.append(int(b["tier"]))
	assert_array(tiers).contains_exactly([2, 3, 5])
	assert_dict(s["next"]).is_empty()
	assert_int(BuildIdentity.signature_tier(_db, "gambler")).is_equal(5)


func test_a_second_family_at_two_also_has_its_set_on() -> void:
	var run: RunData = BuildsFixture.run(["gamblers_thumb_ring", "rattling_cup", "chipped_whetstone", "iron_knuckles"], ["lucky_charm"])
	var sets: Array[Dictionary] = BuildIdentity.active_sets(run, _db)
	var sources: Array = []
	for s: Dictionary in sets:
		sources.append(s["source"])
	assert_array(sources).contains_exactly(["set:gambler:2", "set:gambler:3", "set:bruiser:2"])
	# The badge names the larger family.
	assert_str(str(BuildIdentity.summary(run, _db)["family_id"])).is_equal("gambler")


func test_leading_family_ties_go_to_the_earlier_family() -> void:
	var run: RunData = BuildsFixture.run(["chipped_whetstone", "gamblers_thumb_ring"])
	assert_str(BuildIdentity.leading_family(run, _db)).is_equal("gambler")
	assert_str(BuildIdentity.leading_family(BuildsFixture.run(), _db)).is_equal("")


func test_card_progress_shows_the_count_and_a_set_crossing() -> void:
	var run: RunData = BuildsFixture.run(["gamblers_thumb_ring"])
	assert_str(BuildIdentity.card_progress(run, _db, "gambler")).is_equal("GAMBLER 1>2 SET")
	assert_str(BuildIdentity.card_progress(run, _db, "purse")).is_equal("PURSE 0>1")
	assert_str(BuildIdentity.card_progress(run, _db, "gambler", true)).is_equal("GAMBLER 1")
	assert_str(BuildIdentity.card_progress(run, _db, "")).is_equal("")


func test_set_modifiers_reach_combat_mods() -> void:
	# Spellwright 2 is "kills restore 6 mana" (kill_mana).
	var run: RunData = BuildsFixture.run(["scholars_spectacles", "bottomless_flask"])
	var mods: Dictionary = ModifierStack.combat_mods(run, _db)
	assert_int(int(mods["kill_mana"])).is_equal(6)
	var one: Dictionary = ModifierStack.combat_mods(BuildsFixture.run(["scholars_spectacles"]), _db)
	assert_int(int(one["kill_mana"])).is_equal(0)


func test_combat_mods_carry_the_names_the_consumers_read() -> void:
	# Bottomless Flask, Scholar's Spectacles and Soft-soled Boots were dead in
	# play: the spell caster and player read other key names.
	var run: RunData = BuildsFixture.run(["bottomless_flask", "scholars_spectacles", "soft_soled_boots", "steady_grip"])
	var mods: Dictionary = ModifierStack.combat_mods(run, _db)
	assert_float(float(mods["spell_cost_reduction"])).is_equal_approx(0.25, 0.0001)
	assert_int(int(mods["mana_max_bonus"])).is_equal(20)
	assert_float(float(mods["dash_speed_bonus"])).is_equal_approx(0.1, 0.0001)
	assert_float(float(mods["fumble_damage_mult"])).is_equal_approx(1.0, 0.0001)


func test_without_a_builds_section_everything_is_empty() -> void:
	var db: GameDb = RunFixture.db()
	var run: RunData = BuildsFixture.run()
	assert_bool(BuildIdentity.enabled(db)).is_false()
	assert_array(BuildIdentity.family_ids(db)).is_empty()
	assert_str(str(BuildIdentity.summary(run, db)["family_id"])).is_equal("")


func test_a_save_without_build_state_loads_and_reads_cleanly() -> void:
	# Old saves have no set_state or pending_elite_spoils in run_flags.
	var old := RunData.new()
	old.from_dict({"run_id": 7, "status": "active", "relics": [{"id": "gamblers_thumb_ring"}, {"id": "rattling_cup"}],
		"perk_ids": [], "run_flags": {}})
	assert_str(str(BuildIdentity.summary(old, _db)["family_id"])).is_equal("gambler")
	var hooks := RelicHooks.new(old, _db)
	hooks.dispatch(&"on_attack_roll", {"move_id": "light_1", "natural": 9})
	assert_bool(old.run_flags.has(BuildIdentity.STATE_KEY)).is_true()
	assert_bool(EliteSpoils.promote(old)).is_false()
