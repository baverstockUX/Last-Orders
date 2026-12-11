class_name ResultsExtras
extends RefCounted
## Extension point of the night-ends page (design/gdd/scorecard/recap-restart.md,
## "Extension points"). Other systems add short lines to the page (the stakes
## the night was played at, a Gentle Nights mark, the build's name) without
## touching the page itself.
##
## Two ways in, both end in [method collect]:
## [br]1. A hook line in [method _lane_lines] (one line per lane, calling a
## static function in the lane's own folder).
## [br]2. [method register] at run time with a provider Callable.
##
## A provider is
## [code]func(result: Dictionary, db: GameDb, profile: ProfileData) -> Array[/code]
## and returns zero or more lines built with [method line]. [param result] is
## the night's result ([code]RunState.data.last_result[/code], the dictionary
## [code]RunFlow._end_run[/code] builds): read your own keys from it and
## return [code][][/code] when they are missing (old results, the sample
## night). Providers must be pure: they are called once each time the page
## opens and must never write to the profile.
##
## The page shows at most [code]balance.recap.extras.max_lines[/code] lines
## (three), in hook order, as one compact strip under the ledger rows: keep
## each label to two or three words.

## Line tones (the colour the value is written in).
const TONE_PLAIN: String = "plain"
const TONE_GOOD: String = "good"
const TONE_BAD: String = "bad"
const TONE_GOLD: String = "gold"
const TONES: PackedStringArray = [TONE_PLAIN, TONE_GOOD, TONE_BAD, TONE_GOLD]

static var _providers: Array[Callable] = []


## One line for the page. [param label] names it ("Stakes"), [param value]
## is what it says ("Double or nothing", may be ""), [param icon] is a
## [PixelIcon] id or "" for none, [param tone] one of [constant TONES].
static func line(label: String, value: String = "", icon: String = "", tone: String = TONE_PLAIN) -> Dictionary:
	return {"label": label, "value": value, "icon": icon, "tone": tone if TONES.has(tone) else TONE_PLAIN}


## Adds a provider (see the class notes for its signature). Registering the
## same Callable twice keeps one.
static func register(provider: Callable) -> void:
	if provider.is_valid() and not _providers.has(provider):
		_providers.append(provider)


## Removes a provider added with [method register].
static func unregister(provider: Callable) -> void:
	_providers.erase(provider)


## Removes every registered provider (tests).
static func clear() -> void:
	_providers.clear()


## Every extra line for this night: the lanes' hook lines first, then the
## registered providers, in order. Entries that are not well formed lines
## are dropped, so a provider can never break the page.
static func collect(result: Dictionary, db: GameDb, profile: ProfileData) -> Array[Dictionary]:
	var raw: Array = []
	_lane_lines(result, db, profile, raw)
	for provider: Callable in _providers:
		if not provider.is_valid():
			continue
		var got: Variant = provider.call(result, db, profile)
		if got is Array:
			raw.append_array(got as Array)
		elif got is Dictionary:
			raw.append(got)
	var out: Array[Dictionary] = []
	for entry: Variant in raw:
		if entry is Dictionary and str((entry as Dictionary).get("label", "")) != "":
			var d: Dictionary = entry
			out.append(line(str(d["label"]), str(d.get("value", "")), str(d.get("icon", "")), str(d.get("tone", TONE_PLAIN))))
	return out


# Hook lines: ONE line per lane below the marker, each appending that lane's
# lines (an Array of ResultsExtras.line(...) dictionaries, or [] for none):
#     out.append_array(MyLaneResults.lines(result, db, profile))  # [lane:my-lane]
static func _lane_lines(result: Dictionary, db: GameDb, profile: ProfileData, out: Array) -> void:
	# --- lane hook lines start (never remove a line marked # [lane:...]) ---
	out.append_array(GentleNightsResults.results_lines(result, db, profile))  # [lane:gentle-nights]
	out.append_array(StakesResults.results_lines(result, db, profile))  # [lane:house-stakes]
	out.append_array(PowerReadout.results_lines(result, db, profile))  # [lane:builds]
	# --- lane hook lines end ---
	pass
