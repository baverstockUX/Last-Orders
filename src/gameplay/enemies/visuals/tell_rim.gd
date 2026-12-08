class_name TellRim
extends RefCounted
## The rim state machine of one enemy's tell (scorecard lane
## room-readability). It follows the actual telegraph: it starts when the
## tell starts with the tell's real length (after any assist multiplier the
## brain applied), and it ends when the attack is released or cancelled,
## whatever the number said. So a longer Gentle Nights tell keeps its rim
## for the whole longer wind-up, and an interrupted tell drops it at once.
##
## [codeblock]
## IDLE --begin(tell_s)--> WIND --(left <= imminent_s)--> IMMINENT
##   ^                      |                                |
##   +------- end() --------+------------- end() ------------+
## [/codeblock]
## WIND: rim [member TellStyle.rim_px] wide in Ember red, pulsing slowly to
## [member TellStyle.pulse_colour] (Flame) at [member TellStyle.wind_pulse_hz].
## IMMINENT: rim [member TellStyle.imminent_rim_px] wide, pulsing faster at
## [member TellStyle.pulse_hz]. Both are steady Ember red under Reduce
## flashing (the width still changes). Never Candle or Spark: those are the
## player's and the crit's (art round 2). A tell that outlasts its length
## stays IMMINENT until the release arrives.

enum Phase { IDLE, WIND, IMMINENT }

var phase: Phase = Phase.IDLE
## Seconds since the tell began, and its length.
var t: float = 0.0
var length_s: float = 0.0
var threat: StringName = TellStyle.MELEE
var _style: TellStyle


func _init(style: TellStyle = null) -> void:
	_style = style if style != null else TellStyle.new()


## Starts a tell of [param tell_s] seconds of threat type [param p_threat].
func begin(tell_s: float, p_threat: StringName) -> void:
	threat = p_threat
	length_s = maxf(tell_s, 0.0)
	t = 0.0
	phase = Phase.WIND
	_update_phase()


## The tell ended (released or cancelled).
func end() -> void:
	phase = Phase.IDLE
	t = 0.0


## Advances [param delta] world seconds (0 in a hit-stop: the rim holds).
func tick(delta: float) -> void:
	if phase == Phase.IDLE:
		return
	t += maxf(delta, 0.0)
	_update_phase()


func _update_phase() -> void:
	if phase == Phase.IDLE:
		return
	phase = Phase.IMMINENT if seen_length() - t <= imminent_span() + 0.000001 else Phase.WIND


## Art round 6 ([lane:combat]): the tell's length as it shows on screen:
## its nominal length plus [member TellStyle.release_lag_s].
func seen_length() -> float:
	return length_s + _style.release_lag_s


## Art round 6 ([lane:combat]): seconds of this tell that are imminent,
## a whole odd number of beats ([method TellStyle.imminent_span_s]) of the
## length it shows for.
func imminent_span() -> float:
	return _style.imminent_span_s(seen_length())


## True while a tell is showing.
func is_active() -> bool:
	return phase != Phase.IDLE


## 0 to 1: how much of the tell has passed.
func progress() -> float:
	return clampf(t / length_s, 0.0, 1.0) if length_s > 0.0 else 1.0


## Rim width in art pixels (0 when idle).
func width_px() -> int:
	match phase:
		Phase.WIND:
			return _style.rim_px
		Phase.IMMINENT:
			return _style.imminent_rim_px
	return 0


## The pulse rate now: [member TellStyle.wind_pulse_hz] while winding up,
## [member TellStyle.pulse_hz] when imminent, 0 when idle.
func pulse_hz() -> float:
	match phase:
		Phase.WIND:
			return _style.wind_pulse_hz
		Phase.IMMINENT:
			return _style.pulse_hz
	return 0.0


## Share of each pulse period spent on the light beat: a short blink while
## winding up (Ember red dominates), half and half when imminent.
const WIND_DUTY: float = 0.25
const IMMINENT_DUTY: float = 0.5


## True on the light beat of the pulse (never under Reduce flashing).
func pulse_on() -> bool:
	var hz: float = pulse_hz()
	if phase == Phase.IDLE or _style.reduce_flashing or hz <= 0.0:
		return false
	if phase == Phase.IMMINENT:
		# Art round 6: beats counted from the imminent start, light first,
		# so each beat is the same whole number of frames.
		var beat: float = _style.beat_s()
		var into: float = t - (seen_length() - imminent_span())
		return posmod(int(floorf(into / beat + 0.0001)), 2) == 0
	return fmod(t * hz, 1.0) >= 1.0 - WIND_DUTY


## The rim colour now: Ember red, Flame on the light beat (transparent
## when idle).
func colour() -> Color:
	if phase == Phase.IDLE:
		return Color(0, 0, 0, 0)
	return _style.pulse_colour if pulse_on() else _style.colour(threat)
