class_name DeathRecap
extends RefCounted
## "What got you": the death recap on the night-ends page
## (design/gdd/scorecard/recap-restart.md). Pure: the night's result (with
## the [DamageLog] snapshot stamped on it as [code]result.recap[/code]), the
## content database and [code]balance.recap[/code] in, a plain description
## out; [ResultsRecapCard] draws it.
##
## Seconds in the advice are written "0.6" + [constant NBSP] + "s" (a
## [code]{tell}[/code] or [code]{room_s}[/code] carries its unit).
##
## The description:
## [codeblock]
## {"has": true,
##  "killing": {"id": "drowned_thrall", "kind": "enemy", "tier": "normal", "name": "Drowned Thrall",
##              "attack": "Swipe", "damage": 19, "hp": 14, "lethal": true, "tell": 0.55,
##              "states": ["swing"], "state_words": ["Mid-swing"], "entry": {...enemy entry}},
##  "timeline": [{"name": "Cellar Archer", "attack": "Arrow", "damage": 10, "lethal": false}, ...],
##  "top": {"id": "drowned_thrall", "name": "Drowned Thrall", "damage": 61, "pct": 54, "hits": 4},
##  "advice": {"rule": "swing_into_tell", "text": "Drowned Thrall's Swipe winds up for 0.55 s. ..."}}
## [/codeblock]
## [code]has[/code] is false when there is nothing to tell (no log: an old
## save, a win, a walk-out); the page then keeps the plain killer card.
##
## The advice is ONE line, chosen by the first rule of
## [code]advice.order[/code] whose every test passes (see [method matches]).
## [codeblock]
## var recap: Dictionary = DeathRecap.build(result, db, db.balance("recap"))
## if recap["has"]: card.setup(recap, layout)
## [/codeblock]


## A no-break space: a number and its unit stay on one line.
const NBSP: String = "\u00a0"


## Builds the recap of [param result] (see the class notes).
static func build(result: Dictionary, db: GameDb, cfg: Dictionary) -> Dictionary:
	var empty: Dictionary = {"has": false, "killing": {}, "timeline": [], "top": {}, "advice": {}}
	var snap: Dictionary = result.get("recap", {}) if result.get("recap") is Dictionary else {}
	var raw: Array = snap.get("hits", []) if snap.get("hits") is Array else []
	if str(result.get("outcome", "")) != "death" or raw.is_empty():
		return empty
	var hits: Array[Dictionary] = []
	for h: Variant in raw:
		if h is Dictionary:
			hits.append(DamageLog.make(h))
	if hits.is_empty():
		return empty
	var shown: int = maxi(1, int(_sub(cfg, "log").get("shown_hits", 5)))
	var last: Dictionary = hits[hits.size() - 1]
	var killing: Dictionary = describe_hit(last, db, cfg)
	var timeline: Array[Dictionary] = []
	for h: Dictionary in hits.slice(maxi(0, hits.size() - shown)):
		timeline.append(describe_hit(h, db, cfg))
	var top: Dictionary = top_source(snap, db, cfg)
	var facts: Dictionary = facts_for(result, last, killing, top, snap, db, cfg)
	var advice: Dictionary = pick_advice(_sub(cfg, "advice"), facts, _placeholders(killing, top, facts, db, cfg), "%s|%d" % [str(result.get("seed_code", "")), int(result.get("run_id", 0))])
	return {"has": true, "killing": killing, "timeline": timeline, "top": top, "advice": advice}


## Words for one logged [param hit]: id, kind, tier, name, attack, damage,
## hp, lethal, tell (the hit's own, else the attack's authored wind-up),
## states and their words, group (melee, ranged, area), akind and the enemy
## entry.
static func describe_hit(hit: Dictionary, db: GameDb, cfg: Dictionary) -> Dictionary:
	var words: Dictionary = _sub(cfg, "words")
	var id: String = str(hit.get("src", ""))
	var kind: String = str(hit.get("kind", DamageLog.KIND_UNKNOWN))
	var entry: Dictionary = db.enemy(id) if kind == DamageLog.KIND_ENEMY and id != "" and db.has_entry(&"enemies", id) else {}
	if kind == DamageLog.KIND_ENEMY and entry.is_empty():
		kind = DamageLog.KIND_UNKNOWN
	var out: Dictionary = {"id": id, "kind": kind, "tier": "", "name": "", "attack": "", "akind": str(hit.get("akind", "")),
		"group": "", "damage": int(hit.get("dmg", 0)), "hp": int(hit.get("hp", 0)), "lethal": int(hit.get("hp_after", 1)) <= 0,
		"tell": float(hit.get("tell", 0.0)), "states": (hit.get("st", []) as Array).duplicate(), "state_words": [],
		"on": bool(hit.get("on", true)), "room_s": float(hit.get("t", -1.0)), "entry": entry, "atk": str(hit.get("atk", ""))}
	match kind:
		DamageLog.KIND_ENEMY:
			out["tier"] = str(entry.get("tier", "normal"))
			out["name"] = str(entry.get("display_name", entry.get("name", id.capitalize())))
			var attack: Dictionary = enemy_attack(entry, str(out["atk"]), str(out["akind"]))
			if out["atk"] == "" and not attack.is_empty():
				out["atk"] = str(attack.get("id", ""))
			if out["akind"] == "":
				out["akind"] = str(attack.get("kind", ""))
			if float(out["tell"]) <= 0.0:
				out["tell"] = float(attack.get("telegraph_s", 0.0))
			out["attack"] = attack_name(cfg, id, str(out["atk"]), words)
			if str(hit.get("via", "")) == "patch":
				out["attack"] = str(words.get("patch", "{attack}")).format({"attack": out["attack"]})
		DamageLog.KIND_HAZARD:
			out["tier"] = "hazard"
			var hz: Dictionary = _sub(_sub(cfg, "hazards"), id)
			out["name"] = str(hz.get("name", id.capitalize()))
			out["attack"] = str(hz.get("attack", out["name"]))
			var rule: String = str(hz.get("rule", ""))
			if rule != "" and float(out["tell"]) <= 0.0:
				out["tell"] = db.balance_float("rooms", "hazards.%s.warning_s" % rule, 0.0)
		_:
			out["name"] = str(words.get("unknown_name", ""))
			out["attack"] = str(words.get("unknown_attack", ""))
	out["group"] = str(_sub(cfg, "attack_groups").get(str(out["akind"]), ""))
	var state_words: Dictionary = _sub(words, "states")
	for s: Variant in out["states"]:
		if state_words.has(str(s)):
			(out["state_words"] as Array).append(str(state_words[str(s)]))
	if kind == DamageLog.KIND_ENEMY and not bool(out["on"]) and state_words.has("off_screen"):
		(out["state_words"] as Array).append(str(state_words["off_screen"]))
	return out


## The attack of enemy [param entry] with id [param attack_id]; else its
## only attack of [param kind_hint], else its only damaging attack; else {}.
static func enemy_attack(entry: Dictionary, attack_id: String, kind_hint: String = "") -> Dictionary:
	var attacks: Array = entry.get("attacks", []) if entry.get("attacks") is Array else []
	var damaging: Array = []
	var of_kind: Array = []
	for a: Variant in attacks:
		if not (a is Dictionary):
			continue
		if attack_id != "" and str((a as Dictionary).get("id", "")) == attack_id:
			return a
		if int((a as Dictionary).get("damage", 0)) > 0:
			damaging.append(a)
			if kind_hint != "" and str((a as Dictionary).get("kind", "")) == kind_hint:
				of_kind.append(a)
	if of_kind.size() == 1:
		return of_kind[0]
	if damaging.size() == 1:
		return damaging[0]
	return {}


## The hardest hitting attack of enemy [param entry] (its first on a tie), or {}.
static func main_attack(entry: Dictionary) -> Dictionary:
	var best: Dictionary = {}
	for a: Variant in entry.get("attacks", []) if entry.get("attacks") is Array else []:
		if a is Dictionary and int((a as Dictionary).get("damage", 0)) > int(best.get("damage", 0)):
			best = a
	return best


## The display name of attack [param attack_id] of enemy [param enemy_id]:
## attack_names "<enemy>.<attack>", then "<attack>", then the id in title
## case ("" id: the unknown attack words).
static func attack_name(cfg: Dictionary, enemy_id: String, attack_id: String, words: Dictionary = {}) -> String:
	if attack_id == "":
		return str(words.get("unknown_attack", ""))
	var names: Dictionary = _sub(cfg, "attack_names")
	if names.has(enemy_id + "." + attack_id):
		return str(names[enemy_id + "." + attack_id])
	if names.has(attack_id):
		return str(names[attack_id])
	return attack_id.capitalize()


## The source that dealt most of the night's damage:
## [code]{"id", "name", "damage", "pct", "hits"}[/code], or {} with no totals.
## Ties go to the source id first in alphabetical order (deterministic).
static func top_source(snap: Dictionary, db: GameDb, cfg: Dictionary) -> Dictionary:
	var sums: Dictionary = snap.get("totals", {}) if snap.get("totals") is Dictionary else {}
	var tally: Dictionary = snap.get("counts", {}) if snap.get("counts") is Dictionary else {}
	var total: int = 0
	var best: String = ""
	var keys: Array = sums.keys()
	keys.sort()
	for k: Variant in keys:
		var v: int = int(sums[k])
		total += v
		if best == "" or v > int(sums[best]):
			best = str(k)
	if best == "" or total <= 0:
		return {}
	var kind: String = DamageLog.KIND_ENEMY if db.has_entry(&"enemies", best) else (DamageLog.KIND_HAZARD if _sub(cfg, "hazards").has(best) else DamageLog.KIND_UNKNOWN)
	var named: Dictionary = describe_hit({"src": best if best != DamageLog.KIND_UNKNOWN else "", "kind": kind, "dmg": 1}, db, cfg)
	return {"id": best, "name": str(named["name"]), "damage": int(sums[best]), "pct": roundi(100.0 * float(sums[best]) / float(total)),
		"hits": int(tally.get(best, 0)), "share": float(sums[best]) / float(total)}


## The facts the advice rules test, for the killing [param last] hit.
static func facts_for(result: Dictionary, last: Dictionary, killing: Dictionary, top: Dictionary, snap: Dictionary, db: GameDb, cfg: Dictionary) -> Dictionary:
	var max_hp: int = int(last.get("max_hp", 0))
	if max_hp <= 0:
		max_hp = int(snap.get("max_hp", 0))
	var potions: Array[String] = potions_in(snap.get("belt", []) if snap.get("belt") is Array else [], db, cfg)
	return {
		"outcome": str(result.get("outcome", "")), "kind": str(killing["kind"]), "tier": str(killing["tier"]),
		"group": str(killing["group"]), "states": killing["states"], "tell": float(killing["tell"]),
		"off_screen": not bool(killing["on"]), "room_s": float(killing["room_s"]),
		"share": float(top.get("share", 0.0)), "top_hits": int(top.get("hits", 0)),
		"potions": potions.size(), "potion_id": potions[0] if not potions.is_empty() else "",
		"damage_pct": float(killing["damage"]) / float(max_hp) if max_hp > 0 else 0.0,
		"has_kind_tip": _sub(cfg, "kind_tips").has(str(killing["akind"])),
		"has_enemy_tip": _sub(cfg, "enemy_tips").has(str(killing["id"])),
	}


## The healing items in [param belt] (consumables with an effect type in
## [code]potion_effects[/code]), in belt order.
static func potions_in(belt: Array, db: GameDb, cfg: Dictionary) -> Array[String]:
	var kinds: Array = cfg.get("potion_effects", []) if cfg.get("potion_effects") is Array else []
	var out: Array[String] = []
	for c: Variant in belt:
		var id: String = str(c) if c != null else ""
		if id == "" or not db.has_entry(&"consumables", id):
			continue
		for fx: Variant in db.consumable(id).get("effects", []):
			if fx is Dictionary and kinds.has(str((fx as Dictionary).get("type", ""))):
				out.append(id)
				break
	return out


## True when every test of [param when] passes for [param facts].
## Unknown tests fail (a typo never silently matches every night).
static func matches(when: Dictionary, facts: Dictionary) -> bool:
	for key: String in when:
		var want: Variant = when[key]
		var ok: bool = false
		match key:
			"outcome":
				ok = str(facts.get("outcome", "")) == str(want)
			"kind_any":
				ok = want is Array and (want as Array).has(str(facts.get("kind", "")))
			"tier_any":
				ok = want is Array and (want as Array).has(str(facts.get("tier", "")))
			"group_any":
				ok = want is Array and (want as Array).has(str(facts.get("group", "")))
			"state_any":
				ok = false
				if want is Array:
					for s: Variant in facts.get("states", []):
						ok = ok or (want as Array).has(str(s))
			"state_none":
				ok = true
				if want is Array:
					for s: Variant in facts.get("states", []):
						ok = ok and not (want as Array).has(str(s))
			"tell_min":
				ok = float(facts.get("tell", 0.0)) >= float(want)
			"off_screen":
				ok = bool(facts.get("off_screen", false)) == bool(want)
			"room_s_max":
				var t: float = float(facts.get("room_s", -1.0))
				ok = t >= 0.0 and t <= float(want)
			"share_min":
				ok = float(facts.get("share", 0.0)) >= float(want)
			"top_hits_min":
				ok = int(facts.get("top_hits", 0)) >= int(want)
			"potions_min":
				ok = int(facts.get("potions", 0)) >= int(want)
			"damage_pct_min":
				ok = float(facts.get("damage_pct", 0.0)) >= float(want)
			"has_kind_tip", "has_enemy_tip":
				ok = bool(facts.get(key, false)) == bool(want)
			_:
				ok = false
		if not ok:
			return false
	return true


## The one advice line: the first rule of [code]advice.order[/code] that
## [method matches] and has lines, filled from [param values]; the line is
## chosen among the rule's lines by [param seed_key].
## Returns [code]{"rule": id, "text": line}[/code], or {} when none fits.
static func pick_advice(advice: Dictionary, facts: Dictionary, values: Dictionary, seed_key: String) -> Dictionary:
	var rules: Dictionary = _sub(advice, "rules")
	var order: Array = advice.get("order", []) if advice.get("order") is Array else []
	for id: Variant in order:
		var rule: Dictionary = _sub(rules, str(id))
		var lines: Array = rule.get("lines", []) if rule.get("lines") is Array else []
		if lines.is_empty() or not matches(_sub(rule, "when"), facts):
			continue
		var i: int = int(StableHash.fnv1a64(seed_key + "|" + str(id)) % lines.size()) if lines.size() > 1 else 0
		var text: String = fill(str(lines[absi(i)]), values)
		if text.strip_edges() == "" or text.contains("{"):
			continue
		return {"rule": str(id), "text": ResultsKiller.sentence_case(text.strip_edges())}
	return {}


## [param text] with every [code]{key}[/code] of [param values] filled.
static func fill(text: String, values: Dictionary) -> String:
	return text.format(values)


## "0.6" for 0.6, "1.0" for 1, to the nearest 0.05 (seconds as the advice
## writes them).
static func seconds(t: float) -> String:
	return String.num(snappedf(t, 0.05), 2)


## "Drowned Thrall's"; "The spikes'" would read oddly, so a name ending in
## s takes a bare apostrophe.
static func possessive(name: String) -> String:
	if name.is_empty():
		return name
	return name + ("'" if name.ends_with("s") else "'s")


static func _placeholders(killing: Dictionary, top: Dictionary, facts: Dictionary, db: GameDb, cfg: Dictionary) -> Dictionary:
	var name: String = str(killing["name"])
	var potion: String = str(facts.get("potion_id", ""))
	var potion_name: String = str(db.consumable(potion).get("name", potion.capitalize())) if potion != "" and db.has_entry(&"consumables", potion) else ""
	var hz: Dictionary = _sub(_sub(cfg, "hazards"), str(killing["id"]))
	# The number and its unit never part at a line break.
	var tell: String = seconds(float(killing["tell"])) + NBSP + "s"
	var top_id: String = str(top.get("id", ""))
	var top_tip: String = str(_sub(cfg, "enemy_tips").get(top_id, ""))
	if top_tip == "" and db.has_entry(&"enemies", top_id):
		var a: Dictionary = enemy_attack(db.enemy(top_id), str(top.get("atk", "")), "")
		if a.is_empty():
			a = main_attack(db.enemy(top_id))
		var kt: String = str(_sub(cfg, "kind_tips").get(str(a.get("kind", "")), ""))
		if kt != "" and not a.is_empty():
			top_tip = str(_sub(cfg, "words").get("top_tip", "")).format({"attack": attack_name(cfg, top_id, str(a.get("id", ""))), "tell": seconds(float(a.get("telegraph_s", 0.0))) + NBSP + "s", "kind_tip": kt})
	if top_tip == "":
		top_tip = str(_sub(_sub(cfg, "hazards"), top_id).get("tip", "")).format({"tell": tell})
	return {
		"name": name, "name_a": ResultsKiller.with_article(name), "name_poss": possessive(name),
		"attack": str(killing["attack"]), "attack_lc": str(killing["attack"]).to_lower(), "tell": tell,
		"damage": int(killing["damage"]), "hp": int(killing["hp"]),
		"room_s": String.num(maxf(0.0, float(killing["room_s"])), 1) + NBSP + "s",
		"top_name": str(top.get("name", "")), "top_pct": int(top.get("pct", 0)), "top_tip": top_tip,
		"potion": potion_name, "potion_a": ResultsKiller.with_article(potion_name),
		"kind_tip": str(_sub(cfg, "kind_tips").get(str(killing["akind"]), "")),
		"enemy_tip": str(_sub(cfg, "enemy_tips").get(str(killing["id"]), "")),
		"hazard_tip": str(hz.get("tip", "")).format({"tell": tell}),
	}


static func _sub(d: Dictionary, key: String) -> Dictionary:
	return d[key] if d.get(key) is Dictionary else {}
