class_name RoomLighting
extends Node2D
## The room's readability pass (art bible 4.5 value structure, 4.6 lighting
## rules 4 and 5), built by [RoomBuilder] under the room's world node:
## [codeblock]
## Pools   (z -2) stepped additive pools of warm light on the wall behind
##                every candle and behind the hero, with a slow stepped flicker
## Dress   (z -2) corner cobwebs and warm motes drifting in the pools
## Edges   (z 1)  the lit 1 to 2 px top edge of floors, ledges and planks
## Drips   (z 1)  the odd drip from a ceiling underside
## HeroLight      one [PointLight2D], the lantern the Newcomer carries
## [/codeblock]
## Everything is a handful of sprites and rectangles: no screen reads, no
## shaders, one real light. The hero is found by group, so the player scene
## needs no change; until one exists the hero pool rests at the room centre.
## Reduce flashing holds every light steady; Reduce motion drops motes and
## drips. All numbers come from balance.rooms.lighting ([RoomLightingConfig]).

const VIEW_W: float = 640.0
const Z_BEHIND: int = -2
const Z_FRONT: int = 1

var _cfg: RoomLightingConfig
var _act: int = 1
var _pools: Array[Sprite2D] = []
var _pool_phase: PackedFloat32Array = PackedFloat32Array()
var _pool_alpha: float = 0.0
var _hero_pool: Sprite2D
var _hero_light: PointLight2D
var _hero: Node2D
var _rest: Vector2 = Vector2.ZERO
var _time: float = 0.0
var _edges: Array[Dictionary] = []
var _drips: Array[Dictionary] = []
var _front: Node2D
## Art round 4: the shown edge runs (unlit, tint divided out) and their node.
var _shown: Array[Dictionary] = []
var _shown_node: Node2D
## Art round 7 ([lane:combat]): the floor's warm light material (set by
## [RoomBuilder]); it takes the room tint once the room is up.
var floor_material: ShaderMaterial = null
## Art round 8 ([lane:combat]): the decor layer's light cap (set by
## [RoomBuilder]); it takes the room tint once the room is up.
var decor_material: ShaderMaterial = null
## Art round 9 ([lane:combat]): the material of an arena prop's lit lip
## ([method clamp_lips]); null when no prop took one.
var lip_material: ShaderMaterial = null
var _lip_tinted: bool = false
var _floor_tinted: bool = false
var _decor_tinted: bool = false


## Builds the pass for [param layout] in [param act] from [param cfg].
## [param cobweb_tex] is the atlas cobweb (null skips cobwebs).
func setup(layout: RoomLayout, act: int, cfg: RoomLightingConfig, cobweb_tex: Texture2D = null) -> void:
	_cfg = cfg
	_act = act
	_rest = layout.bounds_px().get_center()
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var behind := Node2D.new()
	behind.name = "Pools"
	behind.z_index = Z_BEHIND
	add_child(behind)
	_add_cobwebs(layout, behind, cobweb_tex)
	_pool_alpha = cfg.pool_alpha_for(act)
	var pool_tex: Texture2D = LightPoolTexture.texture(cfg.pool_band_radii(), cfg.band_alpha, cfg.dither_px)
	for l: Dictionary in layout.lights:
		var cell: Vector2i = l["cell"]
		var centre: Vector2 = (layout.cell_px(cell) + cfg.pool_offset_px).round()
		var s := _pool_sprite(pool_tex, cfg.pool_colour_for(act), _pool_alpha, add)
		# Art round 4: a candle standing on the floor throws a smaller pool
		# lifted clear of the floor, so it reads as a whole round disc and
		# not as a half dome (a "searchlight cone") cut by the ground.
		if layout.is_solid(cell + Vector2i.DOWN) and cfg.floor_pool_scale < 1.0:
			s.texture = LightPoolTexture.texture(cfg.floor_pool_band_radii(), cfg.band_alpha, cfg.dither_px)
			centre = floor_pool_centre(centre, float(cfg.pool_radius_px), cfg.floor_pool_scale, cfg.floor_pool_lift)
		s.position = centre
		behind.add_child(s)
		_pools.append(s)
		_pool_phase.append(float(RoomPalette.hash3(cell.x, cell.y, 17) % 628) / 100.0)
		_add_motes(behind, centre)
	_hero_pool = _pool_sprite(LightPoolTexture.texture(cfg.hero_band_radii(), cfg.band_alpha, cfg.dither_px), cfg.hero_colour, cfg.hero_alpha, add)
	_hero_pool.name = "HeroPool"
	_hero_pool.position = _rest
	behind.add_child(_hero_pool)
	var shown: bool = cfg.edge_is_shown(act)
	# Art round 5: a plank lip with shown rows is drawn with the floor's
	# shown edge (unshaded, the act's colours), never as a lit edge.
	var lip_rows: int = cfg.shown_oneway_rows(act)
	_edges = edge_runs(layout, 0 if shown else cfg.edge_px, 0 if lip_rows > 0 else cfg.oneway_edge_px_for(act))
	_shown = edge_runs(layout, cfg.shown_edge_rows(act), lip_rows) if shown else ([] as Array[Dictionary])
	# [lane:combat] typed empty array: an untyped [] stopped setup under Reduce motion.
	_drips.clear()
	if not cfg.reduce_motion:
		_drips = drip_sites(layout, cfg.drips_for(act), cfg.drip_period_s)
	_front = Node2D.new()
	_front.name = "Edges"
	_front.z_index = Z_FRONT
	_front.draw.connect(_draw_front)
	add_child(_front)
	if shown:
		# Art round 4: unshaded, so neither a light nor the room tint
		# reaches these rows: they show exactly as listed.
		_shown_node = Node2D.new()
		_shown_node.name = "ShownEdges"
		_shown_node.z_index = Z_FRONT
		_shown_node.light_mask = 0
		var unlit := CanvasItemMaterial.new()
		unlit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		_shown_node.material = unlit
		_shown_node.draw.connect(_draw_shown)
		add_child(_shown_node)
	set_process(true)


const NO_LIGHT_SHADER: Shader = preload("res://src/gameplay/rooms/lighting/no_light.gdshader")


## Art round 5: a material every 2D light skips (the room tint still
## applies): for the plank layer when balance.rooms.lighting.plane.oneway_lit
## is false.
static func no_light_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = NO_LIGHT_SHADER
	return m


const DECOR_CAP_SHADER: Shader = preload("res://src/gameplay/rooms/lighting/decor_cap.gdshader")


## Art round 8 ([lane:combat]): the decor layer's material: pixels at or
## over [member RoomLightingConfig.decor_keep_luma] show as painted and
## take no light. Null when the cap is off.
static func decor_cap_material(cfg: RoomLightingConfig) -> ShaderMaterial:
	if cfg == null or cfg.decor_keep_luma > 1.0:
		return null
	var m := ShaderMaterial.new()
	m.shader = DECOR_CAP_SHADER
	m.set_shader_parameter(&"keep_luma", cfg.decor_keep_luma)
	return m


## Art round 8 ([lane:combat]): one shared unshaded material (no light, no
## room tint): marks drawn with it land on their palette colour.
static func unshaded_material() -> CanvasItemMaterial:
	return TellMarks.unshaded_material()


const LIP_CLAMP_SHADER: Shader = preload("res://src/gameplay/rooms/lighting/lip_clamp.gdshader")
## Art round 9: the pale lip colour the shelf prop's art paints.
const PROP_LIP_FROM := Color("#DCD98E")


## Art round 9 ([lane:combat]): draws the lit top edge of each arena shelf
## under [param root] in the act's top edge colour (the first
## [method RoomLightingConfig.shown_edge_colours] row, as on the floors),
## exactly and with no light, so no candle lifts it off the palette.
## Returns how many sprites took the material.
func clamp_lips(root: Node) -> int:
	if root == null or _cfg == null:
		return 0
	var cols: Array[Color] = _cfg.shown_edge_colours(_act)
	if cols.is_empty():
		return 0
	var used: int = 0
	for n: Node in root.find_children("*", "AnimatedSprite2D", true, false):
		var spr: AnimatedSprite2D = n
		if not (spr.get_parent() is ArenaShelf) or spr.material != null:
			continue
		if lip_material == null:
			lip_material = lip_clamp_material(cols[0])
		spr.material = lip_material
		used += 1
	return used


## Art round 9 ([lane:combat]): the lip clamp material that redraws
## [constant PROP_LIP_FROM] pixels in [param lip] (for tests too).
static func lip_clamp_material(lip: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = LIP_CLAMP_SHADER
	m.set_shader_parameter(&"lip_from", Vector3(PROP_LIP_FROM.r, PROP_LIP_FROM.g, PROP_LIP_FROM.b))
	m.set_shader_parameter(&"lip_to", Vector3(lip.r, lip.g, lip.b))
	return m


const FLOOR_WARM_SHADER: Shader = preload("res://src/gameplay/rooms/lighting/floor_warm.gdshader")
const HERO_CAP_SHADER: Shader = preload("res://src/gameplay/rooms/lighting/figure_light_cap.gdshader")


## Art round 6 ([lane:combat]): the solid floor layer's material when
## [member RoomLightingConfig.floor_warm_on]: lights warm the stones towards
## Hearthlight in stepped bands and skip the bright moss lip and drips.
static func floor_warm_material(cfg: RoomLightingConfig, act: int = 1) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = FLOOR_WARM_SHADER
	m.set_shader_parameter(&"warm", Vector3(cfg.floor_warm.r, cfg.floor_warm.g, cfg.floor_warm.b))
	m.set_shader_parameter(&"warm_mix", cfg.floor_warm_mix_for(act))  # [lane:combat] art round 7: per act
	m.set_shader_parameter(&"lit_max_luma", cfg.floor_warm_lit_max)  # [lane:combat] art round 7
	m.set_shader_parameter(&"steps", cfg.floor_warm_steps)
	m.set_shader_parameter(&"max_luma", cfg.floor_warm_luma)
	return m


## Art round 6 ([lane:combat]): draws the hero [param hero] (its
## sprites) at a capped, steady light: unshaded, its art times the room
## tint [param tint] times [member RoomLightingConfig.hero_gain], no channel
## over [member RoomLightingConfig.hero_cap] (Candle N8), and its top rim in
## [member RoomLightingConfig.hero_rim] (Straw W6). A sprite that already
## has its own material keeps it. Returns the material, or null when off or
## when no sprite took it.
static func cap_hero(hero: Node, tint: Color, cfg: RoomLightingConfig) -> ShaderMaterial:
	if cfg == null or not cfg.hero_cap_on or hero == null:
		return null
	var m := ShaderMaterial.new()
	m.shader = HERO_CAP_SHADER
	m.set_shader_parameter(&"cap", Vector3(cfg.hero_cap.r, cfg.hero_cap.g, cfg.hero_cap.b))
	m.set_shader_parameter(&"rim", Vector3(cfg.hero_rim.r, cfg.hero_rim.g, cfg.hero_rim.b))
	m.set_shader_parameter(&"gain", hero_gain_vector(tint if cfg.hero_gain_by_tint else Color.WHITE, cfg.hero_gain))
	m.set_shader_parameter(&"keep_luma", cfg.hero_keep_luma)  # [lane:combat] art round 7
	var used: bool = false
	for n: Node in hero.find_children("*", "AnimatedSprite2D", true, false):
		var spr: AnimatedSprite2D = n
		if spr.material == null:
			spr.material = m
			used = true
	return m if used else null


## Art round 6 ([lane:combat]): the per-channel gain of the capped hero:
## the room tint [param tint] times [param gain].
static func hero_gain_vector(tint: Color, gain: float) -> Vector3:
	return Vector3(tint.r, tint.g, tint.b) * gain


## Art round 5: the shown runs as drawn (for tests): [{"rect", "oneway"}],
## each run showing the first rect height rows of [method shown_colours].
func shown_runs() -> Array[Dictionary]:
	return _shown


## Art round 5: every colour the shown edge pass paints (for tests and the
## palette check): one per row actually drawn, solid and plank alike.
func shown_painted() -> Array[Color]:
	var out: Array[Color] = []
	var cols: Array[Color] = shown_colours()
	for run: Dictionary in _shown:
		var r: Rect2 = run["rect"]
		for i: int in mini(cols.size(), int(r.size.y)):
			if not out.has(cols[i]):
				out.append(cols[i])
	return out


## Art round 4: the shown edge rows as drawn (for tests): one colour per row.
func shown_colours() -> Array[Color]:
	return _cfg.shown_edge_colours(_act) if _cfg != null else ([] as Array[Color])


func _draw_shown() -> void:
	var cols: Array[Color] = shown_colours()
	for run: Dictionary in _shown:
		var r: Rect2 = run["rect"]
		for i: int in mini(cols.size(), int(r.size.y)):
			_shown_node.draw_rect(Rect2(r.position + Vector2(0, i), Vector2(r.size.x, 1)), cols[i])


## The character light (scorecard readability lift): one [DirectionalLight2D]
## in add mode that lights only canvas items carrying the config's character
## light mask bit, so the hero and the enemies sit a value step above the
## lifted wall. No texture, no shadows: on the web it costs one light pass on
## a handful of sprites. Returns the light, or null when the act's energy is 0.
func add_character_light(boss: bool) -> DirectionalLight2D:
	var energy: float = _cfg.character_energy_for(_act, boss)
	if energy <= 0.0:
		return null
	var l := DirectionalLight2D.new()
	l.name = "CharacterLight"
	l.color = _cfg.character_colour
	l.energy = energy
	l.blend_mode = Light2D.BLEND_MODE_ADD
	l.range_item_cull_mask = _cfg.character_mask()
	l.shadow_enabled = false
	l.height = 1.0
	add_child(l)
	return l


## Adds [param mask] to the light mask of [param node] and every canvas item
## below it (light masks are per item, not inherited), so the character
## light reaches a figure built from many sprites. Safe on any node.
## Art round 5: [param room_lights] false also takes the figure off the
## room's own lights (layer 1: candles and the hero's lantern), so the
## character light alone lights it and a figure standing in a candle pool
## or beside the hero no longer clips to near white.
static func mark_character(node: Node, mask: int, room_lights: bool = true) -> void:
	if node.has_meta(&"figure_halo"):
		return
	if node is CanvasItem:
		var ci: CanvasItem = node
		ci.light_mask = (ci.light_mask if room_lights else (ci.light_mask & ~1)) | mask
	for c: Node in node.get_children():
		mark_character(c, mask, room_lights)


## Puts the figure halo behind [param figure] (feet origin, [param size]
## its body in px; taller figures get a taller halo). Drawn at absolute z -3
## (art round 3): over the backdrop, under the candle pools (so a pool keeps
## its round shape), the tiles and the figures. Returns the sprite, or null
## when the halo is off.
func add_halo(figure: Node2D, size: Vector2) -> Sprite2D:
	var a: float = _cfg.halo_alpha_for()
	if a <= 0.0 or figure == null:
		return null
	var s := Sprite2D.new()
	s.name = "FigureHalo"
	s.set_meta(&"figure_halo", true)
	s.texture = LightPoolTexture.texture(_cfg.halo_band_radii(), _cfg.halo_band_alpha, _cfg.dither_px)  # [lane:combat] hard bands, no checker
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.modulate = Color(_cfg.halo_colour_for(_act), a)  # [lane:combat] art round 9: per act
	if _cfg.halo_colour_by_act.has(str(_act)):  # [lane:combat] art round 9: an act's own halo colour shows exactly (no light lifts it off the act's shadow)
		s.material = unshaded_material()
	s.z_as_relative = false
	# Art round 3 ([lane:combat]): under the candle pools, so a pool stays
	# a whole round disc and a halo never cuts it into a cone.
	s.z_index = Z_BEHIND - 1
	# Art round 7 ([lane:combat]): the hero's halo sits over the pools.
	if _cfg.halo_hero_over_pools and figure.is_in_group(_cfg.hero_group):
		s.z_index = Z_BEHIND
	var k: Vector2 = halo_scale(size, _cfg.halo_radius_px)
	s.scale = k
	s.position = Vector2(0, -size.y * 0.5).round()
	figure.add_child(s)
	return s


## The halo's scale for a body of [param size] px around a halo of
## [param radius_px]: it covers the body with a quarter to spare, never
## smaller than the authored radius, wider than tall at most 1.5 to 1.
static func halo_scale(size: Vector2, radius_px: int) -> Vector2:
	var r: float = maxf(float(radius_px), 1.0)
	var sy: float = maxf(size.y * 0.625 / r, 1.0)
	var sx: float = clampf(maxf(size.x * 0.625 / r, 1.0), sy / 1.5, sy * 1.5)
	return Vector2(snappedf(sx, 0.25), snappedf(sy, 0.25))


## The config this pass was built from.
func config() -> RoomLightingConfig:
	return _cfg


## Number of candle pools built (for tests and the evidence notes).
func pool_count() -> int:
	return _pools.size()


## The node the hero pool follows, or null while none is in the hero group.
func hero() -> Node2D:
	return _hero


func _pool_sprite(tex: Texture2D, colour: Color, alpha: float, mat: CanvasItemMaterial) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.material = mat
	s.modulate = Color(colour, alpha)
	s.visible = alpha > 0.0
	# Art round 6 ([lane:combat]): a pool is light, not a lit surface: the
	# candle and lantern lights skip it, or they lifted its stepped orange
	# to a muddy olive.
	s.light_mask = 0
	return s


func _add_motes(parent: Node2D, centre: Vector2) -> void:
	if _cfg.motes_per_pool <= 0 or _cfg.reduce_motion:
		return
	var motes := CPUParticles2D.new()
	motes.position = centre
	motes.amount = _cfg.motes_per_pool
	motes.lifetime = 6.0
	motes.preprocess = 6.0
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	motes.emission_sphere_radius = _cfg.pool_radius_px * 0.55
	motes.direction = Vector2(0.3, -1.0)
	motes.spread = 60.0
	motes.gravity = Vector2.ZERO
	motes.initial_velocity_min = 1.0
	motes.initial_velocity_max = 4.0
	var ramp := Gradient.new()
	ramp.set_color(0, Color(_cfg.mote_colour, 0.0))
	ramp.add_point(0.25, Color(_cfg.mote_colour, 0.8))
	ramp.add_point(0.75, Color(_cfg.mote_colour, 0.6))
	ramp.set_color(ramp.get_point_count() - 1, Color(_cfg.mote_colour, 0.0))
	motes.color_ramp = ramp
	parent.add_child(motes)


func _add_cobwebs(layout: RoomLayout, parent: Node2D, tex: Texture2D) -> void:
	if tex == null:
		return
	for site: Dictionary in cobweb_sites(layout, _cfg.cobwebs_for(_act)):
		var s := Sprite2D.new()
		s.texture = tex
		s.centered = false
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.flip_h = site["flip"]
		s.position = layout.cell_px(site["cell"])
		s.modulate = Color(1, 1, 1, _cfg.cobweb_alpha)
		parent.add_child(s)


func _process(delta: float) -> void:
	_time += delta
	if _cfg.flicker_enabled():
		for i: int in _pools.size():
			_pools[i].modulate.a = _pool_alpha * _cfg.flicker_gain(_time, _pool_phase[i])
	_follow_hero()
	if not _drips.is_empty():
		_front.queue_redraw()


## Art round 4: the centre of a floor candle's pool from its usual
## [param centre]: raised [param lift] of the scaled radius ([param radius]
## times [param scale]), on whole pixels.
static func floor_pool_centre(centre: Vector2, radius: float, scale: float, lift: float) -> Vector2:
	return (centre - Vector2(0.0, radius * scale * lift)).round()


## Art round 3: how much of the hero pool shows at [param at] with candle
## pools at [param centres] (radius [param pool_r]; the hero pool's
## radius [param hero_r]): 1 when clear of them all, 0 once the two discs
## overlap by half the hero radius, linear between.
static func hero_pool_fade(at: Vector2, centres: PackedVector2Array, pool_r: float, hero_r: float) -> float:
	var touch: float = pool_r + hero_r
	var gone: float = pool_r + hero_r * 0.5
	var f: float = 1.0
	for c: Vector2 in centres:
		var d: float = at.distance_to(c)
		f = minf(f, clampf((d - gone) / maxf(touch - gone, 1.0), 0.0, 1.0))
	return f


func _pool_centres() -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Sprite2D in _pools:
		out.append(p.position)
	return out


## Finds the hero by group and keeps the hero pool (and the carried light)
## on whole pixels behind them. A hero that already carries a light of its
## own (the stand-in, or a later player scene) keeps it and gets no second.
func _follow_hero() -> void:
	if floor_material != null and not _floor_tinted and is_inside_tree():  # [lane:combat] art round 7
		var tint: Color = EnemyVisual.room_tint(self)
		floor_material.set_shader_parameter(&"room_tint", Vector3(tint.r, tint.g, tint.b))
		_floor_tinted = true
	if decor_material != null and not _decor_tinted and is_inside_tree():  # [lane:combat] art round 8
		var dt: Color = EnemyVisual.room_tint(self)
		decor_material.set_shader_parameter(&"room_tint", Vector3(dt.r, dt.g, dt.b))
		_decor_tinted = true
	if lip_material != null and not _lip_tinted and is_inside_tree():  # [lane:combat] art round 9
		var lt: Color = EnemyVisual.room_tint(self)
		lip_material.set_shader_parameter(&"room_tint", Vector3(lt.r, lt.g, lt.b))
		_lip_tinted = true
	if not is_instance_valid(_hero):
		_hero = get_tree().get_first_node_in_group(_cfg.hero_group) as Node2D if is_inside_tree() else null
		if _hero != null and _hero_light == null and _cfg.hero_light_energy > 0.0 and _hero.find_children("*", "PointLight2D", true, false).is_empty():
			_hero_light = PointLight2D.new()
			_hero_light.name = "HeroLight"
			_hero_light.texture = LightPoolTexture.texture(_cfg.hero_band_radii(), _cfg.band_alpha, _cfg.dither_px)
			_hero_light.color = _cfg.hero_colour
			_hero_light.energy = _cfg.hero_light_energy
			_hero_light.blend_mode = Light2D.BLEND_MODE_ADD
			_hero_light.shadow_enabled = false
			add_child(_hero_light)
	var target: Vector2 = _rest
	if is_instance_valid(_hero):
		target = to_local(_hero.global_position) + _cfg.hero_offset_px
	target = target.round()
	_hero_pool.position = target
	# Art round 3 ([lane:combat]): the hero pool fades out as it meets a
	# candle pool, so two stepped discs never stack into a cone.
	_hero_pool.modulate.a = _cfg.hero_alpha * hero_pool_fade(target, _pool_centres(), float(_cfg.pool_radius_px), float(_cfg.hero_radius_px))
	if _hero_light != null:
		_hero_light.position = target


func _draw_front() -> void:
	var cols: Array[Color] = _cfg.edge_colours(_act)
	for run: Dictionary in _edges:
		var r: Rect2 = run["rect"]
		_front.draw_rect(Rect2(r.position, Vector2(r.size.x, 1)), cols[0])
		if r.size.y > 1.0:
			_front.draw_rect(Rect2(r.position + Vector2(0, 1), Vector2(r.size.x, r.size.y - 1.0)), cols[1])
	var drip: Color = _cfg.drip_colour(_act)
	for d: Dictionary in _drips:
		var y: float = drip_offset(_time + float(d["phase"]), _cfg.drip_period_s, _cfg.drip_gravity, float(d["fall_px"]))
		if y >= 0.0:
			var at: Vector2 = d["pos"]
			_front.draw_rect(Rect2(at.x, at.y + floorf(y), 1, 2), drip)


## The lit top edges of [param layout] as merged horizontal runs:
## [{"rect": Rect2 in room pixels, "oneway": bool}]. A solid cell is lit when
## the cell above is open air or a plank (not stone, not water, not the
## ceiling row); a plank is always lit. [param solid_px] and
## [param oneway_px] are the edge heights (0 skips that kind).
static func edge_runs(layout: RoomLayout, solid_px: int, oneway_px: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var t: int = RoomLayout.TILE_PX
	for y: int in layout.height:
		var start: int = -1
		var kind: int = 0
		for x: int in layout.width + 1:
			var k: int = 0
			var cell := Vector2i(x, y)
			if x < layout.width:
				if layout.is_oneway(cell) and oneway_px > 0:
					k = 2
				elif y > 0 and solid_px > 0 and layout.is_solid(cell) and not layout.is_solid(cell + Vector2i.UP) and not layout.is_water(cell + Vector2i.UP):
					k = 1
			if k != kind:
				if kind != 0:
					out.append({"rect": Rect2(start * t, y * t, (x - start) * t, solid_px if kind == 1 else oneway_px), "oneway": kind == 2})
				start = x
				kind = k
	return out


## Where drips fall in [param layout]: up to [param per_screen] per 640 px,
## from ceiling undersides in the upper half with at least three open cells
## below, spread evenly and chosen without randomness.
## [{"pos": Vector2 (under the stone), "fall_px": float, "phase": float}].
static func drip_sites(layout: RoomLayout, per_screen: int, period_s: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var want: int = per_screen * maxi(int(ceil(layout.width * RoomLayout.TILE_PX / VIEW_W)), 1)
	if want <= 0 or layout.width <= 0:
		return out
	var t: int = RoomLayout.TILE_PX
	var span: int = maxi(layout.width / want, 1)
	for i: int in want:
		var x0: int = i * span + RoomPalette.hash3(i, layout.width, 5) % span
		for step: int in span:
			var x: int = (x0 + step - i * span) % span + i * span
			var site: Dictionary = _drip_at(layout, x)
			if not site.is_empty():
				site["pos"] = Vector2(x * t + 3 + RoomPalette.hash3(x, i, 9) % 10, int(site["row"]) * t)
				site["phase"] = period_s * float(RoomPalette.hash3(x, i, 13) % 100) / 100.0
				out.append(site)
				break
	return out


static func _drip_at(layout: RoomLayout, x: int) -> Dictionary:
	if x <= 0 or x >= layout.width - 1:
		return {}
	for y: int in range(1, layout.height / 2):
		if _open(layout, Vector2i(x, y)) and layout.is_solid(Vector2i(x, y - 1)):
			var fall: int = 0
			while y + fall < layout.height and _open(layout, Vector2i(x, y + fall)):
				fall += 1
			if fall >= 3:
				return {"row": y, "fall_px": float(fall * RoomLayout.TILE_PX)}
			return {}
		if not _open(layout, Vector2i(x, y)):
			continue
	return {}


static func _open(layout: RoomLayout, cell: Vector2i) -> bool:
	return not layout.is_solid(cell) and not layout.is_oneway(cell) and not layout.is_water(cell)


## Pixels a drip has fallen at [param time_s] in a cycle of [param period_s]:
## it hangs for the first half of the cycle (0), then falls under
## [param gravity] until it has covered [param fall_px], and is gone (-1)
## for the rest of the cycle.
static func drip_offset(time_s: float, period_s: float, gravity: float, fall_px: float) -> float:
	var t: float = fposmod(time_s, period_s) - period_s * 0.5
	if t <= 0.0:
		return 0.0
	var y: float = 0.5 * gravity * t * t
	return y if y < fall_px - 2.0 else -1.0


## Corner cobwebs for [param layout]: up to [param per_screen] per 640 px, in
## open cells of the upper half whose ceiling and one side wall are stone.
## [{"cell": Vector2i, "flip": bool}] (flip mirrors the web into a right
## corner). Chosen without randomness, left corners and right alternating.
static func cobweb_sites(layout: RoomLayout, per_screen: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var want: int = per_screen * maxi(int(ceil(layout.width * RoomLayout.TILE_PX / VIEW_W)), 1)
	if want <= 0:
		return out
	var found: Array[Dictionary] = []
	for y: int in range(0, layout.height / 2):
		for x: int in layout.width:
			var cell := Vector2i(x, y)
			if not _open(layout, cell) or not (y == 0 or layout.is_solid(cell + Vector2i.UP)):
				continue
			if layout.is_solid(cell + Vector2i.LEFT):
				found.append({"cell": cell, "flip": false})
			elif layout.is_solid(cell + Vector2i.RIGHT):
				found.append({"cell": cell, "flip": true})
	if found.is_empty():
		return out
	var stride: int = maxi(found.size() / want, 1)
	var i: int = RoomPalette.hash3(layout.width, found.size(), 3) % stride
	while i < found.size() and out.size() < want:
		out.append(found[i])
		i += stride
	return out
