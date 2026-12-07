class_name MusicLoop
extends RefCounted
## Seamless music loops and song changes on two voices (pure state, no
## nodes). [code]AudioDirector[/code] and [PositionalMusic] each own a pair
## of players and do what this class asks.
##
## Every music file is built by [code]tools/audio/music_loops.py[/code] with a
## [i]twin[/i]: its last [member twin_s] seconds are the same audio as the
## [member twin_s] seconds before its loop_offset (the musical join is baked
## into the file just before them). So a voice at [code]length - twin_s + t[/code]
## and a voice at [code]loop_offset - twin_s + t[/code] sound the same, and a
## loop can be handed from one voice to the other anywhere inside the twin.
##
## Why by hand: Godot 4.7's web build plays music as Web Audio samples,
## ignores loop_offset and restarts a looping sample only after its "ended"
## event, which leaves a gap of 1 to 11 ms. There ([member manage_self] true)
## each loop is spliced: when the playing voice reaches its twin, the other
## voice starts on the same audio, runs silent for [member settle_s] while
## its alignment is measured (restarted when off by more than
## [member tolerance_s], at most [member tries] times; each measurement
## also updates the start lead, so a steady start latency is learnt and the
## next splice starts in line), then a
## [member splice_s] linear crossfade hands over (the two voices carry the
## same audio, so a linear fade keeps the level) and the first voice, now
## silent, stops [member drain_s] later (and two steps later at the least):
## a 2D player applies a volume change only at its next physics step, so a
## voice stopped in the step that silenced it would leave the new voice
## unheard for a frame. A restart is skipped when another check, the fade
## and one more step would not fit in the twin at the current frame time.
## On desktop the engine's own loop (with loop_offset) is already seamless.
##
## Song changes always splice. At the start of each pass of a song that has
## exits, [member chooser] names the next song (the same one to stay). A
## different song leaves at its exit ([code]at_s[/code] in the song's file)
## into the transition cue ([code]via[/code], whose first twin_s seconds are
## the old song's audio there), and the transition hands over at its own end
## twin to the new song at loop_offset - twin_s. A song started past its exit
## (or a window missed after a hitch) loops once more and chooses again.
##
## The streams keep their loop flag, so if the game stops running (a hidden
## browser tab) the engine's own loop carries on; a voice that jumped back is
## taken as a new pass.
##
## Commands returned by [method start], [method step] and [method stop]:
## [codeblock]
## {"op": "play", "slot": 0, "cue": &"music_act1", "from_s": 0.0}  # (re)start a voice there
## {"op": "stop", "slot": 1}
## {"op": "prepare", "cue": &"music_tavern_2"}  # load it now; it plays within the pass
## [/codeblock]
##
## Usage:
## [codeblock]
## var ml := MusicLoop.new(balance_audio.get("music_loop", {}), info)  # info(cue) -> {"length_s", "loop_offset_s", "loop"}
## ml.manage_self = MusicLoop.manages(str(balance_audio["music_loop"]["managed"]), OS.has_feature("web"))
## run(ml.start(&"music_act1"))
## # every frame:
## run(ml.step(delta, [a.get_playback_position(), b.get_playback_position()], [a.playing, b.playing]))
## a.volume_db = level_db + linear_to_db(maxf(ml.gain(0), 0.0001))
## [/codeblock]

## States.
const IDLE: int = 0
const PLAY: int = 1
const SETTLE: int = 2
const FADE: int = 3
## Seconds kept free at the end of a twin (the fade must finish inside it).
const MARGIN_S: float = 0.05
## Steps the old voice runs on silent after the crossfade, at the least.
const DRAIN_STEPS: int = 2

## Seconds of identical audio at both ends of each loop (must match the build).
var twin_s: float = 1.0
## Crossfade between the two voices, seconds.
var splice_s: float = 0.03
## How long a new voice runs silent before its alignment is measured.
var settle_s: float = 0.12
## Largest alignment error (seconds) left as it is.
var tolerance_s: float = 0.006
## Restarts allowed to fix the alignment.
var tries: int = 2
## How long the old voice runs on silent after the crossfade, seconds.
var drain_s: float = 0.2
## A new voice starts this much further on, for the start latency (the
## first guess; see [method learned_lead_s]).
var lead_s: float = 0.0
## Bounds of the learnt start lead, seconds.
var lead_bounds := Vector2(-0.1, 0.3)
## True when loops are spliced here rather than by the engine.
var manage_self: bool = false
## Names the next song at each pass of a song with exits:
## [code]func(cue: StringName) -> StringName[/code]. Unset: songs stay.
var chooser: Callable = Callable()

var _info: Callable
var _exits: Dictionary = {}
var _then: Dictionary = {}
var _state: int = IDLE
var _active: int = 0
var _cue: Array[StringName] = [&"", &""]
var _gain: Array[float] = [0.0, 0.0]
var _plan: Dictionary = {}
var _timer: float = 0.0
var _tries_left: int = 0
var _fade: float = 0.0
var _last_pos: float = 0.0
var _passes: int = 0
var _lead: float = 0.0
var _start_lead: float = 0.0
var _drain_slot: int = -1
var _drain_left: float = 0.0
var _drain_steps: int = 0


## [param cfg] is balance.audio.music_loop (twin_s, splice_s, settle_s,
## align_tolerance_s, realign_tries, lead_s, drain_s, exits, then).
## [param track_info] returns a cue's
## [code]{"length_s": float, "loop_offset_s": float, "loop": bool}[/code].
func _init(cfg: Dictionary = {}, track_info: Callable = Callable()) -> void:
	_info = track_info
	twin_s = maxf(0.05, _num(cfg, "twin_s", twin_s))
	splice_s = maxf(0.0, _num(cfg, "splice_s", splice_s))
	settle_s = maxf(0.0, _num(cfg, "settle_s", settle_s))
	tolerance_s = maxf(0.0, _num(cfg, "align_tolerance_s", tolerance_s))
	tries = maxi(0, int(_num(cfg, "realign_tries", float(tries))))
	lead_s = _num(cfg, "lead_s", lead_s)
	drain_s = maxf(0.0, _num(cfg, "drain_s", drain_s))
	_lead = lead_s
	_exits = cfg.get("exits", {}) if cfg.get("exits") is Dictionary else {}
	_then = cfg.get("then", {}) if cfg.get("then") is Dictionary else {}


## Whether loops are spliced by hand for [param mode] ("web", "always" or
## "never") on a web build ([param is_web]) or not.
static func manages(mode: String, is_web: bool) -> bool:
	match mode:
		"always":
			return true
		"never":
			return false
	return is_web


## A stream's facts in the form [code]track_info[/code] returns: its length,
## its loop_offset (0 when the stream type has none) and [param loop]. A
## null stream gives a length of 0 (nothing is spliced).
static func stream_info(s: AudioStream, loop: bool) -> Dictionary:
	if s == null:
		return {"length_s": 0.0, "loop_offset_s": 0.0, "loop": loop}
	var off: float = float(s.get(&"loop_offset")) if "loop_offset" in s else 0.0
	return {"length_s": s.get_length(), "loop_offset_s": off, "loop": loop}


## Starts [param cue] on voice 0 at [param from_s] seconds (any other voice
## stops) and plans its first pass.
func start(cue: StringName, from_s: float = 0.0) -> Array[Dictionary]:
	var cmds: Array[Dictionary] = []
	for slot: int in 2:
		if _cue[slot] != &"":
			cmds.append({"op": "stop", "slot": slot})
	_cue = [cue, &""]
	_gain = [1.0, 0.0]
	_active = 0
	_state = PLAY
	_passes = 0
	_drain_slot = -1
	_last_pos = from_s
	cmds.append({"op": "play", "slot": 0, "cue": cue, "from_s": from_s})
	_plan_pass(from_s, cmds)
	return cmds


## Stops both voices.
func stop() -> Array[Dictionary]:
	var cmds: Array[Dictionary] = []
	for slot: int in 2:
		if _cue[slot] != &"":
			cmds.append({"op": "stop", "slot": slot})
	_cue = [&"", &""]
	_gain = [0.0, 0.0]
	_state = IDLE
	_plan = {}
	_drain_slot = -1
	return cmds


## Advances by [param delta] seconds. [param pos] holds each voice's playback
## position in seconds and [param playing] whether it plays.
func step(delta: float, pos: Array, playing: Array) -> Array[Dictionary]:
	var cmds: Array[Dictionary] = []
	if _state == IDLE:
		return cmds
	_step_drain(delta, cmds)
	var a: int = _active
	var b: int = 1 - a
	var p: float = float(pos[a])
	match _state:
		PLAY:
			if not bool(playing[a]):
				_recover(cmds)
				return cmds
			if p + 0.5 * _length(_cue[a]) < _last_pos:
				# The engine looped (or restarted) the voice: a new pass.
				_last_pos = p
				_plan_pass(p, cmds)
				return cmds
			_last_pos = p
			if _plan.is_empty() or p < float(_plan["at"]):
				return cmds
			if p > float(_plan["at"]) + window_s():
				_plan_self(p, cmds)
				return cmds
			_begin(p, cmds)
		SETTLE:
			_last_pos = p
			if not bool(playing[b]):
				_cue[b] = &""
				_plan = {}
				_state = PLAY
				return cmds
			_timer += delta
			if _timer < settle_s:
				return cmds
			var into: float = p - float(_plan["at"])
			var err: float = (float(pos[b]) - float(_plan["to"])) - into
			# A voice started with lead L that is err ahead had a latency of L - err.
			_lead = clampf(_start_lead - err, lead_bounds.x, lead_bounds.y)
			# Restart only if another check, the fade and a step for the new
			# volumes still fit in the twin at this frame rate.
			var room: float = maxf(settle_s, delta) + maxf(splice_s, delta) + delta
			if absf(err) > tolerance_s and _tries_left > 0 and into + room < twin_s - MARGIN_S:
				_tries_left -= 1
				_timer = 0.0
				_start_lead = _lead
				cmds.append({"op": "play", "slot": b, "cue": _cue[b], "from_s": float(_plan["to"]) + into + _lead})
				return cmds
			_state = FADE
			_fade = 0.0
		FADE:
			_last_pos = p
			_fade = 1.0 if splice_s <= 0.0 else minf(1.0, _fade + delta / splice_s)
			_gain[a] = 1.0 - _fade
			_gain[b] = _fade
			if _fade >= 1.0:
				_gain[a] = 0.0
				if drain_s > 0.0:
					_drain_slot = a
					_drain_left = drain_s
					_drain_steps = DRAIN_STEPS
				else:
					cmds.append({"op": "stop", "slot": a})
					_cue[a] = &""
				_active = b
				_state = PLAY
				_passes += 1
				_last_pos = float(pos[b])
				_plan_pass(_last_pos, cmds)
	return cmds


## How long after a splice point a late start is still taken (seconds).
func window_s() -> float:
	return maxf(0.0, twin_s - settle_s - splice_s - MARGIN_S)


## Linear gain of voice [param slot] (0 silent, 1 full).
func gain(slot: int) -> float:
	return _gain[slot]


## The voice that carries the music now.
func active_slot() -> int:
	return _active


## The cue on the voice that carries the music now (&"" when idle).
func active_cue() -> StringName:
	return _cue[_active] if _state != IDLE else &""


## The cue on voice [param slot] (&"" when it is free).
func cue_on(slot: int) -> StringName:
	return _cue[slot]


## True while a second voice is starting or fading in.
func is_splicing() -> bool:
	return _state == SETTLE or _state == FADE


## The current state ([constant IDLE], [constant PLAY], [constant SETTLE], [constant FADE]).
func state() -> int:
	return _state


## The next splice: [code]{"at": seconds into the playing file, "cue": the
## cue that takes over, "to": where it takes over}[/code], or empty when the
## engine's loop (or nothing) comes next.
func plan() -> Dictionary:
	return _plan


## Splices completed since [method start].
func passes() -> int:
	return _passes


## The start lead in use now: [member lead_s] at first, then what the
## alignment checks measured.
func learned_lead_s() -> float:
	return _lead


func _begin(p: float, cmds: Array[Dictionary]) -> void:
	var b: int = 1 - _active
	# A voice still draining is simply started again.
	_drain_slot = -1
	_cue[b] = StringName(_plan["cue"])
	_gain[b] = 0.0
	_timer = 0.0
	_tries_left = tries
	_state = SETTLE
	_start_lead = _lead
	cmds.append({"op": "play", "slot": b, "cue": _cue[b], "from_s": float(_plan["to"]) + (p - float(_plan["at"])) + _lead})


# Stops the old voice once its drain has run out.
func _step_drain(delta: float, cmds: Array[Dictionary]) -> void:
	if _drain_slot < 0:
		return
	_drain_left -= delta
	_drain_steps -= 1
	if _drain_left > 0.0 or _drain_steps > 0:
		return
	cmds.append({"op": "stop", "slot": _drain_slot})
	_cue[_drain_slot] = &""
	_drain_slot = -1


# Plans the pass that starts now, at [param p] seconds into the active cue.
func _plan_pass(p: float, cmds: Array[Dictionary]) -> void:
	_plan = {}
	var c: StringName = _cue[_active]
	var key: String = String(c)
	if _then.has(key):
		var nxt: StringName = StringName(str(_then[key]))
		_plan = {"at": _length(c) - twin_s, "cue": nxt, "to": _offset(nxt) - twin_s}
		cmds.append({"op": "prepare", "cue": nxt})
		return
	var exits: Dictionary = _exits.get(key, {}) if _exits.get(key) is Dictionary else {}
	if not exits.is_empty() and chooser.is_valid():
		var nxt: String = str(chooser.call(c))
		if nxt != key and exits.get(nxt) is Dictionary:
			var ex: Dictionary = exits[nxt]
			var at: float = _num(ex, "at_s", -1.0)
			if at >= 0.0 and p < at:
				var via: StringName = StringName(str(ex.get("via", "")))
				_plan = {"at": at, "cue": via, "to": 0.0}
				cmds.append({"op": "prepare", "cue": via})
				cmds.append({"op": "prepare", "cue": StringName(nxt)})
				return
	_plan_self(p, cmds)


# The song loops into itself this pass (spliced here only when managed).
func _plan_self(p: float, _cmds: Array[Dictionary]) -> void:
	_plan = {}
	var c: StringName = _cue[_active]
	if not manage_self or not _loops(c):
		return
	var at: float = _length(c) - twin_s
	if at <= 0.0 or p > at + window_s():
		return
	_plan = {"at": at, "cue": c, "to": _offset(c) - twin_s}


# The active voice stopped by itself: a transition that ran out (its splice
# was missed) goes straight on to its song; anything else is left silent.
func _recover(cmds: Array[Dictionary]) -> void:
	var key: String = String(_cue[_active])
	if not _then.has(key):
		_cue[_active] = &""
		_state = IDLE
		_plan = {}
		return
	var nxt: StringName = StringName(str(_then[key]))
	var from: float = maxf(0.0, _offset(nxt))
	_cue[_active] = nxt
	_gain[_active] = 1.0
	_last_pos = from
	cmds.append({"op": "play", "slot": _active, "cue": nxt, "from_s": from})
	_plan_pass(from, cmds)


func _length(c: StringName) -> float:
	return _num(_track(c), "length_s", 0.0)


func _offset(c: StringName) -> float:
	return maxf(0.0, _num(_track(c), "loop_offset_s", 0.0))


func _loops(c: StringName) -> bool:
	return bool(_track(c).get("loop", true))


func _track(c: StringName) -> Dictionary:
	if not _info.is_valid() or c == &"":
		return {}
	var v: Variant = _info.call(c)
	return v if v is Dictionary else {}


static func _num(d: Dictionary, key: String, fallback: float) -> float:
	var v: Variant = d.get(key, fallback)
	return float(v) if (v is float or v is int) else fallback
