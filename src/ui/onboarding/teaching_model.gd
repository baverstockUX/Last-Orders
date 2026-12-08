class_name TeachingModel
extends RefCounted
## The first-night teaching room's rules (hud-and-menus.md rule 16a): when
## the room replaces the first cellar node, which chalk prompts hang on its
## wall, which are ticked, and when the door opens. Pure: the config, the
## profile's onboarding record and every fact about the night come in as
## arguments, so it is unit-tested without a scene tree. [TeachingLesson]
## (src/gameplay/rooms/teaching/) draws the room and asks this model.
##
## Config is balance.onboarding.teaching (data/balance/onboarding.json):
## "enabled", "room_id", "timeout_s", "skip_action", "skip_hold_s",
## "move_px" and "steps" ({id, actions, pad, prefer, text, core, when,
## cell}). The record is [code]Profile.data.onboarding[/code]; the lesson
## writes "teaching" ({"done": true, "how": "core" | "timeout" | "skip"}).
## [codeblock]
## var lesson := TeachingModel.new(cfg, {"spell": false})
## lesson.mark("move")
## var why: StringName = lesson.tick(delta, skip_held)
## if why != &"":
##     open_the_door()
##     TeachingModel.finish(Profile.data.onboarding, why)
## [/codeblock]

## Why the door opened ([method tick]).
const OPEN_CORE: StringName = &"core"
const OPEN_TIMEOUT: StringName = &"timeout"
const OPEN_SKIP: StringName = &"skip"
## node_state key set on the teaching node.
const STATE_KEY: String = "teaching"
## run_flags keys: the teaching room was played this night, and the scripted
## first fight was handed on to the next Fight node.
const FLAG_PLAYED: String = "teaching.played"
const FLAG_FIRST_FIGHT: String = "teaching.first_fight_given"

## The teaching block of the onboarding config.
var cfg: Dictionary = {}
## What the hero holds ({"spell": bool}); filters steps with a "when".
var held: Dictionary = {}

var _done: Dictionary = {}
var _elapsed: float = 0.0
var _skip_held: float = 0.0
var _moved: float = 0.0
var _open: StringName = &""


func _init(p_cfg: Dictionary = {}, p_held: Dictionary = {}) -> void:
	cfg = p_cfg
	held = p_held


# ------------------------------------------------------------------ the gate

## The teaching block of [param onboarding_cfg] (balance.onboarding), or
## empty when there is none.
static func block(onboarding_cfg: Dictionary) -> Dictionary:
	var v: Variant = onboarding_cfg.get("teaching", {})
	return v if v is Dictionary else {}


## True when the teaching room is still owed to this player: on in data,
## tips active ([method OnboardingModel.active]: the Tips setting is on and
## this is one of the first nights), not a Veteran night, and never finished
## or skipped before.
static func due(teaching_cfg: Dictionary, record: Dictionary, tips_active: bool, veteran: bool) -> bool:
	if teaching_cfg.is_empty() or not bool(teaching_cfg.get("enabled", true)):
		return false
	if str(teaching_cfg.get("room_id", "")).is_empty():
		return false
	if not tips_active or veteran:
		return false
	return not is_finished(record)


## True once the lesson was finished, timed out or skipped.
static func is_finished(record: Dictionary) -> bool:
	var t: Variant = record.get("teaching", {})
	return t is Dictionary and bool((t as Dictionary).get("done", false))


## True for the one node the room may replace: the first node entered in
## Act 1, when it is a Fight ([param visited_count] counts the node itself).
static func node_matches(act: int, node_type: String, visited_count: int) -> bool:
	return act == 1 and node_type == "fight" and visited_count <= 1


## Turns [param state] (a RunFlow node_state) into the teaching node: the
## room id from the config and the [constant STATE_KEY] mark. The map node,
## its seed and every random stream are left alone, so the rest of the
## night is the night the seed always gave.
static func apply_to_state(state: Dictionary, teaching_cfg: Dictionary) -> void:
	state["room_id"] = str(teaching_cfg.get("room_id", ""))
	state[STATE_KEY] = true
	# The chalk is placed by cell: the room is never mirrored.
	state["flipped"] = false


## Records in [param record] that the lesson is over and [param how].
static func finish(record: Dictionary, how: StringName) -> void:
	record["teaching"] = {"done": true, "how": String(how)}


## The player switched tips back on: the room is owed again (still never on
## a Veteran night).
static func replay(record: Dictionary) -> void:
	record.erase("teaching")


# ---------------------------------------------------------------- the lesson

## The prompts on the wall for what the hero holds, in data order. A step
## with "when": "spell" is left out while no spell is held.
func steps() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var list: Variant = cfg.get("steps", [])
	if not (list is Array):
		return out
	for s: Variant in list:
		if not (s is Dictionary) or str((s as Dictionary).get("id", "")).is_empty():
			continue
		if KeyHintModel.hint_applies(s as Dictionary, held):
			out.append(s as Dictionary)
	return out


## Ticks step [param id]. True the first time (the prompt plays its
## flourish), false when it was already ticked or is not on the wall.
func mark(id: String) -> bool:
	if _done.has(id):
		return false
	for s: Dictionary in steps():
		if str(s["id"]) == id:
			_done[id] = true
			return true
	return false


## True once step [param id] is ticked.
func is_marked(id: String) -> bool:
	return _done.has(id)


## Counts [param px] of walking towards the Move step; true when that step
## was ticked by this call.
func add_movement(px: float) -> bool:
	if is_marked("move"):
		return false
	_moved += absf(px)
	return _moved >= float(cfg.get("move_px", 48.0)) and mark("move")


## True when every step marked "core" is ticked.
func core_done() -> bool:
	for s: Dictionary in steps():
		if bool(s.get("core", false)) and not _done.has(str(s["id"])):
			return false
	return true


## How many steps are ticked, and how many are on the wall.
func progress() -> Vector2i:
	var all: Array[Dictionary] = steps()
	var n: int = 0
	for s: Dictionary in all:
		if _done.has(str(s["id"])):
			n += 1
	return Vector2i(n, all.size())


## Advances the lesson by [param delta] seconds; [param skip_held] is the
## skip input. Returns why the door opens on this call ([constant OPEN_CORE],
## [constant OPEN_TIMEOUT], [constant OPEN_SKIP]) and &"" otherwise, so the
## door opens exactly once and nobody is ever stuck.
func tick(delta: float, skip_held: bool) -> StringName:
	if _open != &"":
		return &""
	_elapsed += delta
	_skip_held = _skip_held + delta if skip_held else 0.0
	if core_done():
		_open = OPEN_CORE
	elif _skip_held >= float(cfg.get("skip_hold_s", 1.0)):
		_open = OPEN_SKIP
	elif _elapsed >= float(cfg.get("timeout_s", 75.0)):
		_open = OPEN_TIMEOUT
	return _open


## True once the door has opened.
func is_open() -> bool:
	return _open != &""


## Why the door opened (&"" while it is shut).
func opened_by() -> StringName:
	return _open


## How far the skip hold has got, 0 to 1.
func skip_progress() -> float:
	return clampf(_skip_held / maxf(float(cfg.get("skip_hold_s", 1.0)), 0.01), 0.0, 1.0)


## The step a landed hit ticks: "heavy" for a heavy move, else "attack".
static func step_for_move(move_id: StringName) -> String:
	return "heavy" if String(move_id).begins_with("heavy") else "attack"
