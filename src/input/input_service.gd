class_name InputService
extends RefCounted
## Builds the InputMap in code from data/controls.json and the player's
## overrides, and tracks the active device class (input-and-controls.md,
## ADR-0006).
##
## The project InputMap holds only the built-in ui_* actions. Gameplay actions
## ([code]move_left[/code], [code]jump[/code], [code]attack[/code], ...) are
## created here; menu actions in controls.json "menu" are appended to the
## built-in ui_* actions (or created, for ui_tab_prev and ui_tab_next).
## Keys are bound by physical key code so AZERTY and QWERTZ keep positions.
## Gamepad buttons are bound by position name ("south", "east", ...).
##
## The live instance is [code]SceneRouter.input_service[/code]; the router
## feeds it every event, and its [signal scheme_changed] is re-emitted as
## [code]Bus.input_scheme_changed[/code].
##
## Usage:
## [codeblock]
## var svc := InputService.new()
## svc.apply_controls(GameData.db.controls())
## svc.apply_overrides(Profile.data.get_setting("bindings", {}))
## if Input.is_action_just_pressed(&"jump"): ...
## [/codeblock]

## The active device class changed.
signal scheme_changed(scheme: StringName)

## Device classes.
const SCHEME_KEYBOARD_MOUSE: StringName = &"keyboard_mouse"
const SCHEME_GAMEPAD: StringName = &"gamepad"
const SCHEME_TOUCH: StringName = &"touch"

## Gamepad button position names to SDL button indices.
const PAD_BUTTONS: Dictionary = {
	"south": JOY_BUTTON_A, "east": JOY_BUTTON_B, "west": JOY_BUTTON_X, "north": JOY_BUTTON_Y,
	"back": JOY_BUTTON_BACK, "guide": JOY_BUTTON_GUIDE, "start": JOY_BUTTON_START,
	"left_stick": JOY_BUTTON_LEFT_STICK, "right_stick": JOY_BUTTON_RIGHT_STICK,
	"left_shoulder": JOY_BUTTON_LEFT_SHOULDER, "right_shoulder": JOY_BUTTON_RIGHT_SHOULDER,
	"dpad_up": JOY_BUTTON_DPAD_UP, "dpad_down": JOY_BUTTON_DPAD_DOWN,
	"dpad_left": JOY_BUTTON_DPAD_LEFT, "dpad_right": JOY_BUTTON_DPAD_RIGHT,
}
## Gamepad axis names to axis indices.
const PAD_AXES: Dictionary = {
	"left_x": JOY_AXIS_LEFT_X, "left_y": JOY_AXIS_LEFT_Y,
	"right_x": JOY_AXIS_RIGHT_X, "right_y": JOY_AXIS_RIGHT_Y,
	"trigger_left": JOY_AXIS_TRIGGER_LEFT, "trigger_right": JOY_AXIS_TRIGGER_RIGHT,
}

## The active device class.
var scheme: StringName = SCHEME_KEYBOARD_MOUSE
## Stick or trigger travel that counts as a significant gamepad input
## (balance.input.switch_axis_threshold).
var switch_axis_threshold: float = 0.5
## Mouse motion in one event that switches to keyboard and mouse.
var mouse_switch_px: float = 4.0
## Mouse motion switches the scheme only while a menu is open (GDD rule 8).
## Gameplay scenes set this false on entry and true when a menu opens.
var mouse_motion_switches: bool = true
## Deadzone for actions that do not set one (balance.input.stick_deadzone).
var default_deadzone: float = 0.4
## The pad that sent the last significant input (-1 before any).
var pad_device: int = -1
## Glyph family of [member pad_device] ([PadGlyphs]: xbox, playstation,
## nintendo), read from its name when it first speaks.
var pad_family: StringName = PadGlyphs.XBOX
## The "Button prompts" setting: &"auto" follows [member pad_family],
## anything else forces that family.
var prompt_style: StringName = &"auto"
## The last scheme that was not the gamepad (where to fall back when the
## last pad disconnects).
var last_other_scheme: StringName = SCHEME_KEYBOARD_MOUSE

## Actions pressed again from held devices after [method release_all]:
## movement only. Buttons are never re-pressed, so the press that closed a
## menu does not also jump or attack.
const RESYNC_ACTIONS: Array[StringName] = [&"move_left", &"move_right", &"move_down"]

var _resync_pending: bool = false
var _resynced: Dictionary = {}   # StringName action -> true while pressed by tick_resync
var _defaults: Dictionary = {}  # action id -> binding dictionary from controls.json
var _gameplay: PackedStringArray = PackedStringArray()


func _init() -> void:
	# Debug builds only: `-- --padbot` starts the gamepad-only QA bot
	# (src/debug/pad_bot.gd). The live InputService is built while the
	# SceneRouter autoload is created, before boot loads the save, which is
	# the moment the bot must point the save folder somewhere private. Loaded
	# by path so release exports never compile it.
	if OS.is_debug_build() and OS.get_cmdline_user_args().has("--padbot") and Engine.get_main_loop() is SceneTree:
		var bot_script: Script = load("res://src/debug/pad_bot.gd") as Script
		if bot_script != null and bot_script.has_method(&"launch"):
			bot_script.call(&"launch")
	# Debug builds only: `-- --input-probe` logs every pad event and the
	# actions it matches (src/debug/input_probe.gd).
	if OS.is_debug_build() and OS.get_cmdline_user_args().has("--input-probe") and Engine.get_main_loop() is SceneTree:
		var probe_script: Script = load("res://src/debug/input_probe.gd") as Script
		if probe_script != null and probe_script.has_method(&"launch"):
			probe_script.call(&"launch")


## Builds every action in [param controls] ("actions" and "menu" lists).
## Debug-only actions are added only when [param include_debug] is true.
## Returns the number of gameplay actions created.
## [codeblock]
## svc.apply_controls(db.controls())
## [/codeblock]
func apply_controls(controls: Dictionary, include_debug: bool = OS.is_debug_build()) -> int:
	_defaults.clear()
	_gameplay.clear()
	for b: Dictionary in controls.get("actions", []):
		if b.get("debug_only", false) and not include_debug:
			continue
		var id := StringName(b.get("id", ""))
		if id == &"":
			continue
		if InputMap.has_action(id):
			InputMap.erase_action(id)
		InputMap.add_action(id, float(b.get("deadzone", default_deadzone)))
		for ev: InputEvent in events_for_binding(b):
			InputMap.action_add_event(id, ev)
		_defaults[String(id)] = b
		_gameplay.append(String(id))
	for b: Dictionary in controls.get("menu", []):
		var id := StringName(b.get("id", ""))
		if id == &"":
			continue
		if not InputMap.has_action(id):
			InputMap.add_action(id, float(b.get("deadzone", default_deadzone)))
		for ev: InputEvent in events_for_binding(b):
			if not InputMap.action_has_event(id, ev):
				InputMap.action_add_event(id, ev)
	return _gameplay.size()


## Applies saved rebinds: [code]{"keyboard": {action: [key names]},
## "gamepad": {action: [button names or "left_y+" / "left_y-"]}}[/code].
## A device class listed for an action replaces that class's default events.
## Unknown actions and names are skipped with a warning.
func apply_overrides(bindings: Variant) -> void:
	if not (bindings is Dictionary):
		return
	var kb: Dictionary = bindings.get("keyboard", {}) if bindings.get("keyboard") is Dictionary else {}
	for action: String in kb:
		if not _gameplay.has(action) or not (kb[action] is Array):
			push_warning("InputService: override for unknown action '%s'" % action)
			continue
		_remove_events(action, SCHEME_KEYBOARD_MOUSE)
		for key_name: Variant in kb[action]:
			var ev: InputEventKey = key_event(str(key_name))
			if ev != null:
				InputMap.action_add_event(action, ev)
	var pad: Dictionary = bindings.get("gamepad", {}) if bindings.get("gamepad") is Dictionary else {}
	for action: String in pad:
		if not _gameplay.has(action) or not (pad[action] is Array):
			push_warning("InputService: override for unknown action '%s'" % action)
			continue
		_remove_events(action, SCHEME_GAMEPAD)
		for token: Variant in pad[action]:
			var ev: InputEvent = pad_event_from_token(str(token))
			if ev != null:
				InputMap.action_add_event(action, ev)


## Restores the controls.json defaults for every gameplay action.
func reset_to_defaults() -> void:
	for action: String in _gameplay:
		InputMap.action_erase_events(action)
		for ev: InputEvent in events_for_binding(_defaults[action]):
			InputMap.action_add_event(action, ev)


## Gameplay action ids created by [method apply_controls], in data order.
func actions() -> PackedStringArray:
	return _gameplay


## The controls.json binding dictionary for [param action], or empty.
func default_binding(action: String) -> Dictionary:
	return _defaults.get(action, {})


## Releases every gameplay action (menus opening, scene changes, focus loss).
## The movement actions are pressed again from the devices on the first
## unpaused frame after ([method tick_resync]), so a stick or key still held
## when the menu closes keeps walking.
func release_all() -> void:
	for action: String in _gameplay:
		Input.action_release(action)
	_resynced.clear()
	_resync_pending = true


## Called every frame by [PadRouter]: once the tree runs again after
## [method release_all], presses each of [constant RESYNC_ACTIONS] that a
## device still holds. A pad stick held at full tilt sends no new events
## (its value does not change), so without this the player stood still
## after a tip, a menu or a door until the stick was let go and pushed
## again (owner report 2026-12-08, Xbox pad).
func tick_resync(tree_paused: bool) -> void:
	if tree_paused:
		return
	if _resync_pending:
		_resync_pending = false
		if scheme == SCHEME_TOUCH:
			return  # touch buttons press and release their own actions
		for action: StringName in RESYNC_ACTIONS:
			if InputMap.has_action(action) and not Input.is_action_pressed(action) and _held(action) > 0.0:
				_resynced[action] = true
	# Pressed here, the engine keeps the strength it was given until a device
	# event releases the action, so it is followed every frame while held.
	for action: StringName in _resynced.keys():
		var strength: float = _held(action) if InputMap.has_action(action) else 0.0
		if strength > 0.0:
			Input.action_press(action, strength)
		else:
			if Input.is_action_pressed(action):
				Input.action_release(action)
			_resynced.erase(action)


## How hard the devices behind [param events] are held now, 0 when none is:
## 1 for a held key or button, the stick's travel past [param deadzone]
## (0 to 1) for an axis. The device reads are injected so this is testable:
## [param key_down] (Key -> bool), [param button_down] (JoyButton -> bool),
## [param axis_value] (JoyAxis -> float).
static func held_strength(events: Array, deadzone: float, key_down: Callable, button_down: Callable, axis_value: Callable) -> float:
	var best: float = 0.0
	for e: Variant in events:
		if e is InputEventKey:
			var k: InputEventKey = e
			var code: Key = k.physical_keycode if k.physical_keycode != KEY_NONE else k.keycode
			if code != KEY_NONE and bool(key_down.call(code)):
				return 1.0
		elif e is InputEventJoypadButton:
			if bool(button_down.call((e as InputEventJoypadButton).button_index)):
				return 1.0
		elif e is InputEventJoypadMotion:
			var m: InputEventJoypadMotion = e
			var v: float = float(axis_value.call(m.axis)) * signf(m.axis_value)
			if v > deadzone:
				best = maxf(best, clampf((v - deadzone) / maxf(1.0 - deadzone, 0.001), 0.0, 1.0))
	return best


func _held(action: StringName) -> float:
	return held_strength(InputMap.action_get_events(action), InputMap.action_get_deadzone(action),
		Input.is_physical_key_pressed, _any_pad_button, _max_pad_axis)


# Connected pads, plus the last pad heard from (the pad bot's synthetic pad
# is never "connected" in the engine's list).
func _pads() -> Array[int]:
	var out: Array[int] = []
	out.assign(Input.get_connected_joypads())
	if pad_device >= 0 and not out.has(pad_device):
		out.append(pad_device)
	return out


func _any_pad_button(button: JoyButton) -> bool:
	for d: int in _pads():
		if Input.is_joy_button_pressed(d, button):
			return true
	return false


func _max_pad_axis(axis: JoyAxis) -> float:
	var best: float = 0.0
	for d: int in _pads():
		var v: float = Input.get_joy_axis(d, axis)
		if absf(v) > absf(best):
			best = v
	return best


## Feeds one event into device-class tracking. Returns true when the scheme
## changed (and [signal scheme_changed] was emitted). Touch-emulated mouse
## events are ignored.
func observe(event: InputEvent) -> bool:
	var next: StringName = classify(event)
	if next == &"":
		return false
	if next == SCHEME_GAMEPAD and event.device != pad_device:
		pad_device = event.device
		var family: StringName = family_of(pad_device)
		if family != pad_family:
			pad_family = family
			if scheme == SCHEME_GAMEPAD:
				# Same scheme, new glyphs (a second pad of another make).
				scheme_changed.emit(scheme)
	if next == scheme:
		return false
	set_scheme(next)
	return true


## Switches to [param next] and emits [signal scheme_changed] (no-op when it
## is the current scheme). Used by [method observe] and by pad connection.
func set_scheme(next: StringName) -> void:
	if next == scheme:
		return
	if scheme != SCHEME_GAMEPAD:
		last_other_scheme = scheme
	scheme = next
	scheme_changed.emit(scheme)


## The glyph family prompts use now: the "Button prompts" setting, or the
## last pad's own family on Auto.
func prompt_family() -> StringName:
	if prompt_style != &"auto" and PadGlyphs.LABELS.has(prompt_style):
		return prompt_style
	return pad_family


## Applies the "Button prompts" setting ("auto", "xbox", "playstation",
## "nintendo"); prompts redraw when it changes the family on screen.
func set_prompt_style(style: Variant) -> void:
	var next := StringName(str(style)) if style != null else &"auto"
	if next != &"auto" and not PadGlyphs.LABELS.has(next):
		next = &"auto"
	if next == prompt_style:
		return
	var before: StringName = prompt_family()
	prompt_style = next
	if prompt_family() != before and scheme == SCHEME_GAMEPAD:
		scheme_changed.emit(scheme)


## The glyph family of connected pad [param device] ([PadGlyphs]), from
## its name, GUID and info.
static func family_of(device: int) -> StringName:
	return PadGlyphs.family_for(joy_name(device), Input.get_joy_guid(device), Input.get_joy_info(device))


## The name pad [param device] goes by. On the web the engine reports the
## layout mapping it matched ("Standard Gamepad Mapping") rather than the
## pad, so the browser's own [code]gamepad.id[/code] is read instead
## ("DualSense Wireless Controller (STANDARD GAMEPAD Vendor: 054c ...)").
static func joy_name(device: int) -> String:
	if OS.has_feature("web"):
		var raw: Variant = JavaScriptBridge.eval(web_pad_id_js(device), true)
		if raw is String and not (raw as String).is_empty():
			return raw
	return Input.get_joy_name(device)


## The browser expression that returns pad [param index]'s Gamepad API id,
## or "" when there is none.
static func web_pad_id_js(index: int) -> String:
	return "(function(){try{var p=navigator.getGamepads&&navigator.getGamepads()[%d];return p?String(p.id):'';}catch(e){return '';}})()" % index


## True once a gamepad has been seen: [param connected_pads] are connected,
## or the active [param scheme] is the gamepad. Browsers report a pad only
## after one of its buttons is pressed on the page, so the web title asks
## for a press until this is true.
static func pad_seen(scheme: StringName, connected_pads: int) -> bool:
	return connected_pads > 0 or scheme == SCHEME_GAMEPAD


## The device class [param event] signals, or &"" when it is not significant.
func classify(event: InputEvent) -> StringName:
	if event is InputEventScreenTouch:
		return SCHEME_TOUCH if (event as InputEventScreenTouch).pressed else &""
	if event is InputEventScreenDrag:
		return SCHEME_TOUCH
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return &""
	if event is InputEventKey:
		var k: InputEventKey = event
		return SCHEME_KEYBOARD_MOUSE if k.pressed and not k.echo else &""
	if event is InputEventMouseButton:
		return SCHEME_KEYBOARD_MOUSE if (event as InputEventMouseButton).pressed else &""
	if event is InputEventMouseMotion:
		var m: InputEventMouseMotion = event
		return SCHEME_KEYBOARD_MOUSE if mouse_motion_switches and m.relative.length() >= mouse_switch_px else &""
	if event is InputEventJoypadButton:
		return SCHEME_GAMEPAD if (event as InputEventJoypadButton).pressed else &""
	if event is InputEventJoypadMotion:
		return SCHEME_GAMEPAD if absf((event as InputEventJoypadMotion).axis_value) >= switch_axis_threshold else &""
	return &""


# ---------------------------------------------------------------- event builders

## Every InputEvent a controls.json binding describes.
static func events_for_binding(b: Dictionary) -> Array[InputEvent]:
	var out: Array[InputEvent] = []
	for key_name: Variant in b.get("keys", []):
		var k: InputEventKey = key_event(str(key_name))
		if k != null:
			out.append(k)
	for button: Variant in b.get("mouse", []):
		var mb := InputEventMouseButton.new()
		mb.button_index = int(button) as MouseButton
		out.append(mb)
	for button_name: Variant in b.get("pad_buttons", []):
		var jb: InputEventJoypadButton = pad_button_event(str(button_name))
		if jb != null:
			out.append(jb)
	for axis: Variant in b.get("pad_axes", []):
		if axis is Dictionary:
			var jm: InputEventJoypadMotion = pad_axis_event(str(axis.get("axis", "")), int(axis.get("dir", 1)))
			if jm != null:
				out.append(jm)
	return out


## A physical-key event for a Godot key name ("Space", "A", "Shift", "Escape").
## Returns null (with a warning) for an unknown name.
static func key_event(key_name: String) -> InputEventKey:
	var code: Key = OS.find_keycode_from_string(key_name)
	if code == KEY_NONE:
		push_warning("InputService: unknown key name '%s'" % key_name)
		return null
	var k := InputEventKey.new()
	k.physical_keycode = code
	return k


## A gamepad button event for a position name ("south", "dpad_up", ...), or null.
static func pad_button_event(button_name: String) -> InputEventJoypadButton:
	if not PAD_BUTTONS.has(button_name):
		push_warning("InputService: unknown pad button '%s'" % button_name)
		return null
	var jb := InputEventJoypadButton.new()
	jb.button_index = PAD_BUTTONS[button_name]
	return jb


## A gamepad axis event for an axis name and direction (-1 or 1), or null.
static func pad_axis_event(axis_name: String, dir: int) -> InputEventJoypadMotion:
	if not PAD_AXES.has(axis_name):
		push_warning("InputService: unknown pad axis '%s'" % axis_name)
		return null
	var jm := InputEventJoypadMotion.new()
	jm.axis = PAD_AXES[axis_name]
	jm.axis_value = -1.0 if dir < 0 else 1.0
	return jm


## A gamepad event from an override token: a button name, or an axis name
## followed by "+" or "-" ("left_y+"), or "button_<index>" (save GDD example form).
static func pad_event_from_token(token: String) -> InputEvent:
	if token.begins_with("button_") and token.substr(7).is_valid_int():
		var jb := InputEventJoypadButton.new()
		jb.button_index = token.substr(7).to_int() as JoyButton
		return jb
	if token.ends_with("+") or token.ends_with("-"):
		return pad_axis_event(token.left(-1), -1 if token.ends_with("-") else 1)
	return pad_button_event(token)


func _remove_events(action: String, device: StringName) -> void:
	for ev: InputEvent in InputMap.action_get_events(action):
		var is_kb: bool = ev is InputEventKey or ev is InputEventMouseButton
		var is_pad: bool = ev is InputEventJoypadButton or ev is InputEventJoypadMotion
		if (device == SCHEME_KEYBOARD_MOUSE and is_kb) or (device == SCHEME_GAMEPAD and is_pad):
			InputMap.action_erase_event(action, ev)
