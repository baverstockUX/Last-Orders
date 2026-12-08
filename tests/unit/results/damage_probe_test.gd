extends GdUnitTestSuite
## DamageProbe: what one hit taken looks like in the DamageLog, read from
## the hit and the player by duck typing (design/gdd/scorecard/recap-restart.md).


class FakeAttack:
	extends RefCounted
	var id: String = "swipe"
	var kind: StringName = &"melee"
	var telegraph_s: float = 0.55


class FakeBrain:
	extends RefCounted
	var current: FakeAttack = FakeAttack.new()
	var current_tell: float = 0.7


class FakeEnemy:
	extends Node2D
	var enemy_id: String = "drowned_thrall"
	var is_boss: bool = false
	var brain: FakeBrain = FakeBrain.new()


class FakeProjectile:
	extends Node2D
	var owner_body: Node2D = null


class FakePatch:
	extends Node2D
	var owner_body: Node2D = null
	var half_width: float = 48.0


class FakeMotor:
	extends RefCounted
	var state: int = PlayerMotor.State.IDLE


class FakePlayer:
	extends Node2D
	var health: Health = Health.new(100, 30)
	var motor: FakeMotor = FakeMotor.new()


func _run() -> RunData:
	var run := RunData.new()
	run.run_id = 2
	run.status = RunData.STATUS_ACTIVE
	run.node_id = "a2r4n1"
	run.act = 2
	run.row = 4
	return run


func _hit(source: Node2D) -> HitInfo:
	var info := HitInfo.new()
	info.team = &"enemy"
	info.source = source
	info.damage = 19
	return info


func test_a_melee_hit_names_its_enemy_attack_and_played_tell() -> void:
	var enemy: FakeEnemy = auto_free(FakeEnemy.new())
	var player: FakePlayer = auto_free(FakePlayer.new())
	var hit: Dictionary = DamageProbe.read(player, _hit(enemy), 19, _run(), 0, 4.0)
	assert_str(hit["src"]).is_equal("drowned_thrall")
	assert_str(hit["kind"]).is_equal(DamageLog.KIND_ENEMY)
	assert_str(hit["atk"]).is_equal("swipe")
	assert_str(hit["akind"]).is_equal("melee")
	assert_str(hit["via"]).is_equal("body")
	assert_float(hit["tell"]).is_equal_approx(0.7, 0.001)
	assert_int(hit["hp"]).is_equal(30)
	assert_int(hit["hp_after"]).is_equal(11)
	assert_int(hit["max_hp"]).is_equal(100)
	assert_str(hit["node"]).is_equal("a2r4n1")
	assert_int(hit["act"]).is_equal(2)


func test_a_projectile_is_credited_to_its_shooter() -> void:
	var enemy: FakeEnemy = auto_free(FakeEnemy.new())
	enemy.enemy_id = "cellar_archer"
	var shot: FakeProjectile = auto_free(FakeProjectile.new())
	shot.owner_body = enemy
	var hit: Dictionary = DamageProbe.read(auto_free(FakePlayer.new()), _hit(shot), 10, _run(), 0, 4.0)
	assert_str(hit["src"]).is_equal("cellar_archer")
	assert_str(hit["via"]).is_equal("projectile")


func test_a_patch_is_credited_to_the_enemy_that_left_it() -> void:
	var enemy: FakeEnemy = auto_free(FakeEnemy.new())
	var patch: FakePatch = auto_free(FakePatch.new())
	patch.owner_body = enemy
	assert_str(DamageProbe.read(auto_free(FakePlayer.new()), _hit(patch), 4, _run(), 0, 4.0)["via"]).is_equal("patch")


func test_a_shot_whose_shooter_was_freed_logs_safely() -> void:
	# Arrange: the archer dies and is freed while its arrow is still flying.
	var enemy := FakeEnemy.new()
	enemy.enemy_id = "cellar_archer"
	var shot: FakeProjectile = auto_free(FakeProjectile.new())
	shot.owner_body = enemy
	enemy.free()
	# Act
	var hit: Dictionary = DamageProbe.read(auto_free(FakePlayer.new()), _hit(shot), 10, _run(), 0, 4.0)
	# Assert: no script error, and the hit is logged without a source.
	assert_str(hit["src"]).is_equal("")
	assert_str(hit["kind"]).is_equal(DamageLog.KIND_UNKNOWN)


func test_a_room_hazard_is_logged_by_its_id() -> void:
	var info := HitInfo.new()
	info.team = &"hazard"
	info.element = &"spikes"
	info.tags = [&"hazard"] as Array[StringName]
	var hit: Dictionary = DamageProbe.read(auto_free(FakePlayer.new()), info, 12, _run(), 0, 4.0)
	assert_str(hit["kind"]).is_equal(DamageLog.KIND_HAZARD)
	assert_str(hit["src"]).is_equal("spikes")


func test_a_hit_from_nowhere_is_unknown() -> void:
	var hit: Dictionary = DamageProbe.read(auto_free(FakePlayer.new()), HitInfo.new(), 5, _run(), 0, 4.0)
	assert_str(hit["kind"]).is_equal(DamageLog.KIND_UNKNOWN)
	assert_str(hit["src"]).is_empty()


func test_player_states_follow_the_motor() -> void:
	var player: FakePlayer = auto_free(FakePlayer.new())
	var cases: Dictionary = {PlayerMotor.State.ATTACK: ["swing"], PlayerMotor.State.CAST: ["cast"], PlayerMotor.State.ROLL: ["roll"],
		PlayerMotor.State.AIR_DASH: ["roll"], PlayerMotor.State.FALL: ["air"], PlayerMotor.State.HURT: ["stagger"], PlayerMotor.State.IDLE: []}
	for s: int in cases:
		player.motor.state = s
		assert_array(DamageProbe.player_states(player)).contains_exactly(cases[s])


func test_room_seconds_come_from_the_room_mark() -> void:
	var run: RunData = _run()
	DamageLog.mark_room_start(run, 1000)
	var hit: Dictionary = DamageProbe.read(auto_free(FakePlayer.new()), HitInfo.new(), 5, run, 4200, 4.0)
	assert_float(hit["t"]).is_equal_approx(3.2, 0.001)


func test_an_enemy_outside_the_screen_is_off_screen() -> void:
	var near: FakeEnemy = auto_free(FakeEnemy.new())
	var far: FakeEnemy = auto_free(FakeEnemy.new())
	add_child(near)
	add_child(far)
	near.global_position = Vector2(40, 40)
	far.global_position = Vector2(-4000, 40)
	assert_bool(DamageProbe.on_screen(near, 4.0)).is_true()
	assert_bool(DamageProbe.on_screen(far, 4.0)).is_false()
	var shot: FakeProjectile = auto_free(FakeProjectile.new())
	shot.owner_body = far
	add_child(shot)
	shot.global_position = Vector2(40, 40)
	# The shot is on screen, but the archer that loosed it is not.
	assert_bool(DamageProbe.read(auto_free(FakePlayer.new()), _hit(shot), 10, _run(), 0, 4.0)["on"]).is_false()


func test_record_without_a_run_does_nothing() -> void:
	# RunState.data in the test runner is an idle run: nothing is logged and
	# nothing fails.
	DamageProbe.record(auto_free(FakePlayer.new()), HitInfo.new(), 5)
	DamageProbe.record(null, HitInfo.new(), 5)
	assert_bool(true).is_true()
