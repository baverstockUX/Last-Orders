extends GdUnitTestSuite
## GentleNights and GentleOffer: the night-start and night-end hooks, the
## Steadying fall count, feats noted not blocked, the offer state machine,
## the results line and the profile field (gentle-nights.md).


func _db() -> GameDb:
	return DataFactory.db({
		"balance/assist.json": AssistFixture.file(),
		"balance/luck.json": DataFactory.balance_file("luck", {"luck_max": 3}),
	})


func _run(act: int = 1) -> RunData:
	var r := RunData.new()
	r.run_id = 4
	r.status = RunData.STATUS_ACTIVE
	r.act = act
	return r


# ------------------------------------------------------------ night start

func test_run_start_adds_luck_and_notes_the_night() -> void:
	var p: ProfileData = AssistFixture.profile({Assist.KEY_LUCK: 2})
	var r: RunData = _run()
	r.luck = 0
	assert_int(GentleNights.on_run_start(r, p, _db())).is_equal(2)
	assert_int(r.luck).is_equal(2)
	assert_bool(GentleNights.is_gentle(r)).is_true()


func test_run_start_luck_is_capped() -> void:
	var p: ProfileData = AssistFixture.profile({Assist.KEY_LUCK: 2})
	var r: RunData = _run()
	r.luck = 2
	GentleNights.on_run_start(r, p, _db())
	assert_int(r.luck).is_equal(3)


func test_run_start_without_help_is_an_ordinary_night() -> void:
	var p: ProfileData = AssistFixture.profile()
	var r: RunData = _run()
	assert_int(GentleNights.on_run_start(r, p, _db())).is_equal(0)
	assert_bool(GentleNights.is_gentle(r)).is_false()


func test_help_switched_on_mid_night_marks_it_and_never_unmarks() -> void:
	var p: ProfileData = AssistFixture.profile()
	var r: RunData = _run()
	GentleNights.on_run_start(r, p, _db())
	p.set_setting(Assist.KEY_TELL, 150)
	GentleNights.note_settings(r, p, _db())
	assert_bool(GentleNights.is_gentle(r)).is_true()
	p.set_setting(Assist.KEY_TELL, 100)
	GentleNights.note_settings(r, p, _db())
	assert_bool(GentleNights.is_gentle(r)).is_true()


# -------------------------------------------------------------- night end

func test_death_with_steadying_counts_a_fall() -> void:
	var p: ProfileData = AssistFixture.profile({Assist.KEY_STEADYING: true})
	var r: RunData = _run()
	assert_bool(GentleNights.on_run_end(r, p, _db(), &"death")).is_true()
	GentleNights.on_run_end(_run(), p, _db(), &"death")
	assert_int(int(p.assist[Assist.STEADYING_FALLS])).is_equal(2)
	assert_float(GentleNights.assist_for(p, _db()).steadying_resist()).is_equal_approx(0.04, 0.0001)


func test_win_or_abandon_counts_no_fall() -> void:
	var p: ProfileData = AssistFixture.profile({Assist.KEY_STEADYING: true})
	GentleNights.on_run_end(_run(), p, _db(), &"victory")
	GentleNights.on_run_end(_run(), p, _db(), &"abandon")
	assert_int(int(p.assist.get(Assist.STEADYING_FALLS, 0))).is_equal(0)


func test_reset_steadying() -> void:
	var p: ProfileData = AssistFixture.profile({Assist.KEY_STEADYING: true})
	p.assist[Assist.STEADYING_FALLS] = 7
	GentleNights.reset_steadying(p)
	assert_int(GentleNights.assist_for(p, _db()).steadying_pct()).is_equal(0)


func test_night_end_without_help_is_not_gentle() -> void:
	assert_bool(GentleNights.on_run_end(_run(), AssistFixture.profile(), _db(), &"victory")).is_false()


# ------------------------------------------------------------------ feats

func test_feats_on_a_gentle_night_are_noted_not_withheld() -> void:
	var p: ProfileData = AssistFixture.profile()
	var r: RunData = _run()
	r.run_flags[GentleNights.RUN_FLAG] = true
	GentleNights.mark_feats(r, p, ["first_pour", "first_pour", "deep_cellar"])
	assert_bool(GentleNights.feat_was_gentle(p, "first_pour")).is_true()
	assert_int((p.feats[GentleNights.FEATS_KEY] as Array).size()).is_equal(2)


func test_feats_on_an_ordinary_night_are_not_noted() -> void:
	var p: ProfileData = AssistFixture.profile()
	GentleNights.mark_feats(_run(), p, ["first_pour"])
	assert_bool(GentleNights.feat_was_gentle(p, "first_pour")).is_false()


func test_feat_mark_names_only_feats_earned_gently() -> void:
	# Arrange
	var p: ProfileData = AssistFixture.profile()
	var r: RunData = _run()
	r.run_flags[GentleNights.RUN_FLAG] = true
	GentleNights.mark_feats(r, p, ["first_pour"])
	# Act and assert
	assert_str(GentleNights.feat_mark(p, _db(), "first_pour")).is_equal("Earned on a Gentle Night")
	assert_str(GentleNights.feat_mark(p, _db(), "deep_cellar")).is_equal("")
	assert_str(GentleNights.feat_mark(p, null, "first_pour")).is_equal("")


func test_mara_tab_row_shows_the_gentle_mark() -> void:
	# Arrange: a one-feat book, done on a Gentle Night.
	var feats: Dictionary = {"list": [{"id": "first_pour", "title": "First Pour", "type": "once", "tier": 1,
		"params": {"event": "node_completed"}}]}
	var db: GameDb = DataFactory.db({"balance/assist.json": AssistFixture.file(),
		"balance/feats.json": DataFactory.balance_file("feats", feats)})
	var p: ProfileData = AssistFixture.profile()
	var r: RunData = _run()
	r.run_flags[GentleNights.RUN_FLAG] = true
	FeatService.evaluate(r, p, db, "node_completed", {"kind": "fight"})
	var panel: FeatsPanel = auto_free(FeatsPanel.new(FeatBook.from_db(db, p), p, db))
	# Act
	var row: FeatsRow = auto_free(FeatsRow.new(FeatBook.from_db(db, p), "first_pour"))
	row.mark_gentle(panel.gentle_mark("first_pour"))
	# Assert
	assert_str(panel.gentle_mark("first_pour")).is_equal("Earned on a Gentle Night")
	assert_str(row.tooltip_text).contains("Earned on a Gentle Night")
	row.mark_gentle("")
	assert_str(row.tooltip_text).not_contains("Gentle")


func test_feat_service_completes_feats_on_a_gentle_night() -> void:
	var feats: Dictionary = {"list": [{"id": "first_pour", "title": "First Pour", "type": "once", "tier": 1,
		"params": {"event": "node_completed"}}]}
	var db: GameDb = DataFactory.db({"balance/assist.json": AssistFixture.file(),
		"balance/feats.json": DataFactory.balance_file("feats", feats)})
	var p: ProfileData = AssistFixture.profile()
	var r: RunData = _run()
	r.run_flags[GentleNights.RUN_FLAG] = true
	var fresh: Array[String] = FeatService.evaluate(r, p, db, "node_completed", {"kind": "fight"})
	assert_array(fresh).contains(["first_pour"])
	assert_bool(FeatBook.from_db(db, p).is_done("first_pour")).is_true()
	assert_bool(GentleNights.feat_was_gentle(p, "first_pour")).is_true()


# ------------------------------------------------------------------ master

func test_master_switch_writes_preset_and_clears() -> void:
	var p: ProfileData = AssistFixture.profile()
	GentleNights.set_master(p, _db(), true)
	var a: Assist = GentleNights.assist_for(p, _db())
	assert_bool(a.is_on()).is_true()
	assert_int(a.starting_luck()).is_equal(1)
	GentleNights.set_master(p, _db(), false)
	assert_bool(GentleNights.assist_for(p, _db()).is_on()).is_false()


# ------------------------------------------------------------------- offer

func test_offer_after_three_early_deaths_in_a_row() -> void:
	var rec: Dictionary = {}
	var cfg: Dictionary = AssistFixture.cfg()
	for i: int in AssistFixture.OFFER_DEATHS - 1:
		GentleOffer.record(rec, cfg, "death", 1, false)
	assert_bool(GentleOffer.due(rec, cfg, false)).is_false()
	GentleOffer.record(rec, cfg, "death", 1, false)
	assert_bool(GentleOffer.due(rec, cfg, false)).is_true()
	assert_bool(GentleOffer.due(rec, cfg, true)).is_false()


func test_a_later_death_or_a_win_breaks_the_streak_and_abandon_does_not() -> void:
	var rec: Dictionary = {}
	var cfg: Dictionary = AssistFixture.cfg()
	GentleOffer.record(rec, cfg, "death", 1, false)
	GentleOffer.record(rec, cfg, "abandon", 1, false)
	GentleOffer.record(rec, cfg, "death", 1, false)
	assert_int(int(rec[GentleNights.DEATH_STREAK])).is_equal(2)
	GentleOffer.record(rec, cfg, "death", 2, false)
	assert_int(int(rec[GentleNights.DEATH_STREAK])).is_equal(0)
	GentleOffer.record(rec, cfg, "death", 1, false)
	GentleOffer.record(rec, cfg, "victory", 3, false)
	assert_int(int(rec[GentleNights.DEATH_STREAK])).is_equal(0)


func test_deaths_with_help_on_do_not_count() -> void:
	var rec: Dictionary = {}
	for i: int in 5:
		GentleOffer.record(rec, AssistFixture.cfg(), "death", 1, true)
	assert_int(int(rec[GentleNights.DEATH_STREAK])).is_equal(0)


func test_not_now_is_remembered_for_good() -> void:
	var rec: Dictionary = {GentleNights.DEATH_STREAK: AssistFixture.OFFER_DEATHS}
	GentleOffer.answer(rec, false)
	for i: int in 6:
		GentleOffer.record(rec, AssistFixture.cfg(), "death", 1, false)
	assert_bool(GentleOffer.due(rec, AssistFixture.cfg(), false)).is_false()
	assert_str(str(rec[GentleNights.OFFER])).is_equal(GentleNights.OFFER_DECLINED)


func test_run_end_feeds_the_offer() -> void:
	var p: ProfileData = AssistFixture.profile()
	for i: int in AssistFixture.OFFER_DEATHS:
		GentleNights.on_run_end(_run(1), p, _db(), &"death")
	assert_bool(GentleOffer.due(p.assist, AssistFixture.cfg(), false)).is_true()


# ----------------------------------------------------------------- results

func test_results_line_only_on_a_gentle_night() -> void:
	var lines: Array = GentleNightsResults.results_lines({GentleNights.RESULT_KEY: true}, _db(), null)
	assert_int(lines.size()).is_equal(1)
	assert_str(str(lines[0]["label"])).is_equal("Gentle Night")
	assert_str(str(lines[0]["tone"])).is_equal(ResultsExtras.TONE_GOOD)
	assert_array(GentleNightsResults.results_lines({}, _db(), null)).is_empty()
	assert_array(GentleNightsResults.results_lines({GentleNights.RESULT_KEY: false}, _db(), null)).is_empty()


func test_results_extras_collects_the_line() -> void:
	ResultsExtras.clear()
	var got: Array[Dictionary] = ResultsExtras.collect({GentleNights.RESULT_KEY: true}, _db(), ProfileData.new())
	var found: bool = false
	for l: Dictionary in got:
		found = found or str(l["label"]) == "Gentle Night"
	assert_bool(found).is_true()


# ----------------------------------------------------------------- profile

func test_profile_round_trips_the_assist_record() -> void:
	var p := ProfileData.new()
	p.assist = {Assist.STEADYING_FALLS: 4, GentleNights.OFFER: GentleNights.OFFER_DECLINED}
	var copy := ProfileData.new()
	copy.from_dict(SaveCodec.decode(SaveCodec.encode(p.to_dict())))
	assert_dict(copy.assist).is_equal(p.assist)


func test_old_save_without_assist_loads_empty_and_neutral() -> void:
	var p := ProfileData.new()
	var d: Dictionary = p.to_dict()
	d.erase("assist")
	var copy := ProfileData.new()
	copy.from_dict(d)
	assert_dict(copy.assist).is_empty()
	assert_bool(Assist.new(copy.effective_settings(), copy.assist, {}).is_on()).is_false()


func test_reset_clears_the_assist_record() -> void:
	var p := ProfileData.new()
	p.assist = {Assist.STEADYING_FALLS: 2}
	p.reset()
	assert_dict(p.assist).is_empty()
