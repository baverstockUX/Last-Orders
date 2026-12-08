extends GdUnitTestSuite
## The build hook actions in RelicHooks (design/gdd/scorecard/builds.md
## Formulas): force_crit, charge and per-charge damage, no_fumble, mana,
## hp_cost, interest, shrug, gold costs, move and crit filters, and set
## bonus owners with their saved state.

var _db: GameDb


func before_test() -> void:
	_db = BuildsFixture.db()


func _swing(hooks: RelicHooks, move: String = "light_1", crit: bool = false) -> Dictionary:
	return hooks.dispatch(&"on_attack_roll", {"move_id": move, "natural": 20 if crit else 9, "crit": crit})


func test_gambler_two_forces_the_first_crit_of_each_room_only() -> void:
	var run: RunData = BuildsFixture.run(["gamblers_thumb_ring"], ["lucky_charm"])
	var hooks := RelicHooks.new(run, _db)
	assert_bool(bool(_swing(hooks).get("force_crit", false))).is_true()
	assert_bool(bool(_swing(hooks).get("force_crit", false))).is_false()
	hooks.reset_room()
	assert_bool(bool(_swing(hooks).get("force_crit", false))).is_true()


func test_gambler_three_crit_charges_the_next_swing_once() -> void:
	var run: RunData = BuildsFixture.run(["gamblers_thumb_ring", "rattling_cup"], ["lucky_charm"])
	var hooks := RelicHooks.new(run, _db)
	_swing(hooks)  # spends Gambler 2's room crit
	assert_float(float(_swing(hooks).get("damage_pct", 0.0))).is_equal(0.0)
	hooks.dispatch(&"on_crit", {"move_id": "light_1", "crit": true})
	hooks.dispatch(&"on_crit", {"move_id": "light_1", "crit": true})  # capped at one charge
	assert_float(float(_swing(hooks).get("damage_pct", 0.0))).is_equal_approx(0.2, 0.0001)
	assert_float(float(_swing(hooks).get("damage_pct", 0.0))).is_equal(0.0)


func test_set_state_survives_a_save_round_trip() -> void:
	var run: RunData = BuildsFixture.run(["gamblers_thumb_ring", "rattling_cup"], ["lucky_charm"])
	RelicHooks.new(run, _db).dispatch(&"on_crit", {"move_id": "heavy", "crit": true})
	var copy := RunData.new()
	copy.from_dict(run.to_dict())
	var hooks := RelicHooks.new(copy, _db)
	var adj: Dictionary = _swing(hooks)
	assert_float(float(adj.get("damage_pct", 0.0))).is_equal_approx(0.2, 0.0001)


func test_moves_filter_matches_heavy_and_light_prefixes() -> void:
	# Keen Edge: heavy +20%, light -5%; a spell hit (no move) gets nothing.
	var run: RunData = BuildsFixture.run([], ["keen_edge"])
	var hooks := RelicHooks.new(run, _db)
	assert_float(float(_swing(hooks, "heavy").get("damage_pct", 0.0))).is_equal_approx(0.2, 0.0001)
	assert_float(float(_swing(hooks, "light_3").get("damage_pct", 0.0))).is_equal_approx(-0.05, 0.0001)
	assert_float(float(_swing(hooks, "").get("damage_pct", 0.0))).is_equal(0.0)
	assert_bool(RelicHooks._move_matches(["light"], "lightning")).is_false()


func test_bruiser_two_stops_heavy_fumbles_and_three_bursts_on_heavy_crits() -> void:
	var run: RunData = BuildsFixture.run(["chipped_whetstone", "iron_knuckles", "quake_gauntlet"], [], 5)
	var hooks := RelicHooks.new(run, _db)
	assert_bool(bool(_swing(hooks, "heavy").get("no_fumble", false))).is_true()
	assert_bool(bool(_swing(hooks, "light_1").get("no_fumble", false))).is_false()
	var crit: Dictionary = _swing(hooks, "heavy", true)
	# Quake Gauntlet 12 + 2 x 5 and Bruiser 3 15 + 2 x 5.
	assert_int(int(crit["burst_damage"])).is_equal(22 + 25)
	assert_float(float(crit["burst_radius"])).is_equal(80.0)
	assert_int(int(_swing(hooks, "heavy", false).get("burst_damage", 0))).is_equal(22)


func test_fumbler_three_primes_a_crit_after_a_fumble() -> void:
	var run: RunData = BuildsFixture.run(["steady_grip", "weighted_die"], ["old_hand"])
	var hooks := RelicHooks.new(run, _db)
	assert_bool(bool(_swing(hooks).get("force_crit", false))).is_false()
	var fumble: Dictionary = hooks.dispatch(&"on_fumble", {"natural": 1})
	# Fumbler 2 (15) + Steady Grip (10) + Old Hand (10) mana, Old Hand heals 6.
	assert_int(int(fumble["mana"])).is_equal(35)
	assert_int(int(fumble["heal"])).is_equal(6)
	assert_bool(bool(_swing(hooks).get("force_crit", false))).is_true()
	assert_bool(bool(_swing(hooks).get("force_crit", false))).is_false()


func test_counting_board_crits_every_fourth_attack() -> void:
	var run: RunData = BuildsFixture.run(["counting_board"])
	var hooks := RelicHooks.new(run, _db)
	var forced: Array = []
	for i: int in 8:
		forced.append(bool(_swing(hooks).get("force_crit", false)))
	assert_array(forced).contains_exactly([false, false, false, true, false, false, false, true])


func test_berserkers_knot_stores_up_to_four_hits() -> void:
	var run: RunData = BuildsFixture.run(["berserkers_knot"])
	var hooks := RelicHooks.new(run, _db)
	for i: int in 6:
		hooks.dispatch(&"on_damaged", {"damage": 5, "lethal": false})
	assert_float(float(_swing(hooks).get("damage_pct", 0.0))).is_equal_approx(0.4, 0.0001)
	assert_float(float(_swing(hooks).get("damage_pct", 0.0))).is_equal(0.0)


func test_interest_pays_a_share_of_gold_up_to_the_cap() -> void:
	var run: RunData = BuildsFixture.run(["moneylenders_scale"])
	run.gold = 95
	var hooks := RelicHooks.new(run, _db)
	assert_int(int(hooks.dispatch(&"on_room_cleared", {"node_type": "fight"})["gold"])).is_equal(9)
	assert_int(run.gold).is_equal(104)
	run.gold = 500
	hooks.dispatch(&"on_room_cleared", {"node_type": "fight"})
	assert_int(run.gold).is_equal(520)


func test_leaky_purse_drops_gold_when_hit_but_never_below_zero() -> void:
	var run: RunData = BuildsFixture.run(["leaky_coin_purse"])
	run.gold = 4
	var hooks := RelicHooks.new(run, _db)
	hooks.dispatch(&"on_damaged", {"damage": 5, "lethal": false})
	assert_int(run.gold).is_equal(1)
	hooks.dispatch(&"on_damaged", {"damage": 5, "lethal": false})
	assert_int(run.gold).is_equal(0)


func test_purse_three_buys_survival_with_gold_once_per_act() -> void:
	var run: RunData = BuildsFixture.run(["leaky_coin_purse", "merchants_ledger_page", "gilded_tooth"])
	run.gold = 60
	var hooks := RelicHooks.new(run, _db)
	var adj: Dictionary = hooks.dispatch(&"on_damaged", {"damage": 500, "lethal": true})
	assert_bool(bool(adj.get("prevent_death", false))).is_true()
	assert_int(run.gold).is_equal(7)  # 60, -3 for the leak, -50 for the life
	run.gold = 100
	assert_bool(bool(hooks.dispatch(&"on_damaged", {"damage": 500, "lethal": true}).get("prevent_death", false))).is_false()


func test_purse_three_needs_the_gold() -> void:
	var run: RunData = BuildsFixture.run(["receipt_in_full", "merchants_ledger_page", "gilded_tooth"])
	run.gold = 49
	var adj: Dictionary = RelicHooks.new(run, _db).dispatch(&"on_damaged", {"damage": 500, "lethal": true})
	assert_bool(bool(adj.get("prevent_death", false))).is_false()
	assert_int(run.gold).is_equal(49)


func test_survive_reports_prevent_death_for_the_player() -> void:
	# Last Stand returned only "survive"; the player reads "prevent_death".
	var run: RunData = BuildsFixture.run([], ["last_stand"])
	var adj: Dictionary = RelicHooks.new(run, _db).dispatch(&"on_damaged", {"damage": 500, "lethal": true})
	assert_bool(bool(adj.get("prevent_death", false))).is_true()


func test_kettle_helm_shrugs_the_first_hit_each_room() -> void:
	var run: RunData = BuildsFixture.run(["iron_kettle_helm"])
	var hooks := RelicHooks.new(run, _db)
	var first: Dictionary = hooks.dispatch(&"on_damaged", {"damage": 12, "lethal": false})
	assert_int(int(first["heal"])).is_equal(12)
	assert_bool(bool(first["shrugged"])).is_true()
	assert_bool(hooks.dispatch(&"on_damaged", {"damage": 12, "lethal": false}).has("heal")).is_false()
	hooks.reset_room()
	var lethal: Dictionary = hooks.dispatch(&"on_damaged", {"damage": 999, "lethal": true})
	assert_bool(bool(lethal["prevent_death"])).is_true()


func test_quill_costs_hp_per_cast_and_kills_heal_with_the_tooth() -> void:
	var run: RunData = BuildsFixture.run(["blood_ink_quill", "gilded_tooth"])
	var hooks := RelicHooks.new(run, _db)
	assert_int(int(hooks.dispatch(&"on_cast", {"spell_id": "firebolt"})["hp_cost"])).is_equal(3)
	assert_int(int(hooks.dispatch(&"on_kill", {})["heal"])).is_equal(2)


func test_spellwright_three_restores_mana_on_melee_hits_only() -> void:
	var run: RunData = BuildsFixture.run(["scholars_spectacles", "bottomless_flask", "blood_ink_quill"])
	var hooks := RelicHooks.new(run, _db)
	assert_int(int(hooks.dispatch(&"on_hit", {"move_id": "light_2"}).get("mana", 0))).is_equal(2)
	assert_int(int(hooks.dispatch(&"on_hit", {"move_id": ""}).get("mana", 0))).is_equal(0)


func test_bulwark_retaliates_when_hit_and_three_saves_once_per_act() -> void:
	var run: RunData = BuildsFixture.run(["tavern_tankard", "cellar_lantern", "wardens_buckler"], [], 4)
	run.max_hp = 100
	var hooks := RelicHooks.new(run, _db)
	var hit: Dictionary = hooks.dispatch(&"on_damaged", {"damage": 5, "lethal": false})
	# Bulwark 2 (8 + 4) and Warden's Buckler (10 + 4).
	assert_int(int(hit["burst_damage"])).is_equal(26)
	var lethal: Dictionary = hooks.dispatch(&"on_damaged", {"damage": 500, "lethal": true, "max_hp": 100})
	assert_bool(bool(lethal["prevent_death"])).is_true()
	assert_int(int(lethal["heal"])).is_equal(20)
	hooks.reset_act()
	assert_bool(bool(hooks.dispatch(&"on_damaged", {"damage": 500, "lethal": true}).get("prevent_death", false))).is_true()
