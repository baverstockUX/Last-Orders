class_name StatTags
extends RefCounted
## Which stat an item buffs, for the stat colour marks (hud-and-menus.md rule
## 16; owner request 2026-12-06: "colour coded for the stat buff I get").
## Pure logic: the rules come from [code]balance/ui.json stat_marks[/code] and
## every answer is derived from the item's own data, so a new perk, relic,
## spell, consumable or weapon is tagged without touching this file.
##
## How an item resolves, in order:
## 1. An explicit [code]stat_tag[/code] field on the entry wins: a stat id,
##    a list of them, or [code]"none"[/code] (no shipped item needs one).
## 2. A weapon: every stat whose [code]scaling[/code] weight is at least
##    [code]weapon_scaling_min[/code], heaviest first.
## 3. Otherwise each effect that is a buff names a stat: its own
##    [code]stat[/code] field ([code]"all"[/code] names all four; aliases such
##    as trap saves map to Wits), else its modifier [code]key[/code], its
##    effect [code]type[/code] or its buff [code]id[/code] through the tables
##    in the data. Penalties never count: a negative value (a positive one for
##    [code]lower_is_better[/code] keys) or a [code]never_buffs[/code] key.
## The stats are ordered by how many effects name them, then by the fixed
## order Might, Finesse, Wits, Charm, so the answer never depends on
## dictionary order. More than [code]max_marks[/code] stats (Old Hand's "+1 on
## all checks") or none (heals, Luck, dice rules) is neutral: an empty list,
## shown with no mark and no colour.
## [codeblock]
## var tags := StatTags.of(GameData.db)
## tags.for_entry(GameData.db.perk("eagle_eye"))       # [&"finesse"]
## tags.for_entry(GameData.db.weapon("shortsword"))    # [&"might", &"finesse"]
## tags.for_entry(GameData.db.relic("weighted_die"))   # [] (neutral)
## [/codeblock]

## The four stats in their fixed order (d20-resolution.md R2).
const STATS: Array[StringName] = [&"might", &"finesse", &"wits", &"charm"]
## The balance section and key that hold the rules.
const SECTION: String = "ui"
const RULES_PATH: String = "stat_marks"
## Entry field that overrides the derivation (a stat id, a list, or "none").
const FIELD: String = "stat_tag"
const NONE: String = "none"
const ALL: String = "all"

static var _shared: StatTags
static var _shared_db_id: int = 0

var max_marks: int = 2
var weapon_scaling_min: float = 0.4
var _aliases: Dictionary = {}
var _modifier_keys: Dictionary = {}
var _effect_types: Dictionary = {}
var _buff_ids: Dictionary = {}
var _hook_actions: Dictionary = {}
var _lower_is_better: Array = []
var _never_buffs: Array = []


## Builds the resolver from a [code]stat_marks[/code] rules dictionary
## (see data/balance/ui.json); missing tables are empty.
func _init(rules: Dictionary = {}) -> void:
	max_marks = int(rules.get("max_marks", max_marks))
	weapon_scaling_min = float(rules.get("weapon_scaling_min", weapon_scaling_min))
	_aliases = _dict(rules.get("stat_aliases"))
	_modifier_keys = _dict(rules.get("modifier_keys"))
	_effect_types = _dict(rules.get("effect_types"))
	_buff_ids = _dict(rules.get("buff_ids"))
	_hook_actions = _dict(rules.get("hook_actions"))
	_lower_is_better = _list(rules.get("lower_is_better"))
	_never_buffs = _list(rules.get("never_buffs"))


## The resolver for [param db]'s rules, built once per loaded database.
static func of(db: GameDb) -> StatTags:
	if db == null:
		return StatTags.new()
	if _shared == null or _shared_db_id != db.get_instance_id():
		var rules: Variant = db.balance_value(SECTION, RULES_PATH, {})
		var merged: Dictionary = (rules as Dictionary).duplicate() if rules is Dictionary else {}
		# Build hooks that buff a stat (balance builds.hook_stats): a heavier
		# swing is Might, mana is Wits, gold is Charm.
		if BuildIdentity.enabled(db):
			merged["hook_actions"] = db.balance_value(BuildIdentity.SECTION, "hook_stats", {})
		_shared = StatTags.new(merged)
		_shared_db_id = db.get_instance_id()
	return _shared


## True when [param stat] is one of the four stats.
static func is_stat(stat: StringName) -> bool:
	return STATS.has(stat)


## The stats a data entry (perk, relic, spell, consumable or weapon) buffs:
## one or two stat ids, or an empty list for a neutral item.
func for_entry(entry: Dictionary) -> Array[StringName]:
	if entry.has(FIELD):
		return explicit(entry[FIELD])
	if entry.get("scaling") is Dictionary:
		return for_scaling(entry["scaling"] as Dictionary)
	var effects: Variant = entry.get("effects", [])
	return for_effects(effects if effects is Array else [])


## The stats of the entry [param id] of data type [param type]
## (&"perks", &"relics", &"spells", &"consumables", &"weapons") in
## [param db]; neutral when the entry is missing.
func for_id(db: GameDb, type: StringName, id: String) -> Array[StringName]:
	if db == null or id.is_empty():
		return []
	return for_entry(db.entry(type, id))


## The stats a list of effect dictionaries buffs (see the class notes).
func for_effects(effects: Array) -> Array[StringName]:
	return collapse(weights(effects))


## How many buffing effects name each stat ({stat: count}), before the
## neutral rule; for tests and tooling.
func weights(effects: Array) -> Dictionary:
	var counts: Dictionary = {}
	for e: Variant in effects:
		if not e is Dictionary:
			continue
		for stat: StringName in effect_stats(e as Dictionary):
			counts[stat] = int(counts.get(stat, 0)) + 1
	return counts


## The stats one effect buffs (empty when it buffs none or is a penalty).
func effect_stats(e: Dictionary) -> Array[StringName]:
	var key: String = str(e.get("key", ""))
	if _never_buffs.has(key) or not _is_buff(e, key):
		return []
	if e.has("stat"):
		var named: Array[StringName] = _named_stats(str(e["stat"]))
		if not named.is_empty():
			return named
	var stat: String = ""
	if not key.is_empty():
		stat = str(_modifier_keys.get(key, ""))
	if stat.is_empty():
		stat = str(_effect_types.get(str(e.get("type", "")), ""))
	if stat.is_empty() and str(e.get("type", "")) == "build_hook":
		stat = str(_hook_actions.get(str(e.get("action", "")), ""))
	if stat.is_empty() and str(e.get("type", "")) == "buff":
		stat = str(_buff_ids.get(str(e.get("id", "")), ""))
	var out: Array[StringName] = []
	if is_stat(StringName(stat)):
		out.append(StringName(stat))
	return out


## A weapon's stats: every stat whose weight in [param scaling] reaches
## [member weapon_scaling_min], heaviest first (ties in the fixed order).
func for_scaling(scaling: Dictionary) -> Array[StringName]:
	var picked: Array[StringName] = []
	for stat: StringName in STATS:
		if float(scaling.get(String(stat), 0.0)) >= weapon_scaling_min:
			picked.append(stat)
	picked.sort_custom(func(a: StringName, b: StringName) -> bool:
		var wa: float = float(scaling.get(String(a), 0.0))
		var wb: float = float(scaling.get(String(b), 0.0))
		if not is_equal_approx(wa, wb):
			return wa > wb
		return STATS.find(a) < STATS.find(b))
	return picked if picked.size() <= max_marks else []


## Orders the counted stats ({stat: count}) most named first, ties in the
## fixed order, and applies the neutral rule (none, or more than
## [member max_marks]).
func collapse(counts: Dictionary) -> Array[StringName]:
	var picked: Array[StringName] = []
	for stat: StringName in STATS:
		if int(counts.get(stat, 0)) > 0:
			picked.append(stat)
	if picked.is_empty() or picked.size() > max_marks:
		return []
	picked.sort_custom(func(a: StringName, b: StringName) -> bool:
		var ca: int = int(counts.get(a, 0))
		var cb: int = int(counts.get(b, 0))
		if ca != cb:
			return ca > cb
		return STATS.find(a) < STATS.find(b))
	return picked


## An explicit [code]stat_tag[/code] value as stats: a stat id, a list of
## them, or "none"; unknown ids are dropped and the neutral rule applies.
func explicit(value: Variant) -> Array[StringName]:
	var raw: Array = value if value is Array else [value]
	var counts: Dictionary = {}
	for v: Variant in raw:
		if str(v) == NONE:
			return []
		for stat: StringName in _named_stats(str(v)):
			counts[stat] = 1
	return collapse(counts)


func _named_stats(value: String) -> Array[StringName]:
	var out: Array[StringName] = []
	if value == ALL:
		out.assign(STATS)
		return out
	var id: String = str(_aliases.get(value, value))
	if is_stat(StringName(id)):
		out.append(StringName(id))
	return out


# A modifier buffs when its value points the good way: up, or down for the
# lower_is_better keys. Effects without a number (hooks, spells) count.
func _is_buff(e: Dictionary, key: String) -> bool:
	var v: Variant = e.get("value", e.get("amount", null))
	if not (v is int or v is float):
		return true
	var x: float = float(v)
	if _lower_is_better.has(key):
		return x < 0.0
	return x > 0.0


static func _dict(v: Variant) -> Dictionary:
	return v if v is Dictionary else {}


static func _list(v: Variant) -> Array:
	return v if v is Array else []
