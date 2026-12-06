extends GdUnitTestSuite
## HowToPlayScreen on real nodes with the shipped words: arrows and the
## bumpers turn pages, cancel and pause close it, the close button and the
## footer's Back close it (keyboard, gamepad and touch all leave the screen).

var _closes: int = 0


## Boots the real data and input actions once, as the game's boot does.
func before() -> void:
	if not GameData.db.balance_sections().has("how_to_play"):
		Composition.register_effects(GameData.effects)
		GameData.load_all()
	SceneRouter.input_service.apply_controls(GameData.db.controls())


func _open() -> HowToPlayScreen:
	var s := HowToPlayScreen.new()
	_closes = 0
	s.closed.connect(func() -> void: _closes += 1)
	add_child(s)
	return auto_free(s)


func _press(s: HowToPlayScreen, action: StringName) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	s._unhandled_input(e)


func test_it_opens_on_the_first_of_the_shipped_pages() -> void:
	var s: HowToPlayScreen = _open()
	await get_tree().process_frame
	assert_int(s.model.page_count()).is_greater_equal(8)
	assert_int(s.model.page).is_equal(0)


func test_right_and_bumpers_turn_pages_and_left_wraps() -> void:
	var s: HowToPlayScreen = _open()
	await get_tree().process_frame
	_press(s, &"ui_right")
	assert_int(s.model.page).is_equal(1)
	_press(s, &"ui_tab_next")
	assert_int(s.model.page).is_equal(2)
	_press(s, &"ui_tab_prev")
	_press(s, &"ui_left")
	_press(s, &"ui_left")
	assert_int(s.model.page).is_equal(s.model.page_count() - 1)


func test_accept_on_the_last_page_closes() -> void:
	var s: HowToPlayScreen = _open()
	await get_tree().process_frame
	s.model.go_to(s.model.page_count() - 1)
	_press(s, &"ui_accept")
	assert_int(_closes).is_equal(1)


func test_cancel_closes_once() -> void:
	var s: HowToPlayScreen = _open()
	await get_tree().process_frame
	_press(s, &"ui_cancel")
	_press(s, &"pause")
	assert_int(_closes).is_equal(1)


func test_the_close_button_closes() -> void:
	var s: HowToPlayScreen = _open()
	await get_tree().process_frame
	var closer: ModalCloser = s.find_child("ModalCloser", true, false) as ModalCloser
	assert_object(closer).is_not_null()
	closer.button.pressed.emit()
	assert_int(_closes).is_equal(1)


func test_the_controls_page_draws_a_row_per_control() -> void:
	var s: HowToPlayScreen = _open()
	await get_tree().process_frame
	s.model.go_to(s.model.page_count() - 1)
	s.show_page(s.model.page)
	var grid: GridContainer = null
	for n: Node in s.find_children("*", "GridContainer", true, false):
		grid = n as GridContainer
	assert_object(grid).is_not_null()
	# A header row plus one row per control, four cells each.
	assert_int(grid.get_child_count()).is_equal(4 * (1 + s.model.control_rows().size()))
