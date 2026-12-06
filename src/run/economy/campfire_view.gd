class_name CampfireView
extends Control
## The Hearth's campfire in a quiet corner of the cellar, drawn as 1:1 pixel
## art (art bible 8): firelit brick with a soot plume, flagstones, a ring of
## stones round crossed logs, a bedroll, a woodpile, a horseshoe on the wall
## and, when Brew is on offer, a kettle on its tripod. The flames are a
## frame loop (8 frames at 100 ms, art bible 6; a taller roar loop when the
## fire flares), and the warm light on wall and floor swells with the fire's
## own level. The shared [HearthFire] still runs underneath for its sparks,
## embers, smoke, crackle pops and the level the light and sound follow.
## Neutral in every act: the Hearth keeps its own warm light (bible 4.4).
## Cosmetic randomness only.
##
## Usage:
## [codeblock]
## var fire := CampfireView.new()
## fire.size = Vector2(300, 200)
## add_child(fire)
## fire.flare()   # a roar and a burst of sparks when an option is chosen
## fire.tapped.connect(_on_fire_tapped)   # a tap or click on the fire
## [/codeblock]

## The fire was tapped or clicked (owner playtest 2026-12-06); it flares as
## press feedback.
signal tapped

const SPARK_MAX: int = 28
const SPARK_BURST: int = 14
## Size of the fire pit relative to its drawn units (kept for callers; the
## pit is now drawn 1:1).
const FIRE_SCALE: float = 1.6
## Alcove art size (drawn centred, its bottom on the view's bottom edge).
const ALCOVE := Vector2i(640, 170)
## Flame strips: cell, frames, seconds per frame (art bible 6: hearth 8 at
## 100 ms), slower under Reduce motion, and the cell's top left in the
## alcove art.
const FLAME_CELL := Vector2i(48, 60)
const FLAME_FRAMES: int = 8
const FLAME_FRAME_S: float = 0.1
const FLAME_FRAME_S_REDUCED: float = 0.2
const FLAME_AT := Vector2i(296, 83)
## Flare above this level swaps in the taller roar loop.
const ROAR_AT: float = 0.35
## The foot of the flames in the alcove art (where the shared fire's sparks
## rise from).
const FIRE_FOOT := Vector2i(320, 139)
## The kettle on its tripod: top left in the alcove art and where its
## steam leaves the lid.
const KETTLE_AT := Vector2i(406, 89)
const STEAM_AT := Vector2i(430, 110)

## Show the kettle on its tripod (Brew is available).
var kettle: bool = false:
	set(v):
		kettle = v
		queue_redraw()

var _t: float = 0.0
var _flare: float = 0.0
var _sparks: Array[Dictionary] = []
var _rng: RandomNumberGenerator
## The shared fire (sparks, embers, smoke, crackle, light level); its own
## flame is kept small under the drawn flame loop.
var _fire: HearthFire
## Draws the flame loop and the front stones over the shared fire's motes.
var _front: Control
var _reduced: bool = false


func _init() -> void:
	# Only the fire pit takes taps (see _has_point).
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_rng = Rng.streams.cosmetic() if Rng != null and Rng.streams != null else RandomNumberGenerator.new()
	var settings: Dictionary = Profile.data.effective_settings() if Profile != null and Profile.data != null else {}
	_reduced = HearthFire.reduced_motion_from(settings)
	_fire = HearthFire.new()
	# Motes, crackle and light only: the flames and logs are drawn here.
	_fire.setup("campfire", {"flame": [6, 6], "bed": "none", "glow": [0, 0]}, _reduced, _rng)
	add_child(_fire)
	_front = Control.new()
	_front.name = "FireFront"
	_front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_front.draw.connect(_draw_front)
	add_child(_front)


## The animated fire (null on the drawn fallback): its light level, its
## crackle pops and the place its sound comes from.
func fire() -> HearthFire:
	return _fire


## Reduce motion was toggled: the fire calms down or wakes up at once.
func set_reduced_motion(on: bool) -> void:
	_reduced = on
	if _fire != null:
		_fire.set_reduced_motion(on)


## A brief roar and a burst of sparks.
func flare() -> void:
	_flare = 1.0
	if _fire != null:
		_fire.flare(1.0)
		return
	for i: int in SPARK_BURST:
		_spawn_spark(true)


## The flame frame at time [param t] (whole frames, loops), slower under
## Reduce motion.
static func flame_frame(t: float, reduced: bool) -> int:
	return NodeBackdrop.loop_frame(t, FLAME_FRAMES, FLAME_FRAME_S_REDUCED if reduced else FLAME_FRAME_S)


## How strongly the swell layer shows for a fire at [param level] (the
## shared fire's light level, about 0.8 to 1.35) and [param flare] (0 to
## 1): 0 is the resting light, 1 the fire at its brightest.
static func swell_for(level: float, flare_amount: float) -> float:
	return clampf((level - 0.9) / 0.3 * 0.85 + flare_amount * 0.5, 0.0, 1.0)


func _process(delta: float) -> void:
	_t += delta
	_flare = maxf(0.0, _flare - delta * 1.2)
	_front.size = size
	if _fire != null:
		_fire.position = (_alcove_at() + Vector2(FIRE_FOOT)).round()
	else:
		if _sparks.size() < SPARK_MAX and _rng.randf() < delta * (6.0 + 20.0 * _flare):
			_spawn_spark(false)
		for s: Dictionary in _sparks:
			s["life"] = float(s["life"]) - delta
			var p: Vector2 = s["pos"]
			var v: Vector2 = s["vel"]
			v.x += sin(_t * 3.0 + float(s["phase"])) * 14.0 * delta
			s["pos"] = p + v * delta
			s["vel"] = v
		_sparks = _sparks.filter(func(s: Dictionary) -> bool: return float(s["life"]) > 0.0)
	queue_redraw()
	_front.queue_redraw()


func _spawn_spark(burst: bool) -> void:
	var base: Vector2 = _fire_base()
	var life: float = _rng.randf_range(0.8, 1.8)
	_sparks.append({"pos": base + Vector2(_rng.randf_range(-16.0, 16.0), -20.0),
		"vel": Vector2(_rng.randf_range(-12.0, 12.0), -_rng.randf_range(22.0, 48.0) * (1.6 if burst else 1.0)),
		"life": life, "max": life, "phase": _rng.randf_range(0.0, TAU)})


## The fire's tap target in local px: stones, logs and flames, padded and
## grown to the 44 CSS px finger minimum.
func fire_rect() -> Rect2:
	var base: Vector2 = _fire_base()
	var r := Rect2(base.x - 56.0, base.y - 96.0, 112.0, 112.0)
	return TapTargeting.ensure_min(r, TapTargeting.min_target_px(TapTargeting.MIN_TARGET_CSS, TapTargeting.live_css_scale()))


func _has_point(point: Vector2) -> bool:
	return fire_rect().has_point(point)


func _gui_input(event: InputEvent) -> void:
	if TapTargeting.is_tap_press(event):
		accept_event()
		flare()
		tapped.emit()


func _fire_base() -> Vector2:
	return Vector2(size.x * 0.5, size.y - 30.0)


## Top left of the alcove art: centred, its bottom on the view's bottom.
func _alcove_at() -> Vector2:
	return Vector2(floorf((size.x - ALCOVE.x) * 0.5), size.y - float(ALCOVE.y))


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), NodeUiKit.INK)
	var at: Vector2 = _alcove_at()
	var bg: Texture2D = NodeBackdrop.art("bg_hearth-alcove_640x170.png")
	if bg != null:
		draw_texture(bg, at)
	var level: float = _fire.level() if _fire != null else 1.0 + 0.1 * sin(_t * 7.3)
	var swell: Texture2D = NodeBackdrop.art("bg_hearth-alcove-swell_640x170.png")
	if swell != null:
		draw_texture(swell, at, Color(1, 1, 1, swell_for(level, _flare)))
	if kettle:
		var k: Texture2D = NodeBackdrop.art("prop_kettle-tripod_48x62.png")
		if k != null:
			draw_texture(k, at + Vector2(KETTLE_AT))
		# Steam: Ash puffs rising in whole pixels.
		for i: int in 3:
			var sy: float = fmod(_t * 10.0 + float(i) * 7.0, 20.0)
			if sy < 14.0:
				var p: Vector2 = at + Vector2(STEAM_AT) + Vector2(roundf(sin(_t * 2.0 + float(i)) * 3.0), -sy)
				draw_rect(Rect2(p.round(), Vector2(2, 2)), NodeUiKit.ASH)


## The flame loop and the stones in front of it, drawn over the shared
## fire's sparks and smoke.
func _draw_front() -> void:
	var at: Vector2 = _alcove_at()
	var roar: bool = _flare > ROAR_AT
	var strip: Texture2D = NodeBackdrop.art("vfx_campfire_roar_strip08.png" if roar else "vfx_campfire_burn_strip08.png")
	NodeBackdrop.draw_cell(_front, strip, FLAME_CELL, flame_frame(_t, _reduced), at + Vector2(FLAME_AT))
	var front: Texture2D = NodeBackdrop.art("prop_hearth-front_640x170.png")
	if front != null:
		_front.draw_texture(front, at)
	var hr: Array[Color] = NodeUiKit.HEARTH
	for s: Dictionary in _sparks:
		var a: float = clampf(float(s["life"]) / float(s["max"]), 0.0, 1.0)
		var c: Color = hr[5] if a > 0.6 else (hr[4] if a > 0.3 else hr[3])
		var p: Vector2 = (s["pos"] as Vector2).round()
		_front.draw_rect(Rect2(p, Vector2(2, 2) if a > 0.5 else Vector2(1, 1)), c)


## The colour of a wall stone lit to [param lit] (0 dark to 1 beside the
## fire): one of three solid steps, Hearthlight 1, Char, Hearthlight 2.
static func brick_colour(lit: float) -> Color:
	if lit > 0.78:
		return NodeUiKit.HEARTH[1]
	if lit > 0.42:
		return NodeUiKit.CHAR
	return NodeUiKit.HEARTH[0]
