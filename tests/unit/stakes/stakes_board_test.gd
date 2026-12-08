extends GdUnitTestSuite
## The House Stakes board on the profile (design/gdd/scorecard/house-stakes.md):
## it opens with the Veteran gate, chalks and wipes wagers, carries them to
## the run options, pays prizes once, tracks bests per class, shows the
## reveal once, and loads profiles saved before it existed.


func _db() -> GameDb:
	return VeteranTestData.db()


func _open() -> ProfileData:
	return VeteranTestData.profile(5)


func test_board_opens_with_the_veteran_gate() -> void:
	assert_bool(StakesBoard.new(_db(), VeteranTestData.profile(4)).is_open()).is_false()
	assert_bool(StakesBoard.new(_db(), VeteranTestData.profile(5)).is_open()).is_true()
	assert_bool(StakesBoard.new(_db(), VeteranTestData.profile(0, 1)).is_open()).is_true()


func test_shut_board_takes_no_wagers() -> void:
	var p: ProfileData = VeteranTestData.profile(1)
	var board := StakesBoard.new(_db(), p)
	assert_bool(board.set_rank("champions", 1)).is_false()
	p.tavern[StakesBoard.TAVERN_KEY] = {"champions": 1}
	assert_dict(board.for_run()).is_empty()


func test_set_rank_clamps_and_next_rank_wraps() -> void:
	var board := StakesBoard.new(_db(), _open())
	assert_bool(board.set_rank("thick_hides", 7)).is_true()
	assert_int(board.rank("thick_hides")).is_equal(3)
	assert_int(board.next_rank("thick_hides")).is_equal(0)
	board.set_rank("thick_hides", 1)
	assert_int(board.next_rank("thick_hides")).is_equal(2)
	assert_bool(board.set_rank("nope", 1)).is_false()
	board.set_rank("thick_hides", 0)
	assert_dict(board.chosen()).is_empty()


func test_points_multiplier_and_clear() -> void:
	var board := StakesBoard.new(_db(), _open())
	board.set_rank("champions", 2)
	board.set_rank("boss_forms", 1)
	board.set_rank("thick_hides", 2)
	assert_int(board.points()).is_equal(9)
	assert_float(board.ember_mult()).is_equal_approx(1.45, 0.0001)
	board.clear()
	assert_int(board.points()).is_equal(0)


func test_for_run_prefers_carried_options() -> void:
	var p: ProfileData = _open()
	var board := StakesBoard.new(_db(), p)
	board.set_rank("champions", 1)
	assert_dict(board.for_run()).is_equal({"champions": 1})
	assert_dict(board.for_run({"stakes": {"house_cut": 1, "bogus": 2}})).is_equal({"house_cut": 1})
	assert_dict(StakesBoard.run_option(_db(), p, {})).is_equal({"champions": 1})


func test_prizes_are_paid_once_and_bests_kept_per_class() -> void:
	var p: ProfileData = _open()
	var board := StakesBoard.new(_db(), p)
	var got: Dictionary = board.record_night(9, "newcomer", true)
	assert_bool(bool(got["new_best"])).is_true()
	assert_int((got["prizes"] as Array).size()).is_equal(2)
	assert_int(p.embers).is_equal(150)
	assert_array(board.claimed()).contains_exactly([4, 8])
	assert_str(board.title()).is_equal("High Roller")
	assert_array(board.cosmetics()).contains_exactly(["chalk_tally", "brass_plaque"])
	assert_int(int(p.get_flag(StakesBoard.FLAG_BEST, 0))).is_equal(9)
	var again: Dictionary = board.record_night(9, "newcomer", true)
	assert_bool(bool(again["new_best"])).is_false()
	assert_array(again["prizes"]).is_empty()
	assert_int(p.embers).is_equal(150)
	board.record_night(5, "hedge_witch", true)
	assert_int(board.best("newcomer")).is_equal(9)
	assert_int(board.best("hedge_witch")).is_equal(5)
	assert_int(board.best_any()).is_equal(9)
	assert_int(int(board.next_reward()["points"])).is_equal(12)


func test_a_lost_night_pays_nothing() -> void:
	var p: ProfileData = _open()
	var board := StakesBoard.new(_db(), p)
	var got: Dictionary = board.record_night(20, "newcomer", false)
	assert_array(got["prizes"]).is_empty()
	assert_int(p.embers).is_equal(0)
	assert_int(board.best("newcomer")).is_equal(0)


func test_profile_saved_before_the_board_loads_clean() -> void:
	var old := ProfileData.new()
	old.from_dict(JSON.parse_string(JSON.stringify(VeteranTestData.profile(7).to_dict())))
	var board := StakesBoard.new(_db(), old)
	assert_bool(board.is_open()).is_true()
	assert_dict(board.chosen()).is_empty()
	assert_array(board.claimed()).is_empty()
	assert_int(board.best("newcomer")).is_equal(0)
	assert_str(board.title()).is_equal("")
	board.set_rank("champions", 1)
	board.record_night(4, "newcomer", true)
	var back := ProfileData.new()
	back.from_dict(JSON.parse_string(JSON.stringify(old.to_dict())))
	var again := StakesBoard.new(_db(), back)
	assert_dict(again.chosen()).is_equal({"champions": 1})
	assert_array(again.claimed()).contains_exactly([4])


func test_reveal_shows_once_and_replaces_the_veteran_card() -> void:
	var p: ProfileData = _open()
	var board := StakesBoard.new(_db(), p)
	assert_bool(board.reveal_due()).is_true()
	assert_str(board.reveal_text()).contains("board starts clean")
	board.mark_reveal_seen()
	assert_bool(board.reveal_due()).is_false()
	assert_bool(bool(p.legacy[Legacy.VETERAN_SEEN])).is_true()
	assert_bool(StakesBoard.new(_db(), VeteranTestData.profile(2)).reveal_due()).is_false()


func test_veteran_profiles_get_the_wager_now_text() -> void:
	var p: ProfileData = _open()
	p.legacy[Legacy.VETERAN_SEEN] = true
	var board := StakesBoard.new(_db(), p)
	assert_bool(board.reveal_due()).is_true()
	assert_str(board.reveal_text()).contains("Veteran Nights are a wager now")
	assert_dict(board.chosen()).is_empty()


func test_claimable_lists_every_unwon_prize_the_stake_reaches() -> void:
	# Arrange: 9 pts staked reaches the 4 and 8 pt prizes (screens round 2:
	# the panel must not call the 8 pt prize "next" at 9 pts).
	var board := StakesBoard.new(_db(), _open())
	# Act
	var got: Array[Dictionary] = board.claimable(9)
	# Assert
	assert_int(got.size()).is_equal(2)
	assert_int(int(got[0]["points"])).is_equal(4)
	assert_int(int(got[1]["points"])).is_equal(8)
	assert_int(int(board.next_reward_above(9)["points"])).is_equal(12)


func test_claimable_skips_prizes_already_won() -> void:
	var p: ProfileData = _open()
	var board := StakesBoard.new(_db(), p)
	board.record_night(5, "newcomer", true)
	assert_int(board.claimable(9).size()).is_equal(1)
	assert_int(int(board.claimable(9)[0]["points"])).is_equal(8)
	assert_bool(board.claimable(3).is_empty()).is_true()
