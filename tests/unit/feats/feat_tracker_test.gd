extends GdUnitTestSuite
## FeatBook, FeatTracker and FeatPayout (design/gdd/feats.md criteria 1 to 6).

const F = preload("res://tests/unit/feats/feat_fixture.gd")

var _state: Dictionary
var _book: FeatBook
var _tracker: FeatTracker


func before_test() -> void:
	_state = {}
	_book = F.book(_state)
	_tracker = FeatTracker.new(_book)


func test_once_feat_completes_when_every_condition_holds() -> void:
	var fresh: Array[String] = _tracker.observe("room_cleared", {"kind": "fight", "hits_taken": 0, "dashes": 2})
	assert_array(fresh).contains_exactly(["clean"])
	assert_bool(_book.is_done("clean")).is_true()
	assert_bool(_book.is_done("still")).is_false()


func test_condition_fails_on_wrong_value_missing_fact_or_other_event() -> void:
	assert_array(_tracker.observe("room_cleared", {"kind": "fight", "hits_taken": 1, "dashes": 1})).is_empty()
	assert_array(_tracker.observe("room_cleared", {"kind": "boss", "hits_taken": 0, "dashes": 1})).is_empty()
	assert_array(_tracker.observe("room_cleared", {"kind": "fight"})).is_empty()
	assert_array(_tracker.observe("node_completed", {"kind": "fight", "hits_taken": 0, "dashes": 0})).is_empty()


func test_done_feat_is_not_reported_twice() -> void:
	_tracker.observe("room_cleared", {"kind": "fight", "hits_taken": 0, "dashes": 0})
	assert_array(_tracker.observe("room_cleared", {"kind": "fight", "hits_taken": 0, "dashes": 0})).is_empty()
	assert_int(_book.done_count()).is_equal(2)


func test_count_feat_sums_the_named_fact_across_events() -> void:
	assert_array(_tracker.observe("run_ended", {"outcome": "death", "kills": F.KILL_TARGET - 1})).is_empty()
	assert_int(_book.progress("kills")).is_equal(F.KILL_TARGET - 1)
	assert_array(_tracker.observe("run_ended", {"outcome": "death", "kills": 1})).contains_exactly(["kills"])
	assert_int(_book.progress("kills")).is_equal(F.KILL_TARGET)


func test_count_feat_without_add_counts_matching_events() -> void:
	_tracker.observe("run_ended", {"outcome": "victory", "kills": 0})
	_tracker.observe("run_ended", {"outcome": "death", "kills": 0})
	assert_int(_book.progress("wins")).is_equal(1)
	assert_array(_tracker.observe("run_ended", {"outcome": "victory", "kills": 0})).contains(["wins"])


func test_distinct_feat_needs_every_listed_value_once() -> void:
	assert_array(_tracker.observe("boss_killed", {"enemy_id": "warden"})).is_empty()
	assert_array(_tracker.observe("boss_killed", {"enemy_id": "warden"})).is_empty()
	assert_array(_tracker.observe("boss_killed", {"enemy_id": "stranger"})).is_empty()
	assert_int(_book.progress("bosses")).is_equal(1)
	assert_array(_tracker.observe("boss_killed", {"enemy_id": "king"})).contains_exactly(["bosses"])


func test_matches_operators() -> void:
	assert_bool(FeatTracker.matches([], {})).is_true()
	assert_bool(FeatTracker.matches([{"key": "a", "op": ">=", "value": 2}], {"a": 2})).is_true()
	assert_bool(FeatTracker.matches([{"key": "a", "op": "<", "value": 2}], {"a": 2})).is_false()
	assert_bool(FeatTracker.matches([{"key": "a", "op": "in", "value": ["x", "y"]}], {"a": "y"})).is_true()
	assert_bool(FeatTracker.matches([{"key": "a", "op": "in", "value": "x"}], {"a": "x"})).is_false()
	assert_bool(FeatTracker.matches([{"key": "a", "op": "~", "value": 1}], {"a": 1})).is_false()
	assert_bool(FeatTracker.matches(["nonsense"], {})).is_false()
	assert_bool(FeatTracker.matches([{"key": "a", "op": "==", "value": true}], {"a": true})).is_true()


func test_reward_uses_own_embers_then_the_tier_price() -> void:
	assert_int(_book.reward("kills")).is_equal(F.PRICE_OWN)
	assert_int(_book.reward("clean")).is_equal(F.PRICE_SMALL)
	assert_int(_book.reward("wins")).is_equal(F.PRICE_BIG)
	assert_int(_book.reward("nobody")).is_equal(0)
	assert_int(_book.total_reward()).is_equal(F.PRICE_SMALL * 3 + F.PRICE_OWN + F.PRICE_BIG * 3)


func test_claim_pays_once_and_only_when_done() -> void:
	var profile := ProfileData.new()
	assert_int(FeatPayout.claim(_book, profile, "clean")).is_equal(0)
	_book.mark_done("clean")
	assert_array(_book.claimable()).contains_exactly(["clean"])
	assert_int(_book.owed()).is_equal(F.PRICE_SMALL)
	assert_int(FeatPayout.claim(_book, profile, "clean")).is_equal(F.PRICE_SMALL)
	assert_int(profile.embers).is_equal(F.PRICE_SMALL)
	assert_int(FeatPayout.claim(_book, profile, "clean")).is_equal(0)
	assert_int(profile.embers).is_equal(F.PRICE_SMALL)
	assert_bool(_book.is_claimed("clean")).is_true()
	assert_array(_book.claimable()).is_empty()


func test_claim_all_pays_every_claimable_feat() -> void:
	var profile := ProfileData.new()
	_book.mark_done("clean")
	_book.mark_done("wins")
	assert_int(FeatPayout.claim_all(_book, profile)).is_equal(F.PRICE_SMALL + F.PRICE_BIG)
	assert_int(_book.claimed_count()).is_equal(2)


func test_hidden_feat_keeps_its_secret_until_done() -> void:
	assert_str(_book.title("bosses")).is_equal("Secret")
	assert_str(_book.hint("bosses")).is_equal("Hush")
	_book.mark_done("bosses")
	assert_str(_book.title("bosses")).is_equal("Bosses")
	assert_str(_book.hint("bosses")).is_equal("Both.")


func test_book_repairs_a_bad_record_and_ignores_unknown_ids() -> void:
	var state: Dictionary = {"done": "oops", "claimed": ["ghost"], "progress": 4}
	var book: FeatBook = F.book(state)
	assert_int(book.done_count()).is_equal(0)
	assert_int(book.claimed_count()).is_equal(0)
	assert_bool(book.mark_done("ghost")).is_false()
	assert_bool(book.mark_done("clean")).is_true()
	assert_array(state["done"]).contains_exactly(["clean"])


func test_ordered_lists_by_tier_then_data_order() -> void:
	assert_array(_book.ordered()).contains_exactly(["clean", "still", "kills", "nat20", "wins", "bosses", "round"])


func test_text_fills_slots_and_tier_names() -> void:
	assert_str(_book.text("tally", "", {"done": 2, "total": 7})).is_equal("2 of 7")
	assert_str(_book.text("missing", "fallback")).is_equal("fallback")
	assert_str(_book.tier_name(3)).is_equal("Top shelf")
	assert_float(_book.ui_num("strike_s", 9.0)).is_equal(0.2)
	assert_str(_book.ui_str("sfx_stamp", "x")).is_equal("stamp")


func test_record_survives_a_profile_round_trip_and_a_new_story() -> void:
	var profile := ProfileData.new()
	var book := FeatBook.new(F.config(), profile.feats)
	book.mark_done("clean")
	book.mark_done("still")
	FeatPayout.claim(book, profile, "clean")
	FeatTracker.new(book).observe("boss_killed", {"enemy_id": "warden"})
	var copy := ProfileData.new()
	copy.from_dict(profile.to_dict())
	var again := FeatBook.new(F.config(), copy.feats)
	assert_bool(again.is_claimed("clean")).is_true()
	assert_array(again.claimable()).contains_exactly(["still"])
	assert_int(again.progress("bosses")).is_equal(1)
	copy.reset()
	assert_int(copy.embers).is_equal(0)
	assert_array(FeatBook.new(F.config(), copy.feats).claimable()).contains_exactly(["still"])
	copy.wipe_all()
	assert_int(FeatBook.new(F.config(), copy.feats).done_count()).is_equal(0)


func test_old_save_without_feats_loads_an_empty_record() -> void:
	var profile := ProfileData.new()
	profile.from_dict({"meta": {"embers": 12}})
	assert_int(profile.embers).is_equal(12)
	assert_int(FeatBook.new(F.config(), profile.feats).done_count()).is_equal(0)


func test_panel_labels_follow_the_book() -> void:
	assert_str(FeatsPanel.feats_service_label(_book)).is_equal("Tab")
	assert_str(FeatsPanel.feats_note(_book)).is_equal("empty")
	_book.mark_done("clean")
	assert_str(FeatsPanel.feats_service_label(_book)).is_equal("Tab (1)")
	assert_str(FeatsPanel.feats_note(_book)).is_equal("1 waiting")
	_book.mark_claimed("clean")
	assert_str(FeatsPanel.feats_note(_book)).is_equal("open")
	FeatsDebug.apply_fake(_book, "all")
	assert_str(FeatsPanel.feats_note(_book)).is_equal("all")


func test_debug_fake_marks_done_then_claimed_in_slate_order() -> void:
	FeatsDebug.apply_fake(_book, "3,1")
	assert_int(_book.done_count()).is_equal(3)
	assert_int(_book.claimed_count()).is_equal(1)
	assert_bool(_book.is_claimed("clean")).is_true()
	assert_bool(_book.is_claimable("kills")).is_true()


func test_motes_count_and_path() -> void:
	assert_int(FeatsMotes.count_for(0, 5, 3, 12)).is_equal(0)
	assert_int(FeatsMotes.count_for(10, 5, 3, 12)).is_equal(3)
	assert_int(FeatsMotes.count_for(40, 5, 3, 12)).is_equal(8)
	assert_int(FeatsMotes.count_for(500, 5, 3, 12)).is_equal(12)
	var from := Vector2(10, 200)
	var to := Vector2(300, 20)
	assert_vector(FeatsMotes.position_at(from, to, 26.0, 0, 0.0)).is_equal(from)
	assert_vector(FeatsMotes.position_at(from, to, 26.0, 1, 1.0)).is_equal(to)
	assert_vector(FeatsMotes.position_at(from, to, 26.0, 0, 0.5)).is_not_equal(FeatsMotes.position_at(from, to, 26.0, 1, 0.5))
