class_name PatronView
extends Node2D
## One tavern regular, drawn: the patron's sprite art when it exists
## ([method SpriteLibrary.make_sprite] with the patron id, an
## [AnimatedSprite2D]), otherwise a [PixelFigures] placeholder. Either way it
## breathes with a gentle bob, turns to face the Newcomer when near, shows a
## candle marker when they have something new to say (dialogue-and-story.md
## R9), and plays a small idle action on a timer (Brenna's hammer, Ysolde's
## dice, Mara's glance). Pip can patrol between two x positions.
##
## With art, the sidecar's animations play by role (see [constant ROLES]):
## [code]idle[/code] by default, [code]talk[/code] while held in conversation
## ([method hold]), [code]react[/code] once on a tap ([method pulse]),
## [code]gesture[/code] once on the idle timer and [code]walk[/code] while
## patrolling. A role the art does not have falls back down its list, and a
## sidecar may name its own with [code]"roles": {"talk": "chat"}[/code]. New
## art folders are picked up with no code change.
##
## A thin view: the tavern composition root sets every number from
## balance.meta.tavern and decides what is fresh.
##
## Usage:
## [codeblock]
## var p := PatronView.new()
## p.patron_id = "mara"
## p.bob_px = 1.5
## add_child(p)
## p.set_fresh(selector.has_fresh_line("mara"))
## [/codeblock]

## The idle action fired (for a sound or a spark).
signal idle_action(patron_id: String)

const P = preload("res://src/meta/tavern/tavern_palette.gd")
## Animation names tried for each role, in order (the first the art has
## wins). Tobin's sidecar names ("pause", "nod", "flourish") are included so
## a sidecar written on his pattern still plays.
const ROLES: Dictionary = {
	"idle": ["idle", "idle_play"],
	"talk": ["talk", "react", "pause"],
	"react": ["react", "talk", "nod"],
	"gesture": ["gesture", "action", "signature", "strike", "throw", "flourish"],
	"walk": ["walk", "run"],
}
## The ghostly patrons' tint (translucent, cold and bright).
const GHOST_TINT := Color(1.5, 1.8, 1.9, 0.55)
## Where the fresh-line candle stands (node-local) until the tavern places
## it over a name tag ([method set_marker_position]).
const MARKER_HOME := Vector2(0, -70)
## The candle's reach from where it stands, its 1 px bob included (see
## [method _draw_candle]): the flame's top row is [constant CANDLE_UP_PX]
## rows above, and the first clear row under its base
## [constant CANDLE_DOWN_PX] rows below. Its faint glow is not counted.
const CANDLE_UP_PX: float = 7.0
const CANDLE_DOWN_PX: float = 7.0
## The radius of the candle's faint glow round its flame (see
## [method _draw_candle]); name plates keep it clear.  # [lane:screens]
const CANDLE_GLOW_R: float = 6.0

## Art id -> its node-local box, so a box read back from the textures is
## measured once per id (the two ghosts share one).
static var _box_cache: Dictionary = {}

var patron_id: String = ""
## Bob height in pixels and speed in Hz.
var bob_px: float = 1.5
var bob_hz: float = 0.5
## Seconds between idle actions, [min, max]; [0, 0] disables.
var idle_every_s: Vector2 = Vector2.ZERO
## Patrol (Pip): left and right x, speed, pause range. Speed 0 disables.
var patrol_min_x: float = 0.0
var patrol_max_x: float = 0.0
var patrol_speed: float = 0.0
var patrol_pause_s: Vector2 = Vector2(2, 4)
## Stops patrolling while the Newcomer is within this many pixels.
var notice_px: float = 96.0
## The node to face (the Newcomer).
var watch: Node2D = null
## Ghostly patrons are translucent and drift.
var ghostly: bool = false
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

## The placeholder figure (always built; hidden when the art shows).
var _sprite: Sprite2D
## The patron's art, or null when there is none.
var _anim: AnimatedSprite2D = null
## Role name -> animation name the art has ("" when it has none).
var _anim_roles: Dictionary = {}
## The art's opaque box in node-local pixels, facing right.
var _art_box: Rect2 = Rect2()
## The one-shot role playing ("" for none) and its seconds left.
var _one_shot: String = ""
var _one_shot_left: float = 0.0
var _moving: bool = false
var _candle: Node2D
## Where the candle stands, node-local (it bobs 1 px about this).
var _marker_at: Vector2 = MARKER_HOME
var _t: float = 0.0
var _phase: float = 0.0
var _idle_left: float = 0.0
var _action_t: float = 0.0
var _dir: float = 1.0
var _pause_left: float = 0.0
var _fresh: bool = false
var _held: bool = false
## Press feedback: a squash-and-stretch about the feet (1 at rest).
var _press: float = 1.0
var _press_tween: Tween


func _ready() -> void:
	_sprite = Sprite2D.new()
	_sprite.texture = PixelFigures.texture(patron_id)
	_sprite.centered = false
	_sprite.offset = PixelFigures.offset(patron_id)
	add_child(_sprite)
	_anim = SpriteLibrary.make_sprite(patron_id) if not patron_id.is_empty() else null
	if _anim != null:
		_sprite.visible = false
		add_child(_anim)
		var spec: Dictionary = SpriteLibrary.spec(patron_id)
		_anim_roles = roles_for(_anim.sprite_frames.get_animation_names(), spec.get("roles", {}))
		_art_box = _cached_box(spec, _anim.sprite_frames)
		_play_base()
	if ghostly:
		_sprite.modulate = GHOST_TINT
		if _anim != null:
			_anim.modulate = GHOST_TINT
	_candle = Node2D.new()
	_candle.position = _marker_at
	_candle.visible = false
	_candle.draw.connect(_draw_candle)
	add_child(_candle)
	_phase = rng.randf() * TAU
	_reset_idle()


## Shows or hides the "something new to say" candle.
func set_fresh(fresh: bool) -> void:
	_fresh = fresh
	if _candle != null:
		_candle.visible = fresh


## True while the "something new to say" candle shows.
func is_fresh() -> bool:
	return _fresh


## Stands the "something new to say" candle at [param local] (node-local
## pixels, its base): the tavern puts it over the patron's name tag.
func set_marker_position(local: Vector2) -> void:
	_marker_at = local.round()
	if _candle != null:
		_candle.position = _marker_at


## Where the candle stands now (node-local, before its bob).
func marker_position() -> Vector2:
	return _marker_at


## The most, in whole pixels, the idle bob lifts the figure above its rest
## (a ghost drifts twice as far): a label over the head clears it by this.
func bob_reach() -> float:
	return ceilf(absf(bob_px) * (2.0 if ghostly else 1.0))


## Holds the patron still (in conversation): no patrol, faces the Newcomer,
## and the art plays its talk animation until released.
func hold(value: bool) -> void:
	if value == _held:
		return
	_held = value
	if _one_shot == "gesture":
		_end_one_shot()
	_play_base()


## True when the patron is drawn from art (false: the placeholder figure).
func has_art() -> bool:
	return _anim != null


## The art's animation playing now, or &"" without art.
func current_animation() -> StringName:
	return _anim.animation if _anim != null else &""


## The figure's box in the parent's coordinates (the tap target's body):
## the art's opaque bounds (mirrored when facing left), or the placeholder.
func body_rect() -> Rect2:
	if _anim != null:
		return Rect2(position + flip_box(_art_box, _anim.flip_h).position, _art_box.size)
	return Rect2(position + PixelFigures.offset(patron_id), Vector2(PixelFigures.W, PixelFigures.H))


## The press feedback when the patron is tapped: a quick stretch about the
## feet to [param peak] and back over [param seconds]; the art reacts once.
func pulse(peak: float = 1.12, seconds: float = 0.18) -> void:
	if _press_tween != null:
		_press_tween.kill()
	_press = 1.0
	_press_tween = create_tween().set_trans(Tween.TRANS_QUAD)
	_press_tween.tween_property(self, "_press", peak, seconds * 0.4).set_ease(Tween.EASE_OUT)
	_press_tween.tween_property(self, "_press", 1.0, seconds * 0.6).set_ease(Tween.EASE_IN)
	_play_one_shot("react")


## Turns to face [param x].
func face_x(x: float) -> void:
	if _sprite != null and absf(x - global_position.x) > 2.0:
		_set_flip(x < global_position.x)


# == pure helpers ==

## The animation to play for each role, from the art's [param names] and a
## sidecar's [param overrides] (role -> name): {"idle": &"idle", ...}, with
## &"" for a role the art cannot play. Idle falls back to the first name.
static func roles_for(names: PackedStringArray, overrides: Variant = {}) -> Dictionary:
	var out: Dictionary = {}
	var own: Dictionary = overrides if overrides is Dictionary else {}
	for role: String in ROLES:
		var picked: StringName = &""
		var named: String = str(own.get(role, ""))
		if not named.is_empty() and names.has(named):
			picked = StringName(named)
		else:
			for candidate: String in ROLES[role]:
				if names.has(candidate):
					picked = StringName(candidate)
					break
		if picked == &"" and role == "idle" and not names.is_empty():
			picked = StringName(names[0])
		out[role] = picked
	return out


## The art's opaque box in node-local pixels (feet at the origin, facing
## right) from a sidecar [param spec]: its [code]"body"[/code] entry
## [x, y, w, h] in cell pixels when present, else the union of the idle
## frames' used rects in [param sf]; an empty Rect2 when neither is known.
static func art_box(spec: Dictionary, sf: SpriteFrames) -> Rect2:
	var cell: Array = spec.get("cell", [48, 48])
	var anchor: Array = spec.get("anchor", [int(cell[0]) / 2, int(cell[1]) - 1])
	var box := Rect2i()
	var body: Variant = spec.get("body", null)
	if body is Array and (body as Array).size() == 4:
		box = Rect2i(int(body[0]), int(body[1]), int(body[2]), int(body[3]))
	elif sf != null:
		var idle: StringName = roles_for(sf.get_animation_names()).get("idle", &"")
		if idle != &"":
			box = used_box(sf, idle)
	if box.size == Vector2i.ZERO:
		return Rect2()
	return cell_to_local(box, Vector2i(int(anchor[0]), int(anchor[1])))


## The union of the opaque rects of every frame of [param anim] in
## [param sf], in cell pixels (Rect2i() when no frame image can be read).
static func used_box(sf: SpriteFrames, anim: StringName) -> Rect2i:
	var box := Rect2i()
	for i: int in sf.get_frame_count(anim):
		var tex: Texture2D = sf.get_frame_texture(anim, i)
		var img: Image = tex.get_image() if tex != null else null
		if img == null or img.is_empty():
			continue
		var r: Rect2i = img.get_used_rect()
		if r.size == Vector2i.ZERO:
			continue
		box = r if box.size == Vector2i.ZERO else box.merge(r)
	return box


## A box in cell pixels to node-local pixels for art drawn by
## [method SpriteLibrary.make_sprite]: the anchor pixel's row sits just
## above the origin and its column on it.
static func cell_to_local(box: Rect2i, anchor: Vector2i) -> Rect2:
	return Rect2(Vector2(box.position.x - anchor.x, box.position.y - anchor.y - 1), Vector2(box.size))


## [param box] (node-local, facing right) mirrored about the origin when
## [param flip] is true, as an [AnimatedSprite2D] with flip_h draws it.
static func flip_box(box: Rect2, flip: bool) -> Rect2:
	if not flip:
		return box
	return Rect2(Vector2(-box.end.x, box.position.y), box.size)


# == frame update ==

## The art box for this patron, measured once per id; the placeholder's box
## when the art's bounds cannot be known.
func _cached_box(spec: Dictionary, sf: SpriteFrames) -> Rect2:
	if not _box_cache.has(patron_id):
		var box: Rect2 = art_box(spec, sf)
		if box.size == Vector2.ZERO:
			box = Rect2(PixelFigures.offset(patron_id), Vector2(PixelFigures.W, PixelFigures.H))
		_box_cache[patron_id] = box
	return _box_cache[patron_id]


func _process(delta: float) -> void:
	_t += delta
	var bob: float = sin(_t * TAU * bob_hz + _phase) * bob_px
	if ghostly:
		bob += sin(_t * 0.9 + _phase) * bob_px
	var squash: float = 0.0
	if _action_t > 0.0:
		_action_t = maxf(0.0, _action_t - delta)
		squash = sin((1.0 - _action_t / 0.3) * PI) * 2.0
	_sprite.position = Vector2(0, roundf(bob + squash))
	# A pop about the feet (the sprite's origin), a little taller than wide.
	_sprite.scale = Vector2(1.0 + (_press - 1.0) * 0.6, _press)
	if _anim != null:
		_anim.position = _sprite.position
		_anim.scale = _sprite.scale
	if _candle.visible:
		_candle.position.y = _marker_at.y + roundf(sin(_t * 3.0) * 1.0)
		_candle.queue_redraw()
	var near: bool = watch != null and absf(watch.global_position.x - global_position.x) < notice_px
	if near:
		face_x(watch.global_position.x)
	var was_moving: bool = _moving
	_moving = false
	if patrol_speed > 0.0 and not _held and not near:
		_patrol(delta)
	if _anim != null:
		if _one_shot_left > 0.0:
			_one_shot_left -= delta
			if _one_shot_left <= 0.0:
				_end_one_shot()
		elif _moving != was_moving:
			_play_base()
	if idle_every_s.y > 0.0 and not _held:
		_idle_left -= delta
		if _idle_left <= 0.0:
			_reset_idle()
			if not _play_one_shot("gesture"):
				_action_t = 0.3
			idle_action.emit(patron_id)


func _patrol(delta: float) -> void:
	if _pause_left > 0.0:
		_pause_left -= delta
		return
	_moving = true
	position.x += _dir * patrol_speed * delta
	_set_flip(_dir < 0.0)
	if position.x >= patrol_max_x or position.x <= patrol_min_x:
		position.x = clampf(position.x, patrol_min_x, patrol_max_x)
		_dir = -_dir
		_pause_left = rng.randf_range(patrol_pause_s.x, patrol_pause_s.y)


func _set_flip(left: bool) -> void:
	_sprite.flip_h = left
	if _anim != null:
		_anim.flip_h = left


## The looping animation for the patron's state: talk while held, walk while
## patrolling, otherwise idle (each falling back to idle when missing).
func _play_base() -> void:
	if _anim == null or _one_shot_left > 0.0:
		return
	var role: String = "idle"
	if _held and _anim_roles.get("talk", &"") != &"":
		role = "talk"
	elif _moving and _anim_roles.get("walk", &"") != &"":
		role = "walk"
	var anim: StringName = _anim_roles.get(role, &"")
	if anim != &"" and (_anim.animation != anim or not _anim.is_playing()):
		_anim.play(anim)


## Plays [param role] once over the base loop; false when the art has no
## animation for it (or there is no art).
func _play_one_shot(role: String) -> bool:
	if _anim == null:
		return false
	var anim: StringName = _anim_roles.get(role, &"")
	if anim == &"" or (_held and role == "gesture"):
		return false
	_one_shot = role
	_one_shot_left = _length_s(anim)
	_anim.play(anim)
	return true


func _end_one_shot() -> void:
	_one_shot = ""
	_one_shot_left = 0.0
	_play_base()


## Seconds one pass of [param anim] lasts at its authored timing.
func _length_s(anim: StringName) -> float:
	var sf: SpriteFrames = _anim.sprite_frames
	var speed: float = maxf(sf.get_animation_speed(anim), 0.001)
	var total: float = 0.0
	for i: int in sf.get_frame_count(anim):
		total += sf.get_frame_duration(anim, i)
	return maxf(total / speed, 0.05)


func _reset_idle() -> void:
	if idle_every_s.y > 0.0:
		_idle_left = rng.randf_range(idle_every_s.x, idle_every_s.y)


func _draw_candle() -> void:
	var flick: float = 0.5 + 0.5 * sin(_t * 11.0 + _phase)
	_candle.draw_circle(Vector2(0, -5), 6.0, Color(P.H5, 0.18 + 0.1 * flick))
	_candle.draw_rect(Rect2(-2, -1, 4, 6), P.N8)
	_candle.draw_rect(Rect2(-2, 5, 4, 1), P.W3)
	_candle.draw_rect(Rect2(-1, -6 + roundf(flick), 2, 4), P.H5)
	_candle.draw_rect(Rect2(0, -5 + roundf(flick), 1, 2), P.H6)
