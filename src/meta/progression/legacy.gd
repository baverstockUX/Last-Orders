class_name Legacy
extends RefCounted
## What outlives a story (design/gdd/veterans-and-classes.md rules 2 and 8):
## counting a finished story, unlocking the classes it earns, the one-time
## reveal cards, and beginning a new story.
##
## State lives in [member ProfileData.legacy]:
## [codeblock]
## {"classes_unlocked": ["hedge_witch"], "stories_completed": 1,
##  "class_select_open": false, "veteran_seen": true, "class_reveal_pending": "hedge_witch"}
## [/codeblock]
## The story flag [code]story_counted[/code] marks this story's Final Hand as
## counted, so retries, the results screen and the tavern can all call
## [method record_story_end] safely; a new story clears it with every other flag.
##
## Usage:
## [codeblock]
## var legacy := Legacy.new(db, Profile.data, flags)
## var newly: Array[String] = legacy.record_story_end()   # ending, results, tavern
## if legacy.new_story_offered(): menu.add(legacy.offer_text())
## legacy.begin_new_story(legacy.offered_class())
## [/codeblock]

const STORIES_COMPLETED: String = "stories_completed"
const VETERAN_SEEN: String = "veteran_seen"
const REVEAL_PENDING: String = "class_reveal_pending"
## Story flag: this story's Final Hand is already counted.
const COUNTED_FLAG: String = "story_counted"
## Story flag the class row and a new story write (dialogue conditions).
const CLASS_FLAG: String = "hero_class"
## The unlock rule a Final Hand satisfies (classes.json "unlock").
const UNLOCK_FINAL_HAND: String = "final_hand"

var _db: GameDb
var _profile: ProfileData
var _flags: FlagStore


func _init(db: GameDb, profile: ProfileData, flags: FlagStore = null) -> void:
	_db = db
	_profile = profile
	_flags = flags if flags != null else FlagStore.new(profile, db)


# ---------------------------------------------------------------- story end

## When [code]final_hand_won[/code] is true and this story is not yet
## counted: adds 1 to legacy.stories_completed, unlocks every "final_hand"
## class not yet unlocked and marks the first of them for the reveal card.
## Returns the class ids unlocked by this call (empty when nothing changed).
func record_story_end() -> Array[String]:
	var newly: Array[String] = []
	if not _flag_bool("final_hand_won") or _flag_bool(COUNTED_FLAG):
		return newly
	_set_flag(COUNTED_FLAG, true)
	_profile.legacy[STORIES_COMPLETED] = int(_profile.legacy.get(STORIES_COMPLETED, 0)) + 1
	var have: Array = _unlocked_list()
	for c: Dictionary in PlayerClasses.new(_db, _profile).all():
		var id: String = str(c["id"])
		if str(c.get("unlock", "")) == UNLOCK_FINAL_HAND and not have.has(id):
			have.append(id)
			newly.append(id)
	_profile.legacy[PlayerClasses.LEGACY_UNLOCKED] = have
	if not newly.is_empty():
		_profile.legacy[REVEAL_PENDING] = newly[0]
	return newly


## Finished stories (legacy.stories_completed).
func stories_completed() -> int:
	return int(_profile.legacy.get(STORIES_COMPLETED, 0))


## The class whose reveal card has not been shown yet, or "".
func pending_reveal() -> String:
	return str(_profile.legacy.get(REVEAL_PENDING, ""))


## The class reveal card was shown.
func clear_reveal() -> void:
	_profile.legacy.erase(REVEAL_PENDING)


# ---------------------------------------------------------------- veteran

## True on the first tavern visit with the Veteran Nights gate open:
## the reveal card has not been shown yet.
func veteran_reveal_due() -> bool:
	return not bool(_profile.legacy.get(VETERAN_SEEN, false)) and VeteranGate.is_open(_db, _profile)


## The Veteran reveal card was shown (never shows again, even in a new story).
func mark_veteran_seen() -> void:
	_profile.legacy[VETERAN_SEEN] = true


# ---------------------------------------------------------------- new story

## True while a class beyond the default is unlocked but the class choice
## has not opened: the tavern and the title menu offer a new story.
func new_story_offered() -> bool:
	return not offered_class().is_empty()


## The class a new story would start as (the first unlocked non-default
## class), or "" when no new story is on offer.
func offered_class() -> String:
	var classes := PlayerClasses.new(_db, _profile)
	if classes.select_open():
		return ""
	var default_id: String = classes.default_id()
	for id: String in classes.unlocked():
		if id != default_id:
			return id
	return ""


## Starts the story again as [param class_id]: [method ProfileData.reset]
## (Embers, forge, unlocks, Tales, flags, stats, dialogue history, tavern and
## Fortune state) keeping legacy, settings and first-night tips; opens the
## class choice, keeps the Veteran gate open (veteran_open), and selects the
## class for the first night. The caller saves, clears any run in progress
## and routes to the tavern.
func begin_new_story(class_id: String) -> void:
	var keep_settings: Dictionary = _profile.settings.duplicate(true)
	var keep_onboarding: Dictionary = _profile.onboarding.duplicate(true)
	var keep_legacy: Dictionary = _profile.legacy.duplicate(true)
	_profile.reset()
	_profile.settings = keep_settings
	_profile.onboarding = keep_onboarding
	_profile.legacy = keep_legacy
	_profile.legacy[PlayerClasses.LEGACY_SELECT_OPEN] = true
	# Counted at the ending; a save from before the legacy block may not have been.
	_profile.legacy[STORIES_COMPLETED] = maxi(1, stories_completed())
	_profile.legacy.erase(REVEAL_PENDING)
	if not _unlocked_list().has(class_id) and PlayerClasses.new(_db, _profile).entry(class_id).get("id", "") == class_id:
		var have: Array = _unlocked_list()
		have.append(class_id)
		_profile.legacy[PlayerClasses.LEGACY_UNLOCKED] = have
	VeteranGate.refresh(_db, _profile, null, _set_flag, false)
	_profile.tavern[PlayerClasses.TAVERN_KEY] = class_id
	_set_flag(CLASS_FLAG, class_id)
	_profile.embers_changed.emit(_profile.embers)


# ---------------------------------------------------------------- words

## A legacy text from balance.meta.legacy ([param path] such as
## "new_story.question"), with {class} replaced by [param class_id]'s name
## ("The Hedge Witch") and {the_class} by the same mid-sentence ("the Hedge Witch").
func text(path: String, class_id: String = "", fallback: String = "") -> String:
	var raw: String = _db.balance_string("meta", "legacy." + path, fallback) if _db != null else fallback
	var name: String = str(PlayerClasses.new(_db, _profile).entry(class_id).get("name", "")) if not class_id.is_empty() else ""
	var mid: String = "the " + name.substr(4) if name.begins_with("The ") else name
	return raw.replace("{the_class}", mid).replace("{class}", name)


func _unlocked_list() -> Array:
	var v: Variant = _profile.legacy.get(PlayerClasses.LEGACY_UNLOCKED)
	return (v as Array).duplicate() if v is Array else []


func _flag_bool(flag: String) -> bool:
	return _profile.get_flag(flag, false) == true


func _set_flag(flag: String, value: Variant) -> void:
	if _flags != null and _flags.is_registered(flag):
		_flags.set_value(flag, value)
	else:
		_profile.set_flag(flag, value)
