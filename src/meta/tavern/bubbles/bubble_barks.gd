class_name BubbleBarks
extends RefCounted
## Which ambient bark a tavern regular says next, and when (pure rules over
## [code]balance.barks[/code], unit tested). The speech bubbles
## ([SpeechBubbles]) ask here; nothing is saved.
##
## A bark is [code]{"text": "...", "when": {...}}[/code]. [code]when[/code]
## is optional: each key names a fact of the tavern's state and the value it
## must have. A plain value must equal the fact, a list must contain it, and
## [code]{"min": a, "max": b}[/code] bounds a number (either end may be left
## out). A bark with a [code]when[/code] that passes is a reaction, and is
## [code]schedule.reaction_weight[/code] times as likely as an idle line.
## Text may use [code]{fact}[/code] tokens ([method fill]); a bark whose
## token has no value is left out.
##
## The state the tavern passes: [code]last_result[/code] ("death",
## "victory", "abandon" or ""), [code]killer[/code] (enemy id),
## [code]killer_name[/code], [code]embers[/code], [code]feats_claimable[/code],
## [code]veteran[/code], [code]runs[/code], [code]hands[/code],
## [code]deaths[/code].
##
## Randomness comes from the caller's generator (the tavern's cosmetic
## stream, ADR-0004), so a seed replays the same evening.
## [codeblock]
## var picker := BubbleBarks.new(db.balance("barks"))
## var who: String = picker.choose_speaker(["mara", "pip"], rng)
## var line: String = picker.pick(who, state, rng)
## var wait_s: float = picker.next_delay(rng)
## [/codeblock]

## Schedule knobs and their defaults ([code]balance.barks.schedule[/code]).
const DEFAULTS: Dictionary = {
	"first_delay_min_s": 2.0,
	"first_delay_max_s": 4.0,
	"delay_min_s": 6.0,
	"delay_max_s": 11.0,
	"reaction_weight": 3.0,
	"recent_lines": 4.0,
	"hear_px": 300.0,
	"edge_inset_px": 16.0,
}

var _lines: Dictionary = {}
var _cfg: Dictionary = DEFAULTS.duplicate()
## speaker -> indices said lately, oldest first.
var _recent: Dictionary = {}
var _last_speaker: String = ""


## [param barks] is [code]balance.barks[/code]: [code]lines[/code]
## (speaker id -> barks) and [code]schedule[/code].
func _init(barks: Dictionary = {}) -> void:
	var lines: Variant = barks.get("lines", {})
	if lines is Dictionary:
		for id: String in lines:
			if lines[id] is Array:
				_lines[id] = lines[id]
	var raw: Variant = barks.get("schedule", {})
	if raw is Dictionary:
		for key: String in DEFAULTS:
			var v: Variant = (raw as Dictionary).get(key)
			if v is float or v is int:
				_cfg[key] = float(v)


## A schedule knob ([constant DEFAULTS] names them).
func knob(key: String) -> float:
	return float(_cfg.get(key, 0.0))


## The speakers that have barks.
func speakers() -> PackedStringArray:
	return PackedStringArray(_lines.keys())


## Every bark of [param speaker] (empty when they have none).
func pool(speaker: String) -> Array:
	return _lines.get(speaker, [])


## Seconds until the first bark of a visit.
func first_delay(rng: RandomNumberGenerator) -> float:
	return _between("first_delay_min_s", "first_delay_max_s", rng)


## Seconds from one bark to the next.
func next_delay(rng: RandomNumberGenerator) -> float:
	return _between("delay_min_s", "delay_max_s", rng)


## Who speaks next out of [param candidates] (the regulars in earshot, in a
## stable order): anyone with barks, and not the last speaker again while
## there is someone else. "" when nobody can.
func choose_speaker(candidates: Array[String], rng: RandomNumberGenerator) -> String:
	var able: Array[String] = []
	for id: String in candidates:
		if not pool(id).is_empty():
			able.append(id)
	if able.size() > 1:
		able.erase(_last_speaker)
	if able.is_empty():
		return ""
	var who: String = able[rng.randi_range(0, able.size() - 1)]
	_last_speaker = who
	return who


## The next bark for [param speaker] in [param state], with its tokens
## filled: a weighted draw over the barks whose [code]when[/code] passes,
## never one of the last [code]recent_lines[/code] they said while another
## is left. "" when they have nothing to say.
func pick(speaker: String, state: Dictionary, rng: RandomNumberGenerator) -> String:
	var i: int = pick_index(speaker, state, rng)
	if i < 0:
		return ""
	return fill(str((pool(speaker)[i] as Dictionary).get("text", "")), state)


## The index into [method pool] behind [method pick] (-1 for none).
func pick_index(speaker: String, state: Dictionary, rng: RandomNumberGenerator) -> int:
	var lines: Array = pool(speaker)
	var open: Array[int] = eligible(lines, state)
	if open.is_empty():
		return -1
	var recent: Array = _recent.get(speaker, [])
	var fresh: Array[int] = []
	for i: int in open:
		if not recent.has(i):
			fresh.append(i)
	if fresh.is_empty():
		# Everything open was said lately: allow all but the very last.
		fresh = open.duplicate()
		if fresh.size() > 1 and not recent.is_empty():
			fresh.erase(int(recent.back()))
	var total: float = 0.0
	var weights: Array[float] = []
	for i: int in fresh:
		var w: float = weight(lines[i] as Dictionary, knob("reaction_weight"))
		weights.append(w)
		total += w
	var roll: float = rng.randf() * total
	var chosen: int = fresh[fresh.size() - 1]
	for k: int in fresh.size():
		roll -= weights[k]
		if roll < 0.0:
			chosen = fresh[k]
			break
	recent.append(chosen)
	while recent.size() > maxi(0, int(knob("recent_lines"))):
		recent.pop_front()
	_recent[speaker] = recent
	return chosen


## Indices of the barks in [param lines] that may be said in [param state]:
## their [code]when[/code] passes and every token in their text has a value.
static func eligible(lines: Array, state: Dictionary) -> Array[int]:
	var out: Array[int] = []
	for i: int in lines.size():
		if not lines[i] is Dictionary:
			continue
		var line: Dictionary = lines[i]
		var text: String = str(line.get("text", ""))
		if text.is_empty() or not matches(line.get("when", {}), state):
			continue
		if fill(text, state).contains("{"):
			continue
		out.append(i)
	return out


## True when [param when] passes in [param state] (an empty or missing
## [param when] always does).
static func matches(when: Variant, state: Dictionary) -> bool:
	if not when is Dictionary:
		return true
	for key: String in when:
		if not _test(state.get(key), (when as Dictionary)[key]):
			return false
	return true


## How likely [param line] is against an idle line (1): a reaction (it has
## a [code]when[/code]) counts [param reaction_weight] times.
static func weight(line: Dictionary, reaction_weight: float) -> float:
	var when: Variant = line.get("when")
	return maxf(0.0, reaction_weight) if when is Dictionary and not (when as Dictionary).is_empty() else 1.0


## [param text] with each [code]{fact}[/code] replaced by that fact of
## [param state] (whole numbers print without a decimal point). A token
## whose fact is missing or empty stays, so the caller can tell.
static func fill(text: String, state: Dictionary) -> String:
	var out: String = text
	for key: String in state:
		var token: String = "{%s}" % key
		if not out.contains(token):
			continue
		var v: Variant = state[key]
		var shown: String = str(int(v)) if v is float and is_equal_approx(float(v), roundf(float(v))) else str(v)
		if shown.is_empty():
			continue
		out = out.replace(token, shown)
	return out


static func _test(fact: Variant, want: Variant) -> bool:
	if want is Dictionary:
		if not (fact is float or fact is int):
			return false
		var w: Dictionary = want
		if (w.get("min") is float or w.get("min") is int) and float(fact) < float(w["min"]):
			return false
		if (w.get("max") is float or w.get("max") is int) and float(fact) > float(w["max"]):
			return false
		return true
	if want is Array:
		for option: Variant in want:
			if _test(fact, option):
				return true
		return false
	if want is bool:
		return fact is bool and bool(fact) == bool(want)
	if want is float or want is int:
		return (fact is float or fact is int) and is_equal_approx(float(fact), float(want))
	return fact is String and str(fact) == str(want)


func _between(lo_key: String, hi_key: String, rng: RandomNumberGenerator) -> float:
	var lo: float = maxf(0.0, knob(lo_key))
	var hi: float = maxf(lo, knob(hi_key))
	return rng.randf_range(lo, hi)
