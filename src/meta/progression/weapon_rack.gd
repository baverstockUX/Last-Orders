class_name WeaponRack
extends RefCounted
## The Weapon Rack at Brenna's forge (meta-progression.md, Brenna's forge row
## 4: "Choose the starting weapon from those forged (tier 0)").
##
## Once the rack is owned, the player hangs one weapon on it: the class's own
## starting weapon or any weapon forged so far. The next night starts with
## that weapon at tier 0 in place of the class's weapon. The choice is kept
## in [member ProfileData.tavern] under [constant PROFILE_KEY], so it lasts
## from night to night until changed. A choice that is no longer valid (the
## class changed, or data removed the weapon) falls back to the class's own
## weapon.
##
## Usage:
## [codeblock]
## var rack := WeaponRack.new(db, Profile.data)
## if rack.owned():
##     rack.cycle(class_id)          # hang the next weapon
##     rack.apply(run, class_id)     # at run start, after the class
## [/codeblock]

## The forge item id of the rack.
const RACK_ID: String = "weapon_rack"
## Where the chosen weapon id is kept in [member ProfileData.tavern].
const PROFILE_KEY: String = "rack_weapon"

var _db: GameDb
var _profile: ProfileData


func _init(db: GameDb, profile: ProfileData) -> void:
	_db = db
	_profile = profile


## True when the rack has been bought.
func owned() -> bool:
	return _profile != null and _profile.forge_level(RACK_ID) > 0


## The weapons the rack can hold for class [param class_id] ("" for the
## Newcomer): the class's own starting weapon first, then every forged
## weapon in data order.
func choices(class_id: String = "") -> Array[String]:
	var out: Array[String] = []
	var own: String = class_weapon(class_id)
	if not own.is_empty():
		out.append(own)
	if _db == null:
		return out
	for w: Dictionary in _db.pool(&"weapons"):
		var id: String = str(w.get("id", ""))
		if id.is_empty() or out.has(id):
			continue
		if _profile != null and _profile.is_unlocked(&"weapons", id):
			out.append(id)
	return out


## The class's own starting weapon (its weapon_id, else the starting weapon).
func class_weapon(class_id: String = "") -> String:
	if _db == null:
		return ""
	if not class_id.is_empty() and _db.has_entry(&"classes", class_id):
		return PlayerClasses.new(_db, _profile).starting_weapon(class_id)
	for w: Dictionary in _db.pool(&"weapons"):
		if bool(w.get("starting", false)):
			return str(w["id"])
	return ""


## The weapon on the rack for [param class_id]: the stored choice when it is
## still one of [method choices], else the class's own weapon.
func chosen(class_id: String = "") -> String:
	var stored: String = str(_profile.tavern.get(PROFILE_KEY, "")) if _profile != null else ""
	if not stored.is_empty() and choices(class_id).has(stored):
		return stored
	return class_weapon(class_id)


## Hangs [param weapon_id] on the rack. Returns false when it is not one of
## [method choices] for [param class_id].
func choose(weapon_id: String, class_id: String = "") -> bool:
	if _profile == null or not choices(class_id).has(weapon_id):
		return false
	_profile.tavern[PROFILE_KEY] = weapon_id
	return true


## Hangs the next weapon in [method choices] (wrapping) and returns its id.
func cycle(class_id: String = "") -> String:
	var list: Array[String] = choices(class_id)
	if list.is_empty():
		return ""
	var at: int = list.find(chosen(class_id))
	var next: String = list[(at + 1) % list.size()]
	choose(next, class_id)
	return next


## The weapon a night for [param class_id] starts with: the rack's choice
## when the rack is owned and the choice differs from the class's own
## weapon, else "" (keep whatever the class gives).
func start_weapon(class_id: String = "") -> String:
	if not owned():
		return ""
	var pick: String = chosen(class_id)
	return pick if pick != class_weapon(class_id) else ""


## Applies the rack to a freshly started [param run] after its class: the
## chosen weapon at tier 0. Returns true when the weapon changed.
func apply(run: RunData, class_id: String = "") -> bool:
	var pick: String = start_weapon(class_id)
	if pick.is_empty() or run == null:
		return false
	run.weapon_id = pick
	run.weapon_tier = 0
	return true


## Display name of [param weapon_id] from weapons.json.
func weapon_name(weapon_id: String) -> String:
	if _db == null or not _db.has_entry(&"weapons", weapon_id):
		return weapon_id
	return str(_db.weapon(weapon_id).get("name", weapon_id))
