class_name TitleIdle
extends RefCounted
## The title's idle mode: after [member after_s] seconds with no input the
## menu and prompts fade away in steps and the painting plays alone (threat
## beats included) until any input brings them back. Pure arithmetic.
## [codeblock]
## var idle := TitleIdle.new(cfg.get("idle", {}))
## func _process(delta: float) -> void:
##     idle.step(delta, overlay_open)
##     menu.modulate.a = idle.ui_alpha()
## func _input(event: InputEvent) -> void:
##     if idle.poke(): get_viewport().set_input_as_handled()   # the waking press does nothing else
## [/codeblock]

## Seconds without input before the painting plays alone (0: never).
var after_s: float = 30.0
## The fade out and back, in steps.
var fade_s: float = 0.6
var fade_steps: int = 4

var _quiet: float = 0.0
var _fade: float = 0.0


func _init(cfg: Dictionary = {}) -> void:
	after_s = maxf(0.0, float(cfg.get("after_s", after_s)))
	fade_s = maxf(0.01, float(cfg.get("fade_s", fade_s)))
	fade_steps = maxi(1, int(cfg.get("fade_steps", fade_steps)))


## Advances by [param delta] seconds. While [param busy] (a screen is open
## over the title, or the opening is still playing) the clock stays at zero.
func step(delta: float, busy: bool = false) -> void:
	if busy:
		_quiet = 0.0
	else:
		_quiet += delta
	var target: float = 1.0 if is_idle() else 0.0
	_fade = move_toward(_fade, target, delta / fade_s)


## Any input. Returns true when it woke the title from idle (that input
## should do nothing else).
func poke() -> bool:
	var was: bool = is_idle()
	_quiet = 0.0
	return was


## True while the painting plays alone.
func is_idle() -> bool:
	return after_s > 0.0 and _quiet >= after_s


## Alpha for the menu, prompts and labels: 1 normally, stepping to 0 in idle.
func ui_alpha() -> float:
	var n: float = float(fade_steps)
	return clampf(1.0 - ceilf(_fade * n - 0.0001) / n, 0.0, 1.0)
