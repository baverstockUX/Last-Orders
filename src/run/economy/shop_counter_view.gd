class_name ShopCounterView
extends Control
## The merchant's alcove drawn in code: shelves of bottles and jars, a hooded
## shopkeeper with lantern-lit eyes who sways and blinks, a hanging lantern,
## and the oak counter the stock sits on. Palette colours only.

## The shopkeeper was tapped or clicked (owner playtest 2026-12-06); they
## nod as press feedback.
signal tapped

## Act 1 to 3 (shelf glass takes the act ramp).
var act: int = 1:
	set(v):
		act = v
		queue_redraw()
## Brief nod when something is bought (0 to 1, decays).
var nod: float = 0.0

var _t: float = 0.0


func _init() -> void:
	# Only the shopkeeper takes taps (see _has_point).
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


## The shopkeeper's tap target in local px (hood and shoulders), padded and
## grown to the 44 CSS px finger minimum.
func keeper_rect() -> Rect2:
	var counter_y: float = size.y - 18.0
	var r := Rect2(size.x * 0.5 - 46.0, counter_y - 84.0, 92.0, 86.0)
	return TapTargeting.ensure_min(r, TapTargeting.min_target_px(TapTargeting.MIN_TARGET_CSS, TapTargeting.live_css_scale()))


func _has_point(point: Vector2) -> bool:
	return keeper_rect().has_point(point)


func _gui_input(event: InputEvent) -> void:
	if TapTargeting.is_tap_press(event):
		accept_event()
		nod = 1.0
		tapped.emit()


func _process(delta: float) -> void:
	_t += delta
	nod = maxf(0.0, nod - delta * 3.0)
	queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	var ramp: Array = NodeUiKit.act_ramp(act)
	var counter_y: float = h - 18.0
	# Back wall and shelves.
	draw_rect(Rect2(0, 0, w, counter_y), NodeUiKit.CHAR)
	var breath: int = 1 if sin(_t * 2.1) > 0.0 else 0
	_halo(Vector2(roundf(w * 0.5 + 70), 29), 18 + breath * 2, NodeUiKit.DARK_OAK)
	for i: int in 3:
		var sy: float = 14.0 + float(i) * 26.0
		draw_rect(Rect2(8, sy + 16, w - 16, 3), NodeUiKit.DARK_OAK)
		draw_rect(Rect2(8, sy + 19, w - 16, 1), NodeUiKit.INK)
		# The board catches the lantern light where the pool falls on it.
		var halo_r: int = 18 + breath * 2
		var dy: float = sy + 16 - 29
		if absf(dy) <= halo_r:
			var half: float = floorf(sqrt(float(halo_r * halo_r) - dy * dy))
			draw_rect(Rect2(roundf(w * 0.5 + 70) - half, sy + 16, half * 2 + 1, 1), NodeUiKit.OAK)
		var x: float = 14.0 + float((i * 11) % 17)
		var k: int = 0
		while x < w - 24:
			if absf(x - w * 0.5) > 52:
				_bottle(Vector2(x, sy + 16), k + i, ramp)
			x += 15.0 + float((k * 7 + i * 3) % 9)
			k += 1
	# Hanging lantern: a stepped pool of warm light on the wall (solid
	# palette rings, whole pixels), breathing by one ring.
	var lx: float = roundf(w * 0.5 + 70)
	draw_rect(Rect2(lx, 0, 1, 22), NodeUiKit.ASH)
	draw_rect(Rect2(lx - 5, 22, 10, 14), NodeUiKit.INK)
	draw_rect(Rect2(lx - 4, 23, 8, 12), NodeUiKit.DARK_OAK)
	draw_rect(Rect2(lx - 3, 25, 6, 9), NodeUiKit.GOLD)
	draw_rect(Rect2(lx - 1, 27, 2, 5), NodeUiKit.SPARK)
	# Shopkeeper: hood, shoulders, eyes.
	var cx: float = w * 0.5
	var sway: float = roundf(sin(_t * 0.9) * 1.5)
	var dip: float = roundf(nod * 4.0)
	draw_colored_polygon(PackedVector2Array([Vector2(cx - 44, counter_y), Vector2(cx + 44, counter_y),
		Vector2(cx + 26 + sway, counter_y - 46 + dip), Vector2(cx - 26 + sway, counter_y - 46 + dip)]), NodeUiKit.WINE)
	draw_colored_polygon(PackedVector2Array([Vector2(cx - 20 + sway, counter_y - 44 + dip), Vector2(cx + 20 + sway, counter_y - 44 + dip),
		Vector2(cx + 14 + sway, counter_y - 72 + dip), Vector2(cx + sway, counter_y - 80 + dip), Vector2(cx - 14 + sway, counter_y - 72 + dip)]), NodeUiKit.BLOOD)
	draw_colored_polygon(PackedVector2Array([Vector2(cx - 11 + sway, counter_y - 50 + dip), Vector2(cx + 11 + sway, counter_y - 50 + dip),
		Vector2(cx + 8 + sway, counter_y - 68 + dip), Vector2(cx - 8 + sway, counter_y - 68 + dip)]), NodeUiKit.INK)
	var blink: bool = fmod(_t, 4.3) < 0.12
	if not blink:
		draw_rect(Rect2(cx - 6 + sway, counter_y - 60 + dip, 3, 2), NodeUiKit.GOLD)
		draw_rect(Rect2(cx + 3 + sway, counter_y - 60 + dip, 3, 2), NodeUiKit.GOLD)
	# Scales on the counter.
	draw_rect(Rect2(cx - 74, counter_y - 22, 1, 20), NodeUiKit.GOLD)
	var tilt: float = roundf(sin(_t * 1.3) * 2.0)
	# The beam as whole-pixel steps, so it stays on the pixel grid as it tips.
	for i: int in 28:
		var by: float = counter_y - 20 + roundf(lerpf(tilt, -tilt, float(i) / 27.0))
		draw_rect(Rect2(cx - 88 + i, by, 1, 1), NodeUiKit.GOLD)
	draw_rect(Rect2(cx - 92, counter_y - 16 + tilt, 8, 2), NodeUiKit.GOLD)
	draw_rect(Rect2(cx - 64, counter_y - 16 - tilt, 8, 2), NodeUiKit.GOLD)
	# Counter.
	draw_rect(Rect2(0, counter_y, w, h - counter_y), NodeUiKit.DARK_OAK)
	draw_rect(Rect2(0, counter_y, w, 2), NodeUiKit.HONEY)
	draw_rect(Rect2(0, counter_y + 2, w, 1), NodeUiKit.OAK)
	var px: float = 30.0
	while px < w:
		draw_rect(Rect2(px, counter_y + 6, 1, h - counter_y - 6), NodeUiKit.CHAR)
		px += 60.0


func _bottle(base: Vector2, k: int, ramp: Array) -> void:
	var tall: float = 8.0 + float(k % 4) * 2.0
	var colour: Color = [ramp[3], NodeUiKit.MOSS, NodeUiKit.WINE, ramp[4], NodeUiKit.ARCANE, NodeUiKit.HONEY][k % 6]
	if k % 5 == 3:
		draw_rect(Rect2(base.x - 4, base.y - 7, 8, 7), NodeUiKit.TAN)
		draw_rect(Rect2(base.x - 4, base.y - 8, 8, 1), NodeUiKit.STRAW)
		return
	draw_rect(Rect2(base.x - 3, base.y - tall, 6, tall), colour)
	draw_rect(Rect2(base.x - 1, base.y - tall - 3, 2, 3), NodeUiKit.DARK_OAK)
	draw_rect(Rect2(base.x - 2, base.y - tall + 1, 1, 2), NodeUiKit.CANDLE)


## A stepped disc of [param colour] (whole-pixel rows), for light pools.
func _halo(c: Vector2, r: int, colour: Color) -> void:
	for dy: int in range(-r, r + 1):
		var half: int = int(floor(sqrt(float(r * r - dy * dy))))
		draw_rect(Rect2(c.x - half, c.y + dy, half * 2 + 1, 1), colour)
