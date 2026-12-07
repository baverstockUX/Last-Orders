extends GdUnitTestSuite
## Boss arena rules (design/gdd/boss-arenas.md): which tools and phase
## changes each arena has, R1 (no Daze or damage during PHASE_SHIFT, INTRO,
## DEAD), the tide per phase, chip rain targeting, toll range, re-arm
## progress and the cellar shelf run. Fixtures are factory dictionaries; one
## test checks the shipped data and rooms.


func _section() -> Dictionary:
	return {
		"dmg_mult_per_act": 0.35, "dc_per_act": 2,
		"rooms": {
			"cellar": {"tools": ["cask"], "phase_changes": {"2": "shelf"}},
			"basin": {"tools": ["bell"], "phase_changes": {"2": "tide", "3": "tide"}, "pulpit_boss": "drowned_choirmaster"},
			"ring": {"tools": ["die"], "phase_changes": {"2": "dice_reform", "3": "chip_rain"}},
		},
		"cask": {"at": [0.3, 0.7], "damage": 18, "save_stat": "finesse", "save_d": 8, "on_save": "half", "boss_damage": 70},
		"tide": {"levels_px": [0, 12, 24], "speed_mult": [1.0, 0.8, 0.65]},
	}


func test_tools_and_phase_changes_per_arena() -> void:
	var cellar := ArenaRules.new(_section(), "cellar", 1)
	assert_array(cellar.tools()).contains_exactly(["cask"])
	assert_str(cellar.phase_change(2)).is_equal("shelf")
	assert_str(cellar.phase_change(3)).is_equal("")
	var basin := ArenaRules.new(_section(), "basin", 2)
	assert_array(basin.tools()).contains_exactly(["bell"])
	assert_str(basin.pulpit_boss()).is_equal("drowned_choirmaster")
	var ring := ArenaRules.new(_section(), "ring", 3)
	assert_str(ring.phase_change(3)).is_equal("chip_rain")
	assert_bool(ArenaRules.new(_section(), "nowhere", 1).is_known()).is_false()


func test_positions_are_fractions() -> void:
	var r := ArenaRules.new(_section(), "cellar", 1)
	assert_array(r.positions("cask")).contains_exactly([0.3, 0.7])
	assert_float(r.num("cask", "boss_damage")).is_equal(70.0)


func test_player_damage_scales_by_act_like_room_hazards() -> void:
	# rooms-and-floors.md F6: 18 x (1 + 0.35 x (act - 1)); saved = half.
	assert_int(ArenaRules.new(_section(), "cellar", 1).hazard("cask").player_damage(false)).is_equal(18)
	assert_int(ArenaRules.new(_section(), "cellar", 1).hazard("cask").player_damage(true)).is_equal(9)
	assert_int(ArenaRules.new(_section(), "cellar", 2).hazard("cask").player_damage(false)).is_equal(24)


func test_tools_never_daze_or_hurt_in_shift_intro_or_death() -> void:
	for st: EnemyBrain.State in [EnemyBrain.State.PHASE_SHIFT, EnemyBrain.State.INTRO, EnemyBrain.State.DEAD, EnemyBrain.State.SPAWNING]:
		assert_bool(ArenaRules.can_daze(st)).is_false()
		assert_bool(ArenaRules.can_hurt(st)).is_false()
	for st: EnemyBrain.State in [EnemyBrain.State.MOVE, EnemyBrain.State.WINDUP, EnemyBrain.State.ATTACK, EnemyBrain.State.RECOVER, EnemyBrain.State.DAZED]:
		assert_bool(ArenaRules.can_daze(st)).is_true()


func test_tide_rises_a_step_per_phase() -> void:
	var r := ArenaRules.new(_section(), "basin", 2)
	assert_float(r.tide_level_px(1)).is_equal(0.0)
	assert_float(r.tide_level_px(2)).is_equal(12.0)
	assert_float(r.tide_level_px(3)).is_equal(24.0)
	assert_float(r.tide_level_px(9)).is_equal(24.0)
	assert_float(r.tide_speed_mult(1)).is_equal(1.0)
	assert_float(r.tide_speed_mult(3)).is_equal(0.65)


func test_chip_rain_alternates_player_then_boss() -> void:
	assert_float(ArenaRules.chip_target_x(0, 100.0, 500.0, true)).is_equal(100.0)
	assert_float(ArenaRules.chip_target_x(1, 100.0, 500.0, true)).is_equal(500.0)
	assert_float(ArenaRules.chip_target_x(2, 100.0, 500.0, true)).is_equal(100.0)
	assert_float(ArenaRules.chip_target_x(1, 100.0, 500.0, false)).is_equal(100.0)


func test_toll_radius_and_rearm_progress() -> void:
	assert_bool(ArenaRules.in_toll(Vector2(220, 0), Vector2.ZERO, 220.0)).is_true()
	assert_bool(ArenaRules.in_toll(Vector2(221, 0), Vector2.ZERO, 220.0)).is_false()
	assert_float(ArenaRules.rearm_progress(0.0, 16.0)).is_equal(0.0)
	assert_float(ArenaRules.rearm_progress(8.0, 16.0)).is_equal(0.5)
	assert_float(ArenaRules.rearm_progress(40.0, 16.0)).is_equal(1.0)


func test_shelf_claims_the_highest_central_run_and_its_candle() -> void:
	var room: Dictionary = {"id": "t", "grid": [
		"##########",
		"#...L....#",
		"#..====..#",
		"#........#",
		"#=.....==#",
		"#P.......#",
		"##########",
	]}
	var l: RoomLayout = RoomParser.parse(room)
	var lights_before: int = l.lights.size()
	var run: Array[Vector2i] = ArenaShelf.claim_run(l)
	assert_int(run.size()).is_equal(4)
	assert_int(run[0].y).is_equal(2)
	assert_int(run[0].x).is_equal(3)
	assert_bool(l.is_oneway(Vector2i(3, 2))).is_false()
	assert_bool(l.is_oneway(Vector2i(7, 4))).is_true()
	assert_int(l.lights.size()).is_equal(lights_before - 1)


func test_shipped_boss_rooms_name_known_arenas() -> void:
	var db: GameDb = VeteranTestData.db()
	var section: Dictionary = db.balance("arenas")
	var seen: Array[String] = []
	for room: Dictionary in db.entries(&"rooms"):
		if str(room.get("kind", "")) == "boss":
			var a: String = str(room.get("arena", ""))
			assert_str(a).is_not_empty()
			assert_bool(ArenaRules.new(section, a, int(room.get("act", 1))).is_known()).is_true()
			seen.append(a)
	assert_int(seen.size()).is_equal(3)
	for a: String in ["cellar", "basin", "ring"]:
		assert_bool(ArenaRules.new(section, a, 1).is_known()).is_true()
