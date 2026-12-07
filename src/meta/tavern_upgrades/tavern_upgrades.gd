class_name TavernUpgrades
extends RefCounted
## "Fix up the place" (design/gdd/tavern-upgrades.md): the list of tavern
## improvements bought with Embers. Cosmetic only: nothing here reaches a
## run. A pure model over the balance section
## ([code]data/balance/tavern_upgrades.json[/code]) and one stored
## Dictionary, normally [member ProfileData.tavern_upgrades], so it saves
## with the profile and outlives a new story. No autoloads, no file access,
## no randomness.
##
## The stored block (every key optional; junk is repaired on first use):
## [codeblock]
## {"v": 1, "bought": ["front_window", "sconces"], "trophies_seen": ["rat_king", "rat_king+veteran"]}
## [/codeblock]
##
## Usage:
## [codeblock]
## var list := TavernUpgrades.from_db(db, profile, flags)
## if list.state("sconces") == TavernUpgrades.State.AVAILABLE:
##     list.buy("sconces", profile)
## for piece: Dictionary in list.pieces():
##     draw(piece)
## [/codeblock]

## Where an upgrade stands for the player.
enum State {
	## Bought: its "after" pieces are in the room.
	DONE,
	## Can be bought now.
	AVAILABLE,
	## Open, but the purse is short.
	SHORT,
	## Its tier is not open yet (not enough jobs done).
	TIER_LOCKED,
	## Its own condition is unmet (bunting before a Hand is won).
	REQ_LOCKED,
}

## Version of the stored block.
const VERSION: int = 1
const KEY_BOUGHT: String = "bought"
const KEY_SEEN: String = "trophies_seen"
## Layers a piece may be drawn on.
const LAYERS: Array[String] = ["back", "mid", "front"]

var _cfg: Dictionary
var _store: Dictionary
var _flag: Callable
var _defs: Dictionary = {}
var _order: Array[String] = []


## [param cfg] is the balance section, [param store] the saved block
## (edited in place), [param flag_value] a Callable taking a flag name and
## returning its value (for "requires"); without it every condition fails.
func _init(cfg: Dictionary, store: Dictionary, flag_value: Callable = Callable()) -> void:
	_cfg = cfg
	_store = store
	_flag = flag_value
	_repair()
	var rows: Variant = cfg.get("upgrades", [])
	if rows is Array:
		for row: Variant in rows:
			if row is Dictionary and not str((row as Dictionary).get("id", "")).is_empty():
				var id: String = str((row as Dictionary)["id"])
				if not _defs.has(id):
					_defs[id] = row
					_order.append(id)


## The list for [param profile] from [param db]; [param flags] answers the
## "requires" conditions (null: conditions fail).
static func from_db(db: GameDb, profile: ProfileData, flags: FlagStore = null) -> TavernUpgrades:
	var cfg: Dictionary = db.balance("tavern_upgrades") if db.balance_sections().has("tavern_upgrades") else {}
	var reader: Callable = Callable()
	if flags != null:
		reader = func(flag: String) -> Variant: return flags.get_value(flag)
	return TavernUpgrades.new(cfg, profile.tavern_upgrades, reader)


# ---------------------------------------------------------------- catalogue

## Upgrade ids in list order (tier by tier, as authored).
func ordered() -> Array[String]:
	return _order.duplicate()


## The data row of [param id], or empty.
func def(id: String) -> Dictionary:
	return _defs.get(id, {})


## How many upgrades the list holds.
func total() -> int:
	return _order.size()


## The Ember price of [param id] (0 when unknown).
func price(id: String) -> int:
	return maxi(int(def(id).get("embers", 0)), 0)


## The tier (1 and up) of [param id].
func tier(id: String) -> int:
	return int(def(id).get("tier", 1))


## The heading of [param tier_id].
func tier_name(tier_id: int) -> String:
	return str(_tier_row(tier_id).get("name", ""))


## Jobs that must be done before [param tier_id] opens.
func tier_open_after(tier_id: int) -> int:
	return maxi(int(_tier_row(tier_id).get("open_after", 0)), 0)


## Embers the whole list costs.
func total_cost() -> int:
	var sum: int = 0
	for id: String in _order:
		sum += price(id)
	return sum


## Embers already spent on the list.
func spent() -> int:
	var sum: int = 0
	for id: String in _order:
		if is_bought(id):
			sum += price(id)
	return sum


# -------------------------------------------------------------------- state

## True once [param id] was bought.
func is_bought(id: String) -> bool:
	return (_store[KEY_BOUGHT] as Array).has(id)


## How many upgrades are bought (known ids only).
func bought_count() -> int:
	var n: int = 0
	for id: String in _order:
		if is_bought(id):
			n += 1
	return n


## True when [param tier_id] is open: enough jobs are done.
func tier_open(tier_id: int) -> bool:
	return bought_count() >= tier_open_after(tier_id)


## Jobs still to do before the tier of [param id] opens (0 when open).
func jobs_until_open(id: String) -> int:
	return maxi(tier_open_after(tier(id)) - bought_count(), 0)


## True when the "requires" condition of [param id] passes (or it has none).
func requirement_met(id: String) -> bool:
	var req: Variant = def(id).get("requires")
	if not (req is Dictionary):
		return true
	if not _flag.is_valid():
		return false
	var r: Dictionary = req
	return ConditionEvaluator.compare(_flag.call(str(r.get("flag", ""))), str(r.get("op", "==")), r.get("value"))


## Where [param id] stands with [param embers] in the purse.
func state(id: String, embers: int) -> State:
	if is_bought(id):
		return State.DONE
	if not tier_open(tier(id)):
		return State.TIER_LOCKED
	if not requirement_met(id):
		return State.REQ_LOCKED
	return State.AVAILABLE if embers >= price(id) else State.SHORT


## Buys [param id] from [param profile]'s Embers. Returns true when it was
## bought now; false (and nothing changes) when it is unknown, already
## bought, locked or too dear.
func buy(id: String, profile: ProfileData) -> bool:
	if def(id).is_empty() or profile == null:
		return false
	if state(id, profile.embers) != State.AVAILABLE:
		return false
	if not profile.spend_embers(price(id)):
		return false
	(_store[KEY_BOUGHT] as Array).append(id)
	return true


## Marks [param id] bought without paying (debug staging, tests).
func grant(id: String) -> void:
	if not def(id).is_empty() and not is_bought(id):
		(_store[KEY_BOUGHT] as Array).append(id)


## The cheapest upgrade that can be bought with [param embers], or "".
func next_affordable(embers: int) -> String:
	var best: String = ""
	for id: String in _order:
		if state(id, embers) == State.AVAILABLE and (best.is_empty() or price(id) < price(best)):
			best = id
	return best


# ------------------------------------------------------------------- pieces

## The pieces the room shows now: each upgrade's "after" pieces when bought,
## its "before" pieces otherwise. Every piece carries "upgrade" (its id) and
## "layer" (one of [constant LAYERS]). [param only_layer] filters.
func pieces(only_layer: String = "") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id: String in _order:
		for piece: Dictionary in pieces_of(id, is_bought(id)):
			if only_layer.is_empty() or piece["layer"] == only_layer:
				out.append(piece)
	return out


## The "after" ([param after] true) or "before" pieces of [param id].
func pieces_of(id: String, after: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var rows: Variant = def(id).get("after" if after else "before", [])
	if not (rows is Array):
		return out
	for row: Variant in rows:
		if not (row is Dictionary):
			continue
		var piece: Dictionary = (row as Dictionary).duplicate(true)
		piece["upgrade"] = id
		var layer: String = str(piece.get("layer", "back"))
		piece["layer"] = layer if LAYERS.has(layer) else "back"
		out.append(piece)
	return out


## Where the camera and the Embers go when [param id] is bought (room px).
func focus(id: String) -> Vector2:
	return vec(def(id).get("focus"), Vector2.ZERO)


## The file name of sprite [param key] (in assets/art/props/tavern/), or "".
func sprite_file(key: String) -> String:
	var table: Variant = _cfg.get("sprites", {})
	return str((table as Dictionary).get(key, "")) if table is Dictionary else ""


# --------------------------------------------------------------------- text

## The words for [param key] from the section's "text", with {name}
## placeholders filled from [param vars].
func text(key: String, fallback: String = "", vars: Dictionary = {}) -> String:
	var table: Variant = _cfg.get("text", {})
	var s: String = str((table as Dictionary).get(key, fallback)) if table is Dictionary else fallback
	return s.format(vars)


## The state line of [param id] for the detail pane.
func state_text(id: String, embers: int) -> String:
	match state(id, embers):
		State.DONE:
			return text("state_done", "Done")
		State.AVAILABLE:
			return text("state_buy", "Press to pay for it")
		State.SHORT:
			return text("state_short", "{n} Embers short", {"n": price(id) - embers})
		State.TIER_LOCKED:
			return text("state_tier_locked", "{n} more jobs first", {"n": jobs_until_open(id)})
	return str(def(id).get("locked_hint", ""))


## A number from the section's "ui" block.
func ui_num(key: String, fallback: float) -> float:
	var v: Variant = _block("ui").get(key)
	return float(v) if (v is int or v is float) else fallback


## A string from the section's "ui" block.
func ui_str(key: String, fallback: String) -> String:
	var v: Variant = _block("ui").get(key)
	return v if v is String else fallback


## The "scene" block (live parts of the dressing).
func scene() -> Dictionary:
	return _block("scene")


## The "trophies" block.
func trophies_cfg() -> Dictionary:
	return _block("trophies")


## The saved block (shared with [TavernTrophies]).
func store() -> Dictionary:
	return _store


## [param v] as a Vector2 when it is an [x, y] array, else [param fallback].
static func vec(v: Variant, fallback: Vector2) -> Vector2:
	if v is Array and (v as Array).size() >= 2:
		return Vector2(float(v[0]), float(v[1]))
	return fallback


## Makes [param store] a well-formed block in place (old saves, hand edits).
static func repair(store: Dictionary) -> void:
	store["v"] = VERSION
	for key: String in [KEY_BOUGHT, KEY_SEEN]:
		var clean: Array = []
		var raw: Variant = store.get(key)
		if raw is Array:
			for item: Variant in raw:
				if item is String and not clean.has(item):
					clean.append(item)
		store[key] = clean


func _repair() -> void:
	repair(_store)


func _tier_row(tier_id: int) -> Dictionary:
	var rows: Variant = _cfg.get("tiers", [])
	if rows is Array:
		for row: Variant in rows:
			if row is Dictionary and int((row as Dictionary).get("id", 0)) == tier_id:
				return row
	return {}


func _block(key: String) -> Dictionary:
	var v: Variant = _cfg.get(key)
	return v if v is Dictionary else {}
