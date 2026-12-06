extends GdUnitTestSuite
## ChamberCopy: the run map side card's words. Reward numbers must come from
## the balance data, so the card never promises what the game does not give.

## Hearth rest fraction for the fixture (a value unlike the shipped one, so
## the test proves the card reads the data).
const REST_PCT: float = 0.4


## RunFixture's content plus a minimal economy section for the Hearth line.
func _db() -> GameDb:
	var files: Dictionary = RunFixture.files()
	files["balance/economy.json"] = {"schema_version": 1, "economy": {"hearth": {"rest_pct": REST_PCT}}}
	var reg := EffectRegistry.new()
	BuildEffects.register(reg)
	return DataFactory.db(files, reg)


func test_every_type_has_a_title_flavour_and_rewards() -> void:
	var db: GameDb = _db()
	for t: StringName in MapNode.TYPES:
		assert_str(ChamberCopy.title(t)).is_not_empty()
		assert_str(ChamberCopy.flavour(t)).is_not_empty()
		assert_bool(ChamberCopy.rewards(t, 1, db).is_empty()).override_failure_message("%s has no rewards" % t).is_false()


func test_reward_icons_are_on_the_pip_sheet() -> void:
	var db: GameDb = _db()
	for t: StringName in MapNode.TYPES:
		for tok: Dictionary in ChamberCopy.rewards(t, 2, db):
			assert_bool(MapArt.REWARD_KINDS.has(tok["icon"])).override_failure_message("%s: %s" % [t, tok]).is_true()
			assert_str(str(tok["text"])).is_not_empty()


func test_room_xp_matches_progression_in_every_act() -> void:
	var db: GameDb = _db()
	var prog := Progression.new(db)
	for act: int in [1, 2, 3]:
		var fight: Array[Dictionary] = ChamberCopy.rewards(MapNode.FIGHT, act, db)
		assert_str(str(fight[0]["text"])).is_equal("+%d XP" % prog.source_xp("room_clear_xp", act))
		var elite: Array[Dictionary] = ChamberCopy.rewards(MapNode.ELITE, act, db)
		assert_str(str(elite[0]["text"])).is_equal("+%d XP" % prog.source_xp("elite_clear_xp", act))


func test_hearth_rest_matches_the_economy_balance() -> void:
	var db: GameDb = _db()
	var pct: int = roundi(100.0 * REST_PCT)
	var hearth: Array[Dictionary] = ChamberCopy.rewards(MapNode.HEARTH, 1, db)
	assert_str(str(hearth[0]["text"])).is_equal("Heal %d%%" % pct)


func test_without_data_the_card_still_has_words() -> void:
	var fight: Array[Dictionary] = ChamberCopy.rewards(MapNode.FIGHT, 1, null)
	assert_str(str(fight[0]["text"])).is_equal("XP")
	assert_bool(ChamberCopy.rewards(MapNode.HEARTH, 1, null).is_empty()).is_false()


func test_unknown_type_has_no_rewards_or_flavour() -> void:
	assert_bool(ChamberCopy.rewards(&"nope", 1, null).is_empty()).is_true()
	assert_str(ChamberCopy.flavour(&"nope")).is_empty()
	assert_str(ChamberCopy.title(&"nope")).is_equal("Nope")
