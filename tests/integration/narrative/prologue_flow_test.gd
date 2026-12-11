extends GdUnitTestSuite
## The opening story played as a scene (design/gdd/opening-story.md,
## acceptance criteria 3, 5, 6, 9 and 12): with no input it runs to the end
## by itself; a replay changes nothing; holding Accept skips and marks it
## seen; holding the screen walks. Runs the real scene with a faster clock
## and no routing or saving at the end.

const SCENE: String = "res://src/narrative/prologue/prologue.tscn"

var _saved_profile: ProfileData


func before_test() -> void:
	if not GameData.db.balance_sections().has("prologue"):
		Composition.register_effects(GameData.effects)
		GameData.load_all()
	SceneRouter.input_service.apply_controls(GameData.db.controls())
	_saved_profile = Profile.data
	Profile.data = ProfileData.new()
	PrologueGate.replay = false


func after_test() -> void:
	Input.action_release(&"ui_accept")
	Profile.data = _saved_profile
	PrologueGate.replay = false


func _view(replay: bool, scale: float, start: String = "") -> PrologueView:
	PrologueGate.replay = replay
	var v: PrologueView = (load(SCENE) as PackedScene).instantiate()
	v.route_on_end = false
	v.time_scale = scale
	v.start_scene = start
	add_child(v)
	return auto_free(v)


func test_replay_runs_to_the_end_without_input_and_changes_nothing() -> void:
	var v := _view(true, 40.0)
	var ended: Array = []
	v.finished.connect(func(skipped: bool) -> void: ended.append(skipped))
	# After the scene's own setup (the tip overlay fills in empty defaults).
	var before: Dictionary = Profile.data.to_dict()
	await await_until(func() -> bool: return not ended.is_empty(), 60000)
	assert_array(ended).is_equal([false])
	var after: Dictionary = Profile.data.to_dict()
	assert_that(after).is_equal(before)


func test_holding_accept_skips_and_marks_seen() -> void:
	var v := _view(false, 1.0)
	var ended: Array = []
	v.finished.connect(func(skipped: bool) -> void: ended.append(skipped))
	await await_millis(300)
	Input.action_press(&"ui_accept")
	await await_until(func() -> bool: return not ended.is_empty(), 5000)
	Input.action_release(&"ui_accept")
	assert_array(ended).is_equal([true])
	assert_bool(FlagStore.new(Profile.data, GameData.db).get_bool(PrologueGate.FLAG)).is_true()


func test_holding_the_screen_walks_the_road() -> void:
	var v := _view(true, 1.0, "road")
	await await_until(func() -> bool: return v.walk() != null, 5000)
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = Vector2(200, 120)
	v._input(touch)
	await await_millis(1000)
	# Walked well before the auto-walk would start (6 s).
	assert_bool(v.walk().auto).is_false()
	assert_float(v.walk().x).is_greater(5.0)
	touch.pressed = false
	v._input(touch)


func await_until(cond: Callable, timeout_ms: int) -> void:
	var t0: int = Time.get_ticks_msec()
	while not cond.call() and Time.get_ticks_msec() - t0 < timeout_ms:
		await get_tree().process_frame
