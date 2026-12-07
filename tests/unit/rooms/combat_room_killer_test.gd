extends GdUnitTestSuite
## Room.killer_id: the story id of whatever dealt a hit, safe when the
## shooter has been freed before its projectile lands (bot run script error).

const Room = preload("res://src/gameplay/rooms/combat_room.gd")


class FakeEnemy:
	extends Node2D
	var enemy_id: String = "cellar_archer"


class FakeProjectile:
	extends Node2D
	var owner_body: Node2D = null


func _hit(source: Node2D) -> HitInfo:
	var info := HitInfo.new()
	info.team = &"enemy"
	info.source = source
	return info


func test_a_shot_names_its_live_shooter() -> void:
	var enemy: FakeEnemy = auto_free(FakeEnemy.new())
	var shot: FakeProjectile = auto_free(FakeProjectile.new())
	shot.owner_body = enemy
	assert_str(Room.killer_id(_hit(shot))).is_equal("cellar_archer")


func test_a_shot_whose_shooter_was_freed_names_nobody() -> void:
	# Arrange: the archer is freed while its arrow flies.
	var enemy := FakeEnemy.new()
	var shot: FakeProjectile = auto_free(FakeProjectile.new())
	shot.owner_body = enemy
	enemy.free()
	# Act and assert: no script error; the hit falls back to its element.
	var info: HitInfo = _hit(shot)
	assert_str(Room.killer_id(info)).is_equal(String(info.element))


func test_a_freed_source_names_nobody() -> void:
	var enemy := FakeEnemy.new()
	var info: HitInfo = _hit(enemy)
	enemy.free()
	assert_str(Room.killer_id(info)).is_equal("")
