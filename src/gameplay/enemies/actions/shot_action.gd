class_name ShotAction
extends EnemyAction
## Projectiles (projectile) and ground waves (shockwave). The archer's aim
## line brightens over the tell (prototype); on release the shots spawn from
## the muzzle (on the facing side, at the drawn bow; [EnemyAim]) aimed at the
## target's body centre (or forward), fanned by [code]spread_deg[/code]; waves
## hug the floor surface under the shooter and are jumped. Every shot stops on
## solid terrain ([EnemyProjectile]).

## How far below the shooter to look for the floor a wave or barrel runs on.
const GROUND_PROBE_PX: float = 2000.0

## Styled aim line length this tick (clipped at the first solid tile), px.
var _aim_len: float = -1.0
## Instance id of the hero this archer's aim is noted against (0: none).
var _aim_target: int = 0


func _on_tell() -> void:
	global_position = body.global_position


func _on_release() -> void:
	_on_release_marks()
	if not _body_ok():
		return
	if attack.kind == &"shockwave":
		spawn_waves(body, attack, attack.params, body.global_position)
		return
	var f: float = float(body.facing)
	var muzzle: Vector2 = attack.pv("muzzle", EnemyAim.DEFAULT_MUZZLE)
	var from: Vector2 = EnemyAim.muzzle_point(body.global_position, muzzle, body.facing)
	var aim: Vector2 = Vector2(f, 0.0)
	var target: Vector2 = EnemyAim.body_centre(body.target_feet(), attack.pf("aim_dy", EnemyAim.DEFAULT_AIM_DY))
	var on_floor: bool = bool(attack.params.get("floor", false))
	if String(attack.params.get("aim", "target")) == "target" and not on_floor:
		aim = (target - from).normalized()
	var floor_y: float = floor_under(body, body.global_position.x) if on_floor else NAN
	var count: int = maxi(1, attack.pi("count", 1))
	var spread: float = deg_to_rad(attack.pf("spread_deg", 0.0))
	for i: int in count:
		var off: float = (float(i) - float(count - 1) * 0.5) * spread
		var p: EnemyProjectile = EnemyProjectile.make(body, attack, from, aim.rotated(off) * attack.pf("speed", 400.0))
		# Swept from the shooter's centre line: a muzzle pressed into a wall
		# still meets the wall instead of starting beyond it.
		p.sweep_from = EnemyAim.sight_from(body.global_position, muzzle)
		if on_floor:
			p.floor_y = floor_y
			p.global_position = Vector2(from.x, floor_y - attack.pf("radius", 16.0))
			p.sweep_from = Vector2(body.global_position.x, p.global_position.y)
		body.spawn_world(p)


## The floor surface under [param owner_body] at [param x]: the first solid
## terrain below its chest (one-way planks are skipped), else the arena floor.
## Rooms put bedrock rows under the floor, so the arena's bottom edge is not
## the surface the player stands on.
static func floor_under(owner_body: EnemyBody, x: float) -> float:
	var fallback: float = owner_body.ctx.arena.end.y
	if not owner_body.is_inside_tree():
		return fallback
	var from := Vector2(x, owner_body.global_position.y - owner_body.def.body_size.y * 0.5)
	return EnemyAim.ground_y(owner_body.get_world_2d().direct_space_state, from, GROUND_PROBE_PX, fallback)


## Spawns ground waves for [param a] with wave parameters [param w] at [param at].
static func spawn_waves(owner_body: EnemyBody, a: EnemyAttack, w: Dictionary, at: Vector2) -> void:
	var ctx_: EnemyContext = owner_body.ctx
	var dirs: String = String(w.get("dirs", "both"))
	var speed: float = float(w.get("speed", 300.0))
	var height: float = float(w.get("height", 24.0))
	var range_px: float = float(w.get("range_px", 640.0))
	var list: Array[float] = []
	var start_x: float = at.x
	match dirs:
		"forward":
			list = [float(owner_body.facing)]
		"from_wall":
			var from_left: bool = owner_body.target_feet().x > ctx_.arena.get_center().x
			list = [1.0 if from_left else -1.0]
			start_x = ctx_.arena.position.x + 8.0 if from_left else ctx_.arena.end.x - 8.0
		_:
			list = [-1.0, 1.0]
	var floor_y: float = floor_under(owner_body, owner_body.global_position.x)
	for d: float in list:
		var p: EnemyProjectile = EnemyProjectile.make(owner_body, a, Vector2(start_x, floor_y - height * 0.5), Vector2(d * speed, 0.0))
		p.wave_height = height
		p.style = StringName(String(w.get("style", a.params.get("style", "wave"))))
		p.life = range_px / speed
		p.floor_y = floor_y
		p.damage = int(w.get("damage", a.damage))
		owner_body.spawn_world(p)


## Styled tells (scorecard readability): the aim line stops at the first
## solid tile, probed in the physics step (never from _draw).
func _tick(_d: float) -> void:
	if released or attack.kind != &"projectile" or not _body_ok() or not body.telegraph.styled() or not body.is_inside_tree():
		return
	var line_len: float = attack.pf("aim_line", 0.0)
	var muzzle: Vector2 = attack.pv("muzzle", EnemyAim.DEFAULT_MUZZLE)
	var from: Vector2 = EnemyAim.muzzle_point(body.global_position, muzzle, body.facing)
	var aim_at: Vector2 = EnemyAim.body_centre(body.target_feet(), attack.pf("aim_dy", EnemyAim.DEFAULT_AIM_DY))
	var to: Vector2 = from + (aim_at - from).normalized() * line_len
	var q := PhysicsRayQueryParameters2D.create(from, to, PhysicsLayers.WORLD_SOLID)
	var hit: Dictionary = body.get_world_2d().direct_space_state.intersect_ray(q)
	_aim_len = from.distance_to(hit["position"]) if not hit.is_empty() else line_len
	# Art round 2: archers aiming at one hero share one set of brackets.
	if body.target != null and is_instance_valid(body.target):
		_aim_target = body.target.get_instance_id()
		TellMarks.note_aim(_aim_target, get_instance_id(), tell_k(), Engine.get_physics_frames())


func _on_release_marks() -> void:
	if _aim_target != 0:
		TellMarks.drop_aim(_aim_target, get_instance_id())


func _exit_tree() -> void:
	_on_release_marks()


func _draw() -> void:
	if released or attack.kind != &"projectile" or not _body_ok():
		return
	if material == null:
		material = TellMarks.unshaded_material()  # [lane:combat] art round 8: aim lines sample exact F3 and F4, no light
	var line_len: float = attack.pf("aim_line", 0.0)
	if line_len <= 0.0:
		return
	global_position = body.global_position
	var muzzle: Vector2 = attack.pv("muzzle", EnemyAim.DEFAULT_MUZZLE)
	var start: Vector2 = EnemyAim.muzzle_point(Vector2.ZERO, muzzle, body.facing)
	var aim_at: Vector2 = EnemyAim.body_centre(body.target_feet(), attack.pf("aim_dy", EnemyAim.DEFAULT_AIM_DY))
	var dir: Vector2 = (aim_at - (global_position + start)).normalized()
	var k: float = tell_k()
	if body.telegraph.styled():
		# Art round 2: the line ends at the brackets round the hero's box.
		var st: TellStyle = body.telegraph.style
		var feet: Vector2 = body.target_feet() - global_position
		var hero := Rect2(feet + Vector2(-st.hero_box_px.x * 0.5, -st.hero_box_px.y), st.hero_box_px)
		var group: Dictionary = TellMarks.aim_group(_aim_target, get_instance_id(), Engine.get_physics_frames()) if _aim_target != 0 else {}
		var gap: float = TellMarks.bracket_gap(float(group.get("k", k)), st.bracket_px) + 1.0
		var reach: float = _aim_len if _aim_len >= 0.0 else line_len
		var length: float = TellMarks.aim_length(start, dir, reach, hero.grow(gap))
		TellMarks.draw_aim(self, start, dir, length, hero, k, body.telegraph.tell_colour(), st, t, body.telegraph.imminent(), group)
		return
	draw_line(start, start + dir * line_len, Color(P.TELL, 0.15 + 0.6 * k), 1.0 if k < 0.6 else 2.0)
	draw_circle(start, 2.0 + 2.0 * k, Color(P.TELL, 0.6 + 0.4 * k))
