extends GdUnitTestSuite
## ClassSelectScreen on real nodes with the shipped data: the cards it
## builds per unlock state, that a locked card refuses, that a choice and a
## cancel each report once and hand input back at once (the exit is only
## the picture, [PanelMotion]), and the tavern's one-call way in.

const WITCH: String = "hedge_witch"
const NEWCOMER: String = "newcomer"

var _db: GameDb
var _profile: ProfileData
var _host: Control
var _results: Array[String] = []


func before_test() -> void:
	_db = VeteranTestData.db()
	_profile = ProfileData.new()
	_results.clear()
	_host = Control.new()
	_host.size = Vector2(640, 360)
	add_child(_host)


func after_test() -> void:
	if is_instance_valid(_host):
		_host.free()


func _open(legacy: Dictionary = {}) -> ClassSelectScreen:
	_profile.legacy = legacy
	var s := ClassSelectScreen.new()
	s.setup(_db, _profile)
	_host.add_child(s)
	s.finished.connect(func(id: String) -> void: _results.append(id))
	return s


func _settle(frames: int = 3) -> void:
	for i: int in frames:
		await get_tree().process_frame


func test_one_card_per_class_and_the_current_one_takes_focus() -> void:
	var s := _open()
	await _settle()
	assert_int(s.cards().size()).is_equal(2)
	assert_bool(s.card_for(NEWCOMER).is_locked()).is_false()
	assert_bool(s.card_for(WITCH).is_locked()).is_true()
	assert_object(get_viewport().gui_get_focus_owner()).is_same(s.card_for(NEWCOMER))
	assert_object(ModalCloser.top()).is_not_null()
	# Locked cards can still take focus, so the hint can be read with a pad.
	assert_int(s.card_for(WITCH).focus_mode).is_equal(Control.FOCUS_ALL)
	assert_str(s.card_for(WITCH).accessibility_name).is_not_empty()


func test_a_locked_card_refuses_and_the_screen_stays_open() -> void:
	var s := _open()
	await _settle()
	assert_bool(await s.choose(WITCH)).is_false()
	assert_array(_results).is_empty()
	assert_bool(PanelMotion.is_closing(s.get_node(^"Holder/Content"))).is_false()


func test_choosing_reports_once_hands_input_back_and_frees_the_screen() -> void:
	var s := _open({"classes_unlocked": [WITCH], "stories_completed": 1, "class_select_open": true})
	await _settle()
	s.card_for(WITCH).pressed.emit()
	# A second press and a cancel during the flourish change nothing.
	s.card_for(NEWCOMER).pressed.emit()
	s.cancel()
	await s.finished
	assert_array(_results).is_equal([WITCH])
	# Input is back the moment the answer is given: no closer left on top.
	assert_object(ModalCloser.top()).is_null()
	assert_int(s.mouse_behavior_recursive).is_equal(Control.MOUSE_BEHAVIOR_DISABLED)
	await get_tree().create_timer(0.4).timeout
	assert_bool(is_instance_valid(s)).is_false()
	assert_array(_results).is_equal([WITCH])
	# The screen itself changed nothing: applying the choice is the caller's.
	assert_str(str(_profile.tavern.get(PlayerClasses.TAVERN_KEY, ""))).is_empty()


func test_cancel_reports_no_class_and_restores_focus() -> void:
	var before := Button.new()
	_host.add_child(before)
	before.grab_focus()
	var s := _open()
	await _settle()
	s.cancel()
	s.cancel()
	assert_array(_results).is_equal([""])
	assert_object(get_viewport().gui_get_focus_owner()).is_same(before)
	assert_object(ModalCloser.top()).is_null()
	await get_tree().create_timer(0.4).timeout
	assert_bool(is_instance_valid(s)).is_false()


func test_the_tavern_row_button_opens_the_screen_and_picks_a_selectable_class() -> void:
	_profile.legacy = {"classes_unlocked": [WITCH], "stories_completed": 1, "class_select_open": true}
	var classes := PlayerClasses.new(_db, _profile)
	var picked: Array[String] = []
	var panel := Control.new()
	_host.add_child(panel)
	var b: Button = ClassSelectScreen.row_button(panel, classes, func(id: String) -> void: picked.append(id))
	panel.add_child(b)
	assert_str(b.text).is_not_empty()
	b.pressed.emit()
	await _settle()
	var screen: ClassSelectScreen = null
	for n: Node in _host.get_children():
		if n is ClassSelectScreen:
			screen = n
	assert_object(screen).is_not_null()
	await screen.choose(WITCH)
	await _settle()
	assert_array(picked).is_equal([WITCH])
