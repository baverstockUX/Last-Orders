class_name PanelMotionModel
extends RefCounted
## The open and close state machine every modal panel shares (polish round
## 4), kept apart from any node so it can be tested: a panel swings open
## from its top rail with a small overshoot, like a hanging sign, and closes
## with a quick reverse. [PanelMotion] drives one of these with real time
## and writes the result to the panel.
##
## The rules that keep a closing panel from ever blocking the game:
## [br]- [method close] always begins a close, whatever the phase, and a
##   close can not be cancelled except by [method open];
## [br]- [method advance] always finishes a close once its time has passed,
##   and a close with no duration (or under Reduce motion with no fade) is
##   finished at once;
## [br]- [method finish] ends it immediately (the panel left the tree).
## [br]Under Reduce motion there is no swing: the panel holds its full size
## and fades ([member reduced_fade_s]).
## [codeblock]
## var m := PanelMotionModel.new()
## m.configure({"close_s": 0.1}, 0.14)
## m.open()
## m.advance(0.05)
## panel.scale.y = PanelMotionModel.snap(m.share(), panel.size.y)
## m.close()
## if m.advance(0.2): panel.queue_free()   # true once, when the close ends
## [/codeblock]

## Where the panel is in its life.
enum Phase {
	## Not shown (before the first open, or after a close has finished).
	CLOSED,
	## Swinging open.
	OPENING,
	## Open and at rest.
	OPEN,
	## Swinging shut; input already belongs to whatever is underneath.
	CLOSING,
}

## Seconds the swing open takes (balance ui.panel_swing_s).
var open_s: float = 0.14
## Seconds the reverse takes (balance ui.panels.close_s).
var close_s: float = 0.1
## How far past its full height the panel swings before settling, as the
## "back" easing's overshoot constant (balance ui.panels.overshoot).
var overshoot: float = 1.70158
## Seconds the backdrop takes to dim (balance ui.panels.dim_fade_s).
var dim_fade_s: float = 0.12
## Seconds of the plain fade that replaces the swing under Reduce motion,
## for both opening and closing (balance ui.panels.reduced_fade_s).
var reduced_fade_s: float = 0.08
## True when Reduce motion is on: no swing, a short fade instead.
var reduced: bool = false
## The current phase.
var phase: Phase = Phase.CLOSED

var _t: float = 0.0
var _from_share: float = 1.0
var _from_alpha: float = 1.0
var _from_dim: float = 1.0
var _close_reported: bool = true


## Reads tuning from the balance block [param cfg] (ui.panels: "close_s",
## "overshoot", "dim_fade_s", "reduced_fade_s"); [param swing_s] is
## ui.panel_swing_s, the one knob for how long every panel takes to open.
## Missing or bad values keep the defaults; times are never negative.
func configure(cfg: Variant, swing_s: float = -1.0) -> void:
	if swing_s >= 0.0:
		open_s = swing_s
	if not (cfg is Dictionary):
		return
	var d: Dictionary = cfg
	close_s = maxf(0.0, float(d.get("close_s", close_s)))
	overshoot = clampf(float(d.get("overshoot", overshoot)), 0.0, 4.0)
	dim_fade_s = maxf(0.0, float(d.get("dim_fade_s", dim_fade_s)))
	reduced_fade_s = maxf(0.0, float(d.get("reduced_fade_s", reduced_fade_s)))


## Begins the swing open (from nothing, or back up from a close in
## progress). A swing with no duration is open at once.
func open() -> void:
	phase = Phase.OPENING
	_t = 0.0
	_close_reported = true
	if _open_time() <= 0.0:
		phase = Phase.OPEN


## Begins the quick reverse from wherever the panel is. Returns false (and
## changes nothing) when it is already closing or closed. A close with no
## duration is finished at once; [method advance] still reports it.
func close() -> bool:
	if phase == Phase.CLOSING or phase == Phase.CLOSED:
		return false
	_from_share = share()
	_from_alpha = alpha()
	_from_dim = dim()
	phase = Phase.CLOSING
	_t = 0.0
	_close_reported = false
	if _close_time() <= 0.0:
		phase = Phase.CLOSED
	return true


## Moves time on by [param delta] seconds (negative values count as none).
## Returns true exactly once per close: on the call that finds it finished.
func advance(delta: float) -> bool:
	_t += maxf(0.0, delta)
	match phase:
		Phase.OPENING:
			if _t >= maxf(_open_time(), dim_fade_s):
				phase = Phase.OPEN
		Phase.CLOSING:
			if _t >= _close_time():
				phase = Phase.CLOSED
	return _report_close()


## Ends whatever is running now: an opening panel is open, a closing panel
## is closed. Returns true when this call finished a close that
## [method advance] had not yet reported.
func finish() -> bool:
	match phase:
		Phase.OPENING:
			phase = Phase.OPEN
		Phase.CLOSING:
			phase = Phase.CLOSED
	return _report_close()


## True while the panel is moving or fading (the driver needs to tick).
func is_moving() -> bool:
	return phase == Phase.OPENING or phase == Phase.CLOSING


## True when the panel takes input: opening or open. A closing panel has
## already handed input back.
func accepts_input() -> bool:
	return phase == Phase.OPENING or phase == Phase.OPEN


## The panel's height as a share of its full height: 0 shut, 1 open, a
## little over 1 at the top of the overshoot. Always 1 under Reduce motion.
func share() -> float:
	if reduced:
		return 1.0
	match phase:
		Phase.CLOSED:
			return 0.0
		Phase.OPENING:
			return back_out(_progress(_open_time()), overshoot)
		Phase.CLOSING:
			var p: float = _progress(_close_time())
			return _from_share * (1.0 - p * p)
	return 1.0


## The panel's own opacity: 1 except under Reduce motion, where it fades in
## and out instead of swinging.
func alpha() -> float:
	if not reduced:
		return 0.0 if phase == Phase.CLOSED else 1.0
	match phase:
		Phase.CLOSED:
			return 0.0
		Phase.OPENING:
			return _progress(_open_time())
		Phase.CLOSING:
			return _from_alpha * (1.0 - _progress(_close_time()))
	return 1.0


## The backdrop's strength, 0 to 1: it dims in over [member dim_fade_s] and
## clears with the close.
func dim() -> float:
	match phase:
		Phase.CLOSED:
			return 0.0
		Phase.OPENING:
			return _progress(reduced_fade_s if reduced else dim_fade_s)
		Phase.CLOSING:
			return _from_dim * (1.0 - _progress(_close_time()))
	return 1.0


## [param share_v] snapped so a panel [param height_px] tall is drawn a
## whole number of pixels high (art bible 7: UI moves in whole pixels), and
## never less than one pixel, so the scale is never zero.
static func snap(share_v: float, height_px: float) -> float:
	if height_px < 1.0:
		return maxf(share_v, 0.0)
	return maxf(1.0, roundf(share_v * height_px)) / height_px


## The "back out" easing at [param p] (0 to 1): rises past 1 by an amount
## set by [param s] and settles on exactly 1.
static func back_out(p: float, s: float) -> float:
	var q: float = clampf(p, 0.0, 1.0) - 1.0
	return q * q * ((s + 1.0) * q + s) + 1.0


func _open_time() -> float:
	return reduced_fade_s if reduced else open_s


func _close_time() -> float:
	return reduced_fade_s if reduced else close_s


func _progress(duration: float) -> float:
	return 1.0 if duration <= 0.0 else clampf(_t / duration, 0.0, 1.0)


func _report_close() -> bool:
	if phase == Phase.CLOSED and not _close_reported:
		_close_reported = true
		return true
	return false
