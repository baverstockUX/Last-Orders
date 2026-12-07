extends GdUnitTestSuite
## Act 1 run-to-run variety (design/gdd/scorecard/map-routes.md "Variety"):
## over many nights the Act 1 enemy mix and room set must differ noticeably.
## Runs on the shipped data (res://data): each night generates the Act 1
## map and plans every Fight room on it as the combat room would. The same
## nights planned without a cast stand in for the old data, which must fail
## the thresholds, so the test proves the casts are what makes the
## difference. Also checks the new rooms against the platform grammar and
## the gentle start of the row budget curve.

const NIGHTS: int = 200
## A night's mix signature: its three most common Act 1 enemies, in order.
const TOP: int = 3
## Thresholds (see the design note). Measured on 200 nights: with casts 40
## signatures and 5 leading enemies; the uncast pool 21 and 4. Act 1 had 10
## Fight rooms before this lane, 16 after.
const MIN_SIGNATURES: int = 32
const MIN_LEADERS: int = 5
const MIN_ROOMS: int = 16
## Ids of the rooms this lane added (all must pass the grammar).
const NEW_ROOMS: Array[String] = ["a1_fight_hoist_shaft", "a1_fight_spigot_row", "a1_fight_split_cellar",
	"a1_fight_tun_room", "a1_fight_long_drift", "a1_fight_seep_channel"]

var _db: GameDb


func _shipped() -> GameDb:
	if _db == null:
		_db = GameDb.new()
		_db.load_from_dir()
	return _db


static func _run_seed(night: int) -> int:
	return night * 7919 + 13


## {"signature": String, "leader": String, "rooms": Array, "ids": Dictionary}
## for one night; [param cast] null draws the night's cast, "" plans with none.
func _night(night: int, cast: Variant) -> Dictionary:
	var db: GameDb = _shipped()
	var run_seed: int = _run_seed(night)
	var graph: MapGraph = MapGenerator.new(db).generate(run_seed, 1)
	var streams := RngStreams.new()
	streams.begin_run(run_seed)
	var planner := WavePlanner.new(db, streams)
	var counts: Dictionary = {}
	var rooms: Array = []
	for n: MapNode in graph.all_nodes():
		if n.type != MapNode.FIGHT:
			continue
		var room_id: String = str(n.content.get("room_id", ""))
		rooms.append(room_id)
		var ctx: Dictionary = {"act": 1, "row": n.row}
		if cast != null:
			ctx["cast"] = cast
		for w: Dictionary in planner.plan(db.room(room_id), ctx):
			for s: Dictionary in w["spawns"]:
				counts[s["enemy_id"]] = int(counts.get(s["enemy_id"], 0)) + 1
	var ids: Array = counts.keys()
	ids.sort_custom(func(a: String, b: String) -> bool:
		return counts[a] > counts[b] or (counts[a] == counts[b] and a < b))
	var top: Array = ids.slice(0, TOP)
	return {"signature": ",".join(PackedStringArray(top)), "leader": str(ids[0]) if not ids.is_empty() else "",
		"rooms": rooms, "ids": counts}


func _tally(cast: Variant) -> Dictionary:
	var sigs: Dictionary = {}
	var leaders: Dictionary = {}
	var rooms: Dictionary = {}
	var kinds: Dictionary = {}
	for night: int in NIGHTS:
		var r: Dictionary = _night(night, cast)
		sigs[r["signature"]] = true
		leaders[r["leader"]] = true
		for id: Variant in r["rooms"]:
			rooms[str(id)] = true
		for id: Variant in (r["ids"] as Dictionary).keys():
			kinds[str(id)] = true
	return {"signatures": sigs.size(), "leaders": leaders.size(), "rooms": rooms.size(), "kinds": kinds.size()}


func test_act_one_mixes_differ_from_night_to_night_where_the_old_pool_did_not() -> void:
	var cast: Dictionary = _tally(null)
	var old: Dictionary = _tally("")
	prints("act 1 variety over %d nights: new %s, uncast pool %s" % [NIGHTS, cast, old])
	assert_int(int(cast["signatures"])).is_greater_equal(MIN_SIGNATURES)
	assert_int(int(cast["leaders"])).is_greater_equal(MIN_LEADERS)
	assert_int(int(cast["kinds"])).is_greater(int(old["kinds"]))
	# The old pool fails the same bar.
	assert_int(int(old["signatures"])).is_less(MIN_SIGNATURES)
	assert_int(int(old["leaders"])).is_less(MIN_LEADERS)


func test_act_one_nights_meet_at_least_sixteen_rooms() -> void:
	var t: Dictionary = _tally(null)
	assert_int(int(t["rooms"])).is_greater_equal(MIN_ROOMS)
	var fight_rooms: int = 0
	for r: Dictionary in _shipped().pool(&"rooms"):
		if int(r.get("act", 0)) == 1 and str(r.get("kind", "")) == "fight" and str(r.get("tale_id", "")) == "":
			fight_rooms += 1
	assert_int(fight_rooms).is_greater_equal(MIN_ROOMS)


func test_every_cast_is_drawn_and_one_night_keeps_one_cast() -> void:
	var db: GameDb = _shipped()
	var seen: Dictionary = {}
	for night: int in NIGHTS:
		var c: Dictionary = WavePlanner.cast_for(db, _run_seed(night), 1)
		assert_dict(c).is_not_empty()
		seen[str(c["id"])] = true
		# Same night, same cast, whatever else the streams did.
		assert_str(str(WavePlanner.cast_for(db, _run_seed(night), 1)["id"])).is_equal(str(c["id"]))
	assert_int(seen.size()).is_equal(5)


func test_guests_use_enemies_that_exist_and_have_art() -> void:
	var db: GameDb = _shipped()
	var casts: Variant = db.balance_value("encounters", "casts.1", [])
	for c: Dictionary in casts:
		for id: String in c.get("guests", {}):
			assert_bool(db.has_entry(&"enemies", id)).override_failure_message(id).is_true()
			assert_str(str(db.enemy(id).get("tier", ""))).is_equal("normal")
			assert_bool(DirAccess.dir_exists_absolute("res://assets/art/sprites/%s" % id)).override_failure_message(id).is_true()
		for id: String in c.get("weights", {}):
			assert_bool(db.has_entry(&"enemies", id)).override_failure_message(id).is_true()


func test_new_act_one_rooms_pass_the_platform_grammar() -> void:
	var db: GameDb = _shipped()
	var grammar: Dictionary = db.balance_value("rooms", "grammar", {})
	var widths: Dictionary = db.balance_value("rooms", "size_widths", {})
	var sizes: Dictionary = {}
	for id: String in NEW_ROOMS:
		assert_bool(db.has_entry(&"rooms", id)).override_failure_message(id).is_true()
		var room: Dictionary = db.room(id)
		var problems: PackedStringArray = RoomValidator.validate(RoomParser.parse(room), room, grammar, widths)
		assert_array(Array(problems)).override_failure_message("%s: %s" % [id, problems]).is_empty()
		sizes[RoomValidator.size_class("fight", str(room["grid"][0]).length(), widths)] = true
	# Two of each size, so every row's size weights meet new rooms.
	assert_int(sizes.size()).is_equal(3)


func test_rows_one_to_three_stay_gentle() -> void:
	var db: GameDb = _shipped()
	var planner := WavePlanner.new(db, RngStreams.new())
	var old_f1: Array[int] = []
	for row: int in range(1, 7):
		old_f1.append(WavePlanner.budget(row, db.balance_int("rooms", "budget_base", 8), db.balance_int("rooms", "budget_per_row", 2)))
	var curve: Array[int] = []
	for row: int in range(1, 7):
		curve.append(planner.row_budget(1, row))
	prints("act 1 budget by row: %s (F1 was %s)" % [curve, old_f1])
	for i: int in range(1, curve.size()):
		assert_int(curve[i]).is_greater_equal(curve[i - 1])
	for i: int in 3:
		assert_int(curve[i]).is_less_equal(old_f1[i])
	assert_int(curve[2]).is_less(old_f1[2])
	# The deep rows still ramp up: row 6 at least half again row 1.
	assert_int(curve[5] * 2).is_greater_equal(curve[0] * 3)
	# Other acts keep F1.
	assert_int(planner.row_budget(2, 4)).is_equal(old_f1[3])
