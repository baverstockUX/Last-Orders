class_name BondBook
extends RefCounted
## Patron bonds and owned keepsakes on the profile
## (design/gdd/scorecard/bonds-keepsakes.md). Reads its numbers from
## [code]data/balance/bonds.json[/code] and keeps its state in
## [member ProfileData.bonds]:
## [codeblock]
## {"points": {"mara": 7}, "present": ["hal"], "talked": {"mara": 3},
##  "rounds": {"pip": 2}, "round_visit": 3, "keepsakes": ["maras_bar_towel"],
##  "last_keepsake_id": "maras_bar_towel", "held_id": "maras_bar_towel",
##  "last_night": {"build_family": "gambler", "stakes_points": 2, "stakes": ["x"]}}
## [/codeblock]
## A visit is identified by the [code]runs_started[/code] flag, as in
## [LineSelector].
##
## Usage:
## [codeblock]
## var book := BondBook.new(GameData.db, Profile.data)
## book.on_night_ended("death", false)
## if book.on_talk("mara", visit): ...
## var step: int = book.step("mara")
## [/codeblock]

## A patron moved up to [param step] (one emission per step gained).
signal step_reached(patron: String, step: int)

## Balance section holding every bond number.
const SECTION: String = "bonds"

var _db: GameDb
var _profile: ProfileData


## [param db] holds bonds.json and keepsakes.json; [param profile] holds the state.
func _init(db: GameDb, profile: ProfileData) -> void:
	_db = db
	_profile = profile
	_ensure()


# ---------------------------------------------------------------- config

## Every patron with a bond, in display order.
func patrons() -> Array[String]:
	var out: Array[String] = []
	for p: Variant in _db.balance_value(SECTION, "patrons", []):
		out.append(str(p))
	return out


## The step thresholds (four cumulative point totals).
func thresholds() -> Array:
	return _db.balance_value(SECTION, "thresholds", [5, 18, 40, 75])


## A points source from bonds.json [code]points[/code] ("night", "talk", ...).
func points_rule(key: String) -> int:
	return _db.balance_int(SECTION, "points." + key, 0)


## Embers a round costs.
func round_cost() -> int:
	return _db.balance_int(SECTION, "round_cost", 15)


## The display name of [param patron].
func patron_name(patron: String) -> String:
	return _db.balance_string(SECTION, "patron_names." + patron, patron.capitalize())


## A UI string from bonds.json [code]ui[/code] with {name}-style fields filled.
func text(key: String, vars: Dictionary = {}) -> String:
	return _db.balance_string(SECTION, "ui." + key, key).format(vars)


# ---------------------------------------------------------------- bonds

## Bond points of [param patron].
func points(patron: String) -> int:
	return int((_state()["points"] as Dictionary).get(patron, 0))


## Bond step of [param patron], 0 to 4.
func step(patron: String) -> int:
	return BondRules.step_for(points(patron), thresholds())


## Progress towards the next step, 0.0 to 1.0.
func progress(patron: String) -> float:
	return BondRules.progress(points(patron), thresholds())


## The step's name ("Strangers" to "Kin").
func step_name(s: int) -> String:
	var names: Array = _db.balance_value(SECTION, "step_names", [])
	return str(names[s]) if s >= 0 and s < names.size() else ""


## True when [param patron] is in the tavern and gains points: always, unless
## bonds.json [code]present_when[/code] lists conditions for them (Hal), which
## pass, or they have been talked to.
func is_present(patron: String, flags: FlagStore = null) -> bool:
	if not patrons().has(patron):
		return false
	if (_state()["present"] as Array).has(patron):
		return true
	var conds: Variant = _db.balance_value(SECTION, "present_when." + patron)
	if not (conds is Array):
		return true
	var fs: FlagStore = flags if flags != null else FlagStore.new(_profile, _db)
	return fs.evaluator().evaluate_all(conds)


## Marks [param patron] present for good (they spoke to the player).
func mark_present(patron: String) -> void:
	var present: Array = _state()["present"]
	if patrons().has(patron) and not present.has(patron):
		present.append(patron)


## Adds [param amount] points to [param patron] (stops counting at step 4).
## Emits [signal step_reached] for every step gained, gives the keepsake when
## its step is reached and no scene will hand it over (see
## [method give_missing]), and returns the steps gained.
func add_points(patron: String, amount: int) -> int:
	if amount <= 0 or not patrons().has(patron):
		return 0
	var before: int = step(patron)
	if before >= BondRules.MAX_STEP:
		return 0
	var cap: int = BondRules.points_for_step(BondRules.MAX_STEP, thresholds())
	(_state()["points"] as Dictionary)[patron] = mini(points(patron) + amount, cap)
	var after: int = step(patron)
	for s: int in range(before + 1, after + 1):
		step_reached.emit(patron, s)
	return after - before


## Sets [param patron]'s points to stand exactly on [param target_step]
## (debug argument [code]--bond[/code] and tests).
func set_step(patron: String, target_step: int) -> void:
	if not patrons().has(patron):
		return
	var s: int = clampi(target_step, 0, BondRules.MAX_STEP)
	(_state()["points"] as Dictionary)[patron] = BondRules.points_for_step(s, thresholds())


## A night ended with [param outcome] ("death", "victory", "abandon"): every
## present patron gains the night's points, and the Tale's teller gains the
## Tale points when [param tale_completed]. Returns patron to steps gained
## (only patrons that moved).
func on_night_ended(outcome: String, tale_completed: bool, flags: FlagStore = null) -> Dictionary:
	var moved: Dictionary = {}
	var gain: int = BondRules.night_gain(_db.balance_value(SECTION, "points", {}), outcome)
	var teller: String = _db.balance_string(SECTION, "tale_teller", "tobin")
	for p: String in patrons():
		if not is_present(p, flags):
			continue
		var amount: int = gain
		if tale_completed and p == teller:
			amount += points_rule("tale")
		var n: int = add_points(p, amount)
		if n > 0:
			moved[p] = n
	return moved


## The first conversation with [param patron] in [param visit] gains the talk
## points and marks them present. Later talks that visit gain nothing.
## Returns true when points were given.
func on_talk(patron: String, visit: int) -> bool:
	if not patrons().has(patron):
		return false
	mark_present(patron)
	var talked: Dictionary = _state()["talked"]
	if talked.has(patron) and int(talked[patron]) == visit:
		return false
	talked[patron] = visit
	add_points(patron, points_rule("talk"))
	return true


## True when a round can still be bought this [param visit] (one a visit).
func round_open(visit: int) -> bool:
	return int(_state().get("round_visit", -1)) != visit


## True when [param patron] can be bought a round now: open this visit,
## present, below step 4 and the Embers are there.
func can_buy_round(patron: String, visit: int) -> bool:
	return round_open(visit) and patrons().has(patron) and step(patron) < BondRules.MAX_STEP \
		and _profile.embers >= round_cost()


## Buys [param patron] a round: spends the Embers, gains the round points and
## counts it. Returns false (changing nothing) when not allowed.
func buy_round(patron: String, visit: int) -> bool:
	if not can_buy_round(patron, visit):
		return false
	if not _profile.spend_embers(round_cost()):
		return false
	_state()["round_visit"] = visit
	var counts: Dictionary = _state()["rounds"]
	counts[patron] = int(counts.get(patron, 0)) + 1
	add_points(patron, points_rule("round"))
	return true


## Rounds ever bought for [param patron].
func rounds(patron: String) -> int:
	return int((_state()["rounds"] as Dictionary).get(patron, 0))


# ---------------------------------------------------------------- keepsakes

## The keepsake entry of [param patron] from keepsakes.json, or {}.
func keepsake_of(patron: String) -> Dictionary:
	for k: Dictionary in _db.entries(&"keepsakes"):
		if str(k.get("patron", "")) == patron:
			return k
	return {}


## True when the player owns [param keepsake_id].
func owns(keepsake_id: String) -> bool:
	return (_state()["keepsakes"] as Array).has(keepsake_id)


## Owned keepsake ids, in patron order.
func owned() -> Array[String]:
	var out: Array[String] = []
	for p: String in patrons():
		var id: String = str(keepsake_of(p).get("id", ""))
		if not id.is_empty() and owns(id):
			out.append(id)
	return out


## Gives [param keepsake_id] (the hand-over scene's give_keepsake effect).
## Returns false when unknown or already owned.
func give(keepsake_id: String) -> bool:
	if keepsake_id.is_empty() or owns(keepsake_id) or _db.entry(&"keepsakes", keepsake_id).is_empty():
		return false
	(_state()["keepsakes"] as Array).append(keepsake_id)
	return true


## Safety net: gives every keepsake whose patron reached the keepsake step
## when [param handover_check] (a Callable taking the keepsake id) says no
## scene will give it. Returns the ids given.
func give_missing(handover_check: Callable) -> Array[String]:
	var out: Array[String] = []
	var need: int = _db.balance_int(SECTION, "keepsake_step", 2)
	for p: String in patrons():
		var id: String = str(keepsake_of(p).get("id", ""))
		if id.is_empty() or owns(id) or step(p) < need:
			continue
		if not bool(handover_check.call(id)) and give(id):
			out.append(id)
	return out


## True when some dialogue line hands [param keepsake_id] over with a
## [code]give_keepsake[/code] effect.
func has_handover(keepsake_id: String) -> bool:
	for sp: Dictionary in _db.entries(&"dialogue"):
		for line: Variant in sp.get("lines", []):
			if not (line is Dictionary):
				continue
			for e: Variant in (line as Dictionary).get("effects", []):
				if e is Dictionary and str(e.get("type", "")) == "give_keepsake" and str(e.get("keepsake", "")) == keepsake_id:
					return true
	return false


## [method give_missing] against the loaded dialogue.
func give_missing_handovers() -> Array[String]:
	return give_missing(has_handover)


## Rank of [param keepsake_id], 1 to 3, from its patron's bond step.
func rank(keepsake_id: String) -> int:
	var k: Dictionary = _db.entry(&"keepsakes", keepsake_id)
	return BondRules.rank_for(step(str(k.get("patron", ""))), _db.balance_value(SECTION, "rank_steps", [2, 3, 4]))


## The keepsake chosen for the next night ("" for none, or when it is not owned).
func chosen() -> String:
	var id: String = str(_state().get("last_keepsake_id", ""))
	return id if owns(id) else ""


## Chooses [param keepsake_id] for the next night ("" travels light).
## Returns false for a keepsake the player does not own.
func choose(keepsake_id: String) -> bool:
	if not keepsake_id.is_empty() and not owns(keepsake_id):
		return false
	_state()["last_keepsake_id"] = keepsake_id
	return true


## The keepsake carried on the current or last night ("" for none).
func held() -> String:
	return str(_state().get("held_id", ""))


## Records what the night that just started carries.
func set_held(keepsake_id: String) -> void:
	_state()["held_id"] = keepsake_id


## The last night's snapshot (build family, stakes) for derived flags.
func last_night() -> Dictionary:
	var v: Variant = _state().get("last_night")
	return v if v is Dictionary else {}


## Stores the snapshot [param snap] of the night that just ended.
func set_last_night(snap: Dictionary) -> void:
	_state()["last_night"] = snap.duplicate(true)


## The keepsake id chosen on [param profile] without building a book (for
## Straight Back Down and other start routes). "" when none.
static func chosen_on(profile: ProfileData) -> String:
	if profile == null or not (profile.bonds is Dictionary):
		return ""
	var id: String = str(profile.bonds.get("last_keepsake_id", ""))
	var owned_ids: Variant = profile.bonds.get("keepsakes")
	return id if owned_ids is Array and (owned_ids as Array).has(id) else ""


# ---------------------------------------------------------------- state

func _state() -> Dictionary:
	return _profile.bonds


func _ensure() -> void:
	var s: Dictionary = _profile.bonds
	for key: String in ["points", "talked", "rounds"]:
		if not (s.get(key) is Dictionary):
			s[key] = {}
	for key: String in ["present", "keepsakes"]:
		if not (s.get(key) is Array):
			s[key] = []
	if not (s.get("last_keepsake_id") is String):
		s["last_keepsake_id"] = ""
	if not (s.get("held_id") is String):
		s["held_id"] = ""
