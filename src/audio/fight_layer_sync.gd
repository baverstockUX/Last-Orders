class_name FightLayerSync
extends RefCounted
## Keeps a fight layer voice in step with its music voice (pure state, no
## nodes). Both are started in the same frame from the same place, and both
## files have the same length and loop point, so they normally stay together
## sample for sample. This class is the safety net for the times they do
## not (the mixer ran between the two starts, a stream hitched): it compares
## the two playback positions and, when they stay apart by more than
## [member tolerance_s], asks for the layer to be started again where the
## music is. The layer is muted for [member mute_s] around a restart.
##
## A difference near a whole loop (one voice has just looped, the other is
## about to) is not an error and is skipped. A restart that lands off again
## teaches the start lead, like [MusicLoop]'s splice.
##
## Not used on the web build: its position reports are too late to compare
## ([VoiceClock]); there every loop splice restarts both voices together.
##
## Usage:
## [codeblock]
## var sync := FightLayerSync.new(balance_audio.get("fight_layer", {}))
## var to: float = sync.step(delta, music.get_playback_position(), layer.get_playback_position(), loop_s)
## if to >= 0.0:
##     layer.play(to)
## layer.volume_db = level_db + linear_to_db(maxf(sync.gain(), 0.0001))
## [/codeblock]

## [method step] result: leave the layer alone.
const NONE: float = -1.0

## Largest difference (seconds) left as it is.
var tolerance_s: float = 0.004
## Checks in a row that must see the difference before a restart.
var confirm: int = 3
## Seconds between two restarts at the least.
var cooldown_s: float = 0.5
## Seconds the layer stays muted after a restart.
var mute_s: float = 0.1
## Seconds the layer takes to come back after the mute.
var unmute_s: float = 0.05
## Bounds of the learnt start lead, seconds.
var lead_bounds := Vector2(-0.1, 0.1)

var _seen: int = 0
var _cooldown: float = 0.0
var _mute_left: float = 0.0
var _gain: float = 1.0
var _lead: float = 0.0
var _last_error: float = 0.0
var _restarts: int = 0
var _checking_restart: bool = false


## [param cfg] is balance.audio.fight_layer (sync_tolerance_s,
## sync_confirm, sync_cooldown_s, sync_mute_s, sync_unmute_s).
func _init(cfg: Dictionary = {}) -> void:
	tolerance_s = maxf(0.0, _num(cfg, "sync_tolerance_s", tolerance_s))
	confirm = maxi(1, int(_num(cfg, "sync_confirm", float(confirm))))
	cooldown_s = maxf(0.0, _num(cfg, "sync_cooldown_s", cooldown_s))
	mute_s = maxf(0.0, _num(cfg, "sync_mute_s", mute_s))
	unmute_s = maxf(0.0, _num(cfg, "sync_unmute_s", unmute_s))


## Forgets everything but the learnt lead (both voices were just started
## together).
func restart() -> void:
	_seen = 0
	_cooldown = 0.0
	_mute_left = 0.0
	_gain = 1.0
	_last_error = 0.0
	_checking_restart = false


## Advances by [param delta] seconds with the two voices' positions in their
## files; [param loop_s] is the loop's length (file length minus
## loop_offset). Returns where to start the layer again (seconds), or
## [constant NONE].
func step(delta: float, music_pos: float, layer_pos: float, loop_s: float) -> float:
	if _mute_left > 0.0:
		_mute_left = maxf(0.0, _mute_left - delta)
		_gain = 0.0
	else:
		_gain = 1.0 if unmute_s <= 0.0 else minf(1.0, _gain + delta / unmute_s)
	_cooldown = maxf(0.0, _cooldown - delta)
	var err: float = layer_pos - music_pos
	if loop_s > 0.0 and absf(absf(err) - loop_s) <= maxf(0.25, tolerance_s):
		# One voice has looped and the other has not yet: look again next time.
		return NONE
	_last_error = err
	if absf(err) <= tolerance_s:
		_seen = 0
		_checking_restart = false
		return NONE
	if _cooldown > 0.0:
		return NONE
	_seen += 1
	if _seen < confirm:
		return NONE
	if _checking_restart:
		# The last restart landed off by err with this lead: correct the lead.
		_lead = clampf(_lead - err, lead_bounds.x, lead_bounds.y)
	_seen = 0
	_cooldown = cooldown_s
	_mute_left = mute_s
	_gain = 0.0
	_restarts += 1
	_checking_restart = true
	return maxf(0.0, music_pos + _lead)


## The layer's gain from the mute around a restart (0 to 1).
func gain() -> float:
	return _gain


## The last difference seen, layer minus music, seconds.
func last_error_s() -> float:
	return _last_error


## Restarts asked for so far.
func restarts() -> int:
	return _restarts


## The start lead in use, seconds.
func learned_lead_s() -> float:
	return _lead


static func _num(d: Dictionary, key: String, fallback: float) -> float:
	var v: Variant = d.get(key, fallback)
	return float(v) if (v is float or v is int) else fallback
