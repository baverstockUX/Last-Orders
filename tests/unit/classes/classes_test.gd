extends GdUnitTestSuite
## The second class (design/gdd/veterans-and-classes.md rule 8): class data,
## its application at run start, the one-time unlock, the new story reset,
## the class row's visibility and the save round trip. Uses the shipped data
## (VeteranTestData.db), like the Veteran tests.

var _db: GameDb
var _profile: ProfileData
var _flags: FlagStore


func before_test() -> void:
	_db = VeteranTestData.db()
	_profile = ProfileData.new()
	_flags = FlagStore.new(_profile, _db)


func _fresh_run() -> RunData:
	var run := RunData.new()
	run.level = 1
	for s: String in NarrativeEffects.STATS:
		run.stat_mods[s] = 0
	run.max_hp = Progression.new(_db).base_max_hp(1)
	run.hp = run.max_hp
	run.weapon_id = "shortsword"
	run.run_stats = {"max_hp_flat": 0}
	return run


func _ctx(run: RunData) -> EffectContext:
	var ctx := EffectContext.new(_db)
	ctx.run = run
	ctx.profile = _profile
	ctx.extra = {"flags": _flags}
	return ctx


func _win_story() -> void:
	_profile.set_flag("final_hand_won", true)


# ---------------------------------------------------------------- data

func test_shipped_classes_load_with_one_default() -> void:
	assert_int(_db.error_count()).override_failure_message("\n".join(_db.error_lines())).is_equal(0)
	var classes := PlayerClasses.new(_db, _profile)
	assert_str(classes.default_id()).is_equal("newcomer")
	assert_bool(_db.has_entry(&"classes", "hedge_witch")).is_true()
	assert_str(classes.kit_line("hedge_witch")).is_not_empty()


# ---------------------------------------------------------------- application

func test_hedge_witch_kit_applies_stats_hp_weapon_spell_and_hedgecraft() -> void:
	var run := _fresh_run()
	var reg := EffectRegistry.new()
	Composition.register_effects(reg)
	var n: int = PlayerClasses.new(_db, _profile).apply(run, "hedge_witch", reg, _ctx(run))
	assert_int(n).is_equal(2)
	assert_str(run.class_id).is_equal("hedge_witch")
	assert_int(int(run.stat_mods["wits"])).is_equal(2)
	assert_int(int(run.stat_mods["might"])).is_equal(0)
	assert_int(run.max_hp).is_equal(80)
	assert_int(run.hp).is_equal(80)
	assert_str(run.weapon_id).is_equal("oak_staff")
	assert_int(run.weapon_tier).is_equal(0)
	assert_str(run.spell_id).is_equal("firebolt")
	assert_int(RunModifiers.value(run, "kill_mana")).is_equal(5)
	assert_int(RunModifiers.value(run, "spell_cost_pct")).is_equal(-15)
	assert_dict(run.run_flags["mod.kill_mana"]).is_equal({"value": 5, "act": 0, "uses": 0})


func test_class_hp_survives_a_max_hp_refresh() -> void:
	var run := _fresh_run()
	PlayerClasses.new(_db, _profile).apply(run, "hedge_witch")
	Progression.new(_db).refresh_max_hp(run, ModifierStack.from_run(run, _db))
	assert_int(run.max_hp).is_equal(80)


func test_might_floors_before_the_background_bonus() -> void:
	var run := _fresh_run()
	var reg := EffectRegistry.new()
	Composition.register_effects(reg)
	_profile.legacy = {"classes_unlocked": ["hedge_witch"], "class_select_open": true}
	var meta := MetaRunStart.new(_db, _profile, _flags, reg)
	meta.apply_extras(run, {"background_id": "brawler", "class_id": "hedge_witch"})
	assert_int(int(run.stat_mods["might"])).is_equal(1)
	assert_int(int(run.stat_mods["wits"])).is_equal(2)
	assert_str(run.class_id).is_equal("hedge_witch")


func test_newcomer_leaves_the_run_alone() -> void:
	var run := _fresh_run()
	PlayerClasses.new(_db, _profile).apply(run, "newcomer")
	assert_str(run.class_id).is_equal("newcomer")
	assert_int(run.max_hp).is_equal(100)
	assert_str(run.weapon_id).is_equal("shortsword")
	assert_str(run.spell_id).is_empty()


func test_flow_options_carry_the_selected_class_kit() -> void:
	_profile.legacy = {"classes_unlocked": ["hedge_witch"], "class_select_open": true}
	_profile.tavern["class_id"] = "hedge_witch"
	var opts: Dictionary = MetaRunStart.new(_db, _profile, _flags, null).flow_options({})
	assert_str(opts["class_id"]).is_equal("hedge_witch")
	assert_str(opts["weapon_id"]).is_equal("oak_staff")
	assert_str(opts["spell_id"]).is_equal("firebolt")


func test_a_locked_class_is_never_used() -> void:
	_profile.tavern["class_id"] = "hedge_witch"
	var opts: Dictionary = MetaRunStart.new(_db, _profile, _flags, null).flow_options({"class_id": "hedge_witch"})
	assert_str(opts["class_id"]).is_equal("newcomer")
	assert_bool(opts.has("weapon_id")).is_false()


func test_sprite_falls_back_to_the_newcomer_sheet_when_art_is_missing() -> void:
	assert_str(PlayerClasses.entity_of("res://assets/art/sprites/hedge_witch/sprite.json")).is_equal("hedge_witch")
	assert_str(PlayerClasses.entity_of("res://elsewhere/x.png")).is_empty()
	var look: String = PlayerClasses.sprite_entity(_db, "hedge_witch")
	var expected: String = "hedge_witch" if SpriteLibrary.has_art("hedge_witch") else "newcomer"
	assert_str(look).is_equal(expected)
	assert_str(PlayerClasses.sprite_entity(_db, "no_such_class")).is_equal("newcomer")


# ---------------------------------------------------------------- unlock

func test_nothing_unlocks_before_the_final_hand() -> void:
	var legacy := Legacy.new(_db, _profile, _flags)
	assert_array(legacy.record_story_end()).is_empty()
	assert_int(legacy.stories_completed()).is_equal(0)
	assert_bool(legacy.new_story_offered()).is_false()


func test_the_final_hand_unlocks_once_only() -> void:
	_win_story()
	var legacy := Legacy.new(_db, _profile, _flags)
	assert_array(legacy.record_story_end()).contains_exactly(["hedge_witch"])
	assert_array(legacy.record_story_end()).is_empty()
	assert_array(Legacy.new(_db, _profile, _flags).record_story_end()).is_empty()
	assert_int(legacy.stories_completed()).is_equal(1)
	assert_array(_profile.legacy["classes_unlocked"]).contains_exactly(["hedge_witch"])
	assert_str(legacy.pending_reveal()).is_equal("hedge_witch")
	assert_bool(legacy.new_story_offered()).is_true()
	assert_str(legacy.offered_class()).is_equal("hedge_witch")


func test_the_reveal_card_is_built_once() -> void:
	_win_story()
	Legacy.new(_db, _profile, _flags).record_story_end()
	var cues: Array = []
	var card: RevealCard = LegacyCards.class_reveal(_db, _profile)
	assert_object(card).is_not_null()
	assert_str(card.heading).is_not_empty()
	assert_bool(card.text.contains("The Hedge Witch")).is_true()
	assert_str(String(card.cue)).is_equal("unlock_class")
	card.free()
	assert_object(LegacyCards.class_reveal(_db, _profile)).is_null()


func test_veteran_reveal_shows_once_when_the_gate_opens() -> void:
	assert_object(LegacyCards.veteran_reveal(_db, _profile)).is_null()
	_profile.set_flag("runs_started", _db.balance_int("veteran", "runs_required", 5))
	var card: RevealCard = LegacyCards.veteran_reveal(_db, _profile)
	assert_object(card).is_not_null()
	assert_str(String(card.cue)).is_equal("unlock_veteran")
	assert_bool(card.text.contains("Chain Flail")).is_true()
	card.free()
	assert_bool(bool(_profile.legacy["veteran_seen"])).is_true()
	assert_object(LegacyCards.veteran_reveal(_db, _profile)).is_null()


# ---------------------------------------------------------------- new story

func test_new_story_resets_but_keeps_legacy_settings_and_onboarding() -> void:
	_win_story()
	_profile.add_embers(240)
	_profile.set_forge_level("mail_shirt", 2)
	_profile.unlock(&"weapons", "warhammer")
	_profile.set_flag("runs_started", 14)
	_profile.set_flag("hands_won", 3)
	_profile.set_setting("volume_music", 35)
	_profile.onboarding = {"seen": {"tavern_welcome": true}}
	_profile.dialogue_history = {"mara": ["m1"]}
	var legacy := Legacy.new(_db, _profile, _flags)
	legacy.record_story_end()
	legacy.begin_new_story("hedge_witch")
	assert_int(_profile.embers).is_equal(0)
	assert_dict(_profile.forge).is_empty()
	assert_bool(_profile.is_unlocked(&"weapons", "warhammer")).is_false()
	assert_int(int(_profile.get_flag("runs_started", 0))).is_equal(0)
	assert_bool(_profile.get_flag("final_hand_won", false) == true).is_false()
	assert_dict(_profile.dialogue_history).is_empty()
	assert_int(int(_profile.get_setting("volume_music"))).is_equal(35)
	assert_dict(_profile.onboarding).is_equal({"seen": {"tavern_welcome": true}})
	assert_int(int(_profile.legacy["stories_completed"])).is_equal(1)
	assert_array(_profile.legacy["classes_unlocked"]).contains_exactly(["hedge_witch"])
	assert_bool(bool(_profile.legacy["class_select_open"])).is_true()
	assert_bool(_profile.get_flag("veteran_open", false) == true).is_true()
	assert_bool(VeteranGate.is_open(_db, _profile, null, false)).is_true()
	assert_str(str(_profile.tavern["class_id"])).is_equal("hedge_witch")
	assert_str(PlayerClasses.new(_db, _profile).selected()).is_equal("hedge_witch")
	assert_bool(legacy.new_story_offered()).is_false()


func test_a_second_story_counts_again_without_a_second_unlock() -> void:
	_win_story()
	var legacy := Legacy.new(_db, _profile, _flags)
	legacy.record_story_end()
	legacy.begin_new_story("hedge_witch")
	_win_story()
	assert_array(legacy.record_story_end()).is_empty()
	assert_int(legacy.stories_completed()).is_equal(2)
	assert_array(_profile.legacy["classes_unlocked"]).contains_exactly(["hedge_witch"])


# ---------------------------------------------------------------- class row

func test_class_row_hidden_until_the_new_story() -> void:
	var classes := PlayerClasses.new(_db, _profile)
	assert_bool(classes.row_visible()).is_false()
	_profile.legacy = {"classes_unlocked": ["hedge_witch"]}
	assert_bool(classes.row_visible()).is_false()
	assert_array(classes.selectable()).contains_exactly(["newcomer"])
	assert_str(classes.selected()).is_equal("newcomer")
	_profile.legacy["class_select_open"] = true
	assert_bool(classes.row_visible()).is_true()
	assert_array(classes.selectable()).contains_exactly(["newcomer", "hedge_witch"])


func test_choose_remembers_only_selectable_classes() -> void:
	var dir := TavernDirector.new(_db, _profile, _flags)
	assert_bool(dir.choose_class("hedge_witch")).is_false()
	_profile.legacy = {"classes_unlocked": ["hedge_witch"], "class_select_open": true}
	assert_bool(dir.choose_class("hedge_witch")).is_true()
	assert_str(str(_profile.tavern["class_id"])).is_equal("hedge_witch")
	assert_str(_flags.get_string("hero_class")).is_equal("hedge_witch")
	assert_str(str(dir.run_options(null)["class_id"])).is_equal("hedge_witch")
	assert_bool(dir.choose_class("newcomer")).is_true()
	assert_str(str(dir.run_options(null)["class_id"])).is_equal("newcomer")


func test_background_panel_shows_the_class_row_only_when_open() -> void:
	var unlocks := Unlocks.new(_db, _flags)
	var closed := BackgroundPanel.new(unlocks, "", PlayerClasses.new(_db, _profile))
	assert_bool(closed.has_class_row()).is_false()
	closed.free()
	_profile.legacy = {"classes_unlocked": ["hedge_witch"], "class_select_open": true}
	var open := BackgroundPanel.new(unlocks, "", PlayerClasses.new(_db, _profile), "Who are you tonight?")
	assert_bool(open.has_class_row()).is_true()
	assert_str(open.title).is_equal("Who are you tonight?")
	var root: Control = auto_free(Control.new())
	add_child(root)
	root.add_child(open)
	assert_array(open.class_buttons.keys()).contains_exactly(["newcomer", "hedge_witch"])
	var picked: Array = []
	open.class_chosen.connect(func(id: String) -> void: picked.append(id))
	(open.class_buttons["hedge_witch"] as Button).pressed.emit()
	assert_array(picked).contains_exactly(["hedge_witch"])
	assert_object((open.class_buttons["hedge_witch"] as Button).get_node_or_null(^"Tick")).is_not_null()


# ---------------------------------------------------------------- saves

func test_class_id_and_legacy_survive_a_save_round_trip() -> void:
	var run := RunData.new()
	run.run_id = 3
	run.class_id = "hedge_witch"
	var run_copy := RunData.new()
	run_copy.from_dict(JSON.parse_string(JSON.stringify(run.to_dict())))
	assert_str(run_copy.class_id).is_equal("hedge_witch")
	_profile.legacy = {"classes_unlocked": ["hedge_witch"], "stories_completed": 1, "class_select_open": true, "veteran_seen": true}
	_profile.tavern["class_id"] = "hedge_witch"
	var copy := ProfileData.new()
	copy.from_dict(JSON.parse_string(JSON.stringify(_profile.to_dict())))
	assert_array(copy.legacy["classes_unlocked"]).contains_exactly(["hedge_witch"])
	assert_int(int(copy.legacy["stories_completed"])).is_equal(1)
	assert_bool(bool(copy.legacy["class_select_open"])).is_true()
	assert_str(PlayerClasses.new(_db, copy).selected()).is_equal("hedge_witch")


func test_an_old_save_without_legacy_reads_as_empty() -> void:
	var copy := ProfileData.new()
	copy.from_dict({"meta": {"embers": 5}, "flags": {"final_hand_won": true}})
	assert_dict(copy.legacy).is_empty()
	assert_array(Legacy.new(_db, copy).record_story_end()).contains_exactly(["hedge_witch"])
