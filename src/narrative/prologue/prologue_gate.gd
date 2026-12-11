class_name PrologueGate
extends RefCounted
## When the opening story plays, and what it leaves behind
## (design/gdd/opening-story.md rules 1, 2 and 4).
##
## It plays on New night before the first tavern visit of a story: no night
## begun yet ([code]runs_started == 0[/code]) and not seen on this story
## ([code]prologue_seen[/code] false). A new story resets the profile's
## flags, so it plays again for the new traveller. The title's Prologue
## item replays it read-only ([member replay]): nothing is written and it
## returns to the title.
##
## Usage:
## [codeblock]
## var flags := FlagStore.new(Profile.data, GameData.db)
## if PrologueGate.should_play(flags):
##     PrologueGate.replay = false
##     SceneRouter.go(PrologueGate.SCENE)
## [/codeblock]

## The story flag: finished or skipped on this story.
const FLAG: String = "prologue_seen"
## The scene id in the scene catalogue.
const SCENE: StringName = &"prologue"

## True while the prologue plays as a replay from the title: the end
## writes nothing and routes back to the title.
static var replay: bool = false


## True when New night should play the prologue before the tavern.
static func should_play(flags: FlagStore) -> bool:
	if flags == null:
		return false
	return flags.get_int("runs_started") == 0 and not flags.get_bool(FLAG)


## Where New night goes: the opening story before a story's first tavern
## visit (clearing [member replay]), else the tavern.
static func first_night_scene(profile: ProfileData, db: GameDb) -> StringName:
	var flags: FlagStore = FlagStore.new(profile, db) if profile != null and db != null else null
	if should_play(flags):
		replay = false
		return SCENE
	return &"tavern"


## Where the prologue hands over when it ends: the tavern's first arrival,
## or back to the title for a replay.
static func exit_scene(is_replay: bool) -> StringName:
	return &"title" if is_replay else &"tavern"


## Records the prologue as seen (finished or skipped) unless it is a
## replay. Returns true when the flag was written (the caller saves).
static func mark_seen(flags: FlagStore, is_replay: bool) -> bool:
	if is_replay or flags == null:
		return false
	flags.set_value(FLAG, true)
	return true
