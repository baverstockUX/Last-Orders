class_name CameraFraming
extends RefCounted
## The closer combat camera (scorecard lane room-readability): the room is
## seen at a base zoom (heroes and enemies larger on screen), pulled back
## towards [member zoom_min] whenever a nearby threat would fall outside the
## view, and held at [member boss_zoom] in boss rooms so the whole arena and
## the boss read at once. Zoom only ever rests on "crisp" values, where one
## art pixel covers a whole number of screen pixels at the window's stretch
## scale, so pixel art never shimmers once the camera settles. Zooming out
## is fast (a threat must never be hidden for long); zooming back in waits
## [member zoom_in_hold_s] and eases in slowly, so the frame does not pump.
## Pure logic: [RoomCamera] feeds it points and the stretch scale.
##
## [codeblock]
## var f := CameraFraming.new(tuning)            # balance.rooms.camera
## var want: float = f.fit_zoom(focus, box, Vector2(640, 360))
## var z: float = f.update(delta, f.crisp(want, 2.0))
## [/codeblock]

## Base zoom of a fight or elite room (1 is the whole 640 x 360 view).
var zoom_base: float = 1.0
## The furthest the framing pulls back.
var zoom_min: float = 1.0
## Zoom of a boss room.
var boss_zoom: float = 1.0
## True: resting zooms snap to whole screen pixels per art pixel.
var crisp_enabled: bool = true
## Exponential approach rates (per second) when zooming in and out.
var zoom_in_speed: float = 2.5
var zoom_out_speed: float = 6.0
## Seconds a closer zoom must stay wanted before the camera moves in.
var zoom_in_hold_s: float = 0.6
## Threats within this many px of the hero are kept in frame.
var fit_range_px: float = 300.0
## A threat mid-tell within this many px is kept in frame.
var tell_fit_range_px: float = 520.0
## Free space kept around framed threats and the hero, in world px.
var fit_margin_px: float = 40.0
## How far (0 to 1) the focus leans from the hero towards the framed box.
var frame_bias: float = 0.35
## Art round 3: how far (0 to 1) the focus leans from the hero's follow
## point towards the nearest framed threat (0.5: their midpoint), so hero
## and threat share the frame instead of the threat sitting at its edge.
var nearest_bias: float = 0.5
## Art round 3: free space kept between a framed boss's body and the
## screen edge, world px.
var boss_margin_px: float = 32.0
## Art round 4: the hero's body keeps at least this many view px between
## itself and every edge of the view ([method keep_in_view]); only the room's
## own end (the camera limit) may bring it closer.
var hero_margin_px: float = 24.0
## Art round 5: how far, world px, the camera may look past the room's own
## end while a framed boss's drawn art hangs over it (0: never). The boss
## is then framed whole instead of cut by the screen edge.
var boss_overscan_px: float = 0.0
## Art round 3: the hero's entry cell stays this far from any enemy spawn
## marker, px ([method entry_cell]).
var entry_clear_px: float = 48.0

## Zoom held under Reduce motion: the framing never moves the zoom then
## (edge arrows cover what is off screen).
var reduced_zoom: float = 1.0
## True under Reduce motion.
var reduce_motion: bool = false

## The zoom the camera is easing towards, and the zoom now.
var target: float = 1.0
var current: float = 1.0
var _closer_for: float = 0.0
var _boss: bool = false


## Reads [param tuning] (balance.rooms.camera; missing keys keep the
## defaults, which reproduce the old fixed framing at zoom 1).
func _init(tuning: Dictionary = {}) -> void:
	zoom_base = clampf(_num(tuning, "zoom", 1.0), 1.0, 3.0)
	zoom_min = clampf(_num(tuning, "zoom_min", 1.0), 0.5, zoom_base)
	boss_zoom = clampf(_num(tuning, "boss_zoom", 1.0), zoom_min, 3.0)
	crisp_enabled = bool(tuning.get("crisp", true))
	zoom_in_speed = maxf(_num(tuning, "zoom_in_speed", 2.5), 0.1)
	zoom_out_speed = maxf(_num(tuning, "zoom_out_speed", 6.0), 0.1)
	zoom_in_hold_s = maxf(_num(tuning, "zoom_in_hold_s", 0.6), 0.0)
	fit_range_px = maxf(_num(tuning, "fit_range_px", 300.0), 0.0)
	tell_fit_range_px = maxf(_num(tuning, "tell_fit_range_px", 520.0), 0.0)
	fit_margin_px = maxf(_num(tuning, "fit_margin_px", 40.0), 0.0)
	frame_bias = clampf(_num(tuning, "frame_bias", 0.35), 0.0, 1.0)
	nearest_bias = clampf(_num(tuning, "nearest_bias", 0.5), 0.0, 1.0)
	boss_margin_px = maxf(_num(tuning, "boss_margin_px", 32.0), 0.0)
	entry_clear_px = maxf(_num(tuning, "entry_clear_px", 48.0), 0.0)
	hero_margin_px = maxf(_num(tuning, "hero_margin_px", 24.0), 0.0)
	boss_overscan_px = maxf(_num(tuning, "boss_overscan_px", 0.0), 0.0)
	reduced_zoom = clampf(_num(tuning, "reduced_motion_zoom", 1.0), 1.0, 3.0)
	target = zoom_base
	current = zoom_base


## Switches to boss framing (or back) and jumps there.
func set_boss(boss: bool) -> void:
	_boss = boss
	snap(rest_zoom())


## The zoom with nothing to frame: [member boss_zoom] in a boss room, else
## [member zoom_base].
func rest_zoom() -> float:
	if reduce_motion:
		return minf(reduced_zoom, boss_zoom if _boss else zoom_base)
	return boss_zoom if _boss else zoom_base


## Reduce motion on or off: on, the zoom holds at [member reduced_zoom]
## (never closer than the room's rest zoom) and does not follow threats.
func set_reduce_motion(on: bool) -> void:
	reduce_motion = on
	snap(rest_zoom())


## Jumps straight to [param z] (room start).
func snap(z: float) -> void:
	target = z
	current = z
	_closer_for = 0.0


## The largest crisp zoom no greater than [param want] at window stretch
## [param stretch] (screen px per view px), never below [member zoom_min].
## With crisp off, or no crisp value in range, [param want] is returned
## clamped to [member zoom_min] .. [member zoom_base] (or the boss zoom).
func crisp(want: float, stretch: float) -> float:
	var hi: float = maxf(rest_zoom(), zoom_min)
	var w: float = clampf(want, minf(zoom_min, hi), hi)
	if not crisp_enabled or stretch <= 0.0:
		return w
	return crisp_floor(w, stretch, zoom_min)


## Static form of [method crisp]: the largest k / [param stretch] (k whole)
## that is no greater than [param want] and no less than [param lo]; [param lo]
## itself when none is.
static func crisp_floor(want: float, stretch: float, lo: float) -> float:
	if stretch <= 0.0:
		return maxf(want, lo)
	var k: float = floorf(want * stretch + 0.0001)
	var z: float = k / stretch
	return z if z >= lo - 0.0001 else lo


## The zoom that keeps [param box] (world px) inside a [param view] (view
## px) centred on [param focus], with [member fit_margin_px] to spare. Never
## above [method rest_zoom], never below [member zoom_min].
func fit_zoom(focus: Vector2, box: Rect2, view: Vector2) -> float:
	var hx: float = maxf(absf(box.position.x - focus.x), absf(box.end.x - focus.x)) + fit_margin_px
	var hy: float = maxf(absf(box.position.y - focus.y), absf(box.end.y - focus.y)) + fit_margin_px
	var z: float = minf(view.x * 0.5 / maxf(hx, 1.0), view.y * 0.5 / maxf(hy, 1.0))
	return clampf(z, zoom_min, maxf(rest_zoom(), zoom_min))


## True when a threat at [param threat] should be framed with the hero at
## [param hero]: within [member fit_range_px], or [member tell_fit_range_px]
## while it is telegraphing ([param telling]).
func frames(hero: Vector2, threat: Vector2, telling: bool) -> bool:
	var d: float = hero.distance_to(threat)
	return d <= (tell_fit_range_px if telling else fit_range_px)


## The focus: [param follow] (the hero follow point) leaning
## [member frame_bias] of the way to the centre of [param box].
func framed_focus(follow: Vector2, box: Rect2) -> Vector2:
	return follow.lerp(box.get_center(), frame_bias)


## Art round 3: the focus with a nearest threat at [param nearest] (its
## feet, or INF for none): [param follow] leaning [member nearest_bias] of
## the way to the threat's middle ([param threat_mid_y] px above its feet),
## then [member frame_bias] of what is left towards the centre of
## [param box]. Hero and nearest threat meet near the middle of the frame.
func nearest_focus(follow: Vector2, box: Rect2, nearest: Vector2, threat_mid_y: float = 20.0) -> Vector2:
	if not nearest.is_finite():
		return framed_focus(follow, box)
	var mid: Vector2 = follow.lerp(nearest + Vector2(0.0, -threat_mid_y), nearest_bias)
	return mid.lerp(box.get_center(), frame_bias * (1.0 - nearest_bias))


## The box a framed threat adds (world px): its body ([param size], feet at
## [param feet]) plus, for a boss, [member boss_margin_px] all round, so a
## boss never touches the screen edge while it is framed.
func threat_box(feet: Vector2, size: Vector2, boss: bool) -> Rect2:
	var sz := Vector2(maxf(size.x, 1.0), maxf(size.y, 40.0))
	var r := Rect2(feet - Vector2(sz.x * 0.5, sz.y), sz)
	return r.grow(boss_margin_px) if boss else r


## Art round 5: how far (left, right) the camera's limits must open past
## the room's [param bounds] x range so a boss whose art spans
## [param art_left] .. [param art_right] (world x) shows whole with
## [member boss_margin_px] to spare, each capped at
## [member boss_overscan_px]. Vector2.ZERO when the art is inside.
func boss_overscan(bounds_left: float, bounds_right: float, art_left: float, art_right: float) -> Vector2:
	var l: float = clampf(bounds_left - (art_left - boss_margin_px), 0.0, boss_overscan_px)
	var r: float = clampf((art_right + boss_margin_px) - bounds_right, 0.0, boss_overscan_px)
	return Vector2(ceilf(l), ceilf(r))


## Art round 4: [param focus] moved as little as it must so that
## [param hero] (the hero's body, world px) sits inside a [param view] px
## viewport at [param zoom] with [member hero_margin_px] view px to spare on
## every side. When the margin cannot fit (a view smaller than the hero plus
## two margins) the hero is centred on that axis.
func keep_in_view(focus: Vector2, hero: Rect2, zoom: float, view: Vector2) -> Vector2:
	var half: Vector2 = view * 0.5 / maxf(zoom, 0.01)
	var m: float = hero_margin_px / maxf(zoom, 0.01)
	var out: Vector2 = focus
	for axis: int in 2:
		var lo: float = hero.end[axis] + m - half[axis]
		var hi: float = hero.position[axis] - m + half[axis]
		out[axis] = clampf(focus[axis], lo, hi) if lo <= hi else hero.get_center()[axis]
	return out


## The view rect (world px) the camera shows centred on [param centre] at
## [param zoom] in a [param view] px viewport, clamped to [param limits]
## like a [Camera2D]: for tests of what is in frame.
static func view_rect(centre: Vector2, zoom: float, view: Vector2, limits: Rect2) -> Rect2:
	var size: Vector2 = view / maxf(zoom, 0.01)
	var c: Vector2 = centre
	if limits.size.x > size.x:
		c.x = clampf(c.x, limits.position.x + size.x * 0.5, limits.end.x - size.x * 0.5)
	if limits.size.y > size.y:
		c.y = clampf(c.y, limits.position.y + size.y * 0.5, limits.end.y - size.y * 0.5)
	return Rect2(c - size * 0.5, size)


## Advances [param delta] seconds towards [param want] (already crisp) and
## returns the zoom to use. A farther zoom is taken at once as the target;
## a closer one only after it has been wanted for [member zoom_in_hold_s].
## The zoom eases at [member zoom_out_speed] or [member zoom_in_speed] and
## lands exactly on the target.
func update(delta: float, want: float) -> float:
	if reduce_motion:
		want = rest_zoom()
	if want < target - 0.0001:
		target = want
		_closer_for = 0.0
	elif want > target + 0.0001:
		_closer_for += delta
		if _closer_for >= zoom_in_hold_s:
			target = want
			_closer_for = 0.0
	else:
		_closer_for = 0.0
	var speed: float = zoom_out_speed if target < current else zoom_in_speed
	current = lerpf(current, target, 1.0 - exp(-speed * maxf(delta, 0.0)))
	if absf(current - target) < 0.002:
		current = target
	return current


## Art round 2: the opening frame. The camera is clamped to the room, so a
## hero spawned against the left wall can only be framed against it. The
## entry cell steps the hero up to [param cells] cells further in along the
## spawn's own floor (each step standable on the same row, head room
## clear), stopping a cell short of any hazard and [param clear_px] short of
## any enemy spawn marker (the [SpawnSelector] already keeps wave spawns a
## safe distance from wherever the hero stands), so the opening frame shows
## the hero about a third in with the room ahead. 0 cells keeps the
## authored spawn.
## Art round 3: the hero's entry cell for [param layout] from
## [param tuning] (balance.rooms.camera: entry_inset_cells, and
## entry_clear_px, the distance kept from enemy spawn markers, 48 px by
## default, so hero and the nearest threat never start on top of each
## other).
static func entry_for(layout: RoomLayout, tuning: Variant) -> Vector2i:
	var t: Dictionary = tuning if tuning is Dictionary else {}
	if layout == null:
		return Vector2i.ZERO
	return entry_cell(layout, layout.player_spawn, int(_num(t, "entry_inset_cells", 0.0)), maxf(_num(t, "entry_clear_px", 48.0), 0.0))


static func entry_cell(layout: RoomLayout, spawn: Vector2i, cells: int, clear_px: float = 16.0) -> Vector2i:
	if layout == null or cells <= 0 or not layout.has_cell(spawn):
		return spawn
	var dir: int = 1 if spawn.x < layout.width / 2 else -1
	var bad: Dictionary = {}
	for h: Dictionary in layout.hazards:
		for c: Variant in h.get("cells", []):
			if c is Vector2i:
				for dx: int in range(-1, 2):
					for dy: int in range(-1, 3):
						bad[(c as Vector2i) + Vector2i(dx, dy)] = true
	var markers: Array[Vector2] = []
	for m: Dictionary in layout.spawn_markers:
		var mc: Variant = m.get("cell", null)
		if mc is Vector2i:
			markers.append(layout.feet_px(mc as Vector2i))
	var best: Vector2i = spawn
	for i: int in range(1, cells + 1):
		var c := Vector2i(spawn.x + dir * i, spawn.y)
		if not layout.is_standable(c) or bad.has(c) or layout.is_solid(c + Vector2i.UP) or layout.is_solid(c + Vector2i(0, -2)):
			break
		var near: bool = false
		for p: Vector2 in markers:
			if p.distance_to(layout.feet_px(c)) < clear_px:
				near = true
				break
		if near:
			break
		best = c
	return best


static func _num(d: Dictionary, key: String, fallback: float) -> float:
	var v: Variant = d.get(key, fallback)
	return float(v) if v is float or v is int else fallback
