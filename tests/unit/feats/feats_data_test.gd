extends GdUnitTestSuite
## The shipped data/balance/feats.json (design/gdd/feats.md criteria 9, 10):
## every feat is well formed and the total payout stays inside its budget.

const FEATS_JSON: String = "res://data/balance/feats.json"
const EVENTS: Array = ["room_cleared", "node_completed", "boss_killed", "run_ended"]
const TYPES: Array = ["once", "count", "distinct"]
## Facts the service provides (FeatService.context, FeatFacts.DEFAULTS and
## the per-event facts).
const FACTS: Array = [
	"act", "row", "class_id", "level", "gold", "hp", "max_hp", "hp_pct", "relics", "luck", "fortune", "tale_id",
	"weapon_id", "spell_id", "nodes", "run_kills", "kind", "enemy_id", "outcome", "kills", "bosses", "tale_completed",
	"embers", "merchant_items", "merchant_sold", "merchant_unsold",
]
## GDD Formulas: the whole slate pays between 15% and 25% of the 3,120
## Embers of exhaustible sinks.
const SINKS: int = 3120
const MIN_SHARE: float = 0.15
const MAX_SHARE: float = 0.25

var _book: FeatBook


func before_test() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FEATS_JSON)) as Dictionary
	_book = FeatBook.new(data["feats"], {})


func test_between_18_and_24_feats_with_unique_ids() -> void:
	assert_int(_book.total()).is_between(18, 24)
	var raw: Array = (JSON.parse_string(FileAccess.get_file_as_string(FEATS_JSON)) as Dictionary)["feats"]["list"]
	assert_int(raw.size()).is_equal(_book.total())


func test_every_feat_is_well_formed() -> void:
	var known: Array = FACTS + FeatFacts.DEFAULTS.keys()
	for d: Dictionary in _book.defs():
		var id: String = str(d["id"])
		assert_str(str(d.get("title", ""))).override_failure_message("%s has no title" % id).is_not_empty()
		assert_str(str(d.get("hint", ""))).override_failure_message("%s has no hint" % id).is_not_empty()
		assert_bool(TYPES.has(str(d.get("type", "")))).override_failure_message("%s type" % id).is_true()
		assert_bool(EVENTS.has(str(_book.params(id).get("event", "")))).override_failure_message("%s event" % id).is_true()
		assert_int(_book.reward(id)).override_failure_message("%s pays nothing" % id).is_greater(0)
		assert_str(_book.tier_name(int(d.get("tier", 0)))).override_failure_message("%s tier" % id).is_not_empty()
		for c: Variant in _book.params(id).get("when", []):
			assert_bool(known.has(str((c as Dictionary).get("key", "")))).override_failure_message("%s reads unknown fact %s" % [id, str(c)]).is_true()
		for key: String in ["add", "key"]:
			if _book.params(id).has(key):
				assert_bool(known.has(str(_book.params(id)[key]))).override_failure_message("%s %s" % [id, key]).is_true()
		for line: String in [str(d["title"]), str(d["hint"])]:
			assert_bool(line.contains("—") or line.contains("--")).override_failure_message("%s has a dash" % id).is_false()


func test_total_payout_is_inside_the_budget() -> void:
	var total: int = _book.total_reward()
	assert_int(total).is_equal(645)
	assert_float(float(total) / float(SINKS)).is_between(MIN_SHARE, MAX_SHARE)


func test_a_clean_first_fight_pays_the_first_three_lines() -> void:
	var fresh: Array[String] = FeatTracker.new(_book).observe("room_cleared", {"kind": "fight", "hits_taken": 0, "dashes": 0, "elite_spell_kills": 0})
	assert_array(fresh).contains_exactly(["first_pour", "clean_apron", "feet_on_the_floor"])


func test_a_witch_win_with_few_relics_pays_the_win_lines() -> void:
	var fresh: Array[String] = FeatTracker.new(_book).observe("run_ended",
		{"outcome": "victory", "class_id": "hedge_witch", "relics": 2, "kills": 60, "tale_completed": true, "tale_id": "rat_court"})
	assert_array(fresh).contains_exactly(["thirsty_work", "last_orders", "witching_hour", "travelling_light"])
	assert_int(_book.progress("full_house")).is_equal(1)
	assert_int(_book.progress("storyteller")).is_equal(1)


func test_text_has_every_line_the_panel_reads() -> void:
	for key: String in ["panel_title", "service", "service_claimable", "tally", "toast", "hidden_title", "hidden_hint",
			"state_open", "state_claimable", "state_claimed", "progress", "stamp", "empty_note", "all_done_note",
			"claimable_note", "open_note", "footer"]:
		assert_str(_book.text(key, "")).override_failure_message("text.%s missing" % key).is_not_empty()
