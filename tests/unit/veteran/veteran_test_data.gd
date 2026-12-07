class_name VeteranTestData
extends RefCounted
## Shared content for the Veteran Nights tests (design/gdd/veterans-and-classes.md):
## the shipped res://data loaded once through GameDb (these tests check the
## real tuning, like tests/integration/data/game_data_valid_test.gd), plus
## seeded streams and small builders.

static var _db: GameDb = null


## The shipped data, loaded once per test run.
static func db() -> GameDb:
	if _db == null:
		var registry := EffectRegistry.new()
		Composition.register_effects(registry)
		_db = GameDb.new(SchemaTable.new(), registry)
		_db.load_from_dir("res://data")
	return _db


## Running streams on [param run_seed].
static func streams(run_seed: int) -> RngStreams:
	var s := RngStreams.new()
	s.begin_run(run_seed)
	return s


## A profile with [param runs] runs started and [param stories] stories completed.
static func profile(runs: int, stories: int = 0) -> ProfileData:
	var p := ProfileData.new()
	p.set_flag("runs_started", runs)
	if stories > 0:
		p.legacy["stories_completed"] = stories
	return p


## A fight room for [param act] with one authored wave hint.
static func fight_room(act: int, kind: String = "fight", first_enemy: String = "cellar_grunt") -> Dictionary:
	return {"id": "vet_room", "act": act, "kind": kind, "tags": [], "grid": ["#P#"], "weight": 1,
		"waves": [{"delay_s": 0.0, "spawns": [{"enemy_id": first_enemy, "count": 1, "spawn_point": ""}]}]}
