class_name LobAction
extends EnemyAction
## Thrown area attacks. lob (Warden's Keg Toss, Tallow Moth's Wax Drip, the
## Ratcatcher Warden's Net; [code]style[/code] keg, wax or net, an optional
## [code]patch[/code] left where each lands): on release the kegs arc for
## [code]flight_s[/code] towards points around the target and their landing
## circles show for the whole flight. die (Dice Imp, Croupier's Dice hand):
## the die is thrown at tell start, lands showing its face (drawn from the ai
## stream by the brain) with its burst radius for the whole tell, then bursts
## for base + per_face x face damage in base + per_face x face px.

var points: Array[Vector2] = []
var radius: float = 40.0
var face: int = 1
var _from: Vector2 = Vector2.ZERO
var _impacted: bool = false
var _hit: bool = false
## The styled drop marker's ground point this tick (INF before the first probe).
var _preview_ground: Vector2 = Vector2.INF


func _on_tell() -> void:
	global_position = Vector2.ZERO
	_from = body.global_position + Vector2(0, -body.def.body_size.y * 0.8)
	var sb: StandardBrain = body.brain
	if attack.kind == &"die":
		face = sb.die_face
		radius = EnemyScaling.die_radius(attack.pf("radius", 48.0), attack.pf("face_radius", 16.0), face)
		var n: int = maxi(1, attack.pi("count", 1))
		for i: int in n:
			var off: float = (float(i) - float(n - 1) * 0.5) * radius * 1.6
			points.append(_floor_point(sb.aim_point.x + off))
	else:
		radius = attack.pf("radius", 40.0)


func _on_release() -> void:
	if attack.kind == &"die":
		_impact()
		return
	var sb: StandardBrain = body.brain
	_from = body.global_position + Vector2(float(body.facing) * 20.0, -body.def.body_size.y * 0.9)
	var by_phase: Array = attack.params.get("count_by_phase", [])
	var n: int = attack.pi("count", 2)
	if sb.phase - 1 < by_phase.size():
		n = int(by_phase[sb.phase - 1])
	var spread: float = attack.pf("spread_px", 120.0)
	var tx: float = body.target_feet().x
	for i: int in n:
		points.append(_floor_point(tx + (float(i) - float(n - 1) * 0.5) * spread))
	body.ctx.play_cue(StringName(String(attack.params.get("release_cue", "keg_toss"))))


## A landing point at [param x] on the floor surface under it (rooms keep
## bedrock rows below the floor, so the arena's bottom edge is too low).
func _floor_point(x: float) -> Vector2:
	var cx: float = clampf(x, ctx.arena.position.x + radius * 0.5, ctx.arena.end.x - radius * 0.5)
	return Vector2(cx, ShotAction.floor_under(body, cx))


func _lingers() -> bool:
	return not _impacted


func _tick(_d: float) -> void:
	if not released and attack.kind == &"lob" and _body_ok() and not body.is_boss and body.telegraph.styled():
		_preview_ground = _floor_point(body.target_feet().x)
	if released and attack.kind == &"lob" and not _impacted and live_t >= attack.pf("flight_s", 1.0):
		_impact()
		done()


func _impact() -> void:
	_impacted = true
	if _under != null:
		_under.queue_redraw()  # [lane:combat] art round 5: the landing ring goes with the drop
	if not _body_ok():
		return
	var feet: Vector2 = body.target_feet()
	var dmg: int = attack.damage
	if attack.kind == &"die":
		dmg = EnemyScaling.die_damage(attack.damage, roundi(attack.pf("face_damage", 0.0) * body.def.dmg_scale), face)
	for p: Vector2 in points:
		body.spawn_world(EnemyFx.puff(p + Vector2(0, -8), P.FLAME))
		if not _hit and feet.distance_to(p) <= radius:
			_hit = body.strike(attack, dmg, Vector2(signf(feet.x - p.x) * 260.0, -260.0), [&"area"]) >= 0
	# An attack's own patch (Tallow Moth wax, the Ratcatcher's net) or the Tale's keg patch.
	var patch: Variant = attack.params.get("patch", body.def.param("keg_patch", null))
	if attack.kind == &"lob" and patch is Dictionary:
		for p: Vector2 in points:
			body.spawn_world(HazardPatch.make(body, patch, p))
	body.shake(2.0 + float(points.size()), 0.2)


func _draw() -> void:
	if _impacted:
		return
	if attack.kind == &"die":
		var k: float = clampf(t / maxf(0.05, attack.pf("flight_s", 0.45)), 0.0, 1.0)
		for p: Vector2 in points:
			draw_ground_ring(p, radius)
			var pos: Vector2 = _from.lerp(p + Vector2(0, -8), k) + Vector2(0, -sin(k * PI) * 60.0)
			_draw_die(pos, k < 1.0)
			if k >= 1.0:
				UiThemeBuilder.draw_world_text(self, p + Vector2(-30, -31), str(face), UiThemeBuilder.live_role_size(&"heading"), P.SPARK, 60.0, HORIZONTAL_ALIGNMENT_CENTER)
		return
	if not released:
		_draw_drop_preview()
		return
	if _flat_ring():
		_ring_layer().queue_redraw()  # [lane:combat] art round 5: the landing ring while it falls
	elif _under != null:
		_under.queue_redraw()  # [lane:combat] clears the preview ring once thrown
	var fk: float = clampf(live_t / maxf(0.05, attack.pf("flight_s", 1.0)), 0.0, 1.0)
	var flat: bool = _flat_ring()
	for p: Vector2 in points:
		# Art round 5 ([lane:combat]): a styled foe's landing mark stays the
		# one flat Ember red ring with ticks it showed in the tell (drawn on
		# the under layer), never a filled dome, which read as a ward.
		if not flat:
			draw_ground_ring(p, radius, P.TELL, 0.15 + 0.08 * fk, fk)
		var pos: Vector2 = _from.lerp(p + Vector2(0, -12), fk) + Vector2(0, -sin(fk * PI) * 140.0)
		match String(attack.params.get("style", "keg")):
			"wax":
				if flat:
					TellMarks.draw_hostile_drop(self, pos.round(), fk)  # [lane:combat] art round 5
				else:
					draw_circle(pos, 6.0, P.INK)
					draw_circle(pos, 5.0, P.STRAW)
					draw_circle(pos + Vector2(-1, -2), 2.0, P.FLAME)
			"net":
				draw_set_transform(pos, fk * TAU, Vector2.ONE)
				for k: int in 4:
					var o: float = -9.0 + float(k) * 6.0
					draw_line(Vector2(o, -10), Vector2(o, 10), P.TAN, 1.0)
					draw_line(Vector2(-10, o), Vector2(10, o), P.TAN, 1.0)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			_:
				draw_set_transform(pos, fk * TAU * 1.5, Vector2.ONE)
				draw_rect(Rect2(-11, -13, 22, 26), P.INK)
				draw_rect(Rect2(-10, -12, 20, 24), P.OAK)
				draw_rect(Rect2(-10, -6, 20, 2), P.ASH)
				draw_rect(Rect2(-10, 5, 20, 2), P.ASH)
				draw_rect(Rect2(-10, -12, 20, 1), P.TAN)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Styled non-boss lobs (scorecard readability, art round 2): during the
## tell, a dotted arc along the real throw (from where the release throws,
## on the flight's arc) down to where the lob will land (under the target
## now; the release fixes it there), and a ground ring whose ticks close in.
func _draw_drop_preview() -> void:
	if attack.kind != &"lob" or not _body_ok() or body.is_boss or not body.telegraph.styled():
		return
	var from: Vector2 = body.global_position + Vector2(float(body.facing) * 20.0, -body.def.body_size.y * 0.9)
	var ground: Vector2 = _preview_ground
	if ground == Vector2.INF:
		return
	# Art round 4 ([lane:combat]): the arc starts at the moth; the ring is
	# drawn on a layer under the hero, so it never covers his boots.
	if material == null:
		material = TellMarks.unshaded_material()  # [lane:combat] art round 6: arc and drop in exact F3
	TellMarks.draw_drop_arc(self, from - global_position, ground - global_position, body.telegraph.tell_colour(), body.telegraph.style, TellMarks.LOB_ARC_PX, t)
	_ring_layer().queue_redraw()


var _under: Node2D = null


## Art round 4: the node the drop ring draws on, at the absolute z of the
## enemy bodies (one under the hero, who draws over enemies).
func _ring_layer() -> Node2D:
	if _under == null:
		_under = Node2D.new()
		_under.name = "DropRing"
		_under.z_as_relative = false
		_under.z_index = TellMarks.absolute_z(body) if _body_ok() else 0
		_under.light_mask = 0
		_under.material = TellMarks.unshaded_material()  # [lane:combat] art round 6: exact F3, no light or tint
		_under.draw.connect(_draw_ring_under)
		add_child(_under)
	return _under


func _draw_ring_under() -> void:
	if attack.kind != &"lob" or not _flat_ring():
		return
	# Art round 5 ([lane:combat]): one ring look from tell to landing: flat,
	# steady Ember red F3 (never the Flame pulse), ticks closing over the
	# tell and closed while the drop falls.
	if released:
		if _impacted:
			return
		for p: Vector2 in points:
			TellMarks.draw_drop_ring(_under, p - _under.global_position, radius, 1.0, P.TELL, body.telegraph.style)
		return
	if _preview_ground == Vector2.INF:
		return
	TellMarks.draw_drop_ring(_under, _preview_ground - _under.global_position, radius, tell_k(), P.TELL, body.telegraph.style)


## Art round 5: true when this lob marks its landing with the flat tell
## ring (a styled, non-boss thrower).
func _flat_ring() -> bool:
	return _body_ok() and not body.is_boss and body.telegraph.styled()


func _draw_die(pos: Vector2, tumbling: bool) -> void:
	draw_set_transform(pos, t * 12.0 if tumbling else 0.0, Vector2.ONE)
	draw_rect(Rect2(-7, -7, 14, 14), P.INK)
	draw_rect(Rect2(-6, -6, 12, 12), P.BONE)
	draw_rect(Rect2(-6, -6, 12, 1), P.CANDLE)
	draw_rect(Rect2(-1, -1, 2, 2), P.EMBER_RED)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
