extends GdUnitTestSuite
## Straight Back Down's rules (design/gdd/scorecard/recap-restart.md): when
## it is offered, which Tale it keeps, the quick-start flag, last night's
## carried choices, and what makes the tavern the default button.

const Nx = preload("res://tests/unit/narrative/narrative_fixtures.gd")

var _db: GameDb
var _profile: ProfileData
var _flags: FlagStore


func before_test() -> void:
	_db = Nx.db()
	_profile = ProfileData.new()
	_flags = FlagStore.new(_profile, _db)


func _ended_run() -> RunData:
	var run := RunData.new()
	run.run_id = 3
	run.status = RunData.STATUS_ENDED
	run.tale_id = "rat_court"
	run.last_result = {"outcome": "death"}
	return run


func _sbd() -> StraightBackDown:
	return StraightBackDown.new(_db, _profile, Nx.effects(), _flags)


# --- availability ------------------------------------------------------------

func test_offered_after_a_night_once_a_background_was_chosen() -> void:
	_flags.set_value("background", "brawler")
	assert_bool(_sbd().available(_ended_run())).is_true()


func test_not_offered_before_the_first_tavern_visit_is_done() -> void:
	assert_bool(_sbd().available(_ended_run())).is_false()


func test_not_offered_while_a_night_is_still_running() -> void:
	_flags.set_value("background", "brawler")
	var run: RunData = _ended_run()
	run.status = RunData.STATUS_ACTIVE
	assert_bool(_sbd().available(run)).is_false()
	assert_bool(_sbd().available(null)).is_false()


func test_not_offered_once_the_story_has_ended() -> void:
	_flags.set_value("background", "brawler")
	_flags.set_value("final_hand_won", true)
	assert_bool(_sbd().available(_ended_run())).is_false()


# --- the Tale ------------------------------------------------------------------

func test_keeps_last_nights_tale_when_it_is_still_unlocked() -> void:
	_flags.set_value("runs_started", 2)
	assert_str(_sbd().tale_for("rat_court", ["debt_called_in"])).is_equal("rat_court")


func test_draws_from_the_offer_when_the_last_tale_is_locked_or_gone() -> void:
	# rat_court needs runs_started >= 1; still 0 here.
	assert_str(_sbd().tale_for("rat_court", ["missing_brewer"])).is_equal("missing_brewer")
	assert_str(_sbd().tale_for("no_such_tale", ["missing_brewer"])).is_equal("missing_brewer")
	assert_str(_sbd().tale_for("", ["missing_brewer"])).is_equal("missing_brewer")
	assert_str(_sbd().tale_for("", [])).is_empty()


# --- the quick flag ----------------------------------------------------------

func test_start_stamps_the_quick_flag_from_the_options() -> void:
	StraightBackDown.stamp_start(_profile, {StraightBackDown.OPT_QUICK: true})
	assert_bool(StraightBackDown.was_quick(_profile)).is_true()
	StraightBackDown.stamp_start(_profile, {"tale_id": "rat_court"})
	assert_bool(StraightBackDown.was_quick(_profile)).is_false()


func test_an_old_save_without_the_flag_reads_as_the_cellar_door() -> void:
	var old := ProfileData.new()
	old.from_dict({"meta": {"embers": 12}})
	assert_bool(StraightBackDown.was_quick(old)).is_false()
	assert_bool(StraightBackDown.was_quick(null)).is_false()


# --- carried choices (QuickRestart) ------------------------------------------

func test_carry_over_reads_last_choices_defensively() -> void:
	_profile.tavern["last_stakes"] = {"id": "double"}
	_profile.tavern["keepsake_id"] = "lucky_button"
	var options: Dictionary = {}
	QuickRestart.carry_over(_profile, _db, options)
	assert_dict(options["stakes"]).is_equal({"id": "double"})
	assert_str(str(options["keepsake_id"])).is_equal("lucky_button")


func test_carry_over_copies_so_options_never_alias_the_profile() -> void:
	_profile.tavern["last_stakes"] = {"id": "double"}
	var options: Dictionary = {}
	QuickRestart.carry_over(_profile, _db, options)
	(options["stakes"] as Dictionary)["id"] = "changed"
	assert_str(str((_profile.tavern["last_stakes"] as Dictionary)["id"])).is_equal("double")


func test_carry_over_keeps_a_real_value_and_fills_an_empty_one() -> void:
	_profile.tavern["last_keepsake_id"] = "lucky_button"
	_profile.tavern["last_stakes"] = {"id": "double"}
	var options: Dictionary = {"keepsake_id": "", "stakes": {"id": "single"}}
	QuickRestart.carry_over(_profile, _db, options)
	assert_str(str(options["keepsake_id"])).is_equal("lucky_button")
	assert_dict(options["stakes"]).is_equal({"id": "single"})


func test_carry_over_with_nothing_to_carry_adds_nothing() -> void:
	var options: Dictionary = {}
	QuickRestart.carry_over(_profile, _db, options)
	assert_dict(options).is_empty()


# --- what waits in the tavern -----------------------------------------------

func _news(db: GameDb = null, run: RunData = null) -> Array[String]:
	var d: GameDb = db if db != null else _db
	return TavernNews.what_waits(d, _profile, run, Nx.effects(), {"news": {"min_line_priority": 4,
		"speakers": ["mara", "tobin"], "forge": true, "pinned_tales": true, "legacy_cards": true}})


func test_nothing_waits_for_a_player_with_no_embers_and_nothing_new() -> void:
	assert_array(_news()).is_empty()


func test_embers_for_a_forge_item_wait() -> void:
	_profile.add_embers(15)
	assert_array(_news()).contains([TavernNews.FORGE])


func test_a_pinned_tale_waits() -> void:
	_flags.set_value("hands_won", 2)
	assert_array(_news()).contains([TavernNews.PINNED])


func test_a_fresh_story_line_waits_but_an_idle_or_seen_one_does_not() -> void:
	var story := {"dialogue/mara.json": Nx.speaker_file("mara", [Nx.line("mara_beat", 4, []), Nx.line("mara_idle", 1, [], false)]),
		"dialogue/tobin.json": Nx.speaker_file("tobin", [Nx.line("tobin_quip", 3, [])])}
	var db: GameDb = Nx.db(story)
	assert_array(_news(db)).contains([TavernNews.STORY])
	_profile.dialogue_history = {"played": {"mara/mara_beat": 1}, "count": {"mara/mara_beat": 1}, "headlines": {}}
	assert_array(_news(db)).not_contains([TavernNews.STORY])


func test_a_line_the_night_itself_unlocks_counts() -> void:
	# The death is recorded on a copy, so a line waiting on deaths_total
	# shows as news before the tavern has recorded it.
	var story := {"dialogue/mara.json": Nx.speaker_file("mara", [Nx.line("mara_first_death", 4, [Nx.cond("deaths_total", ">=", 1)])])}
	var db: GameDb = Nx.db(story)
	assert_array(_news(db)).not_contains([TavernNews.STORY])
	assert_array(_news(db, _ended_run())).contains([TavernNews.STORY])
	# Asking changed nothing.
	assert_int(int(_profile.get_flag("deaths_total", 0))).is_equal(0)


func test_a_class_reveal_waits() -> void:
	_profile.legacy[Legacy.REVEAL_PENDING] = "hedge_witch"
	assert_array(_news()).contains([TavernNews.LEGACY])


# --- skippable waits in the tavern ---------------------------------------------

class FakeDie:
	extends RefCounted
	var skipped: int = 0

	func skip_tumble() -> void:
		skipped += 1


func _key(pressed: bool, echo: bool = false) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = KEY_SPACE
	e.pressed = pressed
	e.echo = echo
	return e


func test_a_press_is_a_fresh_key_button_click_or_touch() -> void:
	assert_bool(StraightBackDown.is_press(_key(true))).is_true()
	assert_bool(StraightBackDown.is_press(_key(false))).is_false()
	assert_bool(StraightBackDown.is_press(_key(true, true))).is_false()
	var pad := InputEventJoypadButton.new()
	pad.pressed = true
	assert_bool(StraightBackDown.is_press(pad)).is_true()
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	assert_bool(StraightBackDown.is_press(touch)).is_true()
	assert_bool(StraightBackDown.is_press(InputEventMouseMotion.new())).is_false()
	assert_bool(StraightBackDown.is_press(null)).is_false()


func test_a_press_lands_the_fortune_die() -> void:
	var die := FakeDie.new()
	assert_bool(StraightBackDown.skip_wait(die, _key(true))).is_true()
	assert_int(die.skipped).is_equal(1)
	assert_bool(StraightBackDown.skip_wait(die, _key(false))).is_false()
	assert_int(die.skipped).is_equal(1)


func test_a_press_finishes_the_cellar_door_fade_and_runs_its_callback() -> void:
	var host := Node.new()
	add_child(host)
	var done: Array[bool] = [false]
	var tw: Tween = host.create_tween()
	tw.tween_interval(5.0)
	tw.tween_callback(func() -> void: done[0] = true)
	assert_bool(StraightBackDown.skip_wait(tw, _key(true))).is_true()
	assert_bool(done[0]).is_true()
	# Finished: a second press has nothing to skip.
	assert_bool(StraightBackDown.skip_wait(tw, _key(true))).is_false()
	host.free()


func test_nothing_to_skip_does_nothing() -> void:
	assert_bool(StraightBackDown.skip_wait(null, _key(true))).is_false()
	assert_bool(StraightBackDown.skip_wait(RefCounted.new(), _key(true))).is_false()
