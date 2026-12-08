extends GdUnitTestSuite
## Perk and relic cards show the build (design/gdd/scorecard/builds.md rule
## 5): the gain without its cost sentence, the cost on its own Blood line,
## and the family tag with its set progress.

var _db: GameDb


func before_test() -> void:
	_db = BuildsFixture.db()


func test_gain_text_drops_the_cost_sentence() -> void:
	var p: Dictionary = _db.perk("deep_reserves")
	assert_str(LevelUpPanel.gain_text(p)).is_equal("+30 max mana.")
	assert_str(LevelUpPanel.gain_text(_db.perk("lucky_charm"))).is_equal(str(_db.perk("lucky_charm")["description"]))


func test_a_card_shows_cost_and_family_progress() -> void:
	var card: ChoiceCard = auto_free(ChoiceCard.new())
	card.setup("Deep Reserves", LevelUpPanel.gain_text(_db.perk("deep_reserves")), Vector2(148, 196))
	var run: RunData = BuildsFixture.run(["scholars_spectacles"])
	LevelUpPanel.dress_build(card, _db.perk("deep_reserves"), run, _db, false)
	assert_str(card.cost_text()).is_equal("Cost: -10 max HP.")
	assert_str(card.family_text()).is_equal("SPELLWRIGHT 1>2 SET")
	assert_str(card.accessibility_name).contains("cost -10 max HP.")


func test_a_card_without_a_cost_hides_the_line() -> void:
	var card: ChoiceCard = auto_free(ChoiceCard.new())
	card.setup("Lucky Charm", "x", Vector2(148, 196))
	LevelUpPanel.dress_build(card, _db.perk("lucky_charm"), BuildsFixture.run(), _db, false)
	assert_str(card.cost_text()).is_equal("")
	assert_str(card.family_text()).is_equal("GAMBLER 0>1")


func test_badge_emblems_are_sixteen_px_framed_in_the_family_colour() -> void:
	# Art critique round 2: the HUD badge uses the 16 px framed emblem (was 12 px flat).
	for f: String in BuildIdentity.family_ids(_db):
		var colour: Color = BuildIdentity.colour(_db, f)
		var tex: Texture2D = BuildBadge.emblem_texture(str(BuildIdentity.family(_db, f)["emblem"]), colour)
		var img: Image = tex.get_image()
		assert_vector(Vector2(img.get_size())).is_equal(Vector2(16, 16))
		var seen_ink: bool = false
		var seen_colour: bool = false
		for y: int in 16:
			for x: int in 16:
				var c: Color = img.get_pixel(x, y)
				seen_ink = seen_ink or c.is_equal_approx(UiPalette.INK)
				seen_colour = seen_colour or c.is_equal_approx(colour)
		assert_bool(seen_ink and seen_colour).override_failure_message(f).is_true()


func test_small_emblems_are_hand_drawn_twelve_px_with_binary_alpha() -> void:
	for f: String in BuildIdentity.family_ids(_db):
		var tex: Texture2D = BuildBadge.emblem_texture(str(BuildIdentity.family(_db, f)["emblem"]), Color.WHITE, 12)
		var img: Image = tex.get_image()
		assert_vector(Vector2(img.get_size())).is_equal(Vector2(12, 12))
		var opaque: int = 0
		for y: int in 12:
			for x: int in 12:
				var a: float = img.get_pixel(x, y).a
				assert_bool(a == 0.0 or a == 1.0).override_failure_message("%s alpha" % f).is_true()
				opaque += 1 if a > 0.0 else 0
		assert_int(opaque).override_failure_message(f).is_greater(30)


func test_set_rule_card_colours_the_rule_name() -> void:
	# Art critique round 2 (icons lane round 3): two lines, the rule's name in
	# the family colour over what it does, and no tier number (the pips count).
	var t: String = BuildBadge.card_bbcode("Hot streak", "Crits: next +20%", UiPalette.SPARK)
	assert_str(t).is_equal("[color=#%s]Hot streak[/color]\nCrits: next +20%%" % UiPalette.SPARK.to_html(false))
	assert_str(t).not_contains("Gambler 3")


func test_set_rule_card_text_is_two_short_lines_for_every_tier() -> void:
	var files: Dictionary = BuildsFixture.files()
	files["balance/ui.json"] = BuildsFixture.shipped("res://data/balance/ui.json")
	var db: GameDb = DataFactory.db(files)
	for f: String in BuildIdentity.family_ids(db):
		for tier: int in BuildIdentity.tiers(db, f):
			var c: Dictionary = BuildBadge.card_text(db, f, tier, str(BuildIdentity.set_bonus(db, f, tier).get("text", "")))
			assert_bool(c != BuildBadge.card_text(null, f, tier, "x: y")).override_failure_message("%s %d has no ui.json card" % [f, tier]).is_true()
			assert_str(str(c["title"])).override_failure_message("%s %d title" % [f, tier]).is_not_empty()
			assert_int(str(c["line"]).length()).override_failure_message("%s %d line too long" % [f, tier]).is_less_equal(18)
			assert_bool(str(c["line"]).contains("\n")).is_false()


func test_set_rule_card_falls_back_to_the_rule_name() -> void:
	var c: Dictionary = BuildBadge.card_text(null, "gambler", 9, "Hot streak: each crit hits harder.")
	assert_str(str(c["title"])).is_equal("Hot streak")
	assert_str(str(c["line"])).is_equal("each crit hits harder.")


func test_badge_signature_changes_with_the_build() -> void:
	var run: RunData = BuildsFixture.run(["gamblers_thumb_ring"])
	var a: String = BuildBadge.signature(run)
	run.perk_ids.append("eagle_eye")
	assert_str(BuildBadge.signature(run)).is_not_equal(a)
