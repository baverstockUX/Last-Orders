class_name TitleSequence
extends RefCounted
## The title's opening, as a small state machine the screen reads from:
## the painting alone under the rain, a lightning strike that cuts the logo
## in (white hot, then an afterglow, then its usual gilt), the tagline typed
## out, a pulsing "Press any button", and on that press the menu. Any press
## before the menu skips straight to it; the first press is also the
## browser's unlock for sound and fullscreen ([member unlocked]).
##
## Reduce flashing fades the logo in by steps instead of the strike.
## Reduced motion starts on the prompt with the logo and tagline whole and
## the prompt steady. Coming back from a night, and the test bots, start at
## the menu. Pure arithmetic: unit-tested without a scene.
## [codeblock]
## var seq := TitleSequence.new(cfg.get("sequence", {}), reduced, flashes, returning)
## func _process(delta: float) -> void:
##     seq.step(delta)
##     if seq.events.has(TitleSequence.EV_STRIKE): rain.strike_now()
## [/codeblock]

enum State { PAINTING, REVEAL, TAGLINE, PROMPT, MENU }

## Events a step or a press may raise: the logo's strike, and the menu
## opening.
const EV_STRIKE: StringName = &"strike"
const EV_MENU: StringName = &"menu"

## Seconds the painting plays alone.
var painting_s: float = 1.8
## The strike: seconds the letters take to cut in, and the afterglow's length.
var cut_in_s: float = 0.12
var afterglow_s: float = 0.7
## Reduce flashing: the logo's fade, in steps.
var fade_s: float = 0.9
var fade_steps: int = 4
## The tagline: its delay after the logo and its typing speed.
var tagline_delay_s: float = 0.35
var tagline_cps: float = 26.0
## The prompt: its delay after the tagline and its pulse.
var prompt_delay_s: float = 0.4
var prompt_pulse_hz: float = 0.8
## The state now.
var state: State = State.PAINTING
## True once any press has been seen (sound and fullscreen may start).
var unlocked: bool = false
## What happened on the last [method step] or [method press].
var events: Array[StringName] = []
## Reduced motion and whether lightning may flash.
var reduced: bool = false
var flashes: bool = true

var _t: float = 0.0
var _tagline_len: int = 0
var _pulse_t: float = 0.0


## [param cfg] is balance.ui.title.sequence. [param skip_to_menu] starts at
## the menu (back from a night, or a bot driving the game).
func _init(cfg: Dictionary = {}, p_reduced: bool = false, p_flashes: bool = true, skip_to_menu: bool = false, tagline_len: int = 0) -> void:
	painting_s = maxf(0.0, float(cfg.get("painting_s", painting_s)))
	cut_in_s = maxf(0.02, float(cfg.get("cut_in_s", cut_in_s)))
	afterglow_s = maxf(cut_in_s, float(cfg.get("afterglow_s", afterglow_s)))
	fade_s = maxf(0.1, float(cfg.get("fade_s", fade_s)))
	fade_steps = maxi(2, int(cfg.get("fade_steps", fade_steps)))
	tagline_delay_s = maxf(0.0, float(cfg.get("tagline_delay_s", tagline_delay_s)))
	tagline_cps = maxf(1.0, float(cfg.get("tagline_cps", tagline_cps)))
	prompt_delay_s = maxf(0.0, float(cfg.get("prompt_delay_s", prompt_delay_s)))
	prompt_pulse_hz = maxf(0.05, float(cfg.get("prompt_pulse_hz", prompt_pulse_hz)))
	reduced = p_reduced
	flashes = p_flashes
	_tagline_len = maxi(tagline_len, 0)
	if skip_to_menu:
		state = State.MENU
		unlocked = true
	elif reduced:
		state = State.PROMPT


## Advances the opening by [param delta] seconds.
func step(delta: float) -> void:
	events.clear()
	if delta <= 0.0:
		return
	_t += delta
	match state:
		State.PAINTING:
			if _t >= painting_s:
				_enter(State.REVEAL)
				if flashes:
					events.append(EV_STRIKE)
		State.REVEAL:
			if _t >= reveal_length() + tagline_delay_s:
				_enter(State.TAGLINE)
		State.TAGLINE:
			if _t >= float(_tagline_len) / tagline_cps + prompt_delay_s:
				_enter(State.PROMPT)
		State.PROMPT:
			_pulse_t += delta


## Any key, button, click or touch. Before the menu it opens the menu
## (skipping whatever was left) and returns true: the press is used up.
func press() -> bool:
	events.clear()
	unlocked = true
	if state == State.MENU:
		return false
	_enter(State.MENU)
	events.append(EV_MENU)
	return true


## True for the presses that count as "any button": a key (not a repeat), a
## pad button, a mouse button or a touch going down.
static func is_press(event: InputEvent) -> bool:
	if event is InputEventKey:
		return event.is_pressed() and not event.is_echo()
	if event is InputEventJoypadButton or event is InputEventMouseButton or event is InputEventScreenTouch:
		return event.is_pressed()
	return false


## Reduced motion or Reduce flashing changed while the opening plays.
func set_flags(p_reduced: bool, p_flashes: bool) -> void:
	reduced = p_reduced
	flashes = p_flashes
	if reduced and state < State.PROMPT:
		_enter(State.PROMPT)


## Seconds spent in the current state.
func elapsed() -> float:
	return _t


## Seconds the logo takes to arrive: the afterglow, or the stepped fade.
func reveal_length() -> float:
	return afterglow_s if flashes else fade_s


## The logo's alpha now: nothing while the painting plays alone, whole from
## the strike on; under Reduce flashing a fade in [member fade_steps] steps.
func logo_alpha() -> float:
	if state == State.PAINTING:
		return 0.0
	if state != State.REVEAL or flashes:
		return 1.0
	var n: float = float(fade_steps)
	return clampf(ceilf(_t / fade_s * n) / n, 1.0 / n, 1.0)


## How much of the logo's letters are cut in (0 to 1): they arrive left to
## right in three cuts over [member cut_in_s] with the strike, all at once
## otherwise.
func logo_shown() -> float:
	if state == State.PAINTING:
		return 0.0
	if state != State.REVEAL or not flashes:
		return 1.0
	return clampf(ceilf(_t / cut_in_s * 3.0) / 3.0, 1.0 / 3.0, 1.0)


## The logo's heat: 3 white hot with the strike, 2 and 1 the afterglow, 0
## its usual gilt. Always 0 under Reduce flashing.
func logo_heat() -> int:
	if state != State.REVEAL or not flashes:
		return 0
	if _t < cut_in_s:
		return 3
	var k: float = (_t - cut_in_s) / maxf(afterglow_s - cut_in_s, 0.001)
	return 2 if k < 0.35 else (1 if k < 1.0 else 0)


## Characters of the tagline typed so far (-1: all of them).
func tagline_chars() -> int:
	if state < State.TAGLINE:
		return 0
	if state > State.TAGLINE:
		return -1
	return mini(int(_t * tagline_cps), _tagline_len)


## True while "Press any button" shows.
func prompt_visible() -> bool:
	return state == State.PROMPT


## The prompt's alpha: a two-step pulse, steady under reduced motion.
func prompt_alpha() -> float:
	if reduced:
		return 1.0
	return 1.0 if fposmod(_pulse_t * prompt_pulse_hz, 1.0) < 0.6 else 0.45


## True once the menu is up.
func menu_visible() -> bool:
	return state == State.MENU


func _enter(s: State) -> void:
	state = s
	_t = 0.0
	_pulse_t = 0.0
