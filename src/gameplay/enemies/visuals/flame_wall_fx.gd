class_name FlameWallFx
extends RefCounted
## The painted fire wall of a boss floor eruption (Banked Fire's bands, the
## Roulette Floor's red segments): a looping strip that tiles sideways, in
## the style of the painted combat effects (assets/art/vfx/). The strip and
## its numbers (cell, frames, frame time) come from the sidecar written by
## assets/art/_wip/polish_b/bosses/flame_wall.py; nothing here is tuned in
## code. The cell's bottom rows are an ember bed that lies on the floor
## surface; the flames rise out of it tips first (only their top rows are
## shown), and both ends of a wall taper.
##
## Usage (inside a CanvasItem's _draw):
## [codeblock]
## if not FlameWallFx.draw(self, rect, height, live_t):
##     pass  # strip missing: draw the old flat shape
## [/codeblock]

const SIDECAR: String = "res://assets/art/vfx/hazard_flame-wall.json"
const DIR: String = "res://assets/art/vfx/"
## Width of one floor sample under a wall (a room tile).
const FLOOR_STEP: int = 16
## How far above a band's bottom edge the floor is looked for.
const FLOOR_REACH_PX: int = 96

static var _spec: Dictionary = {}
static var _texture: Texture2D = null
static var _loaded: bool = false


## The strip's sidecar ({"file", "frames", "cell", "frame_s"}), or empty
## when it is missing.
static func spec() -> Dictionary:
	_load()
	return _spec


## The strip frame shown [param t] seconds in (it loops).
static func frame_at(t: float, frame_s: float, frames: int) -> int:
	if frames <= 0:
		return 0
	return posmod(int(floorf(maxf(t, 0.0) / maxf(frame_s, 0.01))), frames)


## The pieces that cover a wall [param width] px wide and [param height] px
## tall with cells of [param cell]: each is [x offset from the wall's left
## edge, width of the piece, source x inside the cell]. The tiling is
## centred, so both ends are cut the same.
static func pieces(width: float, cell: Vector2i) -> Array:
	var out: Array = []
	var w: int = maxi(0, roundi(width))
	if w == 0 or cell.x <= 0:
		return out
	var count: int = int(ceil(float(w) / float(cell.x)))
	@warning_ignore("integer_division")
	var start: int = -((count * cell.x - w) / 2)
	for i: int in count:
		var x0: int = start + i * cell.x
		var a: int = maxi(x0, 0)
		var b: int = mini(x0 + cell.x, w)
		if b > a:
			out.append([a, b - a, a - x0])
	return out


## Flame height of the column that starts [param x] px from the wall's left
## edge, in a wall [param width] px wide whose flames stand [param h] px
## tall: full in the middle, sinking over the last [param cap] px at each
## end so the wall tapers instead of stopping in a vertical cut.
static func column_height(x: int, width: int, h: int, cap: int) -> int:
	if cap <= 0:
		return h
	var d: float = minf(float(x) + 1.0, float(width - x) - 1.0)
	return roundi(float(h) * sqrt(clampf(d / float(cap), 0.0, 1.0)))


## The floor y under each [constant FLOOR_STEP] px of a wall that fills
## [param r]'s width: the first solid surface found from one cell height
## above [param r]'s bottom edge down to it, or that bottom edge when there
## is none. Cosmetic only (where the wall is drawn, not where it hurts).
static func floors(space: PhysicsDirectSpaceState2D, r: Rect2) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var reach: float = float(FLOOR_REACH_PX)
	var n: int = maxi(1, int(ceil(r.size.x / float(FLOOR_STEP))))
	for i: int in n:
		var x: float = minf(r.position.x + (float(i) + 0.5) * float(FLOOR_STEP), r.end.x - 1.0)
		out.append(EnemyAim.ground_y(space, Vector2(x, r.end.y - reach), reach, r.end.y))
	return out


## Draws the wall on [param ci]: it fills [param r]'s width and is
## [param height] px tall (capped at the cell height), [param t] seconds
## into its life. Its ember bed lies on the floor surface: on
## [param floor_ys] (from [method floors]) when given, otherwise on
## [param r]'s bottom edge. Both ends taper. Returns false, having drawn
## nothing, when the strip is not there.
static func draw(ci: CanvasItem, r: Rect2, height: float, t: float, floor_ys: PackedFloat32Array = PackedFloat32Array()) -> bool:
	_load()
	if _texture == null or _spec.is_empty():
		return false
	var cell := Vector2i(int(_spec["cell"][0]), int(_spec["cell"][1]))
	var bed: int = clampi(int(_spec.get("bed", 0)), 0, cell.y)
	var cap: int = int(_spec.get("cap", 0))
	var step: int = maxi(1, int(_spec.get("slice", 2)))
	var total: int = clampi(roundi(height), 0, cell.y)
	if total <= 0:
		return true
	# The bed shows first (it grows to its full depth), then the flames rise out of it tips first.
	var bed_now: int = mini(bed, total)
	var h: int = total - bed_now
	var frame: int = frame_at(t, float(_spec["frame_s"]), int(_spec["frames"]))
	var left: float = roundf(r.position.x)
	var w: int = maxi(0, roundi(r.size.x))
	for p: Variant in pieces(r.size.x, cell):
		var piece: Array = p
		var x: int = int(piece[0])
		var end: int = x + int(piece[1])
		while x < end:
			# One run: columns that share a flame height and a floor, so the middle of a wall is one draw.
			var hx: int = column_height(x, w, h, cap)
			var fy: float = _floor_under(floor_ys, x, r.end.y)
			var run: int = step
			while x + run < end and column_height(x + run, w, h, cap) == hx and is_equal_approx(_floor_under(floor_ys, x + run, r.end.y), fy):
				run += step
			run = mini(run, end - x)
			var sx: float = float(frame * cell.x + int(piece[2]) + x - int(piece[0]))
			@warning_ignore("integer_division")
			var bx: int = bed_now if hx * 2 >= h else bed_now / 2
			var base: float = roundf(fy)
			if hx > 0:
				ci.draw_texture_rect_region(_texture, Rect2(left + float(x), base - float(bx + hx), float(run), float(hx)), Rect2(sx, 0.0, float(run), float(hx)))
			if bx > 0:
				ci.draw_texture_rect_region(_texture, Rect2(left + float(x), base - float(bx), float(run), float(bx)), Rect2(sx, float(cell.y - bx), float(run), float(bx)))
			x += run
	return true


static func _floor_under(floor_ys: PackedFloat32Array, x: int, fallback: float) -> float:
	if floor_ys.is_empty():
		return fallback
	@warning_ignore("integer_division")
	return floor_ys[clampi(x / FLOOR_STEP, 0, floor_ys.size() - 1)]


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	if not FileAccess.file_exists(SIDECAR):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SIDECAR))
	if not (parsed is Dictionary):
		return
	var d: Dictionary = parsed
	var cell: Variant = d.get("cell", [])
	if not (cell is Array) or (cell as Array).size() != 2 or int(d.get("frames", 0)) <= 0:
		return
	var path: String = DIR + str(d.get("file", ""))
	if not ResourceLoader.exists(path):
		return
	_texture = load(path) as Texture2D
	if _texture != null:
		_spec = d
