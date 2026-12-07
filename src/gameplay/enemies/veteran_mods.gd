class_name VeteranMods
extends RefCounted
## Veteran Nights content rules for enemies (design/gdd/veterans-and-classes.md
## rules 3 and 4), all numbers from [code]data/balance/veteran.json[/code]:
## champion affixes and boss forms. Both are applied to a copy of the
## enemies.json entry before [method EnemyDef.from_entry] builds the def, so
## the rest of the enemy code sees ordinary data. Pure and static.
##
## Fairness: cooldown multipliers are floored at [code]cooldown_floor[/code]
## (0.75) and nothing here ever lowers a [code]telegraph_s[/code].
##
## Markers written into the entry's [code]params[/code] (read by EnemyDef):
## [code]champion[/code] (affix id), [code]champion_name[/code],
## [code]champion_rim[/code] (hex), [code]bonus_embers[/code],
## [code]boss_form[/code] (form id), [code]form_tint[/code] (hex),
## [code]form_tint_amount[/code].
##
## Usage:
## [codeblock]
## var entry: Dictionary = VeteranMods.apply(db, db.enemy("cellar_warden"), {"boss_form": "iron_warden"})
## var name: String = VeteranMods.boss_name(db, "cellar_warden", "iron_warden")  # "The Iron Warden"
## [/codeblock]

## Balance section.
const SECTION: String = "veteran"


## The affix entry for [param affix_id] (with its "id"), or {}.
static func affix(db: GameDb, affix_id: String) -> Dictionary:
	var all: Variant = db.balance_value(SECTION, "affixes", {}) if db != null else {}
	if affix_id == "" or affix_id.begins_with("_") or not (all is Dictionary) or not (all as Dictionary).get(affix_id) is Dictionary:
		return {}
	var out: Dictionary = (all[affix_id] as Dictionary).duplicate(true)
	out["id"] = affix_id
	return out


## Every affix id, sorted (stable draw order).
static func affix_ids(db: GameDb) -> Array[String]:
	var out: Array[String] = []
	var all: Variant = db.balance_value(SECTION, "affixes", {}) if db != null else {}
	if all is Dictionary:
		for k: Variant in all:
			if not str(k).begins_with("_") and all[k] is Dictionary:
				out.append(str(k))
	out.sort()
	return out


## Champion chance for a normal enemy in [param act].
static func champion_chance(db: GameDb, act: int) -> float:
	var list: Variant = db.balance_value(SECTION, "champion_chance", [])
	if not (list is Array) or (list as Array).is_empty():
		return 0.0
	return float(list[clampi(act - 1, 0, (list as Array).size() - 1)])


## Draws one affix id by weight from [param stream] of [param streams] ("" when none).
static func roll_affix(db: GameDb, streams: RngStreams, stream: StringName) -> String:
	var ids: Array[String] = affix_ids(db)
	var weights: Array = []
	for id: String in ids:
		weights.append(float(affix(db, id).get("weight", 0)))
	var i: int = streams.pick_weighted(stream, weights)
	return ids[i] if i >= 0 else ""


## The forms of [param boss_id] (Array of Dictionaries), or [].
static func forms(db: GameDb, boss_id: String) -> Array:
	var v: Variant = db.balance_value(SECTION, "boss_forms." + boss_id, []) if db != null and boss_id != "" else []
	return v if v is Array else []


## The form [param form_id] of [param boss_id], or {}.
static func form(db: GameDb, boss_id: String, form_id: String) -> Dictionary:
	if form_id == "":
		return {}
	for f: Variant in forms(db, boss_id):
		if f is Dictionary and str(f.get("id", "")) == form_id:
			return f
	return {}


## Rolls [code]boss_form_chance[/code] then a form of [param boss_id], both
## from [param stream]. Returns the form id or "".
static func roll_form(db: GameDb, boss_id: String, streams: RngStreams, stream: StringName) -> String:
	var list: Array = forms(db, boss_id)
	if list.is_empty():
		return ""
	if streams.range_float(stream, 0.0, 1.0) >= db.balance_float(SECTION, "boss_form_chance", 0.0):
		return ""
	var weights: Array = []
	for f: Variant in list:
		weights.append(float((f as Dictionary).get("weight", 1)) if f is Dictionary else 0.0)
	var i: int = streams.pick_weighted(stream, weights)
	return str(list[i].get("id", "")) if i >= 0 else ""


## The veteran boss pool of [param act] as {"ids": [...], "weights": [...]}, ids sorted.
static func boss_pool(db: GameDb, act: int) -> Dictionary:
	var ids: Array = []
	var weights: Array = []
	var pool: Variant = db.balance_value(SECTION, "boss_pools.%d" % act, {})
	if pool is Dictionary:
		var keys: Array = (pool as Dictionary).keys()
		keys.sort()
		for k: Variant in keys:
			if str(k).begins_with("_") or not db.has_entry(&"enemies", str(k)):
				continue
			ids.append(str(k))
			weights.append(float(pool[k]))
	return {"ids": ids, "weights": weights}


## The boss's name as the map and the boss bar show it: the form's name when
## [param form_id] is a form of [param boss_id], else the enemy's name.
static func boss_name(db: GameDb, boss_id: String, form_id: String = "") -> String:
	var f: Dictionary = form(db, boss_id, form_id)
	if not f.is_empty() and str(f.get("name", "")) != "":
		return str(f["name"])
	var e: Dictionary = db.enemy(boss_id) if db != null and boss_id != "" else {}
	return str(e.get("display_name", e.get("name", "")))


## The boss name for a map node's [param content] ({"boss_id", "boss_form"}):
## the form's name when it has a known form, else the enemy's name.
static func node_boss_name(db: GameDb, content: Dictionary) -> String:
	var boss_id: String = str(content.get("boss_id", ""))
	var form_id: String = str(content.get("boss_form", ""))
	if form_id != "" and not form(db, boss_id, form_id).is_empty():
		return boss_name(db, boss_id, form_id)
	return str(db.enemy(boss_id).get("name", "")) if db != null and boss_id != "" else ""


## The effective cooldown multiplier: never below [code]cooldown_floor[/code].
static func cooldown_mult(db: GameDb, mult: float) -> float:
	return maxf(mult, db.balance_float(SECTION, "cooldown_floor", 0.75))


## An attack def from [param spec]: an inline def, or
## [code]{"from": "<enemy_id>.<attack_id>", ...overrides}[/code] borrowed by
## reference. Returns {} when the reference does not resolve.
static func resolve_attack(db: GameDb, spec: Dictionary) -> Dictionary:
	if not spec.has("from"):
		return spec.duplicate(true)
	var ref: PackedStringArray = str(spec["from"]).split(".", true, 1)
	if ref.size() != 2 or not db.has_entry(&"enemies", ref[0]):
		push_warning("VeteranMods: unknown attack reference '%s'" % spec["from"])
		return {}
	for a: Variant in EnemyDef.unmark(db.enemy(ref[0])).get("attacks", []):
		if a is Dictionary and str(a.get("id", "")) == ref[1]:
			var out: Dictionary = (a as Dictionary).duplicate(true)
			var over: Dictionary = spec.duplicate(true)
			over.erase("from")
			return merge_attack(out, over)
	push_warning("VeteranMods: unknown attack reference '%s'" % spec["from"])
	return {}


## [param attack] with [param over] merged in: "params" merge key by key, any
## other field replaces, and a telegraph_s shorter than the authored one is ignored.
static func merge_attack(attack: Dictionary, over: Dictionary) -> Dictionary:
	var out: Dictionary = attack.duplicate(true)
	for k: Variant in over:
		var key: String = str(k)
		if key == "params" and over[k] is Dictionary:
			var p: Dictionary = (out.get("params", {}) as Dictionary).duplicate(true)
			p.merge(over[k], true)
			out["params"] = p
		elif key == "telegraph_s":
			out["telegraph_s"] = maxf(float(out.get("telegraph_s", 0.0)), float(over[k]))
		else:
			out[key] = over[k]
	return out


## A copy of [param raw] with the Veteran options applied. [param options]:
## [code]champion[/code] (affix id) and [code]boss_form[/code] (form id).
## Unknown ids leave the entry unchanged.
static func apply(db: GameDb, raw: Dictionary, options: Dictionary) -> Dictionary:
	var entry: Dictionary = EnemyDef.unmark(raw).duplicate(true)
	var form_id: String = str(options.get("boss_form", ""))
	if form_id != "":
		entry = _apply_form(db, entry, form(db, str(entry.get("id", "")), form_id))
	var champ: String = str(options.get("champion", ""))
	if champ != "":
		entry = _apply_champion(db, entry, affix(db, champ))
	return entry


static func _params(entry: Dictionary) -> Dictionary:
	var p: Dictionary = (entry.get("params", {}) as Dictionary).duplicate(true)
	entry["params"] = p
	return p


static func _scale_cooldowns(db: GameDb, entry: Dictionary, mult: float) -> void:
	if is_equal_approx(mult, 1.0):
		return
	var m: float = cooldown_mult(db, mult)
	for a: Variant in entry.get("attacks", []):
		if a is Dictionary:
			a["cooldown_s"] = float(a.get("cooldown_s", 1.0)) * m


static func _apply_form(db: GameDb, entry: Dictionary, f: Dictionary) -> Dictionary:
	if f.is_empty():
		return entry
	entry["hp"] = floori(float(entry.get("hp", 1)) * float(f.get("hp_mult", 1.0)))
	var move: float = float(f.get("move_mult", 1.0))
	entry["move_speed"] = float(entry.get("move_speed", 0)) * move
	entry["damage_taken_mult"] = float(entry.get("damage_taken_mult", 1.0)) * float(f.get("damage_taken_mult", 1.0))
	entry["gold_tier"] = roundi(float(entry.get("gold_tier", 0)) * float(f.get("gold_mult", 1.0)))
	entry["display_name"] = str(f.get("name", entry.get("display_name", "")))
	var p: Dictionary = _params(entry)
	if p.has("p2_speed"):
		p["p2_speed"] = float(p["p2_speed"]) * move
	p["boss_form"] = str(f.get("id", ""))
	p["form_tint"] = str(f.get("tint", ""))
	p["form_tint_amount"] = float(f.get("tint_amount", 0.3))
	var overrides: Dictionary = f.get("attack_overrides", {})
	var attacks: Array = []
	for a: Variant in entry.get("attacks", []):
		if a is Dictionary:
			var ad: Dictionary = a
			if overrides.get(str(ad.get("id", ""))) is Dictionary:
				ad = merge_attack(ad, overrides[str(ad["id"])])
			attacks.append(ad)
	for spec: Variant in f.get("add_attacks", []):
		if spec is Dictionary:
			var ad: Dictionary = resolve_attack(db, spec)
			if not ad.is_empty():
				attacks.append(ad)
	var dmg: float = float(f.get("damage_mult", 1.0))
	if not is_equal_approx(dmg, 1.0):
		for ad: Dictionary in attacks:
			ad["damage"] = roundi(float(ad.get("damage", 0)) * dmg)
	entry["attacks"] = attacks
	_scale_cooldowns(db, entry, float(f.get("cooldown_mult", 1.0)))
	return entry


static func _apply_champion(db: GameDb, entry: Dictionary, a: Dictionary) -> Dictionary:
	if a.is_empty():
		return entry
	entry["hp"] = floori(float(entry.get("hp", 1)) * float(a.get("hp_mult", 1.0)))
	entry["move_speed"] = float(entry.get("move_speed", 0)) * float(a.get("speed_mult", 1.0))
	entry["damage_taken_mult"] = float(entry.get("damage_taken_mult", 1.0)) * float(a.get("damage_taken_mult", 1.0))
	entry["knock_mult"] = float(entry.get("knock_mult", 1.0)) * float(a.get("knock_mult", 1.0))
	entry["poise"] = int(entry.get("poise", 0)) + int(a.get("poise_add", 0))
	entry["gold_tier"] = roundi(float(entry.get("gold_tier", 0)) * float(a.get("gold_mult", 1.0)))
	var xp_mult: float = db.balance_float(SECTION, "champion_xp_mult", 1.0)
	entry["base_xp"] = floori(float(entry.get("base_xp", entry.get("xp", 0))) * xp_mult)
	var size: float = float(a.get("size_mult", 1.0))
	var b: Array = entry.get("body", [])
	if b.size() == 2 and not is_equal_approx(size, 1.0):
		entry["body"] = [roundf(float(b[0]) * size), roundf(float(b[1]) * size)]
	_scale_cooldowns(db, entry, float(a.get("cooldown_mult", 1.0)))
	var p: Dictionary = _params(entry)
	p["champion"] = str(a.get("id", ""))
	p["champion_name"] = str(a.get("name", ""))
	p["champion_rim"] = str(a.get("rim", ""))
	p["bonus_embers"] = int(a.get("bonus_embers", 0))
	if not is_equal_approx(size, 1.0):
		p["art_scale"] = size
	if bool(a.get("after_images", false)):
		p["after_images"] = true
	var from: String = str(a.get("death_patch_from", ""))
	if from != "" and db.has_entry(&"enemies", from):
		var patch: Variant = EnemyDef.unmark(db.enemy(from)).get("params", {}).get("death_patch", null)
		if patch is Dictionary:
			p["death_patch"] = (patch as Dictionary).duplicate(true)
	if bool(a.get("embers_fx", false)):
		p["tint"] = "ember"
	return entry
