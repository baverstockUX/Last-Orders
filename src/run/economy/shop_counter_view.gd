class_name ShopCounterView
extends Control
## The Merchant's stall drawn as 1:1 pixel art (art bible 8): a striped
## awning edge, the act's wall behind oak shelves of bottles, jars, scrolls
## and oddments, a hanging lantern whose flame burns in 6 frames at 100 ms
## (cold witch-light in Act 2, art bible 4.4), the hooded keeper with
## lantern-lit eyes who sways, breathes, blinks and nods, brass scales that
## tip, and the oak counter the stock sits on.

## The shopkeeper was tapped or clicked (owner playtest 2026-12-06); they
## nod as press feedback.
signal tapped

## Stall art size (drawn centred, its bottom on the view's bottom edge).
const STALL := Vector2i(640, 96)
## Keeper strip: cell, frames (idle, breath, blink, nod), top left in the
## stall art; hands just above the counter top.
const KEEPER_CELL := Vector2i(72, 66)
const KEEPER_AT := Vector2i(284, 13)
const HANDS_AT := Vector2i(284, 72)
const KEEPER_IDLE: int = 0
const KEEPER_BREATH: int = 1
const KEEPER_BLINK: int = 2
const KEEPER_NOD: int = 3
## Seconds between blinks, and how long one lasts.
const BLINK_EVERY_S: float = 4.3
const BLINK_S: float = 0.12
## Scales: cell, frames (tilt -2 to +2 px), top left in the stall art.
const SCALES_CELL := Vector2i(40, 28)
const SCALES_FRAMES: int = 5
const SCALES_AT := Vector2i(228, 51)
## Lantern: cell, frames, seconds per frame (art bible 6), top left.
const LANTERN_CELL := Vector2i(14, 20)
const LANTERN_FRAMES: int = 6
const LANTERN_FRAME_S: float = 0.1
const LANTERN_AT := Vector2i(383, 17)

## Act 1 to 3 (which wall, shelf glass and lantern flame).
var act: int = 1:
	set(v):
		act = clampi(v, 1, 3)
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


## The keeper's frame at time [param t] with nod [param nod_amount]: the
## nod wins, then a blink every [constant BLINK_EVERY_S], then a slow
## breath.
static func keeper_frame(t: float, nod_amount: float) -> int:
	if nod_amount > 0.25:
		return KEEPER_NOD
	if fmod(t, BLINK_EVERY_S) < BLINK_S:
		return KEEPER_BLINK
	return KEEPER_BREATH if sin(t * 1.6) > 0.35 else KEEPER_IDLE


## The keeper's sway at time [param t]: -1, 0 or 1 whole pixel.
static func keeper_sway(t: float) -> int:
	return roundi(sin(t * 0.9) * 1.2)


## The scales' frame at time [param t]: the beam tips through -2 to +2 px.
static func scales_frame(t: float) -> int:
	return clampi(roundi(sin(t * 1.3) * 2.0) + 2, 0, SCALES_FRAMES - 1)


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
	draw_rect(Rect2(Vector2.ZERO, size), NodeUiKit.INK)
	var at := Vector2(floorf((size.x - STALL.x) * 0.5), size.y - float(STALL.y))
	var stall: Texture2D = NodeBackdrop.art("bg_merchant-stall_act%d_640x96.png" % act)
	if stall != null:
		draw_texture(stall, at)
	var lantern: Texture2D = NodeBackdrop.art("prop_merchant-lantern_act%d_strip06.png" % act)
	NodeBackdrop.draw_cell(self, lantern, LANTERN_CELL, NodeBackdrop.loop_frame(_t, LANTERN_FRAMES, LANTERN_FRAME_S), at + Vector2(LANTERN_AT))
	var keeper: Texture2D = NodeBackdrop.art("char_merchant_idle_strip04.png")
	var sway := Vector2(keeper_sway(_t), 0)
	NodeBackdrop.draw_cell(self, keeper, KEEPER_CELL, keeper_frame(_t, nod), at + Vector2(KEEPER_AT) + sway)
	var counter: Texture2D = NodeBackdrop.art("prop_merchant-counter_640x96.png")
	if counter != null:
		draw_texture(counter, at)
	var hands: Texture2D = NodeBackdrop.art("prop_merchant-hands_72x8.png")
	if hands != null:
		draw_texture(hands, at + Vector2(HANDS_AT))
	var scales: Texture2D = NodeBackdrop.art("prop_merchant-scales_tilt_strip05.png")
	NodeBackdrop.draw_cell(self, scales, SCALES_CELL, scales_frame(_t), at + Vector2(SCALES_AT))
