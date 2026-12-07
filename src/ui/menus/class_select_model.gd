class_name ClassSelectModel
extends RefCounted
## What the class select screen ([ClassSelectScreen]) shows, kept apart
## from any node so it can be tested: one card per class in data order,
## built from the class rules ([PlayerClasses], [Legacy]) and the words in
## balance ui.class_select. It changes no rule
## (design/gdd/veterans-and-classes.md rule 8): it only says what each card
## looks like and what choosing it would do.
##
## A card's state follows the profile's unlock state:
## [br]- [constant State.LOCKED]: not unlocked yet. A dark silhouette with
##   a hint of how to meet them; choosing it is refused.
## [br]- [constant State.NEW_STORY]: unlocked, but the class choice has not
##   opened. Choosing it begins a new story (the caller confirms first).
## [br]- [constant State.SELECTABLE]: may be picked for tonight.
## [br]- [constant State.CURRENT]: tonight's class already.
## [codeblock]
## var model := ClassSelectModel.new(db, Profile.data, db.balance_value("ui", "class_select", {}))
## for card: Dictionary in model.cards():
##     row.add_child(ClassCard.new(card))
## if model.outcome(id) == ClassSelectModel.Outcome.NEW_STORY: ...
## [/codeblock]

## How a card stands for this profile.
enum State { CURRENT, SELECTABLE, NEW_STORY, LOCKED }
## What choosing a card would do.
enum Outcome {
	## Nothing changes: it is tonight's class already.
	KEEP,
	## It becomes tonight's class.
	CHOOSE,
	## A new story begins as this class (after the caller's confirmation).
	NEW_STORY,
	## Refused: the class is locked or unknown.
	LOCKED,
}

## Card frame used when ui.class_select names none for a class.
const DEFAULT_FRAME: String = "common"
## Frame of a locked card (UiKit's disabled card).
const LOCKED_FRAME: String = "disabled"

var _db: GameDb
var _profile: ProfileData
var _cfg: Dictionary
var _classes: PlayerClasses
var _legacy: Legacy


## [param cfg] is balance ui.class_select; missing words fall back to
## plain ones, so a card is never blank.
func _init(db: GameDb, profile: ProfileData, cfg: Variant = null) -> void:
	_db = db
	_profile = profile
	_cfg = cfg if cfg is Dictionary else {}
	_classes = PlayerClasses.new(db, profile)
	_legacy = Legacy.new(db, profile)


## The screen's title: one for the nightly choice, one while a new story is
## still only on offer.
func title() -> String:
	if _legacy.new_story_offered():
		return _word("title_new_story", "Who walks in from the rain?")
	return _word("title", "Who are you tonight?")


## The text of the button that leaves without choosing.
func back_text() -> String:
	return _word("back", "Not yet")


## Every class as a card, in data order (see [method card]).
func cards() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for c: Dictionary in _classes.all():
		out.append(card(str(c["id"])))
	return out


## The state of class [param id]; an unknown id is locked.
func state(id: String) -> State:
	if _db == null or not _db.has_entry(&"classes", id) or not _classes.is_unlocked(id):
		return State.LOCKED
	if not _classes.select_open():
		return State.CURRENT if id == _classes.default_id() else State.NEW_STORY
	return State.CURRENT if id == _classes.selected() else State.SELECTABLE


## What choosing class [param id] would do.
func outcome(id: String) -> Outcome:
	match state(id):
		State.CURRENT:
			return Outcome.KEEP
		State.SELECTABLE:
			return Outcome.CHOOSE
		State.NEW_STORY:
			return Outcome.NEW_STORY
	return Outcome.LOCKED


## The class the screen focuses first: tonight's.
func default_focus() -> String:
	for c: Dictionary in _classes.all():
		if state(str(c["id"])) == State.CURRENT:
			return str(c["id"])
	return _classes.default_id()


## The card for class [param id]:
## [codeblock]
## {"id", "state", "locked", "current", "name", "tagline", "note", "frame",
##  "entity", "flourish", "max_hp", "health",
##  "weapon": {"id", "name"}, "spell": {"id", "name"},
##  "trait": {"name", "text", "icon"}, "accessibility"}
## [/codeblock]
## A locked card keeps its look (entity, for the silhouette) but hides who
## it is: the name and tagline are the locked words and the unlock hint, and
## the kit is empty.
func card(id: String) -> Dictionary:
	var c: Dictionary = _classes.entry(id) if _db != null and _db.has_entry(&"classes", id) else {}
	var words: Dictionary = _card_words(id)
	var st: State = state(id)
	var out: Dictionary = {
		"id": id, "state": st, "locked": st == State.LOCKED, "current": st == State.CURRENT,
		"entity": PlayerClasses.sprite_entity(_db, id) if not c.is_empty() else PlayerClasses.FALLBACK_ENTITY,
		"flourish": str(words.get("flourish", "")),
		"frame": str(words.get("frame", DEFAULT_FRAME)),
		"weapon": {"id": "", "name": ""}, "spell": {"id": "", "name": ""},
		"trait": {"name": "", "text": "", "icon": ""}, "max_hp": 0, "health": "",
	}
	if st == State.LOCKED:
		out["name"] = _word("locked_name", "A Stranger")
		out["tagline"] = str(words.get("unlock_hint", _word("locked_hint", "Not met yet.")))
		out["note"] = _word("locked_note", "Locked")
		out["frame"] = LOCKED_FRAME
		out["flourish"] = ""
		out["accessibility"] = "%s. %s %s" % [out["note"], out["name"], out["tagline"]]
		return out
	out["name"] = str(c.get("name", id))
	out["tagline"] = str(words.get("tagline", c.get("blurb", "")))
	out["note"] = _note(st)
	var weapon_id: String = _classes.starting_weapon(id)
	out["weapon"] = {"id": weapon_id, "name": _item_name(&"weapons", weapon_id, _word("no_weapon", "Bare hands"))}
	var spell_id: String = _classes.starting_spell(id)
	out["spell"] = {"id": spell_id, "name": _item_name(&"spells", spell_id, _word("no_spell", "No spell yet"))}
	out["max_hp"] = _classes.starting_max_hp(id)
	out["health"] = _word("health", "{hp} health").replace("{hp}", str(out["max_hp"]))
	out["trait"] = {
		"name": str(words.get("trait_name", "")),
		"text": trait_text(str(words.get("trait_text", "")), c),
		"icon": str(words.get("trait_icon", "")),
	}
	var said: PackedStringArray = [str(out["name"]), str(out["tagline"]), str(out["weapon"]["name"]),
		str(out["spell"]["name"]), str(out["health"])]
	if not str(out["trait"]["name"]).is_empty():
		said.append("%s: %s" % [out["trait"]["name"], out["trait"]["text"]])
	if not str(out["note"]).is_empty():
		said.append(str(out["note"]))
	out["accessibility"] = ". ".join(said)
	return out


## [param template] with the class's own numbers written in, so the card
## never repeats a number by hand: {stats} is the stat changes ("Wits +2,
## Might -1"), and {<key>} the size of the class's run modifier of that key
## ({kill_mana} gives 5, {spell_cost_pct} gives 15).
static func trait_text(template: String, class_entry: Dictionary) -> String:
	var out: String = template.replace("{stats}", stats_text(class_entry.get("stat_changes", {})))
	for e: Variant in class_entry.get("effects", []):
		if e is Dictionary and str((e as Dictionary).get("type", "")) == "run_modifier":
			var d: Dictionary = e
			out = out.replace("{%s}" % str(d.get("key", "")), str(absi(int(d.get("value", 0)))))
	return out


## Stat changes as words, in the data's order: "Wits +2, Might -1"; "" for none.
static func stats_text(changes: Variant) -> String:
	var parts: PackedStringArray = []
	if changes is Dictionary:
		for stat: Variant in (changes as Dictionary):
			var v: int = int((changes as Dictionary)[stat])
			if v != 0:
				parts.append("%s %s%d" % [str(stat).capitalize(), "+" if v > 0 else "-", absi(v)])
	return ", ".join(parts)


func _note(st: State) -> String:
	match st:
		State.CURRENT:
			return _word("current_note", "Tonight's pick")
		State.NEW_STORY:
			return _word("new_story_note", "Begins a new story")
	return ""


func _item_name(type: StringName, id: String, fallback: String) -> String:
	if id.is_empty() or _db == null or not _db.has_entry(type, id):
		return fallback
	return str(_db.entry(type, id).get("name", id))


func _card_words(id: String) -> Dictionary:
	var all: Variant = _cfg.get("cards", {})
	var mine: Variant = (all as Dictionary).get(id, {}) if all is Dictionary else {}
	return mine if mine is Dictionary else {}


func _word(key: String, fallback: String) -> String:
	var v: Variant = _cfg.get(key)
	return str(v) if v is String and not (v as String).is_empty() else fallback
