class_name ArenaBell
extends ArenaProp
## Drowned Bell (boss-arenas.md, the Choir Basin tool). A player hit tolls
## it: a ring grows to [code]radius_px[/code] over [code]ring_s[/code].
## Choir Wisps inside are dispelled; the boss inside takes boss_damage and a
## Daze (R1), which also cancels a special it is telling; under the
## Lantern-Keeper the lantern swings low. Re-arms after rearm_s or on a
## phase change; the glow refills meanwhile (the recharge strip).

enum State { READY, SPENT }

var state: State = State.READY
var hang: Vector2
var _t: float = 0.0
var _sprite: AnimatedSprite2D
var _ring: Line2D
var _ring_t: float = -1.0
var _struck_boss: bool = false


func place(x: float) -> void:
	var top: float = arena.inner().position.y
	hang = Vector2(x, top + n("hang_px", 134.0))
	var chain := Line2D.new()
	chain.width = 2.0
	chain.default_color = RoomPalette.ASH
	chain.points = PackedVector2Array([Vector2(x, top), hang])
	add_child(chain)
	_sprite = make_sprite("arena_bell")
	if _sprite != null:
		_sprite.position = hang
	make_target(Rect2(hang + Vector2(-18, 8), Vector2(36, 50)), _on_hit)
	_ring = Line2D.new()
	_ring.width = 2.0
	_ring.default_color = Color(RoomPalette.ICE, 0.9)
	_ring.visible = false
	add_child(_ring)


func _on_hit(info: HitInfo) -> void:
	if state == State.READY and from_player(info):
		toll()


## Tolls the bell (no effect unless READY).
func toll() -> void:
	if state != State.READY:
		return
	state = State.SPENT
	_t = 0.0
	_ring_t = 0.0
	_struck_boss = false
	play_on(_sprite, &"toll")
	if ctx.on_sfx.is_valid():
		ctx.on_sfx.call(&"tell_bell_ringer")
	if ctx.on_shake.is_valid():
		ctx.on_shake.call(2.0, 0.15)
	var centre: Vector2 = centre_px()
	var r: float = n("radius_px", 220.0)
	for w: EnemyBody in arena.enemies_with_id("choir_wisp"):
		if ArenaRules.in_toll(w.global_position, centre, r):
			w.collapse()
	if arena.has_boss() and ArenaRules.in_toll(arena.boss.global_position + Vector2(0, -48), centre, r + 48.0):
		_struck_boss = arena.strike_boss(arena.boss, int(n("boss_damage", 30)), n("daze_s", 1.5))
		var lk := arena.boss.brain as LanternKeeperBrain
		if lk != null:
			lk.lantern_low_left = maxf(lk.lantern_low_left, n("lantern_low_s", 2.0))
	arena.event.emit(&"bell_boss" if _struck_boss else &"bell_toll")


## The middle of the bell (px).
func centre_px() -> Vector2:
	return hang + Vector2(0, 32)


func _physics_process(delta: float) -> void:
	if _ring_t >= 0.0:
		_ring_t += delta
		var k: float = clampf(_ring_t / maxf(0.01, n("ring_s", 0.35)), 0.0, 1.0)
		_draw_ring(n("radius_px", 220.0) * k, 1.0 - k)
		if k >= 1.0:
			_ring_t = -1.0
			_ring.visible = false
	if state == State.SPENT:
		_t += delta
		var rearm_s: float = n("rearm_s", 16.0)
		if _sprite != null and not _sprite.is_playing() and _sprite.sprite_frames.has_animation(&"recharge"):
			if _sprite.animation != &"recharge":
				_sprite.play(&"recharge")
				_sprite.pause()
			_sprite.frame = clampi(int(4.0 * ArenaRules.rearm_progress(_t, rearm_s)), 0, 3)
		if _t >= rearm_s:
			rearm()


## Ready again (R2).
func rearm() -> void:
	state = State.READY
	play_on(_sprite, &"idle")


func on_phase(_p: int) -> void:
	rearm()


func _draw_ring(radius: float, alpha: float) -> void:
	_ring.visible = true
	var pts := PackedVector2Array()
	var c: Vector2 = centre_px()
	for i: int in 33:
		var a: float = TAU * float(i) / 32.0
		pts.append(c + Vector2(cos(a), sin(a)) * radius)
	_ring.points = pts
	_ring.modulate.a = alpha
