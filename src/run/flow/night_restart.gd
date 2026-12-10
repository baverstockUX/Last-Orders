class_name NightRestart
extends RefCounted
## Restart night (design/gdd/run-restart.md): ends the night underway as if
## the Newcomer fell (outcome abandon: Embers banked, story flags written,
## the Ledger told) and starts a fresh night at once with Straight Back
## Down's own steps ([StraightBackDown]), so the die, the Tale and the
## stakes follow the same rules as the cellar door. Meta progress is never
## touched: only the run is wiped.
##
## The pause menu calls [method restart] after its confirmation; the title
## calls [method end_for_new_night] before New night over a saved night.
## [codeblock]
## var nr := NightRestart.new(GameData.db, Profile.data, GameData.effects)
## if nr.offered(RunState.data):
##     var night: Dictionary = nr.restart(RunState.flow, RunState.data, Rng.streams.cosmetic(), Rng.streams)
##     SceneRouter.go(&"run_map" if not night.is_empty() else &"tavern")
## [/codeblock]

var _db: GameDb
var _profile: ProfileData
var _effects: EffectRegistry
var _flags: FlagStore


func _init(db: GameDb, profile: ProfileData, effects: EffectRegistry, flags: FlagStore = null) -> void:
	_db = db
	_profile = profile
	_effects = effects
	_flags = flags if flags != null else FlagStore.new(profile, db)


## True when [param run] is a night underway that Restart night can replace
## with a fresh one straight away: a background was chosen (the first
## tavern visit is never skipped) and the story has not ended.
func offered(run: RunData) -> bool:
	if run == null or run.run_id <= 0 or run.status != RunData.STATUS_ACTIVE:
		return false
	if _flags.get_string("background").is_empty():
		return false
	return not _flags.get_bool("final_hand_won")


## Ends the night underway quietly, then starts the next one. Returns
## [StraightBackDown]'s night description ("plate", "label", "tale_id",
## "fortune", "started"), or {} when no fresh night could start (the
## caller then sends the Newcomer to the tavern; the old night is still
## ended and banked).
func restart(flow: RunFlow, run: RunData, seed_source: RandomNumberGenerator, run_streams: RngStreams) -> Dictionary:
	if flow == null or not offered(run):
		return {}
	flow.end_quietly()
	var ended: RunData = flow.env.run() if flow.env != null else run
	return StraightBackDown.new(_db, _profile, _effects, _flags).start(flow, ended, seed_source, run_streams)


## New night over a saved night: ends it quietly so the tavern settles it
## on arrival (no silent overwrite at the cellar door). Returns true when
## a night was ended.
static func end_for_new_night(flow: RunFlow, run: RunData) -> bool:
	if flow == null or run == null or run.run_id <= 0 or run.status != RunData.STATUS_ACTIVE:
		return false
	flow.end_quietly()
	return true
