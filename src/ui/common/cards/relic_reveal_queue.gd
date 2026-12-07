class_name RelicRevealQueue
extends RefCounted
## The order and timing of relic reveals (pure logic, unit tested;
## [RelicRevealLayer] draws it): each new relic rises large at the screen
## centre, holds until confirm or [member hold_s], flies to the relic tray
## and lands with a pulse; relics that arrive together wait their turn.
## Confirm during the rise or the hold sends the relic on its way; confirm
## during the flight lands it at once. With Reduce motion the relic fades
## in, holds, and fades out (no rise and no flight).
## [codeblock]
## var q := RelicRevealQueue.from_config(db.balance_value("ui", "relic_reveal", {}), reduced)
## q.push("weighted_die")
## for phase in q.advance(delta):
##     if phase == RelicRevealQueue.Phase.LAND: tray.pulse(q.current())
## [/codeblock]

## What the reveal on show is doing. IDLE: nothing is queued.
enum Phase { IDLE, RISE, HOLD, FLY, LAND }

## Seconds the icon takes to rise into place.
var rise_s: float = 0.22
## Seconds it holds before leaving by itself.
var hold_s: float = 1.6
## Seconds of the flight to the tray.
var fly_s: float = 0.32
## Seconds of the landing pulse.
var land_s: float = 0.16
## Reduce motion: seconds of the fade in and of the fade out.
var reduced_fade_s: float = 0.15
## Reduce motion: fades replace the rise and the flight.
var reduced: bool = false

var _ids: PackedStringArray = []
var _phase: Phase = Phase.IDLE
var _t: float = 0.0


## A queue tuned by [param cfg] (data/balance/ui.json ui.relic_reveal),
## with [param reduced_motion]. Missing or out-of-range keys keep the defaults.
static func from_config(cfg: Dictionary, reduced_motion: bool) -> RelicRevealQueue:
	var q := RelicRevealQueue.new()
	q.rise_s = clampf(float(cfg.get("rise_s", q.rise_s)), 0.01, 2.0)
	q.hold_s = clampf(float(cfg.get("hold_s", q.hold_s)), 0.1, 10.0)
	q.fly_s = clampf(float(cfg.get("fly_s", q.fly_s)), 0.01, 2.0)
	q.land_s = clampf(float(cfg.get("land_s", q.land_s)), 0.0, 1.0)
	q.reduced_fade_s = clampf(float(cfg.get("reduced_fade_s", q.reduced_fade_s)), 0.01, 1.0)
	q.reduced = reduced_motion
	return q


## Queues relic [param id]. False when it is empty or already queued.
func push(id: String) -> bool:
	if id.is_empty() or _ids.has(id):
		return false
	_ids.append(id)
	if _phase == Phase.IDLE:
		_phase = Phase.RISE
		_t = 0.0
	return true


## The relic on show, or "".
func current() -> String:
	return _ids[0] if not _ids.is_empty() else ""


## Every relic on show or waiting, in order.
func ids() -> PackedStringArray:
	return _ids.duplicate()


## How many relics are on show or waiting.
func size() -> int:
	return _ids.size()


## True when relic [param id] is on show or waiting.
func has(id: String) -> bool:
	return _ids.has(id)


## True when nothing is on show.
func is_idle() -> bool:
	return _phase == Phase.IDLE


## The phase of the reveal on show.
func phase() -> Phase:
	return _phase


## Progress 0..1 through the current phase (0 when idle).
func phase_u() -> float:
	if _phase == Phase.IDLE:
		return 0.0
	var span: float = _length(_phase)
	return 1.0 if span <= 0.0 else clampf(_t / span, 0.0, 1.0)


## Advances by [param delta] seconds. Returns the phases entered during the
## step, in order: LAND means the relic on show reached the tray; a RISE or
## IDLE after it means that relic is finished (see [method current]).
func advance(delta: float) -> Array[Phase]:
	var entered: Array[Phase] = []
	if _phase == Phase.IDLE:
		return entered
	_t += maxf(delta, 0.0)
	while _phase != Phase.IDLE and _t >= _length(_phase):
		_t -= _length(_phase)
		_step(entered)
	return entered


## Confirm: sends a rising or held relic on its way, or lands a flying one
## at once. Returns the phases entered, as [method advance] does.
func confirm() -> Array[Phase]:
	var entered: Array[Phase] = []
	match _phase:
		Phase.RISE, Phase.HOLD:
			_phase = Phase.FLY
			_t = 0.0
			entered.append(Phase.FLY)
		Phase.FLY:
			_phase = Phase.LAND
			_t = 0.0
			entered.append(Phase.LAND)
			if _length(Phase.LAND) <= 0.0:
				_step(entered)
	return entered


## Drops everything (the scene is going away).
func clear() -> void:
	_ids.clear()
	_phase = Phase.IDLE
	_t = 0.0


## Seconds one reveal takes when nobody presses confirm.
func total_s() -> float:
	return _length(Phase.RISE) + hold_s + _length(Phase.FLY) + _length(Phase.LAND)


func _step(entered: Array[Phase]) -> void:
	match _phase:
		Phase.RISE:
			_phase = Phase.HOLD
		Phase.HOLD:
			_phase = Phase.FLY
		Phase.FLY:
			_phase = Phase.LAND
		Phase.LAND:
			_ids.remove_at(0)
			_phase = Phase.IDLE if _ids.is_empty() else Phase.RISE
			if _phase == Phase.IDLE:
				_t = 0.0
	entered.append(_phase)


func _length(p: Phase) -> float:
	match p:
		Phase.RISE:
			return reduced_fade_s if reduced else rise_s
		Phase.HOLD:
			return hold_s
		Phase.FLY:
			return reduced_fade_s if reduced else fly_s
		Phase.LAND:
			return 0.0 if reduced else land_s
	return 0.0
