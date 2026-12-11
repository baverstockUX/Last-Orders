extends GdUnitTestSuite
## Signatures (design/gdd/build-progression.md A1 and A2): the six tier 5
## set bonuses and their new hook actions (arc, stack, gold_damage,
## fumble_as_crit), the Pratfall roll, the arc's target pick, the Bulwark's
## knockback immunity and the stronger offer pull once a family holds 3.

var _db: GameDb


func before_test() -> void:
	_db = BuildsFixture.db()


func _run_of(family: String, n: int, level: int = 1) -> RunData:
	var relics: Array = []
	var perks: Array = []
	for e: Dictionary in _db.pool(&"relics"):
		if relics.size() < n and BuildIdentity.family_of(e) == family and str(e.get("rarity", "")) != "boss":
			relics.append(str(e["id"]))
	return BuildsFixture.run(relics, perks, level)


func test_every_family_switches_on_its_signature_at_five_items() -> void:
	for f: String in BuildIdentity.family_ids(_db):
		var four: RunData = _run_of(f, 4)
		var five: RunData = _run_of(f, 5)
		assert_bool(_has_source(four, "set:%s:5" % f)).override_failure_message("%s at 4" % f).is_false()
		assert_bool(_has_source(five, "set:%s:5" % f)).override_failure_message("%s at 5" % f).is_true()


func _has_source(run: RunData, source: String) -> bool:
	for s: Dictionary in BuildIdentity.active_sets(run, _db):
		if s["source"] == source:
			return true
	return false


func test_house_edge_widens_crits_and_arcs_half_the_damage() -> void:
	var run: RunData = _run_of("gambler", 5)
	var before: int = int(ModifierStack.combat_mods(_run_of("gambler", 4), _db)["crit_range_bonus"])
	assert_int(int(ModifierStack.combat_mods(run, _db)["crit_range_bonus"])).is_equal(before + 1)
	var target := Node2D.new()
	var adj: Dictionary = RelicHooks.new(run, _db).dispatch(&"on_crit", {"crit": true, "damage": 30, "target": target, "move_id": "light_1"})
	assert_dict(adj["arc"]).contains_key_value("damage", 15)
	assert_float(float(adj["arc"]["radius"])).is_equal(120.0)
	assert_object(adj["arc"]["from"]).is_same(target)
	target.free()


func test_earthshaker_bursts_every_heavy_and_stacks_kills_for_the_room() -> void:
	var base := RelicHooks.new(_run_of("bruiser", 4, 5), _db)
	var hooks := RelicHooks.new(_run_of("bruiser", 5, 5), _db)
	var heavy_base: int = int(base.dispatch(&"on_attack_roll", {"move_id": "heavy", "natural": 9, "crit": false}).get("burst_damage", 0))
	var heavy: int = int(hooks.dispatch(&"on_attack_roll", {"move_id": "heavy", "natural": 9, "crit": false}).get("burst_damage", 0))
	assert_int(heavy - heavy_base).is_equal(15 + 2 * 5)
	var light_base: float = float(base.dispatch(&"on_attack_roll", {"move_id": "light_1", "natural": 9}).get("damage_pct", 0.0))
	assert_float(float(hooks.dispatch(&"on_attack_roll", {"move_id": "light_1", "natural": 9}).get("damage_pct", 0.0))).is_equal_approx(light_base, 0.0001)
	for i: int in 7:
		hooks.dispatch(&"on_kill", {})
	# Five stacks at most, kept (not spent) by each swing, cleared with the room.
	for i: int in 2:
		assert_float(float(hooks.dispatch(&"on_attack_roll", {"move_id": "light_1", "natural": 9}).get("damage_pct", 0.0)) - light_base).is_equal_approx(0.25, 0.0001)
	hooks.reset_room()
	assert_float(float(hooks.dispatch(&"on_attack_roll", {"move_id": "light_1", "natural": 9}).get("damage_pct", 0.0))).is_equal_approx(light_base, 0.0001)


func test_overflow_adds_kill_mana_and_spell_power() -> void:
	var four: Dictionary = ModifierStack.combat_mods(_run_of("spellwright", 4), _db)
	var five: Dictionary = ModifierStack.combat_mods(_run_of("spellwright", 5), _db)
	# The fifth relic may carry its own mana, so the Signature adds at least its share.
	assert_int(int(five["kill_mana"]) - int(four["kill_mana"])).is_greater_equal(12)
	assert_float(float(five["spell_power_bonus"]) - float(four["spell_power_bonus"])).is_greater_equal(0.2999)


func test_pratfall_turns_a_fumble_into_a_crit_that_still_counts_as_a_fumble_for_hooks() -> void:
	var run: RunData = _run_of("fumbler", 5)
	var adj: Dictionary = RelicHooks.new(run, _db).dispatch(&"on_attack_roll", {"move_id": "light_1", "natural": 1})
	assert_bool(bool(adj.get("fumble_as_crit", false))).is_true()
	var roll := RollResult.new()
	roll.natural = 1
	roll.is_fumble = true
	BuildRuntime.shape_roll(roll, {"fumble_as_crit": true}, 1)
	assert_bool(roll.is_crit).is_true()
	assert_bool(roll.is_fumble).is_false()
	assert_bool(BuildRuntime.was_fumble(roll)).is_true()


func test_pratfall_leaves_an_ordinary_roll_alone() -> void:
	var roll := RollResult.new()
	roll.natural = 12
	BuildRuntime.shape_roll(roll, {"fumble_as_crit": true}, 1)
	assert_bool(roll.is_crit).is_false()
	assert_bool(BuildRuntime.was_fumble(roll)).is_false()


func test_paid_in_full_scales_with_gold_up_to_the_cap() -> void:
	var run: RunData = _run_of("purse", 5)
	var hooks := RelicHooks.new(run, _db)
	run.gold = 99
	assert_float(float(hooks.dispatch(&"on_attack_roll", {"move_id": "light_1", "natural": 9}).get("damage_pct", 0.0))).is_equal(0.0)
	run.gold = 250
	assert_float(float(hooks.dispatch(&"on_attack_roll", {"move_id": "light_1", "natural": 9}).get("damage_pct", 0.0))).is_equal_approx(0.12, 0.0001)
	run.gold = 2000
	assert_float(float(hooks.dispatch(&"on_attack_roll", {"move_id": "light_1", "natural": 9}).get("damage_pct", 0.0))).is_equal_approx(0.36, 0.0001)
	run.gold = 10
	hooks.dispatch(&"on_kill", {})
	assert_int(run.gold).is_greater_equal(12)


func test_immovable_sets_knockback_immunity_and_triples_retaliation() -> void:
	var four: RunData = _run_of("bulwark", 4, 4)
	var five: RunData = _run_of("bulwark", 5, 4)
	assert_bool(bool(ModifierStack.combat_mods(four, _db)["knockback_immune"])).is_false()
	assert_bool(bool(ModifierStack.combat_mods(five, _db)["knockback_immune"])).is_true()
	var hit4: int = int(RelicHooks.new(four, _db).dispatch(&"on_damaged", {"damage": 5}).get("burst_damage", 0))
	var hit5: int = int(RelicHooks.new(five, _db).dispatch(&"on_damaged", {"damage": 5}).get("burst_damage", 0))
	assert_int(hit5).is_greater_equal(hit4 * 3 - 1)


func test_arc_picks_the_nearest_point_inside_the_radius() -> void:
	var pts: Array = [Vector2(200, 0), Vector2(50, 0), Vector2(30, 40)]
	assert_int(BuildRuntime.nearest_within(Vector2.ZERO, 120.0, pts)).is_equal(1)
	assert_int(BuildRuntime.nearest_within(Vector2.ZERO, 20.0, pts)).is_equal(-1)


func test_offers_pull_harder_once_a_family_holds_three() -> void:
	var lead: float = _db.balance_float("builds", "offer.lead_bias", 1.0)
	var sig: float = _db.balance_float("builds", "offer.signature_lead_bias", 1.0)
	assert_float(sig).is_greater(lead)
	assert_float(BuildIdentity.offer_bias(_run_of("purse", 2), _db, "purse")).is_equal(lead)
	assert_float(BuildIdentity.offer_bias(_run_of("purse", 3), _db, "purse")).is_equal(sig)
	assert_float(BuildIdentity.offer_bias(_run_of("purse", 3), _db, "")).is_equal(lead)
