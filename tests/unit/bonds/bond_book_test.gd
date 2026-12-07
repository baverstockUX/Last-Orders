extends GdUnitTestSuite
## BondBook: points sources, presence, rounds, keepsake ownership, choice,
## the hand-over safety net and new-story survival
## (design/gdd/scorecard/bonds-keepsakes.md rules 1 to 7).

const Bx = preload("res://tests/unit/bonds/bond_fixtures.gd")

var _db: GameDb
var _profile: ProfileData
var _book: BondBook


func before_test() -> void:
	_db = Bx.db()
	_profile = ProfileData.new()
	_book = BondBook.new(_db, _profile)


func test_fresh_profile_has_every_patron_at_step_zero() -> void:
	for p: String in _book.patrons():
		assert_int(_book.step(p)).is_equal(0)
	assert_array(_book.owned()).is_empty()
	assert_str(_book.chosen()).is_equal("")


func test_death_night_gives_present_patrons_night_and_death_points() -> void:
	var moved: Dictionary = _book.on_night_ended("death", false)
	assert_int(_book.points("mara")).is_equal(2)
	assert_int(_book.points("pip")).is_equal(2)
	assert_int(_book.points("hal")).is_equal(0)
	assert_dict(moved).is_empty()


func test_hal_counts_once_his_flag_is_set() -> void:
	var flags := FlagStore.new(_profile, _db)
	flags.set_value("brenna_brother_found", true)
	_book.on_night_ended("death", false, flags)
	assert_int(_book.points("hal")).is_equal(2)


func test_finished_tale_gives_teller_extra_points() -> void:
	_book.on_night_ended("death", true)
	assert_int(_book.points("tobin")).is_equal(5)
	assert_int(_book.step("tobin")).is_equal(1)
	assert_int(_book.points("mara")).is_equal(2)


func test_talk_counts_once_per_visit() -> void:
	assert_bool(_book.on_talk("ysolde", 3)).is_true()
	assert_bool(_book.on_talk("ysolde", 3)).is_false()
	assert_int(_book.points("ysolde")).is_equal(2)
	assert_bool(_book.on_talk("ysolde", 4)).is_true()
	assert_int(_book.points("ysolde")).is_equal(4)


func test_talk_to_unknown_speaker_does_nothing() -> void:
	assert_bool(_book.on_talk("croupier", 1)).is_false()


func test_step_reached_emits_once_per_step_gained() -> void:
	var seen: Array = []
	_book.step_reached.connect(func(p: String, s: int) -> void: seen.append([p, s]))
	_book.add_points("pip", 20)
	assert_array(seen).is_equal([["pip", 1], ["pip", 2]])


func test_points_stop_at_last_step() -> void:
	_book.add_points("mara", 500)
	assert_int(_book.points("mara")).is_equal(75)
	assert_int(_book.add_points("mara", 10)).is_equal(0)
	assert_int(_book.points("mara")).is_equal(75)


func test_round_spends_embers_and_is_once_per_visit() -> void:
	_profile.add_embers(40)
	assert_bool(_book.buy_round("pip", 2)).is_true()
	assert_int(_profile.embers).is_equal(25)
	assert_int(_book.points("pip")).is_equal(2)
	assert_int(_book.rounds("pip")).is_equal(1)
	assert_bool(_book.buy_round("mara", 2)).is_false()
	assert_bool(_book.buy_round("mara", 3)).is_true()


func test_round_refused_when_short_of_embers() -> void:
	_profile.add_embers(10)
	assert_bool(_book.buy_round("pip", 1)).is_false()
	assert_int(_profile.embers).is_equal(10)
	assert_int(_book.points("pip")).is_equal(0)


func test_round_refused_at_last_step() -> void:
	_profile.add_embers(40)
	_book.set_step("pip", 4)
	assert_bool(_book.can_buy_round("pip", 1)).is_false()


func test_give_and_choose_keepsake() -> void:
	assert_bool(_book.choose("ysoldes_bone_die")).is_false()
	assert_bool(_book.give("ysoldes_bone_die")).is_true()
	assert_bool(_book.give("ysoldes_bone_die")).is_false()
	assert_bool(_book.give("no_such_thing")).is_false()
	assert_bool(_book.choose("ysoldes_bone_die")).is_true()
	assert_str(_book.chosen()).is_equal("ysoldes_bone_die")
	assert_str(BondBook.chosen_on(_profile)).is_equal("ysoldes_bone_die")
	assert_bool(_book.choose("")).is_true()
	assert_str(_book.chosen()).is_equal("")


func test_rank_follows_patron_step() -> void:
	_book.give("ysoldes_bone_die")
	_book.set_step("ysolde", 2)
	assert_int(_book.rank("ysoldes_bone_die")).is_equal(1)
	_book.set_step("ysolde", 3)
	assert_int(_book.rank("ysoldes_bone_die")).is_equal(2)
	_book.set_step("ysolde", 4)
	assert_int(_book.rank("ysoldes_bone_die")).is_equal(3)


func test_safety_net_gives_keepsake_without_handover_scene() -> void:
	_book.set_step("mara", 2)
	_book.set_step("ysolde", 1)
	var given: Array[String] = _book.give_missing(func(_id: String) -> bool: return false)
	assert_array(given).is_equal(["maras_bar_towel"])
	assert_bool(_book.owns("ysoldes_bone_die")).is_false()


func test_safety_net_waits_for_handover_scene() -> void:
	var db: GameDb = Bx.db({"dialogue/ysolde.json": Bx.handover_speaker("ysolde", "ysoldes_bone_die")})
	var book := BondBook.new(db, _profile)
	book.set_step("ysolde", 2)
	assert_bool(book.has_handover("ysoldes_bone_die")).is_true()
	assert_array(book.give_missing_handovers()).is_empty()
	assert_bool(book.owns("ysoldes_bone_die")).is_false()


func test_new_story_resets_bonds_but_keeps_keepsakes() -> void:
	_book.set_step("ysolde", 3)
	_book.give("ysoldes_bone_die")
	_book.choose("ysoldes_bone_die")
	_profile.reset()
	var book := BondBook.new(_db, _profile)
	assert_int(book.step("ysolde")).is_equal(0)
	assert_bool(book.owns("ysoldes_bone_die")).is_true()
	assert_str(book.chosen()).is_equal("ysoldes_bone_die")
	assert_int(book.rank("ysoldes_bone_die")).is_equal(1)


func test_wipe_all_clears_keepsakes() -> void:
	_book.give("ysoldes_bone_die")
	_profile.wipe_all()
	assert_bool(BondBook.new(_db, _profile).owns("ysoldes_bone_die")).is_false()


func test_bonds_survive_save_round_trip() -> void:
	_book.add_points("brenna", 20)
	_book.give("maras_bar_towel")
	var copy := ProfileData.new()
	copy.from_dict(JSON.parse_string(JSON.stringify(_profile.to_dict())))
	var book := BondBook.new(_db, copy)
	assert_int(book.step("brenna")).is_equal(2)
	assert_bool(book.owns("maras_bar_towel")).is_true()


func test_old_save_without_bonds_loads_empty() -> void:
	var d: Dictionary = ProfileData.new().to_dict()
	d.erase("bonds")
	var p := ProfileData.new()
	p.from_dict(d)
	var book := BondBook.new(_db, p)
	assert_int(book.step("mara")).is_equal(0)
	assert_array(book.owned()).is_empty()
	assert_str(BondBook.chosen_on(p)).is_equal("")


func test_give_keepsake_effect_through_dialogue_flags() -> void:
	var reg: EffectRegistry = Bx.effects()
	var ctx := EffectContext.new(_db)
	ctx.extra = {"flags": FlagStore.new(_profile, _db)}
	reg.apply_all([{"type": "give_keepsake", "keepsake": "maras_bar_towel"}], ctx)
	assert_bool(_book.owns("maras_bar_towel")).is_true()


func test_handover_scene_plays_and_gives_keepsake() -> void:
	var db: GameDb = Bx.db({"dialogue/ysolde.json": Bx.handover_speaker("ysolde", "ysoldes_bone_die")})
	var flags := FlagStore.new(_profile, db)
	BondBook.new(db, _profile).set_step("ysolde", 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var sel := LineSelector.new(db, flags, _profile.dialogue_history, rng)
	var runner := DialogueRunner.new(db, flags, sel, Bx.effects())
	var first: Dictionary = runner.start("ysolde")
	assert_str(str(first["line_id"])).is_equal("ysolde_bond_2")
	var second: Dictionary = runner.advance()
	assert_str(str(second["line_id"])).is_equal("ysolde_bond_2_b")
	runner.advance()
	assert_bool(BondBook.new(db, _profile).owns("ysoldes_bone_die")).is_true()


func test_round_line_prefers_bond_specific_line_then_reusable() -> void:
	var db: GameDb = Bx.db({"dialogue/pip.json": Bx.handover_speaker("pip", "maras_bar_towel")})
	var flags := FlagStore.new(_profile, db)
	BondBook.new(db, _profile).set_step("pip", 3)
	assert_str(BondTavern.round_line(db, flags, _profile, "pip")).is_equal("Line pip_round_close.")
	assert_str(BondTavern.round_line(db, flags, _profile, "pip")).is_equal("Line pip_round_any.")


func test_round_line_falls_back_to_stock_thanks() -> void:
	var flags := FlagStore.new(_profile, _db)
	assert_str(BondTavern.round_line(_db, flags, _profile, "tobin")).is_equal("Much obliged.")
