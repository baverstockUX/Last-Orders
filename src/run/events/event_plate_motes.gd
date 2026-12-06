class_name EventPlateMotes
extends RefCounted
## The small moving particles over an event plate (art bible 6, ambient VFX:
## drips and dust motes as 1 x 1 or 1 x 2 palette particles, never scaled).
## Pure state: [method step] moves them, [method points] gives whole-pixel
## positions inside the plate, so the drawing node only paints rects.
##
## Kinds: &"dust" drifts up slowly and sways (Act 1 candle dust), &"drip"
## falls in short streaks (Act 2), &"gilt" sinks and twinkles (Act 3 gold
## dust), &"ember" rises fast and sways (Ember Wedding sparks).
## [codeblock]
## var motes := EventPlateMotes.new(&"dust", 10, Vector2i(256, 192), 42, 4.0)
## motes.step(delta)
## for p: Vector2i in motes.points(): draw_rect(Rect2(p, Vector2(1, 1)), colour)
## [/codeblock]

## The kind of motion (see the class description).
var kind: StringName = &"dust"
## Plate size in pixels; motes wrap inside it.
var bounds := Vector2i(256, 192)
## Base speed in plate pixels per second.
var speed: float = 4.0

var _pos: PackedVector2Array = []
var _phase: PackedFloat32Array = []
var _rate: PackedFloat32Array = []
var _t: float = 0.0
var _rng := RandomNumberGenerator.new()


## [param count] motes of [param p_kind] in a plate of [param p_bounds],
## placed from [param p_seed] (same seed, same motes), moving at about
## [param p_speed] px/s.
func _init(p_kind: StringName = &"dust", count: int = 8, p_bounds: Vector2i = Vector2i(256, 192), p_seed: int = 1,
		p_speed: float = 4.0) -> void:
	kind = p_kind
	bounds = p_bounds
	speed = p_speed
	_rng.seed = p_seed
	for i: int in maxi(count, 0):
		_pos.append(Vector2(_rng.randf() * float(bounds.x), _rng.randf() * float(bounds.y)))
		_phase.append(_rng.randf() * TAU)
		_rate.append(_rng.randf_range(0.6, 1.4))


## Number of motes.
func count() -> int:
	return _pos.size()


## Advances every mote by [param delta] seconds.
func step(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	for i: int in _pos.size():
		var p: Vector2 = _pos[i]
		var v: float = speed * _rate[i]
		match kind:
			&"drip":
				p.y += v * 6.0 * delta
			&"gilt":
				p.y += v * 0.5 * delta
				p.x += sin(_t * 0.7 + _phase[i]) * 1.5 * delta
			&"ember":
				p.y -= v * 2.0 * delta
				p.x += sin(_t * 2.0 + _phase[i]) * 4.0 * delta
			_:
				p.y -= v * delta
				p.x += sin(_t * 0.9 + _phase[i]) * 2.0 * delta
		_pos[i] = _wrap(p, i)


## Whole-pixel positions of the motes that are visible now (gilt motes
## twinkle, so some are hidden at any moment).
func points() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for i: int in _pos.size():
		if kind == &"gilt" and sin(_t * 2.2 * _rate[i] + _phase[i]) < 0.2:
			continue
		out.append(Vector2i(clampi(floori(_pos[i].x), 0, bounds.x - 1), clampi(floori(_pos[i].y), 0, bounds.y - 1)))
	return out


## Height of each mote in pixels (drips are 2 px streaks, the rest 1 px).
func mote_height() -> int:
	return 2 if kind == &"drip" else 1


func _wrap(p: Vector2, i: int) -> Vector2:
	var w: float = float(bounds.x)
	var h: float = float(bounds.y)
	if p.y < 0.0:
		p = Vector2(_rng.randf() * w, h - 0.01)
	elif p.y >= h:
		# drips start again in the upper part of the plate, the rest at the top
		p = Vector2(_rng.randf() * w, _rng.randf() * h * 0.35 if kind == &"drip" else 0.0)
	p.x = fposmod(p.x, w)
	_phase[i] = fposmod(_phase[i] + 0.37, TAU)
	return p
