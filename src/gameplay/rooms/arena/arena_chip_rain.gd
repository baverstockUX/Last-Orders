class_name ArenaChipRain
extends ArenaProp
## Chip Rain (boss-arenas.md, the Champion's Ring phase change for P3). From
## phase 3, every every_s a stack of chips falls on a marked spot: the spot
## is chosen when the tell starts (a red hazard ring on the floor, tell_s),
## alternating between the player and the boss. Player: Finesse save for
## half; boss: boss_damage and a Daze (R1).

var active: bool = false
var drops: int = 0
var target: Vector2 = Vector2.ZERO
var _t: float = 0.0
var _tell_left: float = -1.0
var _marker: Line2D
var _ticks: Line2D
var _chips: AnimatedSprite2D
var _impact: Area2D
var _impact_shape: CollisionShape2D


func attach(p_arena: BossArena, p_key: String) -> void:
	super.attach(p_arena, p_key)
	z_index = 2
	_marker = Line2D.new()
	_marker.width = 2.0
	_marker.default_color = RoomPalette.EMBER_RED
	_marker.visible = false
	add_child(_marker)
	_ticks = Line2D.new()
	_ticks.width = 2.0
	_ticks.default_color = RoomPalette.GOLD
	_ticks.visible = false
	add_child(_ticks)
	_chips = make_sprite("arena_chips", &"fall")
	if _chips != null:
		_chips.visible = false
	var r: float = n("radius_px", 28.0)
	_impact = make_area(Rect2(Vector2(-r, -48.0), Vector2(r * 2.0, 48.0)))
	_impact_shape = _impact.get_child(0) as CollisionShape2D


func on_phase(p: int) -> void:
	if p >= 3 and not active:
		active = true
		_t = n("first_delay_s", 2.0)
		arena.event.emit(&"chip_rain_start")


func _physics_process(delta: float) -> void:
	if not active:
		return
	if _tell_left >= 0.0:
		_tell_left -= delta
		var k: float = 1.0 - clampf(_tell_left / maxf(0.05, n("tell_s", 0.9)), 0.0, 1.0)
		if _chips != null:
			var top: float = arena.inner().position.y
			_chips.position = Vector2(target.x, lerpf(top, target.y, k * k))
		if _tell_left <= 0.0:
			_tell_left = -1.0
			_land()
		return
	if not arena.has_boss():
		active = false
		return
	_t -= delta
	if _t <= 0.0:
		_t = n("every_s", 7.0)
		_start_tell()


func _start_tell() -> void:
	var px: float = arena.player.global_position.x if arena.player != null and is_instance_valid(arena.player) else arena.x_at(0.5)
	var bx: float = arena.boss.global_position.x if arena.has_boss() else px
	var x: float = ArenaRules.chip_target_x(drops, px, bx, arena.has_boss())
	x = clampf(x, arena.inner().position.x + 24.0, arena.inner().end.x - 24.0)
	target = Vector2(x, arena.ground_y_at(x))
	drops += 1
	_tell_left = n("tell_s", 0.9)
	_draw_marker()
	if _chips != null:
		_chips.visible = true
		_chips.play(&"fall")
	if ctx.on_sfx.is_valid():
		ctx.on_sfx.call(&"hazard_spike_rattle")
	arena.event.emit(&"chip_tell")


func _land() -> void:
	_marker.visible = false
	_ticks.visible = false
	_impact.position = target
	# Physics overlap needs a frame after moving; test the shape directly.
	var r: float = n("radius_px", 28.0)
	var zone := Rect2(target + Vector2(-r, -48.0), Vector2(r * 2.0, 48.0))
	var struck: bool = false
	if arena.has_boss() and zone.has_point(arena.boss.global_position + Vector2(0, -2)):
		struck = arena.strike_boss(arena.boss, int(n("boss_damage", 50)), n("daze_s", 1.5))
	if arena.player != null and is_instance_valid(arena.player) and zone.has_point(arena.player.global_position + Vector2(0, -2)):
		for hb: Node in arena.player.find_children("*", "Hurtbox", true, false):
			strike(hb as Hurtbox)
			break
	if _chips != null:
		_chips.position = target
		_chips.play(&"burst")
	if ctx.on_shake.is_valid():
		ctx.on_shake.call(3.0, 0.15)
	if ctx.on_sfx.is_valid():
		ctx.on_sfx.call(&"hazard_barrel_burst")
	arena.event.emit(&"chip_boss" if struck else &"chip_land")


func _draw_marker() -> void:
	var r: float = n("radius_px", 28.0)
	var pts := PackedVector2Array()
	for i: int in 25:
		var a: float = TAU * float(i) / 24.0
		pts.append(target + Vector2(cos(a) * r, sin(a) * r * 0.22 - 1.0))
	_marker.points = pts
	_marker.visible = true
	var tk := PackedVector2Array()
	for s: float in [-1.0, 1.0]:
		tk.append(target + Vector2(s * (r + 2.0), -1.0))
		tk.append(target + Vector2(s * (r + 7.0), -1.0))
	_ticks.points = tk
	_ticks.visible = true
