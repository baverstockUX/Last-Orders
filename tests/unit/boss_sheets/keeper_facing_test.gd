extends GdUnitTestSuite
## The Lantern-Keeper faces the player when a wind-up starts (critic round 2
## asked: in the stage captures he seemed to face away during the Hammer Fall
## and Chain Lash tells). Uses the shipped enemy entry on purpose: the walk
## style and ranges that decide the facing are data.

const NEAR_PX: float = 100.0


func _keeper() -> BossBrain:
	var db: GameDb = GameData.db
	if db == null or not db.is_loaded():
		GameData.load_all()
		db = GameData.db
	var d: EnemyDef = EnemyFixtures.def_of(db.enemy("lantern_keeper"), 2)
	return BrainRegistry.create(d, EnemyFixtures.tune(), EnemyFixtures.rng()) as BossBrain


func _windup_facing(target_x: float, attack_id: String) -> int:
	var b: BossBrain = _keeper()
	var seen: Array[int] = []
	b.attack_started.connect(func(a: EnemyAttack, _tell: float) -> void:
		if a.id == attack_id and seen.is_empty():
			seen.append(b.facing))
	var s: EnemySenses = EnemyFixtures.senses(0.0, target_x)
	for a: EnemyAttack in b.def.attacks:
		if a.id == attack_id:
			b.forced = a
	EnemyFixtures.run(b, s, 3.0)
	assert_bool(seen.is_empty()).override_failure_message("%s never started" % attack_id).is_false()
	return seen[0] if not seen.is_empty() else 0


func test_hammer_fall_windup_faces_a_player_on_the_left() -> void:
	assert_int(_windup_facing(-NEAR_PX, "hammer_fall")).is_equal(-1)


func test_hammer_fall_windup_faces_a_player_on_the_right() -> void:
	assert_int(_windup_facing(NEAR_PX, "hammer_fall")).is_equal(1)


func test_chain_lash_windup_faces_the_player_on_either_side() -> void:
	assert_int(_windup_facing(-NEAR_PX, "chain_lash")).is_equal(-1)
	assert_int(_windup_facing(NEAR_PX, "chain_lash")).is_equal(1)


func test_facing_holds_through_the_tell_when_the_player_crosses() -> void:
	# The tell is a commitment: once it starts he does not track (the player may roll behind).
	var b: BossBrain = _keeper()
	var s: EnemySenses = EnemyFixtures.senses(0.0, -NEAR_PX)
	var started: Array[bool] = [false]
	b.attack_started.connect(func(_a: EnemyAttack, _tell: float) -> void: started[0] = true)
	var guard: int = 0
	while not started[0] and guard < 600:
		b.tick(s, 1.0 / 60.0)
		guard += 1
	assert_bool(started[0]).is_true()
	s.target_pos.x = NEAR_PX
	b.tick(s, 1.0 / 60.0)
	assert_int(b.state).is_equal(EnemyBrain.State.WINDUP)
	assert_int(b.facing).is_equal(-1)
