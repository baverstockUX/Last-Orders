class_name VeteranGate
extends RefCounted
## The Veteran Nights gate, which since House Stakes is the board's unlock
## (design/gdd/veterans-and-classes.md rule 2, design/gdd/scorecard/house-stakes.md).
## Open when the story flag [code]runs_started[/code] has reached
## [code]balance.veteran.runs_required[/code] (5) or
## [code]profile.legacy.stories_completed[/code] has reached
## [code]balance.veteran.stories_required[/code] (1). It never closes: a new
## story keeps it open through the legacy block.
##
## An open gate no longer switches Veteran Nights on by itself: it opens the
## House Stakes board ([StakesBoard]), and champions and boss forms are two
## of its wagers. At run start [method Stakes.begin_run] stores the night's
## wagers and sets [code]run.run_flags["veteran"][/code] when either Veteran
## wager is on, so [method run_is_veteran] still answers "was this a Veteran
## night" and a resumed run never changes. [method refresh] also writes the
## story flag [code]veteran_open[/code] so forge unlock conditions can say
## [code]{"flag": "veteran_open", "op": "==", "value": true}[/code].
##
## Debug builds accept the user arg [code]--veteran[/code], which forces the
## gate open and puts the Veteran wagers on (a shortcut; see [Stakes]).
##
## Usage:
## [codeblock]
## var open: bool = VeteranGate.refresh(db, profile)       # after runs_started is counted
## Stakes.begin_run(run, db, options, open)                # writes run_flags.veteran
## if VeteranGate.run_is_veteran(RunState.data): ...
## [/codeblock]

## run_flags key: true when the night has a Veteran wager on (champions or boss forms).
const RUN_FLAG: String = "veteran"
## Story flag set to true once the gate is open.
const STORY_FLAG: String = "veteran_open"
## Debug user argument that forces the gate open.
const DEBUG_ARG: String = "--veteran"


## True when the gate is open for [param profile]. [param flags] optionally
## replaces the profile's flag lookup: a Dictionary of flag values or a
## [code]func(flag: String) -> Variant[/code]. [param force] opens it
## regardless (the debug argument by default).
static func is_open(db: GameDb, profile: ProfileData, flags: Variant = null, force: bool = debug_forced()) -> bool:
	if force:
		return true
	var runs_required: int = db.balance_int("veteran", "runs_required", 5) if db != null else 5
	var stories_required: int = db.balance_int("veteran", "stories_required", 1) if db != null else 1
	var runs: int = int(_flag(profile, flags, "runs_started"))
	if runs >= runs_required:
		return true
	var stories: int = int(profile.legacy.get("stories_completed", 0)) if profile != null else 0
	return stories_required > 0 and stories >= stories_required


## Writes the story flag [constant STORY_FLAG] = true when the gate is open
## and returns whether it is. Never clears the flag. [param set_flag]
## (optional [code]func(flag: String, value: Variant) -> void[/code]) writes
## through the caller (RunFlow emits flag_changed); else the profile is written.
static func refresh(db: GameDb, profile: ProfileData, flags: Variant = null, set_flag: Callable = Callable(), force: bool = debug_forced()) -> bool:
	var open: bool = is_open(db, profile, flags, force)
	if open and profile != null and profile.get_flag(STORY_FLAG, false) != true:
		if set_flag.is_valid():
			set_flag.call(STORY_FLAG, true)
		else:
			profile.set_flag(STORY_FLAG, true)
	return open


## True when [param run] was started with a Veteran wager on (champions or
## boss forms; before House Stakes, with the gate open), or the debug
## argument is given. Null runs are never veteran. For the single rules use
## [method Stakes.champions_on] and [method Stakes.boss_forms_on].
static func run_is_veteran(run: RunData, force: bool = debug_forced()) -> bool:
	if force:
		return true
	return run != null and bool(run.run_flags.get(RUN_FLAG, false))


## True in debug builds launched with [constant DEBUG_ARG] after [code]--[/code].
static func debug_forced() -> bool:
	return OS.is_debug_build() and OS.get_cmdline_user_args().has(DEBUG_ARG)


static func _flag(profile: ProfileData, flags: Variant, flag: String) -> Variant:
	if flags is Dictionary:
		return (flags as Dictionary).get(flag, 0)
	if flags is Callable and (flags as Callable).is_valid():
		var v: Variant = (flags as Callable).call(flag)
		return v if v != null else 0
	if profile == null:
		return 0
	var raw: Variant = profile.get_flag(flag, 0)
	return raw if raw != null else 0
