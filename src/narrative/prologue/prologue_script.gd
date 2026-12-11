class_name PrologueScript
extends RefCounted
## The opening story's script and timing, read from
## [code]balance.prologue[/code] (data/balance/prologue.json;
## design/gdd/opening-story.md, The script and Formulas). Pure: no nodes,
## unit-tested.
##
## Usage:
## [codeblock]
## var s := PrologueScript.new(GameData.db.balance("prologue"))
## for scene: Dictionary in s.scenes():
##     for c: Dictionary in s.captions(scene):
##         var hold: float = s.hold_s(str(c["text"]))
## [/codeblock]

## Scene kinds.
const LEDGER: String = "ledger"
const STILL: String = "still"
const ROAD: String = "road"
const ARRIVAL: String = "arrival"
const DOOR: String = "door"
## Longest caption, in characters (acceptance criterion 4).
const MAX_CHARS: int = 140

var cfg: Dictionary = {}


func _init(p_cfg: Dictionary) -> void:
	cfg = p_cfg if p_cfg != null else {}


## The scenes in order (Page0 to Page6).
func scenes() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var raw: Variant = cfg.get("scenes", [])
	if raw is Array:
		for s: Variant in raw:
			if s is Dictionary:
				out.append(s)
	return out


## A scene's captions in order.
static func captions(scene: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var raw: Variant = scene.get("captions", [])
	if raw is Array:
		for c: Variant in raw:
			if c is Dictionary:
				out.append(c)
	return out


## A tuning number, or [param fallback].
func num(key: String, fallback: float) -> float:
	var v: Variant = cfg.get(key, fallback)
	return float(v) if (v is float or v is int) else fallback


## A player-facing word from the "words" block, or [param fallback].
func word(key: String, fallback: String) -> String:
	var w: Variant = cfg.get("words", {})
	return str((w as Dictionary).get(key, fallback)) if w is Dictionary else fallback


## Seconds to type [param text] at type_cps.
func type_s(text: String) -> float:
	return float(text.length()) / maxf(1.0, num("type_cps", 40.0))


## Seconds a caption holds after it has typed: max(min_hold_s, chars /
## read_cps), or the caption's own hold_s when [param caption] sets one.
func hold_s(text: String, caption: Dictionary = {}) -> float:
	if caption.has("hold_s"):
		return float(caption["hold_s"])
	return maxf(num("min_hold_s", 2.0), float(text.length()) / maxf(1.0, num("read_cps", 16.0)))


## Number of sentences in [param text] (ends of ., ! or ?, outside the
## closing quote).
static func sentence_count(text: String) -> int:
	var t: String = text.strip_edges().replace("\"", "")
	var n: int = 0
	for i: int in t.length():
		var ch: String = t[i]
		if ch in [".", "!", "?"] and (i == t.length() - 1 or t[i + 1] == " "):
			n += 1
	return maxi(n, 1)


## Content rule breaks for every caption: "<scene>#<n>: <problem>". Empty
## when all captions are under [constant MAX_CHARS], one to three
## sentences and free of em dashes and double dashes (criterion 4).
func problems() -> PackedStringArray:
	var out := PackedStringArray()
	for s: Dictionary in scenes():
		var i: int = 0
		for c: Dictionary in captions(s):
			var t: String = str(c.get("text", ""))
			var at: String = "%s#%d" % [str(s.get("id", "?")), i]
			if t.strip_edges().is_empty():
				out.append(at + ": empty")
			if t.length() >= MAX_CHARS:
				out.append(at + ": %d characters" % t.length())
			var n: int = sentence_count(t)
			if n > 3:
				out.append(at + ": %d sentences" % n)
			if t.contains("—") or t.contains("--") or t.contains("–"):
				out.append(at + ": dash")
			i += 1
	return out
