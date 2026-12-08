extends Node
## Debug-only gamepad bot (QA evidence for the Controller lane; owner request
## 2026-12-06: "make this work well with a controller"). Plays from the
## title through the tavern (every patron, every panel opened and closed,
## the pause menu and settings), the run map, fights, events, the merchant,
## treasure, the Hearth, level-ups and the results screen using ONLY
## synthetic gamepad events ([InputEventJoypadButton] and
## [InputEventJoypadMotion] through [code]Input.parse_input_event[/code]).
## It reads scenes to decide what to do, never to do it: every button is
## reached by moving focus with the d-pad or the left stick and pressed with
## South; panels are left with East; the pause menu opens with Start.
##
## It fails loudly. Each problem is a log line
## [code]PADBOT FAIL screen=<scene>[/<panel>] <what>[/code]:
## - focus empty, hidden or behind the open panel for more than 2 s while
##   something on screen can take it;
## - a button the bot wants cannot be reached with the d-pad;
## - East does not close a panel, or a screen cannot be left;
## - Start does not open the pause menu in play.
## After a failure the bot recovers (it presses the button directly and says
## so with RECOVER) so one run lists every problem; the process exits with
## code 1 when any FAIL was logged ([code]--padbot-strict[/code] quits at
## the first). Rescues by the [PadRouter] focus guard are logged as RESCUE
## lines (the screen lost focus and the guard put it back);
## [code]--no-focus-guard[/code] turns the guard off to see raw behaviour.
##
## Started by [InputService] in debug builds when the user arguments contain
## [code]--padbot[/code]:
## [codeblock]
## godot --path . --rendering-driver opengl3 -- --padbot --seconds=200 --shots=production/qa/evidence/input/shots
## [/codeblock]
## Options: [code]--seconds=N[/code] (default 240), [code]--shots=DIR[/code],
## [code]--runs=N[/code] (stop after N finished runs, default 2),
## [code]--pad-family=xbox|playstation|nintendo[/code] (prompt glyphs to
## show), [code]--guard-until-boss[/code] (the first run cannot die before
## the Act 1 boss). Saves go to [code]user://padbot/[/code], started fresh.
## How to run it and read the log: production/qa/evidence/input/pad-bot.md.

const SAVE_DIR: String = "user://padbot/"
const SCRIPT_PATH: String = "res://src/debug/pad_bot.gd"
const DEVICE: int = 0
## Focus may be missing this long on a menu before it is a failure.
const FOCUS_LOST_LIMIT_S: float = 2.0
## A panel must be gone this long after East.
const CLOSE_LIMIT_S: float = 1.5
## Scenes that are menus: something must hold focus whenever something can.
const MENU_SCENES: Array[StringName] = [&"title", &"run_map", &"event", &"merchant", &"treasure", &"hearth", &"run_results"]
const PATRONS: Array[String] = ["mara", "tobin", "hal", "brenna", "pip", "ysolde"]

var seconds_limit: float = 240.0
var shots_dir: String = ""
var runs_target: int = 2
var strict: bool = false
var family: String = ""
var guard: bool = true
var guard_until_boss: bool = false

var _t: float = 0.0
var _scene: StringName = &""
var _scene_t: float = 0.0
var _gen: int = 0
var _shot_index: int = 0
var _shot_tags: Dictionary = {}
var _visits: Dictionary = {}
var _runs_done: int = 0
var _quitting: bool = false
var _fails: Array[String] = []
var _warns: Array[String] = []
var _rescues: Array[String] = []
var _recovers: int = 0
var _tested: Dictionary = {}
var _focus_bad_s: float = 0.0
var _tip_key: String = ""
var _tip_t: float = 0.0
var _tip_failed: Dictionary = {}
var _focus_play_warned: StringName = &""
var _stick: Vector2 = Vector2.ZERO
var _held: Dictionary = {}   # JoyButton -> true
var _taps: Dictionary = {}   # JoyButton -> physics frames left
var _last_x: float = 0.0
var _stuck_t: float = 0.0
var _jump_t: float = 0.0
var _air_jump_ready: bool = false
var _roll_cd: float = 0.0
var _teach_flip: bool = false
var _attack_cd: float = 0.0
var _item_cd: float = 0.0
var _act1_boss_reached: bool = false
var _driving_combat: bool = false
var _summary: Array[String] = []
## --padbot-start=<scene id>: from the title go straight to one screen (with
## the screen's own demo run), for a quick look at one screen with the pad.
var start_scene: String = ""


## Called by [InputService] while the autoloads are being built, before boot
## loads the save: points saves at a private, emptied folder and adds the
## bot to the tree once the engine is ready.
static func launch() -> void:
	if not OS.is_debug_build():
		return
	var loop: SceneTree = Engine.get_main_loop() as SceneTree
	var bot: Node = (load(SCRIPT_PATH) as Script).new() as Node
	bot.name = "PadBot"
	bot.call(&"isolate_saves")
	loop.root.add_child.call_deferred(bot)


## Empties [constant SAVE_DIR] and points the save service at it.
func isolate_saves() -> void:
	var abs_dir: String = ProjectSettings.globalize_path(SAVE_DIR)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var d: DirAccess = DirAccess.open(abs_dir)
	if d != null:
		for f: String in d.get_files():
			d.remove(f)
	SaveService.store.dir = SAVE_DIR


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--seconds="):
			seconds_limit = maxf(10.0, a.trim_prefix("--seconds=").to_float())
		elif a.begins_with("--shots="):
			shots_dir = a.trim_prefix("--shots=")
		elif a.begins_with("--runs="):
			runs_target = maxi(1, a.trim_prefix("--runs=").to_int())
		elif a.begins_with("--pad-family="):
			family = a.trim_prefix("--pad-family=")
		elif a == "--padbot-strict":
			strict = true
		elif a == "--no-focus-guard":
			guard = false
		elif a == "--guard-until-boss":
			guard_until_boss = true
		elif a.begins_with("--padbot-start="):
			start_scene = a.trim_prefix("--padbot-start=")
	if shots_dir == "":
		shots_dir = "user://padbot_shots"
	if not shots_dir.begins_with("user://") and not shots_dir.begins_with("res://") and not shots_dir.is_absolute_path():
		shots_dir = "res://" + shots_dir
	shots_dir = ProjectSettings.globalize_path(shots_dir)
	DirAccess.make_dir_recursive_absolute(shots_dir)
	SceneRouter.scene_changed.connect(_on_scene_changed)
	_log("start seconds=%d shots=%s runs=%d family=%s guard=%s strict=%s" % [
		int(seconds_limit), shots_dir, runs_target, family if family != "" else "auto", guard, strict])
	_hook_router.call_deferred()


func _hook_router() -> void:
	var pad: PadRouter = _pad_router()
	if pad == null:
		await get_tree().create_timer(0.5, true, false, true).timeout
		pad = _pad_router()
	if pad == null:
		_warn("no PadRouter on the shell: menu repeat and the focus guard are missing")
		return
	pad.guard_enabled = guard
	pad.focus_rescued.connect(func(reason: String, target: Control) -> void:
		var line: String = "RESCUE screen=%s reason=%s target='%s'" % [_screen_name(), reason, _label(target)]
		_rescues.append(line)
		_log(line))
	if family != "":
		SceneRouter.input_service.set_prompt_style(family)


func _pad_router() -> PadRouter:
	return SceneRouter.get_node_or_null(NodePath(PadRouter.NODE_NAME)) as PadRouter


func _log(text: String) -> void:
	print("PADBOT t=%6.1f %s" % [_t, text])


func _fail(text: String) -> void:
	var line: String = "PADBOT FAIL screen=%s %s" % [_screen_name(), text]
	_fails.append(line)
	print(line)
	if strict and not _quitting:
		_finish("strict: first failure")


func _warn(text: String) -> void:
	var line: String = "WARN screen=%s %s" % [_screen_name(), text]
	_warns.append(line)
	_log(line)


func _process(delta: float) -> void:
	_t += delta
	_scene_t += delta
	if _quitting:
		return
	_watch_focus(delta)
	_watch_tips(delta)
	if _t >= seconds_limit:
		_finish("time limit")


# First-night tips (TipOverlay) pause the game over any screen. Each one is
# closed with South, as a player would; one that South does not close within
# CLOSE_LIMIT_S is a failure.
func _watch_tips(delta: float) -> void:
	var tips: TipOverlay = TipOverlay.current()
	if tips == null or not tips.is_showing():
		_tip_key = ""
		_tip_t = 0.0
		return
	var key: String = tips.showing_key()
	if key != _tip_key:
		_tip_key = key
		_tip_t = 0.0
		_log("tip '%s' up: closing it with South" % key)
		_shot_once("tip_" + key.replace(":", "_"))
	_tip_t += delta
	if _tip_t >= 0.3 and not _taps.has(JOY_BUTTON_A) and fmod(_tip_t, 0.5) < delta:
		_tap(JOY_BUTTON_A)
	if _tip_t >= 0.3 + CLOSE_LIMIT_S and not _tip_failed.has(key):
		_tip_failed[key] = true
		_fail("tip '%s' did not close with South" % key)


func _finish(reason: String) -> void:
	if _quitting:
		return
	_quitting = true
	_release_all()
	_log("done (%s): runs_finished=%d scenes=%s fails=%d rescues=%d recovers=%d warnings=%d" % [
		reason, _runs_done, _visits, _fails.size(), _rescues.size(), _recovers, _warns.size()])
	for s: String in _summary:
		_log("summary " + s)
	for f: String in _fails:
		_log("summary " + f)
	for r: String in _rescues:
		_log("summary " + r)
	for w: String in _warns:
		_log("summary " + w)
	get_tree().quit(1 if not _fails.is_empty() else 0)


# --- Scenes ------------------------------------------------------------------------

func _on_scene_changed(id: StringName) -> void:
	_gen += 1
	_scene = id
	_scene_t = 0.0
	_stuck_t = 0.0
	_focus_bad_s = 0.0
	_release_all()
	_visits[String(id)] = int(_visits.get(String(id), 0)) + 1
	var run: RunData = RunState.data
	_log("scene %s run=%d act=%d row=%d hp=%d/%d gold=%d lvl=%d status=%s scheme=%s" % [
		id, run.run_id, run.act, run.row, run.hp, run.max_hp, run.gold, run.level, run.status, SceneRouter.input_service.scheme])
	_drive(id, _gen)


func _alive(gen: int) -> bool:
	return gen == _gen and not _quitting and is_inside_tree()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _drive(id: StringName, gen: int) -> void:
	await _wait(1.0)
	if not _alive(gen):
		return
	if int(_visits.get(String(id), 0)) <= 2:
		await _shot(String(id))
	if not _alive(gen):
		return
	match id:
		&"title":
			await _title(gen)
		&"tavern":
			await _tavern(gen)
		&"run_map":
			await _map(gen)
		&"combat_room", &"boss_room":
			await _combat(gen)
		&"event":
			await _menu_loop(gen, ["Continue", "Fight!", "Next hand"], true)
		&"merchant":
			await _merchant(gen)
		&"hearth":
			await _menu_loop(gen, ["Rest", "Continue"])
		&"treasure":
			await _menu_loop(gen, ["Open the chest", "Pick the lock", "Force it", "Take", "Continue"])
		&"run_results":
			await _results(gen)
		&"ending":
			while _alive(gen):
				await _press(JOY_BUTTON_A)
				await _wait(0.8)


# --- Gamepad events ------------------------------------------------------------------

func _button(idx: JoyButton, pressed: bool) -> void:
	var e := InputEventJoypadButton.new()
	e.device = DEVICE
	e.button_index = idx
	e.pressed = pressed
	e.pressure = 1.0 if pressed else 0.0
	Input.parse_input_event(e)


func _axis(axis: JoyAxis, value: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.device = DEVICE
	e.axis = axis
	e.axis_value = value
	Input.parse_input_event(e)


## Moves the left stick to [param v] (x right, y down).
func _set_stick(v: Vector2) -> void:
	if not is_equal_approx(v.x, _stick.x):
		_axis(JOY_AXIS_LEFT_X, v.x)
	if not is_equal_approx(v.y, _stick.y):
		_axis(JOY_AXIS_LEFT_Y, v.y)
	_stick = v


func _hold(idx: JoyButton, on: bool) -> void:
	if on and not _held.has(idx):
		_button(idx, true)
		_held[idx] = true
	elif not on and _held.has(idx):
		_button(idx, false)
		_held.erase(idx)


func _tap(idx: JoyButton, frames: int = 3) -> void:
	_button(idx, true)
	_taps[idx] = frames


## Taps [param idx] and waits for it to land.
func _press(idx: JoyButton) -> void:
	_tap(idx, 3)
	await _wait(0.12)


func _trigger(right: bool, on: bool) -> void:
	_axis(JOY_AXIS_TRIGGER_RIGHT if right else JOY_AXIS_TRIGGER_LEFT, 1.0 if on else 0.0)


func _release_all() -> void:
	for b: JoyButton in _held.keys():
		_button(b, false)
	_held.clear()
	for b: JoyButton in _taps.keys():
		_button(b, false)
	_taps.clear()
	_set_stick(Vector2.ZERO)


func _physics_process(delta: float) -> void:
	for b: JoyButton in _taps.keys():
		_taps[b] = int(_taps[b]) - 1
		if int(_taps[b]) <= 0:
			_taps.erase(b)
			if not _held.has(b):
				_button(b, false)
	if _driving_combat:
		_combat_tick(delta)


# --- Focus -----------------------------------------------------------------------

func _focus() -> Control:
	return get_viewport().gui_get_focus_owner()


## Where focus must be now: the open panel, a menu scene, or null in play.
func _menu_scope() -> Node:
	var top: ModalCloser = ModalCloser.top()
	if top != null:
		return top.get_parent()
	if MENU_SCENES.has(_scene):
		return get_tree().current_scene
	return null


func _watch_focus(delta: float) -> void:
	if SceneRouter.is_transitioning() or _scene == &"":
		_focus_bad_s = 0.0
		return
	var scope: Node = _menu_scope()
	var f: Control = _focus()
	if scope == null:
		_focus_bad_s = 0.0
		var play: bool = _scene == &"combat_room" or _scene == &"boss_room" or (_scene == &"tavern" and _tavern_walking())
		if play and f != null and f.is_visible_in_tree() and _focus_play_warned != _scene:
			_focus_play_warned = _scene
			_warn("focus held during play on '%s' (A or the d-pad would act on it)" % _label(f))
		return
	if PadRouter._first_focusable(scope) == null or _cutscene():
		_focus_bad_s = 0.0
		return
	var ok: bool = f != null and f.is_visible_in_tree() and (f == scope or scope.is_ancestor_of(f))
	if ok:
		_focus_bad_s = 0.0
		return
	_focus_bad_s += delta
	if _focus_bad_s >= FOCUS_LOST_LIMIT_S:
		_focus_bad_s = -1000.0   # one failure per lapse
		var what: String = "nothing focused" if f == null else ("focus hidden on '%s'" % _label(f) if not f.is_visible_in_tree() else "focus behind the panel on '%s'" % _label(f))
		_fail("%s for %.0f s while '%s' could take it" % [what, FOCUS_LOST_LIMIT_S, _label(PadRouter._first_focusable(scope))])


## True while a short card plays that takes no input (the map's act intro),
## when nothing being focused is expected.
func _cutscene() -> bool:
	var scene: Node = get_tree().current_scene
	if _scene == &"run_map" and scene != null:
		var intro: Variant = scene.get("_intro")
		return intro is CanvasItem and (intro as CanvasItem).is_visible_in_tree()
	return false


## Every control under [param root] that the d-pad could land on.
func _focusables(root: Node, out: Array[Control] = []) -> Array[Control]:
	if root == null:
		return out
	for c: Node in root.get_children():
		if c is Control and not (c as Control).is_visible_in_tree():
			continue
		if c is CanvasLayer and not (c as CanvasLayer).visible:
			continue
		if c is Control and PadRouter._can_focus(c as Control):
			out.append(c as Control)
		_focusables(c, out)
	return out


## The first focusable control in the current scope whose text contains one
## of [param wanted] (in order of preference), or null.
func _find(wanted: Array, scope: Node = null) -> Control:
	if scope == null:
		scope = _menu_scope()
	if scope == null:
		scope = get_tree().current_scene
	var all: Array[Control] = _focusables(scope)
	for w: Variant in wanted:
		for c: Control in all:
			if _label(c).to_lower().contains(str(w).to_lower()):
				return c
	return null


func _label(c: Control) -> String:
	if c == null or not is_instance_valid(c):
		return "<none>"
	var t: String = ""
	if c is Button:
		t = (c as Button).text
	if t.strip_edges().is_empty():
		t = String(c.accessibility_name)
	if t.strip_edges().is_empty():
		t = c.tooltip_text
	if t.strip_edges().is_empty():
		t = "%s:%s" % [c.get_class(), c.name]
	return t.replace("\n", " ").strip_edges()


func _screen_name() -> String:
	var top: ModalCloser = ModalCloser.top()
	if top == null:
		return String(_scene)
	return "%s/%s" % [_scene, BackRouter.modal_info(top).get("id", "?")]


## Moves focus to [param target] with the d-pad (or the stick when
## [param stick] is true) and presses South. Returns true when pressed by
## the pad; on failure logs it and, with [param recover], presses the
## button directly so the run goes on.
func _nav_press(target: Control, gen: int, stick: bool = false, recover: bool = true) -> bool:
	var tried: Dictionary = {}
	var want: String = _label(target)
	for step: int in 48:
		if not _alive(gen):
			return false
		if not is_instance_valid(target) or not target.is_visible_in_tree():
			return false
		var f: Control = _focus()
		if f == target:
			await _press(JOY_BUTTON_A)
			return true
		if f == null or not f.is_visible_in_tree():
			var waited: float = 0.0
			while _alive(gen) and waited < FOCUS_LOST_LIMIT_S + 0.3 and (_focus() == null or not _focus().is_visible_in_tree()):
				await _wait(0.1)
				waited += 0.1
			if _focus() == null or not _focus().is_visible_in_tree():
				_fail("nothing to move from while reaching '%s'" % want)
				break
			continue
		var moved: bool = false
		for d: Vector2i in _dirs_towards(f, target):
			var key: String = "%d:%s" % [f.get_instance_id(), d]
			if tried.has(key):
				continue
			tried[key] = true
			await _nav(d, stick)
			if _focus() != f:
				_check_order(f, _focus(), d)
				moved = true
				break
		if not moved:
			_fail("'%s' cannot be reached with the %s from '%s'" % [want, "stick" if stick else "d-pad", _label(f)])
			break
	if recover and _alive(gen) and is_instance_valid(target) and target.is_visible_in_tree() and target is BaseButton:
		_recovers += 1
		_log("RECOVER pressing '%s' directly" % want)
		target.grab_focus()
		await _press(JOY_BUTTON_A)
	return false


## Warns (once per pair) when an up or down step moved focus the other way
## on screen although something still lay further that way in the same
## column: a focus order that does not match what the player sees. A wrap
## from the end of a list is fine.
func _check_order(from: Control, to: Control, dir: Vector2i) -> void:
	if dir.y == 0 or from == null or to == null or not is_instance_valid(from) or not is_instance_valid(to):
		return
	var a: Rect2 = from.get_global_rect()
	var step: float = (to.get_global_rect().get_center().y - a.get_center().y) * float(dir.y)
	if step >= -4.0:
		return
	var scope: Node = _menu_scope()
	for c: Control in _focusables(scope if scope != null else get_tree().current_scene):
		if c == from:
			continue
		var r: Rect2 = c.get_global_rect()
		var further: bool = (r.get_center().y - a.get_center().y) * float(dir.y) > 4.0
		var same_column: bool = r.position.x < a.end.x and r.end.x > a.position.x
		if further and same_column:
			var tag: String = "order:%s>%s" % [_label(from), _label(to)]
			if not _tested.has(tag):
				_tested[tag] = true
				_warn("d-pad %s moved focus %s from '%s' to '%s' while '%s' lies %s (focus order does not match the screen)" % [
					"down" if dir.y > 0 else "up", "up" if dir.y > 0 else "down", _label(from), _label(to), _label(c), "below" if dir.y > 0 else "above"])
			return


## Directions to try from [param from] towards [param to]: the main one
## first, then the cross one, then the rest (lists wrap).
func _dirs_towards(from: Control, to: Control) -> Array[Vector2i]:
	var d: Vector2 = to.get_global_rect().get_center() - from.get_global_rect().get_center()
	var h := Vector2i(1 if d.x > 0.0 else -1, 0)
	var v := Vector2i(0, 1 if d.y > 0.0 else -1)
	var out: Array[Vector2i] = [h, v]
	if absf(d.y) >= absf(d.x):
		out = [v, h]
	out.append(-out[1])
	out.append(-out[0])
	return out


## One navigation step: a d-pad tap, or a short stick push.
func _nav(dir: Vector2i, stick: bool) -> void:
	if stick:
		_set_stick(Vector2(dir) * 0.8)
		await _wait(0.1)
		_set_stick(Vector2.ZERO)
		await _wait(0.1)
		return
	var b: JoyButton = JOY_BUTTON_DPAD_UP
	if dir == Vector2i.DOWN:
		b = JOY_BUTTON_DPAD_DOWN
	elif dir == Vector2i.LEFT:
		b = JOY_BUTTON_DPAD_LEFT
	elif dir == Vector2i.RIGHT:
		b = JOY_BUTTON_DPAD_RIGHT
	_tap(b, 3)
	await _wait(0.16)


## Presses East and checks that [param node] (a panel) is gone or hidden
## within [constant CLOSE_LIMIT_S]. Returns true when it closed.
func _east_closes(node: Node, what: String, gen: int) -> bool:
	await _press(JOY_BUTTON_B)
	var waited: float = 0.0
	while _alive(gen) and waited < CLOSE_LIMIT_S:
		if not is_instance_valid(node) or node.is_queued_for_deletion() or not node.is_inside_tree():
			return true
		if node is CanvasItem and not (node as CanvasItem).is_visible_in_tree():
			return true
		if node is CanvasLayer and not (node as CanvasLayer).visible:
			return true
		await _wait(0.1)
		waited += 0.1
	if _alive(gen):
		_fail("East (B) did not close %s" % what)
	return false


func _shot(tag: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	if img == null:
		return
	_shot_index += 1
	var path: String = shots_dir.path_join("%03d_%s.png" % [_shot_index, tag])
	var err: Error = img.save_png(path)
	_log("shot %s (%s)" % [path.get_file(), error_string(err)])


## A screenshot the first time [param tag] comes up.
func _shot_once(tag: String) -> void:
	if _shot_tags.has(tag):
		return
	_shot_tags[tag] = true
	await _shot(tag)


# --- Title, results ----------------------------------------------------------------

func _title(gen: int) -> void:
	if _runs_done >= runs_target:
		_finish("target runs finished")
		return
	if not _tested.has("connect"):
		_tested["connect"] = true
		await _shot_once("title_before_pad")
		# The pad turns up mid-game (on the web: its first press).
		while _alive(gen) and _t < 2.6:
			await _wait(0.2)
		Input.joy_connection_changed.emit(DEVICE, true)
		await _wait(0.4)
		if SceneRouter.input_service.scheme != InputService.SCHEME_GAMEPAD:
			_fail("a pad connecting did not switch prompts to the gamepad")
		await _shot_once("title_pad_connected")
	if not _alive(gen):
		return
	if start_scene != "" and not _tested.has("start_scene"):
		_tested["start_scene"] = true
		_log("title: straight to %s" % start_scene)
		SceneRouter.go(StringName(start_scene))
		return
	var b: Control = _find(["Continue the night", "New night"])
	if b == null:
		_fail("title has no New night button")
		return
	_log("title: %s" % _label(b))
	await _nav_press(b, gen)


func _results(gen: int) -> void:
	var r: Dictionary = RunState.data.last_result
	_runs_done += 1
	_summary.append("run %d: %s act %d row %d level %d kills %d killed_by '%s'" % [
		int(r.get("run_id", 0)), r.get("outcome", "?"), int(r.get("act", 0)), int(r.get("row", 0)), int(r.get("level", 0)),
		int(r.get("kills", 0)), r.get("killed_by", "")])
	_log("results: %s" % _summary.back())
	await _wait(1.5)
	await _shot_once("results")
	await _menu_loop(gen, ["Back to the tavern", "Continue"])


# --- Generic menu screens ------------------------------------------------------------

## Presses buttons by preference with the pad until the scene changes. With
## [param event_rules], the event screen's choice list and pending picks
## count as choices.
func _menu_loop(gen: int, wanted: Array, event_rules: bool = false) -> void:
	var chosen: bool = false
	while _alive(gen):
		await _wait(0.5)
		if not _alive(gen) or SceneRouter.is_transitioning():
			continue
		if await _settle_roll_panel(gen):
			continue
		var target: Control = null
		if event_rules and not chosen:
			var box: Container = get_tree().current_scene.get("_choices") as Container
			if box != null and box.is_visible_in_tree():
				target = _first_enabled_button(box)
				if target != null:
					chosen = true
					_log("%s: choose '%s'" % [_scene, _label(target)])
		if target == null:
			target = _find(wanted)
			if target != null and _label(target).contains("Next hand"):
				chosen = false
		if target == null and event_rules:
			var rb: Container = get_tree().current_scene.get("_result_box") as Container
			if rb != null and rb.is_visible_in_tree():
				target = _first_enabled_button(rb)
		if target == null and _scene_t > 12.0:
			# Anything the pad can press: the focused control first.
			var f: Control = _focus()
			target = f if f != null and f.is_visible_in_tree() and f is BaseButton else null
			if target == null:
				var all: Array[Control] = _focusables(_menu_scope())
				target = all[0] if not all.is_empty() else null
		if target != null:
			await _shot_once("%s_menu" % _scene)
			_log("%s: press '%s'" % [_scene, _label(target)])
			await _nav_press(target, gen, _scene_t > 6.0 and _scene_t < 9.0)
			continue
		if _scene_t > 45.0:
			_fail("no way out of %s with the pad after 45 s" % _scene)
			_scene_t = 0.0


func _first_enabled_button(root: Node) -> Control:
	for c: Control in _focusables(root):
		if c is BaseButton:
			return c
	return null


## Roll panels block their screen: keep or continue whenever one shows.
func _settle_roll_panel(gen: int) -> bool:
	for n: Node in get_tree().current_scene.find_children("*", "", true, false):
		if not (n is RollPanel or n is EventRollPanel):
			continue
		if not (n as CanvasItem).is_visible_in_tree() if n is CanvasItem else false:
			continue
		var b: Control = _find(["Keep result", "Accept", "Continue"], n)
		if b == null:
			# Still tumbling: a press skips it.
			await _press(JOY_BUTTON_A)
			return true
		await _shot_once("roll_panel")
		_log("roll panel: %s" % _label(b))
		await _nav_press(b, gen)
		return true
	return false


# --- Merchant ------------------------------------------------------------------------

func _merchant(gen: int) -> void:
	await _wait(0.8)
	var scene: Node = get_tree().current_scene
	var shop: MerchantStock = scene.get("_shop") as MerchantStock
	var bought: bool = false
	if shop != null:
		for slot: int in 12:
			if shop.unavailable_reason(slot).is_empty() and shop.display_name(slot) != "":
				var card: Control = _find([shop.display_name(slot)])
				if card == null:
					continue
				_log("merchant: try %s for %d (gold %d)" % [shop.display_name(slot), shop.price_of(slot), RunState.data.gold])
				await _nav_press(card, gen)
				await _wait(0.6)
				var buy: Control = _find(["Buy"])
				if buy != null and not _tested.has("merchant_confirm_back"):
					_tested["merchant_confirm_back"] = true
					await _shot_once("merchant_confirm")
					var holder: Node = buy.get_parent()
					var card_name: String = _label(card)
					await _east_closes(holder, "the merchant's buy confirmation", gen)
					await _wait(0.4)
					# The counter is rebuilt on close: the card is a new node.
					card = _find([shop.display_name(slot)])
					if card == null or _label(_focus()) != card_name:
						_fail("closing the buy confirmation left focus on '%s', not the card '%s'" % [_label(_focus()), card_name])
					if card == null:
						break
					await _nav_press(card, gen)
					await _wait(0.6)
					buy = _find(["Buy"])
				if buy != null:
					await _nav_press(buy, gen)
					bought = true
				break
	if not bought:
		_log("merchant: nothing bought")
	await _menu_loop(gen, ["Leave"])


# --- Tavern ----------------------------------------------------------------------------

func _tavern_walking() -> bool:
	var view: TavernView = get_tree().current_scene as TavernView
	return view != null and view._mode == TavernView.Mode.WALK


func _tavern(gen: int) -> void:
	var view: TavernView = get_tree().current_scene as TavernView
	if view == null:
		return
	await _wait(1.0)
	var first: bool = not _tested.has("tavern_full")
	_tested["tavern_full"] = true
	if first:
		# Every patron, every panel opened and closed with East.
		await _visit(view, gen, "mara", "service")
		await _visit(view, gen, "tobin", "service")
		await _visit(view, gen, "hal", "leave")
		await _visit(view, gen, "brenna", "service")
		await _visit(view, gen, "pip", "service")
		await _visit(view, gen, "ysolde", "service")
		await _visit(view, gen, "tale_board", "")
		await _pause_and_settings(gen)
	if not _alive(gen):
		return
	if _runs_done >= runs_target:
		_finish("target runs finished")
		return
	# Whatever still blocks the cellar door.
	for i: int in 4:
		var missing: Array[String] = view.director.missing(view.fortune)
		if missing.is_empty() or not _alive(gen):
			break
		var who: String = missing[0]
		await _visit(view, gen, "tale_board" if who == "tobin" else who, "choose")
	if not _alive(gen):
		return
	await _walk_to(view, "cellar", gen)
	await _shot_once("tavern_cellar_prompt")
	await _press(JOY_BUTTON_DPAD_UP)
	await _wait(3.5)
	if _alive(gen) and _scene == &"tavern":
		_fail("Up at the cellar door did not go down (missing %s)" % [view.director.missing(view.fortune)])


## Walks to [param id] with the stick and stops in reach.
func _walk_to(view: TavernView, id: String, gen: int) -> void:
	var goal: float = view._station_x(id)
	var t: float = 0.0
	while _alive(gen) and t < 12.0:
		var dx: float = goal - view._player.position.x
		if absf(dx) < 14.0:
			break
		_set_stick(Vector2(signf(dx) * (1.0 if absf(dx) > 40.0 else 0.6), 0.0))
		await _wait(0.05)
		t += 0.05
	_set_stick(Vector2.ZERO)
	await _wait(0.35)
	if _alive(gen) and absf(goal - view._player.position.x) >= 30.0:
		_fail("could not walk to %s with the stick" % id)


## Goes to [param who], presses Up and plays the conversation with the pad.
## [param mode]: "service" opens the patron's service, closes its panel with
## East, and for the Fortune Roll throws the die; "choose" opens the
## service and completes it (tale, background, fortune); "leave" says
## goodbye.
func _visit(view: TavernView, gen: int, who: String, mode: String) -> void:
	if not _alive(gen):
		return
	await _walk_to(view, who, gen)
	await _shot_once("tavern_prompt")
	await _press(JOY_BUTTON_DPAD_UP)
	await _wait(0.4)
	var guard_s: float = 0.0
	while _alive(gen) and guard_s < 40.0:
		var panel: TavernPanel = _open_panel(view)
		if panel != null:
			await _panel(view, panel, gen, who, mode)
			return
		if view._mode == TavernView.Mode.WALK:
			return
		if view._view.is_choosing():
			var choices: Array[Button] = view._view.choice_buttons()
			if choices.is_empty():
				await _wait(0.2)
				continue
			var pick: Button = choices[0]
			if not view._service_menu.is_empty() and mode == "leave":
				pick = choices.back()
			await _shot_once("dialogue_choices")
			_log("dialogue %s: choose '%s'" % [who, pick.text])
			await _nav_press(pick, gen, randi_safe(choices.size()))
		else:
			await _press(JOY_BUTTON_A)
			await _wait(0.25)
		guard_s += 0.4
	if _alive(gen) and view._mode != TavernView.Mode.WALK:
		_fail("conversation with %s did not end; leaving with East" % who)
		await _press(JOY_BUTTON_B)


## True every other call: alternates stick and d-pad navigation so both get
## exercised without any random number.
func randi_safe(_n: int) -> bool:
	_tested["alt"] = not bool(_tested.get("alt", false))
	return bool(_tested["alt"])


func _open_panel(view: TavernView) -> TavernPanel:
	for n: Node in view.find_children("*", "TavernPanel", true, false):
		if not n.is_queued_for_deletion():
			return n as TavernPanel
	return null


func _panel(view: TavernView, panel: TavernPanel, gen: int, who: String, mode: String) -> void:
	var kind: String = panel.get_script().get_global_name()
	await _wait(0.5)
	await _shot_once("panel_" + kind)
	_log("panel %s open (focus '%s')" % [kind, _label(_focus())])
	if panel is FortunePanel:
		await _fortune(panel as FortunePanel, view, gen)
		return
	if mode == "choose" and (panel is TalePanel or panel is BackgroundPanel):
		var pick: Control = _first_enabled_button(panel)
		if pick != null:
			_log("panel %s: choose '%s'" % [kind, _label(pick)])
			await _nav_press(pick, gen)
			await _wait(0.6)
		if is_instance_valid(panel) and not panel.is_queued_for_deletion():
			await _east_closes(panel, kind, gen)
		return
	# Open and close with East; the tale and background are chosen later.
	if await _east_closes(panel, kind, gen):
		_log("panel %s closed with East" % kind)
		await _wait(0.4)
		if view._mode != TavernView.Mode.WALK:
			_fail("tavern stayed locked after %s closed" % kind)
	elif is_instance_valid(panel):
		_recovers += 1
		panel.dismiss()


func _fortune(panel: FortunePanel, view: TavernView, gen: int) -> void:
	var throw: Control = _find(["Throw the die"], panel)
	if throw != null:
		await _nav_press(throw, gen)
		# The die tumbles with the panel locked; wait for the result buttons.
		var waited: float = 0.0
		while _alive(gen) and is_instance_valid(panel) and waited < 6.0 \
				and (panel.close_rules.busy or _find(["Let it stand", "Done"], panel) == null):
			await _wait(0.2)
			waited += 0.2
	await _wait(0.6)
	await _shot_once("panel_fortune_result")
	for i: int in 3:
		if not is_instance_valid(panel) or panel.is_queued_for_deletion():
			break
		var b: Control = _find(["Let it stand", "Done"], panel)
		if b == null:
			break
		await _nav_press(b, gen)
		await _wait(0.5)
	if is_instance_valid(panel) and not panel.is_queued_for_deletion():
		await _east_closes(panel, "FortunePanel", gen)
	_log("fortune: %s" % view.fortune.pending())


## Start opens the pause menu, Settings opens from it, the bumpers change
## tabs, a held stick repeats, East closes Settings with focus back on its
## button, and East closes the pause menu.
func _pause_and_settings(gen: int) -> void:
	var pause: PauseMenu = _pause_menu()
	if pause == null:
		_warn("no pause menu in %s" % _scene)
		return
	await _press(JOY_BUTTON_START)
	await _wait(0.4)
	if not pause.is_open:
		_fail("Start did not open the pause menu")
		return
	await _shot_once("pause_menu")
	var settings_btn: Control = _find(["Settings"])
	if settings_btn == null:
		_fail("pause menu has no Settings")
		return
	await _nav_press(settings_btn, gen, true)
	await _wait(0.5)
	var screen: SettingsScreen = _settings_screen()
	if screen == null:
		_fail("Settings did not open from the pause menu")
		return
	await _shot_once("settings_gameplay")
	for i: int in 3:
		await _press(JOY_BUTTON_RIGHT_SHOULDER)
		await _wait(0.25)
	await _shot_once("settings_controls")
	# The rebind screen: opens with A, its help line names the pad's button,
	# and B returns focus to "Rebind keys and buttons".
	var rebind_btn: Control = _find(["Rebind keys and buttons"], screen)
	if rebind_btn != null:
		await _nav_press(rebind_btn, gen)
		await _wait(0.5)
		var rebind: Node = screen.get("_sub") as Node
		if rebind == null:
			_fail("Rebind keys and buttons did not open")
		else:
			await _shot_once("rebind")
			if await _east_closes(rebind, "the rebind screen", gen):
				await _wait(0.3)
				if _focus() != rebind_btn:
					_fail("closing the rebind screen left focus on '%s'" % _label(_focus()))
	await _press(JOY_BUTTON_LEFT_SHOULDER)
	await _wait(0.25)
	# Held stick: the first step at once, then repeats after the delay. The
	# frames' own lengths are replayed through a fresh NavRepeat, so the
	# check holds on a slow software-rendered frame as well as a fast one.
	var moves: int = 0
	var last: Control = _focus()
	_set_stick(Vector2(0.0, 0.9))
	var trail: PackedStringArray = []
	var deltas: PackedFloat64Array = []
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 1000:
		await get_tree().process_frame
		deltas.append(get_process_delta_time())
		if _focus() != last:
			moves += 1
			last = _focus()
			trail.append("%dms:%s" % [Time.get_ticks_msec() - t0, _label(last)])
	_set_stick(Vector2.ZERO)
	var db: GameDb = GameData.db
	var sim := NavRepeat.new(db.balance_float("input", "menu_repeat_delay_s", 0.4), db.balance_float("input", "menu_repeat_rate_s", 0.1))
	var expected: int = 0
	for d: float in deltas:
		if sim.step(Vector2i.DOWN, d, true):
			expected += 1
	_log("settings: held stick for 1.0 s over %d frames moved focus %d times, %d expected (%s)" % [
		deltas.size(), moves, expected, ", ".join(trail)])
	if moves < 2 and deltas.size() > 10:
		_fail("holding the stick down for 1 s moved focus only %d times (no repeat)" % moves)
	elif absi(moves - expected) > 1:
		_fail("holding the stick down for 1 s moved focus %d times, the repeat rate gives %d" % [moves, expected])
	if await _east_closes(screen, "Settings", gen):
		await _wait(0.3)
		if _focus() != settings_btn:
			_fail("closing Settings left focus on '%s', not on Settings" % _label(_focus()))
	if await _east_closes(pause.get_child(0), "the pause menu", gen):
		_log("pause menu closed with East")


func _pause_menu() -> PauseMenu:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return null
	for n: Node in scene.find_children("*", "PauseMenu", true, false):
		return n as PauseMenu
	return null


func _settings_screen() -> SettingsScreen:
	for n: Node in get_tree().root.find_children("*", "SettingsScreen", true, false):
		if not n.is_queued_for_deletion():
			return n as SettingsScreen
	return null


# --- Map ---------------------------------------------------------------------------

func _map(gen: int) -> void:
	var map: Node = get_tree().current_scene
	while _alive(gen):
		await _wait(0.6)
		if not _alive(gen) or SceneRouter.is_transitioning():
			continue
		var panel: LevelUpPanel = map.get("_panel") as LevelUpPanel
		if panel != null and panel.is_open():
			var choice: Dictionary = RunState.flow.pending_choice()
			await _shot_once("levelup_" + str(choice.get("kind", "")))
			var f: Control = _focus()
			var card: Control = f if f != null and panel.is_ancestor_of(f) else _first_enabled_button(panel)
			if card == null:
				continue
			_log("map: %s choice -> '%s'" % [choice.get("kind", "?"), _label(card)])
			# Move right then back to exercise the cards' focus chain.
			if not _tested.has("levelup_nav"):
				_tested["levelup_nav"] = true
				await _nav(Vector2i.RIGHT, false)
				if _focus() == f:
					_warn("d-pad right did not move between level-up cards")
				await _nav(Vector2i.LEFT, false)
			await _nav_press(_focus() if _focus() != null and panel.is_ancestor_of(_focus()) else card, gen)
			continue
		var view: MapView = map.get("_view") as MapView
		if view == null or view.input_locked:
			if _scene_t > 30.0:
				_fail("map input stays locked")
				_scene_t = 0.0
			continue
		var nodes: Array[MapNode] = RunState.flow.reachable_nodes()
		if nodes.is_empty():
			if _scene_t > 10.0 and not _tested.has("map_empty"):
				_tested["map_empty"] = true
				_warn("the map offers no chamber (a --padbot-start demo run has no map)")
			continue
		if _focus() != view:
			_warn("map: focus is on '%s', not the map" % _label(_focus()))
		var want: MapNode = _pick_node(nodes)
		for i: int in nodes.size() + 1:
			var sel: MapNode = view.selected_node()
			if sel != null and sel.id() == want.id():
				break
			await _nav(Vector2i.RIGHT, i % 2 == 1)
		await _shot_once("map")
		var sel2: MapNode = view.selected_node()
		_log("map: choose %s %s (wanted %s)" % [sel2.id() if sel2 != null else "?", sel2.type if sel2 != null else "?", want.type])
		if want.type == MapNode.BOSS and RunState.data.act == 1:
			_act1_boss_reached = true
		await _press(JOY_BUTTON_A)
		var waited: float = 0.0
		while _alive(gen) and waited < 8.0:
			await _wait(0.25)
			waited += 0.25
		if _alive(gen):
			_fail("South on the map did not start the chosen chamber")
			_recovers += 1
			view.node_chosen.emit(want.id())
		return


## Prefers a Hearth when hurt, then treasure, events and the merchant, then fights.
func _pick_node(nodes: Array[MapNode]) -> MapNode:
	var run: RunData = RunState.data
	var hurt: bool = run.hp < run.max_hp / 2
	var order: Array[StringName] = [MapNode.TREASURE, MapNode.EVENT, MapNode.MERCHANT, MapNode.FIGHT, MapNode.HEARTH, MapNode.ELITE]
	if hurt:
		order = [MapNode.HEARTH, MapNode.MERCHANT, MapNode.TREASURE, MapNode.EVENT, MapNode.FIGHT, MapNode.ELITE]
	for t: StringName in order:
		for n: MapNode in nodes:
			if n.type == t:
				return n
	return nodes[0]


# --- Combat -------------------------------------------------------------------------

func _combat(gen: int) -> void:
	var room: Node = get_tree().current_scene
	var kind: String = str(RunState.data.node_state.get("kind", ""))
	_log("combat: %s room=%s" % [kind, room.get("room_id")])
	_driving_combat = true
	var shot_mid: bool = false
	while _alive(gen):
		await _wait(0.5)
		if not _alive(gen):
			break
		if not shot_mid and _scene_t > 6.0:
			shot_mid = true
			await _shot("%s_fight" % kind)
		if not _tested.has("pause_combat") and _scene_t > 4.0:
			_tested["pause_combat"] = true
			await _pause_in_play(gen)
		elif not _tested.has("disconnect") and _tested.has("pause_combat") and _scene_t > 5.0:
			_tested["disconnect"] = true
			await _disconnect_in_play(gen)
		if _scene_t > 240.0:
			_fail("combat lasted over 240 s")
			break
	_driving_combat = false


func _pause_in_play(gen: int) -> void:
	var pause: PauseMenu = _pause_menu()
	if pause == null:
		_fail("no pause menu in play")
		return
	_driving_combat = false
	_release_all()
	await _press(JOY_BUTTON_START)
	await _wait(0.35)
	if not pause.is_open:
		_fail("Start did not open the pause menu in play")
	else:
		await _shot_once("pause_in_play")
		if _focus() == null or not _focus().is_visible_in_tree():
			_fail("pause menu opened with nothing focused")
		await _east_closes(pause.get_child(0), "the pause menu in play", gen)
	_driving_combat = _alive(gen)


func _disconnect_in_play(gen: int) -> void:
	var pause: PauseMenu = _pause_menu()
	_driving_combat = false
	_release_all()
	var was_paused: bool = get_tree().paused
	var menus: int = get_tree().current_scene.find_children("*", "PauseMenu", true, false).size()
	Input.joy_connection_changed.emit(DEVICE, false)
	await _wait(0.3)
	if pause != null and not pause.is_open:
		_fail("disconnecting the pad in play did not pause (tree paused before: %s, pause menus: %d, auto_open: %s)" % [
			was_paused, menus, pause.auto_open])
	await _shot_once("pad_disconnected")
	Input.joy_connection_changed.emit(DEVICE, true)
	await _wait(0.4)
	await _shot_once("pad_reconnected")
	if pause != null and pause.is_open:
		await _east_closes(pause.get_child(0), "the pause menu after a reconnect", gen)
	_driving_combat = _alive(gen)


func _combat_tick(delta: float) -> void:
	if _quitting or not (_scene == &"combat_room" or _scene == &"boss_room") or SceneRouter.is_transitioning():
		return
	var room: Node = get_tree().current_scene
	if room == null or get_tree().paused:
		return
	var player: Node2D = room.get("_player") as Node2D
	if player == null or not is_instance_valid(player):
		return
	_roll_cd = maxf(0.0, _roll_cd - delta)
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_item_cd = maxf(0.0, _item_cd - delta)
	_jump_t = maxf(0.0, _jump_t - delta)
	var health: Health = player.get(&"health") as Health
	if health == null or health.hp <= 0:
		_release_all()
		return
	if guard_until_boss and _runs_done == 0 and not _act1_boss_reached and health.hp < health.max_hp / 3:
		health.heal(health.max_hp)
	if health.hp < health.max_hp * 0.35 and _item_cd <= 0.0:
		_item_cd = 3.0
		_tap(JOY_BUTTON_LEFT_SHOULDER)
	var target: Node2D = _nearest_enemy(room, player)
	var goal: Vector2
	var fighting: bool = target != null
	if fighting:
		goal = target.global_position
	else:
		var built: Dictionary = room.get("_built")
		var exit: RoomDoor = built.get("exit") as RoomDoor if built != null else null
		if exit == null:
			_set_stick(Vector2.ZERO)
			return
		goal = exit.centre() + Vector2(0, 16)
	var dx: float = goal.x - player.global_position.x
	var dy: float = goal.y - player.global_position.y
	var reach: float = 34.0 if fighting else 4.0
	if fighting and _roll_cd <= 0.0 and absf(dx) < 90.0 and _is_telling(target):
		_set_stick(Vector2(-signf(dx), 0.0))
		_tap(JOY_BUTTON_B)
		_roll_cd = 1.1
		return
	var sx: float = 1.0 if dx > reach else (-1.0 if dx < -reach else 0.0)
	var sy: float = 0.0
	if fighting and absf(dx) <= reach + 14.0 and absf(dy) < 48.0 and _attack_cd <= 0.0:
		_tap(JOY_BUTTON_Y if (Engine.get_physics_frames() % 7) == 0 else JOY_BUTTON_X)
		_attack_cd = 0.18
	# Mara's teaching room: practise the jump and the roll too, so the door opens.
	if fighting and room.get("teaching") != null and _roll_cd <= 0.0:
		_tap(JOY_BUTTON_B if _teach_flip else JOY_BUTTON_A)
		_teach_flip = not _teach_flip
		_roll_cd = 1.2
	var moved: float = absf(player.global_position.x - _last_x)
	_last_x = player.global_position.x
	_stuck_t = _stuck_t + delta if moved < 0.2 and absf(dx) > reach + 2.0 else 0.0
	var body := player as CharacterBody2D
	var wall: bool = body != null and body.is_on_wall()
	var floor_contact: bool = body == null or body.is_on_floor()
	if _jump_t <= 0.0 and floor_contact and ((dy < -40.0 and absf(dx) < 140.0) or wall or _stuck_t > 0.4):
		_tap(JOY_BUTTON_A, 16)
		_jump_t = 0.5
		_air_jump_ready = dy < -90.0 or wall
		_stuck_t = 0.0
	elif _air_jump_ready and body != null and not floor_contact and body.velocity.y >= -20.0:
		_tap(JOY_BUTTON_A, 14)
		_air_jump_ready = false
	if dy > 40.0 and absf(dx) < 60.0 and _jump_t <= 0.0 and floor_contact:
		sy = 1.0
		_tap(JOY_BUTTON_A, 4)
		_jump_t = 0.6
	_set_stick(Vector2(sx, sy))


func _nearest_enemy(room: Node, player: Node2D) -> Node2D:
	var best: Node2D = null
	var best_d: float = INF
	var alive: Variant = room.get("_alive")
	if not (alive is Array):
		return null
	for e: Variant in alive:
		var body := e as Node2D
		if body == null or not is_instance_valid(body):
			continue
		if body.has_method(&"is_dead") and bool(body.call(&"is_dead")):
			continue
		var d: float = body.global_position.distance_to(player.global_position)
		if d < best_d:
			best_d = d
			best = body
	return best


func _is_telling(body: Node2D) -> bool:
	var brain: Variant = body.get(&"brain")
	if brain == null:
		return false
	return int((brain as Object).get(&"state")) == EnemyBrain.State.WINDUP
