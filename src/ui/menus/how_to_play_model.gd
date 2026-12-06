class_name HowToPlayModel
extends RefCounted
## What the How to Play screen ([HowToPlayScreen]) shows: its pages, which
## page is open, and the text of each page with every [code]{action}[/code]
## token replaced by that action's input on the player's device. Pure: the
## config comes in as a Dictionary and key names through a resolver, so it is
## unit-tested without a scene tree.
##
## Config is balance.how_to_play (data/balance/how_to_play.json):
## [codeblock]
## "pages": [{"id": "dice", "tab": "Dice", "sections": [
##     {"heading": "Saving throws", "text": "Press {dash} ...", "items": [["20", "Critical hit"]]}]}],
## "controls": [{"label": "Jump", "actions": ["jump"], "pad": "A / Cross", "touch": "JUMP"}]
## [/codeblock]
## Usage:
## [codeblock]
## var m := HowToPlayModel.new(GameData.db.balance("how_to_play"))
## m.next_page()                       # wraps round
## var text: String = m.expand("Press {jump}", InputService.SCHEME_GAMEPAD, resolver)
## [/codeblock]

## Device names the token resolver accepts (match [InputService] schemes).
const SCHEME_KEYBOARD: StringName = &"keyboard_mouse"
const SCHEME_GAMEPAD: StringName = &"gamepad"
const SCHEME_TOUCH: StringName = &"touch"

## The whole how_to_play config.
var cfg: Dictionary = {}
## Index of the open page.
var page: int = 0

var _pages: Array[Dictionary] = []
var _controls: Array[Dictionary] = []


func _init(p_cfg: Dictionary = {}) -> void:
	cfg = p_cfg
	var pages: Variant = cfg.get("pages", [])
	if pages is Array:
		for p: Variant in pages:
			if p is Dictionary and not str((p as Dictionary).get("tab", "")).is_empty():
				_pages.append(p as Dictionary)
	var rows: Variant = cfg.get("controls", [])
	if rows is Array:
		for r: Variant in rows:
			if r is Dictionary and not str((r as Dictionary).get("label", "")).is_empty():
				_controls.append(r as Dictionary)


## Number of pages (malformed entries are skipped).
func page_count() -> int:
	return _pages.size()


## The page at [param i] (empty when out of range).
func page_at(i: int) -> Dictionary:
	return _pages[i] if i >= 0 and i < _pages.size() else {}


## Tab titles in order.
func tabs() -> PackedStringArray:
	var out := PackedStringArray()
	for p: Dictionary in _pages:
		out.append(str(p["tab"]))
	return out


## Opens page [param i], clamped to the pages there are. Returns true when
## the open page changed.
func go_to(i: int) -> bool:
	var n: int = clampi(i, 0, maxi(0, _pages.size() - 1))
	if n == page:
		return false
	page = n
	return true


## Opens the next page, wrapping from the last to the first.
func next_page() -> bool:
	return _pages.size() > 1 and go_to((page + 1) % _pages.size())


## Opens the previous page, wrapping from the first to the last.
func prev_page() -> bool:
	return _pages.size() > 1 and go_to((page - 1 + _pages.size()) % _pages.size())


## True when the open page is the controls table.
func is_controls_page(i: int = -1) -> bool:
	return str(page_at(page if i < 0 else i).get("kind", "")) == "controls"


## The open page's sections: each a Dictionary with optional "heading",
## "text" and "items" ([term, text] pairs).
func sections(i: int = -1) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var s: Variant = page_at(page if i < 0 else i).get("sections", [])
	if s is Array:
		for sec: Variant in s:
			if sec is Dictionary:
				out.append(sec as Dictionary)
	return out


## Rows of the controls table, in order.
func control_rows() -> Array[Dictionary]:
	return _controls


## The row of the controls table whose id is [param action], else the row
## for that action alone, else the first row that lists it (empty if none).
func row_for_action(action: String) -> Dictionary:
	for r: Dictionary in _controls:
		if str(r.get("id", "")) == action:
			return r
	# A row for this action alone beats a combined row ("Drop down" lists
	# jump too, but {jump} means the Jump row).
	for r: Dictionary in _controls:
		var acts: Variant = r.get("actions", [])
		if acts is Array and (acts as Array) == [action]:
			return r
	for r: Dictionary in _controls:
		var acts: Variant = r.get("actions", [])
		if acts is Array and (acts as Array).has(action):
			return r
	return {}


## [param text] with every [code]{token}[/code] (an action, or a controls
## row's id) replaced by its input for [param scheme], wrapped by [param wrap] (a format
## string with one %s, for colouring). Keyboard names come from
## [param key_resolver] (action -> key name, "" when unbound); gamepad and
## touch names from the controls rows. A token naming no known input is
## left as the action's own label, so text never shows braces.
func expand(text: String, scheme: StringName, key_resolver: Callable, wrap: String = "%s") -> String:
	var out: String = ""
	var i: int = 0
	while i < text.length():
		var open: int = text.find("{", i)
		if open < 0:
			out += text.substr(i)
			break
		var close: int = text.find("}", open)
		if close < 0:
			out += text.substr(i)
			break
		out += text.substr(i, open - i)
		var action: String = text.substr(open + 1, close - open - 1)
		out += wrap % input_name(action, scheme, key_resolver)
		i = close + 1
	return out


## The name of [param action]'s input on [param scheme].
func input_name(action: String, scheme: StringName, key_resolver: Callable) -> String:
	var row: Dictionary = row_for_action(action)
	match scheme:
		SCHEME_GAMEPAD:
			if not str(row.get("pad", "")).is_empty():
				return str(row["pad"])
		SCHEME_TOUCH:
			if not str(row.get("touch", "")).is_empty():
				return str(row["touch"])
		_:
			var key: String = _keys_for_token(action, row, key_resolver)
			if not key.is_empty():
				return key
	return str(row.get("label", action.capitalize()))


# Keyboard name of a token: a row id joins the first key of each of its
# actions with the row's "join" text ("A / D", "S + Space"); an action
# names its own key.
func _keys_for_token(token: String, row: Dictionary, key_resolver: Callable) -> String:
	if not key_resolver.is_valid():
		return ""
	var prefer: String = str(row.get("prefer", ""))
	if str(row.get("id", "")) != token:
		return str(key_resolver.call(StringName(token), prefer))
	var parts: PackedStringArray = []
	for a: Variant in row.get("actions", []):
		var k: String = str(key_resolver.call(StringName(str(a)), prefer))
		if k.is_empty():
			return ""
		parts.append(k)
	return str(row.get("join", " / ")).join(parts)
