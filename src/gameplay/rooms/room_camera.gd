class_name RoomCamera
extends Camera2D
## The combat room camera (rooms-and-floors.md "Dimensions"): follows the
## target with a look-ahead in its direction of travel, clamps to the room
## bounds (horizontal scrolling only in practice: the 352 px room fills the
## 360 px view with the top 8 px under the HUD strip), and shakes on request.
## The composition root connects [code]Bus.camera_shake_requested[/code] to
## [method shake] and sets [member shake_scale] from the accessibility
## setting [code]screen_shake_pct[/code], so the camera reads no autoloads.
##
## Staged moments push the camera in with [method push_at] or
## [method push_node]: a [CameraPush] weight eases the zoom up and leans the
## focus towards a point of interest, then eases both back. The push runs on
## real time (the camera has no combat clock), so it plays through slow
## motion. The project stretches with canvas_items, so the world is drawn at
## window resolution and a zoom such as 1.08 only resizes art pixels for the
## length of the push; the focus stays rounded to whole pixels throughout.
## [method punch] is the small version for a crit or a heavy hit landing.
##
## Calm follow (playtest, 2026-12-11: "the camera panning around is too
## frantic"): the follow point only moves once the hero leaves a band of
## [member dead_zone_px] either side of it ([method dead_zone_follow]), so
## small steps, turns and swings in a fight leave the frame still.
##
## Framing (scorecard readability, [CameraFraming]): the room is seen at a
## closer base zoom and pulled back towards zoom 1 while a nearby threat (or
## one mid-tell) would leave the view; boss rooms sit at the boss zoom.
## Pushes multiply the framing zoom. [member threats] is the room's live
## enemy list; a body exposing [code]telegraph.is_active()[/code] counts as
## telling.

## The node followed (the player).
var target: Node2D = null
## 0 to 1: the screen shake accessibility multiplier.
var shake_scale: float = 1.0
## balance.rooms.camera values.
var look_ahead_px: float = 56.0
var look_ahead_speed: float = 3.0
## Target speed in px/s that earns the full look-ahead.
var look_ahead_full_speed: float = 300.0
var follow_speed: float = 8.0
var vertical_bias_px: float = -24.0
var shake_frequency: float = 30.0
var max_shake_px: float = 10.0
## Half width, world px, of the band the hero moves in before the camera
## follows (0: always follows).
var dead_zone_px: float = 0.0
## The framing state (base zoom, fit, crisp snapping, easing).
var framing: CameraFraming = CameraFraming.new()
## The live enemies to keep in frame (shared with the room, may hold freed nodes).
var threats: Array = []

var _look: float = 0.0
var _focus: Vector2 = Vector2.ZERO
var _shake_amp: float = 0.0
var _shake_time: float = 0.0
var _shake_total: float = 0.0
var _shake_seed: float = 0.0
var _last_target_x: float = 0.0
## The dead-zoned hero x the follow is built on.
var _anchor_x: float = 0.0
var _push: CameraPush = CameraPush.new()
var _push_point: Vector2 = Vector2.ZERO
var _push_node: Node2D = null
var _push_offset: Vector2 = Vector2.ZERO
var _push_lean: float = 1.0
## Art round 5: the room's own x range (the limits before any boss overscan).
var _room_x: Vector2 = Vector2(-10000000, 10000000)
## Art round 5: the overscan now (left, right), eased so the frame glides.
var _overscan: Vector2 = Vector2.ZERO
## True while the running push is a hit's zoom punch, not a staged moment.
var _punching: bool = false


## Applies [param tuning] (balance.rooms.camera) and the room [param bounds]
## in pixels; [param top_band_px] lets the view start above row 0.
func configure(tuning: Dictionary, bounds: Rect2, top_band_px: int) -> void:
	look_ahead_px = float(tuning.get("look_ahead_px", look_ahead_px))
	look_ahead_speed = float(tuning.get("look_ahead_speed", look_ahead_speed))
	look_ahead_full_speed = float(tuning.get("look_ahead_full_speed", look_ahead_full_speed))
	follow_speed = float(tuning.get("follow_speed", follow_speed))
	vertical_bias_px = float(tuning.get("vertical_bias_px", vertical_bias_px))
	shake_frequency = float(tuning.get("shake_frequency", shake_frequency))
	max_shake_px = float(tuning.get("max_shake_px", max_shake_px))
	dead_zone_px = maxf(float(tuning.get("dead_zone_px", dead_zone_px)), 0.0)
	limit_left = int(bounds.position.x)
	limit_right = int(bounds.end.x)
	_room_x = Vector2(bounds.position.x, bounds.end.x)
	limit_top = int(bounds.position.y) - top_band_px
	limit_bottom = int(bounds.end.y)
	position_smoothing_enabled = false
	ignore_rotation = true
	framing = CameraFraming.new(tuning)


## Reduce motion: the framing zoom holds still (see [CameraFraming]).
func set_reduce_motion(on: bool) -> void:
	framing.set_reduce_motion(on)
	_apply_zoom(1.0)


## Boss room framing on or off (jumps to the boss zoom).
func set_boss(boss: bool) -> void:
	framing.set_boss(boss)
	_apply_zoom(1.0)


## Jumps to the target with no easing (room start).
func snap_to_target() -> void:
	if target == null:
		return
	_last_target_x = target.global_position.x
	_anchor_x = target.global_position.x
	_look = 0.0
	_focus = target.global_position + Vector2(0, vertical_bias_px)
	global_position = _focus.round()
	framing.snap(framing.crisp(framing.rest_zoom(), stretch_scale()))
	_apply_zoom(1.0)
	reset_smoothing()


## Screen pixels per view pixel right now (2 in a 1280 x 720 window), or 0
## when unknown (outside a tree).
func stretch_scale() -> float:
	if not is_inside_tree():
		return 0.0
	var vp: Viewport = get_viewport()
	var s: float = vp.get_final_transform().get_scale().x
	if s <= 0.0:
		var view: Vector2 = vp.get_visible_rect().size
		s = float(get_window().size.y) / maxf(view.y, 1.0) if get_window() != null else 0.0
	return s


## The zoom the camera rests at for framing alone (no push).
func framing_zoom() -> float:
	return framing.current


func _apply_zoom(push_zoom: float) -> void:
	var z: float = framing.current * push_zoom
	zoom = Vector2(z, z)


## Starts a shake of [param amplitude] pixels for [param duration_s], scaled
## by [member shake_scale]; a stronger shake replaces a weaker one.
func shake(amplitude: float, duration_s: float) -> void:
	var a: float = minf(amplitude * shake_scale, max_shake_px)
	if a <= 0.0 or duration_s <= 0.0:
		return
	if a >= _shake_amp * (_shake_time / maxf(_shake_total, 0.001)):
		_shake_amp = a
		_shake_time = duration_s
		_shake_total = duration_s
		_shake_seed += 17.0


## Pushes in on world point [param point]: zoom to [param zoom_to] over
## [param in_s], hold [param hold_s] (negative: until [method release_push]),
## then ease back over [param out_s]. [param lean] (0 to 1) is how far the
## focus moves from the followed target towards the point.
func push_at(point: Vector2, zoom_to: float, in_s: float, hold_s: float, out_s: float, lean: float = 1.0) -> void:
	_push_node = null
	_punching = false
	_push_point = point
	_push_lean = clampf(lean, 0.0, 1.0)
	_push.start(zoom_to, in_s, hold_s, out_s)


## As [method push_at], but the point follows [param node] plus
## [param offset] (a hero still falling as they die).
func push_node(node: Node2D, offset: Vector2, zoom_to: float, in_s: float, hold_s: float, out_s: float, lean: float = 1.0) -> void:
	push_at(node.global_position + offset if node != null else _focus, zoom_to, in_s, hold_s, out_s, lean)
	_push_node = node
	_push_offset = offset


## Starts easing a push back out over [param out_s] seconds (negative keeps
## the length given when it started).
func release_push(out_s: float = -1.0) -> void:
	_push.release(out_s)


## A zoom punch for a crit or a heavy hit that connects: a quick push to
## [param zoom_to] over [param in_s] and straight back over [param out_s],
## with no lean (the focus stays on the follow point). Never stacks with a
## staged moment: while a [method push_at] or [method push_node] push is in
## progress the punch is dropped and false is returned. A punch over a
## running punch carries on from the current zoom.
func punch(zoom_to: float, in_s: float, out_s: float) -> bool:
	if not can_punch(_push.is_active(), _punching) or zoom_to <= 1.0:
		return false
	_push_node = null
	_push_point = _focus
	_push_lean = 0.0
	_push.start(zoom_to, in_s, 0.0, out_s)
	_punching = true
	return true


## The follow anchor after the hero moves to [param hero_x]: unchanged while
## the hero is within [param half_width] px of [param anchor_x], otherwise
## dragged along so the hero sits on the band's edge.
static func dead_zone_follow(anchor_x: float, hero_x: float, half_width: float) -> float:
	var d: float = hero_x - anchor_x
	if absf(d) <= half_width:
		return anchor_x
	return hero_x - signf(d) * half_width


## True when a zoom punch may start: no push is running, or the one running
## is itself a punch ([param push_active], [param punching]).
static func can_punch(push_active: bool, punching: bool) -> bool:
	return not push_active or punching


## Drops any push at once (zoom back to 1).
func cancel_push() -> void:
	_punching = false
	_push.cancel()
	_apply_zoom(1.0)


## 0 to 1: how far the camera is pushed in right now.
func push_weight() -> float:
	return _push.weight()


## The focus for push weight [param k]: [param follow] (the normal follow
## point) leaning [param lean] of the way to [param point].
static func pushed_focus(follow: Vector2, point: Vector2, k: float, lean: float) -> Vector2:
	return follow.lerp(point, clampf(k, 0.0, 1.0) * clampf(lean, 0.0, 1.0))


func _physics_process(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		return
	var tx: float = target.global_position.x
	var vx: float = (tx - _last_target_x) / maxf(delta, 0.0001)
	_last_target_x = tx
	var want: float = clampf(vx / maxf(look_ahead_full_speed, 1.0), -1.0, 1.0) * look_ahead_px
	_look = lerpf(_look, want, 1.0 - exp(-look_ahead_speed * delta))
	_anchor_x = dead_zone_follow(_anchor_x, tx, dead_zone_px)
	var goal := Vector2(_anchor_x + _look, target.global_position.y + vertical_bias_px)
	goal = _frame(goal, delta)
	_focus = _focus.lerp(goal, 1.0 - exp(-follow_speed * delta))
	var offset_px := Vector2.ZERO
	if _shake_time > 0.0:
		_shake_time -= delta
		var k: float = clampf(_shake_time / _shake_total, 0.0, 1.0)
		var t: float = _shake_time * shake_frequency + _shake_seed
		offset_px = Vector2(sin(t * 1.7) + sin(t * 3.1) * 0.5, cos(t * 2.3) + sin(t * 4.3) * 0.5) * _shake_amp * k * k * 0.67
	var focus: Vector2 = _focus
	if _push.is_active():
		var k: float = _push.advance(delta)
		if _push_node != null and is_instance_valid(_push_node):
			_push_point = _push_node.global_position + _push_offset
		focus = pushed_focus(_focus, _push_point, k, _push_lean)
		_apply_zoom(_push.zoom())
		if not _push.is_active():
			_punching = false
	else:
		_apply_zoom(1.0)
	# Art round 4 ([lane:combat]): the hero never comes closer than the
	# margin to a screen edge; a staged push frames its own point and is
	# left alone.
	if not _push.is_active():
		var hero_box := Rect2(target.global_position + Vector2(-12, -48), Vector2(24, 48))
		focus = framing.keep_in_view(focus, hero_box, zoom.x, get_viewport_rect().size if is_inside_tree() else Vector2(640, 360))
	global_position = (focus + offset_px).round()


## Art round 5: eases the boss overscan towards [param want] and opens the
## limits by it (whole px), so a cut boss slides into frame.
func _update_overscan(want: Vector2, delta: float) -> void:
	if _room_x.x < -1000000.0:
		return
	_overscan = _overscan.lerp(want, 1.0 - exp(-follow_speed * maxf(delta, 0.0)))
	if _overscan.distance_to(want) < 0.5:
		_overscan = want
	limit_left = int(floorf(_room_x.x - _overscan.x))
	limit_right = int(ceilf(_room_x.y + _overscan.y))


## Frames the hero and the threats that matter: returns the follow goal
## leaning towards them, and advances the framing zoom.
func _frame(goal: Vector2, delta: float) -> Vector2:
	var hero: Vector2 = target.global_position
	var box := Rect2(hero + Vector2(-16, -56), Vector2(32, 56))
	var any: bool = false
	# Art round 3: the nearest framed threat pulls the focus to the
	# midpoint, and a framed boss keeps a margin to the screen edge.
	var nearest: Vector2 = Vector2.INF
	var nearest_d: float = INF
	var nearest_h: float = 40.0
	var overscan := Vector2.ZERO
	for t: Variant in threats:
		if not is_instance_valid(t) or not (t is Node2D):
			continue
		var n: Node2D = t
		var tel: Variant = n.get(&"telegraph")
		var telling: bool = tel is Object and (tel as Object).has_method(&"is_active") and bool((tel as Object).call(&"is_active"))
		if framing.frames(hero, n.global_position, telling):
			var d: Variant = n.get(&"def")
			var size := Vector2(24, 40)
			if d is Object and (d as Object).get(&"body_size") is Vector2:
				size = (d as Object).get(&"body_size")
			box = box.merge(framing.threat_box(n.global_position, size, n.get(&"is_boss") == true))
			# Art round 5: a boss's art can hang past the room's end; the
			# limits open (capped) so it is never cut by the screen edge.
			if n.get(&"is_boss") == true and framing.boss_overscan_px > 0.0:
				var vis: Variant = n.get(&"visual")
				var half: float = (vis as Object).call(&"art_half_width") if vis is Object and (vis as Object).has_method(&"art_half_width") else size.x * 0.5
				var o: Vector2 = framing.boss_overscan(_room_x.x, _room_x.y, n.global_position.x - half, n.global_position.x + half)
				overscan = Vector2(maxf(overscan.x, o.x), maxf(overscan.y, o.y))
				if o != Vector2.ZERO:
					box = box.merge(Rect2(n.global_position.x - half, n.global_position.y - size.y, half * 2.0, size.y).grow(framing.boss_margin_px))
			any = true
			var dist: float = hero.distance_to(n.global_position)
			if dist < nearest_d:
				nearest_d = dist
				nearest = n.global_position
				nearest_h = size.y
	_update_overscan(overscan, delta)
	var want: float = framing.rest_zoom()
	if any:
		goal = framing.nearest_focus(goal, box, nearest, nearest_h * 0.5)
		want = framing.fit_zoom(goal, box, get_viewport_rect().size if is_inside_tree() else Vector2(640, 360))
	framing.update(delta, framing.crisp(want, stretch_scale()))
	return goal
