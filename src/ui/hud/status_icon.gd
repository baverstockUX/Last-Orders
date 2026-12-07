class_name StatusIcon
extends Control
## One timed state in the HUD's status row ([StatusModel]): a 12 px
## [HudGlyphs] glyph over a small pip that drains with the time left, in
## whole pixels. The pip is Straw on Ink and turns the failure colour (with
## the colour-blind palette's own) while the state is about to end; the
## change of colour is steady, never a flash.
## [codeblock]
## var icon := StatusIcon.new()
## icon.setup({"id": "ward", "glyph": "shield", "name": "Ward", "fraction": 0.6, "ending": false}, 2, false)
## [/codeblock]

## The state shown (a [method StatusModel.update] entry).
var state: Dictionary = {}
## Height of the pip in px.
var pip_h: int = 2
## Colour-blind safe palette.
var safe_palette: bool = false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS


## The icon's size for a pip [param p_pip_h] px high: the glyph, a 1 px gap,
## the pip and its Ink frame.
static func icon_size(p_pip_h: int) -> Vector2:
	return Vector2(HudGlyphs.SIZE, HudGlyphs.SIZE + 1 + p_pip_h + 2)


## Shows [param p_state] with a pip [param p_pip_h] px high.
func setup(p_state: Dictionary, p_pip_h: int, safe: bool) -> void:
	state = p_state
	pip_h = maxi(p_pip_h, 1)
	safe_palette = safe
	custom_minimum_size = icon_size(pip_h)
	size = custom_minimum_size
	var label: String = str(state.get("name", ""))
	tooltip_text = label
	accessibility_name = label
	queue_redraw()


func _draw() -> void:
	draw_texture(HudGlyphs.texture(StringName(str(state.get("glyph", "spark")))), Vector2.ZERO)
	var w: int = HudGlyphs.SIZE
	var top: int = HudGlyphs.SIZE + 1
	draw_rect(Rect2(0, top, w, pip_h + 2), UiPalette.INK)
	var inner: int = w - 2
	var fill: int = StatusModel.pip_px(float(state.get("fraction", 0.0)), inner)
	draw_rect(Rect2(1, top + 1, inner, pip_h), UiPalette.UMBRA)
	if fill > 0:
		var c: Color = UiPalette.semantic(&"failure", safe_palette) if bool(state.get("ending", false)) else UiPalette.STRAW
		draw_rect(Rect2(1, top + 1, fill, pip_h), c)
