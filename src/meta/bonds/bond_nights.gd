class_name BondNights
extends RefCounted
## What the end of a night does to bonds (design/gdd/scorecard/bonds-keepsakes.md
## rules 1 and 5). Called once per night from [method StoryRecorder.record_run_end],
## which is idempotent per run id, so the points are never counted twice.
##
## Usage:
## [codeblock]
## var moved: Dictionary = BondNights.record(db, profile, flags, run, "death", false)
## [/codeblock]


## Gives the night's bond points, snapshots the night for derived flags
## (build family, House Stakes) and gives any keepsake no scene will hand
## over. Returns patron to steps gained.
static func record(db: GameDb, profile: ProfileData, flags: FlagStore, run: RunData,
		outcome: String, tale_completed: bool) -> Dictionary:
	if db == null or profile == null or run == null:
		return {}
	var book := BondBook.new(db, profile)
	book.set_last_night(snapshot(run, db))
	var moved: Dictionary = book.on_night_ended(outcome, tale_completed, flags)
	book.give_missing_handovers()
	return moved


## The derived-flag snapshot of [param run]: build family and House Stakes,
## each only when its system exists, and the relic ids carried at the end
## (the [code]last_relic.<id>[/code] dialogue condition).
static func snapshot(run: RunData, db: GameDb) -> Dictionary:
	var snap: Dictionary = {}
	var fam: Variant = DerivedFlags.family_of(run, db)
	if fam != null:
		snap["build_family"] = str(fam)
	var pts: Variant = DerivedFlags.call_static("Stakes", "points", [run])
	if pts is int or pts is float:
		snap["stakes_points"] = int(pts)
	var active: Variant = DerivedFlags.call_static("Stakes", "active", [run])
	if active is Dictionary:
		var on: Array = []
		for id: Variant in active:
			if int(active[id]) > 0:
				on.append(str(id))
		snap["stakes"] = on
	var relics: Array = []
	for r: Dictionary in run.relics:
		relics.append(str(r.get("id", "")))
	snap["relics"] = relics
	return snap
