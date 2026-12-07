extends GdUnitTestSuite
## The player's Firebolt in a physics world (combat.md R7): it stops on solid
## terrain with its leading edge at the surface and reports where, passes
## one-way planks, still lands on an enemy hurtbox in the open, and never
## reaches a hurtbox behind a wall, also when cast with the caster pressed
## against that wall.

const SPEED: float = 600.0
const RADIUS: float = 16.0
const LIFE_S: float = 1.5
const WALL_X: float = 300.0
const WALL := Rect2(WALL_X, 0.0, 16.0, 352.0)
const SHOT_Y: float = 200.0

var _world: Node2D


func before_test() -> void:
	_world = auto_free(Node2D.new())
	add_child(_world)


func after_test() -> void:
	if is_instance_valid(_world):
		_world.queue_free()


func _solid(r: Rect2, layer: int = PhysicsLayers.WORLD_SOLID, one_way: bool = false) -> StaticBody2D:
	var b := StaticBody2D.new()
	b.collision_layer = layer
	b.collision_mask = 0
	var cs := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = r.size
	cs.shape = shape
	cs.position = r.get_center()
	cs.one_way_collision = one_way
	b.add_child(cs)
	_world.add_child(b)
	return b


func _enemy_hurtbox(at: Vector2) -> Hurtbox:
	var hb := Hurtbox.new()
	hb.team = &"enemy"
	hb.collision_layer = PhysicsLayers.ENEMY_HURTBOX
	hb.collision_mask = 0
	hb.monitoring = false
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(24, 48)
	cs.shape = r
	hb.add_child(cs)
	hb.position = at
	_world.add_child(hb)
	return hb


func _bolt(at: Vector2, dir: float) -> SpellProjectile:
	var info := HitInfo.new()
	info.team = &"player"
	info.damage = 10
	var p: SpellProjectile = SpellProjectile.create(info, Vector2(dir * SPEED, 0.0), RADIUS, LIFE_S)
	p.global_position = at
	return p


## Adds [param p] to the world (signals are connected first, as the player
## body does, because a bolt cast into a wall expires as it enters the tree)
## and follows it until it leaves the tree or [param frames] pass; returns
## {"last": last position, "gone": removed, "expired": Array of expiry points,
## "hits": hurtboxes hit}.
func _follow(p: SpellProjectile, frames: int) -> Dictionary:
	var out: Dictionary = {"last": p.global_position, "gone": false, "expired": [], "hits": []}
	p.expired.connect(func(at: Vector2) -> void: (out["expired"] as Array).append(at))
	p.hit_landed.connect(func(t: Hurtbox, _i: HitInfo, _at: Vector2) -> void: (out["hits"] as Array).append(t))
	p.tree_exiting.connect(func() -> void:
		out["last"] = p.global_position
		out["gone"] = true)
	_world.add_child(p)
	for i: int in frames:
		await get_tree().physics_frame
		if out["gone"]:
			break
		out["last"] = p.global_position
	return out


func test_bolt_stops_at_a_solid_wall() -> void:
	_solid(WALL)
	await get_tree().physics_frame
	var p: SpellProjectile = _bolt(Vector2(100.0, SHOT_Y), 1.0)
	var seen: Dictionary = await _follow(p, 60)
	assert_bool(seen["gone"]).is_true()
	assert_float((seen["last"] as Vector2).x).is_less_equal(WALL_X)
	assert_array(seen["expired"]).has_size(1)
	if (seen["expired"] as Array).size() == 1:
		assert_float(((seen["expired"] as Array)[0] as Vector2).x).is_equal_approx(WALL_X, 1.0)


func test_bolt_never_reaches_an_enemy_behind_a_wall() -> void:
	_solid(WALL)
	_enemy_hurtbox(Vector2(WALL.end.x + 40.0, SHOT_Y))
	await get_tree().physics_frame
	var p: SpellProjectile = _bolt(Vector2(100.0, SHOT_Y), 1.0)
	var seen: Dictionary = await _follow(p, 120)
	assert_array(seen["hits"]).is_empty()
	assert_float((seen["last"] as Vector2).x).is_less_equal(WALL_X)


func test_bolt_cast_against_a_wall_stops_on_it() -> void:
	_solid(WALL)
	_enemy_hurtbox(Vector2(WALL.end.x + 30.0, SHOT_Y))
	await get_tree().physics_frame
	# The caster stands 6 px from the wall, so the bolt's spawn point (18 px
	# ahead of the chest) is already inside it.
	var chest := Vector2(WALL_X - 6.0, SHOT_Y)
	var p: SpellProjectile = _bolt(chest + Vector2(18.0, 0.0), 1.0)
	p.sweep_from = chest
	var seen: Dictionary = await _follow(p, 120)
	assert_array(seen["hits"]).is_empty()
	assert_bool(seen["gone"]).is_true()
	assert_float((seen["last"] as Vector2).x).is_less_equal(WALL_X)
	assert_array(seen["expired"]).has_size(1)


func test_bolt_passes_a_one_way_plank() -> void:
	_solid(Rect2(WALL_X, SHOT_Y - 4.0, 64.0, 8.0), PhysicsLayers.WORLD_ONEWAY, true)
	await get_tree().physics_frame
	var p: SpellProjectile = _bolt(Vector2(100.0, SHOT_Y), 1.0)
	var seen: Dictionary = await _follow(p, 40)
	assert_float((seen["last"] as Vector2).x).is_greater(WALL_X + 64.0)


func test_bolt_still_hits_an_enemy_in_the_open() -> void:
	var hb: Hurtbox = _enemy_hurtbox(Vector2(260.0, SHOT_Y))
	await get_tree().physics_frame
	var p: SpellProjectile = _bolt(Vector2(100.0, SHOT_Y), 1.0)
	var seen: Dictionary = await _follow(p, 60)
	assert_array(seen["hits"]).contains_exactly([hb])
	assert_array(seen["expired"]).is_empty()


func test_bolt_stops_on_tile_terrain() -> void:
	var tiles := RoomTileset.new("act1", "M")
	var layer := TileMapLayer.new()
	layer.tile_set = tiles.tileset
	_world.add_child(layer)
	var cell := Vector2i(int(WALL_X) / RoomTileset.CELL, int(SHOT_Y) / RoomTileset.CELL)
	for dy: int in range(-2, 3):
		layer.set_cell(cell + Vector2i(0, dy), RoomTileset.SOURCE_ID, Vector2i(0, RoomTileset.ROW_FILL))
	await _settle()
	var p: SpellProjectile = _bolt(Vector2(100.0, SHOT_Y), 1.0)
	var seen: Dictionary = await _follow(p, 60)
	assert_bool(seen["gone"]).is_true()
	assert_float((seen["last"] as Vector2).x).is_less_equal(float(cell.x * RoomTileset.CELL))
	assert_array(seen["expired"]).has_size(1)


func _settle() -> void:
	for i: int in 3:
		await get_tree().physics_frame
