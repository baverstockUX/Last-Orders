class_name KeyHintModel
extends RefCounted
## Decides which keyboard hints the bottom strip ([KeyHintBar]) shows, and how
## each key is named. Pure: the situation comes in as arguments and the key
## names through a resolver, so it is unit-tested without a scene tree.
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
## "prefer" picks one of an action's keys when it has several.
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
	for k: String in ["align", "bottom_px", "side_px"]:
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


## Which hint context fits the moment: dialogue over everything, then a
## paused tree (pause menu, roll panel), then a focused menu control in a
## scene that has a "focus_context" (a tavern panel, level-up cards), then
## the scene's own context. "" means show nothing.
func context_for(scene_id: StringName, paused: bool, dialogue_open: bool, menu_focus: bool) -> String:
	if dialogue_open:
		return "dialogue"
	if paused:
		return str(cfg.get("paused_context", "menu"))
	var s: Dictionary = scene_cfg(scene_id)
	if menu_focus and str(s.get("focus_context", "")) != "":
		return str(s["focus_context"])
	return str(s.get("context", ""))


## The hints for [param context]: [{keys: Array[String], text: String}].
## [param key_name] is called as key_name(action: StringName, prefer: String)
## and returns the raw key name ("" when the action has no key, which drops
## the hint).
func hints_for(context: String, key_name: Callable) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var contexts: Variant = cfg.get("contexts", {})
	if not (contexts is Dictionary):
		return out
	var list: Variant = (contexts as Dictionary).get(context, [])
	if not (list is Array):
		return out
	for h: Variant in list:
		if not (h is Dictionary):
			continue
		var hint: Dictionary = h as Dictionary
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
