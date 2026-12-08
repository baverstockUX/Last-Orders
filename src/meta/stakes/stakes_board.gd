class_name StakesBoard
extends RefCounted
## House Stakes, the profile side (design/gdd/scorecard/house-stakes.md): is
## the board open, what is chalked on it for the next night, the prizes won
## and the best stakes won per class, and the one-time reveal.
##
## The board opens with the Veteran Nights gate ([method VeteranGate.is_open],
## same thresholds) and never closes. Profile state, every key optional so
## older saves load with nothing wagered:
## [codeblock]
## profile.tavern["stakes"] = {"champions": 1, "thick_hides": 2}   # the chalked wagers
## profile.legacy["stakes"] = {"best": {"newcomer": 9}, "claimed": [4, 8], "reveal_seen": true}
## [/codeblock]
## The chalked wagers sit with the tavern state (a new story wipes the
## board); prizes, bests and the reveal sit in the legacy block (they
## outlive a story).
##
## Usage:
## [codeblock]
## var board := StakesBoard.new(db, Profile.data)
## if board.is_open(): board.set_rank("champions", 1)
## options["stakes"] = board.chosen()
## [/codeblock]

## profile.tavern key of the chalked wagers.
const TAVERN_KEY: String = "stakes"
## profile.legacy key of the prizes and bests.
const LEGACY_KEY: String = "stakes"
## Story flag holding the best stake points won (patrons and the forge may read it).
const FLAG_BEST: String = "stakes_best_won"

var _db: GameDb
var _profile: ProfileData


func _init(db: GameDb, profile: ProfileData) -> void:
	_db = db
	_profile = profile


## True when the board is open (the Veteran Nights gate, never forced by the debug arg).
func is_open() -> bool:
	return VeteranGate.is_open(_db, _profile, null, false)


## The chalked wagers ({id: rank}, sanitised). Empty while the board is shut.
func chosen() -> Dictionary:
	if _profile == null:
		return {}
	return Stakes.sanitize(_db, _profile.tavern.get(TAVERN_KEY, {}))


## The chalked rank of [param id] (0 when off).
func rank(id: String) -> int:
	return int(chosen().get(id, 0))


## Chalks [param id] at [param new_rank] (0 wipes it), clamped to the wager's
## ranks. Returns false for an unknown wager or a shut board.
func set_rank(id: String, new_rank: int) -> bool:
	var top: int = Stakes.max_rank(_db, id)
	if top <= 0 or not is_open():
		return false
	var sel: Dictionary = chosen()
	var r: int = clampi(new_rank, 0, top)
	if r == 0:
		sel.erase(id)
	else:
		sel[id] = r
	_profile.tavern[TAVERN_KEY] = sel
	return true


## The next rank of [param id] when its row is pressed: up one, and from the
## top rank back to off.
func next_rank(id: String) -> int:
	var top: int = Stakes.max_rank(_db, id)
	return 0 if top <= 0 else (rank(id) + 1) % (top + 1)


## Wipes the board.
func clear() -> void:
	if _profile != null:
		_profile.tavern[TAVERN_KEY] = {}


## Stake points chalked now.
func points() -> int:
	return Stakes.points_of(_db, chosen())


## The Ember multiplier chalked now.
func ember_mult() -> float:
	return Stakes.ember_mult_for(_db, points())


## The stakes for [method RunFlow.start_run]: [param options]'s own
## "stakes" when it has them (Straight Back Down carries last night's), else
## the chalked board; {} while the board is shut.
func for_run(options: Dictionary = {}) -> Dictionary:
	if not is_open():
		return {}
	if options.get(TAVERN_KEY) is Dictionary:
		return Stakes.sanitize(_db, options[TAVERN_KEY])
	return chosen()


## Static form of [method for_run] for the one-line hook in MetaRunStart.
static func run_option(db: GameDb, profile: ProfileData, options: Dictionary) -> Dictionary:
	return StakesBoard.new(db, profile).for_run(options)


# --- Prizes and bests ------------------------------------------------------------------

## Every prize entry, lowest points first.
func rewards() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var list: Variant = _db.balance_value(Stakes.SECTION, "rewards", []) if _db.balance_sections().has(Stakes.SECTION) else []
	if list is Array:
		for r: Variant in list:
			if r is Dictionary:
				out.append(r)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("points", 0)) < int(b.get("points", 0)))
	return out


## Points thresholds of the prizes already won.
func claimed() -> Array[int]:
	var out: Array[int] = []
	for p: Variant in _legacy().get("claimed", []):
		if p is int or p is float:
			out.append(int(p))
	return out


## The best stake points won with [param class_id] (0 when none).
func best(class_id: String) -> int:
	var b: Variant = _legacy().get("best", {})
	return int((b as Dictionary).get(class_id, 0)) if b is Dictionary else 0


## The best stake points won with any class.
func best_any() -> int:
	var top: int = 0
	var b: Variant = _legacy().get("best", {})
	if b is Dictionary:
		for k: Variant in b:
			top = maxi(top, int(b[k]))
	return top


## The first prize not yet won, or {} when every prize is won.
func next_reward() -> Dictionary:
	var have: Array[int] = claimed()
	for r: Dictionary in rewards():
		if not have.has(int(r.get("points", 0))):
			return r
	return {}


## The prizes not yet won whose threshold [param points] reaches: a win
## tonight at that stake would claim every one of them (screens round 2:
## the panel said "Next prize at 8 pts" while 9 were staked).
## [codeblock]
## board.claimable(board.points())   # [{"points": 4, ...}, {"points": 8, ...}]
## [/codeblock]
func claimable(points: int) -> Array[Dictionary]:
	var have: Array[int] = claimed()
	var out: Array[Dictionary] = []
	for r: Dictionary in rewards():
		var at: int = int(r.get("points", 0))
		if at <= points and not have.has(at):
			out.append(r)
	return out


## The first prize not yet won above [param points] ({} when none).
func next_reward_above(points: int) -> Dictionary:
	var have: Array[int] = claimed()
	for r: Dictionary in rewards():
		var at: int = int(r.get("points", 0))
		if at > points and not have.has(at):
			return r
	return {}


## The title of the highest prize won ("" when none).
func title() -> String:
	var out: String = ""
	var have: Array[int] = claimed()
	for r: Dictionary in rewards():
		if have.has(int(r.get("points", 0))):
			out = str(r.get("title", ""))
	return out


## Ids of the prizes won (the board prop draws them).
func cosmetics() -> Array[String]:
	var out: Array[String] = []
	var have: Array[int] = claimed()
	for r: Dictionary in rewards():
		if have.has(int(r.get("points", 0))):
			out.append(str(r.get("id", "")))
	return out


## The end of a night played at [param pts] stake points with [param class_id]:
## on a win, raises the class's best, writes the best-won story flag through
## [param set_flag] (optional [code]func(flag, value)[/code]) and claims
## every prize at or below [param pts] not yet claimed, paying its Embers.
## Returns {"new_best": bool, "prizes": [prize entries newly won]}.
func record_night(pts: int, class_id: String, won: bool, set_flag: Callable = Callable()) -> Dictionary:
	var out: Dictionary = {"new_best": false, "prizes": []}
	if not won or pts <= 0 or _profile == null:
		return out
	var leg: Dictionary = _legacy(true)
	var bests: Dictionary = leg.get("best", {}) if leg.get("best") is Dictionary else {}
	if pts > int(bests.get(class_id, 0)):
		bests[class_id] = pts
		out["new_best"] = true
	leg["best"] = bests
	var best_all: int = best_any()
	if set_flag.is_valid():
		set_flag.call(FLAG_BEST, best_all)
	else:
		_profile.set_flag(FLAG_BEST, best_all)
	var have: Array[int] = claimed()
	var won_now: Array = []
	for r: Dictionary in rewards():
		var at: int = int(r.get("points", 0))
		if at <= pts and not have.has(at):
			have.append(at)
			won_now.append(r)
			var embers: int = int(r.get("embers", 0))
			if embers > 0:
				_profile.add_embers(embers)
	leg["claimed"] = have
	out["prizes"] = won_now
	return out


# --- The reveal --------------------------------------------------------------------------

## True when the one-time board reveal is still to show.
func reveal_due() -> bool:
	return Stakes.loaded(_db) and is_open() and not bool(_legacy().get("reveal_seen", false))


## The reveal text: profiles that already saw the old Veteran Nights card
## get the "Veteran Nights are a wager now" text.
func reveal_text() -> String:
	var had_veteran: bool = _profile != null and bool(_profile.legacy.get(Legacy.VETERAN_SEEN, false))
	return _db.balance_string(Stakes.SECTION, "reveal.text_veteran" if had_veteran else "reveal.text_new", "")


## Marks the reveal seen. It also marks the old Veteran Nights card seen,
## because this card replaces it.
func mark_reveal_seen() -> void:
	if _profile == null:
		return
	_legacy(true)["reveal_seen"] = true
	_profile.legacy[Legacy.VETERAN_SEEN] = true


## The one-time reveal card, or null when not due. Building it marks it seen.
static func reveal_card(db: GameDb, profile: ProfileData) -> RevealCard:
	var board := StakesBoard.new(db, profile)
	if not board.reveal_due():
		return null
	var text: String = board.reveal_text()
	board.mark_reveal_seen()
	return RevealCard.make(db.balance_string(Stakes.SECTION, "reveal.title", "Word travels below"), text,
		db.balance_string(Stakes.SECTION, "reveal.button", "Continue"), &"unlock_veteran")


func _legacy(create: bool = false) -> Dictionary:
	if _profile == null:
		return {}
	var v: Variant = _profile.legacy.get(LEGACY_KEY)
	if v is Dictionary:
		return v
	var fresh: Dictionary = {}
	if create:
		_profile.legacy[LEGACY_KEY] = fresh
	return fresh
