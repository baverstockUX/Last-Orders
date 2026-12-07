class_name MomentTimeline
extends RefCounted
## The clock of one staged moment (last kill, player death, level-up, boss
## entrance): named beats at fixed real-time offsets, a time-scale curve for
## the freeze and slow motion, and a skip rule. Pure logic: the room's
## [RoomMoments] node advances it with real frame time and acts on the beats
## it returns, so every moment can be unit tested without a scene.
##
## Usage:
## [codeblock]
## var tl := MomentTimeline.new(2.0)
## tl.add_time(0.1, 0.0).add_time(0.3, 0.25)      # freeze, then quarter speed
## tl.add_beat(0.0, &"cue").add_beat(0.5, &"card")
## for beat: StringName in tl.advance(delta):
##     handle(beat)
## clock.time_scale = tl.time_scale()
## [/codeblock]

## Total length in real seconds; the moment is done once this has passed.
var length_s: float = 0.0
## Earliest real time at which [method skip] is honoured.
var skip_after_s: float = 0.0
## Where a skip jumps to (negative: the end). A boss entrance jumps to its
## "bars out" beat so the bars still slide away.
var skip_to_s: float = -1.0

var _beats: Array[Dictionary] = []
var _curve: Array[Dictionary] = []
var _t: float = 0.0
var _next: int = 0
var _skipped: bool = false


func _init(p_length_s: float = 0.0) -> void:
	length_s = maxf(p_length_s, 0.0)


## Adds beat [param id] at [param at_s] real seconds (clamped into the
## moment). Returns self for chaining.
func add_beat(at_s: float, id: StringName) -> MomentTimeline:
	var at: float = clampf(at_s, 0.0, length_s)
	var i: int = _beats.size()
	while i > 0 and float(_beats[i - 1]["at"]) > at:
		i -= 1
	_beats.insert(i, {"at": at, "id": id})
	return self


## Appends a time-scale segment: the world runs at [param scale] for the next
## [param for_s] real seconds. Segments with no length are dropped; after
## the last segment the scale is 1. Returns self for chaining.
func add_time(for_s: float, scale: float) -> MomentTimeline:
	if for_s > 0.0:
		_curve.append({"for_s": for_s, "scale": clampf(scale, 0.0, 1.0)})
	return self


## Advances by [param real_dt] seconds and returns the beats reached, in
## order. The first call returns the beats at 0 even with a zero delta.
func advance(real_dt: float) -> Array[StringName]:
	_t = minf(_t + maxf(real_dt, 0.0), length_s)
	return _collect()


## True when a skip would do something now.
func can_skip() -> bool:
	return not _skipped and not is_done() and _t >= skip_after_s and _t < _skip_target()


## Jumps to the skip target and returns the beats passed over (they still
## fire, so nothing the moment promises is lost). Empty when not allowed.
func skip() -> Array[StringName]:
	var none: Array[StringName] = []
	if not can_skip():
		return none
	_skipped = true
	_t = _skip_target()
	return _collect()


## True once a skip was taken.
func was_skipped() -> bool:
	return _skipped


## Real seconds since the start.
func elapsed() -> float:
	return _t


## True once the whole length has passed.
func is_done() -> bool:
	return _t >= length_s


## The world time scale now: 0 during a freeze, a fraction during slow
## motion, 1 otherwise (and always 1 once done).
func time_scale() -> float:
	if is_done():
		return 1.0
	var end: float = 0.0
	for seg: Dictionary in _curve:
		end += float(seg["for_s"])
		if _t < end:
			return float(seg["scale"])
	return 1.0


## Real seconds the time-scale curve covers (freeze plus slow motion).
func curve_length() -> float:
	var total: float = 0.0
	for seg: Dictionary in _curve:
		total += float(seg["for_s"])
	return total


## 0 to 1: how far [method elapsed] is through the window that starts at
## [param from_s] and lasts [param for_s] (1 at once when it has no length).
func progress(from_s: float, for_s: float) -> float:
	if _t < from_s:
		return 0.0
	if for_s <= 0.0:
		return 1.0
	return clampf((_t - from_s) / for_s, 0.0, 1.0)


func _skip_target() -> float:
	return length_s if skip_to_s < 0.0 else minf(skip_to_s, length_s)


func _collect() -> Array[StringName]:
	var out: Array[StringName] = []
	while _next < _beats.size() and float(_beats[_next]["at"]) <= _t:
		out.append(_beats[_next]["id"])
		_next += 1
	return out
