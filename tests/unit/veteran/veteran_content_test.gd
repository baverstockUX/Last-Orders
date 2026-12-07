extends GdUnitTestSuite
## Shipped content for Veteran Nights (veterans-and-classes.md rules 1 and 7):
## the six new enemies, their pools, brains and procedural fallback; the
## three weapons, traits and forge entries.

const NEW_ENEMIES: Dictionary = {
	"keg_hound": 1, "tallow_moth": 1, "bilge_crab": 2, "bell_ringer": 2, "chip_golem": 3, "loan_shark": 3,
}
const NEW_WEAPONS: Dictionary = {"chain_flail": 90, "rapier": 110, "cleaver": 100}
## enemies.md F2 normal HP band in seconds of expected DPS (0.7 to 1.1 s), with
## headroom below for the fragile fliers and rushers.
const HP_SECONDS: Array = [0.3, 1.15]
## enemies.md F4 normal damage share band (6 to 17%).
const SHARE: Array = [0.06, 0.17]


func _db() -> GameDb:
	return VeteranTestData.db()


func test_new_enemies_exist_with_act_tier_art_and_brain() -> void:
	for id: String in NEW_ENEMIES:
		var e: Dictionary = EnemyDef.unmark(_db().enemy(id))
		assert_bool(e.is_empty()).override_failure_message(id).is_false()
		assert_int(int(e["act"])).is_equal(NEW_ENEMIES[id])
		assert_str(str(e["tier"])).is_equal("normal")
		assert_str(str(e["sprite"])).is_equal("res://assets/art/sprites/%s/sprite.json" % id)
		assert_str(str(e["art_id"])).is_equal(id)
		assert_bool(BrainRegistry.has(StringName(id))).override_failure_message(id).is_true()


func test_new_enemies_join_their_act_pool() -> void:
	for id: String in NEW_ENEMIES:
		var pool: Dictionary = _db().balance_value("rooms", "pools.%d" % NEW_ENEMIES[id], {})
		assert_bool(pool.has(id)).override_failure_message(id).is_true()
		var planned: Array[Dictionary] = WavePlanner.new(_db(), VeteranTestData.streams(1)).pool_for(NEW_ENEMIES[id], [])
		var found: bool = false
		for p: Dictionary in planned:
			found = found or p["id"] == id
		assert_bool(found).override_failure_message(id).is_true()


func test_new_enemies_meet_tier_budgets() -> void:
	var p_act: Array = [1.0, 1.5, 2.1]
	var hp_exp: Array = [130.0, 160.0, 180.0]
	for id: String in NEW_ENEMIES:
		var e: Dictionary = EnemyDef.unmark(_db().enemy(id))
		var act: int = NEW_ENEMIES[id]
		var secs: float = float(e["hp"]) / (58.6 * float(p_act[act - 1]))
		assert_float(secs).override_failure_message("%s hp %.2f s" % [id, secs]).is_between(HP_SECONDS[0], HP_SECONDS[1])
		for a: Dictionary in e["attacks"]:
			assert_float(float(a["telegraph_s"])).override_failure_message(id).is_greater_equal(0.4)
			var share: float = float(a["damage"]) / float(hp_exp[act - 1])
			assert_float(share).override_failure_message("%s.%s share %.3f" % [id, a["id"], share]).is_between(SHARE[0], SHARE[1])


func test_tallow_moth_flies_like_the_wisp() -> void:
	assert_str(str(EnemyDef.unmark(_db().enemy("tallow_moth"))["params"]["move"])).is_equal("flyer")


func test_missing_art_falls_back_to_procedural() -> void:
	var tune: EnemyTuning = EnemyTuning.from_dict(_db().balance("enemies"))
	for id: String in NEW_ENEMIES:
		var d: EnemyDef = EnemyDef.from_entry(_db().enemy(id), NEW_ENEMIES[id], tune)
		var v: EnemyVisual = auto_free(EnemyVisual.new())
		v.build(d, SpriteLibrary.has_art(id))
		assert_bool(v.has_art() or v.art != null).override_failure_message(id).is_true()
		if not SpriteLibrary.has_art(id):
			assert_str(v.art.archetype).is_equal(id)


func test_factory_builds_every_new_enemy_and_a_champion() -> void:
	for id: String in NEW_ENEMIES:
		var b: EnemyBody = auto_free(EnemyFactory.create_with(id, NEW_ENEMIES[id], _db(), VeteranTestData.streams(3), {"champion": "quick"}, null))
		assert_object(b).override_failure_message(id).is_not_null()
		assert_str(b.overlay.tag).is_equal("Quick")


func test_new_weapons_load_with_traits_and_dps_in_band() -> void:
	var sword: float = DamageCalc.light_dps(_db().weapon("shortsword"))
	for id: String in NEW_WEAPONS:
		var w: Dictionary = _db().weapon(id)
		assert_bool(w.is_empty()).override_failure_message(id).is_false()
		var r := AttackRunner.new()
		r.load_weapon(w, _db().balance_value("combat", "weapon_traits." + id, {}))
		assert_bool(r.combo.size() >= 2 and r.heavy != null).override_failure_message(id).is_true()
		var ratio: float = DamageCalc.light_dps(w) / sword
		assert_float(ratio).override_failure_message("%s %.3f" % [id, ratio]).is_between(0.85, 1.0)
		assert_bool((_db().balance_value("combat", "weapon_traits." + id, {}) as Dictionary).is_empty()).is_false()
	var flail := AttackRunner.new()
	flail.load_weapon(_db().weapon("chain_flail"), _db().balance_value("combat", "weapon_traits.chain_flail", {}))
	assert_bool(flail.heavy.both_sides).is_true()
	assert_int(int(_db().weapon("rapier")["crit_range_bonus"])).is_equal(1)


func test_new_weapons_are_forged_after_the_gate() -> void:
	for id: String in NEW_WEAPONS:
		var f: Dictionary = _db().entry(&"forge", id)
		assert_str(str(f.get("category", ""))).is_equal("weapon")
		assert_array(f["cost_embers"]).is_equal([NEW_WEAPONS[id]])
		assert_bool((f.get("unlock", []) as Array).is_empty()).is_false()
		assert_array(_db().entry(&"forge", "weapon_rack")["requires_any"]).contains([id])
