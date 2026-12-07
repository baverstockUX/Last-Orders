class_name ResultsReveal
extends RefCounted
## The staged reveal of the run results page as a timeline: the killer's
## card, then each ledger row in turn (each counting up), the Embers, the
## wax seal and Mara's verdict. Pure: the page asks it where each step is.
##
## Steps are named "killer", "row0", "row1", ..., "embers", "seal" and
## "verdict". [method advance] returns the steps that began on that tick (for
## their sounds). [method skip] jumps to the end, silently: the steps it
## passes are never returned. With reduced motion the whole timeline is over
## before it starts.
## [codeblock]
## var reveal := ResultsReveal.new()
## reveal.plan(cfg, 8, verdict.length(), false)
## for id: String in reveal.advance(delta):
##     AudioDirector.play_sfx(&"ui_tick")
## label.modulate.a = 1.0 if reveal.started("row3") else 0.0
## [/codeblock]

## Seconds since the reveal began.
var time: float = 0.0

var _order: Array[String] = []
var _at: Dictionary = {}
var _dur: Dictionary = {}
var _end: float = 0.0
var _fired: Dictionary = {}


## Lays the timeline out for [param row_count] ledger rows and a verdict of
## [param verdict_chars] characters, from [code]balance.ui.results.reveal[/code]
## ([param cfg]). With [param reduced] every step starts and ends at 0.
func plan(cfg: Dictionary, row_count: int, verdict_chars: int, reduced: bool = false) -> void:
	_order.clear()
	_at.clear()
	_dur.clear()
	_fired.clear()
	time = 0.0
	var t: float = 0.0 if reduced else _f(cfg, "open_s")
	_add("killer", t, _f(cfg, "killer_s"), reduced)
	t += 0.0 if reduced else _f(cfg, "killer_gap_s")
	for i: int in maxi(0, row_count):
		_add("row%d" % i, t, _f(cfg, "row_count_s"), reduced)
		t += 0.0 if reduced else _f(cfg, "row_stagger_s")
	t += 0.0 if reduced else _f(cfg, "embers_gap_s")
	_add("embers", t, _f(cfg, "embers_count_s"), reduced)
	t += 0.0 if reduced else _f(cfg, "embers_count_s")
	_add("seal", t, _f(cfg, "seal_s"), reduced)
	t += 0.0 if reduced else _f(cfg, "seal_s") + _f(cfg, "verdict_gap_s")
	var cps: float = maxf(1.0, _f(cfg, "verdict_cps"))
	_add("verdict", t, float(maxi(0, verdict_chars)) / cps, reduced)
	_end = 0.0
	for id: String in _order:
		_end = maxf(_end, float(_at[id]) + float(_dur[id]))
	if reduced:
		time = _end
		for id: String in _order:
			_fired[id] = true


## Moves the clock on by [param delta] seconds and returns the steps that
## began in that time, in order.
func advance(delta: float) -> Array[String]:
	return seek(time + maxf(0.0, delta))


## Moves the clock to [param to] (never backwards) and returns the steps
## that began on the way. Each step is returned once.
func seek(to: float) -> Array[String]:
	var began: Array[String] = []
	time = maxf(time, to)
	for id: String in _order:
		if not _fired.has(id) and float(_at[id]) <= time:
			_fired[id] = true
			began.append(id)
	return began


## Jumps to the end. Returns false when it was already there.
func skip() -> bool:
	if is_done():
		return false
	time = _end
	for id: String in _order:
		_fired[id] = true
	return true


## True once every step has finished.
func is_done() -> bool:
	return time >= _end


## Seconds the whole reveal takes.
func length() -> float:
	return _end


## True once step [param id] has begun.
func started(id: String) -> bool:
	return _at.has(id) and time >= float(_at[id])


## True once step [param id] has finished.
func finished(id: String) -> bool:
	return _at.has(id) and time >= float(_at[id]) + float(_dur[id])


## How far step [param id] is, 0 to 1 (1 for a step with no duration that
## has begun; 0 for an unknown step).
func progress(id: String) -> float:
	if not started(id):
		return 0.0
	var dur: float = float(_dur[id])
	if dur <= 0.0 or finished(id):
		return 1.0
	return clampf((time - float(_at[id])) / dur, 0.0, 1.0)


## Seconds since step [param id] finished (negative before that).
func since_finished(id: String) -> float:
	if not _at.has(id):
		return -1.0
	return time - float(_at[id]) - float(_dur[id])


## When step [param id] begins, seconds (-1 for an unknown step).
func start_of(id: String) -> float:
	return float(_at.get(id, -1.0))


func _add(id: String, at: float, dur: float, reduced: bool) -> void:
	_order.append(id)
	_at[id] = 0.0 if reduced else maxf(0.0, at)
	_dur[id] = 0.0 if reduced else maxf(0.0, dur)


static func _f(cfg: Dictionary, key: String) -> float:
	var v: Variant = cfg.get(key, 0.0)
	return float(v) if (v is int or v is float) else 0.0
