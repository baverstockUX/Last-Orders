extends GdUnitTestSuite
## Champion affixes and boss forms applied to enemy data (veterans-and-classes.md
## rules 3 and 4, Formulas): every number from balance/veteran.json, cooldowns
## floored at 0.75 and telegraphs never shortened.


func _db() -> GameDb:
	return VeteranTestData.db()


func _def(entry: Dictionary, act: int = -1) -> EnemyDef:
	var tune: EnemyTuning = EnemyTuning.from_dict(_db().balance("enemies"))
	return EnemyDef.from_entry(entry, act if act > 0 else int(entry.get("act", 1)), tune)


func _attack(entry: Dictionary, id: String) -> Dictionary:
	for a: Dictionary in entry["attacks"]:
		if str(a["id"]) == id:
			return a
	return {}


func test_ironhide() -> void:
	var base: Dictionary = EnemyDef.unmark(_db().enemy("cellar_grunt"))
	var e: Dictionary = VeteranMods.apply(_db(), base, {"champion": "ironhide"})
	assert_float(float(e["damage_taken_mult"])).is_equal_approx(float(base["damage_taken_mult"]) * 0.7, 0.0001)
	assert_int(int(e["poise"])).is_equal(int(base["poise"]) + 20)
	assert_float(float(e["knock_mult"])).is_equal_approx(0.5, 0.0001)


func test_quick_keeps_telegraphs_and_floors_nothing_below_cooldown_floor() -> void:
	var base: Dictionary = EnemyDef.unmark(_db().enemy("keg_hound"))
	var e: Dictionary = VeteranMods.apply(_db(), base, {"champion": "quick"})
	assert_float(float(e["move_speed"])).is_equal_approx(float(base["move_speed"]) * 1.3, 0.001)
	for a: Dictionary in base["attacks"]:
		var q: Dictionary = _attack(e, str(a["id"]))
		assert_float(float(q["telegraph_s"])).is_equal(float(a["telegraph_s"]))
		assert_float(float(q["cooldown_s"])).is_equal_approx(float(a["cooldown_s"]) * 0.8, 0.0001)


func test_bloated_hp_and_size() -> void:
	var base: Dictionary = EnemyDef.unmark(_db().enemy("cellar_grunt"))
	var d: EnemyDef = _def(VeteranMods.apply(_db(), base, {"champion": "bloated"}))
	assert_int(d.max_hp).is_equal(floori(float(base["hp"]) * 1.6))
	assert_float(d.body_size.y).is_equal(roundf(float(base["body"][1]) * 1.15))
	assert_float(d.art_scale).is_equal_approx(1.15, 0.0001)


func test_gilded_gold_embers_and_champion_xp() -> void:
	var base: Dictionary = EnemyDef.unmark(_db().enemy("cellar_grunt"))
	var plain: EnemyDef = _def(base)
	var d: EnemyDef = _def(VeteranMods.apply(_db(), base, {"champion": "gilded"}))
	assert_bool(d.is_champion()).is_true()
	assert_str(d.champion_name).is_equal("Gilded")
	assert_int(d.gold_tier).is_equal(plain.gold_tier * 3)
	assert_int(d.bonus_embers).is_equal(1)
	assert_int(d.base_xp).is_equal(floori(float(plain.base_xp) * 1.5))


func test_embered_reuses_the_cinder_guest_patch() -> void:
	var e: Dictionary = VeteranMods.apply(_db(), _db().enemy("cellar_archer"), {"champion": "embered"})
	var cinder: Dictionary = EnemyDef.unmark(_db().enemy("cinder_guest"))["params"]["death_patch"]
	assert_dict(e["params"]["death_patch"]).is_equal(cinder)


func test_unknown_ids_change_nothing() -> void:
	var base: Dictionary = EnemyDef.unmark(_db().enemy("cellar_grunt"))
	assert_dict(VeteranMods.apply(_db(), base, {"champion": "nope", "boss_form": "nope"})).is_equal(base)


func test_iron_warden_numbers_and_name() -> void:
	var base: Dictionary = EnemyDef.unmark(_db().enemy("cellar_warden"))
	var e: Dictionary = VeteranMods.apply(_db(), base, {"boss_form": "iron_warden"})
	var d: EnemyDef = _def(e)
	assert_int(d.max_hp).is_equal(floori(float(base["hp"]) * 1.25))
	assert_float(d.damage_taken_mult).is_equal_approx(0.85, 0.0001)
	assert_str(d.display_name).is_equal("The Iron Warden")
	assert_str(d.form_id).is_equal("iron_warden")
	assert_float(d.form_tint.a).is_greater(0.0)
	var by_phase: Array = _attack(e, "keg_toss")["params"]["count_by_phase"]
	assert_int(int(by_phase[0])).is_equal(3)
	assert_int(int(by_phase[1])).is_equal(4)


func test_borrowed_attack_by_reference() -> void:
	var e: Dictionary = VeteranMods.apply(_db(), _db().enemy("croupiers_champion"), {"boss_form": "loan_champion"})
	var hook: Dictionary = _attack(e, "repo_hook")
	assert_str(str(hook.get("kind", ""))).is_equal("hook")
	assert_int(int(hook["damage"])).is_equal(int(_attack(EnemyDef.unmark(_db().enemy("loan_shark")), "repo_hook")["damage"]))
	assert_float(float(hook["weight"])).is_equal(25.0)


func test_every_form_resolves_and_is_fair() -> void:
	var db: GameDb = _db()
	for boss: String in ["cellar_warden", "rat_king", "drowned_choirmaster", "croupiers_champion"]:
		var list: Array = VeteranMods.forms(db, boss)
		assert_int(list.size()).override_failure_message(boss).is_equal(2)
		var base: Dictionary = EnemyDef.unmark(db.enemy(boss))
		for f: Dictionary in list:
			assert_float(float(f.get("cooldown_mult", 1.0))).is_greater_equal(0.75)
			var e: Dictionary = VeteranMods.apply(db, base, {"boss_form": f["id"]})
			assert_int((e["attacks"] as Array).size()).is_equal((base["attacks"] as Array).size() + (f.get("add_attacks", []) as Array).size())
			for a: Dictionary in base["attacks"]:
				assert_float(float(_attack(e, str(a["id"]))["telegraph_s"])).is_greater_equal(float(a["telegraph_s"]))
			assert_str(VeteranMods.boss_name(db, boss, str(f["id"]))).is_equal(str(f["name"]))


func test_cooldown_floor_and_telegraph_guard() -> void:
	assert_float(VeteranMods.cooldown_mult(_db(), 0.5)).is_equal_approx(0.75, 0.0001)
	var merged: Dictionary = VeteranMods.merge_attack({"id": "a", "telegraph_s": 0.8, "params": {"x": 1}}, {"telegraph_s": 0.3, "params": {"y": 2}})
	assert_float(float(merged["telegraph_s"])).is_equal(0.8)
	assert_dict(merged["params"]).is_equal({"x": 1, "y": 2})


func test_map_node_name_uses_the_form() -> void:
	var db: GameDb = _db()
	assert_str(VeteranMods.node_boss_name(db, {"boss_id": "rat_king", "boss_form": "gilded_king"})).is_equal("The Gilded King")
	assert_str(VeteranMods.node_boss_name(db, {"boss_id": "rat_king"})).is_equal(str(db.enemy("rat_king")["name"]))
