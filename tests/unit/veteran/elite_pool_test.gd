extends GdUnitTestSuite
## Elite pools on every night (veterans-and-classes.md rule 6, acceptance 4):
## Act 2 elite rooms draw the Hollow Cantor as well as the Siren Matron, a
## Tale slot forces its elite, and one-entry pools take no draw.


func _elite_room(act: int, authored: String) -> Dictionary:
	return VeteranTestData.fight_room(act, "elite", authored)


func test_act2_elites_include_the_hollow_cantor() -> void:
	var counts: Dictionary = {}
	var n: int = 300
	for s: int in n:
		var waves: Array[Dictionary] = WavePlanner.new(VeteranTestData.db(), VeteranTestData.streams(s)).plan(_elite_room(2, "siren_matron"), {"act": 2, "row": 4})
		var id: String = str(waves[0]["spawns"][0]["enemy_id"])
		counts[id] = int(counts.get(id, 0)) + 1
	assert_int(int(counts.get("hollow_cantor", 0))).is_greater(0)
	assert_int(int(counts.get("siren_matron", 0))).is_greater(int(counts.get("hollow_cantor", 0)))
	assert_float(float(counts.get("hollow_cantor", 0)) / float(n)).is_between(0.3, 0.5)


func test_forced_elite_wins() -> void:
	for s: int in 30:
		var waves: Array[Dictionary] = WavePlanner.new(VeteranTestData.db(), VeteranTestData.streams(s)).plan(_elite_room(2, "siren_matron"), {"act": 2, "row": 4, "elite_id": "hollow_cantor"})
		assert_str(str(waves[0]["spawns"][0]["enemy_id"])).is_equal("hollow_cantor")


func test_single_entry_pool_takes_no_draw() -> void:
	var s := VeteranTestData.streams(5)
	var p := WavePlanner.new(VeteranTestData.db(), s)
	var snapshot: Dictionary = s.get_state()
	assert_str(p.elite_for(1)).is_equal("barrel_brute")
	assert_str(p.elite_for(3)).is_equal("debt_collector")
	assert_dict(s.get_state()).is_equal(snapshot)


func test_tale_slot_reads_elite_overrides() -> void:
	var rules := TaleRules.new(VeteranTestData.db(), "drowned_choir")
	assert_str(rules.elite_override("act2_first", "")).is_equal("hollow_cantor")
