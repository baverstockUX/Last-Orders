extends GdUnitTestSuite
## DamageLog: the ring buffer of hits taken kept on the run for the death
## recap (design/gdd/scorecard/recap-restart.md, "Damage log").


func _run() -> RunData:
	var run := RunData.new()
	run.run_id = 3
	run.status = RunData.STATUS_ACTIVE
	return run


func test_make_fills_defaults_and_drops_unknown_states() -> void:
	var hit: Dictionary = DamageLog.make({"src": "cellar_grunt", "dmg": 15, "hp": 40, "st": ["swing", "dancing", "swing"]})
	assert_str(hit["kind"]).is_equal(DamageLog.KIND_ENEMY)
	assert_int(hit["hp_after"]).is_equal(25)
	assert_array(hit["st"]).contains_exactly(["swing"])
	assert_bool(hit["on"]).is_true()
	assert_float(hit["t"]).is_equal(-1.0)


func test_make_without_a_source_is_unknown() -> void:
	assert_str(DamageLog.make({"dmg": 4})["kind"]).is_equal(DamageLog.KIND_UNKNOWN)
	assert_str(DamageLog.make({"src": "x", "kind": "weird"})["kind"]).is_equal(DamageLog.KIND_UNKNOWN)


func test_push_keeps_only_the_last_hits() -> void:
	var run: RunData = _run()
	for i: int in 11:
		DamageLog.push(run, DamageLog.make({"src": "rat_swarm", "dmg": i + 1, "hp": 100}), 8)
	var hits: Array[Dictionary] = DamageLog.hits(run)
	assert_int(hits.size()).is_equal(8)
	assert_int(hits[0]["dmg"]).is_equal(4)
	assert_int(hits[7]["dmg"]).is_equal(11)


func test_push_totals_every_hit_not_only_the_kept_ones() -> void:
	var run: RunData = _run()
	for i: int in 10:
		DamageLog.push(run, DamageLog.make({"src": "rat_swarm", "dmg": 2, "hp": 100}), 3)
	DamageLog.push(run, DamageLog.make({"dmg": 5, "hp": 100}), 3)
	assert_int(int(DamageLog.totals(run)["rat_swarm"])).is_equal(20)
	assert_int(int(DamageLog.counts(run)["rat_swarm"])).is_equal(10)
	assert_int(int(DamageLog.totals(run)["unknown"])).is_equal(5)


func test_push_ignores_hits_of_no_damage_and_no_run() -> void:
	var run: RunData = _run()
	DamageLog.push(run, DamageLog.make({"src": "rat_swarm", "dmg": 0, "hp": 10}))
	DamageLog.push(null, DamageLog.make({"src": "rat_swarm", "dmg": 5, "hp": 10}))
	assert_array(DamageLog.hits(run)).is_empty()


func test_an_old_save_without_a_log_reads_as_empty() -> void:
	var run := RunData.new()
	run.from_dict({"run_id": 4, "status": "active", "run_stats": {"kills": 3}})
	assert_array(DamageLog.hits(run)).is_empty()
	assert_dict(DamageLog.totals(run)).is_empty()
	assert_array(DamageLog.snapshot(run)["hits"]).is_empty()


func test_the_log_survives_a_save_and_load() -> void:
	var run: RunData = _run()
	DamageLog.push(run, DamageLog.make({"src": "cellar_archer", "dmg": 10, "hp": 14, "atk": "arrow", "on": false, "tell": 0.75}))
	var back := RunData.new()
	back.from_dict(JSON.parse_string(JSON.stringify(run.to_dict())))
	var hits: Array[Dictionary] = DamageLog.hits(back)
	assert_int(hits.size()).is_equal(1)
	assert_str(hits[0]["atk"]).is_equal("arrow")
	assert_bool(hits[0]["on"]).is_false()
	assert_float(hits[0]["tell"]).is_equal_approx(0.75, 0.001)


func test_room_seconds_from_the_mark() -> void:
	var run: RunData = _run()
	assert_float(DamageLog.room_seconds(run, 5000)).is_equal(-1.0)
	DamageLog.mark_room_start(run, 2000)
	assert_float(DamageLog.room_seconds(run, 5500)).is_equal_approx(3.5, 0.001)
	# A mark from before a restart of the game (the clock went backwards).
	assert_float(DamageLog.room_seconds(run, 1000)).is_equal(-1.0)


func test_snapshot_carries_the_last_hits_and_the_belt() -> void:
	var run: RunData = _run()
	run.luck = 2
	run.max_hp = 120
	run.consumables = ["healing_draught", null, "firepot"]
	for i: int in 6:
		DamageLog.push(run, DamageLog.make({"src": "cellar_grunt", "dmg": i + 1, "hp": 100}))
	var snap: Dictionary = DamageLog.snapshot(run, 5)
	assert_int((snap["hits"] as Array).size()).is_equal(5)
	assert_int(int((snap["hits"] as Array)[0]["dmg"])).is_equal(2)
	assert_array(snap["belt"]).contains_exactly(["healing_draught", "firepot"])
	assert_int(snap["luck"]).is_equal(2)
	assert_int(snap["max_hp"]).is_equal(120)


func test_max_hits_falls_back_without_the_recap_section() -> void:
	assert_int(DamageLog.max_hits(DataFactory.db({}))).is_equal(DamageLog.DEFAULT_MAX_HITS)
	assert_int(DamageLog.max_hits(null)).is_equal(DamageLog.DEFAULT_MAX_HITS)
