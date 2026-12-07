class_name LedgerHooks
extends RefCounted
## Where the game tells the tavern Ledger what happened (design/gdd/ledger.md,
## Recording). The only Ledger script that reads autoloads (Profile, RunState,
## Bus, GameData); every hook is one call from its call site and does nothing
## outside a live run, so debug arenas and galleries never write to the book.
##
## Call sites:
## [codeblock]
## LedgerHooks.attach()           # RunState autoload, once: natural 20s and 1s from Bus.roll_presented
## LedgerHooks.foe_met(body)      # CombatRoom, once per spawn draw
## LedgerHooks.foe_felled(body)   # CombatRoom, once per kill
## [/codeblock]
## Relics and the night itself are written by RunFlow through
## [method LedgerLog.note_relic] and [method LedgerLog.record_run_end].

static var _attached: bool = false


## Starts listening for presented rolls (safe to call twice).
static func attach() -> void:
	if _attached:
		return
	var bus: Node = _autoload(&"Bus")
	if bus == null or not bus.has_signal(&"roll_presented"):
		return
	_attached = true
	bus.connect(&"roll_presented", _on_roll_presented)


## An enemy body stepped into a room: its kind (or its Veteran form) is met.
static func foe_met(body: Object) -> void:
	var log: LedgerLog = _live_log()
	if log != null:
		log.record_met(foe_key(body))


## An enemy body died.
static func foe_felled(body: Object) -> void:
	var log: LedgerLog = _live_log()
	if log != null and body != null:
		log.record_felled(foe_key(body), body.get(&"is_boss") == true)


## The Ledger key of an enemy body: its Veteran form id when it wears one,
## else its enemy id ("" for anything that is not an enemy).
static func foe_key(body: Object) -> String:
	if body == null:
		return ""
	var def: Variant = body.get(&"def")
	if def is Object and (def as Object).get(&"form_id") is String and not str((def as Object).get(&"form_id")).is_empty():
		return str((def as Object).get(&"form_id"))
	var id: Variant = body.get(&"enemy_id")
	return str(id) if id is String else ""


static func _on_roll_presented(result: RefCounted) -> void:
	var log: LedgerLog = _live_log()
	if log != null and result != null and result.get(&"natural") is int:
		log.record_roll(int(result.get(&"natural")))
		_count_run_roll(int(result.get(&"natural")))


# Tonight's own count of presented natural 20s and 1s, kept in the run's
# stats so the results page can write them ("nat20s", "nat1s").
static func _count_run_roll(natural: int) -> void:
	if natural != 20 and natural != 1:
		return
	var run_state: Node = _autoload(&"RunState")
	var run: Variant = run_state.get(&"data") if run_state != null else null
	if run is RunData:
		var key: String = "nat20s" if natural == 20 else "nat1s"
		(run as RunData).run_stats[key] = int((run as RunData).run_stats.get(key, 0)) + 1


# The live profile's Ledger while a run is in progress, else null.
static func _live_log() -> LedgerLog:
	var run_state: Node = _autoload(&"RunState")
	var profile: Node = _autoload(&"Profile")
	if run_state == null or profile == null or not run_state.call(&"has_run"):
		return null
	var data: Variant = profile.get(&"data")
	return LedgerLog.of(data) if data is ProfileData else null


static func _autoload(autoload_name: StringName) -> Node:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	return tree.root.get_node_or_null(NodePath(autoload_name)) if tree != null else null
