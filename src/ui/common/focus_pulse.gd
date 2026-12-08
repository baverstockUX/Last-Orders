class_name FocusPulse
extends Node
## Breathes the shared focus ring (the frame every focusable control draws,
## [method UiKit.focus_ring]: an Ink edge, a Candle line, a Hearthlight line,
## an Ink edge) at about 1.5 Hz, so a controller player can always find the
## focused control. Under Reduce motion (the setting or the system preference,
## [method AccessibilityApplier.motion_reduced]) the ring holds still.
##
## The breath never dims the ring: the Candle line stays Candle N8 on every
## frame (art bible 7, "Focus"; screens round 4 found a darkening modulate
## sampled as off-palette grey). Only the inner Hearthlight line steps
## through [member steps], whole palette colours, so every captured frame is
## on palette.  # [lane:screens]
##
## Cheap by design: the theme's focus boxes swap between pre-recoloured
## textures with their signals blocked (a theme change would re-theme every
## control each frame) and only the focused control is redrawn. [UiShell]
## installs one on the SceneRouter.
## [codeblock]
## var pulse := FocusPulse.new()
## pulse.configure(db.balance_value("ui", "ui_kit", {}))
## router.add_child(pulse)
## [/codeblock]

## The inner line colour authored in the ring texture (Hearthlight H3).
const AUTHORED_INNER: Color = Color("#A84A18")

## Breaths per second (balance ui.ui_kit.focus_pulse_hz).
var hz: float = 1.5
## Brightness at the bottom of a breath, 0 to 1 (balance ui.ui_kit.focus_pulse_low).
var low: float = 0.78
## Seconds between reads of the Reduce motion setting.
var settings_poll_s: float = 0.5
## The theme whose focus boxes pulse (the shared theme by default).
var theme: Theme
## The inner line's colours from rest to the top of a breath (balance
## ui.ui_kit.focus_pulse_steps); the first is the authored Hearthlight H3.
var steps: Array[Color] = [Color("#A84A18"), Color("#E07B23"), Color("#FFB54D")]

var _boxes: Array[StyleBoxTexture] = []
## Per box: its textures, one per entry of [member steps].
var _variants: Dictionary = {}
var _step: int = -1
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
	var raw: Variant = d.get("focus_pulse_steps", null)
	if raw is Array and not (raw as Array).is_empty():
		var parsed: Array[Color] = []
		for v: Variant in raw:
			if v is String and Color.html_is_valid(v):
				parsed.append(Color(v))
		if not parsed.is_empty():
			steps = parsed


func _ready() -> void:
	if theme == null:
		theme = UiKit.shared_theme()
	_boxes = focus_boxes(theme)
	for sb: StyleBoxTexture in _boxes:
		sb.set_block_signals(true)
		sb.modulate_color = Color.WHITE
		sb.set_block_signals(false)
		_variants[sb] = ring_variants(sb.texture, steps)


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
	var step: int = step_for(k, low, steps.size())
	if step != _step:
		_step = step
		for sb: StyleBoxTexture in _boxes:
			var textures: Array = _variants.get(sb, [])
			if step >= textures.size():
				continue
			# Blocked: a changed signal would re-theme every control using the theme.
			sb.set_block_signals(true)
			sb.texture = textures[step]
			sb.set_block_signals(false)
		if focus_owner != null:
			focus_owner.queue_redraw()
	if focus_owner != _last_owner and focus_owner != null:
		focus_owner.queue_redraw()
	_last_owner = focus_owner


## Which of [param count] steps a breath at brightness [param k] shows: 0 at
## full brightness (rest, and always under Reduce motion), the last step at
## [param p_low]. Evenly split between them.
static func step_for(k: float, p_low: float, count: int) -> int:
	if count <= 1 or p_low >= 1.0:
		return 0
	var depth: float = clampf((1.0 - k) / (1.0 - p_low), 0.0, 1.0)
	return clampi(roundi(depth * float(count - 1)), 0, count - 1)


## One texture per colour in [param colours]: [param base] with its
## [constant AUTHORED_INNER] pixels repainted that colour, every other pixel
## (the Ink edges and the Candle line) untouched. Step 0 reuses [param base]
## when its colour is the authored one. A texture with no readable image
## repeats [param base].
static func ring_variants(base: Texture2D, colours: Array[Color]) -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	var img: Image = base.get_image() if base != null else null
	if img != null and img.is_compressed():
		img = img.duplicate() as Image
		img.decompress()
	for c: Color in colours:
		if img == null or img.is_empty() or c.is_equal_approx(AUTHORED_INNER):
			out.append(base)
			continue
		out.append(ImageTexture.create_from_image(recolour(img, AUTHORED_INNER, c)))
	return out


## A copy of [param img] with every opaque pixel of colour [param from]
## (8-bit match) painted [param to].
static func recolour(img: Image, from: Color, to: Color) -> Image:
	var out: Image = img.duplicate() as Image
	if out.get_format() != Image.FORMAT_RGBA8:
		out.convert(Image.FORMAT_RGBA8)
	var key: int = from.to_rgba32() | 0xFF
	for y: int in out.get_height():
		for x: int in out.get_width():
			var p: Color = out.get_pixel(x, y)
			if p.a > 0.5 and (Color(p.r, p.g, p.b, 1.0).to_rgba32()) == key:
				out.set_pixel(x, y, Color(to, p.a))
	return out
