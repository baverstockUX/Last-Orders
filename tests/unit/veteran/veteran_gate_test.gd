extends GdUnitTestSuite
## VeteranGate (veterans-and-classes.md rule 2, acceptance 1): closed on a
## fresh profile, open at runs_required nights or one finished story, sets
## the veteran_open story flag, and a run reads only its own run_flags.


func test_fresh_profile_is_closed() -> void:
	var db: GameDb = VeteranTestData.db()
	assert_bool(VeteranGate.is_open(db, VeteranTestData.profile(0), null, false)).is_false()
	assert_bool(VeteranGate.is_open(db, VeteranTestData.profile(4), null, false)).is_false()


func test_opens_at_runs_required() -> void:
	var db: GameDb = VeteranTestData.db()
	var required: int = db.balance_int("veteran", "runs_required", 0)
	assert_int(required).is_equal(5)
	assert_bool(VeteranGate.is_open(db, VeteranTestData.profile(required), null, false)).is_true()


func test_opens_after_a_finished_story() -> void:
	var db: GameDb = VeteranTestData.db()
	assert_bool(VeteranGate.is_open(db, VeteranTestData.profile(0, 1), null, false)).is_true()


func test_flag_lookup_override() -> void:
	var db: GameDb = VeteranTestData.db()
	var p: ProfileData = VeteranTestData.profile(0)
	assert_bool(VeteranGate.is_open(db, p, {"runs_started": 6}, false)).is_true()
	assert_bool(VeteranGate.is_open(db, p, func(_f: String) -> Variant: return 2, false)).is_false()


func test_force_opens() -> void:
	assert_bool(VeteranGate.is_open(VeteranTestData.db(), VeteranTestData.profile(0), null, true)).is_true()


func test_refresh_sets_and_never_clears_the_story_flag() -> void:
	var db: GameDb = VeteranTestData.db()
	var p: ProfileData = VeteranTestData.profile(1)
	assert_bool(VeteranGate.refresh(db, p, null, Callable(), false)).is_false()
	assert_that(p.get_flag(VeteranGate.STORY_FLAG, null)).is_null()
	p.set_flag("runs_started", 5)
	assert_bool(VeteranGate.refresh(db, p, null, Callable(), false)).is_true()
	assert_bool(p.get_flag(VeteranGate.STORY_FLAG, false)).is_true()


func test_run_reads_only_its_own_flag() -> void:
	var run := RunData.new()
	assert_bool(VeteranGate.run_is_veteran(run, false)).is_false()
	run.run_flags[VeteranGate.RUN_FLAG] = true
	assert_bool(VeteranGate.run_is_veteran(run, false)).is_true()
	assert_bool(VeteranGate.run_is_veteran(null, false)).is_false()
