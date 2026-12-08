class_name ArenaShelf
extends ArenaProp
## The Shelf Gives Way (boss-arenas.md, the Warden's Cellar phase change).
## Replaces the highest one-way run nearest the arena's centre with a shelf
## prop. When the boss enters phase 2 it creaks for warning_s (the 1.5 s
## shift), then falls: whoever is under it when it lands is struck (the
## boss: boss_damage and a Daze), and it is gone for the rest of the fight.

enum State { STANDING, CREAK, FALLING, FALLEN }

var state: State = State.STANDING
## The replaced tile run (cells).
var run: Array[Vector2i] = []
var top_left: Vector2
var floor_y: float = 0.0
var _sprite: AnimatedSprite2D
var _solid: StaticBody2D
var _shape: CollisionShape2D
var _impact: Area2D
var _t: float = 0.0
var _y0: float = 0.0


func attach(p_arena: BossArena, p_key: String) -> void:
	super.attach(p_arena, p_key)
	run = arena.shelf_run
	if run.is_empty():
		return
	for c: Vector2i in run:
		if arena.oneway != null:
			arena.oneway.erase_cell(c)
	top_left = Vector2(run[0] * RoomLayout.TILE_PX)
	var w: float = float(run.size() * RoomLayout.TILE_PX)
	floor_y = arena.ground_y_at(top_left.x + w * 0.5)
	_sprite = make_sprite("arena_shelf")
	if _sprite != null:
		_sprite.position = top_left
	_solid = StaticBody2D.new()
	_solid.collision_layer = PhysicsLayers.WORLD_ONEWAY
	_solid.collision_mask = 0
	_shape = CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(w, 6)
	_shape.shape = box
	_shape.one_way_collision = true
	_shape.position = top_left + Vector2(w * 0.5, 3)
	_solid.add_child(_shape)
	add_child(_solid)
	_impact = make_area(Rect2(Vector2(top_left.x, floor_y - 48.0), Vector2(w, 48.0)))


## Takes the shelf's run out of [param l] before the room is built (so the
## tiles, lighting edges and the candle on it are the prop's, not the
## room's) and returns it.
static func claim_run(l: RoomLayout) -> Array[Vector2i]:
	var r: Array[Vector2i] = find_run(l)
	for c: Vector2i in r:
		l.cells[c] = RoomLayout.TILE_AIR
	var keep: Array[Dictionary] = []
	for light: Dictionary in l.lights:
		var c: Vector2i = light.get("cell", Vector2i(-1, -1))
		if not r.has(c + Vector2i(0, 1)):
			keep.append(light)
	l.lights = keep
	return r


## The highest one-way run, nearest the arena's centre when runs tie.
static func find_run(l: RoomLayout) -> Array[Vector2i]:
	var best: Array[Vector2i] = []
	var best_score: float = INF
	for y: int in range(1, l.height):
		var x: int = 0
		while x < l.width:
			if l.tile_at(Vector2i(x, y)) == RoomLayout.TILE_ONEWAY:
				var cells: Array[Vector2i] = []
				while x < l.width and l.tile_at(Vector2i(x, y)) == RoomLayout.TILE_ONEWAY:
					cells.append(Vector2i(x, y))
					x += 1
				var mid: float = float(cells[0].x + cells[-1].x) * 0.5
				var score: float = float(y) * 1000.0 + absf(mid - float(l.width) * 0.5)
				if score < best_score:
					best_score = score
					best = cells
			else:
				x += 1
	return best


func on_phase(p: int) -> void:
	if p == 2 and state == State.STANDING and not run.is_empty():
		state = State.CREAK
		_t = n("warning_s", 1.5)
		play_on(_sprite, &"creak")
		if ctx.on_sfx.is_valid():
			ctx.on_sfx.call(&"hazard_barrel_creak")
		if ctx.on_shake.is_valid():
			ctx.on_shake.call(1.5, _t)
		arena.event.emit(&"shelf_creak")


func _physics_process(delta: float) -> void:
	match state:
		State.CREAK:
			_t -= delta
			if _t <= 0.0:
				state = State.FALLING
				_y0 = top_left.y
				_shape.set_deferred(&"disabled", true)
				play_on(_sprite, &"break")
		State.FALLING:
			if _sprite == null:
				_land()
				return
			_sprite.position.y += n("fall_speed", 520.0) * delta
			# The wreck rests with its row 61 on the floor (sprite note).
			var rest_y: float = floor_y - 47.0
			if _sprite.position.y >= rest_y:
				_sprite.position.y = rest_y
				_land()


func _land() -> void:
	state = State.FALLEN
	var struck: bool = land(_impact, int(n("boss_damage", 90)), n("daze_s", 2.5))
	if ctx.on_shake.is_valid():
		ctx.on_shake.call(6.0, 0.3)
	if ctx.on_sfx.is_valid():
		ctx.on_sfx.call(&"hazard_barrel_burst")
	arena.event.emit(&"shelf_boss" if struck else &"shelf_fall")
