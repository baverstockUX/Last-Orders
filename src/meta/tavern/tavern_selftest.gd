class_name TavernSelftest
extends RefCounted
## Debug-only scripted walk through the tavern with real input actions
## ([code]-- --route=tavern --tavern-selftest[/code]): talk to Mara and pick
## a background through the service menu, pick a Tale at the board, throw
## the Fortune Roll at Ysolde's table, then open the cellar door. Along the
## way it checks the regulars' name tags: shown while walking, gone while a
## patron's own prompt is up and in conversation, prompts above every stack,
## a tap on a name counting as one on its patron. Prints one
## "selftest:" line per step and quits. Runs on the demo profile, so
## nothing is saved and no run starts.

var _view: TavernView
var _tree: SceneTree
var _fails: int = 0


func _init(view: TavernView) -> void:
	_view = view
	_tree = view.get_tree()


## Runs every step, prints the result and quits.
func run() -> void:
	await _frames(10)
	await _check_names()
	await _walk_to("mara")
	await _frames(20)
	_check("mara's prompt replaces her name", _view._prompts["mara"].is_shown() and _view._names.alpha("mara") == 0.0)
	await _press(&"interact")
	_check("talk opens", _view._mode == TavernView.Mode.TALK)
	await _frames(20)
	_check("names hidden in conversation", _max_name_alpha() == 0.0)
	for i: int in 12:
		if _view._view.is_choosing():
			break
		await _press(&"ui_accept")
		await _frames(4)
	_check("service menu shown", _view._view.is_choosing())
	await _press(&"ui_accept")
	await _frames(6)
	var panel: Node = _panel()
	_check("background panel opens", panel is BackgroundPanel)
	await _press(&"ui_accept")
	await _frames(4)
	_check("background chosen", not _view.flags.get_string("background").is_empty())
	if _panel() != null:
		await _press(&"ui_cancel")
	await _frames(6)
	_check("back to walking", _view._mode == TavernView.Mode.WALK)
	await _frames(20)
	_check("names back after talking", _max_name_alpha() > 0.0)
	await _walk_to("tale_board")
	await _press(&"interact")
	await _frames(6)
	_check("tale panel opens", _panel() is TalePanel)
	await _press(&"ui_accept")
	# The book stamps its seal and holds it a moment before closing.
	for _i: int in 90:
		if not _view.director.chosen_tale().is_empty():
			break
		await _frames(1)
	_check("tale chosen", not _view.director.chosen_tale().is_empty())
	if _panel() != null:
		await _press(&"ui_cancel")
	await _frames(6)
	await _walk_to("ysolde")
	await _press(&"interact")
	for i: int in 12:
		if _view._view.is_choosing():
			break
		await _press(&"ui_accept")
		await _frames(4)
	await _press(&"ui_accept")
	await _frames(6)
	_check("fortune panel opens", _panel() is FortunePanel)
	await _press(&"ui_accept")
	await _tree.create_timer(2.0).timeout
	_check("fortune rolled", _view.fortune.has_result())
	await _press(&"ui_cancel")
	await _frames(6)
	_check("door open", _view.director.door_open(_view.fortune))
	await _walk_to("cellar")
	await _press(&"interact")
	await _frames(4)
	_check("descending", _view._mode == TavernView.Mode.DESCEND)
	print("selftest: %s (%d failed)" % ["PASS" if _fails == 0 else "FAIL", _fails])
	_tree.quit(0 if _fails == 0 else 1)


## Name tags with the Newcomer by the front door: every regular in view
## has a tag, each prompt sits above its patron's stack, a tap on Tobin's
## name finds Tobin, and the ghosts have none.
func _check_names() -> void:
	_view._player.position.x = 120.0
	await _frames(30)
	var tags: NameTags = _view._names
	_check("mara's name shows", tags.alpha("mara") > 0.0 and tags.text("mara") == TavernView.station_name("mara"))
	var above: bool = true
	for id: String in tags.ids():
		above = above and (_view._prompts[id] as InteractionPrompt).position.y <= tags.stack_top(id)
	_check("prompts above every name", above)
	_check("a tap on a name finds its patron", _view.station_at(tags.label_rect("tobin").get_center()) == "tobin")
	_check("no ghost names", not Array(tags.ids()).any(func(id: String) -> bool: return id.begins_with("ghost")))


func _max_name_alpha() -> float:
	var top: float = 0.0
	for id: String in _view._names.ids():
		top = maxf(top, _view._names.alpha(id))
	return top


func _check(what: String, ok: bool) -> void:
	print("selftest: %s %s" % ["ok  " if ok else "FAIL", what])
	if not ok:
		_fails += 1


func _panel() -> Node:
	var o: CanvasLayer = _view._overlay
	for c: Node in o.get_children():
		if c is TavernPanel and not c.is_queued_for_deletion():
			return c
	return null


func _walk_to(id: String) -> void:
	_view._player.position.x = _view._station_x(id)
	await _frames(4)


func _press(action: StringName) -> void:
	var down := InputEventAction.new()
	down.action = action
	down.pressed = true
	Input.parse_input_event(down)
	await _frames(2)
	var up := InputEventAction.new()
	up.action = action
	up.pressed = false
	Input.parse_input_event(up)
	await _frames(2)


func _frames(n: int) -> void:
	for i: int in n:
		await _tree.process_frame
