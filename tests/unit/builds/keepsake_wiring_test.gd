extends GdUnitTestSuite
## The carried keepsake reaches the build readers (design/gdd/scorecard/bonds-keepsakes.md,
## Edge Cases): ModifierStack and combat mods, RelicHooks owners,
## EconomyRules relic effects, and the BuildIdentity family counts. Uses the
## shipped keepsakes, relics, perks and builds balance.

const Bx = preload("res://tests/unit/bonds/bond_fixtures.gd")
const KEEPSAKES: String = "res://data/keepsakes.json"

var _db: GameDb


func before_test() -> void:
	var f: Dictionary = BuildsFixture.files()
	f["keepsakes.json"] = BuildsFixture.shipped(KEEPSAKES)
	_db = DataFactory.db(f, Bx.effects())


func test_fixture_loads_without_data_errors() -> void:
	assert_array(Array(_db.error_lines())).is_empty()
	assert_dict(Keepsakes.def(_db, "brennas_whetstone")).is_not_empty()


## A run carrying [param keepsake_id] at [param rank] (as Keepsakes.apply_at_start leaves it).
func _carrying(keepsake_id: String, rank: int = 1, relic_ids: Array = []) -> RunData:
	var run: RunData = BuildsFixture.run(relic_ids)
	var family: String = str(Keepsakes.def(_db, keepsake_id).get("family", ""))
	run.run_flags[Keepsakes.RUN_FLAG] = {"id": keepsake_id, "rank": rank, "family": family}
	return run


func test_whetstone_heavy_damage_reaches_combat_mods() -> void:
	var plain: Dictionary = ModifierStack.combat_mods(BuildsFixture.run(), _db)
	var mods: Dictionary = ModifierStack.combat_mods(_carrying("brennas_whetstone"), _db)
	assert_float(float(mods["heavy_damage_mult"]) - float(plain["heavy_damage_mult"])).is_equal_approx(0.2, 0.0001)


func test_bone_die_crit_damage_follows_rank() -> void:
	var plain: float = float(ModifierStack.combat_mods(BuildsFixture.run(), _db)["crit_damage_mult"])
	var r3: float = float(ModifierStack.combat_mods(_carrying("ysoldes_bone_die", 3), _db)["crit_damage_mult"])
	assert_float(r3 - plain).is_equal_approx(0.35, 0.0001)


func test_cinder_mitt_widens_fumbles_and_makes_them_full_damage() -> void:
	var mods: Dictionary = ModifierStack.combat_mods(_carrying("hals_cinder_mitt"), _db)
	assert_int(int(mods["fumble_max"])).is_equal(2)
	assert_bool(bool(mods["fumble_full_damage"])).is_true()


func test_lockpick_cuts_enemy_gold() -> void:
	var mods: Dictionary = ModifierStack.combat_mods(_carrying("pips_lockpick"), _db)
	assert_float(float(mods["gold_enemy_mult"])).is_equal_approx(0.8, 0.0001)


func test_no_keepsake_changes_nothing() -> void:
	var run: RunData = BuildsFixture.run()
	assert_array(Keepsakes.build_effects(run, _db)).is_empty()
	assert_array(EconomyRules.relic_effects(_db, run, &"hearth_rest_pct")).is_empty()


func test_towel_sets_a_rest_floor_through_economy_rules() -> void:
	var effects: Array[Dictionary] = EconomyRules.relic_effects(_db, _carrying("maras_bar_towel", 2), &"hearth_rest_pct")
	assert_int(effects.size()).is_equal(1)
	assert_float(EconomyRules.num(effects[0])).is_equal_approx(0.45, 0.0001)
	assert_str(str(effects[0]["_relic_name"])).is_equal("Mara's Bar Towel")


func test_economy_rules_skip_keys_the_keepsake_lacks() -> void:
	assert_array(EconomyRules.relic_effects(_db, _carrying("maras_bar_towel"), &"price_pct")).is_empty()


func test_cinder_mitt_hook_gives_luck_once_per_room() -> void:
	var run: RunData = _carrying("hals_cinder_mitt")
	run.luck = 0
	var hooks := RelicHooks.new(run, _db)
	var first: Dictionary = hooks.dispatch(&"on_fumble", {"natural": 1})
	assert_int(run.luck).is_equal(1)
	assert_array(first.get("triggered", [])).contains(["keepsake:hals_cinder_mitt"])
	hooks.dispatch(&"on_fumble", {"natural": 1})
	assert_int(run.luck).is_equal(1)
	hooks.reset_room()
	hooks.dispatch(&"on_fumble", {"natural": 2})
	assert_int(run.luck).is_equal(2)


func test_keepsake_counts_towards_its_family() -> void:
	var plain: Dictionary = BuildIdentity.counts(BuildsFixture.run(["gamblers_thumb_ring"]), _db)
	var run: RunData = _carrying("ysoldes_bone_die", 1, ["gamblers_thumb_ring"])
	var c: Dictionary = BuildIdentity.counts(run, _db)
	assert_int(int(c["gambler"])).is_equal(int(plain["gambler"]) + 1)
	# One relic plus the die makes two: the first gambler set switches on.
	assert_str(str(BuildIdentity.summary(run, _db)["family_id"])).is_equal("gambler")
