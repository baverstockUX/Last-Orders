class_name FeatTracker
extends RefCounted
## Decides which feats an event completes (design/gdd/feats.md, Detailed
## Rules). Pure: it reads the definitions and writes progress and completion
## through the [FeatBook] it is given, nothing else.
##
## An event is a name ("room_cleared", "node_completed", "boss_killed",
## "run_ended") and a flat Dictionary of facts. A feat listens to one event
## (params.event) and passes when every params.when condition holds:
## [codeblock]
## {"key": "hits_taken", "op": "==", "value": 0}
## {"key": "kind", "op": "in", "value": ["fight", "elite"]}
## [/codeblock]
## A fact that is missing fails every operator except "!=".
##
## Usage:
## [codeblock]
## var tracker := FeatTracker.new(FeatBook.new(config, profile.feats))
## var fresh: Array[String] = tracker.observe("room_cleared", {"kind": "fight", "hits_taken": 0})
## [/codeblock]

var _book: FeatBook


func _init(book: FeatBook) -> void:
	_book = book


## Feeds one event through every open feat. Returns the ids completed by it,
## in data order. Done feats never change again.
func observe(event: String, facts: Dictionary) -> Array[String]:
	var fresh: Array[String] = []
	for d: Dictionary in _book.defs():
		var id: String = str(d["id"])
		if _book.is_done(id):
			continue
		var p: Dictionary = _book.params(id)
		if str(p.get("event", "")) != event:
			continue
		var when: Variant = p.get("when", [])
		if not matches(when if when is Array else [], facts):
			continue
		if _advance(id, str(d.get("type", FeatBook.TYPE_ONCE)), p, facts):
			_book.mark_done(id)
			fresh.append(id)
	return fresh


## True when every condition in [param when] holds for [param facts].
## An empty list passes; a malformed condition fails.
static func matches(when: Array, facts: Dictionary) -> bool:
	for c: Variant in when:
		if not (c is Dictionary) or not _passes(c, facts):
			return false
	return true


static func _passes(c: Dictionary, facts: Dictionary) -> bool:
	var op: String = str(c.get("op", "=="))
	var actual: Variant = facts.get(str(c.get("key", "")))
	var expected: Variant = c.get("value")
	if op == "in":
		if not (expected is Array):
			return false
		for e: Variant in expected:
			if ConditionEvaluator.compare(actual, "==", e):
				return true
		return false
	if not ConditionEvaluator.OPS.has(op):
		return false
	return ConditionEvaluator.compare(actual, op, expected)


# Moves a matching feat on; true when it is now complete.
func _advance(id: String, type: String, p: Dictionary, facts: Dictionary) -> bool:
	match type:
		FeatBook.TYPE_COUNT:
			var step: int = 1
			if p.has("add"):
				var v: Variant = facts.get(str(p["add"]), 0)
				step = maxi(int(v), 0) if v is int or v is float else 0
			var raw: Variant = _book.raw_progress(id)
			var have: int = (int(raw) if raw is int or raw is float else 0) + step
			_book.set_progress(id, have)
			return have >= _book.target(id)
		FeatBook.TYPE_DISTINCT:
			var value: String = str(facts.get(str(p.get("key", "")), ""))
			if value.is_empty():
				return false
			var of: Variant = p.get("of", [])
			if of is Array and not (of as Array).is_empty() and not (of as Array).has(value):
				return false
			var stored: Variant = _book.raw_progress(id)
			var seen: Array = (stored as Array) if stored is Array else []
			if not seen.has(value):
				seen.append(value)
			_book.set_progress(id, seen)
			return seen.size() >= _book.target(id)
	return true
