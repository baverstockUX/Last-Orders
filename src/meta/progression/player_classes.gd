class_name PlayerClasses
extends RefCounted
## The playable classes (design/gdd/veterans-and-classes.md rule 8; data in
## data/classes.json): which are unlocked and selectable, which one tonight's
## run uses, how a class changes a fresh run and which sprite sheet the hero
## wears.
##
## The class is applied by [MetaRunStart] before the background: stat
## changes (each stat floored at the class's [code]stat_floor[/code], so the
## background's bonus lands on top), max HP, starting weapon and spell, then
## the class effects (the Hedge Witch's Hedgecraft run modifiers).
##
## State it reads: [code]profile.legacy[/code] ("classes_unlocked",
## "class_select_open") and [code]profile.tavern["class_id"][/code] (the class
## remembered by the tavern's class row).
##
## Usage:
## [codeblock]
## var classes := PlayerClasses.new(db, Profile.data)
## if classes.row_visible(): panel.show_class_row(classes.selectable())
## var id: String = classes.selected()
## classes.apply(run, id, GameData.effects, ctx)
## var sheet: String = PlayerClasses.sprite_entity(db, run.class_id)
## [/codeblock]

## profile.tavern key holding the class picked in the tavern's class row.
const TAVERN_KEY: String = "class_id"
## profile.legacy keys (see [member ProfileData.legacy]).
const LEGACY_UNLOCKED: String = "classes_unlocked"
const LEGACY_SELECT_OPEN: String = "class_select_open"
## Debug user argument that picks the class for a run ([code]--class=hedge_witch[/code]).
const DEBUG_ARG: String = "--class="
## The sprite folder root (SpriteLibrary layout).
const SPRITE_ROOT: String = "res://assets/art/sprites/"
## Sheet used when no class data is loaded at all.
const FALLBACK_ENTITY: String = "newcomer"

var _db: GameDb
var _profile: ProfileData


func _init(db: GameDb, profile: ProfileData) -> void:
	_db = db
	_profile = profile


# ---------------------------------------------------------------- data

## The game data these rules read (for screens built from the rules, such
## as [ClassSelectScreen]).
func db() -> GameDb:
	return _db


## The profile these rules read and write; null for look-only rules.
func profile() -> ProfileData:
	return _profile


## Every class entry in data order.
func all() -> Array[Dictionary]:
	return _db.entries(&"classes") if _db != null else []


## The default class id (the one marked "default"), or "" with no class data.
func default_id() -> String:
	for c: Dictionary in all():
		if bool(c.get("default", false)):
			return str(c["id"])
	return ""


## The entry for [param id]; an unknown or empty id gives the default class.
func entry(id: String) -> Dictionary:
	if _db != null and not id.is_empty() and _db.has_entry(&"classes", id):
		return _db.hero_class(id)
	var d: String = default_id()
	return _db.hero_class(d) if not d.is_empty() else {}


# ---------------------------------------------------------------- unlocks

## Class ids the profile may play: "start" classes plus those in
## legacy.classes_unlocked, in data order.
func unlocked() -> Array[String]:
	var out: Array[String] = []
	var have: Array = _profile.legacy.get(LEGACY_UNLOCKED, []) if _profile != null and _profile.legacy.get(LEGACY_UNLOCKED) is Array else []
	for c: Dictionary in all():
		var id: String = str(c["id"])
		if str(c.get("unlock", "start")) == "start" or have.has(id):
			out.append(id)
	return out


## True when [param id] is unlocked.
func is_unlocked(id: String) -> bool:
	return unlocked().has(id)


## True once a new story has opened the class choice (legacy.class_select_open).
func select_open() -> bool:
	return _profile != null and bool(_profile.legacy.get(LEGACY_SELECT_OPEN, false))


## True when the tavern's background panel shows the class row: the class
## choice is open and there is more than one class to pick from.
func row_visible() -> bool:
	return select_open() and selectable().size() > 1


## The classes the class row offers (unlocked ones; only the default before
## the choice opens).
func selectable() -> Array[String]:
	if not select_open():
		var only: Array[String] = []
		if not default_id().is_empty():
			only.append(default_id())
		return only
	return unlocked()


## The class tonight's run uses: the remembered pick when it is still
## selectable, else the default. The debug argument wins in debug builds.
func selected() -> String:
	var forced: String = debug_class_id()
	if not forced.is_empty() and _db != null and _db.has_entry(&"classes", forced):
		return forced
	var picked: String = str(_profile.tavern.get(TAVERN_KEY, "")) if _profile != null else ""
	if not picked.is_empty() and selectable().has(picked):
		return picked
	return default_id()


## Remembers [param id] as the tavern's pick. Returns false (and changes
## nothing) when it is not selectable.
func choose(id: String) -> bool:
	if _profile == null or not selectable().has(id):
		return false
	_profile.tavern[TAVERN_KEY] = id
	return true


# ---------------------------------------------------------------- run start

## The start_run option keys the class sets: "class_id", plus "weapon_id" and
## "spell_id" when the class starts with them (RunFlow equips both).
func flow_keys(id: String) -> Dictionary:
	var c: Dictionary = entry(id)
	var out: Dictionary = {"class_id": str(c.get("id", id))}
	if not str(c.get("weapon_id", "")).is_empty():
		out["weapon_id"] = str(c["weapon_id"])
	if not str(c.get("spell_id", "")).is_empty():
		out["spell_id"] = str(c["spell_id"])
	return out


## Applies class [param id] to the freshly started [param run]: sets
## [member RunData.class_id], the stat changes (floored at stat_floor), the
## max HP (as a flat bonus so level ups keep it), the weapon and tier, the
## spell, then the class effects through [param effects] with [param ctx].
## Returns the number of effects applied. Call before the background.
func apply(run: RunData, id: String, effects: EffectRegistry = null, ctx: EffectContext = null) -> int:
	var c: Dictionary = entry(id)
	if c.is_empty():
		return 0
	run.class_id = str(c["id"])
	var floor_v: int = int(c.get("stat_floor", 0))
	var changes: Dictionary = c.get("stat_changes", {})
	for stat: Variant in changes:
		var key: String = str(stat)
		run.stat_mods[key] = maxi(floor_v, int(run.stat_mods.get(key, 0)) + int(changes[stat]))
	var delta: int = int(c.get("max_hp", 0)) - Progression.new(_db).base_max_hp(maxi(1, run.level))
	if int(c.get("max_hp", 0)) > 0 and delta != 0:
		run.max_hp = maxi(1, run.max_hp + delta)
		run.hp = clampi(run.hp + delta, 1, run.max_hp)
		run.run_stats["max_hp_flat"] = int(run.run_stats.get("max_hp_flat", 0)) + delta
	if not str(c.get("weapon_id", "")).is_empty():
		run.weapon_id = str(c["weapon_id"])
		run.weapon_tier = int(c.get("weapon_tier", 0))
	if not str(c.get("spell_id", "")).is_empty():
		run.spell_id = str(c["spell_id"])
	if effects == null or ctx == null:
		return 0
	ctx.source = StringName("class:%s" % run.class_id)
	return effects.apply_all(c.get("effects", []), ctx)


## True when [param id] is a class the profile has not unlocked yet (it
## shows as a silhouette on the class select screen).
func is_locked(id: String) -> bool:
	return _db != null and _db.has_entry(&"classes", id) and not is_unlocked(id)


## The weapon class [param id] starts a night with: its own
## [code]weapon_id[/code], else the weapon marked "starting" in
## data/weapons.json (the rule [RunFlow] applies), else "".
func starting_weapon(id: String) -> String:
	var own: String = str(entry(id).get("weapon_id", ""))
	if not own.is_empty() or _db == null:
		return own
	for w: Dictionary in _db.pool(&"weapons"):
		if bool(w.get("starting", false)):
			return str(w["id"])
	return ""


## The spell class [param id] starts with, or "" for none.
func starting_spell(id: String) -> String:
	return str(entry(id).get("spell_id", ""))


## The max HP class [param id] starts with: its own [code]max_hp[/code],
## else the level 1 base.
func starting_max_hp(id: String) -> int:
	var own: int = int(entry(id).get("max_hp", 0))
	return own if own > 0 or _db == null else Progression.new(_db).base_max_hp(1)


## The one-line kit for [param id] ("Oak Staff and Firebolt, ...").
func kit_line(id: String) -> String:
	return str(entry(id).get("kit", ""))


# ---------------------------------------------------------------- look

## The SpriteLibrary entity (sprite folder) the hero wears for
## [param class_id]: the class's own sheet when its sprite.json exists, else
## the default class's, else the Newcomer's. Resumed runs call it with the
## saved [member RunData.class_id]; an empty id uses the debug argument
## (debug builds) or the default.
static func sprite_entity(db: GameDb, class_id: String) -> String:
	var id: String = class_id if not class_id.is_empty() else debug_class_id()
	if db == null:
		return FALLBACK_ENTITY
	var classes := PlayerClasses.new(db, null)
	var own: String = entity_of(str(classes.entry(id).get("sprite", "")))
	if not own.is_empty() and SpriteLibrary.has_art(own):
		return own
	var fallback: String = entity_of(str(classes.entry("").get("sprite", "")))
	if not fallback.is_empty() and SpriteLibrary.has_art(fallback):
		return fallback
	return FALLBACK_ENTITY


## The entity id in a sprite.json path
## ([code]res://assets/art/sprites/hedge_witch/sprite.json[/code] gives
## "hedge_witch"); "" for anything else.
static func entity_of(sprite_path: String) -> String:
	if not sprite_path.begins_with(SPRITE_ROOT) or sprite_path.get_file() != "sprite.json":
		return ""
	return sprite_path.get_base_dir().get_file()


## The class named by [code]--class=<id>[/code] after [code]--[/code] in a
## debug build, else "".
static func debug_class_id() -> String:
	if not OS.is_debug_build():
		return ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with(DEBUG_ARG):
			return a.trim_prefix(DEBUG_ARG)
	return ""
