class_name VoiceClock
extends RefCounted
## Where a music voice is in its file, for [MusicLoop] (pure state).
##
## On desktop the engine's playback position is exact, and this returns it.
## On the web build it is not: Godot 4.7 holds a new Web Audio voice's
## reported position at its start for its first second (the position
## worklet's reset window) and reports it about [member lag_s] late from then
## on, and a voice really starts only at the end of the frame that started
## it. There ([member use_wall] true) the clock runs on the wall clock from
## the moment the voice started ([method stamp]: the end of that frame; a
## read in that same frame, before it drew, gets the start), and
## the report is only a check. A report is never ahead of the audio (it can
## only be stale, by up to seconds after a long frame), so the report plus
## [member lag_s] is a floor: a clock more than [member floor_margin_s]
## below it on two frames running moves up to it, and a clock above it
## stays. (The report counts the audio the browser has already rendered,
## which runs a little ahead of what plays; the margin keeps that out. A
## report in the first [member lag_s] after the start (or after the first
## read, when a long frame came between) is ignored, and so is one further
## on than the voice could be: the engine reuses position counters, and the
## first messages after a voice starts can still be the last voice's.) If
## the report has not moved by [member lag_s] + [member resync_s] after the
## start, the clock waits there. Once the report moves, the clock watches it
## for [member lag_s], reading at most [member resync_s] past the best floor
## seen: if that floor comes within [member resync_s] of the wall clock, a
## long frame only made the reports late and the wall clock is kept;
## otherwise the browser held the audio back (until the player's first
## click, or a slow first start) and the clock takes the floor. The clock
## moves down only when the audio itself stopped: the report did not move
## for [member resync_s] and three reads running; the clock then waits in
## the same way. An engine restart of the voice (the report jumps back) is
## followed at once.
##
## Usage:
## [codeblock]
## var clock := VoiceClock.new(OS.has_feature("web"), 1.0)
## voice.play(from); clock.start(from, now, VoiceClock.current_frame())
## # at the end of every frame (RenderingServer.frame_post_draw):
## clock.stamp(now)  # only the first stamp after start counts
## # every frame:
## var pos: float = clock.position(now, voice.get_playback_position(), VoiceClock.current_frame())
## [/codeblock]

## A report this far past the start (seconds) counts as moving.
const MOVED_S: float = 0.02
## A report further past the start than the time since play() by more than
## this (seconds) cannot be this voice's: it is ignored.
const AHEAD_S: float = 0.25
## Reads in a row with the same report before the audio counts as stopped
## (the first read after a long frame can still bring the report from
## before it).
const STILL_READS: int = 3

## True: run on the wall clock (web). False: return the engine's position.
var use_wall: bool = false
## How late a new voice's reported position runs on the web build, seconds.
var lag_s: float = 1.0
## Seconds a report may stand still before the audio counts as stopped.
var resync_s: float = 0.5
## How far below the report's floor the clock may run before it moves up.
var floor_margin_s: float = 0.05

var _start: float = 0.0
var _from: float = 0.0
var _t0: float = 0.0
var _last_rep: float = 0.0
var _moving: bool = false
var _restarted: bool = false
var _held: bool = false
var _rep_t: float = 0.0
var _start_t: float = 0.0
var _low: int = 0
var _play_from: float = 0.0
var _play_t: float = 0.0
var _unread: bool = false
var _pending: bool = false
var _active: bool = false
var _start_frame: int = -1
var _still: int = 0
var _judge_t: float = -1.0
var _best_lead: float = 0.0


## [param wall]: run on the wall clock; [param lag]: the reported lag;
## [param resync]: see [member resync_s]; [param margin]: see
## [member floor_margin_s].
func _init(wall: bool = false, lag: float = 1.0, resync: float = 0.5, margin: float = 0.05) -> void:
	use_wall = wall
	lag_s = maxf(0.0, lag)
	resync_s = maxf(0.0, resync)
	floor_margin_s = maxf(0.0, margin)


## A clock tuned by [param cfg] ([code]balance.audio.music_loop[/code]:
## web_position_lag_s, web_resync_s, web_floor_margin_s) that runs on the
## wall clock when [param wall] is true (pass [code]OS.has_feature("web")[/code]).
static func from_config(cfg: Dictionary, wall: bool) -> VoiceClock:
	return VoiceClock.new(wall, _num(cfg, "web_position_lag_s", 1.0), _num(cfg, "web_resync_s", 0.5),
		_num(cfg, "web_floor_margin_s", 0.05))


## Seconds on the clock that [method start], [method stamp] and
## [method position] expect: the engine's monotonic time.
static func now() -> float:
	return Time.get_ticks_usec() / 1000000.0


## The process frame that [method start] and [method position] expect.
static func current_frame() -> int:
	return Engine.get_process_frames()


## The voice was told to play from [param from_s] at [param now_s] seconds,
## in process frame [param frame] ([method current_frame]; -1: not known).
func start(from_s: float, now_s: float, frame: int = -1) -> void:
	_start = from_s
	_from = from_s
	_t0 = now_s
	_last_rep = from_s
	_moving = false
	_restarted = false
	_held = false
	_rep_t = now_s
	_start_t = now_s
	_low = 0
	_play_from = from_s
	_play_t = now_s
	_unread = true
	_pending = true
	_active = true
	_start_frame = frame
	_still = 0
	_judge_t = -1.0


## The frame that started the voice ended at [param now_s]: the voice
## really starts now. Later calls change nothing until the next
## [method start]. A clock read before any stamp stamps itself.
func stamp(now_s: float) -> void:
	if _pending:
		_t0 = now_s
		_rep_t = now_s
		_start_t = now_s
		_pending = false


## The voice stopped.
func stop() -> void:
	_active = false
	_pending = false


## True between [method start] and [method stop].
func is_running() -> bool:
	return _active


## Seconds into the file at [param now_s], given the engine's
## [param reported_s] position, read in process frame [param frame]
## ([method current_frame]; -1: not known).
func position(now_s: float, reported_s: float, frame: int = -1) -> float:
	if not use_wall or not _active:
		return reported_s
	if _pending:
		if frame >= 0 and frame == _start_frame:
			# Read in the frame that started the voice, before it drew: the
			# voice starts when this frame ends, so it is still at the start.
			return _from
		# No draw came between play() and this read (play() ran after the
		# frame drew, in a scene change): that frame is over, so the voice
		# started at the latest now.
		stamp(now_s)
	if _unread:
		# Reports start counting from the first read too: a long frame
		# between the start and this read can deliver an old count now.
		_unread = false
		_start_t = maxf(_start_t, now_s)
	var est: float = _from + maxf(0.0, now_s - _t0)
	if reported_s > _play_from + (now_s - _play_t) + AHEAD_S:
		# Further on than the voice can be: the position counter's last voice.
		return minf(est, _start + _lag() + resync_s) if _held else est
	if reported_s != _last_rep:
		_rep_t = now_s
		_still = 0
	else:
		_still += 1
	if not _moving:
		if reported_s > _start + MOVED_S:
			# Moving; taken once the voice's first second is over.
			if now_s - _start_t >= _lag() - 0.1:
				var floor_s: float = reported_s + _lag()
				if _held:
					est = _judge(est, floor_s, now_s)
				else:
					_moving = true
					if est < floor_s - floor_margin_s:
						_anchor(floor_s, now_s)
						est = floor_s
		else:
			# The reset window, or the browser holding the audio back.
			var cap: float = _start + _lag() + resync_s
			if est > cap:
				_held = true
				est = cap
	elif reported_s < _last_rep - 1.0 and absf(reported_s + _lag() - est) > resync_s:
		# The engine looped the voice by itself (a report that only comes
		# back in line after a bad one is not that). A restarted voice has
		# no reset window, so from here its report is only a frame late.
		_restarted = true
		_anchor(reported_s, now_s)
		est = reported_s
	elif now_s - _rep_t > resync_s and _still >= STILL_READS:
		# The report stood still: the audio stopped. Wait for it.
		_moving = false
		_start = reported_s
		_start_t = now_s - _lag()
		_held = true
		_judge_t = -1.0
		_anchor(minf(est, reported_s + _lag() + resync_s), now_s)
		est = _from
	else:
		var floor_s: float = reported_s + _lag()
		_low = _low + 1 if est < floor_s - floor_margin_s else 0
		if _low >= 2:
			_low = 0
			_anchor(floor_s, now_s)
			est = floor_s
	_last_rep = reported_s
	return est


# The clock waited at its cap and the report moves again: either the audio
# was held back (the wall clock is ahead of it by the wait) or a long frame
# only made the reports late (they catch up). For lag_s the clock reads at
# most resync_s past the best floor seen; it keeps the wall clock once that
# floor comes within resync_s of it, and takes the floor when time is up.
func _judge(est: float, floor_s: float, now_s: float) -> float:
	if _judge_t < 0.0:
		_judge_t = now_s
		_best_lead = floor_s - now_s
	else:
		_best_lead = maxf(_best_lead, floor_s - now_s)
	var best: float = now_s + _best_lead
	if est < best - floor_margin_s or (est > best + resync_s and now_s - _judge_t >= lag_s):
		_anchor(best, now_s)
		est = best
	elif est > best + resync_s:
		return best + resync_s
	_moving = true
	_held = false
	_judge_t = -1.0
	return est


func _lag() -> float:
	return 0.0 if _restarted else lag_s


func _anchor(pos: float, now_s: float) -> void:
	_from = pos
	_t0 = now_s
	_pending = false


static func _num(d: Dictionary, key: String, fallback: float) -> float:
	var v: Variant = d.get(key, fallback)
	return float(v) if (v is float or v is int) else fallback
