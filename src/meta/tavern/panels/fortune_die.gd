class_name FortuneDie
extends Control
## Ysolde's d20 on her velvet cloth (tavern-hub.md, Fortune Roll
## presentation; art bible 7 "The d20"): the kit's 64 px Velvet die
## ([D20Glyph]) tumbles in from the left, hops, squashes on each landing and
## settles centred on the felt showing the rolled face. A natural 20 turns
## the die gold ([code]&"crit"[/code]) and pops it under a ring of light, a
## shower of gold sparks and coins and a warm tint, with cue "nat20"; a
## natural 1 shows the cracked [code]&"fumble"[/code] die, which drops a
## pixel or two as the screen greys and dust puffs, with cue "nat1"
## ([NaturalMoment] and [NaturalBurst]; numbers in balance.d20.moments,
## gated by Reduce motion and Reduce flashing). [method finish_now] on a
## landed die ends the moment. Debug builds take
## [code]--force-natural=<n>[/code] to show a chosen face (evidence).
##
## It rolls while it travels: [member spin_turns] turns that slow as it
## comes to rest, upright when it lands. Everything sits on the game's pixel
## grid: the die is turned in game pixels by [member D20Glyph.spin] (never by
## the renderer) and never scaled, its offsets and its squash are whole
## pixels, and its shadow is drawn in whole-pixel rows (art bible 8.1, one
## pixel size on screen).
##
## Presentation only: the number is decided by [FortuneSession] before
## [method throw] is called. The flicker of faces during the tumble uses a
## cosmetic generator.
##
## Usage:
## [codeblock]
## var die := FortuneDie.new()
## die.tumble_s = 1.2
## die.landed.connect(_on_landed)
## die.throw(17, Rng.streams.cosmetic())
## [/codeblock]

## The die came to rest showing its final face.
signal landed(face: int)
## The die struck the cloth (for a knock sound).
signal bounced

const FACES: int = 20
## Edge of the die in game px (art bible 7: the 64 px d20).
const DIE_PX: int = 64
## Half of [constant DIE_PX].
const HALF_PX: int = 32
## Squash in game px at a landing; it eases back to none.
const SQUASH_PX: int = 6
## Space kept between the die's highest point and the top of the cloth.
const TOP_GAP: int = 2
## Space kept between the die's start and the left of the cloth.
const SIDE_GAP: int = 4
## Each hop is this share of the one before.
const HOP_DECAY: float = 0.38
## The shadow's colour: the velvet felt's darkest nap (art bible 4.2).
const SHADOW := Color("#1A0B1E")
## Half-width of the shadow at rest and at the top of the throw, game px.
const SHADOW_HALF := Vector2i(22, 12)
## Spark pixels of a natural 20: how many, their edge and how far they fly.
const SPARKS: int = 8
const SPARK_PX: int = 2
const SPARK_TRAVEL: int = 18

## Seconds from throw to rest.
var tumble_s: float = 1.2
## Bounces before it settles.
var bounces: int = 3
## Full turns the die rolls through from the hand to rest.
var spin_turns: float = 3.0
## Face changes per second while tumbling.
var face_flicker_hz: float = 14.0
## [code]balance.d20[/code] (the moments section); read from the loaded
## data at the first landing when left empty.
var d20_config: Dictionary = {}
## The player's settings for the moment's gates; the live ones when empty.
var settings: Dictionary = {}

var _glyph: D20Glyph
var _face: int = 20
var _final: int = 20
var _rolling: bool = false
var _t: float = 0.0
var _flicker_t: float = 0.0
var _rng: RandomNumberGenerator
var _offset: Vector2i = Vector2i.ZERO
var _squash: float = 0.0
var _spark: float = 0.0
var _last_bounce: int = 0
var _moment: Dictionary = {}
var _moment_t: float = 0.0
var _burst: NaturalBurst


func _ready() -> void:
	custom_minimum_size = Vector2(200, 170)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glyph = D20Glyph.new()
	_glyph.die_size = DIE_PX
	_glyph.look = &"velvet"
	_glyph.face = _face
	add_child(_glyph)
	D20Glyph.warm_spin(DIE_PX, &"velvet")
	# The moment's light covers the screen, not just the cloth.
	_burst = NaturalBurst.new()
	_burst.top_level = true
	add_child(_burst)
	resized.connect(_place)
	_place()


## Throws the die so that it lands on [param face] (1 to 20).
func throw(face: int, rng: RandomNumberGenerator) -> void:
	_final = clampi(_debug_face(face), 1, FACES)
	_rng = rng
	_rolling = true
	_end_moment()
	_moment = {}
	_t = 0.0
	_flicker_t = 0.0
	_spark = 0.0
	_squash = 0.0
	_last_bounce = 0
	_face = _rng.randi_range(1, FACES)
	_offset = offset_at(0.0, -_start_dx(), _drop_h(), bounces)
	if _glyph != null:
		_glyph.spin = D20Glyph.roll_spin(0.0, spin_turns)
	_dress(&"velvet")


## Shows [param face] at rest with no animation (a reloaded result).
func show_face(face: int) -> void:
	_final = clampi(face, 1, FACES)
	_face = _final
	_rolling = false
	_offset = Vector2i.ZERO
	_squash = 0.0
	_spark = 0.0
	_end_moment()
	_moment = {}
	if _glyph != null:
		_glyph.spin = 0.0
	_dress(look_for(_final))


## True while the die is in the air.
func is_rolling() -> bool:
	return _rolling


## Skips the rest of the tumble; on a die at rest, ends a natural's moment.
func finish_now() -> void:
	if _rolling:
		_t = tumble_s
	else:
		_end_moment()


## The natural 20 or natural 1 moment now playing ([method
## NaturalMoment.plan]); empty when there is none.
func moment() -> Dictionary:
	return _moment


## The die's look at rest for [param face]: gold on a natural 20, cracked
## on a natural 1, Ysolde's velvet otherwise.
static func look_for(face: int) -> StringName:
	if face >= FACES:
		return &"crit"
	if face <= 1:
		return &"fumble"
	return &"velvet"


## Which hop the throw is in at progress [param k] (0 to 1): 0 is the fall
## from the hand, 1 to [param hops] the bounces after it.
static func segment_at(k: float, hops: int) -> int:
	return mini(int(clampf(k, 0.0, 1.0) * float(hops + 1)), hops)


## The die's offset from its resting place at progress [param k] (0 to 1),
## in whole game pixels: it starts [param start_dx] px across and
## [param drop_h] px up, eases across, and falls then hops [param hops]
## times, each hop [constant HOP_DECAY] of the one before. Negative y is up.
static func offset_at(k: float, start_dx: int, drop_h: int, hops: int) -> Vector2i:
	var kk: float = clampf(k, 0.0, 1.0)
	var ex: float = 1.0 - pow(1.0 - kk, 3.0)
	var x: int = roundi(lerpf(float(start_dx), 0.0, ex))
	var seg: float = kk * float(hops + 1)
	var idx: int = segment_at(kk, hops)
	var local: float = clampf(seg - float(idx), 0.0, 1.0)
	var y: float
	if idx == 0:
		y = -float(drop_h) * (1.0 - local * local)
	else:
		var height: float = float(drop_h) * pow(HOP_DECAY, float(idx))
		y = -height * 4.0 * local * (1.0 - local)
	if kk >= 1.0:
		return Vector2i.ZERO
	return Vector2i(x, roundi(y))


## The squash in whole pixels for a squash amount [param amount] (0 to 1).
static func squash_px_for(amount: float) -> int:
	return clampi(roundi(clampf(amount, 0.0, 1.0) * float(SQUASH_PX)), 0, SQUASH_PX)


## The die's resting top-left corner inside a cloth of [param area]: centred,
## on whole pixels.
static func rest_corner(area: Vector2) -> Vector2i:
	return Vector2i(floori((area.x - float(DIE_PX)) / 2.0), floori((area.y - float(DIE_PX)) / 2.0))


func _process(delta: float) -> void:
	if _rolling:
		_t += delta
		var k: float = clampf(_t / maxf(tumble_s, 0.01), 0.0, 1.0)
		_offset = offset_at(k, -_start_dx(), _drop_h(), bounces)
		_glyph.spin = D20Glyph.roll_spin(k, spin_turns)
		var idx: int = segment_at(k, bounces)
		if idx > _last_bounce:
			_last_bounce = idx
			_squash = 1.0
			bounced.emit()
		_flicker_t += delta
		var step: float = 1.0 / maxf(face_flicker_hz * (1.0 - k * 0.7), 1.0)
		if _flicker_t >= step:
			_flicker_t = 0.0
			_face = _rng.randi_range(1, FACES)
			_glyph.face = _face
		if k >= 1.0:
			_rolling = false
			_offset = Vector2i.ZERO
			_face = _final
			_squash = 1.0
			_dress(look_for(_final))
			_start_moment()
			landed.emit(_final)
	elif not _moment.is_empty() and _moment_t < float(_moment["duration_s"]):
		_moment_t += delta
		if _moment_t >= float(_moment["duration_s"]):
			_end_moment()
	if _squash > 0.0:
		_squash = maxf(0.0, _squash - delta * 4.0)
	if _spark > 0.0:
		_spark = maxf(0.0, _spark - delta * 1.6)
	_place()


func _dress(look: StringName) -> void:
	if _glyph == null:
		return
	_glyph.look = look
	_glyph.face = _face
	_place()


# The landing of a natural 20 or 1: cue, light and the die's pop or drop.
func _start_moment() -> void:
	var d20: Dictionary = d20_config
	if d20.is_empty():
		d20 = NaturalBurst.shipped_d20()
	var live: Dictionary = settings if not settings.is_empty() else UiThemeBuilder.live_settings()
	_moment = NaturalMoment.plan(NaturalMoment.kind_of(_final), NaturalMoment.FORTUNE, d20, live)
	_moment_t = 0.0
	if _moment.is_empty():
		return
	NaturalBurst.play_cue(_moment["cue"])
	if _burst != null:
		var centre: Vector2 = global_position + Vector2(rest_corner(size)) + Vector2(HALF_PX, HALF_PX)
		_burst.play(_moment, centre - _burst.global_position, HALF_PX)


# Ends the moment: the light goes; the die keeps its look and its drop.
func _end_moment() -> void:
	if _burst != null:
		_burst.stop()
	_moment_t = float(_moment.get("duration_s", 0.0))
	if _glyph != null:
		_glyph.pop_px = 0


# Debug builds: --force-natural=<n> lands on face n (evidence captures).
static func _debug_face(face: int) -> int:
	if OS.is_debug_build():
		for a: String in OS.get_cmdline_user_args():
			if a.begins_with("--force-natural="):
				return int(a.get_slice("=", 1))
	return face


func _start_dx() -> int:
	return maxi(0, rest_corner(size).x - SIDE_GAP)


func _drop_h() -> int:
	return maxi(0, rest_corner(size).y - TOP_GAP)


func _place() -> void:
	if _glyph == null:
		return
	var sq: int = squash_px_for(_squash) if _offset.y == 0 else 0
	_glyph.squash_px = sq
	var drop: int = 0
	if not _rolling and not _moment.is_empty():
		_glyph.pop_px = NaturalMoment.pop_px_at(_moment_t, _moment) if sq == 0 else 0
		drop = NaturalMoment.drop_px_at(_moment_t, _moment)
	_glyph.position = Vector2(rest_corner(size) + _offset + Vector2i(0, drop))
	queue_redraw()


func _draw() -> void:
	var rest: Vector2i = rest_corner(size)
	var centre_x: int = rest.x + HALF_PX + _offset.x
	var floor_y: int = rest.y + DIE_PX - 1
	# Shadow on the cloth: whole-pixel rows, narrower while the die is high.
	var lift: float = clampf(float(-_offset.y) / maxf(float(_drop_h()), 1.0), 0.0, 1.0)
	var half: int = roundi(lerpf(float(SHADOW_HALF.x), float(SHADOW_HALF.y), lift))
	for row: int in 3:
		var w: int = half - [4, 0, 4][row]
		draw_rect(Rect2(centre_x - w, floor_y - 1 + row, w * 2, 1), SHADOW)
