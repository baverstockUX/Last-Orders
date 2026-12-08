extends GdUnitTestSuite
## House Stakes on wave plans (design/gdd/scorecard/house-stakes.md):
## Champion Escort and Champions rank 2, on the rooms stream, never in the
## first room or a boss room.


func _db() -> GameDb:
	return VeteranTestData.db()


func _waves(ids: Array) -> Array[Dictionary]:
	var spawns: Array = []
	for id: Variant in ids:
		spawns.append({"enemy_id": str(id), "spawn_point": "", "bodies": 1})
	var out: Array[Dictionary] = [{"delay_s": 0.0, "ignore_cap": false, "spawns": spawns}]
	return out


func _champions(waves: Array[Dictionary]) -> int:
	var n: int = 0
	for w: Dictionary in waves:
		for s: Dictionary in w["spawns"]:
			if str(s.get("champion", "")) != "":
				n += 1
	return n


func test_escort_joins_an_elite_room_as_a_champion() -> void:
	var db: GameDb = _db()
	var streams: RngStreams = VeteranTestData.streams(11)
	var waves: Array[Dictionary] = _waves(["barrel_brute"])
	StakesWaves.apply(WavePlanner.new(db, streams), db, streams, waves, {"stakes": {"elite_escort": 1}, "row": 4}, "elite", 1)
	var spawns: Array = waves[0]["spawns"]
	assert_int(spawns.size()).is_equal(2)
	var escort: Dictionary = spawns[1]
	assert_str(str(db.enemy(str(escort["enemy_id"]))["tier"])).is_equal("normal")
	assert_str(str(escort.get("champion", ""))).is_not_empty()


func test_escort_is_deterministic_per_seed() -> void:
	var db: GameDb = _db()
	var a: Array[Dictionary] = _waves(["barrel_brute"])
	var b: Array[Dictionary] = _waves(["barrel_brute"])
	var sa: RngStreams = VeteranTestData.streams(99)
	var sb: RngStreams = VeteranTestData.streams(99)
	StakesWaves.apply(WavePlanner.new(db, sa), db, sa, a, {"stakes": {"elite_escort": 1}, "row": 4}, "elite", 2)
	StakesWaves.apply(WavePlanner.new(db, sb), db, sb, b, {"stakes": {"elite_escort": 1}, "row": 4}, "elite", 2)
	assert_str(JSON.stringify(a)).is_equal(JSON.stringify(b))


func test_no_escort_in_fights_first_rooms_or_without_the_wager() -> void:
	var db: GameDb = _db()
	var streams: RngStreams = VeteranTestData.streams(5)
	var planner := WavePlanner.new(db, streams)
	var fight: Array[Dictionary] = _waves(["cellar_grunt"])
	StakesWaves.apply(planner, db, streams, fight, {"stakes": {"elite_escort": 1}, "row": 4}, "fight", 1)
	assert_int((fight[0]["spawns"] as Array).size()).is_equal(1)
	var first: Array[Dictionary] = _waves(["barrel_brute"])
	StakesWaves.apply(planner, db, streams, first, {"stakes": {"elite_escort": 1}, "first_room": true}, "elite", 1)
	assert_int((first[0]["spawns"] as Array).size()).is_equal(1)
	var none: Array[Dictionary] = _waves(["barrel_brute"])
	StakesWaves.apply(planner, db, streams, none, {"stakes": {}, "row": 4}, "elite", 1)
	assert_int((none[0]["spawns"] as Array).size()).is_equal(1)
	var boss: Array[Dictionary] = _waves(["cellar_warden"])
	StakesWaves.apply(planner, db, streams, boss, {"stakes": {"elite_escort": 1, "champions": 2}, "row": 8}, "boss", 1)
	assert_int((boss[0]["spawns"] as Array).size()).is_equal(1)
	assert_int(_champions(boss)).is_equal(0)


func test_champions_rank_two_adds_up_to_the_cap() -> void:
	var db: GameDb = _db()
	var streams: RngStreams = VeteranTestData.streams(3)
	var waves: Array[Dictionary] = _waves(["cellar_grunt", "cellar_grunt", "cellar_grunt"])
	waves.append(_waves(["cellar_grunt", "cellar_grunt"])[0])
	var made: int = StakesWaves.extra_champions(db, streams, waves, 1, 100.0, 1, false)
	assert_int(made).is_equal(2)
	assert_int(_champions(waves)).is_equal(2)


func test_champions_rank_two_spares_a_scripted_first_wave_and_existing_champions() -> void:
	var db: GameDb = _db()
	var streams: RngStreams = VeteranTestData.streams(4)
	var waves: Array[Dictionary] = _waves(["cellar_grunt"])
	waves.append(_waves(["cellar_grunt"])[0])
	(waves[1]["spawns"][0] as Dictionary)["champion"] = "quick"
	assert_int(StakesWaves.extra_champions(db, streams, waves, 1, 100.0, 1, true)).is_equal(0)
	assert_str(str(waves[1]["spawns"][0]["champion"])).is_equal("quick")


func test_planner_runs_the_hook() -> void:
	var db: GameDb = _db()
	var streams: RngStreams = VeteranTestData.streams(21)
	var room: Dictionary = VeteranTestData.fight_room(1, "elite", "barrel_brute")
	var waves: Array[Dictionary] = WavePlanner.new(db, streams).plan(room, {"act": 1, "row": 4, "stakes": {"elite_escort": 1}})
	var normals_champion: int = 0
	for w: Dictionary in waves:
		for s: Dictionary in w["spawns"]:
			if str(db.enemy(str(s["enemy_id"])).get("tier", "")) == "normal" and str(s.get("champion", "")) != "":
				normals_champion += 1
	assert_int(normals_champion).is_greater_equal(1)
