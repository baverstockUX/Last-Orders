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
## WIND: rim [member TellStyle.rim_px] wide in the threat colour.
## IMMINENT: rim [member TellStyle.imminent_rim_px] wide, pulsing to Candle
## at [member TellStyle.pulse_hz] (steady under Reduce flashing). A tell that
## outlasts its length stays IMMINENT until the release arrives.

enum Phase { IDLE, WIND, IMMINENT }

const CANDLE: Color = Color("#F4EDE1")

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
	phase = Phase.IMMINENT if length_s - t <= _style.imminent_s(length_s) else Phase.WIND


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


## True on the bright beat of the imminent pulse (never under Reduce
## flashing, never while winding up).
func pulse_on() -> bool:
	if phase != Phase.IMMINENT or _style.reduce_flashing or _style.pulse_hz <= 0.0:
		return false
	return fmod(t * _style.pulse_hz, 1.0) >= 0.5


## The rim colour now (transparent when idle).
func colour() -> Color:
	if phase == Phase.IDLE:
		return Color(0, 0, 0, 0)
	return CANDLE if pulse_on() else _style.colour(threat)
