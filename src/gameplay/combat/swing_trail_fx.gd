class_name SwingTrailFx
extends Node2D
## Draws the swing trail of the owner's current melee move: pixel blocks
## along the [SwingTrail] shape of the move's hitbox, sweeping out over the
## active frames and fading over balance.combat.fx.swing_trail_s. A child of
## the fighter, so the trail travels with a lunge. The owner advances it with
## combat time ([method advance]), so it holds through a hit-stop.
##
## Usage:
## [codeblock]
## trail.start(move, facing, SwingTrail.colour(cfg, weapon_id, crit), SwingTrail.thickness(cfg, weapon_id, move.is_finisher), 0.12)
## trail.advance(dt)
## [/codeblock]

## balance.combat.fx.swing_trail (pixel_px, step_px, sweep_s, head_start, alpha, alpha_steps).
var cfg: Dictionary = {}

var _size: Vector2 = Vector2.ZERO
var _offset: Vector2 = Vector2.ZERO
var _facing: int = 1
var _both_sides: bool = false
var _reverse: bool = false
var _colour: Color = CombatPalette.CANDLE
var _thickness: float = 4.0
var _active_s: float = 0.0
var _fade_s: float = 0.12
var _t: float = 0.0
var _live: bool = false


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	material = TellMarks.unshaded_material()  # [lane:combat] art round 9: Candle samples Candle, no light lifts it to white
	# Over the fighter and whatever the swing passes through.
	z_index = int(cfg.get("z_index", 1))


## Starts the trail of [param move] facing [param facing] (1 or -1) in
## [param colour], [param thickness_px] thick at the head, fading over
## [param fade_s] once the active frames end. Replaces a running trail.
func start(move: AttackMove, facing: int, colour: Color, thickness_px: float, fade_s: float) -> void:
	if move == null:
		return
	_size = move.size
	_offset = move.offset
	_facing = 1 if facing >= 0 else -1
	_both_sides = move.both_sides
	_reverse = move.combo_index >= 0 and move.combo_index % 2 == 1
	_colour = colour
	_thickness = thickness_px
	_active_s = move.active
	_fade_s = fade_s
	_t = 0.0
	_live = true
	queue_redraw()


## Advances [param dt] seconds of combat time.
func advance(dt: float) -> void:
	if not _live:
		return
	_t += maxf(dt, 0.0)
	if _t >= SwingTrail.life(_active_s, _fade_s):
		_live = false
	queue_redraw()


## Drops the trail at once (dash cancel, hurt, death).
func clear() -> void:
	if _live:
		_live = false
		queue_redraw()


## True while a trail is drawn.
func is_live() -> bool:
	return _live


func _draw() -> void:
	if not _live:
		return
	var grid: float = maxf(float(cfg.get("pixel_px", 2.0)), 1.0)
	var win: Vector2 = SwingTrail.window(_t, _active_s, _fade_s, float(cfg.get("sweep_s", -1.0)), float(cfg.get("head_start", 0.0)))
	var pts: PackedVector2Array = SwingTrail.points(_size, _offset, win.x, win.y, float(cfg.get("step_px", 3.0)), grid, _reverse)
	if pts.is_empty():
		return
	var alpha: float = float(cfg.get("alpha", 0.85)) * SwingTrail.alpha_at(_t, _active_s, _fade_s, int(cfg.get("alpha_steps", 4)))
	var edge := Color(_colour, alpha)
	var core := Color(CombatPalette.CANDLE, alpha)
	var n: int = pts.size()
	var sides: Array[int] = [_facing]
	if _both_sides:
		sides.append(-_facing)
	for side: int in sides:
		for i: int in n:
			var s: float = SwingTrail.block_size(i, n, _thickness, grid)
			var p := Vector2(pts[i].x * float(side), pts[i].y)
			draw_rect(Rect2(p - Vector2(s, s) * 0.5, Vector2(s, s)).abs(), edge)
		# A bright core along the head third: the blade's edge.
		for i: int in range(n * 2 / 3, n):
			var p := Vector2(pts[i].x * float(side), pts[i].y)
			draw_rect(Rect2(p - Vector2(grid, grid) * 0.5, Vector2(grid, grid)), core)
