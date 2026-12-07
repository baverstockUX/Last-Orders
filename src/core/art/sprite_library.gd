class_name SpriteLibrary
extends RefCounted
## Builds SpriteFrames for an entity from its art folder (ADR-0009).
##
## Layout: res://assets/art/sprites/<entity_id>/sprite.json plus one
## horizontal strip PNG per animation, every frame the same cell size:
## [codeblock]
## {
##   "cell": [64, 56],            # frame width and height in pixels
##   "anchor": [32, 55],          # feet point inside the cell (x centre, y ground)
##   "anims": {
##     "idle": {"file": "idle.png", "frames": 4, "fps": 6, "loop": true},
##     "attack_1": {"file": "attack_1.png", "frames": 4, "fps": 14, "loop": false},
##     "windup": {"file": "windup.png", "frames": 4, "fps": 7, "loop": false,
##                "frame_ms": [60, 100, 100, 300]}   # optional per-frame times
##   }
## }
## [/codeblock]
## When [code]frame_ms[/code] lists one time per frame, each frame lasts its
## authored time (SpriteFrames per-frame duration; see [method frame_timing]),
## so a held tell frame is held; otherwise every frame lasts 1 / fps.
## Returns null when the folder or sidecar is missing, so callers fall back
## to their procedural placeholder shapes. Art faces right; flip for left.

const ROOT := "res://assets/art/sprites/"

static var _cache: Dictionary = {}


## True when art exists for [param entity_id].
static func has_art(entity_id: String) -> bool:
	return FileAccess.file_exists(ROOT + entity_id + "/sprite.json")


## Parsed sidecar for [param entity_id], or an empty Dictionary.
static func spec(entity_id: String) -> Dictionary:
	var path: String = ROOT + entity_id + "/sprite.json"
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


## SpriteFrames for [param entity_id], cached, or null when there is no art.
static func frames(entity_id: String) -> SpriteFrames:
	if _cache.has(entity_id):
		return _cache[entity_id]
	var s: Dictionary = spec(entity_id)
	if s.is_empty():
		return null
	var cell: Array = s.get("cell", [48, 48])
	var cw: int = int(cell[0])
	var ch: int = int(cell[1])
	var sf := SpriteFrames.new()
	sf.remove_animation(&"default")
	var anims: Dictionary = s.get("anims", {})
	for anim_name: String in anims:
		var a: Dictionary = anims[anim_name]
		var tex_path: String = ROOT + entity_id + "/" + String(a.get("file", anim_name + ".png"))
		if not ResourceLoader.exists(tex_path):
			push_warning("SpriteLibrary: missing %s" % tex_path)
			continue
		var tex: Texture2D = load(tex_path)
		add_strip(sf, anim_name, a, tex, cw, ch)
	_cache[entity_id] = sf
	return sf


## Adds animation [param anim_name] to [param sf] from the strip
## [param tex] of [param cw] x [param ch] cells, timed by the sidecar entry
## [param a] ([code]frames[/code], [code]fps[/code], [code]loop[/code],
## optional [code]frame_ms[/code]).
static func add_strip(sf: SpriteFrames, anim_name: String, a: Dictionary, tex: Texture2D, cw: int, ch: int) -> void:
	var count: int = int(a.get("frames", maxi(1, tex.get_width() / maxi(1, cw))))
	var timing: Dictionary = frame_timing(a, count)
	var durations: PackedFloat32Array = timing["durations"]
	sf.add_animation(anim_name)
	sf.set_animation_speed(anim_name, float(timing["fps"]))
	sf.set_animation_loop(anim_name, bool(a.get("loop", true)))
	for i: int in count:
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(i * cw, 0, cw, ch)
		sf.add_frame(anim_name, at, durations[i])


## Playback timing for a sidecar animation entry [param a] of [param count]
## frames: {"fps": float, "durations": PackedFloat32Array}. With a valid
## [code]frame_ms[/code] (one positive time per frame) fps is 1000 / the mean
## frame time and each duration is that frame's time / the mean, so frame i
## lasts frame_ms[i] ms, the durations sum to [param count] and the whole
## animation lasts sum(frame_ms) ms. Otherwise fps is the entry's
## [code]fps[/code] (default 10) and every duration is 1.
static func frame_timing(a: Dictionary, count: int) -> Dictionary:
	var durations := PackedFloat32Array()
	durations.resize(maxi(count, 0))
	durations.fill(1.0)
	var fps: float = float(a.get("fps", 10))
	var ms: Variant = a.get("frame_ms", null)
	if ms is Array and (ms as Array).size() == count and count > 0:
		var total: float = 0.0
		var valid: bool = true
		for v: Variant in ms:
			if not (v is float or v is int) or float(v) <= 0.0:
				valid = false
				break
			total += float(v)
		if valid:
			var mean: float = total / float(count)
			fps = 1000.0 / mean
			for i: int in count:
				durations[i] = float((ms as Array)[i]) / mean
	return {"fps": fps, "durations": durations}


## Offset to give an AnimatedSprite2D (centred = true) so the anchor sits on
## the node origin, which is the body's feet.
static func offset(entity_id: String) -> Vector2:
	var s: Dictionary = spec(entity_id)
	if s.is_empty():
		return Vector2.ZERO
	var cell: Array = s.get("cell", [48, 48])
	var anchor: Array = s.get("anchor", [int(cell[0]) / 2, int(cell[1]) - 1])
	return Vector2(float(cell[0]) / 2.0 - float(anchor[0]), float(cell[1]) / 2.0 - float(anchor[1]) - 1.0)


## The sidecar's animation entries for [param entity_id] with any in-hand
## weapon variant for [param weapon_id] laid over them: a sidecar may carry
## [code]"weapon_anims": {weapon_id: {anim: entry}}[/code] (the attack
## strips redrawn with that weapon in hand); anims it lacks keep the base.
static func anims_for(entity_id: String, weapon_id: String = "") -> Dictionary:
	var s: Dictionary = spec(entity_id)
	var anims: Dictionary = (s.get("anims", {}) as Dictionary).duplicate()
	var over: Dictionary = weapon_variant(s, weapon_id)
	for anim_name: String in over:
		anims[anim_name] = over[anim_name]
	return anims


## The in-hand variant entries for [param weapon_id] in the parsed sidecar
## [param s], or an empty Dictionary when it has none.
static func weapon_variant(s: Dictionary, weapon_id: String) -> Dictionary:
	if weapon_id.is_empty():
		return {}
	var all: Variant = s.get("weapon_anims", {})
	if not (all is Dictionary) or not (all as Dictionary).has(weapon_id):
		return {}
	var v: Variant = (all as Dictionary)[weapon_id]
	return v if v is Dictionary else {}


## True when [param entity_id] has in-hand attack art for [param weapon_id].
static func has_weapon_variant(entity_id: String, weapon_id: String) -> bool:
	return not weapon_variant(spec(entity_id), weapon_id).is_empty()


## SpriteFrames for [param entity_id] holding [param weapon_id]: the base
## frames with the weapon's attack strips swapped in, cached per pair.
## Without a variant this is [method frames].
static func frames_for(entity_id: String, weapon_id: String) -> SpriteFrames:
	var s: Dictionary = spec(entity_id)
	var over: Dictionary = weapon_variant(s, weapon_id)
	if over.is_empty():
		return frames(entity_id)
	var key: String = entity_id + "@" + weapon_id
	if _cache.has(key):
		return _cache[key]
	var base: SpriteFrames = frames(entity_id)
	if base == null:
		return null
	var cell: Array = s.get("cell", [48, 48])
	var sf := SpriteFrames.new()
	sf.remove_animation(&"default")
	for anim_name: StringName in base.get_animation_names():
		if over.has(String(anim_name)):
			continue
		sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, base.get_animation_speed(anim_name))
		sf.set_animation_loop(anim_name, base.get_animation_loop(anim_name))
		for i: int in base.get_frame_count(anim_name):
			sf.add_frame(anim_name, base.get_frame_texture(anim_name, i), base.get_frame_duration(anim_name, i))
	for anim_name: String in over:
		var a: Dictionary = over[anim_name]
		var tex_path: String = ROOT + entity_id + "/" + String(a.get("file", ""))
		if not ResourceLoader.exists(tex_path):
			push_warning("SpriteLibrary: missing %s" % tex_path)
			if base.has_animation(anim_name):
				sf.add_animation(anim_name)
				sf.set_animation_speed(anim_name, base.get_animation_speed(anim_name))
				sf.set_animation_loop(anim_name, base.get_animation_loop(anim_name))
				for i: int in base.get_frame_count(anim_name):
					sf.add_frame(anim_name, base.get_frame_texture(anim_name, i), base.get_frame_duration(anim_name, i))
			continue
		add_strip(sf, anim_name, a, load(tex_path), int(cell[0]), int(cell[1]))
	_cache[key] = sf
	return sf


## A ready AnimatedSprite2D for [param entity_id], or null without art.
## With [param weapon_id] it shows that weapon's in-hand attack strips when
## the sidecar has them.
static func make_sprite(entity_id: String, weapon_id: String = "") -> AnimatedSprite2D:
	var sf: SpriteFrames = frames_for(entity_id, weapon_id) if not weapon_id.is_empty() else frames(entity_id)
	if sf == null:
		return null
	var spr := AnimatedSprite2D.new()
	spr.sprite_frames = sf
	spr.offset = offset(entity_id)
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if sf.has_animation(&"idle"):
		spr.play(&"idle")
	return spr
