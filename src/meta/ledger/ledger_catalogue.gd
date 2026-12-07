class_name LedgerCatalogue
extends RefCounted
## What the tavern Ledger lists and how it words it (design/gdd/ledger.md):
## every foe (each enemy and each Veteran boss form), relic and Tale in the
## game data, joined with the player's [LedgerLog], plus the lines of the
## Past Nights and Tally pages. Pure: built from plain dictionaries, so it
## runs in tests without the data files.
##
## Usage:
## [codeblock]
## var cat := LedgerCatalogue.from_db(db, LedgerLog.of(profile))
## for foe: Dictionary in cat.foes():
##     print(foe["name"], foe["seen"])
## [/codeblock]

## Section ids, in tab order.
const SECTIONS: Array[String] = ["foes", "relics", "tales", "nights", "stats"]
## Foe tiers in book order.
const TIER_ORDER: Array[String] = ["normal", "elite", "boss"]

var log: LedgerLog
## balance.ledger (words under "text", layout under "book").
var cfg: Dictionary = {}

var _enemies: Array = []
var _forms: Dictionary = {}
var _relics: Array = []
var _tales: Array = []
var _names: Dictionary = {}
var _act_names: Array = []


## [param sources] keys (all optional): "enemies", "relics", "tales" (Arrays
## of data entries), "boss_forms" (balance.veteran.boss_forms), "weapons",
## "classes", "backgrounds" (Arrays of entries with id and name), "act_names"
## (Array of Strings, Act 1 first).
func _init(p_log: LedgerLog, p_cfg: Dictionary, sources: Dictionary) -> void:
	log = p_log if p_log != null else LedgerLog.new()
	cfg = p_cfg
	_enemies = _array(sources.get("enemies"))
	_relics = _array(sources.get("relics"))
	_tales = _array(sources.get("tales"))
	_forms = sources.get("boss_forms", {}) if sources.get("boss_forms") is Dictionary else {}
	_act_names = _array(sources.get("act_names"))
	for kind: String in ["weapons", "classes", "backgrounds", "enemies", "tales", "relics"]:
		for e: Variant in _array(sources.get(kind)):
			if e is Dictionary and (e as Dictionary).has("id"):
				_names[kind + ":" + str(e["id"])] = str((e as Dictionary).get("display_name", (e as Dictionary).get("name", e["id"])))
	for boss_id: Variant in _forms:
		for f: Variant in _array(_forms[boss_id]):
			if f is Dictionary and (f as Dictionary).has("id"):
				_names["enemies:" + str(f["id"])] = str((f as Dictionary).get("name", f["id"]))


## The catalogue over the loaded game data.
static func from_db(db: GameDb, p_log: LedgerLog) -> LedgerCatalogue:
	var ledger_cfg: Dictionary = db.balance("ledger") if db.balance_sections().has("ledger") else {}
	var forms: Variant = db.balance_value("veteran", "boss_forms", {}) if db.balance_sections().has("veteran") else {}
	var backgrounds: Variant = db.balance_value("meta", "backgrounds", []) if db.balance_sections().has("meta") else []
	return LedgerCatalogue.new(p_log, ledger_cfg, {
		"enemies": db.entries(&"enemies"), "relics": db.entries(&"relics"), "tales": db.entries(&"tales"),
		"weapons": db.entries(&"weapons"), "classes": db.entries(&"classes"),
		"boss_forms": forms, "backgrounds": backgrounds,
		"act_names": db.balance_value("meta", "act_names", []) if db.balance_sections().has("meta") else [],
	})


# ---------------------------------------------------------------- words

## The words at dotted [param path] under balance.ledger.text, else [param fallback].
func text(path: String, fallback: String = "") -> String:
	var node: Variant = cfg.get("text", {})
	for part: String in path.split("."):
		if not node is Dictionary or not (node as Dictionary).has(part):
			return fallback
		node = (node as Dictionary)[part]
	return str(node) if node is String else fallback


## A number from balance.ledger.book at dotted [param path], else [param fallback].
func book_num(path: String, fallback: float) -> float:
	var node: Variant = cfg.get("book", {})
	for part: String in path.split("."):
		if not node is Dictionary or not (node as Dictionary).has(part):
			return fallback
		node = (node as Dictionary)[part]
	return float(node) if (node is float or node is int) else fallback


## "once", "never" or "%d times" for [param n], worded by [param group]
## ("foe" or "tale").
func times(group: String, n: int) -> String:
	if n <= 0:
		return text(group + ".never", "never")
	if n == 1:
		return text(group + ".once", "once")
	return _fmt(text(group + ".times", "%d times"), [n])


## The shown name of [param id] of [param kind] ("weapons", "classes",
## "backgrounds", "enemies", "tales", "relics"); an unknown id reads as
## itself with spaces ("old_thing" is "Old Thing").
func name_of(kind: String, id: String) -> String:
	if id.is_empty():
		return ""
	return str(_names.get(kind + ":" + id, id.capitalize()))


## What the tavern calls [param act] ("the Cellars"), else "Act 2".
func act_name(act: int) -> String:
	if act >= 1 and act <= _act_names.size() and not str(_act_names[act - 1]).is_empty():
		return str(_act_names[act - 1])
	return _fmt(text("foe.act", "Act %d"), [act])


## The line under a foe's name: "Boss, the Cellars", or "Veteran form of
## The Cellar Warden"; an unseen foe gives only its kind.
func foe_kind_line(foe: Dictionary) -> String:
	var tier: String = str(foe.get("tier", "normal"))
	var kind: String = text("foe.tiers." + tier, tier.capitalize())
	if not bool(foe.get("seen", false)):
		return kind
	if tier == "form":
		return _fmt(text("foe.form_of", "Veteran form of %s"), [str(foe.get("of", ""))])
	return _fmt(text("foe.kind_line", "%s, %s"), [kind, act_name(int(foe.get("act", 1)))])


# ---------------------------------------------------------------- lists

## Every foe in book order (act, then normal, elite, boss; a boss's Veteran
## forms follow it). Each: {"id" (the Ledger key), "enemy_id", "form_id",
## "name", "tier" ("normal", "elite", "boss" or "form"), "act", "seen",
## "met", "felled", "deaths", "line", "of" (base boss name for a form)}.
## An unseen foe keeps its real name out of "name" ("???").
func foes() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	# Data order is kept between equals (sort_custom alone is not stable).
	var sorted: Array = _stable_by_act_tier()
	for e: Variant in sorted:
		if not e is Dictionary:
			continue
		var d: Dictionary = e
		var id: String = str(d.get("id", ""))
		if id.is_empty():
			continue
		var base_name: String = str(d.get("display_name", d.get("name", id.capitalize())))
		out.append(_foe_row(id, id, "", base_name, str(d.get("tier", "normal")), _act_of(d), ""))
		for f: Variant in _array(_forms.get(id)):
			if f is Dictionary and (f as Dictionary).has("id"):
				var fid: String = str(f["id"])
				out.append(_foe_row(fid, id, fid, str((f as Dictionary).get("name", fid.capitalize())), "form", _act_of(d), base_name))
	return out


## Every relic in data order. Each: {"id", "name", "rarity", "description",
## "found", "nights"}; an unfound relic's name and description are hidden.
func relics() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e: Variant in _relics:
		if not e is Dictionary or str((e as Dictionary).get("id", "")).is_empty():
			continue
		var d: Dictionary = e
		var id: String = str(d["id"])
		var found: bool = log.relic_found(id)
		out.append({
			"id": id, "found": found, "nights": log.relic_nights(id), "rarity": str(d.get("rarity", "common")),
			"name": str(d.get("name", id.capitalize())) if found else text("relic.unfound_name", "???"),
			"description": str(d.get("description", "")) if found else text("relic.unfound_line", ""),
		})
	return out


## Every Tale in data order. Each: {"id", "name", "told", "completed",
## "won", "best" (worded best night), "line"}; an untold Tale is hidden.
func tales() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e: Variant in _tales:
		if not e is Dictionary or str((e as Dictionary).get("id", "")).is_empty():
			continue
		var d: Dictionary = e
		var id: String = str(d["id"])
		var row: Dictionary = log.tale_row(id)
		var told: bool = int(row["told"]) > 0
		var best: String = ""
		if told:
			best = text("tale.best_won", "Won the hand") if str(row["best_outcome"]) == LedgerLog.OUTCOME_VICTORY \
				else _fmt(text("tale.best_depth", "Act %d, row %d"), [int(row["best_act"]), int(row["best_row"])])
		out.append({
			"id": id, "seen": told, "told": int(row["told"]), "completed": int(row["completed"]), "won": int(row["won"]),
			"name": str(d.get("name", id.capitalize())) if told else text("tale.untold_name", "???"),
			"line": str(d.get("ledger_text", "")) if told else text("tale.untold_line", ""),
			"best": best,
		})
	return out


## The past nights, newest first, worded. Each: {"n", "title" ("Night 12"),
## "outcome" (id), "outcome_text", "who" ("The Newcomer, Spear"),
## "tale", "depth" ("Act 2, row 5"), "end" ("Felled by Eel Lurker" or the
## outcome)}.
func nights() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for night: Dictionary in log.nights():
		out.append(night_lines(night))
	return out


## One stored night worded (see [method nights]).
func night_lines(night: Dictionary) -> Dictionary:
	var outcome: String = str(night.get("outcome", LedgerLog.OUTCOME_DEATH))
	var outcome_text: String = text("night.outcomes." + outcome, outcome.capitalize())
	var hero: String = name_of("classes", str(night.get("class", "")))
	var weapon: String = name_of("weapons", str(night.get("weapon", "")))
	var who: String = hero
	if not hero.is_empty() and not weapon.is_empty():
		who = _fmt(text("night.who", "%s, %s"), [hero, weapon])
	elif hero.is_empty():
		who = weapon
	var tale_id: String = str(night.get("tale", ""))
	var end: String = outcome_text
	if outcome == LedgerLog.OUTCOME_DEATH:
		var killer: String = str(night.get("killer", ""))
		end = text("night.killed_unknown", "Felled in the dark") if killer.is_empty() \
			else _fmt(text("night.killed_by", "Felled by %s"), [name_of("enemies", killer)])
	return {
		"n": int(night.get("n", 0)),
		"title": _fmt(text("night.ordinal", "Night %d"), [int(night.get("n", 0))]),
		"outcome": outcome, "outcome_text": outcome_text, "who": who,
		"tale": name_of("tales", tale_id) if not tale_id.is_empty() else text("night.no_tale", "No tale told"),
		"depth": _fmt(text("night.depth", "Act %d, row %d"), [int(night.get("act", 0)), int(night.get("row", 0))]),
		"end": end,
	}


## The Tally page's rows, only what the Ledger records. Each: {"id",
## "label", "value" (text), "number" (int to count up to, or -1 for words)}.
## [param side] "left" is the counts, "right" the habits and collections.
func stat_rows(side: String = "left") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if side == "left":
		for id: String in [LedgerLog.STAT_NIGHTS, LedgerLog.STAT_WINS, LedgerLog.STAT_DEATHS, LedgerLog.STAT_FELLED,
				LedgerLog.STAT_BOSSES, LedgerLog.STAT_NAT20, LedgerLog.STAT_NAT1, LedgerLog.STAT_EMBERS, LedgerLog.STAT_GOLD]:
			out.append(_count_row(id, log.stat(id)))
		return out
	var none: String = text("none", "None yet")
	var deepest: String = none
	if log.stat(LedgerLog.STAT_DEEPEST_ACT) > 0:
		deepest = _fmt(text("stats.deepest_value", "Act %d, row %d"), [log.stat(LedgerLog.STAT_DEEPEST_ACT), log.stat(LedgerLog.STAT_DEEPEST_ROW)])
	out.append({"id": "deepest", "label": text("stats.deepest", "Deepest reached"), "value": deepest, "number": -1})
	out.append(_count_row(LedgerLog.STAT_BEST_LEVEL, log.stat(LedgerLog.STAT_BEST_LEVEL)))
	out.append(_word_row("favourite_weapon", name_of("weapons", log.favourite_weapon()), none))
	out.append(_word_row("favourite_class", name_of("classes", log.favourite_class()), none))
	out.append(_word_row("nemesis", name_of("enemies", log.nemesis()), none))
	out.append(_word_row("most_felled", name_of("enemies", log.most_felled()), none))
	var of_text: String = text("stats.of", "%d of %d")
	var all_foes: Array = foe_ids()
	out.append({"id": "foes_met", "label": text("stats.foes_met", "Kinds of foe met"),
		"value": _fmt(of_text, [log.foes_seen_in(all_foes), all_foes.size()]), "number": -1})
	var relic_ids: Array = _ids(_relics)
	out.append({"id": "relics_found", "label": text("stats.relics_found", "Relics found"),
		"value": _fmt(of_text, [log.relics_found_in(relic_ids), relic_ids.size()]), "number": -1})
	out.append(_count_row(LedgerLog.STAT_TALES_DONE, log.stat(LedgerLog.STAT_TALES_DONE)))
	return out


## Every foe key the book lists (enemy ids and form ids).
func foe_ids() -> Array:
	var out: Array = []
	for e: Variant in _enemies:
		if e is Dictionary and not str((e as Dictionary).get("id", "")).is_empty():
			out.append(str(e["id"]))
			for f: Variant in _array(_forms.get(str(e["id"]))):
				if f is Dictionary and (f as Dictionary).has("id"):
					out.append(str(f["id"]))
	return out


## Foe keys with no line under text.foes (a data check for tests).
func foes_without_line() -> Array:
	var out: Array = []
	for id: Variant in foe_ids():
		if text("foes." + str(id), "").is_empty():
			out.append(id)
	return out


## The count line under a section's heading ("12 of 34 met").
func section_count(section: String) -> String:
	var fmt: String = text("sections.%s.count" % section, "")
	match section:
		"foes":
			var ids: Array = foe_ids()
			return _fmt(fmt, [log.foes_seen_in(ids), ids.size()])
		"relics":
			var rids: Array = _ids(_relics)
			return _fmt(fmt, [log.relics_found_in(rids), rids.size()])
		"tales":
			var tids: Array = _ids(_tales)
			return _fmt(fmt, [log.tales_told_in(tids), tids.size()])
		"nights":
			return _fmt(fmt, [log.nights().size()])
	return fmt


# ---------------------------------------------------------------- paging

## Spreads needed for [param items] at [param per_spread] each (at least 1).
static func spread_count(items: int, per_spread: int) -> int:
	return maxi(1, ceili(float(maxi(items, 0)) / float(maxi(per_spread, 1))))


## The spread that holds item [param index].
static func spread_of(index: int, per_spread: int) -> int:
	return maxi(index, 0) / maxi(per_spread, 1)


## Rows that fit a page of [param section] at [param text_scale_pct]:
## book.<section>.rows, or rows_text_150 from 125 percent up (the Text size
## setting stops at 150).
func rows_for(section: String, text_scale_pct: int) -> int:
	var rows: int = int(book_num(section + ".rows", 6.0))
	if text_scale_pct >= 125:
		rows = int(book_num(section + ".rows_text_150", float(maxi(rows * 2 / 3, 1))))
	return maxi(rows, 1)


## The item reached from [param index] by a step of ([param dx], [param dy])
## in a grid of [param columns] holding [param count] items, [param per_page]
## to a page. Stepping off the left or right edge moves to the neighbouring
## page (same row, far column) when it exists. Returns [param index] when
## there is nowhere to go.
static func grid_step(index: int, dx: int, dy: int, columns: int, count: int, per_page: int) -> int:
	if count <= 0:
		return 0
	columns = maxi(columns, 1)
	per_page = maxi(per_page, columns)
	var page: int = index / per_page
	var local: int = index - page * per_page
	var col: int = local % columns
	var row: int = local / columns
	var rows: int = per_page / columns
	if dy != 0:
		var to_row: int = row + signi(dy)
		if to_row < 0 or to_row >= rows:
			return index
		var to: int = page * per_page + to_row * columns + col
		return to if to < count else index
	if dx > 0:
		if col < columns - 1:
			return index + 1 if index + 1 < count else index
		var first: int = (page + 1) * per_page
		if first >= count:
			return index
		return mini(first + row * columns, count - 1)
	if dx < 0:
		if col > 0:
			return index - 1
		if page == 0:
			return index
		return mini((page - 1) * per_page + row * columns + columns - 1, count - 1)
	return index


# ---------------------------------------------------------------- helpers

func _foe_row(key: String, enemy_id: String, form_id: String, shown_name: String, tier: String, act: int, base_name: String) -> Dictionary:
	var seen: bool = log.foe_seen(key)
	return {
		"id": key, "enemy_id": enemy_id, "form_id": form_id, "tier": tier, "act": act, "seen": seen,
		"met": log.foe_met(key), "felled": log.foe_felled(key), "deaths": log.deaths_to(key),
		"name": shown_name if seen else text("foe.unseen_name", "???"),
		"line": text("foes." + key, "") if seen else text("foe.unseen_line", ""),
		"of": base_name if seen else "",
	}


func _stable_by_act_tier() -> Array:
	var keyed: Array = []
	for i: int in _enemies.size():
		var e: Variant = _enemies[i]
		if e is Dictionary:
			keyed.append([_act_of(e) * 1000000 + maxi(TIER_ORDER.find(str((e as Dictionary).get("tier", "normal"))), 0) * 10000 + i, e])
	keyed.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]))
	var out: Array = []
	for k: Array in keyed:
		out.append(k[1])
	return out


func _count_row(id: String, n: int) -> Dictionary:
	return {"id": id, "label": text("stats." + id, id.capitalize()), "value": UiFormatLite.thousands(n), "number": n}


func _word_row(id: String, value: String, none: String) -> Dictionary:
	return {"id": id, "label": text("stats." + id, id.capitalize()), "value": value if not value.is_empty() else none, "number": -1}


static func _act_of(e: Dictionary) -> int:
	var v: Variant = e.get("act", 1)
	return int(v) if (v is int or v is float) else 9


static func _ids(list: Array) -> Array:
	var out: Array = []
	for e: Variant in list:
		if e is Dictionary and not str((e as Dictionary).get("id", "")).is_empty():
			out.append(str(e["id"]))
	return out


static func _array(v: Variant) -> Array:
	return v if v is Array else []


# A format that never raises: a pattern with the wrong placeholders reads as itself.
static func _fmt(pattern: String, args: Array) -> String:
	if pattern.count("%d") + pattern.count("%s") != args.size():
		return pattern
	return pattern % args


## Number wording kept beside the catalogue so it needs no UI class.
class UiFormatLite:
	## [param n] with thousands separators ("12,345").
	static func thousands(n: int) -> String:
		var s: String = str(absi(n))
		var out: String = ""
		while s.length() > 3:
			out = "," + s.right(3) + out
			s = s.left(s.length() - 3)
		return ("-" if n < 0 else "") + s + out
