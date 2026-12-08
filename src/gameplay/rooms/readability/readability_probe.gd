class_name ReadabilityProbe
extends RefCounted
## Pure measuring helpers for the room readability pass (scorecard lane
## room-readability): mean luma of screen regions in a captured frame, the
## local contrast of a figure against the ring of background around it, and
## the WCAG style contrast ratio used by art bible 4.5 ("at least 3:1 against
## the background directly behind them"). No nodes, no autoloads: a test can
## feed it a hand-made [Image].
##
## [codeblock]
## var wall: float = ReadabilityProbe.mean_luma(img, [Rect2i(0, 0, 64, 64)], [], 2)
## var hero: Dictionary = ReadabilityProbe.figure(img, Rect2i(40, 40, 24, 48), 12, 2)
## print(hero["luma"], hero["ring"], hero["ratio"])
## [/codeblock]


## Perceived brightness of [param c], Rec. 601 luma on the stored (gamma)
## values, 0 to 1. The same measure as [method RoomPalette.luminance] and the
## earlier evidence notes, so numbers compare across passes.
static func luma(c: Color) -> float:
	return clampf(c.r * 0.299 + c.g * 0.587 + c.b * 0.114, 0.0, 1.0)


## Contrast ratio of two lumas, (lighter + 0.05) / (darker + 0.05): 1 for
## equal values, 21 for white on black.
static func contrast_ratio(a: float, b: float) -> float:
	return (maxf(a, b) + 0.05) / (minf(a, b) + 0.05)


## Sum and count of luma over every [param step]-th pixel of [param rects]
## (clipped to the image), skipping pixels inside any of [param exclude].
## Returns [code]Vector2(sum, count)[/code] so callers can pool regions.
static func luma_sum(img: Image, rects: Array, exclude: Array, step: int = 1) -> Vector2:
	var s: int = maxi(step, 1)
	var bounds := Rect2i(Vector2i.ZERO, img.get_size())
	var total: float = 0.0
	var n: int = 0
	for r: Variant in rects:
		var area: Rect2i = (r as Rect2i).intersection(bounds)
		if area.size.x <= 0 or area.size.y <= 0:
			continue
		for y: int in range(area.position.y, area.end.y, s):
			for x: int in range(area.position.x, area.end.x, s):
				var p := Vector2i(x, y)
				if _inside_any(p, exclude):
					continue
				total += luma(img.get_pixelv(p))
				n += 1
	return Vector2(total, float(n))


## Mean luma of [param rects] less [param exclude] (see [method luma_sum]),
## or -1 when no pixel was sampled.
static func mean_luma(img: Image, rects: Array, exclude: Array, step: int = 1) -> float:
	var sc: Vector2 = luma_sum(img, rects, exclude, step)
	return sc.x / sc.y if sc.y > 0.0 else -1.0


## The [param q] quantile (0 to 1) of luma in [param rect], sampled every
## [param step] pixels; -1 when the rect is off the image. The bright end
## of a figure (q 0.9) is its rim and lit side, which is what the eye picks
## out of the gloom.
static func quantile_luma(img: Image, rect: Rect2i, q: float, step: int = 1) -> float:
	var area: Rect2i = rect.intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if area.size.x <= 0 or area.size.y <= 0:
		return -1.0
	var vals: PackedFloat32Array = PackedFloat32Array()
	var s: int = maxi(step, 1)
	for y: int in range(area.position.y, area.end.y, s):
		for x: int in range(area.position.x, area.end.x, s):
			vals.append(luma(img.get_pixel(x, y)))
	vals.sort()
	return vals[clampi(int(floorf(clampf(q, 0.0, 1.0) * float(vals.size() - 1) + 0.5)), 0, vals.size() - 1)]


## The ring of background around [param rect]: the four bands of width
## [param pad] that surround it (not overlapping it).
static func ring_rects(rect: Rect2i, pad: int) -> Array[Rect2i]:
	var p: int = maxi(pad, 1)
	var outer: Rect2i = rect.grow(p)
	return [
		Rect2i(outer.position.x, outer.position.y, outer.size.x, p),
		Rect2i(outer.position.x, rect.end.y, outer.size.x, p),
		Rect2i(outer.position.x, rect.position.y, p, rect.size.y),
		Rect2i(rect.end.x, rect.position.y, p, rect.size.y),
	]


## Art round 4: the background directly behind a standing figure: the
## bands above and beside [param rect] (width [param pad]), not the band
## under its feet, which is the lit floor it stands on rather than the
## background it is seen against (art bible 4.5).
static func behind_rects(rect: Rect2i, pad: int) -> Array[Rect2i]:
	var p: int = maxi(pad, 1)
	return [
		Rect2i(rect.position.x - p, rect.position.y - p, rect.size.x + p * 2, p),
		Rect2i(rect.position.x - p, rect.position.y, p, rect.size.y),
		Rect2i(rect.end.x, rect.position.y, p, rect.size.y),
	]


## A figure (hero or enemy) in [param rect] against the ring of width
## [param pad] around it: {"luma": mean inside, "bright": 90th percentile
## inside, "ring": mean of the ring less [param exclude], "ratio": contrast
## ratio of bright against ring, "gap": bright minus ring}. Missing parts
## read -1 and a ratio of 0. Art round 4: [param behind_only] measures
## against [method behind_rects] (no band under the feet).
static func figure(img: Image, rect: Rect2i, pad: int, step: int = 1, exclude: Array = [], behind_only: bool = false) -> Dictionary:
	var inside: float = mean_luma(img, [rect], [], step)
	var bright: float = quantile_luma(img, rect, 0.9, step)
	var ring_list: Array = []
	ring_list.assign(behind_rects(rect, pad) if behind_only else ring_rects(rect, pad))
	var ring: float = mean_luma(img, ring_list, exclude, step)
	var ok: bool = bright >= 0.0 and ring >= 0.0
	return {
		"luma": inside,
		"bright": bright,
		"ring": ring,
		"ratio": contrast_ratio(bright, ring) if ok else 0.0,
		"gap": bright - ring if ok else 0.0,
	}


## [param world] rectangle mapped through [param xf] (world to image pixels,
## the canvas transform times the window scale), as whole image pixels.
static func to_image_rect(world: Rect2, xf: Transform2D) -> Rect2i:
	var a: Vector2 = xf * world.position
	var b: Vector2 = xf * world.end
	var lo := Vector2(minf(a.x, b.x), minf(a.y, b.y))
	var hi := Vector2(maxf(a.x, b.x), maxf(a.y, b.y))
	return Rect2i(Vector2i(lo.floor()), Vector2i((hi - lo).round()))


static func _inside_any(p: Vector2i, rects: Array) -> bool:
	for r: Variant in rects:
		if (r as Rect2i).has_point(p):
			return true
	return false
