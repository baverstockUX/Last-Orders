extends GdUnitTestSuite
## Shooters in a physics world (play-test fixes): an archer's sprite, tell and
## arrow all face the target from the first frame; enemy projectiles stop on
## solid terrain (bodies and tiles) with a puff and pass one-way planks; floor
## waves run on the floor surface and stop at walls; an archer holds fire
## while terrain blocks the line from its bow to the target's body centre.

const FLOOR_Y: float = 320.0
const ARENA := Rect2(0.0, 0.0, 640.0, 352.0)

var _world: Node2D
var _ctx: EnemyContext


func before_test() -> void:
	_world = auto_free(Node2D.new())
	add_child(_world)
	_ctx = EnemyContext.new()
	_ctx.arena = ARENA
	_ctx.has_arena = true
	_ctx.spawn_parent = _world
	_solid(Rect2(0.0, FLOOR_Y, 640.0, 32.0))


func after_test() -> void:
	if is_instance_valid(_world):
		_world.queue_free()


# --- Builders -------------------------------------------------------------------------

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


func _target(at: Vector2) -> Node2D:
	var t := Node2D.new()
	t.position = at
	var hb := Hurtbox.new()
	hb.team = &"player"
	hb.collision_layer = PhysicsLayers.PLAYER_HURTBOX
	hb.collision_mask = 0
	hb.monitoring = false
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(24, 48)
	cs.shape = r
	cs.position = Vector2(0, -24)
	hb.add_child(cs)
	t.add_child(hb)
	_world.add_child(t)
	return t


func _archer(at: Vector2, target: Node2D) -> EnemyBody:
	var d: EnemyDef = EnemyFixtures.def_of(EnemyFixtures.archer_with_sight())
	var tune: EnemyTuning = EnemyFixtures.tune()
	var brain: StandardBrain = BrainRegistry.create(d, tune, EnemyFixtures.rng(), _ctx.tokens, 1)
	var body := EnemyBody.new()
	body.setup(d, brain, tune, _ctx, null, null)
	body.configure(_ctx)
	body.position = at
	body.set_target(target)
	_world.add_child(body)
	return body


func _arrow(at: Vector2, vel: Vector2) -> EnemyProjectile:
	var p := EnemyProjectile.new()
	p.ctx = _ctx
	p.global_position = at
	p.velocity = vel
	p.radius = 4.0
	p.damage = 10
	return p


func _frames(n: int) -> void:
	for i: int in n:
		await get_tree().physics_frame


## Follows [param p] until it leaves the tree or [param frames] pass; returns
## [where it was last seen, true when it was removed].
func _follow(p: EnemyProjectile, frames: int) -> Array:
	var last: Array = [p.global_position, false]
	p.tree_exiting.connect(func() -> void:
		last[0] = p.global_position
		last[1] = true)
	for i: int in frames:
		await get_tree().physics_frame
		if last[1]:
			break
		last[0] = p.global_position
	return last


func _puffs() -> int:
	var n: int = 0
	for c: Node in _world.get_children():
		if c is EnemyFx:
			n += 1
	return n


# --- Facing -------------------------------------------------------------------------------

func test_archer_sprite_faces_a_target_on_its_left_from_the_first_frame() -> void:
	var target: Node2D = _target(Vector2(160, FLOOR_Y))
	var body: EnemyBody = _archer(Vector2(480, FLOOR_Y), target)
	await _frames(2)
	assert_int(body.facing).is_equal(-1)
	assert_float(body.visual.scale.x).is_equal(-1.0)
	assert_float(body.attack_pivot.scale.x).is_equal(-1.0)
	assert_int(body.telegraph.facing).is_equal(-1)


func test_archer_sprite_faces_a_target_on_its_right() -> void:
	var target: Node2D = _target(Vector2(480, FLOOR_Y))
	var body: EnemyBody = _archer(Vector2(160, FLOOR_Y), target)
	await _frames(2)
	assert_int(body.facing).is_equal(1)
	assert_float(body.visual.scale.x).is_equal(1.0)


func test_archer_draws_and_looses_towards_the_target_from_the_bow_side() -> void:
	var target: Node2D = _target(Vector2(160, FLOOR_Y))
	var body: EnemyBody = _archer(Vector2(480, FLOOR_Y), target)
	var at_tell: Array = []
	body.telegraphed.connect(func(_b: EnemyBody, _a: EnemyAttack, _t: float) -> void:
		at_tell.append(body.visual.scale.x))
	var shot: Array = []
	for i: int in 150:
		await get_tree().physics_frame
		if not _ctx.projectiles.is_empty():
			var p: EnemyProjectile = _ctx.projectiles[0]
			shot = [p.global_position, p.velocity, body.visual.scale.x]
			break
	assert_array(at_tell).contains_exactly([-1.0])
	assert_bool(shot.is_empty()).is_false()
	assert_float((shot[0] as Vector2).x).is_less(body.global_position.x)
	assert_float((shot[1] as Vector2).x).is_less(0.0)
	assert_float(shot[2]).is_equal(-1.0)


# --- Projectiles against terrain -------------------------------------------------------------

func test_arrow_stops_at_a_solid_wall_with_a_puff() -> void:
	_solid(Rect2(300.0, 200.0, 16.0, 120.0))
	var p: EnemyProjectile = _arrow(Vector2(420, 296), Vector2(-480, 0))
	_world.add_child(p)
	var seen: Array = await _follow(p, 40)
	assert_bool(seen[1]).is_true()
	assert_float((seen[0] as Vector2).x).is_between(314.0, 324.0)
	assert_int(_puffs()).is_greater_equal(1)


func test_arrow_stops_at_a_tile_wall() -> void:
	var tiles := RoomTileset.new("act1", "M")
	var layer := TileMapLayer.new()
	layer.tile_set = tiles.tileset
	_world.add_child(layer)
	for y: int in range(12, 20):
		layer.set_cell(Vector2i(20, y), RoomTileset.SOURCE_ID, Vector2i(0, RoomTileset.ROW_FILL))
	var p: EnemyProjectile = _arrow(Vector2(160, 296), Vector2(480, 0))
	_world.add_child(p)
	var seen: Array = await _follow(p, 40)
	assert_bool(seen[1]).is_true()
	assert_float((seen[0] as Vector2).x).is_between(312.0, 322.0)


func test_arrow_passes_through_a_one_way_plank() -> void:
	_solid(Rect2(240.0, 248.0, 112.0, 8.0), PhysicsLayers.WORLD_ONEWAY, true)
	var p: EnemyProjectile = _arrow(Vector2(200, 300), Vector2(240, -240))
	_world.add_child(p)
	var seen: Array = await _follow(p, 20)
	assert_bool(seen[1]).is_false()
	assert_float((seen[0] as Vector2).y).is_less(240.0)


func test_arrow_loosed_against_a_wall_stops_instead_of_slipping_through() -> void:
	_solid(Rect2(400.0, 240.0, 16.0, 80.0))
	var p: EnemyProjectile = _arrow(Vector2(392, 297), Vector2(-480, 0))
	p.sweep_from = Vector2(424, 297)
	_world.add_child(p)
	var seen: Array = await _follow(p, 10)
	assert_bool(seen[1]).is_true()
	assert_float((seen[0] as Vector2).x).is_greater(400.0)


func test_floor_wave_runs_on_the_floor_surface_and_stops_at_a_wall() -> void:
	_solid(Rect2(200.0, 272.0, 32.0, 48.0))
	var target: Node2D = _target(Vector2(100, FLOOR_Y))
	var body: EnemyBody = _archer(Vector2(480, FLOOR_Y), target)
	await _frames(2)
	var a: EnemyAttack = EnemyAttack.from_entry({"id": "wave", "kind": "shockwave", "damage": 8,
		"params": {"speed": 600, "height": 24, "dirs": "forward"}}, 1.0)
	ShotAction.spawn_waves(body, a, a.params, body.global_position)
	await _frames(2)
	assert_int(_ctx.projectiles.size()).is_equal(1)
	var wave: EnemyProjectile = _ctx.projectiles[0]
	assert_float(wave.global_position.y).is_equal_approx(FLOOR_Y - 12.0, 0.5)
	var seen: Array = await _follow(wave, 40)
	assert_bool(seen[1]).is_true()
	assert_float((seen[0] as Vector2).x).is_greater(220.0)


func test_thrown_kegs_land_on_the_floor_surface_not_the_arena_bottom() -> void:
	var target: Node2D = _target(Vector2(200, FLOOR_Y))
	var body: EnemyBody = _archer(Vector2(480, FLOOR_Y), target)
	await _frames(2)
	var a: EnemyAttack = EnemyAttack.from_entry({"id": "keg_toss", "kind": "lob", "damage": 20,
		"params": {"count": 2, "spread_px": 120, "flight_s": 1.0, "radius": 40}}, 1.0)
	var lob := LobAction.new()
	lob.setup(body, a)
	_world.add_child(lob)
	lob.begin_tell(0.7)
	lob.release()
	assert_int(lob.points.size()).is_equal(2)
	for p: Vector2 in lob.points:
		assert_float(p.y).is_equal_approx(FLOOR_Y, 0.5)
	lob.cancel()


# --- Sight line -------------------------------------------------------------------------------

func test_archer_holds_fire_behind_a_wall_and_shoots_once_it_is_gone() -> void:
	var wall: StaticBody2D = _solid(Rect2(300.0, 240.0, 48.0, 80.0))
	var target: Node2D = _target(Vector2(160, FLOOR_Y))
	var body: EnemyBody = _archer(Vector2(520, FLOOR_Y), target)
	var tells: Array[float] = []
	body.telegraphed.connect(func(_b: EnemyBody, _a: EnemyAttack, t: float) -> void: tells.append(t))
	await _frames(150)
	assert_bool(body.senses.line_of_sight).is_false()
	assert_array(tells).is_empty()
	wall.queue_free()
	await _frames(40)
	assert_bool(body.senses.line_of_sight).is_true()
	assert_int(tells.size()).is_equal(1)
	assert_float(tells[0]).is_equal_approx(0.75, 0.0001)


func test_one_way_plank_does_not_block_the_sight_line() -> void:
	_solid(Rect2(240.0, 290.0, 160.0, 8.0), PhysicsLayers.WORLD_ONEWAY, true)
	var target: Node2D = _target(Vector2(160, FLOOR_Y))
	var body: EnemyBody = _archer(Vector2(520, FLOOR_Y), target)
	await _frames(3)
	assert_bool(body.senses.line_of_sight).is_true()


# --- Shipped data ------------------------------------------------------------------------------

func test_shipped_aimed_shots_need_a_sight_line_and_leave_from_the_bow() -> void:
	var registry := EffectRegistry.new()
	CombatEffects.register(registry)
	var db := GameDb.new(SchemaTable.new(), registry)
	db.load_from_dir("res://data")
	for id: String in ["cellar_archer", "choir_wisp"]:
		var atk: Dictionary = (db.enemy(id).get("attacks", []) as Array)[0]
		assert_bool(bool((atk.get("params", {}) as Dictionary).get("los", false))).override_failure_message("%s needs los" % id).is_true()
	var arrow: Dictionary = (db.enemy("cellar_archer").get("attacks", []) as Array)[0]
	var muzzle: Array = arrow["params"]["muzzle"]
	# The bow is drawn 20 to 22 px in front of the feet, the nocked arrow at 23 px up.
	assert_float(float(muzzle[0])).is_between(20.0, 24.0)
	assert_float(float(muzzle[1])).is_between(-26.0, -20.0)
