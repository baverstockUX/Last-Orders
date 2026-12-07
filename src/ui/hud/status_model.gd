class_name StatusModel
extends RefCounted
## Which timed states of the hero the HUD shows, and how full each one's pip
## is (hud-and-menus.md rule 3). Pure: the seconds left come in as a
## dictionary, so it is unit-tested without a scene tree. It only shows
## states the game has: the Ward spell's shield and the belt's timed buffs
## (consumables.json "buff" effects).
##
## Config is balance.ui.hud.status (data/balance/ui.json): "order" (state
## ids, which also says which states show), "max_shown", "ending_s" and
## "states" (id to {"glyph", "name"}).
## [codeblock]
## var m := StatusModel.new(ui["hud"]["status"])
## var shown: Array[Dictionary] = m.update({"ward": 3.2, "tipsy": 18.0})
## # [{"id": "ward", "glyph": "shield", "name": "Ward", "left": 3.2, "fraction": 1.0, "ending": false}, ...]
## [/codeblock]

## The config block.
var cfg: Dictionary = {}

# id -> the longest time left seen since the state began (its full length).
var _totals: Dictionary = {}


func _init(p_cfg: Dictionary = {}) -> void:
	cfg = p_cfg


## The state ids the HUD may show, in order.
func order() -> PackedStringArray:
	var out := PackedStringArray()
	var list: Variant = cfg.get("order", [])
	if list is Array:
		for id: Variant in list:
			out.append(str(id))
	return out


## The states to draw for [param left] (state id to seconds left; absent or
## 0 means inactive), in config order, at most max_shown: each
## {"id", "glyph", "name", "left", "fraction" (0..1 of its full length),
## "ending" (under ending_s left)}. A state's full length is the longest
## time left seen since it began, so a refreshed buff refills its pip.
func update(left: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var cap: int = maxi(int(cfg.get("max_shown", 4)), 0)
	var ending_s: float = float(cfg.get("ending_s", 2.0))
	for id: String in order():
		var secs: float = float(left.get(id, 0.0))
		if secs <= 0.0:
			_totals.erase(id)
			continue
		var total: float = maxf(float(_totals.get(id, 0.0)), secs)
		_totals[id] = total
		if out.size() >= cap:
			continue
		var look: Dictionary = _state(id)
		out.append({
			"id": id,
			"glyph": str(look.get("glyph", "spark")),
			"name": str(look.get("name", id.capitalize())),
			"left": secs,
			"fraction": clampf(secs / total, 0.0, 1.0),
			"ending": secs <= ending_s,
		})
	return out


## Pixels of a [param width] px pip to fill for [param fraction]: whole
## pixels, and never empty while the state lasts.
static func pip_px(fraction: float, width: int) -> int:
	if fraction <= 0.0:
		return 0
	return clampi(ceili(clampf(fraction, 0.0, 1.0) * width), 1, width)


## What changes how the row looks: the ids shown, each pip's filled pixels
## for a [param width] px pip and whether it is ending (redraw only when
## this changes).
static func signature(shown: Array[Dictionary], width: int) -> String:
	var parts := PackedStringArray()
	for s: Dictionary in shown:
		parts.append("%s:%d:%d" % [s["id"], pip_px(float(s["fraction"]), width), int(bool(s["ending"]))])
	return ",".join(parts)


func _state(id: String) -> Dictionary:
	var states: Variant = cfg.get("states", {})
	if states is Dictionary and (states as Dictionary).get(id) is Dictionary:
		return (states as Dictionary)[id] as Dictionary
	return {}
