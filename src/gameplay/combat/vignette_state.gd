class_name VignetteState
extends RefCounted
## The strength over time of the screen-edge vignette (combat.md R9 hurt
## feedback): a short pulse when the hero takes damage and a slow pulse
## while their health is low, with one heartbeat per slow pulse. Pure logic
## advanced with real time; [HurtVignette] draws it and the player fires the
## "low_hp_heartbeat" cue on each [method take_beat].
##
## Settings: with Reduce motion there is no pulse at all (a hit shows
## nothing, low health holds a steady edge); with Reduce flashing the hurt
## pulse is weaker ([code]reduced_flash_scale[/code]) and low health holds
## steady. The heartbeat still beats: it is sound, not motion.
##
## Usage:
## [codeblock]
## var v := VignetteState.new()
## v.configure(db.balance_value("combat", "fx.vignette", {}), 1.0, false, false)
## v.hurt()
## v.set_low(true)
## var strength: float = v.advance(delta)   # 0..1 alpha at the screen edge
## if v.take_beat(): play_cue(&"low_hp_heartbeat")
## [/codeblock]

var hurt_s: float = 0.35
var hurt_alpha: float = 0.75
var low_alpha_min: float = 0.3
var low_alpha_max: float = 0.6
## Slow pulses (and heartbeats) per second: balance.ui.low_hp_pulse_hz, the
## HUD heart's own rate, so the two beat together.
var pulse_hz: float = 1.0
var alpha_steps: int = 8
var reduced_flash_scale: float = 0.5
var reduce_motion: bool = false
var reduce_flashing: bool = false

var _hurt_left: float = 0.0
var _low: bool = false
var _phase: float = 0.0
var _beat: bool = false
var _strength: float = 0.0


## Reads [param cfg] (balance.combat.fx.vignette), the pulse rate and the
## two accessibility flags.
func configure(cfg: Dictionary, p_pulse_hz: float, p_reduce_motion: bool, p_reduce_flashing: bool) -> void:
	hurt_s = float(cfg.get("hurt_s", hurt_s))
	hurt_alpha = float(cfg.get("hurt_alpha", hurt_alpha))
	low_alpha_min = float(cfg.get("low_alpha_min", low_alpha_min))
	low_alpha_max = float(cfg.get("low_alpha_max", low_alpha_max))
	alpha_steps = int(cfg.get("alpha_steps", alpha_steps))
	reduced_flash_scale = float(cfg.get("reduced_flash_scale", reduced_flash_scale))
	pulse_hz = maxf(p_pulse_hz, 0.01)
	reduce_motion = p_reduce_motion
	reduce_flashing = p_reduce_flashing
	if reduce_motion:
		_hurt_left = 0.0


## The hero took damage: starts the short pulse (nothing with Reduce motion).
func hurt() -> void:
	if reduce_motion or hurt_s <= 0.0:
		return
	_hurt_left = hurt_s


## Turns the low-health pulse on or off. Turning it on beats at once;
## turning it off stops the pulse and the heartbeat at once.
func set_low(low: bool) -> void:
	if low == _low:
		return
	_low = low
	_phase = 0.0
	_beat = low


## True while the low-health pulse runs.
func is_low() -> bool:
	return _low


## Stops everything at once (death, room exit).
func clear() -> void:
	_hurt_left = 0.0
	_low = false
	_phase = 0.0
	_beat = false
	_strength = 0.0


## Advances [param dt] real seconds and returns the edge opacity, 0 to 1,
## stepped to [member alpha_steps] levels.
func advance(dt: float) -> float:
	var d: float = maxf(dt, 0.0)
	_hurt_left = maxf(0.0, _hurt_left - d)
	if _low:
		_phase += d * pulse_hz
		if _phase >= 1.0:
			_phase = fmod(_phase, 1.0)
			_beat = true
	_strength = stepped(maxf(hurt_strength(), low_strength()), alpha_steps)
	return _strength


## The opacity after the last [method advance].
func strength() -> float:
	return _strength


## True when the hurt pulse is the stronger part (it draws in its own colour).
func hurt_leads() -> bool:
	return hurt_strength() > low_strength()


## True once per slow pulse while health is low (the heartbeat); reading it
## clears it.
func take_beat() -> bool:
	var b: bool = _beat and _low
	_beat = false
	return b


## The hurt pulse's share right now: full at the hit, falling to nothing.
func hurt_strength() -> float:
	if _hurt_left <= 0.0 or hurt_s <= 0.0:
		return 0.0
	var k: float = _hurt_left / hurt_s
	return hurt_alpha * k * k * (reduced_flash_scale if reduce_flashing else 1.0)


## The low-health share right now: strongest on the beat, easing to the
## floor between beats; a steady middle value with Reduce motion or Reduce
## flashing.
func low_strength() -> float:
	if not _low:
		return 0.0
	if reduce_motion or reduce_flashing:
		return (low_alpha_min + low_alpha_max) * 0.5
	return lerpf(low_alpha_min, low_alpha_max, 0.5 + 0.5 * cos(_phase * TAU))


## [param a] rounded to one of [param steps] levels (pixel-stepped fades).
static func stepped(a: float, steps: int) -> float:
	var n: int = maxi(steps, 1)
	return clampf(roundf(a * float(n)) / float(n), 0.0, 1.0)


## Opacity of the vignette mask at a point given as distance from the
## screen centre, each axis 0 (centre) to 1 (edge): nothing inside
## [param inner], rising to 1 at the edge and in the corners, in
## [param bands] flat steps. [param dither] (0 to 1, from an ordered
## pattern) breaks each step's edge into a checker.
static func mask_alpha(nx: float, ny: float, inner: float, bands: int, dither: float = 0.5) -> float:
	var r: float = pow(pow(absf(nx), 4.0) + pow(absf(ny), 4.0), 0.25)
	var a: float = clampf((r - inner) / maxf(1.0 - inner, 0.001), 0.0, 1.0)
	var n: int = maxi(bands, 1)
	return clampf(floorf(a * a * float(n) + clampf(dither, 0.0, 0.999)) / float(n), 0.0, 1.0)
