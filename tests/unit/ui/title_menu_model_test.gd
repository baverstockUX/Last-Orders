extends GdUnitTestSuite
## TitleMenuModel: the menu's items by save, unlock and platform, the
## Continue card and the version label. TitleLights: the tavern's reaction
## to a thump from the cellar.


func test_items_plain() -> void:
	assert_array(TitleMenuModel.items(false, false, false)).is_equal([
		TitleMenuModel.NEW_NIGHT, TitleMenuModel.HOW_TO_PLAY, TitleMenuModel.PROLOGUE, TitleMenuModel.SETTINGS, TitleMenuModel.CREDITS, TitleMenuModel.QUIT])


func test_prologue_replay_sits_under_how_to_play_unless_hidden() -> void:
	var ids: Array[StringName] = TitleMenuModel.items(true, true, true)
	assert_int(ids.find(TitleMenuModel.PROLOGUE)).is_equal(ids.find(TitleMenuModel.HOW_TO_PLAY) + 1)
	assert_bool(TitleMenuModel.items(false, false, false, false).has(TitleMenuModel.PROLOGUE)).is_false()


func test_continue_only_with_a_run_and_first() -> void:
	var with_run: Array[StringName] = TitleMenuModel.items(true, false, false)
	assert_that(with_run[0]).is_equal(TitleMenuModel.CONTINUE)
	assert_bool(TitleMenuModel.items(false, true, true).has(TitleMenuModel.CONTINUE)).is_false()
	assert_that(TitleMenuModel.first_focus(true)).is_equal(TitleMenuModel.CONTINUE)
	assert_that(TitleMenuModel.first_focus(false)).is_equal(TitleMenuModel.NEW_NIGHT)


func test_new_story_sits_under_new_night_when_offered() -> void:
	var ids: Array[StringName] = TitleMenuModel.items(true, true, false)
	assert_int(ids.find(TitleMenuModel.NEW_STORY)).is_equal(ids.find(TitleMenuModel.NEW_NIGHT) + 1)
	assert_bool(TitleMenuModel.items(true, false, false).has(TitleMenuModel.NEW_STORY)).is_false()


func test_quit_is_hidden_on_the_web_and_credits_always_shows() -> void:
	for has_run: bool in [false, true]:
		for story: bool in [false, true]:
			assert_bool(TitleMenuModel.items(has_run, story, true).has(TitleMenuModel.QUIT)).is_false()
			assert_that(TitleMenuModel.items(has_run, story, false).back()).is_equal(TitleMenuModel.QUIT)
			assert_bool(TitleMenuModel.items(has_run, story, true).has(TitleMenuModel.CREDITS)).is_true()


func test_continue_card() -> void:
	var c: Dictionary = TitleMenuModel.continue_card(" The Hedge Witch ", 2, 5, 18, 24)
	assert_str(c["who"]).is_equal("The Hedge Witch")
	assert_str(c["where"]).is_equal("Act 2, row 5")
	assert_str(c["hp"]).is_equal("18/24")
	assert_float(c["hp_share"]).is_equal(0.75)
	assert_bool(c["has_hp"]).is_true()


func test_continue_card_without_health_or_row() -> void:
	var c: Dictionary = TitleMenuModel.continue_card("", 0, 0, 0, 0)
	assert_str(c["who"]).is_equal("")
	assert_str(c["where"]).is_equal("Act 1")
	assert_str(c["hp"]).is_equal("")
	assert_bool(c["has_hp"]).is_false()
	var over: Dictionary = TitleMenuModel.continue_card("x", 1, 1, 99, 20)
	assert_str(over["hp"]).is_equal("20/20")
	assert_float(over["hp_share"]).is_equal(1.0)


func test_version_text() -> void:
	assert_str(TitleMenuModel.version_text("1.2.0", "0.4.0")).is_equal("v1.2.0")
	assert_str(TitleMenuModel.version_text("  ", "0.4.0")).is_equal("v0.4.0")
	assert_str(TitleMenuModel.version_text("", "Early build")).is_equal("Early build")
	assert_str(TitleMenuModel.version_text("", "")).is_equal("")


func _rng() -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = 5
	return r


func test_walker_stops_to_listen_then_walks_on() -> void:
	var l := TitleLights.new(_rng())
	l.start_walk(7, 1.0)
	l.step(0.5)
	var x: float = l.walker().x
	l.pause_walk(1.0)
	l.step(0.5)
	assert_float(l.walker().x).is_equal(x)
	assert_float(l.walk_paused_s()).is_equal_approx(0.5, 0.001)
	l.step(0.6)
	l.step(0.5)
	assert_float(l.walker().x).is_greater(x)


func test_gutter_dims_every_light_and_not_under_reduced_motion() -> void:
	var l := TitleLights.new(_rng())
	var calm := TitleLights.new(_rng())
	l.gutter(1.5)
	l.step(0.2)
	calm.step(0.2)
	for i: int in TitleLights.KINDS.size():
		assert_float(l.steps(i)).is_less(calm.steps(i))
	var reduced := TitleLights.new(_rng())
	reduced.configure({}, true, false)
	var reduced_calm := TitleLights.new(_rng())
	reduced_calm.configure({}, true, false)
	reduced.gutter(1.5)
	reduced.step(0.2)
	reduced_calm.step(0.2)
	for i: int in TitleLights.KINDS.size():
		assert_float(reduced.steps(i)).is_equal(reduced_calm.steps(i))
