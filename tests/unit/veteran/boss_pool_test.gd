extends GdUnitTestSuite
## Veteran boss pool and boss forms on the map (veterans-and-classes.md rules
## 4 and 5, acceptance 1 and 3), fixed seeds.

const SEEDS: int = 200


func _gen() -> MapGenerator:
	return MapGenerator.new(VeteranTestData.db())


func test_fresh_runs_keep_the_default_boss_and_no_form() -> void:
	var gen := _gen()
	for s: int in SEEDS:
		var g: MapGraph = gen.generate(s * 31 + 7, 1)
		assert_str(str(g.boss().content["boss_id"])).is_equal("cellar_warden")
		assert_bool(g.boss().content.has("boss_form")).is_false()


func test_veteran_act1_draws_warden_and_rat_king_with_forms() -> void:
	var gen := _gen()
	var counts: Dictionary = {}
	var forms: int = 0
	for s: int in SEEDS:
		var g: MapGraph = gen.generate(s * 31 + 7, 1, {}, {"veteran": true})
		var id: String = str(g.boss().content["boss_id"])
		counts[id] = int(counts.get(id, 0)) + 1
		if g.boss().content.has("boss_form"):
			forms += 1
			assert_bool(VeteranMods.form(VeteranTestData.db(), id, str(g.boss().content["boss_form"])).is_empty()).is_false()
	assert_int(int(counts.get("cellar_warden", 0)) + int(counts.get("rat_king", 0))).is_equal(SEEDS)
	assert_float(float(counts.get("rat_king", 0)) / float(SEEDS)).is_between(0.28, 0.52)
	assert_float(float(forms) / float(SEEDS)).is_between(0.38, 0.62)


func test_veteran_layout_and_rooms_match_a_normal_night() -> void:
	var gen := _gen()
	for s: int in 40:
		var a: MapGraph = gen.generate(s, 2)
		var b: MapGraph = gen.generate(s, 2, {}, {"veteran": true})
		b.boss().content.erase("boss_form")
		assert_str(b.signature()).is_equal(a.signature())
		for i: int in a.all_nodes().size():
			assert_str(str(b.all_nodes()[i].content.get("room_id", ""))).is_equal(str(a.all_nodes()[i].content.get("room_id", "")))


func test_tale_pinned_boss_is_kept() -> void:
	var gen := _gen()
	var tale: Dictionary = {"id": "rat_court", "planned_boss_overrides": {"act1": "rat_king"}}
	for s: int in 60:
		assert_str(str(gen.generate(s, 1, tale, {"veteran": true}).boss().content["boss_id"])).is_equal("rat_king")


func test_same_seed_same_boss_and_form() -> void:
	var gen := _gen()
	for s: int in 40:
		var a: Dictionary = gen.generate(s, 3, {}, {"veteran": true}).boss().content
		var b: Dictionary = gen.generate(s, 3, {}, {"veteran": true}).boss().content
		assert_str(str(a.get("boss_form", ""))).is_equal(str(b.get("boss_form", "")))
