class_name KeyHintModel
extends RefCounted
## Decides which hints the bottom strip ([KeyHintBar]) shows, and how each key
## or pad button is named. Pure: the situation comes in as arguments and the
## key names and pad buttons through resolvers, so it is unit-tested without a
## scene tree.
##
## On a gamepad the same hint lists are shown with the pad's own glyphs
## ([method pad_hints_for]): an action becomes the pad position it is bound
## to in the live InputMap ("south", "dpad_up", "right_trigger"), a fixed
## arrow key becomes the d-pad and Enter and Escape become the buttons bound
## to ui_accept and ui_cancel. A hint may name its pad positions itself with
## "pad" (["stick_left"] for Move), or hide on a pad with "pad": [].
##
## Config is balance.ui.key_hints (data/balance/ui.json):
## [codeblock]
## "key_hints": {
##   "enabled": true,
##   "contexts": {"combat": [{"actions": ["move_left", "move_right"], "text": "Move"}, ...]},
##   "scenes": {"combat_room": {"context": "combat", "focus_context": "menu"}}
## }
## [/codeblock]
## A hint names live actions ("actions", read from the InputMap so rebinds
## show) or fixed keys ("keys", for menu navigation that is not rebindable).
## "prefer" picks one of an action's keys when it has several; "pad" lists
## the pad positions to show instead of the actions' own buttons; "when"
## names something the hero must hold for the hint to show ("spell", "item").
##
## A scene may also name a "short_context": the essentials shown once the
## player knows the basics ([method wants_full]: after "full_nights" nights,
## unless tip cards are still on).
## [codeblock]
## var m := KeyHintModel.new(ui.get("key_hints", {}))
## var ctx: String = m.context_for(&"tavern", false, false, false)   # "tavern"
## var hints: Array[Dictionary] = m.hints_for(ctx, KeyHintModel.key_for_action)
## [/codeblock]

## Short names for long key names.
const SHORT: Dictionary = {
	"Escape": "Esc", "Backspace": "Bksp", "Kp Enter": "Enter", "Ctrl": "Ctrl",
	"Page Up": "PgUp", "Page Down": "PgDn",
}
## Key names drawn as an arrow instead of text.
const ARROWS: PackedStringArray = ["Up", "Down", "Left", "Right"]
## Fixed key names and the menu action whose pad button stands in for them
## on a gamepad (arrow keys are the d-pad as a whole).
const KEY_ACTIONS: Dictionary = {
	"Enter": "ui_accept", "Kp Enter": "ui_accept", "Space": "ui_accept",
	"Escape": "ui_cancel", "Backspace": "ui_cancel",
	"Q": "ui_tab_prev", "E": "ui_tab_next", "Tab": "map",
}
## The pad position for the d-pad as a whole.
const DPAD: String = "dpad"
## The four d-pad directions, which collapse into [constant DPAD] when a
## hint names two or more of them.
const DPAD_DIRECTIONS: PackedStringArray = ["dpad_up", "dpad_down", "dpad_left", "dpad_right"]

## The whole key_hints config.
var cfg: Dictionary = {}


func _init(p_cfg: Dictionary = {}) -> void:
	cfg = p_cfg


## True when the strip is switched on in data.
func enabled() -> bool:
	return bool(cfg.get("enabled", true))


## Opacity of the whole strip (0..1).
func alpha() -> float:
	return clampf(float(cfg.get("alpha", 0.7)), 0.0, 1.0)


## True when the strip shows on a gamepad (pad glyphs instead of keys).
func show_on_pad() -> bool:
	return bool(cfg.get("show_on_pad", true))


## True when the strip belongs on screen for the device in use:
## [param scheme] is the [InputService] scheme; on a device with a
## touchscreen ([param touch_device]) keyboard hints wait for a key press
## ([param seen_key]); touch never shows it.
func visible_for(scheme: StringName, touch_device: bool, seen_key: bool) -> bool:
	if not enabled():
		return false
	match scheme:
		InputService.SCHEME_TOUCH:
			return false
		InputService.SCHEME_GAMEPAD:
			return show_on_pad()
	return not touch_device or seen_key


## Seconds between checks of what is on screen.
func poll_s() -> float:
	return maxf(float(cfg.get("poll_s", 0.2)), 0.05)


## Gap between one hint and the next, in viewport px.
func gap_px() -> int:
	return int(cfg.get("gap_px", 9))


## Placement for scene [param scene_id]: align ("center", "left" or
## "right"), bottom_px and side_px, falling back to the defaults block.
func placement(scene_id: StringName) -> Dictionary:
	var d: Dictionary = (cfg.get("defaults", {}) as Dictionary).duplicate()
	var s: Dictionary = scene_cfg(scene_id)
	for k: String in ["align", "bottom_px", "side_px", "max_rows", "band_alpha", "alpha", "label_colour"]:  # [lane:combat] max_rows per scene (art round 6: alpha, label_colour); [lane:screens] band_alpha per scene
		if s.has(k):
			d[k] = s[k]
	if not d.has("align"):
		d["align"] = "center"
	d["bottom_px"] = float(d.get("bottom_px", 2.0))
	d["side_px"] = float(d.get("side_px", 8.0))
	return d


## The scenes block entry for [param scene_id] (empty when absent).
func scene_cfg(scene_id: StringName) -> Dictionary:
	var scenes: Variant = cfg.get("scenes", {})
	if scenes is Dictionary and (scenes as Dictionary).get(String(scene_id)) is Dictionary:
		return (scenes as Dictionary)[String(scene_id)] as Dictionary
	return {}


## How many nights the full hint list stays before a scene's
## "short_context" takes over (runs_started counts nights begun, so 1 keeps
## the full list for the whole first night).
func full_nights() -> int:
	return int(cfg.get("full_nights", 1))


## True when the full hint list should show: the player is within their
## first [method full_nights] nights ([param runs_started] nights begun), or
## tip cards are on ([param tips_on]).
func wants_full(runs_started: int, tips_on: bool) -> bool:
	return tips_on or runs_started <= full_nights()


## Which hint context fits the moment: dialogue over everything, then a
## paused tree (pause menu, roll panel), then a focused menu control in a
## scene that has a "focus_context" (a tavern panel, level-up cards), then
## the scene's own context, or its "short_context" when [param full] is
## false and the scene has one. "" means show nothing.
func context_for(scene_id: StringName, paused: bool, dialogue_open: bool, menu_focus: bool, full: bool = true) -> String:
	if dialogue_open:
		return "dialogue"
	if paused:
		return str(cfg.get("paused_context", "menu"))
	var s: Dictionary = scene_cfg(scene_id)
	if menu_focus and str(s.get("focus_context", "")) != "":
		return str(s["focus_context"])
	if not full and str(s.get("short_context", "")) != "":
		return str(s["short_context"])
	return str(s.get("context", ""))


## True when [param hint] shows for what the hero holds: a hint with a
## "when" ("spell", "item") is dropped only when [param held] says that
## thing is not held ({"spell": false}); anything [param held] does not
## mention shows.
static func hint_applies(hint: Dictionary, held: Dictionary) -> bool:
	var when: String = str(hint.get("when", ""))
	return when.is_empty() or bool(held.get(when, true))


## The hints for [param context]: [{keys: Array[String], text: String}].
## [param key_name] is called as key_name(action: StringName, prefer: String)
## and returns the raw key name ("" when the action has no key, which drops
## the hint). [param held] filters hints with a "when" ([method hint_applies]).
func hints_for(context: String, key_name: Callable, held: Dictionary = {}) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for hint: Dictionary in _context_hints(context):
		if not hint_applies(hint, held):
			continue
		var keys: Array[String] = []
		if hint.has("keys"):
			for k: Variant in hint["keys"]:
				keys.append(display_name(str(k)))
		else:
			for a: Variant in hint.get("actions", []):
				var raw: String = str(key_name.call(StringName(str(a)), str(hint.get("prefer", ""))))
				if not raw.is_empty():
					keys.append(display_name(raw))
		if keys.is_empty():
			continue
		out.append({"keys": keys, "text": str(hint.get("text", ""))})
	return out


## The hints for [param context] on a gamepad: [{pad: Array[String],
## text: String}], where pad lists pad positions ([PadGlyphs] names:
## "south", "dpad", "stick_left"). [param pad_position] is called as
## pad_position(action: StringName) and returns the position bound to that
## action ("" when none, which drops it). Repeated positions show once, and
## two or more d-pad directions show as the whole d-pad. A hint with nothing
## to show on a pad is dropped. [param held] filters hints with a "when"
## ([method hint_applies]).
func pad_hints_for(context: String, pad_position: Callable, held: Dictionary = {}) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for hint: Dictionary in _context_hints(context):
		if not hint_applies(hint, held):
			continue
		var pads: Array[String] = []
		if hint.get("pad") is Array:
			for p: Variant in hint["pad"]:
				pads.append(str(p))
		elif hint.has("keys"):
			for k: Variant in hint["keys"]:
				var key: String = str(k)
				if ARROWS.has(key):
					pads.append(DPAD)
				elif KEY_ACTIONS.has(key):
					pads.append(str(pad_position.call(StringName(str(KEY_ACTIONS[key])))))
		else:
			for a: Variant in hint.get("actions", []):
				pads.append(str(pad_position.call(StringName(str(a)))))
		pads = collapse_pads(pads)
		if pads.is_empty():
			continue
		out.append({"pad": pads, "text": str(hint.get("text", ""))})
	return out


## [param pads] without blanks and repeats, in order, with two or more
## different d-pad directions folded into one [constant DPAD].
static func collapse_pads(pads: Array[String]) -> Array[String]:
	var dirs: Array[String] = []
	for p: String in pads:
		if DPAD_DIRECTIONS.has(p) and not dirs.has(p):
			dirs.append(p)
	var out: Array[String] = []
	for p: String in pads:
		var q: String = DPAD if dirs.size() >= 2 and DPAD_DIRECTIONS.has(p) else p
		if not q.is_empty() and not out.has(q):
			out.append(q)
	return out


## What one pad position looks like in the strip for a [param family] pad:
## {"glyph": res:// path of the 14 px glyph, "label": short text for when
## the glyph is missing ("A", "Cross", "D-pad")}.
static func pad_cap(position: String, family: StringName) -> Dictionary:
	return {"glyph": PadGlyphs.glyph_path(family, position), "label": PadGlyphs.label(family, position)}


## How many hints, from the first, fit in [param max_w] px when hint i is
## [param widths][i] px wide and hints are [param gap] px apart.
static func fit_count(widths: PackedFloat32Array, gap: float, max_w: float) -> int:
	var used: float = 0.0
	for i: int in widths.size():
		var w: float = widths[i] + (gap if i > 0 else 0.0)
		if used + w > max_w:
			return i
		used += w
	return widths.size()


## The name shown on a keycap for raw key name [param raw] ("Escape" -> "Esc").
static func display_name(raw: String) -> String:
	return str(SHORT.get(raw, raw))


## True when [param key] is drawn as an arrow.
static func is_arrow(key: String) -> bool:
	return ARROWS.has(key)


## The name of the key bound to [param action] in the live InputMap, on the
## player's keyboard layout: [param prefer] when that key is bound, else the
## first key. "" when the action is missing or has no key.
static func key_for_action(action: StringName, prefer: String = "") -> String:
	if not InputMap.has_action(action):
		return ""
	var first: String = ""
	for ev: InputEvent in InputMap.action_get_events(action):
		if not (ev is InputEventKey):
			continue
		var n: String = key_label(ev as InputEventKey)
		if n.is_empty():
			continue
		if not prefer.is_empty() and n == prefer:
			return n
		if first.is_empty():
			first = n
	return first


## The printed name of [param ev]'s key ("A", "Space", "Escape").
static func key_label(ev: InputEventKey) -> String:
	var code: Key = ev.keycode
	if ev.physical_keycode != KEY_NONE:
		code = ev.physical_keycode
		# The web display server cannot map layouts (it logs an error per
		# call), so the browser build shows the US-layout name.
		if not OS.has_feature("web") and DisplayServer.get_name() != "headless":
			var local: Key = DisplayServer.keyboard_get_keycode_from_physical(ev.physical_keycode)
			if local != KEY_NONE:
				code = local
	if code == KEY_NONE:
		return ""
	return OS.get_keycode_string(code)


## The pad position bound to [param action] in the live InputMap, as a
## prompt names it ("south", "dpad_up", "right_trigger", "stick_left"): the
## first button, else the first axis. "" when the action is missing or has
## no pad binding.
static func pad_for_action(action: StringName) -> String:
	if not InputMap.has_action(action):
		return ""
	return InputPrompts.position_for(InputPrompts.pick_pad_event(InputMap.action_get_events(action)))


# The hint dictionaries of [param context], skipping anything malformed.
func _context_hints(context: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var contexts: Variant = cfg.get("contexts", {})
	if not (contexts is Dictionary):
		return out
	var list: Variant = (contexts as Dictionary).get(context, [])
	if not (list is Array):
		return out
	for h: Variant in list:
		if h is Dictionary:
			out.append(h as Dictionary)
	return out
