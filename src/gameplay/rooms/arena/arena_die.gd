class_name ArenaDie
extends ArenaProp
## Loaded Die (boss-arenas.md, the Champion's Ring tool). Solid cover, two
## tiles tall: it blocks bodies and enemy projectiles (world_solid). Three
## player hits break it. A boss dash (line_dash or charge) that meets it
## ends there: the die shatters and the boss is stunned (R1). Broken dice
## re-form on every phase change once the spot is clear.

enum State { WHOLE, BROKEN, FORMING }

const SIZE := Vector2(32, 32)

var state: State = State.WHOLE
var hits: int = 0
var base: Vector2
var _sprite: AnimatedSprite2D
var _solid: StaticBody2D
var _shape: CollisionShape2D
var _t: float = 0.0
var _want_form: bool = false


func place(x: float) -> void:
	base = Vector2(x, arena.ground_y_at(x))
	_sprite = make_sprite("arena_die")
	if _sprite != null:
		_sprite.position = base
	_solid = StaticBody2D.new()
	_solid.collision_layer = PhysicsLayers.WORLD_SOLID
	_solid.collision_mask = 0
	_shape = CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = SIZE
	_shape.shape = box
	_shape.position = base + Vector2(0, -SIZE.y * 0.5)
	_solid.add_child(_shape)
	add_child(_solid)
	make_target(Rect2(base + Vector2(-SIZE.x * 0.5 - 2, -SIZE.y - 2), SIZE + Vector2(4, 4)), _on_hit)


func _on_hit(info: HitInfo) -> void:
	if state != State.WHOLE or not from_player(info):
		return
	hits += 1
	if hits >= int(n("hits", 3)):
		shatter()
	else:
		play_on(_sprite, &"hit" if hits == 1 else &"hit2")
		arena.event.emit(&"die_hit")


## Breaks the die: collision off, the break strip plays.
func shatter() -> void:
	if state != State.WHOLE:
		return
	state = State.BROKEN
	_shape.set_deferred(&"disabled", true)
	play_on(_sprite, &"break")
	if ctx.on_sfx.is_valid():
		ctx.on_sfx.call(&"hazard_barrel_burst")
	if ctx.on_shake.is_valid():
		ctx.on_shake.call(3.0, 0.15)
	arena.event.emit(&"die_break")


func _physics_process(delta: float) -> void:
	if state == State.WHOLE and arena.has_boss() and _boss_dashing_into():
		shatter()
		arena.strike_boss(arena.boss, int(n("boss_damage", 40)), n("stun_s", 1.2))
		arena.event.emit(&"die_stops_dash")
	elif state == State.BROKEN and _want_form and _spot_clear():
		_want_form = false
		state = State.FORMING
		_t = n("form_s", 0.5)
		play_on(_sprite, &"form")
	elif state == State.FORMING:
		_t -= delta
		if _t <= 0.0:
			state = State.WHOLE
			hits = 0
			_shape.set_deferred(&"disabled", false)
			play_on(_sprite, &"idle")


## Re-forms (when broken) on every phase change.
func on_phase(_p: int) -> void:
	if state == State.BROKEN:
		_want_form = true
	elif state == State.WHOLE and hits > 0:
		hits = 0
		play_on(_sprite, &"idle")


func _boss_dashing_into() -> bool:
	var br: StandardBrain = arena.boss.brain
	if br == null or br.state != EnemyBrain.State.ATTACK or br.current == null:
		return false
	if br.current.kind != &"line_dash" and br.current.kind != &"charge":
		return false
	var half_w: float = float(arena.boss.def.body_size.x) * 0.5 if arena.boss.def != null else 40.0
	var dx: float = absf(arena.boss.global_position.x - base.x)
	var dy: float = absf(arena.boss.global_position.y - base.y)
	return dx <= half_w + SIZE.x * 0.5 + n("contact_px", 6.0) and dy < 24.0


func _spot_clear() -> bool:
	var r := Rect2(base + Vector2(-SIZE.x * 0.5, -SIZE.y), SIZE)
	for who: Node2D in [arena.player, arena.boss]:
		if who != null and is_instance_valid(who) and r.grow(12.0).has_point(who.global_position + Vector2(0, -4)):
			return false
	return true
