extends GdUnitTestSuite
## Keepsakes: run-start application, ranks, build effects and the hook owner
## (design/gdd/scorecard/bonds-keepsakes.md rule 6 and the keepsake table).

const Bx = preload("res://tests/unit/bonds/bond_fixtures.gd")

var _db: GameDb
var _profile: ProfileData
var _book: BondBook
var _reg: EffectRegistry


func before_test() -> void:
	_db = Bx.db()
	_profile = ProfileData.new()
	_book = BondBook.new(_db, _profile)
	_reg = Bx.effects()


func _run() -> RunData:
	var r := RunData.new()
	r.run_id = 1
	r.status = RunData.STATUS_ACTIVE
	r.act = 1
	r.luck = 1
	r.gold = 50
	return r


func test_owned_keepsake_applies_rank_one_effects() -> void:
	_book.give("ysoldes_bone_die")
	_book.set_step("ysolde", 2)
	var run: RunData = _run()
	assert_bool(Keepsakes.apply_at_start(run, _db, _reg, null, _profile, "ysoldes_bone_die")).is_true()
	assert_int(run.luck).is_equal(2)
	assert_int(int(RunModifiers.entry(run, "crit_range").get("value", 0))).is_equal(1)
	assert_dict(Keepsakes.held(run)).contains_key_value("id", "ysoldes_bone_die")
	assert_int(int(Keepsakes.held(run)["rank"])).is_equal(1)
	assert_str(str(Keepsakes.held(run)["family"])).is_equal("gambler")
	assert_str(_book.held()).is_equal("ysoldes_bone_die")
	assert_str(_book.chosen()).is_equal("ysoldes_bone_die")


func test_rank_two_applies_its_own_effects() -> void:
	_book.give("ysoldes_bone_die")
	_book.set_step("ysolde", 3)
	var run: RunData = _run()
	run.act = 2
	Keepsakes.apply_at_start(run, _db, _reg, null, _profile, "ysoldes_bone_die")
	assert_int(int(Keepsakes.held(run)["rank"])).is_equal(2)
	assert_int(RunModifiers.value(run, "crit_range")).is_equal(1)


func test_unowned_keepsake_applies_nothing() -> void:
	var run: RunData = _run()
	assert_bool(Keepsakes.apply_at_start(run, _db, _reg, null, _profile, "ysoldes_bone_die")).is_false()
	assert_int(run.luck).is_equal(1)
	assert_dict(Keepsakes.held(run)).is_empty()
	assert_str(_book.held()).is_equal("")


func test_empty_id_travels_light_and_clears_held() -> void:
	_book.set_held("maras_bar_towel")
	var run: RunData = _run()
	assert_bool(Keepsakes.apply_at_start(run, _db, _reg, null, _profile, "")).is_false()
	assert_str(_book.held()).is_equal("")
	assert_array(Keepsakes.build_effects(run, _db)).is_empty()
	assert_dict(Keepsakes.hook_owner(run, _db)).is_empty()


func test_forced_keepsake_applies_without_ownership() -> void:
	var run: RunData = _run()
	assert_bool(Keepsakes.apply_at_start(run, _db, _reg, null, _profile, "maras_bar_towel", true)).is_true()
	assert_int(run.gold).is_equal(30)
	assert_bool(_book.owns("maras_bar_towel")).is_false()


func test_build_effects_follow_rank() -> void:
	_book.give("maras_bar_towel")
	_book.set_step("mara", 4)
	var run: RunData = _run()
	Keepsakes.apply_at_start(run, _db, _reg, null, _profile, "maras_bar_towel")
	var stack := ModifierStack.new()
	stack.add_effects(Keepsakes.build_effects(run, _db))
	assert_float(stack.value("hearth_rest_pct")).is_equal_approx(0.5, 0.001)


func test_hook_owner_is_shaped_like_a_relic_owner() -> void:
	_book.give("ysoldes_bone_die")
	_book.set_step("ysolde", 2)
	var run: RunData = _run()
	Keepsakes.apply_at_start(run, _db, _reg, null, _profile, "ysoldes_bone_die")
	var owner: Dictionary = Keepsakes.hook_owner(run, _db)
	assert_str(str(owner["source"])).is_equal("keepsake:ysoldes_bone_die")
	assert_int(int(owner["stacks"])).is_equal(1)
	assert_int((owner["effects"] as Array).size()).is_equal(1)
	assert_bool(owner["state"] is Dictionary).is_true()
	# The state persists on the run between calls.
	(owner["state"] as Dictionary)["h0"] = {"room": 1}
	assert_dict(Keepsakes.hook_owner(run, _db)["state"]).contains_keys(["h0"])


func test_label_names_keepsake_and_rank() -> void:
	var run: RunData = _run()
	Keepsakes.apply_at_start(run, _db, _reg, null, _profile, "maras_bar_towel", true)
	assert_str(Keepsakes.label(run, _db)).is_equal("Mara's Bar Towel (rank 1)")


func test_shipped_keepsakes_validate_and_cover_each_patron_once() -> void:
	var text: String = FileAccess.get_file_as_string("res://data/keepsakes.json")
	var doc: Variant = JSON.parse_string(text)
	assert_bool(doc is Dictionary).is_true()
	var db: GameDb = Bx.db({"keepsakes.json": doc})
	assert_int(db.error_count()).is_equal(0)
	var patrons: Array = []
	var families: Array = []
	for k: Dictionary in db.entries(&"keepsakes"):
		patrons.append(str(k["patron"]))
		families.append(str(k["family"]))
		assert_bool(["ysoldes_shaved_die", "hals_lantern", "edrics_signet"].has(str(k["id"]))).is_false()
		for r: Dictionary in k["ranks"]:
			assert_str(str(r["cost"])).is_not_empty()
			assert_bool(str(r["gain"]).contains("—")).is_false()
	assert_array(patrons).contains_exactly_in_any_order(["mara", "brenna", "ysolde", "pip", "tobin", "hal"])
	assert_array(families).contains_exactly_in_any_order(["gambler", "bruiser", "spellwright", "fumbler", "purse", "bulwark"])


func test_resumed_run_keeps_keepsake_through_save() -> void:
	_book.give("ysoldes_bone_die")
	_book.set_step("ysolde", 2)
	var run: RunData = _run()
	Keepsakes.apply_at_start(run, _db, _reg, null, _profile, "ysoldes_bone_die")
	var copy := RunData.new()
	copy.from_dict(JSON.parse_string(JSON.stringify(run.to_dict())))
	assert_str(str(Keepsakes.held(copy).get("id", ""))).is_equal("ysoldes_bone_die")
