extends Node
## Debug-only input probe (QA evidence for the controller mapping audit,
## owner report 2026-12-08: "Friend saying certain buttons don't map").
## Prints one line per gamepad event as the engine delivers it, after the
## platform's mapping (Gamepad API on the web, SDL on desktop), with every
## InputMap action it matches:
## [codeblock]
## PROBE pad=0 name="Xbox Wireless Controller" guid=standard
## PROBE btn=4 pressed=true actions=ui_tab_prev,use_item
## PROBE axis=5 value=1.00 actions=cast
## [/codeblock]
## Started by [InputService] in debug builds when the user arguments contain
## [code]--input-probe[/code] (on the web: add [code]"--", "--input-probe"[/code]
## to [code]GODOT_CONFIG.args[/code] in the exported index.html). Loaded by
## path so release exports never compile it. How to use it:
## production/qa/evidence/input/xbox-mapping.md.

const SCRIPT_PATH: String = "res://src/debug/input_probe.gd"


## Adds the probe to the root (debug builds only).
static func launch() -> void:
	if not OS.is_debug_build():
		return
	var loop: SceneTree = Engine.get_main_loop() as SceneTree
	var probe: Node = (load(SCRIPT_PATH) as Script).new() as Node
	probe.name = "InputProbe"
	loop.root.add_child.call_deferred(probe)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.joy_connection_changed.connect(_on_joy)
	for d: int in Input.get_connected_joypads():
		_on_joy(d, true)
	print("PROBE ready")


func _on_joy(device: int, connected: bool) -> void:
	if not connected:
		print("PROBE pad=%d disconnected" % device)
		return
	print("PROBE pad=%d name=\"%s\" engine_name=\"%s\" guid=%s" % [
		device, InputService.joy_name(device), Input.get_joy_name(device), Input.get_joy_guid(device)])


var _buttons: Dictionary = {}   # "device:button" -> true while held
var _axes: Dictionary = {}      # "device:axis" -> last reported sign
var _actions_on: Dictionary = {}


# Polls rather than listens: a screen that marks an event handled in its own
# _input would hide it from a listener.
func _process(_delta: float) -> void:
	for d: int in Input.get_connected_joypads():
		for b: int in JOY_BUTTON_MAX:
			var key := "%d:%d" % [d, b]
			var down: bool = Input.is_joy_button_pressed(d, b as JoyButton)
			if down != _buttons.has(key):
				if down:
					_buttons[key] = true
					print("PROBE btn=%d pressed=true actions=%s" % [b, _pressed_actions()])
				else:
					_buttons.erase(key)
		for a: int in JOY_AXIS_MAX:
			var key := "%d:%d" % [d, a]
			var v: float = Input.get_joy_axis(d, a as JoyAxis)
			var sign_now: int = 0 if absf(v) < 0.5 else (1 if v > 0 else -1)
			if sign_now != int(_axes.get(key, 0)):
				_axes[key] = sign_now
				if sign_now != 0:
					print("PROBE axis=%d value=%.2f actions=%s" % [a, v, _pressed_actions()])


static func _pressed_actions() -> String:
	var out: PackedStringArray = []
	for a: StringName in InputMap.get_actions():
		if Input.is_action_pressed(a, true):
			out.append(String(a))
	return ",".join(out)
