class_name ArenaTide
extends ArenaProp
## The Rising Tide (boss-arenas.md, the Choir Basin phase change). The basin
## floor floods a step per boss phase (levels_px) over rise_s; while the
## feet are under the water line the player wades at speed_mult (the room's
## water_zone group, read by [CombatRoom]). Ledges and platforms stay dry.

var level: float = 0.0
var target: float = 0.0
var floor_y: float = 0.0
var _water: Polygon2D
var _crest: Line2D
var _zone: Area2D
var _shape: CollisionShape2D
var _rate: float = 0.0


func attach(p_arena: BossArena, p_key: String) -> void:
	super.attach(p_arena, p_key)
	var r: Rect2 = arena.inner()
	floor_y = arena.ground_y_at(r.position.x + r.size.x * 0.5 - 160.0)
	z_index = 4
	_water = Polygon2D.new()
	_water.color = Color(RoomPalette.DAMP, 0.42)
	add_child(_water)
	_crest = Line2D.new()
	_crest.width = 1.0
	_crest.default_color = Color(RoomPalette.ICE, 0.8)
	add_child(_crest)
	_zone = Area2D.new()
	_zone.add_to_group(&"water_zone")
	_zone.collision_layer = 0
	_zone.collision_mask = 0
	_zone.monitoring = false
	_zone.monitorable = false
	_shape = CollisionShape2D.new()
	_shape.shape = RectangleShape2D.new()
	_zone.add_child(_shape)
	add_child(_zone)
	set_phase_now(1)


## Jumps straight to [param p]'s level (setup, tests).
func set_phase_now(p: int) -> void:
	target = arena.rules.tide_level_px(p)
	level = target
	_zone.set_meta(&"speed_mult", arena.rules.tide_speed_mult(p))
	_redraw()


func on_phase(p: int) -> void:
	target = arena.rules.tide_level_px(p)
	_rate = absf(target - level) / maxf(0.05, n("rise_s", 1.5))
	_zone.set_meta(&"speed_mult", arena.rules.tide_speed_mult(p))
	if target > level:
		if ctx.on_sfx.is_valid():
			ctx.on_sfx.call(&"tell_drowned_choirmaster")
		if ctx.on_shake.is_valid():
			ctx.on_shake.call(2.0, n("rise_s", 1.5))
		arena.event.emit(&"tide_rise")


func _physics_process(delta: float) -> void:
	if not is_equal_approx(level, target):
		level = move_toward(level, target, _rate * delta)
		_redraw()


func _redraw() -> void:
	var r: Rect2 = arena.inner()
	var top: float = floor_y - level
	var t: float = Time.get_ticks_msec() * 0.002
	if level <= 0.5:
		_water.polygon = PackedVector2Array()
		_crest.points = PackedVector2Array()
		(_shape.shape as RectangleShape2D).size = Vector2.ZERO
		_shape.disabled = true
		return
	_water.polygon = PackedVector2Array([Vector2(r.position.x, top), Vector2(r.end.x, top), Vector2(r.end.x, floor_y), Vector2(r.position.x, floor_y)])
	var pts := PackedVector2Array()
	var x: float = r.position.x
	while x <= r.end.x:
		pts.append(Vector2(x, top + (1.0 if int(x / 8.0 + t) % 2 == 0 else 0.0)))
		x += 8.0
	_crest.points = pts
	_shape.disabled = false
	(_shape.shape as RectangleShape2D).size = Vector2(r.size.x, level + 4.0)
	_shape.position = Vector2(r.get_center().x, floor_y - level * 0.5 + 2.0)
