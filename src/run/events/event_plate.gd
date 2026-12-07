class_name EventPlate
extends Control
## The illustrated plate on the event page: the event's painted vignette
## ([method EventArt.path], 256 x 192, shown at 1x so every
## art pixel is a whole number of screen pixels), framed like a printed book
## plate (an ink rule, a strip of page, a heavier ink rule), with a quiet
## idle ambience on top: candle and lamp flames breathe (an additive glow
## with a soft falloff and no rim, bible 4.6 rule 4 and 5), dust, drips,
## gilt or embers drift by, and a soft Ink fall-off darkens the plate's
## corners at run time (the plates themselves carry no painted ring). The
## painted plate is regraded at draw time ([EventPlateGrade], balance
## ui.events.plate_grade): a levels lift with a slight warm tint.
##
## Without a painted file the procedural [EventVignette] is drawn instead.
## Reduce motion (settings or the system preference) stills the motes and
## calms the flicker; [method set_reduced_motion] applies a change at once.
## The frame's ink is the theme's [code]LabelInk[/code] colour, so the shared
## UI kit's palette reaches it without a hard-coded colour here.
## [codeblock]
## var plate := EventPlate.new()
## plate.setup(event_id, act, event, db.balance("ui").get("events", {}), reduced, seed)
## [/codeblock]

## Ink rule width, page gap and inner rule width, in game pixels.
const RULE_OUTER: int = 1
const RULE_GAP: int = 2
const RULE_INNER: int = 1
## Total frame on each side of the picture.
const FRAME: int = RULE_OUTER + RULE_GAP + RULE_INNER

## Mote colours per kind (palette: art bible 4.1 and 4.2).
const MOTE_COLOURS: Dictionary = {
	&"dust": [Color("#CBBFB8"), Color("#F2CF8C")],
	&"drip": [Color("#C2E3DC"), Color("#7FB3B8")],
	&"gilt": [Color("#FFE27A"), Color("#F7A13B")],
	&"ember": [Color("#FFB54D"), Color("#E07B23")],
}
## Pixel size of the glow and edge textures (drawn with linear filtering).
const GLOW_TEXTURE_PX: int = 64
## Stops sampled along the glow's radius.
const GLOW_STOPS: int = 9
## Glow tint per kind (Hearthlight for flames, Spark for the vault's lamps).
const GLOW_COLOURS: Dictionary = {
	&"dust": Color("#FFB54D"), &"gilt": Color("#FFE27A"), &"ember": Color("#E07B23"), &"drip": Color("#A6E0CC"),
}

var event_id: String = ""
var kind: StringName = &"dust"
var painted: bool = false
## The regrade applied to the painted plate ([EventPlateGrade]); the
## identity grade when none is.
var grade: Dictionary = EventPlateGrade.IDENTITY

var _art: Control
var _motes: EventPlateMotes
var _motes_full: int = 0
var _flames: Array[Vector3] = []
var _flickers: Array[FireFlicker] = []
var _glows: Array[TextureRect] = []
var _cfg: Dictionary = {}
var _reduced: bool = false
var _glow_alpha: float = 0.2
var _ambience: Control


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(EventArt.PLATE_SIZE + Vector2i(FRAME * 2, FRAME * 2))
	size = custom_minimum_size


## Builds the plate for [param p_event_id] in [param act]. [param event] is
## the events.json entry (for the motif and the Tale), [param cfg] the
## ui.events balance section, [param reduced] the Reduce motion state and
## [param seed] seeds the motes (same seed, same drift).
func setup(p_event_id: String, act: int, event: Dictionary, cfg: Dictionary, reduced: bool, seed: int) -> void:
	event_id = p_event_id
	_cfg = cfg
	kind = EventArt.ambience_kind(act, event)
	painted = EventArt.has_art(event_id)
	var inner := Vector2(EventArt.PLATE_SIZE)
	var clip := Control.new()
	clip.position = Vector2(FRAME, FRAME)
	clip.size = inner
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(clip)
	if painted:
		var rect := TextureRect.new()
		rect.texture = load(EventArt.path(event_id))
		rect.stretch_mode = TextureRect.STRETCH_KEEP
		rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		rect.size = inner
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# The regrade (a levels lift at draw time; the file stays as painted).
		grade = EventPlateGrade.resolve(cfg.get("plate_grade", {}), event_id)
		if not EventPlateGrade.is_identity(grade):
			rect.material = EventPlateGrade.material(grade)
		_art = rect
	else:
		var v := EventVignette.new()
		v.act = act
		v.motif = EventCatalogue.motif(event)
		v.size = inner
		_art = v
	clip.add_child(_art)
	_build_edge(clip)
	_ambience = Control.new()
	_ambience.size = inner
	_ambience.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ambience.draw.connect(_draw_motes)
	clip.add_child(_ambience)
	_build_glows(clip)
	var counts: Variant = cfg.get("motes", {})
	_motes_full = int((counts as Dictionary).get(String(kind), 8)) if counts is Dictionary else 8
	var speeds: Variant = cfg.get("mote_speed_px_s", {})
	var spd: float = float((speeds as Dictionary).get(String(kind), 4.0)) if speeds is Dictionary else 4.0
	_motes = EventPlateMotes.new(kind, _motes_full, EventArt.PLATE_SIZE, seed, spd)
	set_reduced_motion(reduced)


## Applies Reduce motion now: motes thin out (balance ui.events
## reduced_motes_scale) and the flames breathe slower and shallower.
func set_reduced_motion(reduced: bool) -> void:
	_reduced = reduced
	var depth: float = float(_cfg.get("flicker_depth", 0.18))
	var rate: float = float(_cfg.get("flicker_rate_hz", 3.0))
	if reduced:
		depth *= float(_cfg.get("reduced_flicker_scale", 0.35))
		rate *= float(_cfg.get("reduced_flicker_scale", 0.35))
	for f: FireFlicker in _flickers:
		f.depth = depth
		f.rate_hz = rate
	if _ambience != null:
		_ambience.visible = not reduced or float(_cfg.get("reduced_motes_scale", 0.0)) > 0.0
	set_process(true)


## True while Reduce motion is applied.
func is_motion_reduced() -> bool:
	return _reduced


## Flame points used for the glow (plate pixels and radius).
func flames() -> Array[Vector3]:
	return _flames


func _build_glows(parent: Control) -> void:
	if not painted or kind == &"drip":
		return
	_flames = EventArt.lights_from(_cfg.get("plate_lights", {}) if _cfg.get("plate_lights", {}) is Dictionary else {}, event_id)
	if _flames.is_empty():
		return
	_glow_alpha = float(_cfg.get("glow_alpha", 0.2))
	var tex: Texture2D = glow_texture(GLOW_TEXTURE_PX, float(_cfg.get("glow_falloff_end", 0.85)))
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var tint: Color = GLOW_COLOURS.get(kind, GLOW_COLOURS[&"dust"])
	var i: int = 0
	for f: Vector3 in _flames:
		var g := TextureRect.new()
		g.texture = tex
		g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		g.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		g.material = add
		g.size = Vector2(f.z, f.z) * 2.0
		g.position = Vector2(f.x, f.y) - Vector2(f.z, f.z)
		g.modulate = Color(tint, _glow_alpha)
		g.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(g)
		_glows.append(g)
		_flickers.append(FireFlicker.new(hash(event_id) + i * 31, float(_cfg.get("flicker_rate_hz", 3.0)),
			float(_cfg.get("flicker_smoothing_s", 0.12)), float(_cfg.get("flicker_depth", 0.18))))
		i += 1


## Glow strength at [param t] of the radius (0 centre, 1 rim): it falls as
## (1 - t / end) squared and is nothing from [param end] outward, so the
## light has no visible rim (critic: the old glow showed a hard ring).
static func glow_falloff(t: float, end: float) -> float:
	if end <= 0.0 or t >= end:
		return 0.0
	var u: float = 1.0 - maxf(t, 0.0) / end
	return u * u


## A soft round glow texture [param px] across whose alpha follows
## [method glow_falloff] (runtime light may be soft: art bible 4.6 rule 5).
static func glow_texture(px: int, end: float) -> GradientTexture2D:
	var g := Gradient.new()
	var offsets := PackedFloat32Array()
	var colours := PackedColorArray()
	for i: int in GLOW_STOPS:
		var t: float = float(i) / float(GLOW_STOPS - 1)
		offsets.append(t)
		colours.append(Color(1, 1, 1, glow_falloff(t, end)))
	g.offsets = offsets
	g.colors = colours
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.width = px
	tex.height = px
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	return tex


## Edge darkening at [param t] (0 centre, 1 a corner of the plate): none
## inside [param start], then rising smoothly to [param alpha] at the
## corners. The plates carry no painted ring (critic round 1); this is the
## only edge fall-off, soft and at run time.
static func edge_falloff(t: float, start: float, alpha: float) -> float:
	if t <= start or start >= 1.0:
		return 0.0
	var u: float = clampf((t - start) / (1.0 - start), 0.0, 1.0)
	return alpha * u * u * (3.0 - 2.0 * u)


# A soft Ink fall-off over the plate's edges (balance ui.events
# edge_falloff_alpha, 0 for none, and edge_falloff_start).
func _build_edge(parent: Control) -> void:
	var alpha: float = float(_cfg.get("edge_falloff_alpha", 0.0))
	if alpha <= 0.0 or not painted:
		return
	var start: float = float(_cfg.get("edge_falloff_start", 0.6))
	var g := Gradient.new()
	var offsets := PackedFloat32Array()
	var colours := PackedColorArray()
	for i: int in GLOW_STOPS:
		var t: float = float(i) / float(GLOW_STOPS - 1)
		offsets.append(t)
		colours.append(Color(UiPalette.INK, edge_falloff(t, start, alpha)))
	g.offsets = offsets
	g.colors = colours
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.width = GLOW_TEXTURE_PX
	tex.height = GLOW_TEXTURE_PX
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 1.0)
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	r.size = Vector2(EventArt.PLATE_SIZE)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)


func _process(delta: float) -> void:
	for i: int in _glows.size():
		var level: float = _flickers[i].step(delta)
		_glows[i].modulate.a = clampf(_glow_alpha * level, 0.0, 1.0)
	if _motes == null or not _ambience.visible:
		return
	_motes.step(delta * (float(_cfg.get("reduced_motes_scale", 0.0)) if _reduced else 1.0))
	_ambience.queue_redraw()


func _draw_motes() -> void:
	if _motes == null:
		return
	var cols: Array = MOTE_COLOURS.get(kind, MOTE_COLOURS[&"dust"])
	var shown: int = _motes.count()
	if _reduced:
		shown = roundi(float(shown) * float(_cfg.get("reduced_motes_scale", 0.0)))
	var h: int = _motes.mote_height()
	var pts: Array[Vector2i] = _motes.points()
	for i: int in mini(shown, pts.size()):
		_ambience.draw_rect(Rect2(Vector2(pts[i]), Vector2(1, h)), cols[i % cols.size()])


func _draw() -> void:
	var ink: Color = get_theme_color(&"font_color", &"LabelInk")
	var s: Vector2 = size
	# Filled rects, not outlines, so every rule sits on whole pixels.
	var w: float = float(RULE_OUTER)
	draw_rect(Rect2(0, 0, s.x, w), ink)
	draw_rect(Rect2(0, s.y - w, s.x, w), ink)
	draw_rect(Rect2(0, 0, w, s.y), ink)
	draw_rect(Rect2(s.x - w, 0, w, s.y), ink)
	# The heavier inner rule: an ink block the picture covers but for its edge.
	var o: float = float(RULE_OUTER + RULE_GAP)
	draw_rect(Rect2(Vector2(o, o), s - Vector2(o, o) * 2.0), ink)
