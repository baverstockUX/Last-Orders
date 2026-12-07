class_name FeatBook
extends RefCounted
## Mara's tab (design/gdd/feats.md): the feat definitions from
## balance.feats and the player's record of them in [member ProfileData.feats].
## Pure model: no nodes, no autoloads, no file access. The record is
## [codeblock]
## {"done": ["first_pour", ...], "claimed": ["first_pour"], "progress": {"thirsty_work": 31, "storyteller": ["rat_court"]}}
## [/codeblock]
## and is mutated in place, so the profile saves it as it stands.
##
## Usage:
## [codeblock]
## var book := FeatBook.from_db(GameData.db, Profile.data)
## for id: String in book.claimable():
##     FeatPayout.claim(book, Profile.data, id)
## [/codeblock]

const DONE: String = "done"
const CLAIMED: String = "claimed"
const PROGRESS: String = "progress"
## Feat types (feats.json "type").
const TYPE_ONCE: String = "once"
const TYPE_COUNT: String = "count"
const TYPE_DISTINCT: String = "distinct"

var _config: Dictionary = {}
var _defs: Array[Dictionary] = []
var _by_id: Dictionary = {}
var _state: Dictionary = {}


## [param config] is the balance.feats section; [param state] the profile's
## feats record (repaired in place when keys are missing or mistyped).
func _init(config: Dictionary, state: Dictionary) -> void:
	_config = config
	_state = state
	if not (_state.get(DONE) is Array):
		_state[DONE] = []
	if not (_state.get(CLAIMED) is Array):
		_state[CLAIMED] = []
	if not (_state.get(PROGRESS) is Dictionary):
		_state[PROGRESS] = {}
	var list: Variant = config.get("list", [])
	if list is Array:
		for d: Variant in list:
			if d is Dictionary and not str((d as Dictionary).get("id", "")).is_empty() and not _by_id.has(str(d["id"])):
				_defs.append(d)
				_by_id[str(d["id"])] = d


## The book for the loaded data and [param profile].
static func from_db(db: GameDb, profile: ProfileData) -> FeatBook:
	return FeatBook.new(db.balance("feats") if db.balance_sections().has("feats") else {}, profile.feats)


## Every feat definition, in data order.
func defs() -> Array[Dictionary]:
	return _defs


## The definition of [param id], or empty.
func def(id: String) -> Dictionary:
	return _by_id.get(id, {})


## How many feats the data defines.
func total() -> int:
	return _defs.size()


## True once [param id]'s condition was met (claimed or not).
func is_done(id: String) -> bool:
	return _by_id.has(id) and (_state[DONE] as Array).has(id)


## True once [param id]'s Embers were paid.
func is_claimed(id: String) -> bool:
	return _by_id.has(id) and (_state[CLAIMED] as Array).has(id)


## True when [param id] is done and its Embers are still owed.
func is_claimable(id: String) -> bool:
	return is_done(id) and not is_claimed(id)


## Ids done and not yet claimed, in data order.
func claimable() -> Array[String]:
	var out: Array[String] = []
	for d: Dictionary in _defs:
		if is_claimable(str(d["id"])):
			out.append(str(d["id"]))
	return out


## How many defined feats are done.
func done_count() -> int:
	var n: int = 0
	for d: Dictionary in _defs:
		if is_done(str(d["id"])):
			n += 1
	return n


## How many defined feats are claimed.
func claimed_count() -> int:
	var n: int = 0
	for d: Dictionary in _defs:
		if is_claimed(str(d["id"])):
			n += 1
	return n


## The Embers [param id] pays: its own "embers", else its tier's.
func reward(id: String) -> int:
	var d: Dictionary = def(id)
	if d.is_empty():
		return 0
	if d.has("embers"):
		return maxi(int(d["embers"]), 0)
	var by_tier: Variant = _config.get("tier_embers", {})
	if by_tier is Dictionary:
		return maxi(int((by_tier as Dictionary).get(str(int(d.get("tier", 1))), 0)), 0)
	return 0


## The Embers every feat pays together (the GDD's total payout).
func total_reward() -> int:
	var sum: int = 0
	for d: Dictionary in _defs:
		sum += reward(str(d["id"]))
	return sum


## The Embers owed for feats done and not yet claimed.
func owed() -> int:
	var sum: int = 0
	for id: String in claimable():
		sum += reward(id)
	return sum


## How many matching events or different values [param id] needs: 1 for a
## once feat, params.target for a count, params.target or the size of
## params.of for a distinct feat.
func target(id: String) -> int:
	var d: Dictionary = def(id)
	var p: Dictionary = params(id)
	match str(d.get("type", TYPE_ONCE)):
		TYPE_COUNT:
			return maxi(int(p.get("target", 1)), 1)
		TYPE_DISTINCT:
			var of: Variant = p.get("of", [])
			var n: int = int(p.get("target", (of as Array).size() if of is Array else 1))
			return maxi(n, 1)
	return 1


## Progress towards [method target], capped at it (the target once done).
func progress(id: String) -> int:
	if is_done(id):
		return target(id)
	var v: Variant = (_state[PROGRESS] as Dictionary).get(id, 0)
	var n: int = (v as Array).size() if v is Array else (int(v) if v is int or v is float else 0)
	return clampi(n, 0, target(id))


## The stored progress value of [param id]: an int (count) or an Array of
## values seen (distinct). 0 when nothing is stored.
func raw_progress(id: String) -> Variant:
	return (_state[PROGRESS] as Dictionary).get(id, 0)


## Stores [param value] as [param id]'s progress.
func set_progress(id: String, value: Variant) -> void:
	(_state[PROGRESS] as Dictionary)[id] = value


## Records [param id] as done. False when unknown or already done.
func mark_done(id: String) -> bool:
	if not _by_id.has(id) or is_done(id):
		return false
	(_state[DONE] as Array).append(id)
	(_state[PROGRESS] as Dictionary).erase(id)
	return true


## Records [param id] as paid. False unless it is claimable.
func mark_claimed(id: String) -> bool:
	if not is_claimable(id):
		return false
	(_state[CLAIMED] as Array).append(id)
	return true


## The params block of [param id] (event, when, target, add, key, of).
func params(id: String) -> Dictionary:
	var p: Variant = def(id).get("params", {})
	return p if p is Dictionary else {}


## True while [param id] keeps its title and hint secret (hidden and not done).
func is_secret(id: String) -> bool:
	return bool(def(id).get("hidden", false)) and not is_done(id)


## The title to show for [param id] (the hidden title while secret).
func title(id: String) -> String:
	if is_secret(id):
		return text("hidden_title", "???")
	return str(def(id).get("title", id))


## The hint to show for [param id] (the hidden hint while secret).
func hint(id: String) -> String:
	if is_secret(id):
		return text("hidden_hint", "")
	return str(def(id).get("hint", ""))


## The heading of [param tier] (balance.feats.tiers), or "".
func tier_name(tier: int) -> String:
	var tiers: Variant = _config.get("tiers", [])
	if tiers is Array:
		for t: Variant in tiers:
			if t is Dictionary and int((t as Dictionary).get("id", 0)) == tier:
				return str((t as Dictionary).get("name", ""))
	return ""


## A player-facing string from balance.feats.text with {name} slots filled
## from [param slots].
## [codeblock]
## book.text("tally", "", {"done": 3, "total": 22})   # "3 of 22 chalked up"
## [/codeblock]
func text(key: String, fallback: String = "", slots: Dictionary = {}) -> String:
	var table: Variant = _config.get("text", {})
	var s: String = str((table as Dictionary).get(key, fallback)) if table is Dictionary else fallback
	for k: Variant in slots:
		s = s.replace("{%s}" % str(k), str(slots[k]))
	return s


## A number from balance.feats.ui.
func ui_num(key: String, fallback: float) -> float:
	var table: Variant = _config.get("ui", {})
	if table is Dictionary and ((table as Dictionary).get(key) is float or (table as Dictionary).get(key) is int):
		return float((table as Dictionary)[key])
	return fallback


## A string from balance.feats.ui (cue ids).
func ui_str(key: String, fallback: String) -> String:
	var table: Variant = _config.get("ui", {})
	return str((table as Dictionary).get(key, fallback)) if table is Dictionary else fallback


## The feats in the order the slate lists them: by tier, then data order.
## Each entry is the definition's id.
func ordered() -> Array[String]:
	var out: Array[String] = []
	var tiers: Array[int] = []
	for d: Dictionary in _defs:
		var t: int = int(d.get("tier", 1))
		if not tiers.has(t):
			tiers.append(t)
	tiers.sort()
	for t: int in tiers:
		for d: Dictionary in _defs:
			if int(d.get("tier", 1)) == t:
				out.append(str(d["id"]))
	return out
