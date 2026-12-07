class_name GentleNights
extends RefCounted
## Gentle Nights across a night and the profile (design/gdd/scorecard/
## gentle-nights.md): the run-start and run-end hooks RunFlow calls, the
## Steadying fall count, the early-death streak behind Mara's offer, the
## "earned on a Gentle Night" note on feats and the master switch. Static and
## stateless: everything lives in the run, the profile and the data, which
## come in as arguments.
##
## Nothing here ever blocks a reward. A Gentle Night is only noted:
## run.run_flags["gentle_night"], result["gentle_night"] and
## profile.feats["gentle"].
## [codeblock]
## GentleNights.on_run_start(run, profile, db)                      # RunFlow.start_run
## result["gentle_night"] = GentleNights.on_run_end(run, profile, db, outcome)
## GentleNights.mark_feats(run, profile, fresh_ids)                  # FeatService
## [/codeblock]

## run_flags key: true when any help was on at any point of the night.
const RUN_FLAG: String = "gentle_night"
## result key stamped by [method on_run_end].
const RESULT_KEY: String = "gentle_night"
## profile.feats key: ids of feats earned on a Gentle Night.
const FEATS_KEY: String = "gentle"
## Profile record keys.
const DEATH_STREAK: String = "death_streak"
const OFFER: String = "offer"
const OFFER_ACCEPTED: String = "accepted"
const OFFER_DECLINED: String = "declined"

const OUTCOME_DEATH: String = "death"
const OUTCOME_VICTORY: String = "victory"


## The balance.assist section of [param db] ({} when absent).
static func cfg_of(db: GameDb) -> Dictionary:
	return db.balance("assist") if db != null and db.balance_sections().has("assist") else {}


## The [Assist] for [param profile] and [param db].
static func assist_for(profile: ProfileData, db: GameDb) -> Assist:
	return Assist.new(profile.effective_settings(), profile.assist, cfg_of(db))


## A new night starts: adds the extra starting Luck (capped at
## balance.luck.luck_max) and notes whether help is on. Returns the Luck added.
static func on_run_start(run: RunData, profile: ProfileData, db: GameDb) -> int:
	if run == null or profile == null:
		return 0
	var a: Assist = assist_for(profile, db)
	run.run_flags[RUN_FLAG] = a.is_on()
	var cap: int = db.balance_int("luck", "luck_max", 3) if db != null and db.balance_sections().has("luck") else 3
	var before: int = run.luck
	run.luck = clampi(run.luck + a.starting_luck(), 0, maxi(cap, run.luck))
	return run.luck - before


## Help was switched on mid-night: the night becomes a Gentle Night (it never
## turns back, so the note stays honest). Call after an assist setting changes.
static func note_settings(run: RunData, profile: ProfileData, db: GameDb) -> void:
	if run == null or profile == null or not run.is_active():
		return
	if assist_for(profile, db).is_on():
		run.run_flags[RUN_FLAG] = true


## True when [param run] is (or was) a Gentle Night.
static func is_gentle(run: RunData) -> bool:
	return run != null and bool(run.run_flags.get(RUN_FLAG, false))


## The night ended with [param outcome] ("death", "victory", "abandon"):
## counts a Steadying fall, updates the early-death streak and returns the
## result stamp (true on a Gentle Night). Writes only the profile's assist
## record; hands, Embers, the Ledger and unlocks are untouched.
static func on_run_end(run: RunData, profile: ProfileData, db: GameDb, outcome: Variant) -> bool:
	if run == null or profile == null:
		return false
	var a: Assist = assist_for(profile, db)
	var help: bool = a.is_on()
	if help:
		run.run_flags[RUN_FLAG] = true
	var o: String = str(outcome)
	if o == OUTCOME_DEATH and bool(profile.effective_settings().get(Assist.KEY_STEADYING, false)):
		profile.assist[Assist.STEADYING_FALLS] = int(profile.assist.get(Assist.STEADYING_FALLS, 0)) + 1
	GentleOffer.record(profile.assist, a.settings_config(), o, run.act, help)
	return is_gentle(run)


## Notes [param ids] (feats just completed) as earned on a Gentle Night
## when [param run] is one. They count and pay exactly as any other.
static func mark_feats(run: RunData, profile: ProfileData, ids: Array) -> void:
	if not is_gentle(run) or profile == null or ids.is_empty():
		return
	var list: Array = profile.feats.get(FEATS_KEY, []) if profile.feats.get(FEATS_KEY) is Array else []
	for id: Variant in ids:
		if not list.has(str(id)):
			list.append(str(id))
	profile.feats[FEATS_KEY] = list


## True when feat [param id] was earned on a Gentle Night (Mara's tab can
## show [code]text.feat_mark[/code] beside it).
static func feat_was_gentle(profile: ProfileData, id: String) -> bool:
	return profile != null and profile.feats.get(FEATS_KEY) is Array and (profile.feats[FEATS_KEY] as Array).has(id)


## The words Mara's tab shows beside a feat earned on a Gentle Night
## ([code]text.feat_mark[/code]), or "" when [param profile] earned
## [param id] on an ordinary night.
static func feat_mark(profile: ProfileData, db: GameDb, id: String) -> String:
	if not feat_was_gentle(profile, id):
		return ""
	var t: Variant = cfg_of(db).get("text", {})
	return str((t as Dictionary).get("feat_mark", "")) if t is Dictionary else ""


## Turns the master switch on (the preset) or off (everything neutral) in
## [param profile]'s settings. Returns the keys written.
static func set_master(profile: ProfileData, db: GameDb, on: bool) -> PackedStringArray:
	var out := PackedStringArray()
	var vals: Dictionary = Assist.master_values(cfg_of(db), on)
	for k: String in Assist.KEYS:
		profile.set_setting(k, vals[k])
		out.append(k)
	return out


## Starts Steadying afresh (0 falls).
static func reset_steadying(profile: ProfileData) -> void:
	profile.assist[Assist.STEADYING_FALLS] = 0
