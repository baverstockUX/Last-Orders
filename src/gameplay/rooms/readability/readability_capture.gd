class_name ReadabilityCapture
extends RefCounted
## Debug measuring of one captured combat room frame (scorecard lane
## room-readability, baseline and after numbers): mean luma of the back wall
## (open cells), of the play plane (walkable surface cells), of the hero and
## of each enemy, plus each figure's contrast against the ring of background
## around it. Regions come from the room layout and the bodies, mapped to
## image pixels through the canvas transform, so the same call measures any
## room, act or zoom. The combat room calls it for [code]--readability=PATH[/code]
## next to [code]--room-shot[/code] (debug builds only).

## Game pixels kept clear of the HUD at the top and the key hint bar at the
## bottom of the 640 x 360 view.
const HUD_TOP_PX: float = 40.0
const HUD_BOTTOM_PX: float = 26.0
## Ring width around a figure, in game pixels.
const RING_PX: int = 8
## Sampling step in image pixels (the capture is 2 image px per game px at 1280 x 720).
const STEP: int = 2


## Art round 4: each figure's ring is the background above and beside it
## (no band under the feet) less every solid cell, so the lit floor a figure
## stands on no longer counts as the background behind it; an enemy entry
## may carry "rect", the world rect its sprite actually covers, in place of
## the body box (a boss's art is wider than its body).
## Measures [param img]. [param layout]: the room; [param world_to_image]:
## world to image pixels; [param view_px]: the view in game pixels (640 x
## 360); [param hero]: the player node (feet origin, [param hero_size]);
## [param enemies]: [{"id": String, "pos": Vector2 feet, "size": Vector2}].
## Art round 7 ([lane:combat]): [param hero_points] (world px, from
## [method drawn_points]) measures the hero by his own opaque pixels, as
## every enemy already is, rather than by the dark air in his body box.
static func measure(img: Image, layout: RoomLayout, world_to_image: Transform2D, view_px: Vector2, hero: Vector2, hero_size: Vector2, enemies: Array[Dictionary], hero_points: PackedVector2Array = PackedVector2Array()) -> Dictionary:
	var scale: float = float(img.get_width()) / maxf(view_px.x, 1.0)
	var safe := Rect2i(0, int(HUD_TOP_PX * scale), img.get_width(), img.get_height() - int((HUD_TOP_PX + HUD_BOTTOM_PX) * scale))
	var figures: Array = []
	var hero_rect: Rect2i = ReadabilityProbe.to_image_rect(_feet_rect(hero, hero_size), world_to_image)
	figures.append(hero_rect.grow(int(2 * scale)))
	var enemy_rects: Array[Rect2i] = []
	for e: Dictionary in enemies:
		var world_rect: Rect2 = e["rect"] if e.get("rect") is Rect2 else _feet_rect(e["pos"], e["size"])
		var r: Rect2i = ReadabilityProbe.to_image_rect(world_rect, world_to_image)
		enemy_rects.append(r)
		figures.append(r.grow(int(2 * scale)))
	var wall: Array = []
	var plane: Array = []
	# Art round 4: solid cells are the floor and ledges, never the background
	# behind a figure; the figure rings leave them out.
	var solids: Array = []
	var t: float = float(RoomLayout.TILE_PX)
	for y: int in layout.height:
		for x: int in layout.width:
			var cell := Vector2i(x, y)
			var r: Rect2i = ReadabilityProbe.to_image_rect(Rect2(Vector2(x, y) * t, Vector2(t, t)), world_to_image).intersection(safe)
			if r.size.x <= 0 or r.size.y <= 0:
				continue
			var open: bool = not layout.is_solid(cell) and not layout.is_oneway(cell) and not layout.is_water(cell)
			if layout.is_solid(cell):
				solids.append(r)
			if open:
				wall.append(r)
			elif layout.is_solid(cell) and y > 0 and not layout.is_solid(cell + Vector2i.UP):
				plane.append(r)
	var out: Dictionary = {
		"wall": snappedf(ReadabilityProbe.mean_luma(img, wall, figures, STEP), 0.001),
		"plane": snappedf(ReadabilityProbe.mean_luma(img, plane, figures, STEP), 0.001),
	}
	var ring_exclude: Array = figures + solids
	var h: Dictionary = ReadabilityProbe.figure(img, hero_rect, int(RING_PX * scale), STEP, ring_exclude, true)
	if not hero_points.is_empty():
		_figure_from_points(h, img, hero_points, world_to_image)  # [lane:combat] art round 7
	out["hero"] = _rounded(h)
	var list: Array = []
	var lum: float = 0.0
	var ratio: float = 0.0
	var n: int = 0
	for i: int in enemies.size():
		var er: Rect2 = measured_rect(enemy_rects[i], safe)  # [lane:combat] art round 6: a boss wider than the safe box still counts
		if er.size.x <= 0.0:
			continue
		var f: Dictionary = ReadabilityProbe.figure(img, er, int(RING_PX * scale), STEP, ring_exclude, true)
		if enemies[i].get("points") is PackedVector2Array:
			_figure_from_points(f, img, enemies[i]["points"], world_to_image)
		f["id"] = enemies[i]["id"]
		list.append(_rounded(f))
		lum += float(f["luma"])
		ratio += float(f["ratio"])
		n += 1
	out["enemies"] = list
	out["enemy_luma"] = snappedf(lum / n, 0.001) if n > 0 else -1.0
	out["enemy_ratio"] = snappedf(ratio / n, 0.01) if n > 0 else 0.0
	out["enemies_on_screen"] = n
	return out


## One line for logs and the evidence notes.
static func summary(m: Dictionary) -> String:
	var hero: Dictionary = m.get("hero", {})
	return "wall %.3f plane %.3f hero %.3f (bright %.3f, ratio %.2f) enemies %.3f (ratio %.2f, %d on screen)" % [
		float(m.get("wall", -1.0)), float(m.get("plane", -1.0)), float(hero.get("luma", -1.0)),
		float(hero.get("bright", -1.0)), float(hero.get("ratio", 0.0)),
		float(m.get("enemy_luma", -1.0)), float(m.get("enemy_ratio", 0.0)), int(m.get("enemies_on_screen", 0))]


## Art round 4: replaces "luma", "bright", "ratio" and "gap" in [param f]
## with values from the figure's own opaque pixels ([param points], world
## px) rather than its bounding box, so the dark air inside a boss's box
## does not count as the boss.
static func _figure_from_points(f: Dictionary, img: Image, points: PackedVector2Array, xf: Transform2D) -> void:
	var vals: PackedFloat32Array = PackedFloat32Array()
	var bounds := Rect2i(Vector2i.ZERO, img.get_size())
	var total: float = 0.0
	for p: Vector2 in points:
		var q: Vector2i = Vector2i((xf * p).floor())
		if bounds.has_point(q):
			var l: float = ReadabilityProbe.luma(img.get_pixelv(q))
			vals.append(l)
			total += l
	if vals.is_empty() or float(f.get("ring", -1.0)) < 0.0:
		return
	vals.sort()
	var bright: float = vals[clampi(int(floorf(0.9 * float(vals.size() - 1) + 0.5)), 0, vals.size() - 1)]
	var ring: float = float(f["ring"])
	f["luma"] = total / float(vals.size())
	f["bright"] = bright
	f["ratio"] = ReadabilityProbe.contrast_ratio(bright, ring)
	f["gap"] = bright - ring


## Art round 6 ([lane:combat]): the part of figure box [param r] to
## measure inside the [param safe] box: all of it when it fits, the overlap
## when at least half of it is inside (a big boss framed whole but wider
## than the safe box), else an empty rect (off screen: not counted).
static func measured_rect(r: Rect2, safe: Rect2) -> Rect2:
	if safe.encloses(r):
		return r
	var o: Rect2 = r.intersection(safe)
	if o.get_area() >= r.get_area() * 0.5 and o.get_area() > 0.0:
		return o
	return Rect2()


## Art round 4: world points at the centres of the opaque texels (every
## [param step] texels) of [param node]'s visible sprites right now, for
## [method _figure_from_points]. Debug captures only.
static func drawn_points(node: Node, step: int = 2) -> PackedVector2Array:
	var out := PackedVector2Array()
	var stack: Array[Node] = [node]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		stack.append_array(n.get_children())
		if not (n is AnimatedSprite2D) or not (n as AnimatedSprite2D).is_visible_in_tree():
			continue
		var spr: AnimatedSprite2D = n
		if spr.sprite_frames == null or not spr.sprite_frames.has_animation(spr.animation):
			continue
		var tex: Texture2D = spr.sprite_frames.get_frame_texture(spr.animation, spr.frame)
		var img: Image = tex.get_image() if tex != null else null
		if img == null or img.is_empty():
			continue
		if img.is_compressed():
			img.decompress()
		var origin: Vector2 = (-Vector2(img.get_size()) * 0.5 if spr.centered else Vector2.ZERO) + spr.offset
		for y: int in range(0, img.get_height(), maxi(step, 1)):
			for x: int in range(0, img.get_width(), maxi(step, 1)):
				if img.get_pixel(x, y).a > 0.5:
					out.append(spr.global_transform * (origin + Vector2(x, y) + Vector2(0.5, 0.5)))
	return out


static func _feet_rect(feet: Vector2, size: Vector2) -> Rect2:
	return Rect2(feet - Vector2(size.x * 0.5, size.y), size)


static func _rounded(f: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k: Variant in f:
		var v: Variant = f[k]
		out[k] = snappedf(float(v), 0.001) if v is float else v
	return out


## Art round 4: the world rect the opaque pixels of [param node]'s visible
## sprites cover right now (the frame's used rect), or an empty rect when
## it has no sprite with readable pixels. Debug captures only.
static func drawn_rect(node: Node) -> Rect2:
	var out := Rect2()
	var any: bool = false
	var stack: Array[Node] = [node]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		stack.append_array(n.get_children())
		if not (n is AnimatedSprite2D) or not (n as AnimatedSprite2D).is_visible_in_tree():
			continue
		var spr: AnimatedSprite2D = n
		if spr.sprite_frames == null or not spr.sprite_frames.has_animation(spr.animation):
			continue
		var tex: Texture2D = spr.sprite_frames.get_frame_texture(spr.animation, spr.frame)
		var img: Image = tex.get_image() if tex != null else null
		if img == null or img.is_empty():
			continue
		var used: Rect2i = img.get_used_rect()
		if used.size.x <= 0 or used.size.y <= 0:
			continue
		var origin: Vector2 = -Vector2(img.get_size()) * 0.5 if spr.centered else Vector2.ZERO
		origin += spr.offset
		var a: Vector2 = spr.global_transform * (origin + Vector2(used.position))
		var b: Vector2 = spr.global_transform * (origin + Vector2(used.end))
		var r := Rect2(Vector2(minf(a.x, b.x), minf(a.y, b.y)), (a - b).abs())
		out = r if not any else out.merge(r)
		any = true
	return out
