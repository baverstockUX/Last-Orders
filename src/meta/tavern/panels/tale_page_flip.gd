class_name TalePageFlip
extends Control
## The leaf that turns in the tale book. Drawn as whole-pixel polygons in
## palette colours so the turn keeps the art bible's pixel grid (no rotated
## or scaled textures). The leaf hinges on the spine: forward it lifts off
## the right page and lands on the left, back it does the mirror.
## Visual only: the panel swaps page contents before and after the turn.

signal landed

const P = preload("res://src/meta/tavern/tavern_palette.gd")

## Spine x in this control's space.
var spine_x: float = 292.0
## Top and bottom of the paper.
var page_top: float = 9.0
var page_bottom: float = 312.0
## Width of one page, spine to fore edge.
var page_width: float = 278.0
## How far the fore edge rises off the paper at the top of the arc.
var lift_px: float = 6.0

var _dir: int = 0
var _t: float = 1.0
var _seconds: float = 0.3
var _tex: ImageTexture


func _ready() -> void:
	visible = false
	set_process(false)


## Starts a turn: [param dir] 1 is forward (right to left), -1 back.
## Emits [signal landed] when the leaf is flat again.
func start(dir: int, seconds: float) -> void:
	_dir = signi(dir)
	_seconds = maxf(seconds, 0.01)
	_t = 0.0
	visible = true
	set_process(true)
	queue_redraw()


## True while a leaf is in the air.
func is_turning() -> bool:
	return _t < 1.0


func _process(delta: float) -> void:
	_t = minf(_t + delta / _seconds, 1.0)
	queue_redraw()
	if _t >= 1.0:
		set_process(false)
		visible = false
		landed.emit()


func _draw() -> void:
	if _dir == 0 or _t >= 1.0:
		return
	var img: Image = _leaf_image()
	if img == null:
		return
	if _tex == null or _tex.get_size() != Vector2(img.get_size()):
		_tex = ImageTexture.create_from_image(img)
	else:
		_tex.update(img)
	draw_texture(_tex, Vector2(0, 0))


## The leaf rendered at 1x into an image the size of this control, column
## by column, so every edge steps in whole game pixels (art bible 8.1).
func _leaf_image() -> Image:
	var w: int = int(size.x)
	var h: int = int(size.y)
	if w <= 0 or h <= 0:
		return null
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var e: float = ease(_t, -1.8)
	var theta: float = e * PI
	var c: float = cos(theta)
	var s: float = sin(theta)
	var side: float = float(_dir)
	var reach: float = page_width * c * side
	var fore: int = int(roundf(spine_x + reach))
	var spine: int = int(spine_x)
	var lift: float = roundf(lift_px * s)
	var front: bool = theta < PI * 0.5
	var paper: Color = P.W6 if front else P.W5
	var shade: Color = P.W5 if front else P.W4
	var span: int = fore - spine
	var n: int = absi(span)
	var step: int = signi(span) if span != 0 else 1
	# Shadow the leaf casts on the page beyond its fore edge.
	var shadow_w: int = int(roundf(16.0 * s))
	for k: int in shadow_w:
		var sx: int = fore + step * (k + 1)
		if sx > 0 and sx < w:
			img.fill_rect(Rect2i(sx, int(page_top), 1, int(page_bottom - page_top)), Color(P.N1, 0.2 * (1.0 - float(k) / float(maxi(shadow_w, 1)))))
	if n == 0:
		img.fill_rect(Rect2i(spine - 1, int(page_top - lift), 2, int(page_bottom - page_top + lift * 2.0)), P.N1)
		return img
	var gutter: int = int(roundf(lerpf(3.0, 18.0, s)))
	for k: int in n + 1:
		var x: int = spine + step * k
		if x < 0 or x >= w:
			continue
		var u: float = float(k) / float(n)
		# The leaf bows: the lift grows towards the fore edge.
		var dy: float = roundf(lift * u * u)
		var top: int = int(page_top - dy)
		var bot: int = int(page_bottom + dy)
		var col: Color = shade if k <= gutter else paper
		img.fill_rect(Rect2i(x, top, 1, bot - top), col)
		img.set_pixel(x, top, P.N1)
		img.set_pixel(x, bot - 1, P.N1)
		if k == n:
			img.fill_rect(Rect2i(x, top, 1, bot - top), P.N1)
		elif k == n - 1 and front:
			img.fill_rect(Rect2i(x, top + 1, 1, bot - top - 2), P.W5)
	return img
