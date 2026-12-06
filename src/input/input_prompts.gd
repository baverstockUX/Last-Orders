class_name InputPrompts
extends RefCounted
## What an on-screen prompt shows for an action on the device in the
## player's hands (input-and-controls.md rule 8, hud-and-menus.md prompts):
## a keyboard key as text ("[E]"), a gamepad button as a glyph picture with a
## text fallback ("A", "Cross"), and on touch a short verb or nothing.
##
## The bindings shown are the live ones from the InputMap, so a rebind
## changes the prompt. The pure core ([method describe]) takes the events,
## scheme and pad family as arguments and is unit-tested; [method for_action]
## reads the live InputMap and [code]SceneRouter.input_service[/code].
## [codeblock]
## var p: Dictionary = InputPrompts.for_action(&"interact")
## # {"text": "E", "inline": "[E]", "glyph": "", "position": ""} on keyboard
## # {"text": "Up", "inline": "[Up]", "glyph": "res://assets/art/input/icon_pad-dpad-up_any_14x14.png", ...} on a pad
## label.text = "%s Try the front door" % p["inline"]
## [/codeblock]

## Keys preferred in prompts when an action has several (only while still
## bound, so a rebind wins). Everything else shows its first key.
const PREFERRED_KEYS: Dictionary = {
	"interact": "E", "ui_accept": "Enter", "ui_cancel": "Escape", "pause": "Escape",
	"map": "Tab", "jump": "Space", "ui_tab_prev": "Q", "ui_tab_next": "E",
}
## Short key names for prompts.
const KEY_NAMES: Dictionary = {
	"Escape": "Esc", "Enter": "Enter", "Space": "Space", "Shift": "Shift", "Backspace": "Bksp",
	"Tab": "Tab", "Up": "Up", "Down": "Down", "Left": "Left", "Right": "Right", "Kp Enter": "Enter",
}
## What touch shows for an action ("" hides the prompt: touch has its own
## buttons, the corner close button, or a tap on the thing itself).
const TOUCH_TEXT: Dictionary = {"ui_accept": "Tap", "interact": "Tap"}

static var _textures: Dictionary = {}


## The prompt for [param action] as the player would see it now.
## [param scheme] and [param family] default to the live device.
static func for_action(action: StringName, scheme: StringName = &"", family: StringName = &"") -> Dictionary:
	var svc: InputService = _svc()
	if scheme == &"":
		scheme = svc.scheme if svc != null else InputService.SCHEME_KEYBOARD_MOUSE
	if family == &"":
		family = svc.prompt_family() if svc != null else PadGlyphs.XBOX
	var events: Array = InputMap.action_get_events(action) if InputMap.has_action(action) else []
	return describe(String(action), events, scheme, family)


## Pure core: the prompt for [param action] bound to [param events] on
## [param scheme], with pad labels from [param family]. Keys:
## "text" (short label: "E", "A", "Cross", "Tap" or ""), "inline" (the text
## in brackets for a Label, or "" when there is nothing to show), "glyph"
## (a res:// PNG path on gamepad, else "") and "position" (the pad position
## name, else "").
static func describe(action: String, events: Array, scheme: StringName, family: StringName) -> Dictionary:
	var out: Dictionary = {"text": "", "inline": "", "glyph": "", "position": ""}
	match scheme:
		InputService.SCHEME_TOUCH:
			out["text"] = str(TOUCH_TEXT.get(action, ""))
		InputService.SCHEME_GAMEPAD:
			var pos: String = position_for(pick_pad_event(events))
			if pos.is_empty():
				return out
			out["position"] = pos
			out["text"] = PadGlyphs.label(family, pos)
			out["glyph"] = PadGlyphs.glyph_path(family, pos)
		_:
			var key: InputEventKey = pick_key_event(events, str(PREFERRED_KEYS.get(action, "")))
			if key != null:
				out["text"] = key_text(key)
	if not str(out["text"]).is_empty():
		out["inline"] = "[%s]" % out["text"]
	return out


## The key event a prompt shows: [param preferred] when bound, else the
## first key, or null.
static func pick_key_event(events: Array, preferred: String = "") -> InputEventKey:
	var first: InputEventKey = null
	for e: Variant in events:
		if e is InputEventKey:
			var k: InputEventKey = e
			if first == null:
				first = k
			if not preferred.is_empty() and _code(k) == OS.find_keycode_from_string(preferred):
				return k
	return first


## The pad event a prompt shows: the first button, else the first axis.
static func pick_pad_event(events: Array) -> InputEvent:
	var axis: InputEvent = null
	for e: Variant in events:
		if e is InputEventJoypadButton:
			return e
		if e is InputEventJoypadMotion and axis == null:
			axis = e
	return axis


## The position name a pad event stands for ("south", "dpad_up",
## "right_trigger", "stick_left"), or "".
static func position_for(event: InputEvent) -> String:
	if event is InputEventJoypadButton:
		var idx: int = (event as InputEventJoypadButton).button_index
		for name: String in InputService.PAD_BUTTONS:
			if int(InputService.PAD_BUTTONS[name]) == idx:
				return name
		return ""
	if event is InputEventJoypadMotion:
		match (event as InputEventJoypadMotion).axis:
			JOY_AXIS_TRIGGER_LEFT:
				return "left_trigger"
			JOY_AXIS_TRIGGER_RIGHT:
				return "right_trigger"
			JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y:
				return "stick_left"
			JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y:
				return "stick_right"
	return ""


## The short name of a key ("E", "Esc", "Space").
static func key_text(key: InputEventKey) -> String:
	var s: String = OS.get_keycode_string(_code(key))
	return str(KEY_NAMES.get(s, s))


## The glyph texture at [param path] (cached), or null when it is missing.
static func texture(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if not _textures.has(path):
		_textures[path] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _textures[path]


## BBCode for a RichTextLabel: the glyph image on gamepad, "[E]" text on
## keyboard, "" when there is nothing to show.
static func bbcode(prompt: Dictionary) -> String:
	var glyph: String = str(prompt.get("glyph", ""))
	if not glyph.is_empty() and texture(glyph) != null:
		return "[img]%s[/img]" % glyph
	var text: String = str(prompt.get("text", ""))
	return "" if text.is_empty() else "[lb]%s[rb]" % text


static func _code(k: InputEventKey) -> Key:
	return k.physical_keycode if k.physical_keycode != KEY_NONE else k.keycode


static func _svc() -> InputService:
	var loop: SceneTree = Engine.get_main_loop() as SceneTree
	if loop == null or loop.root == null:
		return null
	var router: Node = loop.root.get_node_or_null(^"SceneRouter")
	return router.get(&"input_service") as InputService if router != null else null
