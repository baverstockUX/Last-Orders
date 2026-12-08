class_name StraightBackDown
extends RefCounted
## Straight Back Down: the next night straight from the night-ends page
## (design/gdd/scorecard/recap-restart.md, "Straight Back Down"). One press
## does what the tavern visit does, with the same functions and in the same
## order, minus the walking and the talking:
## [br]1. Settles the night as the tavern's arrival does: banks a run saved
## as ended ([method RunFlow.credit_if_ended]), writes the story flags
## ([method StoryRecorder.record_run_end], idempotent per run) and counts a
## finished story ([method Legacy.record_story_end]).
## [br]2. Opens the next visit ([method TavernDirector.ensure_visit]): the
## seed, the Tale offer, Pip's item. Queued tavern scenes are untouched and
## wait for the next real visit.
## [br]3. Keeps last night's Tale when it is still a valid, unlocked Tale,
## else takes the first of tonight's offer (the draw the tavern would show).
## [br]4. Throws Ysolde's die once ([method FortuneSession.roll], the same
## die, streams, pity and forge bonus as the table) and lets it stand.
## [br]5. Opens the cellar door ([method TavernDirector.descend]), carries
## last night's stakes and keepsake ([method QuickRestart.carry_over]), then
## [method MetaRunStart.flow_options], [method RunFlow.start_run] and
## [method MetaRunStart.apply_extras], exactly as the cellar door does.
##
## The caller (the results page) saves and routes to the map.
## [codeblock]
## var sbd := StraightBackDown.new(GameData.db, Profile.data, GameData.effects)
## if sbd.available(RunState.data):
##     var night: Dictionary = sbd.start(RunState.flow, RunState.data, Rng.streams.cosmetic(), Rng.streams)
##     show(night["plate"], night["label"])
## [/codeblock]

## Profile flag: true when the last night was started with Straight Back
## Down, false when through the cellar door (the bonds lane reads it).
const FLAG_QUICK: String = "last_start_was_quick"
## start_run option marking a quick start.
const OPT_QUICK: String = "quick"

var _db: GameDb
var _profile: ProfileData
var _flags: FlagStore
var _effects: EffectRegistry


func _init(db: GameDb, profile: ProfileData, effects: EffectRegistry, flags: FlagStore = null) -> void:
	_db = db
	_profile = profile
	_effects = effects
	_flags = flags if flags != null else FlagStore.new(profile, db)


## Writes [constant FLAG_QUICK] for a night starting with [param options]
## (RunFlow.start_run calls it; a missing option is the cellar door).
static func stamp_start(profile: ProfileData, options: Dictionary) -> void:
	if profile != null:
		profile.set_flag(FLAG_QUICK, bool(options.get(OPT_QUICK, false)))


## True when the last night began with Straight Back Down (false for old saves).
static func was_quick(profile: ProfileData) -> bool:
	return profile != null and bool(profile.get_flag(FLAG_QUICK, false))


## True for a fresh press of a key, a pad button, a mouse button or a touch:
## the presses that skip a wait which carries nothing new.
static func is_press(event: InputEvent) -> bool:
	if event == null or event.is_echo():
		return false
	if event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton or event is InputEventScreenTouch:
		return event.is_pressed()
	return false


## The tavern's skippable waits (the cellar door fade, the Fortune die's
## tumble): on a press, finishes [param target] at once and returns true.
## [param target] is a running [Tween] (stepped to its end, so its last
## callback runs) or anything with [code]skip_tumble()[/code]; anything
## else, a freed one or a non-press does nothing and returns false.
static func skip_wait(target: Variant, event: InputEvent) -> bool:
	if not is_press(event) or target == null or not is_instance_valid(target):
		return false
	if target is Tween:
		var tw: Tween = target
		if not (tw.is_valid() and tw.is_running()):
			return false
		tw.custom_step(1.0e6)
		return true
	if target is Object and (target as Object).has_method(&"skip_tumble"):
		(target as Object).call(&"skip_tumble")
		return true
	return false


## True when Straight Back Down may start the next night after [param run]:
## the run has ended, a background was chosen once (the tavern's first
## visit is never skipped), and the story has not just ended (the tavern
## asks about a new story then).
func available(run: RunData) -> bool:
	if run == null or run.run_id <= 0 or run.status != RunData.STATUS_ENDED:
		return false
	if _flags.get_string("background").is_empty():
		return false
	if _flags.get_bool("final_hand_won"):
		return false
	return true


## Step 1: what the tavern's arrival does with the night that ended
## (tavern_view.gd [code]_record_last_run[/code]). Safe to call twice.
func settle_night(flow: RunFlow, run: RunData) -> void:
	if flow != null:
		flow.credit_if_ended()
	if run != null and run.run_id > 0 and run.status == RunData.STATUS_ENDED:
		var result: Dictionary = run.last_result
		var outcome: String = str(result.get("outcome", "death"))
		var killer: String = str(run.run_stats.get("killed_by", ""))
		var info: Dictionary = {"flow_recorded": true, "tale_completed": bool(result.get("tale_completed", false)),
			"tale_first": bool(result.get("first_tale_completion", false))}
		StoryRecorder.new(_db, _flags, _profile, _effects).record_run_end(run, outcome, killer, info)
	Legacy.new(_db, _profile, _flags).record_story_end()


## The Tale for the quick night: [param last_tale] when it still exists and
## is unlocked, else the first of [param offer], else "".
func tale_for(last_tale: String, offer: Array) -> String:
	if last_tale != "" and _db.has_entry(&"tales", last_tale) and TaleCatalogue.new(_db).is_unlocked(_db.tale(last_tale), _flags):
		return last_tale
	return str(offer[0]) if not offer.is_empty() else ""


## Steps 2 to 5 up to the cellar door: opens the visit with
## [param seed_source] (cosmetic generator, as the tavern), sets the Tale,
## throws the die and descends. Returns
## [code]{"options", "tale_id", "fortune", "plate", "label"}[/code], or {}
## when the door would not open.
func prepare(last_tale: String, seed_source: RandomNumberGenerator) -> Dictionary:
	var director := TavernDirector.new(_db, _profile, _flags)
	director.ensure_visit(seed_source)
	var tale: String = tale_for(last_tale, director.offer())
	if tale == "":
		return {}
	_profile.tavern[TavernDirector.TALE] = tale
	var d20 := D20.new(director.streams())
	if _db.balance_sections().has("d20"):
		d20.configure(_db.balance("d20"))
	var fortune := FortuneSession.new(_db, _profile.fortune, d20, Forge.new(_db, _profile, _flags, _effects).fortune_bonus(),
		_db.balance_int("meta", "fortune.luck_start", 1), _flags)
	var rolled: Dictionary = fortune.roll()
	var plate: String = fortune.plate_text(rolled)
	var options: Dictionary = director.descend(fortune)
	if options.is_empty():
		return {}
	QuickRestart.carry_over(_profile, _db, options)
	options[OPT_QUICK] = true
	var band: Dictionary = FortuneTable.new(_db).band(int(rolled.get("row", 0)))
	return {"options": options, "tale_id": tale, "fortune": rolled, "plate": plate, "label": str(band.get("label", ""))}


## The cellar door's own start: flow options, start_run, apply_extras.
## Returns the options start_run was given.
func launch(flow: RunFlow, run_streams: RngStreams, options: Dictionary) -> Dictionary:
	var meta := MetaRunStart.new(_db, _profile, _flags, _effects)
	var opts: Dictionary = meta.flow_options(options)
	flow.start_run(opts)
	meta.apply_extras(flow.env.run() if flow.env != null else null, opts, run_streams)
	return opts


## The whole press: [method settle_night], [method prepare],
## [method launch]. Returns [method prepare]'s description (with
## "started": true), or {} when the night could not start.
func start(flow: RunFlow, run: RunData, seed_source: RandomNumberGenerator, run_streams: RngStreams) -> Dictionary:
	if not available(run):
		return {}
	var last_tale: String = run.tale_id
	settle_night(flow, run)
	var night: Dictionary = prepare(last_tale, seed_source)
	if night.is_empty():
		return {}
	launch(flow, run_streams, night["options"])
	night["started"] = true
	return night
