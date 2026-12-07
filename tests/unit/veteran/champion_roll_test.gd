extends GdUnitTestSuite
## Champion rolls in the wave planner (veterans-and-classes.md rule 3,
## acceptance 1): fixed seeds, none outside Veteran runs, none in the first
## room, at most champion_max_per_wave per wave, never on bosses.

const SEEDS: int = 300


func _plan(run_seed: int, room: Dictionary, ctx: Dictionary) -> Array[Dictionary]:
	return WavePlanner.new(VeteranTestData.db(), VeteranTestData.streams(run_seed)).plan(room, ctx)


func _champions(waves: Array[Dictionary]) -> Array[int]:
	var per_wave: Array[int] = []
	for w: Dictionary in waves:
		var n: int = 0
		for s: Dictionary in w["spawns"]:
			if str(s.get("champion", "")) != "":
				n += 1
		per_wave.append(n)
	return per_wave


func _total(waves: Array[Dictionary]) -> int:
	var n: int = 0
	for c: int in _champions(waves):
		n += c
	return n


func test_no_champions_outside_veteran_runs() -> void:
	for s: int in SEEDS:
		var waves: Array[Dictionary] = _plan(s, VeteranTestData.fight_room(3), {"act": 3, "row": 6, "veteran": false})
		assert_int(_total(waves)).is_equal(0)


func test_veteran_runs_get_champions_capped_per_wave() -> void:
	var db: GameDb = VeteranTestData.db()
	var cap: int = db.balance_int("veteran", "champion_max_per_wave", 0)
	var total: int = 0
	for s: int in SEEDS:
		var waves: Array[Dictionary] = _plan(s, VeteranTestData.fight_room(3), {"act": 3, "row": 6, "veteran": true})
		for c: int in _champions(waves):
			assert_int(c).is_less_equal(cap)
		total += _total(waves)
	assert_int(total).is_greater(0)


func test_affixes_are_known_ids() -> void:
	var db: GameDb = VeteranTestData.db()
	var ids: Array[String] = VeteranMods.affix_ids(db)
	for s: int in 60:
		for w: Dictionary in _plan(s, VeteranTestData.fight_room(2), {"act": 2, "row": 5, "veteran": true}):
			for sp: Dictionary in w["spawns"]:
				if sp.has("champion"):
					assert_bool(ids.has(str(sp["champion"]))).is_true()


func test_none_in_the_first_room() -> void:
	for s: int in SEEDS:
		var waves: Array[Dictionary] = _plan(s, VeteranTestData.fight_room(1), {"act": 1, "row": 1, "veteran": true})
		assert_int(_total(waves)).is_equal(0)


func test_same_seed_same_champions() -> void:
	var ctx: Dictionary = {"act": 2, "row": 5, "veteran": true}
	for s: int in 40:
		assert_str(str(_plan(s, VeteranTestData.fight_room(2), ctx))).is_equal(str(_plan(s, VeteranTestData.fight_room(2), ctx)))


func test_scripted_fight_first_wave_is_spared() -> void:
	for s: int in SEEDS:
		var waves: Array[Dictionary] = _plan(s, VeteranTestData.fight_room(3), {"act": 3, "row": 4, "veteran": true, "budget": 10})
		if not waves.is_empty():
			assert_int(_champions(waves)[0]).is_equal(0)


func test_bosses_never_champion() -> void:
	var room: Dictionary = VeteranTestData.fight_room(1, "boss", "cellar_warden")
	for s: int in 100:
		assert_int(_total(_plan(s, room, {"act": 1, "row": 8, "veteran": true}))).is_equal(0)


func test_elites_roll_at_the_elite_chance() -> void:
	var room: Dictionary = VeteranTestData.fight_room(1, "elite", "barrel_brute")
	var elite_champs: int = 0
	var n: int = 400
	for s: int in n:
		var waves: Array[Dictionary] = _plan(s, room, {"act": 1, "row": 4, "veteran": true})
		if str(waves[0]["spawns"][0].get("champion", "")) != "":
			elite_champs += 1
	var p: float = VeteranTestData.db().balance_float("veteran", "elite_champion_chance", 0.0)
	assert_float(float(elite_champs) / float(n)).is_between(p - 0.08, p + 0.08)
