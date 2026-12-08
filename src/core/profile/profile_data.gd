class_name ProfileData
extends RefCounted
## Persistent meta state: Embers, forge levels, unlocks, stats, story flags,
## dialogue history and settings (save-and-settings.md, ADR-0005 profile.json).
##
## Pure model: no file access, no autoloads. [code]SaveService[/code] writes
## [method to_dict] to user://profile.json. Story flags are stored raw here;
## FlagStore (narrative) is the validated facade that emits Bus.flag_changed.
##
## Usage:
## [codeblock]
## var p := ProfileData.new()
## p.add_embers(25)
## p.unlock(&"tales", "missing_brewer")
## p.set_setting("volume_music", 60)
## var copy := ProfileData.new()
## copy.from_dict(p.to_dict())
## [/codeblock]

## Embers total changed.
signal embers_changed(total: int)
## A raw flag changed (FlagStore re-emits it on the Bus).
signal flag_set(flag: String, value: Variant)
## A setting changed.
signal setting_changed(key: String, value: Variant)

## Upper clamp for Embers (save-and-settings.md validation fixes). Boot sets it
## from balance.meta.ember_cap.
var ember_cap: int = 99999

## Unspent Embers.
var embers: int = 0
## Embers ever earned.
var embers_lifetime: int = 0
## Forge upgrade id to level.
var forge: Dictionary = {}
## Unlock category (&"weapons", &"backgrounds", &"tales", &"renovations", ...) to unlocked ids.
var unlocks: Dictionary = {}
## Lifetime stats: name to int (runs_won, best_act, crits_total, deaths_total, ...).
var stats: Dictionary = {}
## Tavern state owned by tavern-hub.md (pip_offer_id, pip_bought, ...).
var tavern: Dictionary = {}
## Fortune state owned by the Fortune Roll (bad_streak, ...).
var fortune: Dictionary = {}
## Story flags: dotted name to bool, int or string (dialogue-and-story.md).
var flags: Dictionary = {}
## Dialogue history owned by dialogue-and-story.md (speaker id to seen line ids, ...).
var dialogue_history: Dictionary = {}
## First-night tips (onboarding.md): "seen" (tip id to true) and "replay"
## (true after the player switched tips back on, so they show again past the
## first nights). Owned by [OnboardingModel].
var onboarding: Dictionary = {}
## What outlives a new story (veterans-and-classes.md rule 8): "classes_unlocked"
## (Array of class ids), "stories_completed" (int), "class_select_open" (bool),
## "veteran_seen" (bool, the Veteran Nights reveal card was shown).
## [method reset] keeps it; only [method wipe_all] clears it.
var legacy: Dictionary = {}
## The tavern Ledger (design/gdd/ledger.md): foes met, relics found, Tales
## told, past nights and lifetime tallies. Owned by [LedgerLog]. Like
## [member legacy] it outlives a new story: [method reset] keeps it, only
## [method wipe_all] clears it. Old saves without it load as an empty book.
var ledger: Dictionary = {}
## Results page bests (owned by [ResultsBests], run results screen): "best"
## (stat key to int: depth, kills, level, gold, embers, rooms), "nights"
## (int, nights recorded), "last_run_id" (int) and "last_marks" (Array of
## stat keys the last night beat). Like [member legacy] it outlives a new
## story: [method reset] keeps it; only [method wipe_all] clears it. Absent
## in older saves, where it loads as {}.
var bests: Dictionary = {}
## Patron bonds and keepsakes (design/gdd/scorecard/bonds-keepsakes.md), owned by
## [BondBook]: "points", "present", "talked", "rounds", "round_visit",
## "keepsakes" (owned ids), "last_keepsake_id". [method reset] keeps only the
## owned keepsakes and the last choice; old saves load it as {}.
var bonds: Dictionary = {}  # [lane:bonds-keepsakes]
## Mara's tab (design/gdd/feats.md): "done" and "claimed" (Arrays of feat
## ids) and "progress" (feat id to an int or an Array of values seen). Owned
## by [FeatBook]. Like [member legacy] it outlives a new story: [method reset]
## keeps it, only [method wipe_all] clears it. Old saves load it empty.
var feats: Dictionary = {}
## Gentle Nights record (design/gdd/scorecard/gentle-nights.md), owned by
## [GentleNights]: "steadying_falls" (int), "death_streak" (int, early deaths
## in a row with no help on) and "offer" ("" never offered, "accepted" or
## "declined"). Like [member settings], [method reset] clears it. Old saves
## without it load as {}.
var assist: Dictionary = {}  # [lane:gentle-nights]
## "Fix up the place" (design/gdd/tavern-upgrades.md): "bought" (Array of
## upgrade ids) and "trophies_seen" (Array of trophy marks whose ceremony was
## shown). Owned by [TavernUpgrades] and [TavernTrophies]. Like [member legacy]
## it outlives a new story: [method reset] keeps it, only [method wipe_all]
## clears it. Old saves load it empty (nothing bought).
var tavern_upgrades: Dictionary = {}
## Settings: key to value. Missing keys fall back to [member setting_defaults].
var settings: Dictionary = {}
## Defaults for settings, set at boot from balance.settings.defaults.
var setting_defaults: Dictionary = {}
## run_id of the last run whose rewards were banked (idempotent run end).
var last_concluded_run_id: int = 0
## True when the profile was edited outside the game (informational).
var modified_outside_game: bool = false


## Back to a fresh profile (keeps [member ember_cap] and [member setting_defaults]).
func reset() -> void:
	embers = 0
	embers_lifetime = 0
	forge = {}
	unlocks = {}
	stats = {}
	tavern = {}
	fortune = {}
	flags = {}
	dialogue_history = {}
	onboarding = {}
	settings = {}
	assist = {}  # [lane:gentle-nights]
	last_concluded_run_id = 0
	modified_outside_game = false
	bonds = {"keepsakes": (bonds.get("keepsakes", []) as Array).duplicate(), "last_keepsake_id": str(bonds.get("last_keepsake_id", ""))} if bonds.get("keepsakes") is Array else {}  # [lane:bonds-keepsakes]


## [method reset] plus the [member legacy] block: a truly blank profile.
func wipe_all() -> void:
	reset()
	legacy = {}
	feats = {}
	ledger = {}
	bests = {}
	bonds = {}  # [lane:bonds-keepsakes]
	tavern_upgrades = {}


# ---------------------------------------------------------------- embers

## Adds [param amount] Embers (clamped to 0 to [member ember_cap]). Positive
## amounts also count towards [member embers_lifetime].
## [codeblock]
## profile.add_embers(run.embers_pending)
## [/codeblock]
func add_embers(amount: int) -> void:
	if amount > 0:
		embers_lifetime += amount
	embers = clampi(embers + amount, 0, ember_cap)
	embers_changed.emit(embers)


## Spends [param amount] Embers. Returns false (and changes nothing) when short.
func spend_embers(amount: int) -> bool:
	if amount < 0 or amount > embers:
		return false
	embers -= amount
	embers_changed.emit(embers)
	return true


# ---------------------------------------------------------------- unlocks and forge

## True when [param id] is unlocked in [param category].
func is_unlocked(category: StringName, id: String) -> bool:
	return (unlocks.get(String(category), []) as Array).has(id)


## Unlocks [param id] in [param category]. Returns false when already unlocked.
func unlock(category: StringName, id: String) -> bool:
	var key: String = String(category)
	if not unlocks.has(key):
		unlocks[key] = []
	var list: Array = unlocks[key]
	if list.has(id):
		return false
	list.append(id)
	return true


## Ids unlocked in [param category].
func unlocked(category: StringName) -> Array:
	return unlocks.get(String(category), [])


## Forge level of [param upgrade_id] (0 when never bought).
func forge_level(upgrade_id: String) -> int:
	return int(forge.get(upgrade_id, 0))


## Sets the forge level of [param upgrade_id].
func set_forge_level(upgrade_id: String, level: int) -> void:
	forge[upgrade_id] = level


# ---------------------------------------------------------------- stats

## A lifetime stat (0 when unset).
func stat(stat_name: String) -> int:
	return int(stats.get(stat_name, 0))


## Adds [param amount] to a lifetime stat and returns the new value.
func add_stat(stat_name: String, amount: int = 1) -> int:
	stats[stat_name] = stat(stat_name) + amount
	return stats[stat_name]


## Raises a stat to [param value] if higher (for "best_act" style records).
func max_stat(stat_name: String, value: int) -> void:
	if value > stat(stat_name):
		stats[stat_name] = value


# ---------------------------------------------------------------- flags

## Raw flag value, or [param fallback] when unset. Prefer FlagStore, which
## knows registered defaults.
func get_flag(flag: String, fallback: Variant = null) -> Variant:
	return flags.get(flag, fallback)


## Sets a raw flag and emits [signal flag_set].
func set_flag(flag: String, value: Variant) -> void:
	flags[flag] = value
	flag_set.emit(flag, value)


# ---------------------------------------------------------------- settings

## A setting, else its default from [member setting_defaults], else [param fallback].
## [codeblock]
## var shake_pct: int = int(profile.get_setting("screen_shake_pct", 100))
## [/codeblock]
func get_setting(key: String, fallback: Variant = null) -> Variant:
	if settings.has(key):
		return settings[key]
	return setting_defaults.get(key, fallback)


## Sets a setting and emits [signal setting_changed].
func set_setting(key: String, value: Variant) -> void:
	settings[key] = value
	setting_changed.emit(key, value)


## Every setting with defaults filled in.
func effective_settings() -> Dictionary:
	var out: Dictionary = setting_defaults.duplicate(true)
	out.merge(settings, true)
	return out


# ---------------------------------------------------------------- serialisation

## The profile.json document body (SaveStore adds schema_version).
func to_dict() -> Dictionary:
	return {
		"meta": {
			"embers": embers,
			"embers_lifetime": embers_lifetime,
			"forge": forge.duplicate(true),
			"unlocks": unlocks.duplicate(true),
			"stats": stats.duplicate(true),
			"tavern": tavern.duplicate(true),
			"fortune": fortune.duplicate(true),
			"modified_outside_game": modified_outside_game,
		},
		"flags": flags.duplicate(true),
		"dialogue_history": dialogue_history.duplicate(true),
		"onboarding": onboarding.duplicate(true),
		"settings": settings.duplicate(true),
		"assist": assist.duplicate(true),  # [lane:gentle-nights]
		"last_concluded_run_id": last_concluded_run_id,
		"legacy": legacy.duplicate(true),
		"feats": feats.duplicate(true),
		"ledger": ledger.duplicate(true),
		"bests": bests.duplicate(true),
		"bonds": bonds.duplicate(true),  # [lane:bonds-keepsakes]
		"tavern_upgrades": tavern_upgrades.duplicate(true),
	}


## Restores from [method to_dict] output. Unknown keys are ignored, missing or
## mistyped values take fresh defaults, numbers are clamped.
func from_dict(d: Dictionary) -> void:
	wipe_all()
	var meta: Dictionary = d.get("meta", {}) if d.get("meta") is Dictionary else {}
	embers = clampi(_int(meta.get("embers")), 0, ember_cap)
	embers_lifetime = maxi(_int(meta.get("embers_lifetime")), 0)
	forge = _dict(meta.get("forge"))
	unlocks = _dict(meta.get("unlocks"))
	stats = _dict(meta.get("stats"))
	tavern = _dict(meta.get("tavern"))
	fortune = _dict(meta.get("fortune"))
	modified_outside_game = meta.get("modified_outside_game", false) == true
	flags = _dict(d.get("flags"))
	dialogue_history = _dict(d.get("dialogue_history"))
	onboarding = _dict(d.get("onboarding"))
	settings = _dict(d.get("settings"))
	assist = _dict(d.get("assist"))  # [lane:gentle-nights]
	last_concluded_run_id = _int(d.get("last_concluded_run_id"))
	legacy = _dict(d.get("legacy"))
	feats = _dict(d.get("feats"))
	ledger = _dict(d.get("ledger"))
	bests = _dict(d.get("bests"))
	bonds = _dict(d.get("bonds"))  # [lane:bonds-keepsakes]
	tavern_upgrades = _dict(d.get("tavern_upgrades"))


static func _int(v: Variant) -> int:
	if v is int:
		return v
	if v is float:
		return int(v)
	if v is String and (v as String).is_valid_int():
		return (v as String).to_int()
	return 0


static func _dict(v: Variant) -> Dictionary:
	return (v as Dictionary).duplicate(true) if v is Dictionary else {}
