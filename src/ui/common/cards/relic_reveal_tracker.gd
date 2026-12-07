class_name RelicRevealTracker
extends RefCounted
## Finds the relics a run has gained since it was last looked at, whichever
## way they arrived (a chest, Spoils, a Tale or event reward, a purchase):
## every path ends in [member RunData.relics], so this compares that list
## with the ones already seen. The memory is static, so a relic gained on
## one screen and first noticed on the next is still new, and one already
## revealed is never revealed twice. The first look at a run (a new run, a
## loaded save) only takes stock: relics the hero already carries are not
## news. Pure logic, unit tested; [RelicRevealLayer] polls it.
## [codeblock]
## for id in RelicRevealTracker.sync(RelicRevealTracker.run_key(run), RelicRevealTracker.ids_of(run.relics)):
##     queue.push(id)
## [/codeblock]

static var _key: String = ""
static var _seen: Dictionary[String, bool] = {}
static var _pending: Dictionary[String, bool] = {}


## A key that tells one run from another.
static func run_key(run: RunData) -> String:
	return "%d:%d" % [run.run_id, run.run_seed] if run != null else ""


## The relic ids in a [member RunData.relics] list, in order.
static func ids_of(relics: Array) -> PackedStringArray:
	var out := PackedStringArray()
	for r: Variant in relics:
		if r is Dictionary:
			out.append(str((r as Dictionary).get("id", "")))
	return out


## The ids in [param ids] not seen before in run [param key], oldest first;
## they count as seen from now on. A run seen for the first time returns
## nothing. Relics no longer carried are forgotten.
static func sync(key: String, ids: PackedStringArray) -> PackedStringArray:
	var fresh := PackedStringArray()
	if key != _key:
		_key = key
		_seen.clear()
		_pending.clear()
		for id: String in ids:
			_seen[id] = true
		return fresh
	for id: String in ids:
		if not id.is_empty() and not _seen.has(id):
			_seen[id] = true
			fresh.append(id)
	for id: String in _seen.keys():
		if not ids.has(id):
			_seen.erase(id)
			_pending.erase(id)
	return fresh


## Marks relic [param id] as being revealed (true) or arrived (false). The
## HUD keeps a pending relic's tray slot empty until it lands.
static func set_pending(id: String, pending: bool) -> void:
	if pending:
		_pending[id] = true
	else:
		_pending.erase(id)


## True while relic [param id] is waiting for, or in, its reveal.
static func is_pending(id: String) -> bool:
	return _pending.has(id)


## Forgets everything (tests; a new session).
static func reset() -> void:
	_key = ""
	_seen.clear()
	_pending.clear()
