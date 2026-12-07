class_name LightPoolTexture
extends RefCounted
## Paints the stepped pool of light used behind candles and the hero: flat
## concentric bands with hard edges, joined by a 2 x 2 ordered checker (art
## bible 6 allows that dither on large background surfaces; 8.2 forbids smooth
## gradients in pixel art). White with stepped alpha, so one texture serves
## any colour through the sprite's modulate. Painted once per shape.

## Textures per shape key (art cache only, no game state).
static var _cache: Dictionary = {}


## The cached texture for outer radii [param radii] (pixels, innermost first),
## each band's opacity [param alphas] and a checker transition of
## [param dither_px] before each rim.
static func texture(radii: PackedInt32Array, alphas: Array[float], dither_px: int) -> ImageTexture:
	var key: String = "%s|%s|%d" % [str(radii), str(alphas), dither_px]
	if not _cache.has(key):
		_cache[key] = ImageTexture.create_from_image(paint(radii, alphas, dither_px))
	return _cache[key]


## The pool image: a square of twice the last radius.
static func paint(radii: PackedInt32Array, alphas: Array[float], dither_px: int) -> Image:
	var full: int = maxi(radii[radii.size() - 1] if not radii.is_empty() else 2, 2)
	var img := Image.create_empty(full * 2, full * 2, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0))
	var block: int = RoomLightingConfig.BLOCK_PX
	for by: int in range(0, full * 2, block):
		for bx: int in range(0, full * 2, block):
			var d: float = Vector2(bx + block * 0.5 - full, by + block * 0.5 - full).length()
			var checker: bool = ((bx / block) + (by / block)) % 2 == 0
			var a: float = alpha_at(d, checker, radii, alphas, dither_px)
			if a > 0.0:
				img.fill_rect(Rect2i(bx, by, block, block), Color(1, 1, 1, a))
	return img


## Opacity at [param dist] pixels from the centre. Inside a band it is the
## band's opacity; in the last [param dither_px] before a rim, blocks on the
## [param checker] phase already take the next band's opacity (0 past the
## last rim), which makes the dither ring.
static func alpha_at(dist: float, checker: bool, radii: PackedInt32Array, alphas: Array[float], dither_px: int) -> float:
	for i: int in radii.size():
		if dist < float(radii[i]):
			var next: float = alphas[i + 1] if i + 1 < radii.size() and i + 1 < alphas.size() else 0.0
			if checker and dist >= float(radii[i] - dither_px):
				return next
			return alphas[i] if i < alphas.size() else 0.0
	return 0.0
