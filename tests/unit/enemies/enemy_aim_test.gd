extends GdUnitTestSuite
## Shooters face what they shoot at, and hold fire without a sight line
## (play-test fixes: "archers face the wrong way to the way they're shooting",
## "if there is a wall why do archers shoot me through it"). Pure logic:
## [EnemyAim] geometry and the brain's facing and sight decisions.

const DT: float = 1.0 / 60.0


func _archer() -> EnemyBrain:
	var d: EnemyDef = EnemyFixtures.def_of(EnemyFixtures.archer_with_sight())
	return BrainRegistry.create(d, EnemyFixtures.tune(), EnemyFixtures.rng())


# --- EnemyAim geometry ------------------------------------------------------------

func test_facing_toward_a_target_on_the_left_is_minus_one() -> void:
	assert_int(EnemyAim.facing_toward(-120.0, 1)).is_equal(-1)


func test_facing_toward_a_target_on_the_right_is_plus_one() -> void:
	assert_int(EnemyAim.facing_toward(120.0, -1)).is_equal(1)


func test_facing_toward_a_target_straight_above_keeps_the_current_facing() -> void:
	assert_int(EnemyAim.facing_toward(0.5, -1)).is_equal(-1)
	assert_int(EnemyAim.facing_toward(-0.5, 1)).is_equal(1)


func test_muzzle_point_sits_on_the_facing_side() -> void:
	var feet := Vector2(400, 320)
	var bow := Vector2(22, -23)
	assert_vector(EnemyAim.muzzle_point(feet, bow, -1)).is_equal(Vector2(378, 297))
	assert_vector(EnemyAim.muzzle_point(feet, bow, 1)).is_equal(Vector2(422, 297))


func test_sight_line_runs_from_bow_height_on_the_centre_line_to_the_body_centre() -> void:
	var from: Vector2 = EnemyAim.sight_from(Vector2(400, 320), Vector2(22, -23))
	var to: Vector2 = EnemyAim.body_centre(Vector2(100, 320), EnemyAim.DEFAULT_AIM_DY)
	assert_vector(from).is_equal(Vector2(400, 297))
	assert_vector(to).is_equal(Vector2(100, 296))


func test_sight_query_sees_only_solid_terrain() -> void:
	var q: PhysicsRayQueryParameters2D = EnemyAim.terrain_ray(Vector2.ZERO, Vector2(100, 0))
	assert_int(q.collision_mask).is_equal(PhysicsLayers.WORLD_SOLID)
	assert_bool(q.collide_with_areas).is_false()
	assert_bool(q.collide_with_bodies).is_true()


func test_ground_ray_ignores_one_way_planks() -> void:
	var q: PhysicsRayQueryParameters2D = EnemyAim.terrain_ray(Vector2(0, 100), Vector2(0, 400))
	assert_int(q.collision_mask & PhysicsLayers.WORLD_ONEWAY).is_equal(0)


# --- Facing in the brain ------------------------------------------------------------

func test_kiter_backing_away_from_a_target_on_the_left_still_faces_it() -> void:
	var b: EnemyBrain = _archer()
	var s: EnemySenses = EnemyFixtures.senses(0.0, -100.0)
	b.set_cooldown("arrow", 5.0)
	EnemyFixtures.run(b, s, 0.7)
	var i: EnemyIntent = b.tick(s, DT)
	assert_float(i.move_x).is_greater(0.0)
	assert_int(i.facing).is_equal(-1)


func test_archer_faces_a_target_on_its_right_while_it_spawns() -> void:
	var b: EnemyBrain = _archer()
	var s: EnemySenses = EnemyFixtures.senses(0.0, 300.0)
	var i: EnemyIntent = b.tick(s, DT)
	assert_int(b.state).is_equal(EnemyBrain.State.SPAWNING)
	assert_int(i.facing).is_equal(1)


func test_archer_faces_the_target_when_the_tell_starts() -> void:
	var b: EnemyBrain = _archer()
	var s: EnemySenses = EnemyFixtures.senses(0.0, 300.0)
	var at_start: Array[int] = []
	b.attack_started.connect(func(_a: EnemyAttack, _t: float) -> void: at_start.append(b.facing))
	EnemyFixtures.run(b, s, 0.7)
	assert_int(b.state).is_equal(EnemyBrain.State.WINDUP)
	assert_array(at_start).contains_exactly([1])


func test_archer_turns_with_a_target_that_crosses_during_the_tell_and_releases_facing_it() -> void:
	var b: EnemyBrain = _archer()
	var s: EnemySenses = EnemyFixtures.senses(0.0, -300.0)
	var at_release: Array[int] = []
	b.attack_released.connect(func(_a: EnemyAttack) -> void: at_release.append(b.facing))
	EnemyFixtures.run(b, s, 0.7)
	assert_int(b.state).is_equal(EnemyBrain.State.WINDUP)
	s.target_pos = Vector2(300.0, 0.0)
	b.tick(s, DT)
	assert_int(b.facing).is_equal(1)
	EnemyFixtures.run(b, s, 0.8)
	assert_array(at_release).contains_exactly([1])


# --- Sight line --------------------------------------------------------------------

func test_archer_without_a_sight_line_never_starts_a_shot() -> void:
	var b: EnemyBrain = _archer()
	var s: EnemySenses = EnemyFixtures.senses(0.0, -300.0)
	s.line_of_sight = false
	var started: Array[String] = []
	b.attack_started.connect(func(a: EnemyAttack, _t: float) -> void: started.append(a.id))
	EnemyFixtures.run(b, s, 4.0)
	assert_array(started).is_empty()


func test_archer_shoots_with_its_authored_tell_once_the_sight_line_returns() -> void:
	var b: EnemyBrain = _archer()
	var s: EnemySenses = EnemyFixtures.senses(0.0, -300.0)
	s.line_of_sight = false
	var tells: Array[float] = []
	b.attack_started.connect(func(_a: EnemyAttack, t: float) -> void: tells.append(t))
	EnemyFixtures.run(b, s, 2.0)
	s.line_of_sight = true
	EnemyFixtures.run(b, s, 0.1)
	assert_int(tells.size()).is_equal(1)
	assert_float(tells[0]).is_equal_approx(0.75, 0.0001)


func test_blind_archer_closes_in_instead_of_holding_at_long_range() -> void:
	var b: EnemyBrain = _archer()
	var s: EnemySenses = EnemyFixtures.senses(0.0, -400.0)
	b.set_cooldown("arrow", 5.0)
	EnemyFixtures.run(b, s, 0.7)
	assert_float(b.tick(s, DT).move_x).is_equal(0.0)
	s.line_of_sight = false
	var i: EnemyIntent = b.tick(s, DT)
	assert_float(i.move_x).is_less(0.0)
	assert_int(i.facing).is_equal(-1)


func test_blind_archer_inside_its_near_range_waits_rather_than_closing() -> void:
	var b: EnemyBrain = _archer()
	var s: EnemySenses = EnemyFixtures.senses(0.0, -240.0)
	s.line_of_sight = false
	b.set_cooldown("arrow", 5.0)
	EnemyFixtures.run(b, s, 0.7)
	assert_float(b.tick(s, DT).move_x).is_equal(0.0)


func test_blind_wisp_closes_in_and_holds_its_orb() -> void:
	var d: EnemyDef = EnemyFixtures.def_of(EnemyFixtures.wisp_with_sight())
	var b: EnemyBrain = BrainRegistry.create(d, EnemyFixtures.tune(), EnemyFixtures.rng())
	var s: EnemySenses = EnemyFixtures.senses(0.0, 300.0)
	s.line_of_sight = false
	var started: Array[String] = []
	b.attack_started.connect(func(a: EnemyAttack, _t: float) -> void: started.append(a.id))
	EnemyFixtures.run(b, s, 3.0)
	assert_array(started).is_empty()
	assert_float(b.tick(s, DT).move_x).is_greater(0.0)


func test_melee_attacks_do_not_need_a_sight_line() -> void:
	var d: EnemyDef = EnemyFixtures.def_of(EnemyFixtures.grunt())
	var b: EnemyBrain = BrainRegistry.create(d, EnemyFixtures.tune(), EnemyFixtures.rng())
	var s: EnemySenses = EnemyFixtures.senses(0.0, 40.0)
	s.line_of_sight = false
	var started: Array[String] = []
	b.attack_started.connect(func(a: EnemyAttack, _t: float) -> void: started.append(a.id))
	EnemyFixtures.run(b, s, 0.7)
	assert_array(started).contains_exactly(["club_lunge"])


func test_sight_flag_reads_from_attack_data() -> void:
	var d: EnemyDef = EnemyFixtures.def_of(EnemyFixtures.archer_with_sight())
	assert_bool(d.attacks[0].needs_sight()).is_true()
	assert_bool(d.needs_sight()).is_true()
	assert_bool(EnemyFixtures.def_of(EnemyFixtures.grunt()).needs_sight()).is_false()
