class_name FocusPulse
extends Node
## Breathes the shared focus ring (the hearth-amber frame every focusable
## control draws, [method UiKit.focus_ring]) at about 1.5 Hz, so a
## controller player can always find the focused control. Under Reduce
## motion (the setting or the system preference,
## [method AccessibilityApplier.motion_reduced]) the ring holds still at
## full strength.
##
## Cheap by design: the theme's focus boxes are retinted with their signals
## blocked (a theme change would re-theme every control each frame) and only
## the focused control is redrawn. [UiShell] installs one on the SceneRouter.
## [codeblock]
## var pulse := FocusPulse.new()
## pulse.configure(db.balance_value("ui", "ui_kit", {}))
## router.add_child(pulse)
## [/codeblock]

## Breaths per second (balance ui.ui_kit.focus_pulse_hz).
var hz: float = 1.5
## Brightness at the bottom of a breath, 0 to 1 (balance ui.ui_kit.focus_pulse_low).
var low: float = 0.78
## Seconds between reads of the Reduce motion setting.
var settings_poll_s: float = 0.5
## The theme whose focus boxes pulse (the shared theme by default).
var theme: Theme

var _boxes: Array[StyleBoxTexture] = []
var _reduced: bool = false
var _poll_t: float = 0.0
var _last_owner: Control


func _init(p_theme: Theme = null) -> void:
	theme = p_theme
	process_mode = Node.PROCESS_MODE_ALWAYS


## Reads tuning from the balance block [param cfg] ({"focus_pulse_hz",
## "focus_pulse_low"}); missing keys keep the defaults.
func configure(cfg: Variant) -> void:
	if not (cfg is Dictionary):
		return
	var d: Dictionary = cfg
	hz = clampf(float(d.get("focus_pulse_hz", hz)), 0.0, 4.0)
	low = clampf(float(d.get("focus_pulse_low", low)), 0.0, 1.0)


func _ready() -> void:
	if theme == null:
		theme = UiKit.shared_theme()
	_boxes = focus_boxes(theme)


## The distinct focus boxes in [param t] that a pulse retints.
static func focus_boxes(t: Theme) -> Array[StyleBoxTexture]:
	var out: Array[StyleBoxTexture] = []
	if t == null:
		return out
	for pair: Array in [[&"focus", &"Button"], [&"focus", &"OptionButton"], [&"focus", &"CheckButton"],
			[&"focus", &"CheckBox"], [&"focus", &"HSlider"], [&"tab_focus", &"TabBar"],
			[&"tab_focus", &"TabContainer"], [&"focus", &"LineEdit"]]:
		if not t.has_stylebox(pair[0], pair[1]):
			continue
		var sb: StyleBox = t.get_stylebox(pair[0], pair[1])
		if sb is StyleBoxTexture and not out.has(sb):
			out.append(sb as StyleBoxTexture)
	return out


## Ring brightness at [param t_s] seconds: a cosine between [param p_low]
## and 1 at [param p_hz] breaths per second, starting bright; 1 when
## [param reduced] or [param p_hz] is 0.
static func brightness(t_s: float, p_hz: float, p_low: float, reduced: bool) -> float:
	if reduced or p_hz <= 0.0:
		return 1.0
	var wave: float = 0.5 + 0.5 * cos(TAU * p_hz * t_s)
	return lerpf(clampf(p_low, 0.0, 1.0), 1.0, wave)


func _process(delta: float) -> void:
	_poll_t -= delta
	if _poll_t <= 0.0:
		_poll_t = settings_poll_s
		_reduced = AccessibilityApplier.motion_reduced(UiThemeBuilder.live_settings())
	var focus_owner: Control = get_viewport().gui_get_focus_owner()
	if focus_owner == null and _last_owner == null:
		return
	var k: float = brightness(Time.get_ticks_msec() / 1000.0, hz, low, _reduced)
	var tint := Color(k, k, k, 1.0)
	for sb: StyleBoxTexture in _boxes:
		# Blocked: a changed signal would re-theme every control using the theme.
		sb.set_block_signals(true)
		sb.modulate_color = tint
		sb.set_block_signals(false)
	if focus_owner != null:
		focus_owner.queue_redraw()
	_last_owner = focus_owner
