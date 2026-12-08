class_name Stakes
extends RefCounted
## House Stakes, the run side (design/gdd/scorecard/house-stakes.md): the
## wagers a night was started with, their stake points, and the rules each
## wager applies. Pure and static; every number comes from
## [code]data/balance/stakes.json[/code].
##
## A night's wagers are chosen once at run start ([method begin_run], from
## [code]start_run(options)[/code] key [code]stakes[/code], a Dictionary of
## wager id to rank) and kept in [code]run.run_flags.stakes[/code], so a
## resumed night never changes. Veteran Nights are two of the wagers
## ([code]champions[/code], [code]boss_forms[/code]); [code]run_flags.veteran[/code]
## stays true when either is on, so every reader of [method VeteranGate.run_is_veteran]
## keeps working. Fairness: no wager ever shortens a wind-up or hides a tell.
##
## Usage:
## [codeblock]
## Stakes.begin_run(run, db, options, gate_open)     # RunFlow.start_run
## if Stakes.has(run, "champions"): ...
## var hp_mult: float = Stakes.value(run, db, "thick_hides", "hp_mult", 1.0)
## var banked: int = Stakes.scale_embers(run, db, embers)
## [/codeblock]

## Balance section.
const SECTION: String = "stakes"
## run_flags key holding the night's wagers ({id: rank}).
const RUN_KEY: String = "stakes"
## run_flags key holding the night's stake points (a snapshot at run start).
const POINTS_KEY: String = "stakes_points"
const GATE_KEY: String = "stakes_gate_open"
## run_stats key: gold the house took this night.
const STAT_CUT: String = "stakes_cut"
## run_stats key: Embers the stake multiplier added at run end.
const STAT_BONUS: String = "stakes_bonus_embers"
## Debug user argument: [code]--stakes=<id>:<rank>,<id>:<rank>[/code].
const DEBUG_ARG: String = "--stakes="

const CHAMPIONS: String = "champions"
const BOSS_FORMS: String = "boss_forms"
const ELITE_ESCORT: String = "elite_escort"
const THICK_HIDES: String = "thick_hides"
const DEAR_MERCHANTS: String = "dear_merchants"
const FEWER_HEARTHS: String = "fewer_hearths"
const THIN_BROTH: String = "thin_broth"
const LEAN_PURSES: String = "lean_purses"
const ILL_OMEN: String = "ill_omen"
const HOUSE_CUT: String = "house_cut"


# --- Catalogue -------------------------------------------------------------------

## True when [param db] holds the stakes balance section (test fixtures may not).
static func loaded(db: GameDb) -> bool:
	return db != null and db.balance_sections().has(SECTION)


## Every wager entry of the board, in board order (Array of Dictionaries).
static func wagers(db: GameDb) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not loaded(db):
		return out
	var list: Variant = db.balance_value(SECTION, "wagers", [])
	if list is Array:
		for w: Variant in list:
			if w is Dictionary and str((w as Dictionary).get("id", "")) != "":
				out.append(w)
	return out


## The wager entry [param id], or {}.
static func wager(db: GameDb, id: String) -> Dictionary:
	for w: Dictionary in wagers(db):
		if str(w["id"]) == id:
			return w
	return {}


## Every wager id, in board order.
static func ids(db: GameDb) -> Array[String]:
	var out: Array[String] = []
	for w: Dictionary in wagers(db):
		out.append(str(w["id"]))
	return out


## The highest rank of wager [param id] (0 when unknown).
static func max_rank(db: GameDb, id: String) -> int:
	var pts: Variant = wager(db, id).get("points", [])
	return (pts as Array).size() if pts is Array else 0


## The points of wager [param id] at [param rank] (0 when off or unknown).
static func points_at(db: GameDb, id: String, rank: int) -> int:
	var pts: Variant = wager(db, id).get("points", [])
	if rank <= 0 or not (pts is Array) or (pts as Array).is_empty():
		return 0
	return int(pts[mini(rank, (pts as Array).size()) - 1])


## The wager ids that make up Veteran Nights.
static func veteran_ids(db: GameDb) -> Array[String]:
	var out: Array[String] = []
	var v: Variant = db.balance_value(SECTION, "veteran_wagers", []) if loaded(db) else []
	if v is Array:
		for id: Variant in v:
			out.append(str(id))
	return out


## A clean copy of [param selection]: known ids only, ranks clamped to
## 1..max_rank, rank 0 dropped. Accepts any Variant (a save, a debug arg).
static func sanitize(db: GameDb, selection: Variant) -> Dictionary:
	var out: Dictionary = {}
	if not (selection is Dictionary):
		return out
	for k: Variant in selection:
		var id: String = str(k)
		var top: int = max_rank(db, id)
		var raw: Variant = selection[k]
		var r: int = int(raw) if (raw is int or raw is float) else (1 if (raw is bool and raw) else 0)
		if top > 0 and r > 0:
			out[id] = mini(r, top)
	return out


## Stake points of [param selection] (sanitised first).
static func points_of(db: GameDb, selection: Variant) -> int:
	var total: int = 0
	var clean: Dictionary = sanitize(db, selection)
	for id: Variant in clean:
		total += points_at(db, str(id), int(clean[id]))
	return total


## Points of every wager at its top rank.
static func max_points(db: GameDb) -> int:
	var total: int = 0
	for id: String in ids(db):
		total += points_at(db, id, max_rank(db, id))
	return total


## The Ember multiplier for [param points]: 1 + per_point x points, at most ember_mult_max.
static func ember_mult_for(db: GameDb, points: int) -> float:
	if not loaded(db):
		return 1.0
	var per: float = db.balance_float(SECTION, "ember_mult_per_point", 0.0)
	var top: float = db.balance_float(SECTION, "ember_mult_max", 1.0)
	return clampf(1.0 + per * float(maxi(points, 0)), 1.0, maxf(top, 1.0))


## Stake points from which a won night counts as two hands.
static func double_hand_points(db: GameDb) -> int:
	if not loaded(db):
		return 0
	return db.balance_int(SECTION, "double_hand_points", 0)


## The multiplier text ("1.45"): two decimals at most, no trailing zeros.
static func mult_text(mult: float) -> String:
	var s: String = "%.2f" % mult
	while s.ends_with("0"):
		s = s.left(s.length() - 1)
	return s.trim_suffix(".")


## A board word from balance.stakes.words with {keys} filled from [param args].
static func word(db: GameDb, key: String, args: Dictionary = {}) -> String:
	var text: String = db.balance_string(SECTION, "words." + key, "") if loaded(db) else ""
	for k: Variant in args:
		text = text.replace("{%s}" % str(k), str(args[k]))
	return text


## Stake points as the board writes them: "1 pt", "9 pts".
static func pts_text(db: GameDb, n: int) -> String:
	return word(db, "point_one") if n == 1 and word(db, "point_one") != "" else word(db, "points", {"points": n})


# --- The night ---------------------------------------------------------------------

## The night's wagers ({id: rank}); {} for none, a null run or an old save.
static func active(run: RunData) -> Dictionary:
	if run == null:
		return {}
	var v: Variant = run.run_flags.get(RUN_KEY, {})
	return (v as Dictionary) if v is Dictionary else {}


## The night's stake points (the snapshot taken at run start).
static func points(run: RunData) -> int:
	return int(run.run_flags.get(POINTS_KEY, 0)) if run != null else 0


## True when the night was started with wager [param id].
static func has(run: RunData, id: String) -> bool:
	return rank(run, id) > 0


## The night's rank of wager [param id] (0 when off).
static func rank(run: RunData, id: String) -> int:
	var v: Variant = active(run).get(id, 0)
	return int(v) if (v is int or v is float) else 0


## The per-rank number [param key] of wager [param id] at the night's rank,
## or [param fallback] when the wager is off or has no such number.
static func value(run: RunData, db: GameDb, id: String, key: String, fallback: float) -> float:
	var r: int = rank(run, id)
	if r <= 0:
		return fallback
	var list: Variant = wager(db, id).get(key, [])
	if not (list is Array) or (list as Array).is_empty():
		return fallback
	return float(list[mini(r, (list as Array).size()) - 1])


## The night's Ember multiplier.
static func ember_mult(run: RunData, db: GameDb) -> float:
	return ember_mult_for(db, points(run))


## True when Veteran champions roll this night. Runs saved before the board
## (no stakes key) keep their old [code]run_flags.veteran[/code].
static func champions_on(run: RunData, force: bool = VeteranGate.debug_forced()) -> bool:
	if force:
		return true
	if run == null:
		return false
	if not run.run_flags.has(RUN_KEY):
		return bool(run.run_flags.get(VeteranGate.RUN_FLAG, false))
	return has(run, CHAMPIONS)


## True when bosses may come in their Veteran forms this night (old saves as
## [method champions_on]).
static func boss_forms_on(run: RunData, force: bool = VeteranGate.debug_forced()) -> bool:
	if force:
		return true
	if run == null:
		return false
	if not run.run_flags.has(RUN_KEY):
		return bool(run.run_flags.get(VeteranGate.RUN_FLAG, false))
	return has(run, BOSS_FORMS)


## Sets the night's wagers at run start and applies the start rules (Ill
## Omen). [param options]: [code]stakes[/code] (id to rank) and
## [code]veteran[/code] (true adds the Veteran wagers). Wagers count only
## while [param gate_open] (the board is unlocked); the debug arguments
## [code]--veteran[/code] and [code]--stakes=[/code] always count.
## Writes run_flags stakes, stakes_points and veteran. Returns the wagers.
## True when the House Stakes board was open for this night (the Veteran
## gate), whatever was wagered. Old runs without the flag read false.
static func gate_was_open(run: RunData) -> bool:
	return run != null and bool(run.run_flags.get(GATE_KEY, false))


static func begin_run(run: RunData, db: GameDb, options: Dictionary, gate_open: bool) -> Dictionary:
	var sel: Dictionary = sanitize(db, options.get(RUN_KEY, {})) if gate_open else {}
	if bool(options.get("veteran", false)) or VeteranGate.debug_forced():
		for id: String in veteran_ids(db):
			sel[id] = maxi(int(sel.get(id, 0)), 1)
	sel.merge(debug_selection(db), true)
	sel = sanitize(db, sel)
	run.run_flags[RUN_KEY] = sel
	run.run_flags[GATE_KEY] = gate_open
	run.run_flags[POINTS_KEY] = points_of(db, sel)
	run.run_flags[VeteranGate.RUN_FLAG] = has(run, CHAMPIONS) or has(run, BOSS_FORMS)
	if has(run, ILL_OMEN):
		run.luck = mini(run.luck, int(value(run, db, ILL_OMEN, "luck_start", 0.0)))
	return sel


## Wagers from the debug argument [code]--stakes=id:rank,...[/code] (debug builds only).
static func debug_selection(db: GameDb, args: PackedStringArray = OS.get_cmdline_user_args()) -> Dictionary:
	if not OS.is_debug_build():
		return {}
	for a: String in args:
		if a.begins_with(DEBUG_ARG):
			return parse_arg(db, a.trim_prefix(DEBUG_ARG))
	return {}


## Parses "id:rank,id,id:rank" (a bare id is rank 1) into a clean selection.
static func parse_arg(db: GameDb, text: String) -> Dictionary:
	var raw: Dictionary = {}
	for part: String in text.split(",", false):
		var kv: PackedStringArray = part.strip_edges().split(":", true, 1)
		raw[kv[0]] = kv[1].to_int() if kv.size() > 1 else 1
	return sanitize(db, raw)


# --- Rules ---------------------------------------------------------------------------

## Thick Hides: scales the health of every body in [param bodies] (those with
## a [Health] in [code]health[/code]); full health stays full.
static func toughen(bodies: Array, run: RunData, db: GameDb) -> void:
	var mult: float = value(run, db, THICK_HIDES, "hp_mult", 1.0)
	if is_equal_approx(mult, 1.0):
		return
	for b: Variant in bodies:
		if b is Object and is_instance_valid(b):
			var h: Variant = (b as Object).get(&"health")
			if h is Health:
				(h as Health).set_max(hp_for((h as Health).max_hp, mult), true)


## Thick Hides formula: round(max_hp x hp_mult), at least 1.
static func hp_for(max_hp: int, mult: float) -> int:
	return maxi(1, roundi(float(max_hp) * mult))


## Dear Merchants: [param price] times the price multiplier, rounded, at least 1.
static func merchant_price(run: RunData, db: GameDb, price: int) -> int:
	var mult: float = value(run, db, DEAR_MERCHANTS, "price_mult", 1.0)
	if is_equal_approx(mult, 1.0):
		return price
	return maxi(1, roundi(float(price) * mult))


## The merchant's price breakdown part for Dear Merchants ("Stakes +15%"), or none.
static func price_note(run: RunData, db: GameDb) -> PackedStringArray:
	var mult: float = value(run, db, DEAR_MERCHANTS, "price_mult", 1.0)
	if is_equal_approx(mult, 1.0):
		return PackedStringArray()
	return PackedStringArray(["Stakes %+d%%" % roundi((mult - 1.0) * 100.0)])


## Thin Broth: the Rest heal share [param pct] after the wager.
static func rest_pct(run: RunData, db: GameDb, pct: float) -> float:
	return pct * value(run, db, THIN_BROTH, "rest_mult", 1.0)


## Lean Purses: gold dropped by a foe after the wager (floor, never below 0).
static func enemy_gold(run: RunData, db: GameDb, gold: int) -> int:
	var mult: float = value(run, db, LEAN_PURSES, "enemy_gold_mult", 1.0)
	if is_equal_approx(mult, 1.0):
		return gold
	return maxi(0, floori(float(gold) * mult))


## The map generator's option for Cold Hearths (0 when off).
static func map_options(run: RunData, db: GameDb) -> Dictionary:
	return {"fewer_hearths": int(value(run, db, FEWER_HEARTHS, "map_rank", 0.0))}


## The House's Cut: as a new act begins, takes floor(gold x cut_pct) and
## tells the player through [param emit] (a Bus emitter,
## [code]func(signal_name, args)[/code], optional). Returns the gold taken.
static func house_cut(run: RunData, db: GameDb, emit: Callable = Callable()) -> int:
	var pct: float = value(run, db, HOUSE_CUT, "cut_pct", 0.0)
	var take: int = cut_for(run.gold, pct)
	if take <= 0:
		return 0
	run.gold -= take
	run.run_stats[STAT_CUT] = int(run.run_stats.get(STAT_CUT, 0)) + take
	if emit.is_valid():
		emit.call(&"toast_requested", [word(db, "toast_cut", {"gold": take})])
	return take


## The House's Cut formula: floor(gold x pct), never negative.
static func cut_for(gold: int, pct: float) -> int:
	return maxi(0, floori(float(maxi(gold, 0)) * pct))


## The Embers banked after the stake multiplier: floor(embers x mult). Writes
## the extra into run_stats so the night-ends page can name it.
static func scale_embers(run: RunData, db: GameDb, embers: int) -> int:
	var out: int = floori(float(embers) * ember_mult(run, db))
	if run != null:
		run.run_stats[STAT_BONUS] = out - embers
	return out


## Hands a won night adds to the story: 2 at double_hand_points or more, else 1.
static func hands_for_win(run: RunData, db: GameDb) -> int:
	var need: int = double_hand_points(db)
	return 2 if need > 0 and points(run) >= need else 1
