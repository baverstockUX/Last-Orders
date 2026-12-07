class_name FeatFacts
extends RefCounted
## What happened in the current map node, for the feats (design/gdd/feats.md,
## Facts). Counters live in [code]RunData.node_state["feat_facts"][/code],
## so they are saved with the run, start again with every node and need no
## node or autoload of their own.
##
## Usage:
## [codeblock]
## FeatFacts.note(run, "dashes")
## FeatFacts.note_roll(run, roll)            # an event check's final roll
## var facts: Dictionary = FeatFacts.read(run)   # {"hits_taken": 0, "dashes": 1, ...}
## [/codeblock]

## node_state key of the counters.
const KEY: String = "feat_facts"
## Set once the node's room_cleared event has been judged.
const ROOM_JUDGED: String = "room_judged"
## Every counter with its starting value, so a rule on "== 0" can pass.
const DEFAULTS: Dictionary = {
	"hits_taken": 0, "damage_taken": 0, "dashes": 0, "spell_kills": 0, "elite_spell_kills": 0,
	"nat20_attacks": 0, "nat20_checks": 0, "checks_rolled": 0,
}


## Adds [param amount] to counter [param key] of the current node.
static func note(run: RunData, key: String, amount: int = 1) -> void:
	if run == null or not run.is_active():
		return
	var facts: Dictionary = _facts(run)
	facts[key] = int(facts.get(key, 0)) + amount


## Records a skill check's final [param roll] (a natural 20 counts).
static func note_roll(run: RunData, roll: RollResult) -> void:
	if roll == null:
		return
	note(run, "checks_rolled")
	if roll.natural == 20:
		note(run, "nat20_checks")


## The current node's counters with defaults filled in (a copy).
static func read(run: RunData) -> Dictionary:
	var out: Dictionary = DEFAULTS.duplicate()
	if run != null and run.node_state.get(KEY) is Dictionary:
		out.merge(run.node_state[KEY], true)
	return out


## True once [method mark_room_judged] ran for the current node.
static func room_judged(run: RunData) -> bool:
	return run.node_state.get(KEY) is Dictionary and bool((run.node_state[KEY] as Dictionary).get(ROOM_JUDGED, false))


## Remembers that the node's room_cleared event was judged.
static func mark_room_judged(run: RunData) -> void:
	_facts(run)[ROOM_JUDGED] = true


static func _facts(run: RunData) -> Dictionary:
	if not (run.node_state.get(KEY) is Dictionary):
		run.node_state[KEY] = {}
	return run.node_state[KEY]
