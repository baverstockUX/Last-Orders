extends GdUnitTestSuite
## ResultsKiller: who the card shows for each way a night ends, and the
## article and sentence helpers. ResultsKillerCard.figure_scale too.

const WORDS: Dictionary = {
	"felled_by": "Felled by", "unknown_killer": "Something in the dark", "hazards": {"spikes": "The spikes"},
	"tier": {"boss": "Boss", "elite": "Elite"}, "victory_caption": "Walked out a winner", "victory_name": "The House is beaten", "abandon_caption": "Left the table", "abandon_name": "Still breathing",
}
const GRUNT: Dictionary = {"id": "cellar_grunt", "name": "Cellar Grunt", "display_name": "Cellar Grunt", "tier": "normal", "art_id": "cellar_grunt"}
const KING: Dictionary = {"id": "rat_king", "name": "The Rat King", "tier": "boss"}
const SCALES: Array = [2.0, 1.0, 0.5]


func _death(killer: String) -> Dictionary:
	return {"outcome": "death", "killed_by": killer}


func test_an_enemy_is_named_under_felled_by() -> void:
	var who: Dictionary = ResultsKiller.describe(_death("cellar_grunt"), GRUNT, WORDS, "newcomer")
	assert_str(str(who["kind"])).is_equal("normal")
	assert_str(str(who["caption"])).is_equal("Felled by")
	assert_str(str(who["name"])).is_equal("Cellar Grunt")
	assert_str(str(who["sprite_id"])).is_equal("cellar_grunt")
	assert_str(str(who["note"])).is_equal("")


func test_a_boss_wears_its_tier_and_falls_back_to_its_id_for_art() -> void:
	var who: Dictionary = ResultsKiller.describe(_death("rat_king"), KING, WORDS, "newcomer")
	assert_str(str(who["kind"])).is_equal("boss")
	assert_str(str(who["note"])).is_equal("Boss")
	assert_str(str(who["name"])).is_equal("The Rat King")
	assert_str(str(who["sprite_id"])).is_equal("rat_king")


func test_a_hazard_is_named_from_the_words() -> void:
	var who: Dictionary = ResultsKiller.describe(_death("spikes"), {}, WORDS, "newcomer")
	assert_str(str(who["kind"])).is_equal("hazard")
	assert_str(str(who["name"])).is_equal("The spikes")
	assert_str(str(who["sprite_id"])).is_equal("")


func test_an_unknown_end_falls_back_gracefully() -> void:
	for killer: String in ["", "a_thing_with_no_entry"]:
		var who: Dictionary = ResultsKiller.describe(_death(killer), {}, WORDS, "newcomer")
		assert_str(str(who["kind"])).is_equal("unknown")
		assert_str(str(who["name"])).is_equal("Something in the dark")


func test_a_win_shows_the_hero() -> void:
	var who: Dictionary = ResultsKiller.describe({"outcome": "victory", "killed_by": "cellar_grunt"}, GRUNT, WORDS, "hedge_witch")
	assert_str(str(who["kind"])).is_equal("victory")
	assert_str(str(who["sprite_id"])).is_equal("hedge_witch")
	assert_str(str(who["name"])).is_equal("The House is beaten")
	assert_dict(who["entry"]).is_empty()


func test_a_walk_out_shows_the_hero() -> void:
	var who: Dictionary = ResultsKiller.describe({"outcome": "abandon"}, {}, WORDS, "newcomer")
	assert_str(str(who["kind"])).is_equal("abandon")
	assert_str(str(who["caption"])).is_equal("Left the table")


func test_with_article() -> void:
	assert_str(ResultsKiller.with_article("Cellar Grunt")).is_equal("a Cellar Grunt")
	assert_str(ResultsKiller.with_article("Eel Lurker")).is_equal("an Eel Lurker")
	assert_str(ResultsKiller.with_article("The Rat King")).is_equal("The Rat King")
	assert_str(ResultsKiller.with_article("Something in the dark")).is_equal("Something in the dark")
	assert_str(ResultsKiller.with_article("")).is_equal("")


func test_sentence_case() -> void:
	assert_str(ResultsKiller.sentence_case("a Siren Matron is no shame.")).is_equal("A Siren Matron is no shame.")
	assert_str(ResultsKiller.sentence_case("")).is_equal("")


func test_figure_scale_is_the_largest_that_fits() -> void:
	var room := Vector2(240, 110)
	assert_float(ResultsKillerCard.figure_scale(Vector2(40, 46), room, SCALES)).is_equal(2.0)
	assert_float(ResultsKillerCard.figure_scale(Vector2(90, 100), room, SCALES)).is_equal(1.0)
	assert_float(ResultsKillerCard.figure_scale(Vector2(200, 180), room, SCALES)).is_equal(0.5)
	# Too big for every scale: the smallest is used.
	assert_float(ResultsKillerCard.figure_scale(Vector2(900, 900), room, SCALES)).is_equal(0.5)
	assert_float(ResultsKillerCard.figure_scale(Vector2(40, 46), room, [])).is_equal(1.0)
