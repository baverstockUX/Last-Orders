class_name DerivedFlags
extends RefCounted
## Read-only story flags computed on read from other systems
## (design/gdd/scorecard/bonds-keepsakes.md, condition keys). They are
## registered in data/flags.json like any flag, so dialogue conditions
## validate, but [FlagStore] asks this class for their value and refuses to
## write them.
##
## [codeblock]
## bond.<patron>            int    bond step 0 to 4            (bond_at_least, bond_step)
## bond_rounds.<patron>     int    rounds bought for them
## keepsake_owned.<id>      bool   the player owns it
## keepsake_held            string carried on the current or last night
## stakes_points            int    House Stakes points          (stakes_points_at_least)
## stakes_has.<stake_id>    bool   that stake was on            (stakes_has)
## assist_on                bool   Gentle Nights is on (Assist.current().is_on())
## build_family             string leading build family         (build_family)
## quick_restarted_last     bool   last night began with Straight Back Down
## last_relic.<relic_id>    bool   carried at the end of the last finished night
## [/codeblock]
##
## Every value comes from a provider Callable [code]func(key: String) -> Variant[/code]
## (key is the part after the dot, or ""). Providers for systems owned by other
## lanes (Stakes, Assist, BuildIdentity) find the class by name at run time and
## return null when it is absent, so the flag reads its registered default
## (0, false or ""). Tests inject their own with [method set_provider].
##
## Usage:
## [codeblock]
## var derived := DerivedFlags.new(profile, db)
## derived.set_provider("assist_on", func(_k: String) -> Variant: return true)
## flags.set_derived(derived)
## [/codeblock]

## Flag heads (text before the first dot, or the whole id) this class owns.
const HEADS: PackedStringArray = [
	"bond", "bond_rounds", "keepsake_owned", "keepsake_held", "stakes_points", "stakes_has",
	"assist_on", "build_family", "quick_restarted_last", "last_relic",
]

var _profile: ProfileData
var _db: GameDb
var _providers: Dictionary = {}
## Live run lookup, normally the RunState autoload's data while a night is on.
var run_source: Callable = Callable()


## [param profile] and [param db] feed the default providers.
func _init(profile: ProfileData, db: GameDb) -> void:
	_profile = profile
	_db = db
	_providers = {
		"bond": _bond, "bond_rounds": _rounds, "keepsake_owned": _owned, "keepsake_held": _held,
		"stakes_points": _stakes_points, "stakes_has": _stakes_has, "assist_on": _assist_on,
		"build_family": _build_family, "quick_restarted_last": _quick, "last_relic": _last_relic,
	}


## True when [param flag] is a derived flag.
static func handles(flag: String) -> bool:
	return HEADS.has(_head(flag))


## Replaces the provider of [param head] (tests, or a system that prefers to push).
func set_provider(head: String, provider: Callable) -> void:
	_providers[head] = provider


## The raw value of [param flag], or null when its system is absent.
func value(flag: String) -> Variant:
	var head: String = _head(flag)
	var p: Variant = _providers.get(head)
	if not (p is Callable) or not (p as Callable).is_valid():
		return null
	var key: String = flag.substr(head.length() + 1) if flag.length() > head.length() else ""
	return (p as Callable).call(key)


static func _head(flag: String) -> String:
	var dot: int = flag.find(".")
	return flag if dot < 0 else flag.substr(0, dot)


# ---------------------------------------------------------------- default providers

func _book() -> BondBook:
	return BondBook.new(_db, _profile)


func _bond(patron: String) -> Variant:
	return _book().step(patron)


func _rounds(patron: String) -> Variant:
	return _book().rounds(patron)


func _owned(id: String) -> Variant:
	return _book().owns(id)


func _held(_k: String) -> Variant:
	var run: RunData = _live_run()
	if run != null:
		return str(Keepsakes.held(run).get("id", ""))
	return _book().held()


func _stakes_points(_k: String) -> Variant:
	var run: RunData = _live_run()
	if run != null:
		return call_static("Stakes", "points", [run])
	var snap: Dictionary = _book().last_night()
	return snap.get("stakes_points") if snap.has("stakes_points") else null


func _stakes_has(id: String) -> Variant:
	var run: RunData = _live_run()
	if run != null:
		return call_static("Stakes", "has", [run, id])
	var stakes: Variant = _book().last_night().get("stakes")
	return (stakes as Array).has(id) if stakes is Array else null


func _assist_on(_k: String) -> Variant:
	var a: Variant = call_static("Assist", "current", [])
	if a is Object and (a as Object).has_method("is_on"):
		return bool((a as Object).call("is_on"))
	return null


func _build_family(_k: String) -> Variant:
	var run: RunData = _live_run()
	if run != null:
		return DerivedFlags.family_of(run, _db)
	var snap: Dictionary = _book().last_night()
	return snap.get("build_family") if snap.has("build_family") else null


func _quick(_k: String) -> Variant:
	if _profile == null:
		return null
	for store: Variant in [_profile.flags, _profile.tavern, _profile.bonds]:
		if store is Dictionary and (store as Dictionary).has("last_start_was_quick"):
			return bool((store as Dictionary)["last_start_was_quick"])
	var prop: Variant = _profile.get("last_start_was_quick")
	return bool(prop) if prop != null else null


# last_relic.<id>: the relic was carried at the end of the last finished
# night (the night-end snapshot, so a live night still asks about the one before).
func _last_relic(id: String) -> Variant:
	var relics: Variant = _book().last_night().get("relics")
	return (relics as Array).has(id) if relics is Array else null


func _live_run() -> RunData:
	if run_source.is_valid():
		var r: Variant = run_source.call()
		return r as RunData if r is RunData and (r as RunData).is_active() else null
	var loop: MainLoop = Engine.get_main_loop()
	if not (loop is SceneTree):
		return null
	var rs: Node = (loop as SceneTree).root.get_node_or_null("RunState")
	if rs == null:
		return null
	var data: Variant = rs.get("data")
	return data as RunData if data is RunData and (data as RunData).is_active() else null


# ---------------------------------------------------------------- helpers

## Leading build family of [param run] through the builds lane's
## [code]BuildIdentity.summary(run, db).family_id[/code], or null when absent.
static func family_of(run: RunData, db: GameDb) -> Variant:
	var summary: Variant = call_static("BuildIdentity", "summary", [run, db])
	if summary is Dictionary:
		return str((summary as Dictionary).get("family_id", ""))
	return null


## Calls static [param method] of the global class [param cls] with
## [param args], or returns null when the class or method does not exist.
static func call_static(cls: String, method: String, args: Array) -> Variant:
	var script: Script = _class_script(cls)
	if script == null:
		return null
	for m: Dictionary in script.get_script_method_list():
		if str(m.get("name", "")) == method:
			return script.callv(method, args)
	return null


static var _class_cache: Dictionary = {}


static func _class_script(cls: String) -> Script:
	if _class_cache.has(cls):
		return _class_cache[cls]
	var found: Script = null
	for c: Dictionary in ProjectSettings.get_global_class_list():
		if str(c.get("class", "")) == cls:
			var path: String = str(c.get("path", ""))
			if ResourceLoader.exists(path):
				found = load(path) as Script
			break
	_class_cache[cls] = found
	return found
