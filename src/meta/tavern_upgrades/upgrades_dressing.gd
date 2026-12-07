class_name UpgradesDressing
extends Node2D
## One layer of the tavern's "Fix up the place" dressing
## (design/gdd/tavern-upgrades.md, Detailed Rules 4 to 6): the before or
## after pieces of every upgrade on [member layer], the trophies over the
## hearth (back layer), and the live parts: candle flames on relit sconces,
## the hearth cat's sleep and stretch, the drip from the split beam into
## its bucket, the glint on Tobin's jar. Purely visual. The purchase and
## trophy moments are driven from [UpgradesStage] through [method hold],
## [method pop], [method puff] and [method drop_trophy].
##
## Usage:
## [codeblock]
## var back := UpgradesDressing.new()
## back.setup(list, trophies, "back", cosmetic_rng)
## add_child(back)
## [/codeblock]

const P = preload("res://src/meta/tavern/tavern_palette.gd")
const ART: String = "res://assets/art/props/tavern/"
const FLAME: Texture2D = preload("res://assets/art/scenes/vfx_candle-flame_table_strip06.png")
const FLAME_FRAMES: int = 6
const CAT_SLEEP_FRAMES: int = 4
const CAT_STRETCH_FRAMES: int = 10

## Plays a cue (the stage connects it to the audio director).
signal sfx(cue: String)

## "back", "mid" or "front" ([constant TavernUpgrades.LAYERS]).
var layer: String = "back"
## Reduce motion: no stretch, no drip splash, no pop bounce.
var reduced: bool = false
## The part of the room on screen (room px); the drip is only heard there.
var view_rect: Rect2 = Rect2(0, 0, 640, 360)

var _list: TavernUpgrades
var _trophies: TavernTrophies
var _rng: RandomNumberGenerator
var _tex: Dictionary = {}
var _t: float = 0.0
## Upgrade id to true: still drawn in its "before" dress (a purchase about to land).
var _held: Dictionary = {}
## Upgrade id to its pop progress 0 to 1.
var _pops: Dictionary = {}
## Boss id to its drop progress 0 to 1 (a trophy going up).
var _drops: Dictionary = {}
## Boss ids not drawn yet (their ceremony has not reached them).
var _hidden_trophies: Dictionary = {}
var _puffs: Array[Dictionary] = []
var _cat_stretch_t: float = -1.0
var _cat_next: float = 0.0
var _drip_t: float = 0.0
var _lights: Array[PointLight2D] = []


## [param list] and [param trophies] are the shared models, [param p_layer]
## which pieces this node draws, [param rng] the cosmetic stream (the cat's
## timing only).
func setup(list: TavernUpgrades, trophies: TavernTrophies, p_layer: String, rng: RandomNumberGenerator) -> void:
	_list = list
	_trophies = trophies
	layer = p_layer
	_rng = rng if rng != null else RandomNumberGenerator.new()
	_cat_next = _next_stretch()


func _ready() -> void:
	rebuild_lights()


func _process(delta: float) -> void:
	_t += delta
	_step_cat(delta)
	_step_drip(delta)
	for id: String in _pops.keys():
		_pops[id] = minf(float(_pops[id]) + delta / maxf(_list.ui_num("pop_s", 0.22), 0.01), 1.0)
		if float(_pops[id]) >= 1.0:
			_pops.erase(id)
	for boss: String in _drops.keys():
		_drops[boss] = minf(float(_drops[boss]) + delta / maxf(_list.ui_num("trophy_hold_s", 1.6) * 0.5, 0.01), 1.0)
		if float(_drops[boss]) >= 1.0:
			_drops.erase(boss)
	var puff_s: float = maxf(_list.ui_num("puff_s", 0.45), 0.01)
	for p: Dictionary in _puffs:
		p["u"] = float(p["u"]) + delta / puff_s
	_puffs = _puffs.filter(func(p: Dictionary) -> bool: return float(p["u"]) < 1.0)
	queue_redraw()


# ------------------------------------------------------------ moments

## Keeps [param id] in its "before" dress until [method pop] (it was just
## bought and its moment has not landed yet).
func hold(id: String) -> void:
	_held[id] = true
	rebuild_lights()


## Swaps [param id] to its "after" dress with a drop and squash (none under
## Reduce motion).
func pop(id: String) -> void:
	_held.erase(id)
	if not reduced:
		_pops[id] = 0.0
	rebuild_lights()


## A dust puff at [param at] (room px). Deterministic: the motes spread by index.
func puff(at: Vector2) -> void:
	if reduced:
		return
	_puffs.append({"at": at, "u": 0.0})


## Hides [param boss]'s trophy until [method drop_trophy] shows it.
func hide_trophy(boss: String) -> void:
	_hidden_trophies[boss] = true


## Shows [param boss]'s trophy, dropping onto its nail (at once under Reduce motion).
func drop_trophy(boss: String) -> void:
	_hidden_trophies.erase(boss)
	rebuild_lights()
	if not reduced:
		_drops[boss] = 0.0


## Holds every animation at time [param t] (seconds) for evidence captures.
func freeze_at(t: float) -> void:
	_t = t
	set_process(false)
	queue_redraw()


## Rebuilds the sconce lights for the lit sconces now on this layer.
func rebuild_lights() -> void:
	for l: PointLight2D in _lights:
		l.queue_free()
	_lights.clear()
	if _list == null or not is_inside_tree():
		return
	var cfg: Dictionary = _list.scene().get("sconce_light", {}) if _list.scene().get("sconce_light") is Dictionary else {}
	# The hearth's glow up the chimney breast, once a trophy hangs there.
	var tl: Variant = _list.scene().get("trophy_light")
	if layer == "back" and _trophies != null and not _trophies.hung().is_empty() and tl is Dictionary:
		var glow := PointLight2D.new()
		glow.texture = _light_texture()
		glow.texture_scale = float((tl as Dictionary).get("scale", 0.9))
		glow.energy = float((tl as Dictionary).get("energy", 0.45))
		glow.color = P.H4
		glow.blend_mode = Light2D.BLEND_MODE_ADD
		glow.position = TavernUpgrades.vec((tl as Dictionary).get("at"), Vector2(362, 62))
		add_child(glow)
		_lights.append(glow)
	for piece: Dictionary in _pieces():
		if str(piece.get("kind", "")) == "drip" and _list.scene().get("drip") is Dictionary and (_list.scene()["drip"] as Dictionary).get("light") is Dictionary:
			# The storm's grey light through the hole in the roof.
			var dl: Dictionary = (_list.scene()["drip"] as Dictionary)["light"]
			var sky := PointLight2D.new()
			sky.texture = _light_texture()
			sky.texture_scale = float(dl.get("scale", 0.6))
			sky.energy = float(dl.get("energy", 0.5))
			sky.color = P.C5
			sky.blend_mode = Light2D.BLEND_MODE_ADD
			sky.position = TavernUpgrades.vec(piece.get("at"), Vector2.ZERO) + TavernUpgrades.vec(dl.get("offset"), Vector2.ZERO)
			add_child(sky)
			_lights.append(sky)
		if str(piece.get("kind", "")) != "flame":
			continue
		var l := PointLight2D.new()
		l.texture = _light_texture()
		l.texture_scale = float(cfg.get("scale", 0.55))
		l.energy = float(cfg.get("energy", 0.6))
		l.color = P.H5
		l.blend_mode = Light2D.BLEND_MODE_ADD
		l.position = TavernUpgrades.vec(piece.get("at"), Vector2.ZERO) + TavernUpgrades.vec(piece.get("wick"), Vector2.ZERO) + TavernUpgrades.vec(cfg.get("offset"), Vector2.ZERO)
		add_child(l)
		_lights.append(l)


# ------------------------------------------------------------ drawing

func _draw() -> void:
	if _list == null:
		return
	if layer == "back" and _trophies != null:
		_draw_trophies()
	for piece: Dictionary in _pieces():
		_draw_piece(piece)
	for p: Dictionary in _puffs:
		_draw_puff(p)


## The pieces this layer shows now, with held purchases still in "before" dress.
func _pieces() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id: String in _list.ordered():
		var after: bool = _list.is_bought(id) and not _held.has(id)
		for piece: Dictionary in _list.pieces_of(id, after):
			if piece["layer"] == layer:
				out.append(piece)
	return out


func _draw_piece(piece: Dictionary) -> void:
	var tex: Texture2D = _texture(_list.sprite_file(str(piece.get("sprite", ""))))
	if tex == null:
		return
	var at: Vector2 = TavernUpgrades.vec(piece.get("at"), Vector2.ZERO)
	var id: String = str(piece.get("upgrade", ""))
	var kind: String = str(piece.get("kind", ""))
	var w: float = float(tex.get_width())
	var h: float = float(tex.get_height())
	if kind == "cat":
		w = float(tex.get_width()) / float(CAT_SLEEP_FRAMES)
	var popping: bool = _pops.has(id)
	if popping:
		var u: float = float(_pops[id])
		var drop: float = _list.ui_num("pop_drop_px", 6.0) * (1.0 - u) * (1.0 - u)
		# Squash on landing: wider and shorter for the second half, then settle.
		var squash: float = 0.0 if u < 0.5 else sin((u - 0.5) * 2.0 * PI) * 0.12
		var foot := Vector2(at.x + w / 2.0, at.y + h)
		draw_set_transform(foot + Vector2(0, -roundf(drop)), 0.0, Vector2(1.0 + squash, 1.0 - squash))
		at = -Vector2(w / 2.0, h)
	var sprite: String = str(piece.get("sprite", ""))
	match kind:
		"cat":
			_draw_cat(tex, at)
		_:
			if not popping:
				_draw_shadow(tex, at, sprite)
			draw_texture(tex, at, prop_tint())
	if kind == "flame":
		_draw_flame(at + TavernUpgrades.vec(piece.get("wick"), Vector2.ZERO))
	elif kind == "glint":
		_draw_glint(at + TavernUpgrades.vec(piece.get("glint"), Vector2.ZERO))
	if popping:
		draw_set_transform(Vector2.ZERO)
	if kind == "drip":
		_draw_drip(at, piece)


## The multiply every prop and trophy is drawn with (balance
## tavern_upgrades.scene.prop_tint [r, g, b]), so the new pieces sit in the
## painted wall's value range instead of standing on it. White when unset.
func prop_tint() -> Color:
	var v: Variant = _list.scene().get("prop_tint") if _list != null else null
	if v is Array and (v as Array).size() >= 3:
		return Color(float(v[0]), float(v[1]), float(v[2]))
	return Color.WHITE


## True when [param sprite] (a sprites key, or "trophy") casts the soft
## contact shadow onto the wall (scene.prop_shadow.sprites).
func casts_shadow(sprite: String) -> bool:
	var cfg: Variant = _list.scene().get("prop_shadow") if _list != null else null
	return cfg is Dictionary and ((cfg as Dictionary).get("sprites", []) as Array).has(sprite)


# The piece's own silhouette, dark and offset down-right (the key light is
# top left), which seats a wall-hung piece on the painted wall.
func _draw_shadow(tex: Texture2D, at: Vector2, sprite: String) -> void:
	if not casts_shadow(sprite):
		return
	var cfg: Dictionary = _list.scene()["prop_shadow"]
	var off: Vector2 = TavernUpgrades.vec(cfg.get("offset"), Vector2(1, 1))
	draw_texture(tex, at + off, Color(0, 0, 0, float(cfg.get("alpha", 0.4))))


func _draw_flame(wick: Vector2) -> void:
	var fw: float = float(FLAME.get_width()) / float(FLAME_FRAMES)
	var fh: float = float(FLAME.get_height())
	var frame: int = 0 if reduced else int(_t / _list.ui_num("flame_frame_s", float(_list.scene().get("flame_frame_s", 0.09)))) % FLAME_FRAMES
	draw_texture_rect_region(FLAME, Rect2(Vector2(roundf(wick.x - fw / 2.0), wick.y + 2.0 - fh), Vector2(fw, fh)), Rect2(fw * frame, 0, fw, fh))
	draw_circle(wick + Vector2(0, -3), 6.0, Color(P.H5, 0.12))


func _draw_glint(at: Vector2) -> void:
	var every: float = maxf(float(_list.scene().get("glint_every_s", 3.2)), 0.5)
	var k: float = fmod(_t, every) / 0.3
	if reduced or k > 1.0:
		return
	var r: float = 1.0 + 2.0 * sin(k * PI)
	var c := Color(P.H6, 0.9)
	draw_rect(Rect2(at.x, at.y - roundf(r), 1, roundf(r) * 2.0 + 1.0), c)
	draw_rect(Rect2(at.x - roundf(r), at.y, roundf(r) * 2.0 + 1.0, 1), c)


func _draw_cat(sleep: Texture2D, at: Vector2) -> void:
	var fw: float = float(sleep.get_width()) / float(CAT_SLEEP_FRAMES)
	var fh: float = float(sleep.get_height())
	if _cat_stretch_t >= 0.0:
		var stretch: Texture2D = _texture(_list.sprite_file("cat_stretch"))
		if stretch != null:
			var sfw: float = float(stretch.get_width()) / float(CAT_STRETCH_FRAMES)
			var f: int = clampi(int(_cat_stretch_t / _cat_cfg("stretch_frame_s", 0.16)), 0, CAT_STRETCH_FRAMES - 1)
			draw_texture_rect_region(stretch, Rect2(at, Vector2(sfw, fh)), Rect2(sfw * f, 0, sfw, fh))
			return
	var frame: int = 0 if reduced else int(_t / _cat_cfg("sleep_frame_s", 0.6)) % CAT_SLEEP_FRAMES
	draw_texture_rect_region(sleep, Rect2(at, Vector2(fw, fh)), Rect2(fw * frame, 0, fw, fh))


func _draw_drip(at: Vector2, piece: Dictionary) -> void:
	var every: float = maxf(_drip_cfg("every_s", 1.7), 0.2)
	var top: Vector2 = at + TavernUpgrades.vec(piece.get("drop_from"), Vector2.ZERO)
	var bottom: float = float(piece.get("drop_to", top.y + 100.0))
	var fall_s: float = (bottom - top.y) / maxf(_drip_cfg("fall_px_s", 420.0), 1.0)
	var k: float = fmod(_t, every)
	var swell: float = every - fall_s - 0.4
	var water: Color = P.C5
	if k < swell:
		# The drop swells on the beam's split.
		var grow: float = clampf(k / maxf(swell, 0.01), 0.0, 1.0)
		draw_rect(Rect2(top.x, top.y, 1, 1 + roundf(grow)), water)
		return
	var u: float = (k - swell) / maxf(fall_s, 0.01)
	if u <= 1.0:
		var y: float = roundf(lerpf(top.y, bottom, u * u))
		draw_rect(Rect2(top.x, y, 1, 3), water)
		draw_rect(Rect2(top.x, y, 1, 1), P.C6)
		draw_rect(Rect2(top.x, y - 3, 1, 2), Color(water, 0.45))
		return
	if reduced:
		return
	var s: float = (k - swell - fall_s) / maxf(_drip_cfg("splash_s", 0.25), 0.01)
	if s <= 1.0:
		var spread: float = roundf(1.0 + 3.0 * s)
		var lift: float = roundf(2.0 * sin(s * PI))
		var c := Color(water, 1.0 - s)
		draw_rect(Rect2(top.x - spread, bottom - lift, 1, 1), c)
		draw_rect(Rect2(top.x + spread, bottom - lift, 1, 1), c)


func _draw_puff(p: Dictionary) -> void:
	var u: float = float(p["u"])
	var at: Vector2 = p["at"]
	var n: int = int(_list.ui_num("puff_count", 9.0))
	var radius: float = _list.ui_num("puff_radius_px", 16.0)
	var ease_u: float = 1.0 - (1.0 - u) * (1.0 - u)
	for i: int in n:
		var ang: float = TAU * float(i) / float(maxi(n, 1)) + 0.4 * float(i % 3)
		var reach: float = radius * (0.6 + 0.4 * float((i * 7) % 5) / 4.0) * ease_u
		var pos: Vector2 = (at + Vector2(cos(ang), sin(ang) * 0.55) * reach + Vector2(0, -6.0 * u)).round()
		var size: float = maxf(1.0, roundf(4.0 * (1.0 - u) + 1.0))
		var col: Color = (P.W6 if i % 2 == 0 else P.N7)
		col.a = 0.85 * (1.0 - u)
		draw_rect(Rect2(pos - Vector2(size, size) / 2.0, Vector2(size, size)), col)


func _draw_trophies() -> void:
	for boss: String in _trophies.hung():
		if _hidden_trophies.has(boss):
			continue
		var vet: bool = _trophies.hung_veteran(boss)
		var tex: Texture2D = _texture(_trophies.file(boss, vet))
		if tex == null:
			continue
		var at: Vector2 = _trophies.at(boss)
		if _drops.has(boss):
			# Falls onto its nail, overshoots a touch and settles.
			var u: float = float(_drops[boss])
			var fall: float = _list.ui_num("trophy_drop_px", 14.0)
			var y: float = -fall * (1.0 - u) * (1.0 - u) + (sin(u * PI * 3.0) * 2.0 * (1.0 - u) if u > 0.5 else 0.0)
			at.y += roundf(y)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		_draw_shadow(tex, at, "trophy")
		draw_texture(tex, at, prop_tint())
		if vet and not reduced:
			var every: float = maxf(_list.ui_num("veteran_glint_s", 4.0), 0.5)
			var k: float = fmod(_t + float(boss.length()), every) / 0.35
			if k <= 1.0:
				var gx: float = at.x + 4.0 + roundf(float(tex.get_width() - 8) * k)
				draw_rect(Rect2(gx, at.y + 3, 1, 3), Color(P.H6, 0.8 * sin(k * PI)))


# ------------------------------------------------------------ live parts

func _step_cat(delta: float) -> void:
	if reduced or layer != "mid" or not _list.is_bought("hearth_cat"):
		_cat_stretch_t = -1.0
		return
	if _cat_stretch_t >= 0.0:
		_cat_stretch_t += delta
		if _cat_stretch_t >= _cat_cfg("stretch_frame_s", 0.16) * float(CAT_STRETCH_FRAMES):
			_cat_stretch_t = -1.0
			_cat_next = _next_stretch()
		return
	_cat_next -= delta
	if _cat_next <= 0.0:
		_cat_stretch_t = 0.0


func _step_drip(delta: float) -> void:
	if _list.is_bought("roof_beam") and not _held.has("roof_beam"):
		return
	var every: float = maxf(_drip_cfg("every_s", 1.7), 0.2)
	var before: float = _drip_t
	_drip_t = fmod(_drip_t + delta, every)
	if _drip_t >= before:
		return
	# A drop landed this frame: heard only when the bucket is on screen.
	for piece: Dictionary in _pieces():
		if str(piece.get("kind", "")) == "drip" and view_rect.grow(-8.0).has_point(TavernUpgrades.vec(piece.get("at"), Vector2.ZERO)):
			sfx.emit(str(_list.scene().get("drip", {}).get("sfx", "upgrade_drip")) if _list.scene().get("drip") is Dictionary else "upgrade_drip")
			return


## Forces the cat's stretch now (evidence captures), at [param into] seconds in.
func stretch_cat(into: float = 0.0) -> void:
	_cat_stretch_t = maxf(into, 0.0)


func _next_stretch() -> float:
	var range_s: Vector2 = TavernUpgrades.vec(_list.scene().get("cat", {}).get("stretch_every_s") if _list != null and _list.scene().get("cat") is Dictionary else null, Vector2(14, 26))
	return _rng.randf_range(range_s.x, range_s.y) if _rng != null else range_s.x


func _cat_cfg(key: String, fallback: float) -> float:
	var c: Variant = _list.scene().get("cat")
	return float((c as Dictionary).get(key, fallback)) if c is Dictionary else fallback


func _drip_cfg(key: String, fallback: float) -> float:
	var c: Variant = _list.scene().get("drip")
	return float((c as Dictionary).get(key, fallback)) if c is Dictionary else fallback


func _texture(file: String) -> Texture2D:
	if file.is_empty():
		return null
	if not _tex.has(file):
		var path: String = ART + file
		_tex[file] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _tex[file]


static func _light_texture() -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.35, Color(1, 1, 1, 0.55))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 128
	t.height = 128
	return t
