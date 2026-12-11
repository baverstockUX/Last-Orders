class_name BuildIdentity
extends RefCounted
## What the run's build is (design/gdd/scorecard/builds.md): six families in
## balance section [code]builds[/code] (gambler, bruiser, spellwright,
## fumbler, purse, bulwark). Every perk and relic names one in its
## [code]family[/code] field. A family's count is the relics the run owns of
## it (spent ones included) plus the distinct perks taken of it; its set
## bonuses switch on at 2 and 3 items and stay on (they are cumulative: at 3
## both bonuses apply). Set bonus effects use the build vocabulary, so
## [ModifierStack] and [RelicHooks] read them like any relic.
##
## Pure and static: every answer is derived from [RunData] and [GameDb].
## Without a [code]builds[/code] balance section (old test fixtures) there
## are no families and every answer is empty.
## [codeblock]
## var s: Dictionary = BuildIdentity.summary(RunState.data, GameData.db)
## if s["family_id"] != "":
##     badge.text = s["name"]                       # "The Gambler"
## var lead: String = BuildIdentity.leading_family(run, db)   # offers lean towards it
## [/codeblock]

## The balance section.
const SECTION: String = "builds"
## Hook source prefix of a set bonus ("set:gambler:2").
const SOURCE_PREFIX: String = "set:"
## The run_flags key holding set bonus hook state (per family and tier).
const STATE_KEY: String = "set_state"


## True when [param db] defines build families.
static func enabled(db: GameDb) -> bool:
	return db != null and db.balance_sections().has(SECTION)


## Family ids in display order.
static func family_ids(db: GameDb) -> Array[String]:
	var out: Array[String] = []
	if not enabled(db):
		return out
	var order: Variant = db.balance_value(SECTION, "family_order", [])
	if order is Array:
		for f: Variant in order:
			out.append(str(f))
	return out


## The definition of [param family] ({} when unknown).
static func family(db: GameDb, family_id: String) -> Dictionary:
	if not enabled(db) or family_id == "":
		return {}
	var v: Variant = db.balance_value(SECTION, "families." + family_id, {})
	return v if v is Dictionary else {}


## The family of a perk or relic entry ("" when it names none).
static func family_of(entry: Dictionary) -> String:
	return str(entry.get("family", ""))


## The family's palette colour (Bone when unknown).
static func colour(db: GameDb, family_id: String) -> Color:
	var hex: String = str(family(db, family_id).get("colour", ""))
	return Color.from_string(hex, UiPalette.BONE) if hex != "" else UiPalette.BONE


## The family's short name ("Gambler"), or "" when unknown.
static func short_name(db: GameDb, family_id: String) -> String:
	return str(family(db, family_id).get("short", family_id.capitalize()))


## The set tiers of [param family_id], ascending ([2, 3]).
static func tiers(db: GameDb, family_id: String) -> Array[int]:
	var out: Array[int] = []
	var sets: Variant = family(db, family_id).get("sets", {})
	if sets is Dictionary:
		for k: Variant in sets:
			out.append(int(str(k)))
	out.sort()
	return out


## The set bonus of [param family_id] at [param tier] ({"text", "effects"}).
static func set_bonus(db: GameDb, family_id: String, tier: int) -> Dictionary:
	var sets: Variant = family(db, family_id).get("sets", {})
	if sets is Dictionary and (sets as Dictionary).has(str(tier)):
		var b: Variant = sets[str(tier)]
		return b if b is Dictionary else {}
	return {}


## Family id to item count for [param run]: owned relics, distinct perks
## and the carried keepsake. Every family appears, in display order.
static func counts(run: RunData, db: GameDb) -> Dictionary:
	var out: Dictionary = {}
	for f: String in family_ids(db):
		out[f] = 0
	if out.is_empty() or run == null:
		return out
	for r: Dictionary in run.relics:
		var f: String = family_of(db.relic(str(r.get("id", ""))))
		if out.has(f):
			out[f] = int(out[f]) + 1
	for p: String in ModifierStack.perk_counts(run):
		var f: String = family_of(db.perk(p))
		if out.has(f):
			out[f] = int(out[f]) + 1
	# The carried keepsake counts as one item of its family.
	var keepsake_family: String = str(Keepsakes.held(run).get("family", ""))
	if out.has(keepsake_family):
		out[keepsake_family] = int(out[keepsake_family]) + 1
	return out


## The tiers of [param family_id] switched on at [param count] items.
static func active_tiers_for(db: GameDb, family_id: String, count: int) -> Array[int]:
	var out: Array[int] = []
	for t: int in tiers(db, family_id):
		if count >= t:
			out.append(t)
	return out


## Every active set bonus as a hook owner:
## [code]{"source": "set:gambler:2", "family", "tier", "text", "effects"}[/code],
## in family order then tier order.
static func active_sets(run: RunData, db: GameDb) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var c: Dictionary = counts(run, db)
	for f: String in c:
		for t: int in active_tiers_for(db, f, int(c[f])):
			var b: Dictionary = set_bonus(db, f, t)
			out.append({"source": "%s%s:%d" % [SOURCE_PREFIX, f, t], "family": f, "tier": t,
				"text": str(b.get("text", "")), "effects": b.get("effects", [])})
	return out


## Every effect of every active set bonus (for [ModifierStack]).
static func set_effects(run: RunData, db: GameDb) -> Array:
	var out: Array = []
	for s: Dictionary in active_sets(run, db):
		out.append_array(s["effects"])
	return out


## The family the run leans towards: the highest count of at least one
## item; ties go to the earlier family in display order. "" when none.
static func leading_family(run: RunData, db: GameDb) -> String:
	var c: Dictionary = counts(run, db)
	var best: String = ""
	var best_n: int = 0
	for f: String in c:
		if int(c[f]) > best_n:
			best = f
			best_n = int(c[f])
	return best


## The weight multiplier offers give items of [param family_id]: lead_bias,
## or offer.signature_lead_bias once that family holds signature_pull_at
## items (build-progression.md A2). 1.0 without builds.
static func offer_bias(run: RunData, db: GameDb, family_id: String) -> float:
	if not enabled(db):
		return 1.0
	var bias: float = db.balance_float(SECTION, "offer.lead_bias", 1.0)
	if family_id == "" or run == null:
		return bias
	var pull_at: int = db.balance_int(SECTION, "signature_pull_at", 0)
	if pull_at > 0 and int(counts(run, db).get(family_id, 0)) >= pull_at:
		return db.balance_float(SECTION, "offer.signature_lead_bias", bias)
	return bias


## The Signature tier of [param family_id] (its set at signature_items items),
## or 0 when the family has none (build-progression.md A1).
static func signature_tier(db: GameDb, family_id: String) -> int:
	if not enabled(db):
		return 0
	var n: int = db.balance_int(SECTION, "signature_items", 0)
	return n if n > 0 and tiers(db, family_id).has(n) else 0


## What the run is, for the HUD badge, cards and build page:
## [codeblock]
## {"family_id": "gambler",          # "" until a family holds badge_min_items
##  "name": "The Gambler", "short": "Gambler", "colour": Color,
##  "count": 2, "counts": {"gambler": 2, ...},
##  "set_bonuses_active": [{"family", "tier", "text"}],   # every family
##  "next": {"tier": 3, "need": 1, "text": "..."}}        # the named family's next set, {} at the top
## [/codeblock]
static func summary(run: RunData, db: GameDb) -> Dictionary:
	var c: Dictionary = counts(run, db)
	var out: Dictionary = {"family_id": "", "name": "", "short": "", "colour": UiPalette.BONE, "count": 0,
		"counts": c, "set_bonuses_active": [], "next": {}}
	for s: Dictionary in active_sets(run, db):
		(out["set_bonuses_active"] as Array).append({"family": s["family"], "tier": s["tier"], "text": s["text"]})
	var lead: String = leading_family(run, db)
	var min_items: int = db.balance_int(SECTION, "badge_min_items", 2) if enabled(db) else 2
	if lead == "" or int(c.get(lead, 0)) < min_items:
		return out
	var def: Dictionary = family(db, lead)
	out["family_id"] = lead
	out["name"] = str(def.get("name", lead.capitalize()))
	out["short"] = short_name(db, lead)
	out["colour"] = colour(db, lead)
	out["count"] = int(c[lead])
	out["next"] = next_set(db, lead, int(c[lead]))
	return out


## The next set of [param family_id] above [param count] items:
## {"tier", "need", "text"}, or {} when every set is on.
static func next_set(db: GameDb, family_id: String, count: int) -> Dictionary:
	for t: int in tiers(db, family_id):
		if count < t:
			return {"tier": t, "need": t - count, "text": str(set_bonus(db, family_id, t).get("text", ""))}
	return {}


## The card line for an item of [param family_id] offered to [param run]:
## "GAMBLER 1>2" means taking it brings the family from 1 to 2 items, and
## a trailing " SET" says that crosses a set tier. "" without a family.
static func card_progress(run: RunData, db: GameDb, family_id: String, already_owned: bool = false) -> String:
	if family(db, family_id).is_empty():
		return ""
	var now: int = int(counts(run, db).get(family_id, 0))
	var after: int = now if already_owned else now + 1
	var label: String = short_name(db, family_id).to_upper()
	if after == now:
		return "%s %d" % [label, now]
	var crosses: bool = tiers(db, family_id).has(after)
	return "%s %d>%d%s" % [label, now, after, " SET" if crosses else ""]


## Hook state of the set bonus [param source], kept in run_flags so it
## survives a save.
static func state_for(run: RunData, source: String) -> Dictionary:
	if not (run.run_flags.get(STATE_KEY) is Dictionary):
		run.run_flags[STATE_KEY] = {}
	var all: Dictionary = run.run_flags[STATE_KEY]
	if not (all.get(source) is Dictionary):
		all[source] = {}
	return all[source]
