class_name LedgerLog
extends RefCounted
## The tavern Ledger's record (design/gdd/ledger.md): which foes were met and
## felled, which relics were found, which Tales were told, the last nights
## and the lifetime tallies. A pure model over one Dictionary, normally
## [member ProfileData.ledger], so it saves with the profile and survives a
## new story. No autoloads, no file access, no randomness.
##
## The stored block (every key optional; junk is repaired on first use):
## [codeblock]
## {"v": 1, "nights_total": 12,
##  "foes": {"cellar_grunt": {"met": 9, "felled": 31}, "iron_warden": {"met": 1, "felled": 0}},
##  "relics": {"weighted_die": 2},
##  "tales": {"rat_court": {"told": 3, "completed": 1, "won": 0, "best_act": 2, "best_row": 5}},
##  "nights": [{"n": 12, "class": "newcomer", "tale": "rat_court", "act": 2, "row": 5,
##              "outcome": "death", "killer": "eel_lurker", "weapon": "spear", "level": 6,
##              "kills": 41, "embers": 37}],
##  "stats": {"nights": 12, "wins": 1, "nat20": 14, "nat1": 9, "felled": 310, "embers": 402},
##  "weapons": {"spear": 7}, "classes": {"newcomer": 12}, "killers": {"eel_lurker": 3}}
## [/codeblock]
## A Veteran boss form is its own foe: its key is the form id.
##
## Usage:
## [codeblock]
## var log := LedgerLog.of(profile)
## log.record_met("cellar_grunt")
## log.record_felled("cellar_grunt")
## log.record_roll(20)
## LedgerLog.record_run_end(profile, db, run, result)   # RunFlow, at run end
## var met: int = log.foe_met("cellar_grunt")
## [/codeblock]

## Version of the stored block.
const VERSION: int = 1
## Past nights kept when the caller gives no cap (balance.ledger.nights_kept).
const DEFAULT_NIGHTS_KEPT: int = 20
## Run outcomes ([RunFlow] outcome ids).
const OUTCOME_VICTORY: String = "victory"
const OUTCOME_DEATH: String = "death"
const OUTCOME_ABANDON: String = "abandon"
## The d20 faces the tallies count.
const NATURAL_HIGH: int = 20
const NATURAL_LOW: int = 1
## Lifetime tallies ([method stat] names).
const STAT_NIGHTS: String = "nights"
const STAT_WINS: String = "wins"
const STAT_DEATHS: String = "deaths"
const STAT_ABANDONS: String = "abandons"
const STAT_DEEPEST_ACT: String = "deepest_act"
const STAT_DEEPEST_ROW: String = "deepest_row"
const STAT_NAT20: String = "nat20"
const STAT_NAT1: String = "nat1"
const STAT_FELLED: String = "felled"
const STAT_BOSSES: String = "bosses_felled"
const STAT_EMBERS: String = "embers"
const STAT_GOLD: String = "gold"
const STAT_BEST_LEVEL: String = "best_level"
const STAT_TALES_DONE: String = "tales_completed"

## Past nights kept; older ones fall off the front.
var nights_kept: int = DEFAULT_NIGHTS_KEPT

var _d: Dictionary


## Wraps [param store] (edited in place). [param p_nights_kept] below 1 keeps
## the default.
func _init(store: Dictionary = {}, p_nights_kept: int = DEFAULT_NIGHTS_KEPT) -> void:
	_d = store
	if p_nights_kept > 0:
		nights_kept = p_nights_kept
	_repair()


## The Ledger of [param profile] (its [code]ledger[/code] block, edited in place).
static func of(profile: ProfileData, p_nights_kept: int = DEFAULT_NIGHTS_KEPT) -> LedgerLog:
	return LedgerLog.new(profile.ledger, p_nights_kept)


## The one line a run end needs: writes the night that just ended into
## [param profile]'s Ledger and returns its ordinal. [param db] gives the cap
## on past nights (balance.ledger.nights_kept) and may be null.
static func record_run_end(profile: ProfileData, db: GameDb, run: RunData, result: Dictionary) -> int:
	if profile == null or run == null:
		return 0
	var cap: int = DEFAULT_NIGHTS_KEPT
	if db != null and db.balance_sections().has("ledger"):
		cap = db.balance_int("ledger", "nights_kept", DEFAULT_NIGHTS_KEPT)
	return of(profile, cap).record_night(night_of(run, result))


## The one line a relic pickup needs: marks [param relic_id] found.
static func note_relic(profile: ProfileData, relic_id: String) -> void:
	if profile != null:
		of(profile).record_relic(relic_id)


## The night record for a run that just ended, from the run and RunFlow's
## result dictionary (see [method record_night] for the keys).
static func night_of(run: RunData, result: Dictionary) -> Dictionary:
	var beaten: Variant = result.get("bosses_beaten", [])
	var relic_ids: Variant = result.get("relic_ids", [])
	return {
		"class": run.class_id,
		"background": run.background_id,
		"tale": run.tale_id,
		"tale_completed": result.get("tale_completed", false) == true,
		"act": int(result.get("act", run.act)),
		"row": int(result.get("row", run.row)),
		"outcome": str(result.get("outcome", OUTCOME_DEATH)),
		"killer": str(result.get("killed_by", "")),
		"weapon": run.weapon_id,
		"level": int(result.get("level", run.level)),
		"kills": int(result.get("kills", 0)),
		"embers": int(result.get("embers", 0)),
		"gold": int(result.get("gold_earned", 0)),
		"bosses": (beaten as Array).size() if beaten is Array else 0,
		"relics": (relic_ids as Array).duplicate() if relic_ids is Array else [],
	}


# ---------------------------------------------------------------- recording

## A foe (an enemy id, or a Veteran boss form id) stepped into the room.
func record_met(foe_id: String) -> void:
	if foe_id.is_empty():
		return
	var f: Dictionary = _foe_row(foe_id)
	f["met"] = int(f["met"]) + 1


## A foe was felled. A foe felled without being met first counts as met once.
func record_felled(foe_id: String, boss: bool = false) -> void:
	if foe_id.is_empty():
		return
	var f: Dictionary = _foe_row(foe_id)
	f["felled"] = int(f["felled"]) + 1
	if int(f["met"]) < 1:
		f["met"] = 1
	_add_stat(STAT_FELLED, 1)
	if boss:
		_add_stat(STAT_BOSSES, 1)


## A relic came into the hero's hands (found; nights carried counts at run end).
func record_relic(relic_id: String) -> void:
	if relic_id.is_empty():
		return
	var relics: Dictionary = _d["relics"]
	if not relics.has(relic_id):
		relics[relic_id] = 0


## A d20 showed [param natural]: counts natural 20s and natural 1s.
func record_roll(natural: int) -> void:
	if natural == NATURAL_HIGH:
		_add_stat(STAT_NAT20, 1)
	elif natural == NATURAL_LOW:
		_add_stat(STAT_NAT1, 1)


## A night ended. [param night] keys (all optional): class, background, tale,
## tale_completed, act, row, outcome, killer, weapon, level, kills, embers,
## gold, bosses, relics (ids carried at the end). Updates the past nights
## (capped at [member nights_kept]), the Tale's row, the relics and the
## tallies. Returns the night's ordinal ("Night 12").
func record_night(night: Dictionary) -> int:
	var n: int = nights_total() + 1
	_d["nights_total"] = n
	var outcome: String = str(night.get("outcome", OUTCOME_DEATH))
	var act: int = maxi(_int(night.get("act")), 0)
	var row: int = maxi(_int(night.get("row")), 0)
	var row_out: Dictionary = {
		"n": n, "class": str(night.get("class", "")), "background": str(night.get("background", "")),
		"tale": str(night.get("tale", "")), "tale_completed": night.get("tale_completed", false) == true,
		"act": act, "row": row, "outcome": outcome, "killer": str(night.get("killer", "")),
		"weapon": str(night.get("weapon", "")), "level": maxi(_int(night.get("level")), 0),
		"kills": maxi(_int(night.get("kills")), 0), "embers": maxi(_int(night.get("embers")), 0),
	}
	var nights: Array = _d["nights"]
	nights.append(row_out)
	while nights.size() > nights_kept:
		nights.pop_front()
	_add_stat(STAT_NIGHTS, 1)
	match outcome:
		OUTCOME_VICTORY:
			_add_stat(STAT_WINS, 1)
		OUTCOME_ABANDON:
			_add_stat(STAT_ABANDONS, 1)
		_:
			_add_stat(STAT_DEATHS, 1)
			_bump(_d["killers"], row_out["killer"])
	_add_stat(STAT_EMBERS, row_out["embers"])
	_add_stat(STAT_GOLD, maxi(_int(night.get("gold")), 0))
	if deeper(act, row, stat(STAT_DEEPEST_ACT), stat(STAT_DEEPEST_ROW)):
		_d["stats"][STAT_DEEPEST_ACT] = act
		_d["stats"][STAT_DEEPEST_ROW] = row
	if int(row_out["level"]) > stat(STAT_BEST_LEVEL):
		_d["stats"][STAT_BEST_LEVEL] = row_out["level"]
	_bump(_d["weapons"], row_out["weapon"])
	_bump(_d["classes"], row_out["class"])
	var relic_ids: Variant = night.get("relics", [])
	if relic_ids is Array:
		for id: Variant in relic_ids:
			_bump(_d["relics"], str(id))
	_record_tale(row_out)
	return n


# ---------------------------------------------------------------- queries

## Nights ever ended (the next night's ordinal minus one).
func nights_total() -> int:
	return maxi(_int(_d.get("nights_total")), 0)


## Times [param foe_id] was met.
func foe_met(foe_id: String) -> int:
	return _int((_d["foes"].get(foe_id, {}) as Dictionary).get("met")) if _d["foes"].get(foe_id) is Dictionary else 0


## Times [param foe_id] was felled.
func foe_felled(foe_id: String) -> int:
	return _int((_d["foes"].get(foe_id, {}) as Dictionary).get("felled")) if _d["foes"].get(foe_id) is Dictionary else 0


## True once [param foe_id] was met or felled.
func foe_seen(foe_id: String) -> bool:
	return foe_met(foe_id) > 0 or foe_felled(foe_id) > 0


## Nights that ended with [param foe_id] as the killer.
func deaths_to(foe_id: String) -> int:
	return _int(_d["killers"].get(foe_id))


## True once [param relic_id] was found.
func relic_found(relic_id: String) -> bool:
	return _d["relics"].has(relic_id)


## Nights that ended with [param relic_id] in the pack.
func relic_nights(relic_id: String) -> int:
	return _int(_d["relics"].get(relic_id))


## True once [param tale_id] was told (a night with it ended).
func tale_told(tale_id: String) -> bool:
	return tale_row(tale_id).get("told", 0) > 0


## The Tale's row: {"told", "completed", "won", "best_act", "best_row",
## "best_outcome"} (zeros and "" when never told).
func tale_row(tale_id: String) -> Dictionary:
	var out: Dictionary = {"told": 0, "completed": 0, "won": 0, "best_act": 0, "best_row": 0, "best_outcome": ""}
	var raw: Variant = _d["tales"].get(tale_id)
	if raw is Dictionary:
		for k: String in ["told", "completed", "won", "best_act", "best_row"]:
			out[k] = maxi(_int((raw as Dictionary).get(k)), 0)
		out["best_outcome"] = str((raw as Dictionary).get("best_outcome", ""))
	return out


## The past nights, newest first (copies).
func nights() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var stored: Array = _d["nights"]
	for i: int in range(stored.size() - 1, -1, -1):
		if stored[i] is Dictionary:
			out.append((stored[i] as Dictionary).duplicate(true))
	return out


## A lifetime tally (0 when unset); see the STAT_ constants.
func stat(stat_name: String) -> int:
	return maxi(_int(_d["stats"].get(stat_name)), 0)


## The weapon carried on the most nights ("" when none). Ties go to the
## id that sorts first, so the answer never flickers.
func favourite_weapon() -> String:
	return top_of(_d["weapons"])


## The class played on the most nights ("" when none).
func favourite_class() -> String:
	return top_of(_d["classes"])


## The foe that ended the most nights ("" when none).
func nemesis() -> String:
	return top_of(_d["killers"])


## The foe felled most often ("" when none).
func most_felled() -> String:
	var counts: Dictionary = {}
	for id: Variant in _d["foes"]:
		counts[str(id)] = foe_felled(str(id))
	return top_of(counts)


## How many of [param ids] were seen (foes), for "12 of 34" headings.
func foes_seen_in(ids: Array) -> int:
	var n: int = 0
	for id: Variant in ids:
		if foe_seen(str(id)):
			n += 1
	return n


## How many of [param ids] were found (relics).
func relics_found_in(ids: Array) -> int:
	var n: int = 0
	for id: Variant in ids:
		if relic_found(str(id)):
			n += 1
	return n


## How many of [param ids] were told (Tales).
func tales_told_in(ids: Array) -> int:
	var n: int = 0
	for id: Variant in ids:
		if tale_told(str(id)):
			n += 1
	return n


## True when nothing was ever written.
func is_empty() -> bool:
	return nights_total() == 0 and (_d["foes"] as Dictionary).is_empty() and (_d["relics"] as Dictionary).is_empty() \
		and (_d["stats"] as Dictionary).is_empty()


## The stored block (the live Dictionary, as saved).
func data() -> Dictionary:
	return _d


# ---------------------------------------------------------------- helpers

## True when (act, row) is deeper than (best_act, best_row).
static func deeper(act: int, row: int, best_act: int, best_row: int) -> bool:
	return act > best_act or (act == best_act and row > best_row)


## The key of [param counts] (id to int) with the highest positive count;
## ties go to the id that sorts first. "" when there is none.
static func top_of(counts: Dictionary) -> String:
	var best: String = ""
	var best_n: int = 0
	var keys: Array = counts.keys()
	keys.sort()
	for k: Variant in keys:
		var n: int = _int(counts[k])
		if n > best_n and not str(k).is_empty():
			best_n = n
			best = str(k)
	return best


func _record_tale(night: Dictionary) -> void:
	var id: String = str(night["tale"])
	if id.is_empty():
		return
	var t: Dictionary = tale_row(id)
	t["told"] = int(t["told"]) + 1
	if bool(night["tale_completed"]):
		t["completed"] = int(t["completed"]) + 1
		_add_stat(STAT_TALES_DONE, 1)
	var won: bool = str(night["outcome"]) == OUTCOME_VICTORY
	if won:
		t["won"] = int(t["won"]) + 1
	# Best result: a win beats any loss; between equals the deeper night wins.
	var best_won: bool = str(t["best_outcome"]) == OUTCOME_VICTORY
	var better: bool = str(t["best_outcome"]).is_empty() or (won and not best_won) \
		or (won == best_won and deeper(int(night["act"]), int(night["row"]), int(t["best_act"]), int(t["best_row"])))
	if better:
		t["best_act"] = night["act"]
		t["best_row"] = night["row"]
		t["best_outcome"] = night["outcome"]
	_d["tales"][id] = t


func _foe_row(foe_id: String) -> Dictionary:
	var foes: Dictionary = _d["foes"]
	if not foes.get(foe_id) is Dictionary:
		foes[foe_id] = {"met": 0, "felled": 0}
	var f: Dictionary = foes[foe_id]
	f["met"] = maxi(_int(f.get("met")), 0)
	f["felled"] = maxi(_int(f.get("felled")), 0)
	return f


func _add_stat(stat_name: String, amount: int) -> void:
	_d["stats"][stat_name] = stat(stat_name) + amount


static func _bump(counts: Dictionary, id: Variant) -> void:
	var key: String = str(id)
	if key.is_empty():
		return
	counts[key] = maxi(_int(counts.get(key)), 0) + 1


# Makes the block safe to use: every table exists and has the right type.
# Unknown keys and unknown ids are left alone (a newer or older build's data).
func _repair() -> void:
	_d["v"] = VERSION
	_d["nights_total"] = maxi(_int(_d.get("nights_total")), 0)
	for table: String in ["foes", "relics", "tales", "stats", "weapons", "classes", "killers"]:
		if not _d.get(table) is Dictionary:
			_d[table] = {}
	if not _d.get("nights") is Array:
		_d["nights"] = []
	var nights: Array = _d["nights"]
	for i: int in range(nights.size() - 1, -1, -1):
		if not nights[i] is Dictionary:
			nights.remove_at(i)
	while nights.size() > nights_kept:
		nights.pop_front()
	# A save edited by hand may hold fewer nights in the total than in the list.
	_d["nights_total"] = maxi(int(_d["nights_total"]), nights.size())


static func _int(v: Variant) -> int:
	if v is int:
		return v
	if v is float:
		return int(v)
	if v is String and (v as String).is_valid_int():
		return (v as String).to_int()
	return 0
