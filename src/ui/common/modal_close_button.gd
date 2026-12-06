class_name ModalCloseButton
extends Button
## The corner close button every modal panel shares: a small oak disc with a
## brass-lit rim and a Candle cross, inside a square hit area large enough
## for a finger (44 CSS px on the smallest supported phone screen,
## [method CloseRules.hit_px]). Painted as pixel art at game-pixel scale
## (UI kit, art bible section 7), so it matches the frames it sits on.
## Disabled, it greys to Ash: the
## panel cannot be closed yet (a die still tumbling). Mouse and touch only;
## keyboard and gamepad close with cancel, so it never takes focus.

## Diameter of the drawn disc in viewport px.
var disc_px: int = 24:
	set(value):
		disc_px = value
		queue_redraw()


func _init() -> void:
	flat = true
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tooltip_text = tr("Close")
	accessibility_name = tr("Close")
	for s: StringName in [&"normal", &"hover", &"pressed", &"disabled", &"focus", &"hover_pressed"]:
		add_theme_stylebox_override(s, StyleBoxEmpty.new())
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)
	button_down.connect(queue_redraw)
	button_up.connect(queue_redraw)


## Sets the square hit area to [param px] viewport px a side.
func set_hit(px: int) -> void:
	custom_minimum_size = Vector2(px, px)
	size = Vector2(px, px)


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAW:
		_paint()


func _paint() -> void:
	var state: StringName = &"normal"
	if disabled:
		state = &"disabled"
	elif is_pressed() or get_draw_mode() == DRAW_PRESSED:
		state = &"pressed"
	elif is_hovered():
		state = &"hover"
	var tex: Texture2D = disc_texture(disc_px, state)
	var c: Vector2 = (size / 2.0).floor()
	var half: float = floorf(tex.get_width() / 2.0)
	draw_texture(tex, c - Vector2(half, half))


## Disc colours per state: Ink, rim light, rim shade, face, face light, cross.
const DISC_LOOKS: Dictionary[StringName, Array] = {
	&"normal": [UiPalette.INK, UiPalette.STRAW, UiPalette.TAN, UiPalette.DARK_OAK, UiPalette.OAK, UiPalette.CANDLE],
	&"hover": [UiPalette.INK, UiPalette.CANDLE, UiPalette.HONEY, UiPalette.OAK, UiPalette.TAN, UiPalette.CANDLE],
	&"pressed": [UiPalette.INK, UiPalette.HONEY, UiPalette.OAK, UiPalette.CHAR, UiPalette.DARK_OAK, UiPalette.STRAW],
	&"disabled": [UiPalette.INK, UiPalette.ASH, UiPalette.DUSK, UiPalette.SOOT, UiPalette.UMBRA, UiPalette.ASH],
}

static var _discs: Dictionary = {}


## The close disc as pixel art at game-pixel scale, cached: an Ink ring, a
## 2 px rim lit from the top (Straw over Tan, brass-like), an oak face with a
## lit upper edge, a 2 px Candle cross outlined in Ink, and a 1 px Ink shadow
## underneath. The disc is [param disc] + 2 px across (the old drawn size).
static func disc_texture(disc: int, state: StringName) -> Texture2D:
	var key: String = "%d|%s" % [disc, state]
	if _discs.has(key):
		return _discs[key]
	var tex := ImageTexture.create_from_image(disc_image(disc, state))
	_discs[key] = tex
	return tex


## The disc [Image] for [method disc_texture] (unit-testable: palette
## colours only, alpha 0 or 1).
static func disc_image(disc: int, state: StringName) -> Image:
	var look: Array = DISC_LOOKS.get(state, DISC_LOOKS[&"normal"])
	var d: int = maxi(disc, 8) + 2
	var img := Image.create_empty(d, d + 1, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var r: float = d / 2.0
	var inside := func(x: int, y: int) -> bool:
		var dx: float = x + 0.5 - r
		var dy: float = y + 0.5 - r
		return dx * dx + dy * dy <= r * r - 0.5
	# shadow first, one pixel down
	for y: int in d:
		for x: int in d:
			if inside.call(x, y):
				img.set_pixel(x, y + 1, look[0])
	for y: int in d:
		for x: int in d:
			if not inside.call(x, y):
				continue
			var depth: int = 0
			while depth < 4 and inside.call(x, y - depth - 1) and inside.call(x, y + depth + 1) \
					and inside.call(x - depth - 1, y) and inside.call(x + depth + 1, y):
				depth += 1
			var top: bool = y < r
			var c: Color
			if depth == 0:
				c = look[0]
			elif depth <= 2:
				c = look[1] if top else look[2]
			elif depth == 3 and top:
				c = look[4]
			else:
				c = look[3]
			img.set_pixel(x, y, c)
	# the cross: 2 px strokes, symmetric about the centre, with an Ink outline
	var k: int = maxi(2, floori(r * 0.4))
	var mid: int = floori(r)
	var stroke: Array[Vector2i] = []
	for j: int in range(mid - k - 1, mid + k + 1):
		for p: Vector2i in [Vector2i(j, j), Vector2i(j + 1, j)]:
			stroke.append(p)
			stroke.append(Vector2i(d - 1 - p.x, p.y))
	for p: Vector2i in stroke:
		for n: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var q: Vector2i = p + n
			if not stroke.has(q):
				img.set_pixelv(q, look[0])
	for p: Vector2i in stroke:
		img.set_pixelv(p, look[5])
	return img
