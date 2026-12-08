class_name EnemySmear
extends RefCounted
## Art round 6 ([lane:combat]): an enemy's swing smear carries the hostile
## colours (art bible 4.3). Several enemy attack strips paint the swing
## crescent in Candle and Bone with no outline, which is the player's own
## arc look, and under light it read as a pure white crescent. This finds
## that crescent in each attack frame and redraws it: an Ember red F3 rim
## 1 px wide round a Straw core, an Ink edge outside the rim, and a jagged
## trailing half (notches every few edge pixels). The hero's arcs keep
## their smooth white look; bosses keep their own art.
##
## A smear is found, not listed: a component of pale, unsaturated pixels
## (8-connected) that is large, mostly open to the air, and whose largest
## part away from any Ink outline is large too. Painted highlights inside
## an Ink-outlined body never pass the air test, and thin outlined weapons
## never pass the Ink-free test.

const P = preload("res://src/gameplay/enemies/visuals/enemy_palette.gd")

## A pale pixel: luma above this and its channels within [constant PALE_SPREAD].
const PALE_LUMA: float = 0.6
const PALE_SPREAD: float = 40.0 / 255.0
## Ink: luma below this.
const INK_LUMA: float = 0.12
## Least size of a pale component, and of its Ink-free part, px.
const MIN_COMPONENT_PX: int = 40
const MIN_PART_PX: int = 40
## Least share of a component's pixels that touch open air.
const MIN_EXPOSED: float = 0.15
## How far the smear grows back from its Ink-free part into its own component, px.
const REGROW_PX: int = 3
## Notch spacing on the trailing half's edge: a pixel is cut where (x + 2y) mod this is 0.
const NOTCH_EVERY: int = 5
## The core colour (Straw: warm, never the player's white).
const CORE: Color = P.STRAW
## The alpha a restyled smear pixel carries (one step under opaque): the
## enemy shader reads it to keep the act rim and the room's point lights off
## the smear, so its rim samples Ember red and its core Straw in play.
const MARK_ALPHA: float = 254.0 / 255.0

const _N4: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const _N8: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
	Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]

## art id -> restyled SpriteFrames (shared by every body with that art).
static var _cache: Dictionary = {}


static func _luma(c: Color) -> float:
	return 0.299 * c.r + 0.587 * c.g + 0.114 * c.b


static func _opaque(img: Image, p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < img.get_width() and p.y < img.get_height() and img.get_pixelv(p).a > 0.5


## True when [param c] is a pale, unsaturated (smear) colour.
static func is_pale(c: Color) -> bool:
	return c.a > 0.5 and _luma(c) > PALE_LUMA and maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b)) < PALE_SPREAD


static func _is_ink(img: Image, p: Vector2i) -> bool:
	return _opaque(img, p) and _luma(img.get_pixelv(p)) < INK_LUMA


static func _components(cells: Dictionary) -> Array:
	var seen: Dictionary = {}
	var out: Array = []
	for c: Variant in cells:
		if seen.has(c):
			continue
		var stack: Array[Vector2i] = [c]
		seen[c] = true
		var cur: Array[Vector2i] = []
		while not stack.is_empty():
			var q: Vector2i = stack.pop_back()
			cur.append(q)
			for d: Vector2i in _N8:
				var n: Vector2i = q + d
				if cells.has(n) and not seen.has(n):
					seen[n] = true
					stack.append(n)
		out.append(cur)
	return out


## The smear pixels of frame [param img] (a set: Vector2i -> true); empty
## when the frame has no swing smear.
static func smear_pixels(img: Image) -> Dictionary:
	var pale: Dictionary = {}
	for y: int in img.get_height():
		for x: int in img.get_width():
			if is_pale(img.get_pixel(x, y)):
				pale[Vector2i(x, y)] = true
	var out: Dictionary = {}
	for comp: Array in _components(pale):
		if comp.size() < MIN_COMPONENT_PX:
			continue
		var exposed: int = 0
		for p: Vector2i in comp:
			for d: Vector2i in _N4:
				if not _opaque(img, p + d):
					exposed += 1
					break
		if float(exposed) / float(comp.size()) < MIN_EXPOSED:
			continue
		var free: Dictionary = {}
		for p: Vector2i in comp:
			var near_ink: bool = false
			for d: Vector2i in _N8:
				if _is_ink(img, p + d):
					near_ink = true
					break
			if not near_ink:
				free[p] = true
		var best: Array = []
		for part: Array in _components(free):
			if part.size() > best.size():
				best = part
		if best.size() < MIN_PART_PX:
			continue
		var own: Dictionary = {}
		for p: Vector2i in comp:
			own[p] = true
		var keep: Dictionary = {}
		for p: Vector2i in best:
			keep[p] = true
		for i: int in REGROW_PX:
			var grown: Array[Vector2i] = []
			for p: Variant in keep:
				for d: Vector2i in _N8:
					var n: Vector2i = (p as Vector2i) + d
					if own.has(n) and not keep.has(n):
						grown.append(n)
			for n: Vector2i in grown:
				keep[n] = true
		out.merge(keep)
	return out


## A copy of [param img] with its swing smear redrawn in the hostile look
## (see the class description), or [param img] itself when it has none.
static func restyle(img: Image) -> Image:
	var s: Dictionary = smear_pixels(img)
	if s.is_empty():
		return img
	var out: Image = img.duplicate()
	if out.is_compressed():
		out.decompress()
	out.convert(Image.FORMAT_RGBA8)
	# Jagged trailing half: the rows above the smear's median row.
	var ys: Array[int] = []
	for p: Variant in s:
		ys.append((p as Vector2i).y)
	ys.sort()
	var med: int = ys[ys.size() / 2]
	var cut: Array[Vector2i] = []
	for p: Variant in s:
		var q: Vector2i = p
		if q.y < med and (q.x + 2 * q.y) % NOTCH_EVERY == 0 and _touches_air(out, q):
			cut.append(q)
	for q: Vector2i in cut:
		out.set_pixelv(q, Color(0, 0, 0, 0))
		s.erase(q)
	var ink: Dictionary = {}
	var edge: Dictionary = {}
	for p: Variant in s:
		var q: Vector2i = p
		for d: Vector2i in _N4:
			var n: Vector2i = q + d
			var inside: bool = n.x >= 0 and n.y >= 0 and n.x < out.get_width() and n.y < out.get_height()
			if not inside:
				edge[q] = true
			elif out.get_pixelv(n).a <= 0.5:
				edge[q] = true
				ink[n] = true
	for p: Variant in s:
		out.set_pixelv(p, Color(P.EMBER_RED if edge.has(p) else CORE, MARK_ALPHA))
	for n: Variant in ink:
		out.set_pixelv(n, P.INK)
	return out


static func _touches_air(img: Image, q: Vector2i) -> bool:
	for d: Vector2i in _N4:
		if not _opaque(img, q + d):
			return true
	return false


## True for an animation that is an attack (its smear is restyled).
static func is_attack_anim(anim: StringName) -> bool:
	return String(anim).begins_with("attack")


## [param sf] with every attack frame's smear restyled (cached per
## [param art_id]); [param sf] itself when no frame has a smear.
static func frames_for(art_id: String, sf: SpriteFrames) -> SpriteFrames:
	if sf == null:
		return sf
	if _cache.has(art_id):
		return _cache[art_id]
	var copy: SpriteFrames = null
	for anim: StringName in sf.get_animation_names():
		if not is_attack_anim(anim):
			continue
		for i: int in sf.get_frame_count(anim):
			var tex: Texture2D = sf.get_frame_texture(anim, i)
			var img: Image = tex.get_image() if tex != null else null
			if img == null or img.is_empty():
				continue
			if img.is_compressed():
				img.decompress()
			var styled: Image = restyle(img)
			if styled == img:
				continue
			if copy == null:
				copy = sf.duplicate(true)
			copy.set_frame(anim, i, ImageTexture.create_from_image(styled), sf.get_frame_duration(anim, i))
	var result: SpriteFrames = copy if copy != null else sf
	_cache[art_id] = result
	return result
