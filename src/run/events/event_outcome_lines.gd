class_name EventOutcomeLines
extends RefCounted
## Plans how an event's outcome is shown on the page (polish A p3): first a
## stamp (PASSED or FAILED for a check, a plain seal for a certain choice),
## then each reward or cost line in turn, with its icon and the stat of the
## status strip it flies or ticks into. Pure data in, pure data out; the
## event screen plays the plan. Timing: balance.ui.events.outcome
## ({"stamp_s", "stamp_hold_s", "line_step_s", ...}).
## [codeblock]
## var plan: Array[Dictionary] = EventOutcomeLines.plan(["+45 gold", "-9 HP"], "success", cfg)
## # [{kind: "stamp", at: 0.0, text: "PASSED", ...},
## #  {kind: "line", at: 0.43, index: 0, stat: "gold", amount: 45, icon: "coin", ...},
## #  {kind: "line", at: 0.78, index: 1, stat: "hp", amount: -9, icon: "heart_cracked", ...}]
## [/codeblock]

const KIND_STAMP: String = "stamp"
const KIND_LINE: String = "line"
## Outcome tiers that came from a d20 check.
const CHECK_TIERS: PackedStringArray = ["great", "success", "failure", "fumble"]
## Stats shown in the event page's status strip (a line may fly to one).
const STRIP_STATS: PackedStringArray = ["hp", "gold", "luck"]
## Unit word of a counted line to its stat.
const UNITS: Dictionary = {"gold": "gold", "hp": "hp", "luck": "luck", "xp": "xp", "max hp": "max_hp", "embers": "embers", "ember": "embers"}
## Icon id per stat: [gain, loss] ([PixelIcon] ids; "luck" is the HUD's
## horseshoe, "relic" the relic's own art).
const ICONS: Dictionary = {
	"gold": ["coin", "coin"], "hp": ["heart", "heart_cracked"], "max_hp": ["heart", "heart_cracked"],
	"luck": ["luck", "luck"], "xp": ["star", "star"], "embers": ["ember", "ember"], "relic": ["relic", "relic"],
}


## The stamp for outcome [param tier]: {"text", "pass" (bool), "seal" (bool:
## a plain mark with no words), "cue"}; empty for no tier (a reloaded page).
static func stamp_for(tier: String) -> Dictionary:
	match tier:
		"great", "success":
			return {"text": "PASSED", "pass": true, "seal": false, "cue": "event_stamp_pass"}
		"failure", "fumble":
			return {"text": "FAILED", "pass": false, "seal": false, "cue": "event_stamp_fail"}
		"result":
			return {"text": "", "pass": true, "seal": true, "cue": "event_stamp_pass"}
	return {}


## What log line [param text] is about: {"text", "stat" ("gold", "hp",
## "luck", "xp", "max_hp", "embers", "relic" or ""), "amount" (signed, 0
## when not counted), "icon" ("" for none), "name" (the relic's name),
## "fly" (true when the stat lives in the status strip)}.
static func parse(text: String) -> Dictionary:
	var out: Dictionary = {"text": text, "stat": "", "amount": 0, "icon": "", "name": "", "fly": false}
	var t: String = text.strip_edges()
	for prefix: String in ["Relic: ", "Lost: "]:
		if t.begins_with(prefix):
			out["stat"] = "relic"
			out["name"] = t.trim_prefix(prefix)
			out["amount"] = 1 if prefix == "Relic: " else -1
			out["icon"] = "relic"
			return out
	if t.length() < 3 or not (t[0] == "+" or t[0] == "-"):
		return out
	var sp: int = t.find(" ")
	if sp < 2 or not t.substr(1, sp - 1).is_valid_int():
		return out
	var amount: int = int(t.substr(1, sp - 1)) * (1 if t[0] == "+" else -1)
	var unit: String = t.substr(sp + 1).to_lower()
	if not UNITS.has(unit):
		return out
	var stat: String = UNITS[unit]
	out["stat"] = stat
	out["amount"] = amount
	out["icon"] = str((ICONS[stat] as Array)[0 if amount >= 0 else 1])
	out["fly"] = STRIP_STATS.has(stat) and amount != 0
	return out


## The whole sequence for an outcome with log [param lines] and
## [param tier], timed by [param cfg] (ui.events.outcome): the stamp at 0
## (when the tier has one), then one "line" step per log line,
## [code]line_step_s[/code] apart, the first after the stamp has landed and
## held. With [param reduced] (Reduce motion) nothing flies: every line has
## "fly" false and the steps come [code]reduced_step_s[/code] apart.
static func plan(lines: Array, tier: String, cfg: Dictionary, reduced: bool = false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var at: float = 0.0
	var stamp: Dictionary = stamp_for(tier)
	if not stamp.is_empty():
		var step: Dictionary = stamp.duplicate()
		step["kind"] = KIND_STAMP
		step["at"] = 0.0
		out.append(step)
		at = maxf(0.0, float(cfg.get("stamp_s", 0.18))) + maxf(0.0, float(cfg.get("stamp_hold_s", 0.25)))
	var gap: float = maxf(0.0, float(cfg.get("reduced_step_s", 0.12) if reduced else cfg.get("line_step_s", 0.35)))
	for i: int in lines.size():
		var step: Dictionary = parse(str(lines[i]))
		step["kind"] = KIND_LINE
		step["index"] = i
		step["at"] = at
		if reduced:
			step["fly"] = false
		out.append(step)
		at += gap
	return out


## When the last step of [param p_plan] starts, seconds (0 for an empty plan).
static func duration(p_plan: Array[Dictionary]) -> float:
	return float(p_plan[p_plan.size() - 1]["at"]) if not p_plan.is_empty() else 0.0


## The value a ticking counter shows at step [param i] of [param steps] on
## its way from [param from] to [param to] (whole numbers; step
## [param steps] is exactly [param to]).
static func tick_value(from: int, to: int, i: int, steps: int) -> int:
	if steps <= 0 or i >= steps:
		return to
	return roundi(lerpf(float(from), float(to), float(maxi(i, 0)) / float(steps)))
