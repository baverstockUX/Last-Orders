class_name EventOutcomePreview
extends RefCounted
## A short, plain summary of what an event option does, for the caption
## under the plate (playtest 2026-12-06: "can't see ... whether a certain
## option makes any difference or which best one to use"). Pure: reads only
## the option record and a phrase table, so it is unit-tested alone.
##
## Phrases come from balance.onboarding.event_outcomes ("phrases": effect
## type to text with {amount}, {pct} or {signed}; types missing from the
## table, and narrate, nothing, set_flag and the event_* bookkeeping, say
## nothing). "great" adds its own phrase ("better on a high roll").
## [codeblock]
## var p := EventOutcomePreview.new(db.balance("onboarding").get("event_outcomes", {}))
## p.summary(option)   # "Pass: a spell scroll, better on a high roll. Fail: nothing."
## [/codeblock]

## The event_outcomes config.
var cfg: Dictionary = {}


func _init(p_cfg: Dictionary = {}) -> void:
	cfg = p_cfg


## True when previews are switched on in data.
func enabled() -> bool:
	return bool(cfg.get("enabled", true))


## One line for [param option]: "Pass: ... Fail: ..." for a check, else
## "You get: ...". Empty when the option does nothing worth naming.
func summary(option: Dictionary) -> String:
	if not enabled():
		return ""
	var has_check: bool = option.get("check") is Dictionary
	var win: String = phrase_list(option.get("success", []))
	if not has_check:
		return "" if win.is_empty() else "%s %s." % [_label("certain", "You get:"), win]
	var lose: String = phrase_list(option.get("failure", []))
	if lose.is_empty():
		lose = _label("nothing", "nothing")
	if win.is_empty():
		win = _label("nothing", "nothing")
	return "%s %s. %s %s." % [_label("pass", "Pass:"), win, _label("fail", "Fail:"), lose]


## The effects in [param effects] as a comma list ("heal 30%, +1 Luck").
func phrase_list(effects: Variant) -> String:
	var parts: PackedStringArray = []
	if not (effects is Array):
		return ""
	for e: Variant in effects:
		if not (e is Dictionary):
			continue
		var p: String = phrase(e as Dictionary)
		if not p.is_empty() and not parts.has(p):
			parts.append(p)
	return ", ".join(parts)


## The phrase for one effect, or "" when it says nothing to the player.
func phrase(e: Dictionary) -> String:
	var t: String = str(e.get("type", ""))
	var table: Variant = cfg.get("phrases", {})
	if not (table is Dictionary) or not (table as Dictionary).has(t):
		return ""
	var text: String = str((table as Dictionary)[t])
	if t == "gold" and bool(e.get("act_scaled", false)):
		text = str((table as Dictionary).get("gold_scaled", text))
	var amount: int = int(e.get("amount", e.get("count", 1)))
	var pct: float = float(e.get("pct", e.get("or_damage_pct", 0)))
	return text.replace("{amount}", str(absi(amount))) \
		.replace("{signed}", ("+%d" % amount) if amount >= 0 else str(amount)) \
		.replace("{pct}", str(roundi(pct)))


func _label(key: String, fallback: String) -> String:
	var labels: Variant = cfg.get("labels", {})
	return str((labels as Dictionary).get(key, fallback)) if labels is Dictionary else fallback
