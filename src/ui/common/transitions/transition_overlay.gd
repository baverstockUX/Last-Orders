class_name TransitionOverlay
extends Control
## Paints a themed scene transition: the [TransitionMasks] rectangles for one
## shape at one coverage, in three flat colours. Full screen, on the
## SceneRouter's fader layer, and blind to the mouse (the router's fader
## swallows input). It redraws only when the stepped coverage changes.
##
## Usage:
## [codeblock]
## overlay.begin(&"door", {"aspect": 0.62}, UiPalette.INK, UiPalette.DARK_OAK, UiPalette.OAK, Vector2(320, 180))
## overlay.set_coverage(0.5, false, 8)
## overlay.clear()
## [/codeblock]

var _shape: StringName = TransitionMasks.SHAPE_FADE
var _params: Dictionary = {}
var _cover: Color = Color.BLACK
var _trim: Color = Color.BLACK
var _accent: Color = Color.BLACK
var _focus: Vector2 = Vector2.INF
var _t: float = 0.0
var _opening: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Sets up the next transition: its [param shape], the style's numbers
## [param params], its three colours and the [param focus] point in viewport
## pixels (Vector2.INF: the screen centre). Nothing shows until
## [method set_coverage].
func begin(shape: StringName, params: Dictionary, cover: Color, trim: Color, accent: Color, focus: Vector2 = Vector2.INF) -> void:
	_shape = shape
	_params = params
	_cover = cover
	_trim = trim
	_accent = accent
	_focus = focus
	_t = 0.0
	_opening = false
	queue_redraw()


## Shows coverage [param t] (0 open, 1 covered), snapped to [param steps]
## steps; [param opening] is true on the way in.
func set_coverage(t: float, opening: bool, steps: int) -> void:
	var q: float = TransitionMasks.quantise(t, steps)
	if is_equal_approx(q, _t) and opening == _opening:
		return
	_t = q
	_opening = opening
	queue_redraw()


## The coverage on screen now (after stepping).
func coverage() -> float:
	return _t


## Hides the overlay.
func clear() -> void:
	if _t == 0.0:
		return
	_t = 0.0
	queue_redraw()


## The focus point in whole viewport pixels for a screen of [param screen]:
## [param focus] kept on screen, or the centre for Vector2.INF.
static func focus_px(focus: Vector2, screen: Vector2i) -> Vector2i:
	if not focus.is_finite():
		return screen / 2
	return Vector2i(clampi(roundi(focus.x), 0, screen.x), clampi(roundi(focus.y), 0, screen.y))


func _draw() -> void:
	if _t <= 0.0:
		return
	var screen: Vector2i = Vector2i(size.round())
	var m: Dictionary = TransitionMasks.build(_shape, _opening, _t, screen, focus_px(_focus, screen), _params)
	_paint(m[TransitionMasks.COVER], _cover)
	_paint(m[TransitionMasks.TRIM], _trim)
	_paint(m[TransitionMasks.ACCENT], _accent)


func _paint(rects: Array[Rect2i], colour: Color) -> void:
	for r: Rect2i in rects:
		draw_rect(Rect2(r), colour)
