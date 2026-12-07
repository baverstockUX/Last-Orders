extends GdUnitTestSuite
## ClassSelectModel: the class select screen's cards per unlock state
## (design/gdd/veterans-and-classes.md rule 8), and that the screen's
## reading of "what would choosing this do" matches the rules it presents
## ([PlayerClasses], [Legacy]). Uses the shipped data, like the class tests.

const S := ClassSelectModel.State
const O := ClassSelectModel.Outcome
const WITCH: String = "hedge_witch"
const NEWCOMER: String = "newcomer"

var _db: GameDb
var _profile: ProfileData
var _cfg: Dictionary


func before_test() -> void:
	_db = VeteranTestData.db()
	_profile = ProfileData.new()
	var cfg: Variant = _db.balance_value("ui", "class_select", {})
	_cfg = cfg if cfg is Dictionary else {}


func _model() -> ClassSelectModel:
	return ClassSelectModel.new(_db, _profile, _cfg)


func _unlock() -> void:
	_profile.legacy = {"classes_unlocked": [WITCH], "stories_completed": 1}


func _open() -> void:
	_unlock()
	_profile.legacy["class_select_open"] = true


# ---------------------------------------------------------------- states

func test_fresh_profile_shows_the_newcomer_and_a_locked_silhouette() -> void:
	var m := _model()
	var cards: Array[Dictionary] = m.cards()
	assert_int(cards.size()).is_equal(2)
	assert_str(cards[0]["id"]).is_equal(NEWCOMER)
	assert_int(m.state(NEWCOMER)).is_equal(S.CURRENT)
	assert_int(m.state(WITCH)).is_equal(S.LOCKED)
	assert_int(m.outcome(NEWCOMER)).is_equal(O.KEEP)
	assert_int(m.outcome(WITCH)).is_equal(O.LOCKED)
	assert_str(m.default_focus()).is_equal(NEWCOMER)


func test_a_locked_card_hides_who_it_is_and_hints_at_the_unlock() -> void:
	var card: Dictionary = _model().card(WITCH)
	assert_bool(card["locked"]).is_true()
	assert_str(card["name"]).is_equal(str(_cfg["locked_name"]))
	assert_str(card["name"]).is_not_equal(str(_db.hero_class(WITCH)["name"]))
	assert_str(card["tagline"]).is_equal(str(_cfg["cards"][WITCH]["unlock_hint"]))
	assert_str(card["frame"]).is_equal(ClassSelectModel.LOCKED_FRAME)
	# The silhouette still wears her shape, but nothing of the kit is told.
	assert_str(card["entity"]).is_equal(WITCH)
	assert_str(card["weapon"]["id"]).is_empty()
	assert_str(card["spell"]["id"]).is_empty()
	assert_str(card["trait"]["name"]).is_empty()
	assert_str(card["flourish"]).is_empty()
	assert_str(card["accessibility"]).contains(str(_cfg["locked_note"]))
	assert_str(card["accessibility"]).not_contains("Hedge")


func test_unlocked_but_not_open_offers_the_new_class_as_a_new_story() -> void:
	_unlock()
	var m := _model()
	assert_int(m.state(NEWCOMER)).is_equal(S.CURRENT)
	assert_int(m.state(WITCH)).is_equal(S.NEW_STORY)
	assert_int(m.outcome(WITCH)).is_equal(O.NEW_STORY)
	assert_str(m.card(WITCH)["note"]).is_equal(str(_cfg["new_story_note"]))
	assert_str(m.title()).is_equal(str(_cfg["title_new_story"]))
	# The same rule Legacy states: this is the class a new story is offered as.
	assert_str(Legacy.new(_db, _profile).offered_class()).is_equal(WITCH)
	assert_bool(NewStoryFlow.starts_new_story(_db, _profile, WITCH)).is_true()
	assert_bool(NewStoryFlow.starts_new_story(_db, _profile, NEWCOMER)).is_false()
	assert_bool(NewStoryFlow.starts_new_story(_db, _profile, "")).is_false()


func test_once_open_every_unlocked_class_is_selectable_and_the_pick_is_current() -> void:
	_open()
	var m := _model()
	assert_int(m.state(NEWCOMER)).is_equal(S.CURRENT)
	assert_int(m.state(WITCH)).is_equal(S.SELECTABLE)
	assert_int(m.outcome(WITCH)).is_equal(O.CHOOSE)
	assert_str(m.title()).is_equal(str(_cfg["title"]))
	assert_bool(PlayerClasses.new(_db, _profile).choose(WITCH)).is_true()
	m = _model()
	assert_int(m.state(WITCH)).is_equal(S.CURRENT)
	assert_int(m.state(NEWCOMER)).is_equal(S.SELECTABLE)
	assert_str(m.default_focus()).is_equal(WITCH)
	assert_bool(m.card(WITCH)["current"]).is_true()
	assert_bool(NewStoryFlow.starts_new_story(_db, _profile, WITCH)).is_false()


func test_outcomes_agree_with_the_class_rules_in_every_unlock_state() -> void:
	for setup: Callable in [func() -> void: pass, _unlock, _open]:
		_profile = ProfileData.new()
		setup.call()
		var m := _model()
		var rules := PlayerClasses.new(_db, _profile)
		for c: Dictionary in rules.all():
			var id: String = str(c["id"])
			var can_pick: bool = m.outcome(id) == O.CHOOSE or m.outcome(id) == O.KEEP
			assert_bool(can_pick).override_failure_message(id).is_equal(rules.selectable().has(id))
			assert_bool(m.outcome(id) == O.LOCKED).is_equal(rules.is_locked(id))


func test_an_unknown_class_is_locked() -> void:
	assert_int(_model().outcome("bard")).is_equal(O.LOCKED)
	assert_bool(_model().card("bard")["locked"]).is_true()


# ---------------------------------------------------------------- the kit

func test_cards_show_each_class_kit_from_the_class_data() -> void:
	_open()
	var m := _model()
	var witch: Dictionary = m.card(WITCH)
	var data: Dictionary = _db.hero_class(WITCH)
	assert_str(witch["name"]).is_equal(str(data["name"]))
	assert_str(witch["weapon"]["id"]).is_equal(str(data["weapon_id"]))
	assert_str(witch["weapon"]["name"]).is_equal(str(_db.weapon(str(data["weapon_id"]))["name"]))
	assert_str(witch["spell"]["id"]).is_equal(str(data["spell_id"]))
	assert_int(witch["max_hp"]).is_equal(int(data["max_hp"]))
	assert_str(witch["health"]).contains(str(int(data["max_hp"])))
	assert_str(witch["entity"]).is_equal(WITCH)
	var newcomer: Dictionary = m.card(NEWCOMER)
	# No weapon of her own in the data: the weapon every night starts with.
	assert_str(newcomer["weapon"]["id"]).is_equal("shortsword")
	assert_str(newcomer["spell"]["id"]).is_empty()
	assert_str(newcomer["spell"]["name"]).is_equal(str(_cfg["no_spell"]))
	assert_int(newcomer["max_hp"]).is_equal(int(_db.hero_class(NEWCOMER)["max_hp"]))


func test_trait_text_writes_in_the_class_numbers() -> void:
	var data: Dictionary = _db.hero_class(WITCH)
	var text: String = ClassSelectModel.trait_text("{stats}. {kill_mana} mana, {spell_cost_pct}% less.", data)
	assert_str(text).is_equal("Wits +2, Might -1. 5 mana, 15% less.")
	assert_str(_model().card(WITCH)["tagline"]).is_not_empty()
	_open()
	assert_str(_model().card(WITCH)["trait"]["text"]).not_contains("{")
	assert_str(ClassSelectModel.stats_text({})).is_empty()
	assert_str(ClassSelectModel.stats_text({"charm": 0, "might": 3})).is_equal("Might +3")


func test_every_shipped_class_has_card_words_and_a_flourish_its_sprite_can_play() -> void:
	_open()
	for c: Dictionary in PlayerClasses.new(_db, _profile).all():
		var id: String = str(c["id"])
		var card: Dictionary = _model().card(id)
		assert_str(card["tagline"]).override_failure_message(id).is_not_empty()
		assert_str(card["trait"]["name"]).override_failure_message(id).is_not_empty()
		assert_bool(UiKit.RARITIES.has(StringName(str(card["frame"])))).is_true()
		var frames: SpriteFrames = SpriteLibrary.frames(str(card["entity"]))
		assert_bool(frames.has_animation(&"idle")).is_true()
		assert_bool(frames.has_animation(StringName(str(card["flourish"])))).override_failure_message(id).is_true()
		# One line: the identity fits the card at Text size 100%.
		var w: float = UiFonts.font_for(&"body", UiFonts.JERSEY_STYLE, 100).get_string_size(str(card["tagline"]),
			HORIZONTAL_ALIGNMENT_LEFT, -1, UiFonts.size_for(&"body", UiFonts.JERSEY_STYLE, 100)).x
		assert_float(w).override_failure_message("%s tagline is %d px" % [id, w]).is_less(ClassCard.card_width(_cfg, 100) - 24.0)
		# The name fits in the title font.
		var name_w: float = UiFonts.font_for(&"title", UiFonts.JERSEY_STYLE, 100).get_string_size(str(card["name"]),
			HORIZONTAL_ALIGNMENT_LEFT, -1, UiFonts.size_for(&"title", UiFonts.JERSEY_STYLE, 100)).x
		assert_float(name_w).override_failure_message("%s name is %d px" % [id, name_w]).is_less(ClassCard.card_width(_cfg, 100) - 24.0)


func test_missing_words_fall_back_so_a_card_is_never_blank() -> void:
	_open()
	var bare := ClassSelectModel.new(_db, _profile, null)
	var card: Dictionary = bare.card(WITCH)
	assert_str(card["name"]).is_not_empty()
	assert_str(card["tagline"]).is_equal(str(_db.hero_class(WITCH)["blurb"]))
	assert_str(card["frame"]).is_equal(ClassSelectModel.DEFAULT_FRAME)
	assert_str(bare.title()).is_not_empty()
	assert_str(bare.back_text()).is_not_empty()


# ---------------------------------------------------------------- the card

func test_card_frames_light_on_focus_and_a_locked_card_never_does() -> void:
	assert_array(ClassCard.frame_for({"frame": "boon"}, false)).is_equal(["boon", false, false])
	assert_array(ClassCard.frame_for({"frame": "boon"}, true)).is_equal(["boon", true, false])
	assert_array(ClassCard.frame_for({"frame": "boon", "locked": true}, true)).is_equal(["common", false, true])


func test_card_widens_for_large_text_only() -> void:
	assert_float(ClassCard.card_width({"card_w": 200, "large_text_card_scale": 1.5}, 100)).is_equal(200.0)
	assert_float(ClassCard.card_width({"card_w": 200, "large_text_card_scale": 1.5}, 125)).is_equal(300.0)
	assert_float(ClassCard.card_width({"card_w": 200, "large_text_card_scale": 0.5}, 150)).is_equal(200.0)


func test_sprite_crop_and_origin_keep_the_feet_on_the_stage_floor() -> void:
	assert_that(ClassCard.crop_rect([40, 14, 58, 66])).is_equal(Rect2(40, 14, 58, 66))
	assert_that(ClassCard.crop_rect("nonsense")).is_equal(Rect2(40, 14, 58, 66))
	assert_that(ClassCard.crop_rect([0, 0, 0, 10])).is_equal(Rect2(40, 14, 58, 66))
	# Cell 128 x 80, anchor column 64: at 2x the cell's bottom row lands on
	# the view's bottom edge (66 rows x 2) and the anchor 24 columns in.
	var origin: Vector2 = ClassCard.sprite_origin({"cell": [128, 80], "anchor": [64, 79]}, Rect2(40, 14, 58, 66), 2)
	assert_that(origin).is_equal(Vector2(48, 132))
	assert_that(ClassCard.silhouette_colour("INK")).is_equal(UiPalette.INK)
	assert_that(ClassCard.silhouette_colour("no_such_colour")).is_equal(UiPalette.INK)
