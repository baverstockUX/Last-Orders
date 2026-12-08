class_name BuildsFixture
extends RefCounted
## Content for the build family tests (design/gdd/scorecard/builds.md): the
## run module's in-memory fixture ([RunFixture]) with the shipped perks,
## relics and balance/builds.json in place of its snapshot, so the tests
## check the real families, set bonuses and item data.

const PERKS: String = "res://data/perks.json"
const RELICS: String = "res://data/relics.json"
const BUILDS: String = "res://data/balance/builds.json"


## The parsed shipped file at [param path] ({} when unreadable).
static func shipped(path: String) -> Dictionary:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return v if v is Dictionary else {}


## The file dictionaries: RunFixture's, with the shipped build content.
static func files() -> Dictionary:
	var f: Dictionary = RunFixture.files()
	f["perks.json"] = shipped(PERKS)
	f["relics.json"] = shipped(RELICS)
	f["balance/builds.json"] = shipped(BUILDS)
	return f


## A GameDb of [method files] with the build effects registered.
static func db() -> GameDb:
	var reg := EffectRegistry.new()
	BuildEffects.register(reg)
	return DataFactory.db(files(), reg)


## A fresh run at level [param level] holding [param relic_ids] and [param perk_ids].
static func run(relic_ids: Array = [], perk_ids: Array = [], level: int = 1) -> RunData:
	var r := RunData.new()
	r.status = RunData.STATUS_ACTIVE
	r.level = level
	r.act = 1
	r.max_hp = 100
	r.hp = 100
	for id: Variant in relic_ids:
		r.relics.append({"id": str(id), "state": {}})
	for id: Variant in perk_ids:
		r.perk_ids.append(str(id))
	return r
