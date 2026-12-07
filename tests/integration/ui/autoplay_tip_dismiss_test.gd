extends GdUnitTestSuite
## The autoplay bot and first-night tips (hud-and-menus.md rule 16): a tip
## card pauses the game until it is closed, so the bot presses the card's
## "Got it" button the way a player would, and a fresh-profile bot run needs
## no --no-tips.

const TIP: Dictionary = {"key": "test_bot_tip", "title": "A test tip", "text": "Read me, then press Got it."}

var _tips: TipOverlay
var _bot: AutoplayBot
var _was_paused: bool = false
var _record: Dictionary = {}


func before_test() -> void:
	_was_paused = get_tree().paused
	_record = Profile.data.onboarding.duplicate(true)
	_tips = TipOverlay.new()
	add_child(_tips)
	# Not added to the tree: its _ready would point the save service at the
	# bot's own folder. The tip check needs no tree.
	_bot = auto_free(AutoplayBot.new())


func after_test() -> void:
	if is_instance_valid(_tips):
		_tips.free()
	get_tree().paused = _was_paused
	Profile.data.onboarding = _record


func test_no_card_means_nothing_to_press() -> void:
	assert_object(TipOverlay.current()).is_same(_tips)
	assert_bool(_tips.is_showing()).is_false()
	assert_object(_tips.ok_button()).is_null()
	assert_str(_tips.showing_key()).is_empty()
	assert_bool(_bot.try_dismiss_tip()).is_false()


func test_a_showing_card_pauses_and_offers_got_it() -> void:
	_tips._show(TIP.duplicate())
	assert_bool(_tips.is_showing()).is_true()
	assert_bool(get_tree().paused).is_true()
	assert_str(_tips.showing_key()).is_equal(str(TIP["key"]))
	assert_str(_tips.ok_button().text).is_equal("Got it")


func test_bot_presses_got_it_and_the_game_resumes() -> void:
	_tips._show(TIP.duplicate())
	assert_bool(_bot.try_dismiss_tip()).is_true()
	assert_bool(_tips.is_showing()).is_false()
	assert_bool(get_tree().paused).is_equal(_was_paused)
	# The Tips setting is untouched: Got it, not Turn off tips.
	assert_bool(bool(Profile.data.effective_settings().get("tips", true))).is_true()
	assert_bool(_bot.try_dismiss_tip()).is_false()


func test_bot_reads_the_card_before_pressing() -> void:
	_tips._show(TIP.duplicate())
	_bot._watch_tips(AutoplayBot.TIP_READ_S * 0.5)
	assert_bool(_tips.is_showing()).is_true()
	_bot._watch_tips(AutoplayBot.TIP_READ_S * 0.6)
	assert_bool(_tips.is_showing()).is_false()
	assert_int(_bot._tips_closed).is_equal(1)


func test_bot_closes_each_card_of_a_queue() -> void:
	_tips._show(TIP.duplicate())
	assert_bool(_bot.try_dismiss_tip()).is_true()
	var second: Dictionary = TIP.duplicate()
	second["key"] = "test_bot_tip_2"
	_tips._show(second)
	assert_str(_tips.showing_key()).is_equal("test_bot_tip_2")
	assert_bool(_bot.try_dismiss_tip()).is_true()
	assert_bool(get_tree().paused).is_equal(_was_paused)
