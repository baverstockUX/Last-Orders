class_name PadRouter
extends Node
## The gamepad's helper on the persistent SceneRouter shell
## (input-and-controls.md rules 5 and 8, Edge Cases; owner request
## 2026-12-06: "make this work well with a controller"). It does five jobs:
##
## 1. Menu navigation from a held direction: the d-pad repeats after
##    [code]balance.input.menu_repeat_delay_s[/code] every
##    [code]menu_repeat_rate_s[/code]; the left stick navigates through a
##    radial dead zone ([code]balance.ui.gamepad.menu_dead_zone[/code]) and
##    one direction at a time ([NavRepeat]). While a control has focus, raw
##    left-stick events are taken here so the GUI never moves focus once per
##    stick wobble; polled stick state ([code]Input.get_axis[/code]) is
##    untouched.
## 2. Focus that never lands on nothing (gamepad only): when a modal is open
##    and focus is empty, hidden or behind the modal, or when the focused
##    button vanished from a list that is still on screen, focus goes back to
##    the last control focused there (the opener, when a panel closed) or the
##    first control that can take it. Each rescue is reported through
##    [signal focus_rescued] (the pad bot logs them so screens get fixed at
##    the source).
## 3. A pad connecting mid-game switches prompts to it and shows "Controller
##    connected"; a disconnect shows "Controller disconnected" (the scene's
##    [PauseMenu] pauses play) and, with no pad left, prompts fall back to
##    the last other device. Keyboard and touch keep working throughout.
## 4. Rumble: a short low rumble when the player is hurt and a light one on
##    a critical hit, when "Controller rumble" is on (default on). Desktop
##    uses [code]Input.start_joy_vibration[/code]; the browser build also
##    asks the Gamepad API's [code]vibrationActuator[/code], because Godot's
##    web platform has no joypad vibration of its own.
## 5. Nothing else: it never presses accept or cancel for anyone.
##
## Installed once by [BackRouter] (itself installed by [UiShell]).

## Focus was put back on [param target] because of [param reason]
## ("empty", "hidden", "behind_modal", "list_rebuilt").
signal focus_rescued(reason: String, target: Control)

## Name of the node on the SceneRouter shell.
const NODE_NAME: StringName = &"UiPadRouter"
## Settings key of the rumble toggle.
const RUMBLE_KEY: String = "controller_rumble"
## Settings key of the "Button prompts" choice.
const PROMPTS_KEY: String = "pad_prompts"
## Said when the browser hands over a pad without the standard layout and
## Godot has no layout of its own for it (Firefox with some Bluetooth pads):
## its buttons arrive in raw order, so some do the wrong thing.
const UNKNOWN_LAYOUT_TOAST: String = "This browser doesn't know your controller's layout, so some buttons may be wrong. Chrome, Edge or Safari read it properly."
## Most focus changes remembered for rescues.
const HISTORY_MAX: int = 16

## Radial dead zone for menu navigation with the left stick.
var dead_zone: float = 0.25
## Seconds focus may be missing before it is rescued (screens that focus
## their first button a frame or a tween later get to do it themselves).
var focus_grace_s: float = 0.25
## Pads reported this soon after start are already plugged in: no toast.
var connect_quiet_s: float = 2.0
## Rumble on a hit taken: weak motor, strong motor, seconds.
var rumble_hurt: Vector3 = Vector3(0.25, 0.7, 0.2)
## Rumble on a critical hit dealt.
var rumble_crit: Vector3 = Vector3(0.45, 0.0, 0.08)
## When false the focus guard never rescues focus (the pad bot turns it off
## to see the raw behaviour of each screen).
var guard_enabled: bool = true

var _stick := NavRepeat.new()
var _dpad := NavRepeat.new()
var _stick_device: int = 0
var _dpad_device: int = 0
var _bad_s: float = 0.0
var _history: Array[Dictionary] = []   # newest last: {"c": WeakRef, "chain": Array[WeakRef]}
var _start_ms: int = 0
var _player_hp: Dictionary = {}   # instance id -> last hp seen
var _web: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_start_ms = Time.get_ticks_msec()
	_web = OS.has_feature("web")
	_read_tuning()
	Input.joy_connection_changed.connect(_on_joy_connection)
	get_viewport().gui_focus_changed.connect(_on_focus_changed)
	get_tree().node_added.connect(_on_node_added)
	Bus.roll_presented.connect(_on_roll_presented)
	Bus.settings_changed.connect(_on_settings_changed)
	Bus.input_scheme_changed.connect(func(s: StringName) -> void:
		if s == InputService.SCHEME_GAMEPAD:
			_bad_s = focus_grace_s)
	var svc: InputService = _svc()
	if svc != null and Profile != null and Profile.data != null:
		svc.set_prompt_style(Profile.data.get_setting(PROMPTS_KEY, "auto"))


## True when a pad that just connected needs [constant UNKNOWN_LAYOUT_TOAST]:
## only in the browser ([param web]), and only when the engine has no
## layout for it ([param known] is [code]Input.is_joy_known[/code]). Desktop
## pads always come through SDL's own mapping.
static func warn_unknown_layout(web: bool, known: bool) -> bool:
	return web and not known


## True when "Controller rumble" is on in [param settings] (default on).
static func rumble_enabled(settings: Dictionary) -> bool:
	return bool(settings.get(RUMBLE_KEY, true))


## Rumbles the pad in use ([param weak] and [param strong] motors 0 to 1 for
## [param seconds]) when the player is on a pad and rumble is on.
func rumble(weak: float, strong: float, seconds: float) -> void:
	var svc: InputService = _svc()
	if svc == null or svc.scheme != InputService.SCHEME_GAMEPAD or svc.pad_device < 0:
		return
	if not rumble_enabled(Profile.data.effective_settings() if Profile != null and Profile.data != null else {}):
		return
	Input.start_joy_vibration(svc.pad_device, clampf(weak, 0.0, 1.0), clampf(strong, 0.0, 1.0), seconds)
	if _web:
		JavaScriptBridge.eval(web_rumble_js(svc.pad_device, weak, strong, seconds), true)


## The browser call that rumbles pad [param index] (Gamepad API
## "dual-rumble"; Chromium and Safari support it, others ignore it).
static func web_rumble_js(index: int, weak: float, strong: float, seconds: float) -> String:
	return ("(function(){try{var p=navigator.getGamepads&&navigator.getGamepads()[%d];" % index
		+ "var a=p&&p.vibrationActuator;if(a&&a.playEffect){a.playEffect('dual-rumble',"
		+ "{startDelay:0,duration:%d,weakMagnitude:%.2f,strongMagnitude:%.2f})['catch'](function(){});}}catch(e){}})();" % [
			roundi(seconds * 1000.0), clampf(weak, 0.0, 1.0), clampf(strong, 0.0, 1.0)])


# ---------------------------------------------------------------- navigation

func _input(event: InputEvent) -> void:
	if event is InputEventJoypadMotion:
		var m: InputEventJoypadMotion = event
		if m.axis == JOY_AXIS_LEFT_X or m.axis == JOY_AXIS_LEFT_Y:
			_stick_device = m.device
			if _menu_has_focus():
				get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton:
		var b: InputEventJoypadButton = event
		if b.button_index >= JOY_BUTTON_DPAD_UP and b.button_index <= JOY_BUTTON_DPAD_RIGHT:
			_dpad_device = b.device
		if b.pressed and _bad_s < focus_grace_s and _menu_lost_focus():
			# A pad press with nothing focused: rescue now, not after the grace.
			_bad_s = focus_grace_s


func _process(delta: float) -> void:
	var focus_ok: bool = _menu_has_focus()
	var v := Vector2(Input.get_joy_axis(_stick_device, JOY_AXIS_LEFT_X), Input.get_joy_axis(_stick_device, JOY_AXIS_LEFT_Y))
	var stick_dir: Vector2i = NavRepeat.stick_direction(v, dead_zone, _stick.direction()) if focus_ok else Vector2i.ZERO
	if _stick.step(stick_dir, delta, true):
		_push_nav(stick_dir)
	var d := Vector2i(
		int(Input.is_joy_button_pressed(_dpad_device, JOY_BUTTON_DPAD_RIGHT)) - int(Input.is_joy_button_pressed(_dpad_device, JOY_BUTTON_DPAD_LEFT)),
		int(Input.is_joy_button_pressed(_dpad_device, JOY_BUTTON_DPAD_DOWN)) - int(Input.is_joy_button_pressed(_dpad_device, JOY_BUTTON_DPAD_UP)))
	if d.x != 0 and d.y != 0:
		d = Vector2i.ZERO
	if not focus_ok:
		d = Vector2i.ZERO
	if _dpad.step(d, delta, false):
		_push_nav(d)
	_guard_focus(delta)
	var svc: InputService = _svc()
	if svc != null:
		svc.tick_resync(get_tree().paused)


## One menu step in [param dir], as the GUI and every screen's own handlers
## see a key press. Pushed into the viewport only, so the polled action
## state (the map's scroll, the player's movement) is left alone.
func _push_nav(dir: Vector2i) -> void:
	var action: StringName = NavRepeat.action_for(dir)
	if action == &"" or not InputMap.has_action(action):
		return
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	ev.strength = 1.0
	get_viewport().push_input(ev)


func _menu_has_focus() -> bool:
	var f: Control = get_viewport().gui_get_focus_owner()
	return f != null and f.is_visible_in_tree()


# ---------------------------------------------------------------- focus guard

func _on_focus_changed(c: Control) -> void:
	if c == null:
		return
	for i: int in range(_history.size() - 1, -1, -1):
		if (_history[i]["c"] as WeakRef).get_ref() == c:
			_history.remove_at(i)
	var chain: Array[WeakRef] = []
	var n: Node = c.get_parent()
	while n != null and n is Control:
		chain.append(weakref(n))
		n = n.get_parent()
	_history.append({"c": weakref(c), "chain": chain})
	while _history.size() > HISTORY_MAX:
		_history.remove_at(0)


func _guard_focus(delta: float) -> void:
	var svc: InputService = _svc()
	if not guard_enabled or svc == null or svc.scheme != InputService.SCHEME_GAMEPAD \
			or SceneRouter.is_transitioning():
		_bad_s = 0.0
		return
	var reason: String = _focus_problem()
	if reason.is_empty():
		_bad_s = 0.0
		return
	_bad_s += delta
	if _bad_s < focus_grace_s:
		return
	var target: Control = rescue_target()
	if target == null:
		return
	_bad_s = 0.0
	target.grab_focus()
	focus_rescued.emit(reason, target)


## What is wrong with focus now ("" when nothing is): "empty" or "hidden"
## with a modal open, "behind_modal" when the focused control sits under the
## top modal, "list_rebuilt" when the focused button vanished from a list
## still on screen.
func _focus_problem() -> String:
	var owner: Control = get_viewport().gui_get_focus_owner()
	var scope: Node = _modal_scope()
	if scope != null:
		if owner == null:
			return "empty" if _first_focusable(scope) != null else ""
		if not owner.is_visible_in_tree():
			return "hidden" if _first_focusable(scope) != null else ""
		if owner != scope and not scope.is_ancestor_of(owner):
			return "behind_modal" if _first_focusable(scope) != null else ""
		return ""
	if owner != null and owner.is_visible_in_tree():
		return ""
	return "list_rebuilt" if _lost_list_target() != null else ""


func _menu_lost_focus() -> bool:
	return not _focus_problem().is_empty()


## Where a rescue puts focus now, or null: the newest remembered control
## inside the top modal (or anywhere, with no modal), else the first control
## that takes focus in the modal, else the first one in what remains of the
## list the last focused button was in.
func rescue_target() -> Control:
	var scope: Node = _modal_scope()
	for i: int in range(_history.size() - 1, -1, -1):
		var c: Control = (_history[i]["c"] as WeakRef).get_ref() as Control
		if c == null or not _can_focus(c):
			continue
		if scope != null and c != scope and not scope.is_ancestor_of(c):
			continue
		if scope == null and not _in_current_scene(c):
			continue
		return c
	if scope != null:
		var top: ModalCloser = ModalCloser.top()
		var first: Control = _first_focusable(top.frame) if top != null and top.frame != null else null
		return first if first != null else _first_focusable(scope)
	return _lost_list_target()


## With no modal open: a control to focus in the list the newest lost focus
## was in, when that list is still on screen. Climbs no higher than the
## nearest CanvasLayer, so a panel that closed never sends focus into the
## room behind it.
func _lost_list_target() -> Control:
	if _history.is_empty():
		return null
	var last: Dictionary = _history.back()
	var c: Control = (last["c"] as WeakRef).get_ref() as Control
	if c != null and c.is_visible_in_tree():
		return null
	for w: WeakRef in last["chain"]:
		var holder: Control = w.get_ref() as Control
		if holder == null or not holder.is_inside_tree() or not holder.is_visible_in_tree():
			continue
		if holder == get_tree().current_scene:
			return null
		return _first_focusable(holder)
	return null


func _modal_scope() -> Node:
	var top: ModalCloser = ModalCloser.top()
	return top.get_parent() if top != null else null


func _in_current_scene(c: Control) -> bool:
	var scene: Node = get_tree().current_scene
	return scene != null and scene.is_ancestor_of(c)


## The first control under [param root] (depth first, in tree order) that
## can take keyboard and gamepad focus.
static func _first_focusable(root: Node) -> Control:
	if root == null:
		return null
	for child: Node in root.get_children():
		if child is Control:
			var c: Control = child
			if not c.is_visible_in_tree():
				continue
			if _can_focus(c):
				return c
		var deeper: Control = _first_focusable(child)
		if deeper != null:
			return deeper
	return null


static func _can_focus(c: Control) -> bool:
	if not is_instance_valid(c) or not c.is_inside_tree() or not c.is_visible_in_tree():
		return false
	if c.get_focus_mode_with_override() != Control.FOCUS_ALL:
		return false
	if c is BaseButton and (c as BaseButton).disabled:
		return false
	return not (c is ModalCloseButton)


# ---------------------------------------------------------------- connection

func _on_joy_connection(device: int, connected: bool) -> void:
	var svc: InputService = _svc()
	if svc == null:
		return
	if connected:
		if warn_unknown_layout(_web, Input.is_joy_known(device)):
			# Godot has no layout for this pad, so its buttons arrive in the
			# browser's raw order and several land on the wrong action.
			Bus.toast_requested.emit(tr(UNKNOWN_LAYOUT_TOAST))
		if Time.get_ticks_msec() - _start_ms < int(connect_quiet_s * 1000.0):
			return
		svc.pad_device = device
		svc.pad_family = InputService.family_of(device)
		svc.set_scheme(InputService.SCHEME_GAMEPAD)
		Bus.toast_requested.emit(tr("Controller connected"))
		return
	Bus.toast_requested.emit(tr("Controller disconnected"))
	if svc.scheme == InputService.SCHEME_GAMEPAD and Input.get_connected_joypads().is_empty():
		svc.set_scheme(svc.last_other_scheme)


# ---------------------------------------------------------------- rumble

func _on_node_added(n: Node) -> void:
	if not n.is_in_group(&"player") or not n.has_signal(&"hp_changed"):
		return
	var id: int = n.get_instance_id()
	var health: Variant = n.get(&"health")
	_player_hp[id] = int(health.get(&"hp")) if health is Object and health != null else -1
	var cb: Callable = _on_player_hp.bind(id)
	if not n.is_connected(&"hp_changed", cb):
		n.connect(&"hp_changed", cb)
	n.tree_exited.connect(func() -> void: _player_hp.erase(id), CONNECT_ONE_SHOT)


func _on_player_hp(hp: int, _max_hp: int, id: int) -> void:
	var last: int = int(_player_hp.get(id, -1))
	_player_hp[id] = hp
	if last >= 0 and hp < last:
		rumble(rumble_hurt.x, rumble_hurt.y, rumble_hurt.z)


func _on_roll_presented(result: RefCounted) -> void:
	if result == null or not (result.get(&"kind") == &"attack") or not bool(result.get(&"is_crit")):
		return
	rumble(rumble_crit.x, rumble_crit.y, rumble_crit.z)


# ---------------------------------------------------------------- settings

func _on_settings_changed(key: StringName) -> void:
	if key == StringName(PROMPTS_KEY):
		var svc: InputService = _svc()
		if svc != null:
			svc.set_prompt_style(Profile.data.get_setting(PROMPTS_KEY, "auto"))
	elif key == StringName(RUMBLE_KEY) and rumble_enabled(Profile.data.effective_settings()):
		# A short buzz says it is on.
		rumble(rumble_crit.x, rumble_crit.y, rumble_crit.z)


func _read_tuning() -> void:
	if GameData == null or GameData.db == null:
		return
	var db: GameDb = GameData.db
	var delay: float = db.balance_float("input", "menu_repeat_delay_s", 0.4)
	var rate: float = db.balance_float("input", "menu_repeat_rate_s", 0.1)
	_stick = NavRepeat.new(delay, rate)
	_dpad = NavRepeat.new(delay, rate)
	var cfg: Dictionary = {}
	if db.balance_sections().has("ui"):
		var v: Variant = db.balance("ui").get("gamepad", {})
		cfg = v if v is Dictionary else {}
	dead_zone = float(cfg.get("menu_dead_zone", dead_zone))
	focus_grace_s = float(cfg.get("focus_grace_s", focus_grace_s))
	connect_quiet_s = float(cfg.get("connect_quiet_s", connect_quiet_s))
	rumble_hurt = _vec3(cfg.get("rumble_hurt", {}), rumble_hurt)
	rumble_crit = _vec3(cfg.get("rumble_crit", {}), rumble_crit)


static func _vec3(v: Variant, fallback: Vector3) -> Vector3:
	if not (v is Dictionary):
		return fallback
	var d: Dictionary = v
	return Vector3(float(d.get("weak", fallback.x)), float(d.get("strong", fallback.y)), float(d.get("seconds", fallback.z)))


func _svc() -> InputService:
	return SceneRouter.input_service if SceneRouter != null else null
