class_name PopupStack
extends RefCounted
## Where the HUD's combat text goes (hud-and-menus.md rule 4 and Edge Cases
## "Two pop-ups at once"): every roll word above the player (crits, fumbles,
## save cards, LEVEL UP) shares one column, the newest nearest the head, and
## older ones are pushed up so no two ever overlap, whatever their size or
## how far each has risen; the column steps aside from the room banner. Pure maths in viewport px, whole pixels;
## unit-tested. [Hud] moves its [RollPopup]s to these places each frame.
## [codeblock]
## var at: PackedVector2Array = PopupStack.place(Vector2(320, 240),
##     [Vector2(120, 30), Vector2(180, 18)], PackedFloat32Array([6.0, 0.0]), 2.0, Rect2(0, 0, 640, 360))
## [/codeblock]


## Top-left corners for popups of [param sizes] (oldest first) stacked over
## [param anchor] (the point the newest popup's bottom centre sits on). Each
## popup lifts by its own rise in [param rises] (how far it has floated so
## far) but never below the popup under it: its bottom stays at least
## [param gap] px above that one's top. The column is centred on the anchor,
## kept inside [param bounds] sideways, and moved down as a whole when it
## would leave the top of [param bounds]. When the column would cover
## [param obstacle] (the room banner), it steps sideways as a whole to the
## side of the obstacle nearest the anchor (the other side if that one is
## off screen), so combat text and the banner never overlap.
static func place(anchor: Vector2, sizes: Array[Vector2], rises: PackedFloat32Array, gap: float, bounds: Rect2,
		obstacle: Rect2 = Rect2()) -> PackedVector2Array:
	var n: int = sizes.size()
	var out := PackedVector2Array()
	out.resize(n)
	var limit: float = INF
	for i: int in range(n - 1, -1, -1):
		var sz: Vector2 = sizes[i]
		var rise: float = rises[i] if i < rises.size() else 0.0
		var bottom: float = minf(anchor.y - maxf(rise, 0.0), limit)
		var top: float = floorf(bottom - sz.y)
		var x: float = roundf(anchor.x - sz.x / 2.0)
		x = clampf(x, bounds.position.x, maxf(bounds.position.x, bounds.end.x - sz.x))
		out[i] = Vector2(x, top)
		limit = top - gap
	if n > 0 and out[0].y < bounds.position.y:
		var drop: float = bounds.position.y - out[0].y
		for i: int in n:
			out[i].y += drop
	if n > 0 and obstacle.has_area() and hits(out, sizes, obstacle.grow(gap)):
		var dx: float = sidestep(out, sizes, obstacle, anchor.x, gap, bounds)
		for i: int in n:
			out[i].x += dx
	return out


## How far (whole px) to move a column at [param positions] with
## [param sizes] sideways so it clears [param obstacle] by [param gap]:
## towards the side nearest [param anchor_x], or the other side when the
## near one would leave [param bounds]; 0 when neither side fits.
static func sidestep(positions: PackedVector2Array, sizes: Array[Vector2], obstacle: Rect2, anchor_x: float,
		gap: float, bounds: Rect2) -> float:
	var col := Rect2(positions[0], sizes[0])
	for i: int in range(1, positions.size()):
		col = col.merge(Rect2(positions[i], sizes[i]))
	var to_left: float = floorf(obstacle.position.x - gap - col.end.x)
	var to_right: float = ceilf(obstacle.end.x + gap - col.position.x)
	var left_fits: bool = col.position.x + to_left >= bounds.position.x
	var right_fits: bool = col.end.x + to_right <= bounds.end.x
	var prefer_left: bool = anchor_x < obstacle.get_center().x
	if prefer_left and left_fits:
		return to_left
	if not prefer_left and right_fits:
		return to_right
	if left_fits:
		return to_left
	if right_fits:
		return to_right
	return 0.0


## True when any two of the rects ([param positions] with [param sizes])
## overlap. Used by the tests and the debug bench.
static func any_overlap(positions: PackedVector2Array, sizes: Array[Vector2]) -> bool:
	for i: int in positions.size():
		var a := Rect2(positions[i], sizes[i])
		for j: int in range(i + 1, positions.size()):
			if a.intersects(Rect2(positions[j], sizes[j])):
				return true
	return false


## True when any popup at [param positions] with [param sizes] touches
## [param rect] (a room banner, say), so the banner can make way.
static func hits(positions: PackedVector2Array, sizes: Array[Vector2], rect: Rect2) -> bool:
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return false
	for i: int in positions.size():
		if Rect2(positions[i], sizes[i]).intersects(rect):
			return true
	return false


## Which popups to drop, oldest first, so that at most [param max_shown]
## stay: the indices [0, count - max_shown).
static func overflow(count: int, max_shown: int) -> int:
	return maxi(count - maxi(max_shown, 1), 0)
