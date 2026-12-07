class_name OnboardingModel
extends RefCounted
## Which first-night tip to show, and when (hud-and-menus.md rule 16; owner
## request 2026-12-06: hand-hold new players through their first nights).
## Pure: the config, the profile's onboarding record and the run count come
## in as arguments, so it is unit-tested without a scene tree. [TipOverlay]
## draws the cards and asks this model what to show.
##
## Config is balance.onboarding (data/balance/onboarding.json): "max_runs",
## "default_delay_s", "tips" ({id, trigger, title, text, delay_s}),
## "spell_what" (spell id to one line) and "spell_reminder".
## The record is [code]Profile.data.onboarding[/code]: "seen" (tip key to
## true), "cast" (spell id to true once cast) and "replay".
## [codeblock]
## var m := OnboardingModel.new(db.balance("onboarding"), Profile.data.onboarding)
## if m.active(true, runs_started):
##     for tip: Dictionary in m.due("scene:run_map"):
##         show(tip)
##         m.mark_seen(tip["key"])
## [/codeblock]

## The config.
var cfg: Dictionary = {}
## The profile's onboarding record (shared, edited in place).
var record: Dictionary = {}


func _init(p_cfg: Dictionary = {}, p_record: Dictionary = {}) -> void:
	cfg = p_cfg
	record = p_record
	if not (record.get("seen") is Dictionary):
		record["seen"] = {}
	if not (record.get("cast") is Dictionary):
		record["cast"] = {}


## True when tips may show: the Tips setting is on and the player is in
## their first [code]max_runs[/code] nights (runs_started counts nights
## begun, so 0 is the first visit to the tavern), or switched tips back on.
func active(setting_on: bool, runs_started: int) -> bool:
	if not setting_on:
		return false
	return bool(record.get("replay", false)) or runs_started <= int(cfg.get("max_runs", 3))


## Every tip for [param trigger] that has not been seen, in data order. Each
## is a copy with "key" (what [method mark_seen] takes) and "delay_s" set.
## [param suffix] makes a tip repeatable per thing (a spell id): its key
## becomes "id:suffix".
func due(trigger: String, suffix: String = "") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var tips: Variant = cfg.get("tips", [])
	if not (tips is Array):
		return out
	for t: Variant in tips:
		if not (t is Dictionary) or str((t as Dictionary).get("trigger", "")) != trigger:
			continue
		var tip: Dictionary = (t as Dictionary).duplicate()
		var id: String = str(tip.get("id", ""))
		if id.is_empty():
			continue
		tip["key"] = id if suffix.is_empty() else "%s:%s" % [id, suffix]
		if is_seen(str(tip["key"])):
			continue
		tip["delay_s"] = float(tip.get("delay_s", cfg.get("default_delay_s", 0.6)))
		out.append(tip)
	return out


## True once the tip with [param key] has been shown.
func is_seen(key: String) -> bool:
	return bool((record["seen"] as Dictionary).get(key, false))


## Records that the tip with [param key] was shown.
func mark_seen(key: String) -> void:
	(record["seen"] as Dictionary)[key] = true


## The player turned tips back on: every tip shows again, past the first
## nights too.
func replay() -> void:
	record["seen"] = {}
	record["replay"] = true
	# The teaching room is owed again too ([TeachingModel]).
	record.erase("teaching")


## True when the spell reminder should sit in fights: on in data, a spell
## in the slot, and that spell never cast.
func wants_spell_reminder(spell_id: String) -> bool:
	var r: Variant = cfg.get("spell_reminder", {})
	if not (r is Dictionary) or not bool((r as Dictionary).get("enabled", true)):
		return false
	return not spell_id.is_empty() and not bool((record["cast"] as Dictionary).get(spell_id, false))


## Records the first cast of [param spell_id] (the reminder goes away).
func mark_cast(spell_id: String) -> void:
	if not spell_id.is_empty():
		(record["cast"] as Dictionary)[spell_id] = true


## The reminder plate's text before input tokens are filled.
func spell_reminder_text() -> String:
	var r: Variant = cfg.get("spell_reminder", {})
	return str((r as Dictionary).get("text", "Press {cast} to cast {spell}")) if r is Dictionary else "Press {cast} to cast {spell}"


## Variables for a spell tip: {spell}, {spell_what}, {spell_cost}.
func spell_vars(spell: Dictionary) -> Dictionary:
	var what: Variant = cfg.get("spell_what", {})
	var id: String = str(spell.get("id", ""))
	return {
		"spell": str(spell.get("name", id.capitalize())),
		"spell_what": str((what as Dictionary).get(id, "")) if what is Dictionary else "",
		"spell_cost": str(int(spell.get("mana_cost", 0))),
	}


## [param text] with every {name} in [param vars] replaced. Other tokens
## (input names) are left for [method HowToPlayModel.expand].
static func fill(text: String, vars: Dictionary) -> String:
	var out: String = text
	for k: Variant in vars:
		out = out.replace("{%s}" % str(k), str(vars[k]))
	return out
