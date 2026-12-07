extends GdUnitTestSuite
## WeaponRack (meta-progression.md, Brenna's forge: "Choose the starting
## weapon from those forged (tier 0)"). Runs on the real data, since the
## narrative fixtures carry no weapons.


var _db: GameDb
var _profile: ProfileData
var _flags: FlagStore
var _forge: Forge
var _rack: WeaponRack


func before_test() -> void:
	_db = VeteranTestData.db()
	_profile = ProfileData.new()
	_flags = FlagStore.new(_profile, _db)
	_forge = Forge.new(_db, _profile, _flags, _effects())
	_rack = WeaponRack.new(_db, _profile)


func _effects() -> EffectRegistry:
	var registry := EffectRegistry.new()
	Composition.register_effects(registry)
	return registry


func _own_rack_with(weapons: Array[String]) -> void:
	_profile.add_embers(5000)
	for w: String in weapons:
		assert_bool(_forge.buy(w)).is_true()
	assert_bool(_forge.buy(WeaponRack.RACK_ID)).is_true()


func test_without_the_rack_nothing_changes() -> void:
	_profile.add_embers(5000)
	_forge.buy("warhammer")
	assert_bool(_rack.owned()).is_false()
	assert_str(_rack.start_weapon()).is_empty()
	var run := RunData.new()
	run.weapon_id = _rack.class_weapon()
	assert_bool(_rack.apply(run)).is_false()
	assert_str(run.weapon_id).is_equal(_rack.class_weapon())


func test_choices_list_the_class_weapon_then_forged_ones() -> void:
	_own_rack_with(["warhammer"])
	var list: Array[String] = _rack.choices()
	assert_str(list[0]).is_equal(_rack.class_weapon())
	assert_bool(list.has("warhammer")).is_true()
	assert_bool(list.has("rapier")).is_false()


func test_the_class_weapon_is_hung_until_changed() -> void:
	_own_rack_with(["warhammer"])
	assert_str(_rack.chosen()).is_equal(_rack.class_weapon())
	assert_str(_rack.start_weapon()).is_empty()


func test_cycle_hangs_the_next_weapon_and_wraps() -> void:
	_own_rack_with(["warhammer"])
	assert_str(_rack.cycle()).is_equal("warhammer")
	assert_str(_rack.chosen()).is_equal("warhammer")
	assert_str(_rack.cycle()).is_equal(_rack.class_weapon())


func test_an_unforged_weapon_cannot_be_chosen() -> void:
	_own_rack_with(["warhammer"])
	assert_bool(_rack.choose("rapier")).is_false()
	assert_str(_rack.chosen()).is_equal(_rack.class_weapon())


func test_a_stale_choice_falls_back_to_the_class_weapon() -> void:
	_own_rack_with(["warhammer"])
	_profile.tavern[WeaponRack.PROFILE_KEY] = "no_such_weapon"
	assert_str(_rack.chosen()).is_equal(_rack.class_weapon())


func test_apply_starts_the_night_with_the_rack_weapon_at_tier_0() -> void:
	_own_rack_with(["warhammer"])
	_rack.choose("warhammer")
	var run := RunData.new()
	run.weapon_id = _rack.class_weapon()
	run.weapon_tier = 2
	assert_bool(_rack.apply(run)).is_true()
	assert_str(run.weapon_id).is_equal("warhammer")
	assert_int(run.weapon_tier).is_equal(0)


func test_meta_run_start_applies_the_rack_after_the_class() -> void:
	_own_rack_with(["warhammer"])
	_rack.choose("warhammer")
	var meta := MetaRunStart.new(_db, _profile, _flags, _effects())
	var opts: Dictionary = meta.flow_options({})
	assert_str(str(opts.get("weapon_id", ""))).is_equal("warhammer")
	var run := RunData.new()
	run.max_hp = 100
	run.hp = 100
	run.weapon_id = _rack.class_weapon()
	meta.apply_extras(run, {})
	assert_str(run.weapon_id).is_equal("warhammer")
