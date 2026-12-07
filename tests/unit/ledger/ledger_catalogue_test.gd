extends GdUnitTestSuite
## LedgerCatalogue (design/gdd/ledger.md): what the book lists and how it
## words it. Foes in book order with Veteran forms, hidden names for what
## was never met, night and tally lines, list paging and grid stepping.

const ENEMIES: Array = [
	{"id": "vault_thing", "name": "Vault Thing", "tier": "normal", "act": 3},
	{"id": "warden", "name": "The Warden", "tier": "boss", "act": 1},
	{"id": "brute", "name": "Brute", "tier": "elite", "act": 1},
	{"id": "grunt", "name": "Grunt", "display_name": "Cellar Grunt", "tier": "normal", "act": 1},
	{"id": "rats", "name": "Rats", "tier": "normal", "act": 1},
]
const FORMS: Dictionary = {"_comment": "words", "warden": [{"id": "iron_warden", "name": "The Iron Warden"}]}
const RELICS: Array = [
	{"id": "die", "name": "Weighted Die", "rarity": "rare", "description": "Rolls well."},
	{"id": "cup", "name": "Rattling Cup", "rarity": "common", "description": "Rattles."},
]
const TALES: Array = [
	{"id": "court", "name": "The Rat Court", "ledger_text": "Rats hold court."},
	{"id": "choir", "name": "The Drowned Choir", "ledger_text": "They sing."},
]
const CFG: Dictionary = {
	"book": {"nights": {"rows": 5, "rows_text_150": 3}, "turn_s": 0.3},
	"text": {
		"unknown": "???",
		"foe": {"tiers": {"boss": "Boss", "form": "Veteran form"}, "act": "Act %d", "kind_line": "%s, %s", "form_of": "Veteran form of %s", "unseen_name": "???", "unseen_line": "A shape.", "times": "%d times", "once": "once", "never": "never"},
		"relic": {"unfound_name": "???", "unfound_line": "An empty peg."},
		"tale": {"untold_name": "???", "untold_line": "Not told.", "best_depth": "Act %d, row %d", "best_won": "Won the hand"},
		"night": {"ordinal": "Night %d", "depth": "Act %d, row %d", "who": "%s, %s", "no_tale": "No tale told",
			"outcomes": {"victory": "Won the hand", "death": "Fell", "abandon": "Walked out"},
			"killed_by": "Felled by %s", "killed_unknown": "Felled in the dark",
			"level": "Level %d", "felled": "%d felled", "embers": "%d Embers"},
		"sections": {"foes": {"count": "%d of %d met"}, "relics": {"count": "%d of %d found"}, "stats": {"count": "Mara keeps count"}},
		"stats": {"nights": "Nights below", "of": "%d of %d", "deepest": "Deepest reached", "deepest_value": "Act %d, row %d"},
		"none": "None yet",
		"foes": {"grunt": "Hits first.", "warden": "Keeps the cellar.", "iron_warden": "In plate."},
	},
}


func _cat(log: LedgerLog = null) -> LedgerCatalogue:
	return LedgerCatalogue.new(log if log != null else LedgerLog.new(), CFG, {
		"enemies": ENEMIES, "boss_forms": FORMS, "relics": RELICS, "tales": TALES,
		"weapons": [{"id": "spear", "name": "Spear"}], "classes": [{"id": "newcomer", "name": "The Newcomer"}],
	})


# == foes ==

func test_foes_are_listed_by_act_then_tier_with_forms_after_their_boss() -> void:
	var ids: Array = []
	for foe: Dictionary in _cat().foes():
		ids.append(foe["id"])
	assert_array(ids).contains_exactly(["grunt", "rats", "brute", "warden", "iron_warden", "vault_thing"])
	assert_array(_cat().foe_ids()).contains_exactly_in_any_order(ids)


func test_an_unseen_foe_hides_its_name_and_line() -> void:
	var foe: Dictionary = _cat().foes()[0]
	assert_bool(foe["seen"]).is_false()
	assert_str(foe["name"]).is_equal("???")
	assert_str(foe["line"]).is_equal("A shape.")


func test_a_seen_foe_shows_its_name_line_and_counts() -> void:
	var log := LedgerLog.new()
	log.record_met("grunt")
	log.record_felled("grunt")
	log.record_felled("grunt")
	var foe: Dictionary = _cat(log).foes()[0]
	assert_str(foe["name"]).is_equal("Cellar Grunt")
	assert_str(foe["line"]).is_equal("Hits first.")
	assert_int(foe["met"]).is_equal(1)
	assert_int(foe["felled"]).is_equal(2)


func test_a_veteran_form_is_its_own_foe_and_names_its_boss() -> void:
	var log := LedgerLog.new()
	log.record_met("iron_warden")
	var by_id: Dictionary = {}
	for foe: Dictionary in _cat(log).foes():
		by_id[foe["id"]] = foe
	assert_bool(by_id["iron_warden"]["seen"]).is_true()
	assert_str(by_id["iron_warden"]["tier"]).is_equal("form")
	assert_str(by_id["iron_warden"]["enemy_id"]).is_equal("warden")
	assert_str(by_id["iron_warden"]["of"]).is_equal("The Warden")
	assert_bool(by_id["warden"]["seen"]).is_false()


func test_foes_without_line_lists_the_ids_missing_words() -> void:
	assert_array(_cat().foes_without_line()).contains_exactly_in_any_order(["rats", "brute", "vault_thing"])


# == relics and tales ==

func test_relics_hide_what_was_never_found() -> void:
	var log := LedgerLog.new()
	log.record_relic("die")
	var relics: Array[Dictionary] = _cat(log).relics()
	assert_str(relics[0]["name"]).is_equal("Weighted Die")
	assert_str(relics[0]["description"]).is_equal("Rolls well.")
	assert_str(relics[1]["name"]).is_equal("???")
	assert_str(relics[1]["description"]).is_equal("An empty peg.")
	assert_str(relics[1]["rarity"]).is_equal("common")


func test_tales_word_their_best_night() -> void:
	var log := LedgerLog.new()
	log.record_night({"tale": "court", "act": 2, "row": 5, "outcome": "death"})
	var tales: Array[Dictionary] = _cat(log).tales()
	assert_str(tales[0]["name"]).is_equal("The Rat Court")
	assert_str(tales[0]["best"]).is_equal("Act 2, row 5")
	assert_str(tales[1]["name"]).is_equal("???")
	assert_str(tales[1]["best"]).is_equal("")
	log.record_night({"tale": "court", "act": 3, "row": 9, "outcome": "victory"})
	assert_str(_cat(log).tales()[0]["best"]).is_equal("Won the hand")


# == nights ==

func test_night_lines_word_a_death() -> void:
	var lines: Dictionary = _cat().night_lines({"n": 12, "class": "newcomer", "weapon": "spear", "tale": "court", "act": 2, "row": 5,
		"outcome": "death", "killer": "grunt", "level": 6, "kills": 41, "embers": 37})
	assert_str(lines["title"]).is_equal("Night 12")
	assert_str(lines["who"]).is_equal("The Newcomer, Spear")
	assert_str(lines["tale"]).is_equal("The Rat Court")
	assert_str(lines["depth"]).is_equal("Act 2, row 5")
	assert_str(lines["end"]).is_equal("Felled by Cellar Grunt")


func test_night_lines_word_a_win_an_unknown_killer_and_unknown_ids() -> void:
	var cat: LedgerCatalogue = _cat()
	assert_str(cat.night_lines({"outcome": "victory"})["end"]).is_equal("Won the hand")
	assert_str(cat.night_lines({"outcome": "death", "killer": ""})["end"]).is_equal("Felled in the dark")
	assert_str(cat.night_lines({"outcome": "death", "killer": "old_removed_foe"})["end"]).is_equal("Felled by Old Removed Foe")
	assert_str(cat.night_lines({"outcome": "abandon", "tale": ""})["tale"]).is_equal("No tale told")
	assert_str(cat.night_lines({"class": "", "weapon": "spear"})["who"]).is_equal("Spear")


func test_foe_kind_line_names_the_tier_and_place() -> void:
	var cat := LedgerCatalogue.new(LedgerLog.new(), CFG, {"act_names": ["the Cellars"]})
	assert_str(cat.foe_kind_line({"tier": "boss", "act": 1, "seen": true})).is_equal("Boss, the Cellars")
	assert_str(cat.foe_kind_line({"tier": "boss", "act": 2, "seen": true})).is_equal("Boss, Act 2")
	assert_str(cat.foe_kind_line({"tier": "boss", "act": 1, "seen": false})).is_equal("Boss")
	assert_str(cat.foe_kind_line({"tier": "form", "of": "The Warden", "seen": true})).is_equal("Veteran form of The Warden")


# == tallies ==

func test_stat_rows_count_what_the_log_holds() -> void:
	var log := LedgerLog.new()
	log.record_night({"act": 2, "row": 5, "outcome": "death", "weapon": "spear", "class": "newcomer", "killer": "grunt"})
	log.record_met("grunt")
	var left: Array[Dictionary] = _cat(log).stat_rows("left")
	assert_str(left[0]["label"]).is_equal("Nights below")
	assert_int(left[0]["number"]).is_equal(1)
	var right: Dictionary = {}
	for row: Dictionary in _cat(log).stat_rows("right"):
		right[row["id"]] = row["value"]
	assert_str(right["deepest"]).is_equal("Act 2, row 5")
	assert_str(right["favourite_weapon"]).is_equal("Spear")
	assert_str(right["nemesis"]).is_equal("Cellar Grunt")
	assert_str(right["foes_met"]).is_equal("1 of 6")
	assert_str(right["relics_found"]).is_equal("0 of 2")


func test_stat_rows_of_an_empty_book_say_none_yet() -> void:
	var right: Dictionary = {}
	for row: Dictionary in _cat().stat_rows("right"):
		right[row["id"]] = row["value"]
	assert_str(right["deepest"]).is_equal("None yet")
	assert_str(right["favourite_weapon"]).is_equal("None yet")


func test_section_count_words_the_progress() -> void:
	var log := LedgerLog.new()
	log.record_met("grunt")
	log.record_relic("die")
	assert_str(_cat(log).section_count("foes")).is_equal("1 of 6 met")
	assert_str(_cat(log).section_count("relics")).is_equal("1 of 2 found")
	assert_str(_cat(log).section_count("stats")).is_equal("Mara keeps count")


# == words ==

func test_text_falls_back_when_the_path_is_missing() -> void:
	var cat: LedgerCatalogue = _cat()
	assert_str(cat.text("foe.unseen_name", "x")).is_equal("???")
	assert_str(cat.text("foe.no_such", "x")).is_equal("x")
	assert_str(cat.text("foe", "x")).is_equal("x")
	assert_float(cat.book_num("turn_s", 1.0)).is_equal(0.3)
	assert_float(cat.book_num("nights.nope", 4.0)).is_equal(4.0)


func test_times_words_never_once_and_many() -> void:
	var cat: LedgerCatalogue = _cat()
	assert_str(cat.times("foe", 0)).is_equal("never")
	assert_str(cat.times("foe", 1)).is_equal("once")
	assert_str(cat.times("foe", 7)).is_equal("7 times")


func test_thousands_groups_digits() -> void:
	assert_str(LedgerCatalogue.UiFormatLite.thousands(12345)).is_equal("12,345")
	assert_str(LedgerCatalogue.UiFormatLite.thousands(999)).is_equal("999")


# == paging ==

func test_spread_count_is_at_least_one() -> void:
	assert_int(LedgerCatalogue.spread_count(0, 20)).is_equal(1)
	assert_int(LedgerCatalogue.spread_count(20, 20)).is_equal(1)
	assert_int(LedgerCatalogue.spread_count(21, 20)).is_equal(2)
	assert_int(LedgerCatalogue.spread_of(21, 20)).is_equal(1)


func test_rows_for_shrinks_as_text_grows() -> void:
	var cat: LedgerCatalogue = _cat()
	assert_int(cat.rows_for("nights", 100)).is_equal(5)
	assert_int(cat.rows_for("nights", 125)).is_equal(3)
	assert_int(cat.rows_for("nights", 150)).is_equal(3)
	assert_int(cat.rows_for("unknown_section", 100)).is_equal(6)


func test_grid_step_moves_inside_the_page() -> void:
	# 5 columns, 20 to a page, 34 items.
	assert_int(LedgerCatalogue.grid_step(0, 1, 0, 5, 34, 20)).is_equal(1)
	assert_int(LedgerCatalogue.grid_step(1, -1, 0, 5, 34, 20)).is_equal(0)
	assert_int(LedgerCatalogue.grid_step(0, 0, 1, 5, 34, 20)).is_equal(5)
	assert_int(LedgerCatalogue.grid_step(5, 0, -1, 5, 34, 20)).is_equal(0)


func test_grid_step_stops_at_the_books_edges() -> void:
	assert_int(LedgerCatalogue.grid_step(0, -1, 0, 5, 34, 20)).is_equal(0)
	assert_int(LedgerCatalogue.grid_step(0, 0, -1, 5, 34, 20)).is_equal(0)
	assert_int(LedgerCatalogue.grid_step(15, 0, 1, 5, 34, 20)).is_equal(15)
	assert_int(LedgerCatalogue.grid_step(33, 1, 0, 5, 34, 20)).is_equal(33)
	assert_int(LedgerCatalogue.grid_step(30, 0, 1, 5, 34, 20)).is_equal(30)


func test_grid_step_crosses_to_the_neighbouring_page_on_the_same_row() -> void:
	assert_int(LedgerCatalogue.grid_step(9, 1, 0, 5, 34, 20)).is_equal(25)
	assert_int(LedgerCatalogue.grid_step(25, -1, 0, 5, 34, 20)).is_equal(9)
	# The next page's row does not exist: land on its last item.
	assert_int(LedgerCatalogue.grid_step(19, 1, 0, 5, 34, 20)).is_equal(33)
