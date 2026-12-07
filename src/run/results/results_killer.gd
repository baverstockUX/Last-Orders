class_name ResultsKiller
extends RefCounted
## Who or what the top right card of the run results page shows: the enemy
## that dealt the killing blow ("Felled by ..."), a room hazard, something
## unknown, or the hero after a win or a walk-out. Pure: plain dictionaries
## in, a description out; [ResultsKillerCard] draws it.
##
## The description: [code]{"kind", "caption", "name", "note", "sprite_id",
## "entry"}[/code]. [code]kind[/code] is "boss", "elite", "normal" (an
## enemy), "hazard", "unknown", "victory" or "abandon"; [code]sprite_id[/code]
## is the art folder to show ("" for none); [code]entry[/code] is the enemy's
## data entry (empty unless an enemy).
## [codeblock]
## var who: Dictionary = ResultsKiller.describe(result, db.enemy(killer), words, "newcomer")
## [/codeblock]


## Describes the card for [param result]. [param enemy] is the data entry of
## [code]result.killed_by[/code] (empty when it is not an enemy) and
## [param hero_id] the hero's art id (shown after a win or a walk-out).
static func describe(result: Dictionary, enemy: Dictionary, words: Dictionary, hero_id: String) -> Dictionary:
	var outcome: String = ResultsLedger.outcome_of(result)
	if outcome == "victory":
		return _out("victory", str(words.get("victory_caption", "")), str(words.get("victory_name", "")), "", hero_id, {})
	if outcome == "abandon":
		return _out("abandon", str(words.get("abandon_caption", "")), str(words.get("abandon_name", "")), "", hero_id, {})
	var caption: String = str(words.get("felled_by", ""))
	var killer: String = str(result.get("killed_by", ""))
	if not enemy.is_empty():
		var tier: String = str(enemy.get("tier", "normal"))
		var kind: String = tier if tier in ["boss", "elite"] else "normal"
		var tier_words: Dictionary = words.get("tier", {}) if words.get("tier") is Dictionary else {}
		var name: String = str(enemy.get("display_name", enemy.get("name", killer.capitalize())))
		return _out(kind, caption, name, str(tier_words.get(kind, "")), str(enemy.get("art_id", enemy.get("id", killer))), enemy)
	var hazards: Dictionary = words.get("hazards", {}) if words.get("hazards") is Dictionary else {}
	if killer != "" and hazards.has(killer):
		return _out("hazard", caption, str(hazards[killer]), "", "", {})
	return _out("unknown", caption, str(words.get("unknown_killer", "")), "", "", {})


## "Cellar Grunt" as "a Cellar Grunt"; names that start with "The", "A" or
## "Something" keep their own first word, lower case inside a sentence.
static func with_article(name: String) -> String:
	if name.is_empty():
		return name
	for own: String in ["The ", "A ", "An ", "Something "]:
		if name.begins_with(own) or name.begins_with(own.to_lower()):
			return name
	return ("an " if "AEIOUaeiou".contains(name.left(1)) else "a ") + name


## [param text] with its first letter in upper case (a name that opens a
## sentence).
static func sentence_case(text: String) -> String:
	return text.left(1).to_upper() + text.substr(1)


static func _out(kind: String, caption: String, name: String, note: String, sprite_id: String, entry: Dictionary) -> Dictionary:
	return {"kind": kind, "caption": caption, "name": name, "note": note, "sprite_id": sprite_id, "entry": entry}
