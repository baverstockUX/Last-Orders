class_name BossLanternProp
extends Node2D
## The Lantern-Keeper's lantern, drawn over his sprite: the chain from the
## tip of his crook down to the lantern, the lantern itself (frame =
## chains broken x frames per chain + flicker) and a soft hearth glow behind
## it. The lantern is the boss's moving hurtbox, so the view places it at the
## data points ([code]lantern_high[/code], [code]lantern_low[/code]) and this
## node only draws it. Two instances stack: the glow (no material) and the
## core (the enemy fx material, so hits flash it).

const P = preload("res://src/gameplay/enemies/visuals/enemy_palette.gd")

## True draws only the glow; false draws the chain and the lantern.
var glow_only: bool = false
## Crook tip and lantern centre, in the visual's local space (facing right).
var tip: Vector2 = Vector2(40, -171)
var at: Vector2 = Vector2(40, -150)
## Strip of lantern frames and one chain link.
var lantern_tex: Texture2D = null
var link_tex: Texture2D = null
var cell: Vector2i = Vector2i(40, 48)
var anchor: Vector2i = Vector2i(20, 28)
var frame: int = 0
## 0 resting to 1 flared (the Banked Fire tell).
var flare: float = 0.0
## Glow radius at rest and added at full flare, px.
var glow_px: float = 22.0
var glow_flare_px: float = 16.0


func _draw() -> void:
	if glow_only:
		var r: float = glow_px + glow_flare_px * flare
		draw_circle(at, r, Color(P.HEARTH[4], 0.16 + 0.12 * flare))
		draw_circle(at, r * 0.6, Color(P.HEARTH[5], 0.2 + 0.14 * flare))
		return
	if link_tex != null:
		var ring: Vector2 = at + Vector2(0, -float(anchor.y) + 4.0)
		var link_h: float = float(link_tex.get_height())
		var half := Vector2(float(link_tex.get_width()) * 0.5, link_h * 0.5)
		var n: int = maxi(1, ceili(tip.distance_to(ring) / link_h))
		for i: int in n + 1:
			draw_texture(link_tex, (tip.lerp(ring, float(i) / float(n)) - half).round())
	if lantern_tex != null:
		var count: int = maxi(1, lantern_tex.get_width() / cell.x)
		var f: int = clampi(frame, 0, count - 1)
		var dst := Rect2((at - Vector2(anchor)).round(), Vector2(cell))
		draw_texture_rect_region(lantern_tex, dst, Rect2(Vector2(f * cell.x, 0), Vector2(cell)))
