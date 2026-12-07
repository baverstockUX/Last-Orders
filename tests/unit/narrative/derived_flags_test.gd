extends GdUnitTestSuite
## Derived condition flags for dialogue (design/gdd/scorecard/bonds-keepsakes.md,
## condition keys): each key with its system on, and with its system absent
## (the flag then reads its registered default), plus read-only refusal.

const Bx = preload("res://tests/unit/bonds/bond_fixtures.gd")
const Fx = preload("res://tests/unit/narrative/narrative_fixtures.gd")

var _db: GameDb
var _profile: ProfileData
var _flags: FlagStore
var _derived: DerivedFlags


func before_test() -> void:
	_db = Bx.db()
	_profile = ProfileData.new()
	_flags = FlagStore.new(_profile, _db)
	_derived = DerivedFlags.new(_profile, _db)
	# No live run in unit tests.
	_derived.run_source = func() -> Variant: return null
	_flags.set_derived(_derived)


func _absent(head: String) -> void:
	_derived.set_provider(head, func(_k: String) -> Variant: return null)


func _pass(c: Dictionary) -> bool:
	return _flags.evaluator().evaluate(c)


# --- bond_at_least / bond_step ---------------------------------------------------

func test_bond_at_least_and_step_read_bond_book() -> void:
	BondBook.new(_db, _profile).set_step("ysolde", 2)
	assert_bool(_pass(Fx.cond("bond.ysolde", ">=", 2))).is_true()
	assert_bool(_pass(Fx.cond("bond.ysolde", ">=", 3))).is_false()
	assert_bool(_pass(Fx.cond("bond.ysolde", "==", 2))).is_true()
	assert_bool(_pass(Fx.cond("bond.mara", "==", 0))).is_true()


func test_bond_absent_reads_zero() -> void:
	_absent("bond")
	BondBook.new(_db, _profile).set_step("ysolde", 2)
	assert_int(_flags.get_int("bond.ysolde")).is_equal(0)
	assert_bool(_pass(Fx.cond("bond.ysolde", ">=", 1))).is_false()


func test_bond_rounds_counts_rounds() -> void:
	_profile.add_embers(15)
	BondBook.new(_db, _profile).buy_round("pip", 1)
	assert_bool(_pass(Fx.cond("bond_rounds.pip", ">=", 1))).is_true()


# --- keepsakes -------------------------------------------------------------------

func test_keepsake_owned_and_held() -> void:
	var book := BondBook.new(_db, _profile)
	book.give("ysoldes_bone_die")
	book.set_held("ysoldes_bone_die")
	assert_bool(_pass(Fx.cond("keepsake_owned.ysoldes_bone_die", "==", true))).is_true()
	assert_bool(_pass(Fx.cond("keepsake_owned.maras_bar_towel", "==", true))).is_false()
	assert_bool(_pass(Fx.cond("keepsake_held", "==", "ysoldes_bone_die"))).is_true()


func test_keepsake_held_reads_live_run_first() -> void:
	var run := RunData.new()
	run.run_id = 1
	run.status = RunData.STATUS_ACTIVE
	run.run_flags[Keepsakes.RUN_FLAG] = {"id": "maras_bar_towel", "rank": 1, "family": "bulwark"}
	_derived.run_source = func() -> Variant: return run
	BondBook.new(_db, _profile).set_held("ysoldes_bone_die")
	assert_str(_flags.get_string("keepsake_held")).is_equal("maras_bar_towel")


func test_keepsake_held_absent_reads_empty() -> void:
	_absent("keepsake_held")
	assert_str(_flags.get_string("keepsake_held")).is_equal("")
	assert_bool(_pass(Fx.cond("keepsake_held", "!=", ""))).is_false()


# --- stakes ----------------------------------------------------------------------

func test_stakes_points_and_has_from_provider() -> void:
	_derived.set_provider("stakes_points", func(_k: String) -> Variant: return 4)
	_derived.set_provider("stakes_has", func(k: String) -> Variant: return k == "dim_lanterns")
	assert_bool(_pass(Fx.cond("stakes_points", ">=", 3))).is_true()
	assert_bool(_pass(Fx.cond("stakes_has.dim_lanterns", "==", true))).is_true()
	assert_bool(_pass(Fx.cond("stakes_has.heavy_purse", "==", true))).is_false()


func test_stakes_read_last_night_snapshot_without_live_run() -> void:
	BondBook.new(_db, _profile).set_last_night({"stakes_points": 5, "stakes": ["dim_lanterns"]})
	assert_int(_flags.get_int("stakes_points")).is_equal(5)
	assert_bool(_flags.get_bool("stakes_has.dim_lanterns")).is_true()


func test_stakes_absent_read_defaults() -> void:
	_absent("stakes_points")
	_absent("stakes_has")
	assert_int(_flags.get_int("stakes_points")).is_equal(0)
	assert_bool(_pass(Fx.cond("stakes_has.dim_lanterns", "==", true))).is_false()


func test_stakes_with_no_snapshot_read_defaults() -> void:
	assert_int(_flags.get_int("stakes_points")).is_equal(0)
	assert_bool(_flags.get_bool("stakes_has.anything")).is_false()


# --- assist ----------------------------------------------------------------------

func test_assist_on_from_provider() -> void:
	_derived.set_provider("assist_on", func(_k: String) -> Variant: return true)
	assert_bool(_pass(Fx.cond("assist_on", "==", true))).is_true()


func test_assist_absent_reads_false() -> void:
	_absent("assist_on")
	assert_bool(_pass(Fx.cond("assist_on", "==", true))).is_false()


# --- build family ----------------------------------------------------------------

func test_build_family_from_provider() -> void:
	_derived.set_provider("build_family", func(_k: String) -> Variant: return "gambler")
	assert_bool(_pass(Fx.cond("build_family", "==", "gambler"))).is_true()
	assert_bool(_pass(Fx.cond("build_family", "==", "bruiser"))).is_false()


func test_build_family_reads_last_night_snapshot() -> void:
	BondBook.new(_db, _profile).set_last_night({"build_family": "purse"})
	assert_str(_flags.get_string("build_family")).is_equal("purse")


func test_last_relic_reads_the_relics_of_the_last_night() -> void:
	# Arrange: the night-end snapshot of a night that carried the Weighted Die.
	var run := RunData.new()
	run.relics.append({"id": "weighted_die", "state": {}})
	BondBook.new(_db, _profile).set_last_night(BondNights.snapshot(run, _db))
	# Act and assert
	assert_bool(_pass(Fx.cond("last_relic.weighted_die", "==", true))).is_true()
	assert_bool(_pass(Fx.cond("last_relic.rattling_cup", "==", true))).is_false()


func test_last_relic_before_any_night_reads_false() -> void:
	assert_bool(_flags.get_bool("last_relic.weighted_die")).is_false()
	assert_bool(_flags.set_value("last_relic.weighted_die", true)).is_false()


func test_build_family_absent_reads_empty() -> void:
	_absent("build_family")
	assert_str(_flags.get_string("build_family")).is_equal("")


# --- quick restart ---------------------------------------------------------------

func test_quick_restarted_last_reads_profile_marker() -> void:
	_profile.tavern["last_start_was_quick"] = true
	assert_bool(_pass(Fx.cond("quick_restarted_last", "==", true))).is_true()
	_profile.tavern["last_start_was_quick"] = false
	assert_bool(_pass(Fx.cond("quick_restarted_last", "==", true))).is_false()


func test_quick_restarted_last_reads_profile_flag() -> void:
	_profile.flags["last_start_was_quick"] = true
	assert_bool(_flags.get_bool("quick_restarted_last")).is_true()


func test_quick_restarted_last_absent_reads_false() -> void:
	assert_bool(_flags.get_bool("quick_restarted_last")).is_false()


# --- rules -----------------------------------------------------------------------

func test_derived_flags_are_read_only() -> void:
	assert_bool(_flags.set_value("bond.mara", 3)).is_false()
	assert_bool(_flags.set_value("assist_on", true)).is_false()
	assert_int(_flags.get_int("bond.mara")).is_equal(0)
	assert_bool(_profile.flags.has("bond.mara")).is_false()


func test_grouped_conditions_work_with_derived_keys() -> void:
	BondBook.new(_db, _profile).set_step("pip", 3)
	_derived.set_provider("assist_on", func(_k: String) -> Variant: return false)
	assert_bool(_pass({"any": [Fx.cond("assist_on", "==", true), Fx.cond("bond.pip", ">=", 3)]})).is_true()
	assert_bool(_pass({"not": Fx.cond("bond.pip", ">=", 3)})).is_false()


func test_bond_scene_line_is_picked_over_story_line_once_step_reached() -> void:
	var lines: Array = [
		Fx.line("pip_idle", 1, [], false),
		Fx.line("pip_story", 4, [Fx.cond("runs_started", ">=", 0)]),
		Fx.line("pip_bond_1", 5, [Fx.cond("bond.pip", ">=", 1)]),
	]
	var db: GameDb = Bx.db({"dialogue/pip.json": Fx.speaker_file("pip", lines)})
	var profile := ProfileData.new()
	var flags := FlagStore.new(profile, db)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var sel := LineSelector.new(db, flags, profile.dialogue_history, rng)
	assert_str(str(sel.pick("pip")["id"])).is_equal("pip_story")
	BondBook.new(db, profile).set_step("pip", 1)
	assert_str(str(sel.pick("pip")["id"])).is_equal("pip_bond_1")
	assert_bool(sel.has_fresh_line("pip")).is_true()


func test_call_static_returns_null_for_missing_class() -> void:
	assert_object(DerivedFlags.call_static("NoSuchClassAnywhere", "points", [])).is_null()


func test_shipped_flags_register_every_derived_head() -> void:
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/flags.json"))
	var ids: Array = []
	for f: Dictionary in doc["flags"]:
		ids.append(str(f["id"]))
	for id: String in ["bond.*", "bond_rounds.*", "keepsake_owned.*", "keepsake_held", "stakes_points",
			"stakes_has.*", "assist_on", "build_family", "quick_restarted_last"]:
		assert_bool(ids.has(id)).override_failure_message("flags.json lacks " + id).is_true()


func test_two_steps_in_one_night_play_earlier_scene_first() -> void:
	var lines: Array = [
		Fx.line("tobin_idle", 1, [], false),
		Fx.line("tobin_bond_2", 5, [Fx.cond("bond.tobin", ">=", 2)]),
		Fx.line("tobin_bond_1", 5, [Fx.cond("bond.tobin", ">=", 1)]),
	]
	var db: GameDb = Bx.db({"dialogue/tobin.json": Fx.speaker_file("tobin", lines)})
	var profile := ProfileData.new()
	var flags := FlagStore.new(profile, db)
	BondBook.new(db, profile).set_step("tobin", 2)
	for seed_v: int in [1, 2, 3, 4, 5]:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_v
		var sel := LineSelector.new(db, flags, {}, rng)
		assert_str(str(sel.pick("tobin")["id"])).is_equal("tobin_bond_1")


func test_earliest_bond_step_leaves_other_ties_alone() -> void:
	var a: Dictionary = Fx.line("a", 3, [Fx.cond("deaths_total", ">=", 1)])
	var b: Dictionary = Fx.line("b", 3, [Fx.cond("runs_started", ">=", 1)])
	assert_int(LineSelector.earliest_bond_step([a, b] as Array[Dictionary]).size()).is_equal(2)
