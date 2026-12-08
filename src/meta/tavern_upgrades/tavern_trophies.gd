class_name TavernTrophies
extends RefCounted
## The trophies over the hearth (design/gdd/tavern-upgrades.md, Trophies):
## one mount per boss the Ledger records as felled, in Veteran dress once
## any Veteran form of that boss was felled. Earned, never bought. A pure
## model: the felled counts come in through a Callable, the "seen" marks
## live in the shared [member ProfileData.tavern_upgrades] block.
##
## Usage:
## [codeblock]
## var trophies := TavernTrophies.from_db(db, profile)
## for id: String in trophies.unseen():      # "rat_king", "rat_king+veteran"
##     ceremony(trophies.boss_of(id), trophies.is_veteran_mark(id))
##     trophies.mark_seen(id)
## [/codeblock]

## Suffix of the "seen" mark of a boss's Veteran dress.
const VETERAN_MARK: String = "+veteran"

var _cfg: Dictionary
var _store: Dictionary
var _forms: Dictionary
var _felled: Callable


## [param cfg] is the "trophies" block, [param store] the saved block,
## [param forms] boss id to an Array of its Veteran form ids, and
## [param felled] a Callable taking a foe id and returning how many fell.
func _init(cfg: Dictionary, store: Dictionary, forms: Dictionary, felled: Callable) -> void:
	_cfg = cfg
	_store = store
	_forms = forms
	_felled = felled
	TavernUpgrades.repair(_store)


## The trophies of [param profile]: mounts from balance.tavern_upgrades,
## Veteran forms from balance.veteran.boss_forms, kills from the Ledger.
static func from_db(db: GameDb, profile: ProfileData) -> TavernTrophies:
	var cfg: Dictionary = db.balance("tavern_upgrades") if db.balance_sections().has("tavern_upgrades") else {}
	var block: Variant = cfg.get("trophies")
	var log := LedgerLog.of(profile)
	return TavernTrophies.new(block if block is Dictionary else {}, profile.tavern_upgrades, forms_from(db),
		func(foe: String) -> int: return log.foe_felled(foe))


## Boss id to its Veteran form ids, from balance.veteran.boss_forms.
static func forms_from(db: GameDb) -> Dictionary:
	var out: Dictionary = {}
	if not db.balance_sections().has("veteran"):
		return out
	var table: Variant = db.balance_value("veteran", "boss_forms", {})
	if not (table is Dictionary):
		return out
	for boss: String in table:
		if not (table[boss] is Array):
			continue
		var ids: Array[String] = []
		for form: Variant in table[boss]:
			if form is Dictionary and not str((form as Dictionary).get("id", "")).is_empty():
				ids.append(str((form as Dictionary)["id"]))
		out[boss] = ids
	return out


## Boss ids that have a mount, in hanging order.
func bosses() -> Array[String]:
	var out: Array[String] = []
	var order: Variant = _cfg.get("order", [])
	if order is Array:
		for id: Variant in order:
			if id is String and not mount(id).is_empty() and not out.has(id):
				out.append(id)
	return out


## The mount row of [param boss] (name, at, file, veteran_file, line), or empty.
func mount(boss: String) -> Dictionary:
	var mounts: Variant = _cfg.get("mounts", {})
	if mounts is Dictionary and (mounts as Dictionary).get(boss) is Dictionary:
		return mounts[boss]
	return {}


## True when any Veteran form of [param boss] was felled.
func is_veteran(boss: String) -> bool:
	for form: Variant in _forms.get(boss, []):
		if _count(str(form)) > 0:
			return true
	return false


## True when [param boss] was felled in any form.
func is_earned(boss: String) -> bool:
	return not mount(boss).is_empty() and (_count(boss) > 0 or is_veteran(boss))


## Bosses whose trophy is earned, in hanging order.
func earned() -> Array[String]:
	var out: Array[String] = []
	for boss: String in bosses():
		if is_earned(boss):
			out.append(boss)
	return out


## The marks earned but not yet shown with a ceremony, in hanging order:
## a boss id for its trophy, the id plus [constant VETERAN_MARK] for its
## Veteran dress. A boss first felled as a Veteran gives only the Veteran
## mark (one ceremony, and it marks the plain trophy seen too).
func unseen() -> Array[String]:
	var out: Array[String] = []
	var seen: Array = _store[TavernUpgrades.KEY_SEEN]
	for boss: String in earned():
		if is_veteran(boss) and not seen.has(boss + VETERAN_MARK):
			out.append(boss + VETERAN_MARK)
		elif not seen.has(boss):
			out.append(boss)
	return out


## Marks [param mark] (from [method unseen]) as shown.
func mark_seen(mark: String) -> void:
	var seen: Array = _store[TavernUpgrades.KEY_SEEN]
	for m: String in [mark, boss_of(mark)]:
		if not seen.has(m):
			seen.append(m)


## Marks everything earned as shown (a staging shortcut).
func mark_all_seen() -> void:
	for mark: String in unseen():
		mark_seen(mark)


## The boss id of [param mark].
func boss_of(mark: String) -> String:
	return mark.trim_suffix(VETERAN_MARK)


## True when [param mark] is a Veteran dress mark.
func is_veteran_mark(mark: String) -> bool:
	return mark.ends_with(VETERAN_MARK)


## Bosses whose trophy hangs now: earned and not waiting for its ceremony
## (a plain trophy stays up while its Veteran dress waits).
func hung() -> Array[String]:
	var seen: Array = _store[TavernUpgrades.KEY_SEEN]
	var out: Array[String] = []
	for boss: String in earned():
		if seen.has(boss):
			out.append(boss)
	return out


## True when [param boss] hangs in Veteran dress now.
func hung_veteran(boss: String) -> bool:
	return is_veteran(boss) and (_store[TavernUpgrades.KEY_SEEN] as Array).has(boss + VETERAN_MARK)


## The file of [param boss]'s trophy sprite (plain or Veteran).
func file(boss: String, veteran: bool) -> String:
	return str(mount(boss).get("veteran_file" if veteran else "file", ""))


## Top left of [param boss]'s mount (room px).
func at(boss: String) -> Vector2:
	return TavernUpgrades.vec(mount(boss).get("at"), Vector2.ZERO)


## The trophy's name.
func trophy_name(boss: String) -> String:
	return str(mount(boss).get("name", boss))


## The aside spoken as [param mark] goes up.
func line(mark: String) -> String:
	if is_veteran_mark(mark) and (_store[TavernUpgrades.KEY_SEEN] as Array).has(boss_of(mark)):
		return str(_cfg.get("veteran_line", ""))
	return str(mount(boss_of(mark)).get("line", ""))


func _count(foe: String) -> int:
	return int(_felled.call(foe)) if _felled.is_valid() else 0
