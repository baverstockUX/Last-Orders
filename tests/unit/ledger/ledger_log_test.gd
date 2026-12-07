extends GdUnitTestSuite
## LedgerLog (design/gdd/ledger.md): the tavern Ledger's record. Foes met and
## felled, relics, Tales, the capped past nights, the tallies, and the block's
## tolerance of old or damaged saves.

const NIGHTS_KEPT: int = 3


func _night(over: Dictionary = {}) -> Dictionary:
	var n: Dictionary = {"class": "newcomer", "tale": "rat_court", "act": 1, "row": 4, "outcome": "death",
		"killer": "cellar_grunt", "weapon": "spear", "level": 3, "kills": 12, "embers": 20, "gold": 50}
	n.merge(over, true)
	return n


# == foes ==

func test_record_met_counts_each_meeting() -> void:
	var log := LedgerLog.new()
	log.record_met("cellar_grunt")
	log.record_met("cellar_grunt")
	assert_int(log.foe_met("cellar_grunt")).is_equal(2)
	assert_bool(log.foe_seen("cellar_grunt")).is_true()
	assert_bool(log.foe_seen("rat_swarm")).is_false()


func test_record_felled_counts_the_foe_and_the_tally() -> void:
	var log := LedgerLog.new()
	log.record_met("cellar_warden")
	log.record_felled("cellar_warden", true)
	log.record_felled("rat_swarm")
	assert_int(log.foe_felled("cellar_warden")).is_equal(1)
	assert_int(log.stat(LedgerLog.STAT_FELLED)).is_equal(2)
	assert_int(log.stat(LedgerLog.STAT_BOSSES)).is_equal(1)


func test_record_felled_unmet_foe_counts_as_met_once() -> void:
	var log := LedgerLog.new()
	log.record_felled("eel_lurker")
	assert_int(log.foe_met("eel_lurker")).is_equal(1)


func test_record_with_empty_id_changes_nothing() -> void:
	var log := LedgerLog.new()
	log.record_met("")
	log.record_felled("")
	log.record_relic("")
	assert_bool(log.is_empty()).is_true()


# == relics ==

func test_record_relic_marks_found_with_no_nights_yet() -> void:
	var log := LedgerLog.new()
	log.record_relic("weighted_die")
	assert_bool(log.relic_found("weighted_die")).is_true()
	assert_int(log.relic_nights("weighted_die")).is_equal(0)
	assert_bool(log.relic_found("tavern_tankard")).is_false()


func test_record_night_counts_the_relics_carried() -> void:
	var log := LedgerLog.new()
	log.record_relic("weighted_die")
	log.record_night(_night({"relics": ["weighted_die", "tavern_tankard"]}))
	log.record_night(_night({"relics": ["weighted_die"]}))
	assert_int(log.relic_nights("weighted_die")).is_equal(2)
	assert_int(log.relic_nights("tavern_tankard")).is_equal(1)


# == rolls ==

func test_record_roll_counts_only_natural_twenties_and_ones() -> void:
	var log := LedgerLog.new()
	for natural: int in [20, 20, 1, 19, 2, 10]:
		log.record_roll(natural)
	assert_int(log.stat(LedgerLog.STAT_NAT20)).is_equal(2)
	assert_int(log.stat(LedgerLog.STAT_NAT1)).is_equal(1)


# == nights ==

func test_record_night_returns_the_ordinal_and_lists_newest_first() -> void:
	var log := LedgerLog.new({}, NIGHTS_KEPT)
	assert_int(log.record_night(_night())).is_equal(1)
	assert_int(log.record_night(_night({"outcome": "victory", "act": 3, "row": 9}))).is_equal(2)
	var nights: Array[Dictionary] = log.nights()
	assert_int(nights.size()).is_equal(2)
	assert_int(nights[0]["n"]).is_equal(2)
	assert_str(nights[0]["outcome"]).is_equal("victory")
	assert_int(nights[1]["n"]).is_equal(1)


func test_record_night_caps_the_list_but_keeps_counting() -> void:
	var log := LedgerLog.new({}, NIGHTS_KEPT)
	for i: int in NIGHTS_KEPT + 2:
		log.record_night(_night())
	assert_int(log.nights().size()).is_equal(NIGHTS_KEPT)
	assert_int(log.nights_total()).is_equal(NIGHTS_KEPT + 2)
	assert_int(log.nights()[0]["n"]).is_equal(NIGHTS_KEPT + 2)
	assert_int(log.nights()[NIGHTS_KEPT - 1]["n"]).is_equal(3)
	assert_int(log.stat(LedgerLog.STAT_NIGHTS)).is_equal(NIGHTS_KEPT + 2)


func test_record_night_tallies_outcomes_embers_and_killer() -> void:
	var log := LedgerLog.new()
	log.record_night(_night())
	log.record_night(_night({"outcome": "victory", "killer": ""}))
	log.record_night(_night({"outcome": "abandon", "killer": "rat_swarm"}))
	assert_int(log.stat(LedgerLog.STAT_DEATHS)).is_equal(1)
	assert_int(log.stat(LedgerLog.STAT_WINS)).is_equal(1)
	assert_int(log.stat(LedgerLog.STAT_ABANDONS)).is_equal(1)
	assert_int(log.stat(LedgerLog.STAT_EMBERS)).is_equal(60)
	assert_int(log.stat(LedgerLog.STAT_GOLD)).is_equal(150)
	assert_int(log.deaths_to("cellar_grunt")).is_equal(1)
	assert_int(log.deaths_to("rat_swarm")).is_equal(0)
	assert_str(log.nemesis()).is_equal("cellar_grunt")


func test_record_night_keeps_the_deepest_act_and_row() -> void:
	var log := LedgerLog.new()
	log.record_night(_night({"act": 2, "row": 3}))
	log.record_night(_night({"act": 1, "row": 9}))
	assert_int(log.stat(LedgerLog.STAT_DEEPEST_ACT)).is_equal(2)
	assert_int(log.stat(LedgerLog.STAT_DEEPEST_ROW)).is_equal(3)
	log.record_night(_night({"act": 2, "row": 4, "level": 8}))
	assert_int(log.stat(LedgerLog.STAT_DEEPEST_ROW)).is_equal(4)
	assert_int(log.stat(LedgerLog.STAT_BEST_LEVEL)).is_equal(8)


func test_deeper_compares_act_before_row() -> void:
	assert_bool(LedgerLog.deeper(2, 0, 1, 9)).is_true()
	assert_bool(LedgerLog.deeper(1, 9, 2, 0)).is_false()
	assert_bool(LedgerLog.deeper(1, 5, 1, 5)).is_false()


func test_favourite_weapon_is_the_most_carried_and_ties_sort_first() -> void:
	var log := LedgerLog.new()
	assert_str(log.favourite_weapon()).is_equal("")
	log.record_night(_night({"weapon": "warhammer"}))
	log.record_night(_night({"weapon": "spear"}))
	assert_str(log.favourite_weapon()).is_equal("spear")
	log.record_night(_night({"weapon": "warhammer"}))
	assert_str(log.favourite_weapon()).is_equal("warhammer")
	assert_str(log.favourite_class()).is_equal("newcomer")


# == tales ==

func test_record_night_counts_the_tale_and_its_best_result() -> void:
	var log := LedgerLog.new()
	log.record_night(_night({"act": 1, "row": 4}))
	log.record_night(_night({"act": 2, "row": 1, "tale_completed": true}))
	log.record_night(_night({"act": 1, "row": 8}))
	var row: Dictionary = log.tale_row("rat_court")
	assert_int(row["told"]).is_equal(3)
	assert_int(row["completed"]).is_equal(1)
	assert_int(row["best_act"]).is_equal(2)
	assert_int(row["best_row"]).is_equal(1)
	assert_int(log.stat(LedgerLog.STAT_TALES_DONE)).is_equal(1)
	assert_bool(log.tale_told("rat_court")).is_true()
	assert_bool(log.tale_told("missing_brewer")).is_false()


func test_a_win_is_a_tales_best_result_even_when_a_loss_went_as_deep() -> void:
	var log := LedgerLog.new()
	log.record_night(_night({"act": 3, "row": 9}))
	log.record_night(_night({"act": 3, "row": 9, "outcome": "victory"}))
	log.record_night(_night({"act": 3, "row": 9}))
	var row: Dictionary = log.tale_row("rat_court")
	assert_str(row["best_outcome"]).is_equal("victory")
	assert_int(row["won"]).is_equal(1)


func test_a_night_with_no_tale_adds_no_tale_row() -> void:
	var log := LedgerLog.new()
	log.record_night(_night({"tale": ""}))
	assert_bool((log.data()["tales"] as Dictionary).is_empty()).is_true()


# == saves ==

func test_an_empty_store_is_repaired_into_an_empty_book() -> void:
	var store: Dictionary = {}
	var log := LedgerLog.new(store)
	assert_bool(log.is_empty()).is_true()
	assert_int(store["v"]).is_equal(LedgerLog.VERSION)
	assert_bool(store["nights"] is Array).is_true()


func test_a_damaged_store_is_tolerated() -> void:
	var store: Dictionary = {"foes": "nonsense", "nights": [3, {"n": 7, "outcome": "death"}, "x"], "stats": {"nat20": "12", "wins": -4},
		"relics": {"gone_relic": 2.0}, "nights_total": "9", "future_key": [1, 2]}
	var log := LedgerLog.new(store)
	assert_int(log.foe_met("cellar_grunt")).is_equal(0)
	assert_int(log.nights().size()).is_equal(1)
	assert_int(log.nights_total()).is_equal(9)
	assert_int(log.stat(LedgerLog.STAT_NAT20)).is_equal(12)
	assert_int(log.stat(LedgerLog.STAT_WINS)).is_equal(0)
	assert_int(log.relic_nights("gone_relic")).is_equal(2)
	assert_bool(store.has("future_key")).is_true()
	log.record_met("cellar_grunt")
	assert_int(log.foe_met("cellar_grunt")).is_equal(1)


func test_a_stored_list_longer_than_the_cap_is_trimmed_from_the_oldest() -> void:
	var store: Dictionary = {"nights": [{"n": 1}, {"n": 2}, {"n": 3}, {"n": 4}]}
	var log := LedgerLog.new(store, 2)
	assert_int(log.nights().size()).is_equal(2)
	assert_int(log.nights()[0]["n"]).is_equal(4)


func test_the_ledger_round_trips_through_the_profile() -> void:
	var p := ProfileData.new()
	var log := LedgerLog.of(p)
	log.record_met("cellar_grunt")
	log.record_roll(20)
	log.record_night(_night())
	var copy := ProfileData.new()
	copy.from_dict(p.to_dict())
	var again := LedgerLog.of(copy)
	assert_int(again.foe_met("cellar_grunt")).is_equal(1)
	assert_int(again.stat(LedgerLog.STAT_NAT20)).is_equal(1)
	assert_int(again.nights().size()).is_equal(1)
	assert_str(again.nights()[0]["weapon"]).is_equal("spear")


func test_an_old_save_without_a_ledger_loads_as_an_empty_book() -> void:
	var p := ProfileData.new()
	p.from_dict({"meta": {"embers": 12}, "flags": {"runs_started": 4}})
	assert_bool(LedgerLog.of(p).is_empty()).is_true()
	p.from_dict({"ledger": "not a dictionary"})
	assert_bool(LedgerLog.of(p).is_empty()).is_true()


func test_a_new_story_keeps_the_ledger_and_a_full_wipe_clears_it() -> void:
	var p := ProfileData.new()
	LedgerLog.of(p).record_night(_night())
	p.reset()
	assert_int(LedgerLog.of(p).nights_total()).is_equal(1)
	p.wipe_all()
	assert_bool(LedgerLog.of(p).is_empty()).is_true()


# == run end ==

func test_night_of_reads_the_run_and_its_result() -> void:
	var run := RunData.new()
	run.class_id = "hedge_witch"
	run.tale_id = "drowned_choir"
	run.weapon_id = "oak_staff"
	run.background_id = "brawler"
	var night: Dictionary = LedgerLog.night_of(run, {"outcome": "death", "act": 2, "row": 6, "level": 5, "kills": 30,
		"embers": 44, "gold_earned": 120, "killed_by": "eel_lurker", "tale_completed": true,
		"bosses_beaten": ["cellar_warden"], "relic_ids": ["weighted_die"]})
	assert_str(night["class"]).is_equal("hedge_witch")
	assert_str(night["weapon"]).is_equal("oak_staff")
	assert_str(night["killer"]).is_equal("eel_lurker")
	assert_int(night["act"]).is_equal(2)
	assert_int(night["bosses"]).is_equal(1)
	assert_bool(night["tale_completed"]).is_true()
	assert_array(night["relics"]).contains_exactly(["weighted_die"])


func test_record_run_end_writes_the_night_into_the_profile() -> void:
	var p := ProfileData.new()
	var run := RunData.new()
	run.weapon_id = "spear"
	var n: int = LedgerLog.record_run_end(p, null, run, {"outcome": "victory", "act": 3, "row": 9, "embers": 80})
	assert_int(n).is_equal(1)
	assert_int(LedgerLog.of(p).stat(LedgerLog.STAT_WINS)).is_equal(1)
	assert_int(LedgerLog.record_run_end(null, null, run, {})).is_equal(0)


func test_note_relic_marks_the_relic_found_in_the_profile() -> void:
	var p := ProfileData.new()
	LedgerLog.note_relic(p, "weighted_die")
	LedgerLog.note_relic(null, "weighted_die")
	assert_bool(LedgerLog.of(p).relic_found("weighted_die")).is_true()
