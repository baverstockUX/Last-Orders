class_name QuickRestart
extends RefCounted
## Last night's optional choices carried into Straight Back Down
## (design/gdd/scorecard/recap-restart.md, "Extension points" 3): the stakes
## the house was played at and the keepsake carried, when those systems are
## in the build. [StraightBackDown] calls [method carry_over] while it builds
## the [method RunFlow.start_run] options, so the quick route starts the same
## night the cellar door would have started with the same choices.
##
## Each system adds ONE hook line to [method carry_over] that sets its own
## option from its own profile field. Until it does, the option is read
## defensively from the likely field names ([constant STAKES_KEYS],
## [constant KEEPSAKE_KEYS]), and left out when none exists, which is what
## the tavern route does when the player chooses nothing.

## Option keys (the names the owning lanes read in start_run).
const OPT_STAKES: String = "stakes"
const OPT_KEEPSAKE: String = "keepsake_id"
## Places a last choice may live, most specific first: a key of
## [member ProfileData.tavern], then a property of the profile itself.
const STAKES_KEYS: PackedStringArray = ["last_stakes", "stakes"]
const KEEPSAKE_KEYS: PackedStringArray = ["last_keepsake_id", "keepsake_id", "last_keepsake", "keepsake"]


## Writes last night's optional choices into [param options]. A hook line
## (or the cellar door's own options) that already set a key to a real value
## wins over the defensive read; null, "" and an empty container count as
## unset, so a fresh visit's "nothing chosen yet" never hides last night's
## choice.
static func carry_over(profile: ProfileData, db: GameDb, options: Dictionary) -> void:
	# --- lane hook lines start (never remove a line marked # [lane:...]) ---
	# --- lane hook lines end ---
	if profile == null or db == null:
		return
	# The owning systems' own records, read the way the cellar door reads them.
	if _unset(options.get(OPT_KEEPSAKE)) and not BondBook.chosen_on(profile).is_empty():
		options[OPT_KEEPSAKE] = BondBook.chosen_on(profile)
	if _unset(options.get(OPT_STAKES)):
		var board := StakesBoard.new(db, profile)
		var chalked: Dictionary = board.chosen() if board.is_open() else {}
		if not chalked.is_empty():
			options[OPT_STAKES] = chalked
	if _unset(options.get(OPT_STAKES)):
		var stakes: Variant = last_choice(profile, STAKES_KEYS)
		if stakes != null:
			options[OPT_STAKES] = stakes
	if _unset(options.get(OPT_KEEPSAKE)):
		var keepsake: Variant = last_choice(profile, KEEPSAKE_KEYS)
		if keepsake != null and str(keepsake) != "":
			options[OPT_KEEPSAKE] = str(keepsake)


## The first of [param keys] found in [member ProfileData.tavern] or as a
## property of [param profile], or null. Containers are copied, so the
## options never alias the profile.
static func last_choice(profile: ProfileData, keys: PackedStringArray) -> Variant:
	if profile == null:
		return null
	for key: String in keys:
		if profile.tavern.has(key) and profile.tavern[key] != null:
			return _copy(profile.tavern[key])
	for key: String in keys:
		if key in profile and profile.get(key) != null:
			return _copy(profile.get(key))
	return null


static func _unset(value: Variant) -> bool:
	if value == null:
		return true
	if value is String or value is StringName:
		return str(value).is_empty()
	if value is Dictionary:
		return (value as Dictionary).is_empty()
	if value is Array:
		return (value as Array).is_empty()
	return false


static func _copy(value: Variant) -> Variant:
	if value is Dictionary:
		return (value as Dictionary).duplicate(true)
	if value is Array:
		return (value as Array).duplicate(true)
	return value
