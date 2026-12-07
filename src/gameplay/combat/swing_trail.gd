class_name SwingTrail
extends RefCounted
## Geometry of a melee swing trail (combat.md R12 feedback, art bible 7):
## where the pixel blocks of the arc sit so the trail matches the move's
## hitbox from data/weapons.json (size and offset from the feet, x forward).
## Pure logic: [SwingTrailFx] draws what this returns.
##
## Three shapes, picked from the hitbox:
## [br]- ARC: a slash. An ellipse about the hand whose tip is the far edge of
## the hitbox and whose top and bottom are the hitbox's.
## [br]- THRUST: a long thin hitbox (spear, rapier). A straight streak along
## its middle, from its near edge to its far edge.
## [br]- DOWN: a hitbox under the feet (the spear pogo). A half ellipse
## below the hitbox's top edge.
##
## Usage:
## [codeblock]
## var pts: PackedVector2Array = SwingTrail.points(move.size, move.offset, 0.0, 1.0, 3.0, 2.0)
## [/codeblock]

enum Shape { ARC, THRUST, DOWN }

## Height over width at or below which a hitbox reads as a thrust.
const THRUST_RATIO: float = 0.35
## Arc sweep in radians either side of straight ahead (top to bottom).
const ARC_HALF_SWEEP: float = 1.4


## The trail shape for a hitbox of [param size] centred at [param offset].
static func shape_for(size: Vector2, offset: Vector2) -> Shape:
	if absf(offset.x) < size.x * 0.25:
		return Shape.DOWN
	if size.y <= size.x * THRUST_RATIO:
		return Shape.THRUST
	return Shape.ARC


## How far forward of the feet the trail reaches: the hitbox's far edge.
static func reach(size: Vector2, offset: Vector2) -> float:
	return offset.x + size.x * 0.5


## The point [param k] (0 start of the swing, 1 its end) along the trail of
## a hitbox of [param size] at [param offset], facing right, before pixel
## snapping. [param reverse] swings bottom to top (every other light).
static func point_at(size: Vector2, offset: Vector2, k: float, reverse: bool = false) -> Vector2:
	var u: float = clampf(k, 0.0, 1.0)
	match shape_for(size, offset):
		Shape.THRUST:
			return Vector2(lerpf(offset.x - size.x * 0.5, reach(size, offset), u), offset.y)
		Shape.DOWN:
			var a: float = lerpf(PI, 0.0, u)
			return Vector2(offset.x + cos(a) * size.x * 0.5, offset.y - size.y * 0.5 + sin(a) * size.y)
	if reverse:
		u = 1.0 - u
	var ang: float = lerpf(-ARC_HALF_SWEEP, ARC_HALF_SWEEP, u)
	return Vector2(cos(ang) * reach(size, offset), offset.y + sin(ang) * size.y * 0.5)


## Pixel blocks of the trail between [param tail_k] and [param head_k] (0 to
## 1 along the swing), about [param step_px] apart, each snapped to a grid of
## [param pixel_px] and listed once, tail first.
static func points(size: Vector2, offset: Vector2, tail_k: float, head_k: float, step_px: float, pixel_px: float, reverse: bool = false) -> PackedVector2Array:
	var out := PackedVector2Array()
	var a: float = clampf(tail_k, 0.0, 1.0)
	var b: float = clampf(head_k, 0.0, 1.0)
	if b <= a:
		return out
	var length: float = maxf(reach(size, offset), size.y) * (2.0 if shape_for(size, offset) != Shape.THRUST else 1.0)
	var n: int = maxi(2, ceili(length * (b - a) / maxf(step_px, 1.0)))
	var grid: float = maxf(pixel_px, 1.0)
	var last := Vector2.INF
	for i: int in n + 1:
		var p: Vector2 = point_at(size, offset, lerpf(a, b, float(i) / float(n)), reverse)
		p = (p / grid).round() * grid
		if p != last:
			out.append(p)
			last = p
	return out


## The part of the swing lit [param t] seconds after its first active frame,
## as (tail, head) along the swing: the head starts [param head_start] of the
## way along (the cut is already moving on its first frame, so a hit-stop on
## that frame still shows an arc) and reaches the end after
## [param sweep_s] or the active frames, whichever is shorter; once the
## active frames end the tail follows it home over [param fade_s].
static func window(t: float, active_s: float, fade_s: float, sweep_s: float = -1.0, head_start: float = 0.0) -> Vector2:
	var sweep: float = active_s if sweep_s < 0.0 else minf(sweep_s, active_s)
	var head: float = 1.0 if sweep <= 0.0 else clampf(t / sweep, 0.0, 1.0)
	# Ease out: the blade is fastest at the start of the cut.
	head = 1.0 - (1.0 - head) * (1.0 - head)
	head = lerpf(clampf(head_start, 0.0, 1.0), 1.0, head)
	var tail: float = 0.0
	if t > active_s:
		tail = 1.0 if fade_s <= 0.0 else clampf((t - active_s) / fade_s, 0.0, 1.0)
	return Vector2(tail, head)


## Seconds a trail lives: the active frames plus the fade.
static func life(active_s: float, fade_s: float) -> float:
	return maxf(active_s, 0.0) + maxf(fade_s, 0.0)


## Opacity [param t] seconds in, stepped to [param steps] levels (no smooth
## fade: art bible pixel rule): whole through the active frames, then down a
## step at a time over [param fade_s].
static func alpha_at(t: float, active_s: float, fade_s: float, steps: int) -> float:
	if t <= active_s:
		return 1.0
	if fade_s <= 0.0 or t >= active_s + fade_s:
		return 0.0
	var n: int = maxi(steps, 1)
	var left: float = 1.0 - (t - active_s) / fade_s
	return float(ceili(left * float(n))) / float(n)


## Block size in px for the block [param index] of [param count] (tail
## first): one pixel at the tail growing to [param thickness_px] at the
## head, in whole multiples of [param pixel_px].
static func block_size(index: int, count: int, thickness_px: float, pixel_px: float) -> float:
	var grid: float = maxf(pixel_px, 1.0)
	var k: float = 1.0 if count <= 1 else float(index) / float(count - 1)
	return maxf(grid, roundf(lerpf(grid, maxf(thickness_px, grid), k) / grid) * grid)


## Trail thickness in px for [param weapon_id] from
## [param cfg] (balance.combat.fx.swing_trail); heavies and finishers are
## [code]heavy_thickness_mult[/code] thicker.
static func thickness(cfg: Dictionary, weapon_id: String, heavy: bool) -> float:
	var base: float = float(_weapon(cfg, weapon_id).get("thickness_px", 4.0))
	return base * (float(cfg.get("heavy_thickness_mult", 1.5)) if heavy else 1.0)


## Trail colour for [param weapon_id] from [param cfg]: a [CombatPalette]
## colour name per weapon; a crit swing takes [code]crit_colour[/code] (Spark).
static func colour(cfg: Dictionary, weapon_id: String, crit: bool) -> Color:
	var name: String = String(cfg.get("crit_colour", "SPARK")) if crit else String(_weapon(cfg, weapon_id).get("colour", "CANDLE"))
	var consts: Dictionary = (CombatPalette as Script).get_script_constant_map()
	var c: Variant = consts.get(name)
	return c if c is Color else CombatPalette.CANDLE


static func _weapon(cfg: Dictionary, weapon_id: String) -> Dictionary:
	var weapons: Variant = cfg.get("weapons", {})
	if weapons is Dictionary and (weapons as Dictionary).get(weapon_id) is Dictionary:
		return weapons[weapon_id]
	var fallback: Variant = cfg.get("default", {})
	return fallback if fallback is Dictionary else {}
