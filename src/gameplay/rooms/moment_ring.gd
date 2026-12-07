class_name MomentRing
extends Node2D
## The level-up burst: a ring spreading from the hero with short spokes
## ahead of it, drawn in code in the master palette (Straw ring over Ink, a Gold
## inner line, Candle spokes and core). [RoomMoments] sets [member progress] each frame; the
## ring fades as it spreads. No texture, no particles, no flash of the whole
## screen, so it is safe under Reduce flashing at a lower [member alpha].

## 0 (just born) to 1 (gone).
var progress: float = 0.0:
	set(value):
		progress = clampf(value, 0.0, 1.0)
		queue_redraw()
## Radius reached at progress 1, in px.
var radius_px: float = 60.0
## Ring thickness at birth, in px.
var width_px: float = 3.0
## How many spokes fly ahead of the ring.
var spokes: int = 8
## Overall opacity (lower under Reduce flashing).
var alpha: float = 1.0


## The ring radius at [param k] (0 to 1): fast out, soft stop.
static func radius_at(k: float, full_radius: float) -> float:
	return full_radius * CameraPush.ease_out(k)


## The ring opacity at [param k]: full at birth, holding bright, gone at 1.
static func alpha_at(k: float) -> float:
	var u: float = clampf(k, 0.0, 1.0)
	return 1.0 - u * u


func _draw() -> void:
	if progress >= 1.0:
		return
	var r: float = radius_at(progress, radius_px)
	var a: float = alpha_at(progress) * alpha
	var w: float = maxf(1.0, roundf(width_px * (1.0 - progress * 0.6)))
	var points: int = 48
	# Ink under the ring so it reads on bright and dark rooms alike.
	draw_arc(Vector2.ZERO, r, 0.0, TAU, points, Color(RoomPalette.INK, a * 0.6), w + 2.0, false)
	draw_arc(Vector2.ZERO, r, 0.0, TAU, points, Color(RoomPalette.STRAW, a), w, false)
	if r > w + 6.0:
		draw_arc(Vector2.ZERO, r - w - 3.0, 0.0, TAU, points, Color(RoomPalette.GOLD, a * 0.7), 1.0, false)
	for i: int in spokes:
		var dir: Vector2 = Vector2.RIGHT.rotated(TAU * (float(i) + 0.5) / float(maxi(spokes, 1)))
		var from: Vector2 = (dir * (r + 5.0)).round()
		var to: Vector2 = (dir * (r + 5.0 + 12.0 * (1.0 - progress))).round()
		draw_line(from, to, Color(RoomPalette.CANDLE, a), 2.0, false)
	# The core glow: a small filled disc that is gone by a third of the way.
	var core: float = 1.0 - clampf(progress * 3.0, 0.0, 1.0)
	if core > 0.0:
		draw_circle(Vector2.ZERO, 12.0 * core + 2.0, Color(RoomPalette.CANDLE, core * alpha * 0.8))
