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


## Measures [param img]. [param layout]: the room; [param world_to_image]:
## world to image pixels; [param view_px]: the view in game pixels (640 x
## 360); [param hero]: the player node (feet origin, [param hero_size]);
## [param enemies]: [{"id": String, "pos": Vector2 feet, "size": Vector2}].
static func measure(img: Image, layout: RoomLayout, world_to_image: Transform2D, view_px: Vector2, hero: Vector2, hero_size: Vector2, enemies: Array[Dictionary]) -> Dictionary:
	var scale: float = float(img.get_width()) / maxf(view_px.x, 1.0)
	var safe := Rect2i(0, int(HUD_TOP_PX * scale), img.get_width(), img.get_height() - int((HUD_TOP_PX + HUD_BOTTOM_PX) * scale))
	var figures: Array = []
	var hero_rect: Rect2i = ReadabilityProbe.to_image_rect(_feet_rect(hero, hero_size), world_to_image)
	figures.append(hero_rect.grow(int(2 * scale)))
	var enemy_rects: Array[Rect2i] = []
	for e: Dictionary in enemies:
		var r: Rect2i = ReadabilityProbe.to_image_rect(_feet_rect(e["pos"], e["size"]), world_to_image)
		enemy_rects.append(r)
		figures.append(r.grow(int(2 * scale)))
	var wall: Array = []
	var plane: Array = []
	var t: float = float(RoomLayout.TILE_PX)
	for y: int in layout.height:
		for x: int in layout.width:
			var cell := Vector2i(x, y)
			var r: Rect2i = ReadabilityProbe.to_image_rect(Rect2(Vector2(x, y) * t, Vector2(t, t)), world_to_image).intersection(safe)
			if r.size.x <= 0 or r.size.y <= 0:
				continue
			var open: bool = not layout.is_solid(cell) and not layout.is_oneway(cell) and not layout.is_water(cell)
			if open:
				wall.append(r)
			elif layout.is_solid(cell) and y > 0 and not layout.is_solid(cell + Vector2i.UP):
				plane.append(r)
	var out: Dictionary = {
		"wall": snappedf(ReadabilityProbe.mean_luma(img, wall, figures, STEP), 0.001),
		"plane": snappedf(ReadabilityProbe.mean_luma(img, plane, figures, STEP), 0.001),
	}
	var h: Dictionary = ReadabilityProbe.figure(img, hero_rect, int(RING_PX * scale), STEP, figures)
	out["hero"] = _rounded(h)
	var list: Array = []
	var lum: float = 0.0
	var ratio: float = 0.0
	var n: int = 0
	for i: int in enemies.size():
		if not safe.encloses(enemy_rects[i]):
			continue
		var f: Dictionary = ReadabilityProbe.figure(img, enemy_rects[i], int(RING_PX * scale), STEP, figures)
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


static func _feet_rect(feet: Vector2, size: Vector2) -> Rect2:
	return Rect2(feet - Vector2(size.x * 0.5, size.y), size)


static func _rounded(f: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k: Variant in f:
		var v: Variant = f[k]
		out[k] = snappedf(float(v), 0.001) if v is float else v
	return out
