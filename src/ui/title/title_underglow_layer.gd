class_name TitleUnderglowLayer
extends Node2D
## The cellar threat at the size of the whole title picture, drawn over the
## painting on its own 640 x 360 grid and under [TitleCellarLayer]'s close
## detail. Few elements, each with a real source:
## [br]- three low cellar windows, each its own shape, dark inside with the
##   light leaking up from below, and now and then a shape crossing behind
##   the bars and blocking it;
## [br]- a shaped pool of light under each window and under the bulkhead (a
##   soft run-time light, art bible 4.6 rules 4 and 5) with a few hard
##   Cellar Mould pixels where it lands on stone and moss;
## [br]- one streak in the wet road under each of those four sources, drawn
##   like the painting's own window reflections, and nothing else;
## [br]- the slow feeler out of the broken window in the calm, and tendrils
##   over the road on a beat (thick at the root, a pixel at the tip, their
##   upper edge lit);
## [br]- puddles ringing on a thud, the downstairs windows burning green
##   for a moment, the inn sign swinging;
## [br]- for the length of a lightning flash, the ground-floor plaster lit
##   from its foot in two bands with three long hooked claws across it (a
##   slow rise and fall under Reduce flashing).
## [br][TitleThreat] decides what and when; [TitleUnderglowArt] holds the
## pixels, read off the painting by its generator.
##
## Cost: about fifty small textures baked once at start (one per map and
## glow level); the node redraws only when the picture changes, and a
## redraw is about twenty small texture blits plus, while a tendril is out,
## up to two hundred small rects. No shader, no full-screen work.
## [codeblock]
## underglow.configure(cellar.threat, art_texture, under_cfg)
## underglow.rain = rain_layer   # optional: the sign's sky follows the lightning
## [/codeblock]

## The painted inn sign (it swings on the big beat) and the sky around it
## that a swing may uncover.
const SIGN := Rect2(57, 181, 30, 37)
const SIGN_SKY := Rect2(54, 181, 36, 37)
## The sign's rows in three bands: the head hangs still, the foot swings
## the whole way (a whole-pixel shear).
const SIGN_BANDS: Array[Vector2i] = [Vector2i(181, 9), Vector2i(190, 10), Vector2i(200, 18)]
## Rows of the shadow revealed per step of the slow rise.
const SHADOW_STEP_PX: int = 2
## The pools' colour: Cellar Mould 5.
const POOL_COLOUR := Color("#B8B254")

## The beats (shared with [TitleCellarLayer]).
var threat: TitleThreat
## The rain, for the sky's colour behind the swinging sign during lightning.
var rain: RainLayer
## The pool on the ground under a source: its half width and half height
## (art px), how far under the ground row its centre lies, and its alpha at
## underglow level 0 to 5 (balance.ui.title.threat.under.pool_*).
var pool_half := Vector2(22, 7)
var pool_drop_px: float = 3.0
var pool_alpha: PackedFloat32Array = [0.0, 0.4, 0.55, 0.7, 0.85, 1.0]
## The wash on the stone round a cellar window's foot: half size and alpha
## as a share of the pool's (balance.ui.title.threat.under.wash_*).
var wash_half := Vector2(15, 9)
var wash_share: float = 0.6
## Tendrils: px from the tip that stay one px thick, px that stay two
## thick (three beyond), and the px between breaks in the lit edge
## (balance.ui.title.threat.tendrils.*).
var tip_px: int = 5
var neck_px: int = 14
var edge_break_px: int = 9

var _art: Texture2D
var _grille: Array[Array] = []
var _spill: Array[Array] = []
var _streak: Array[Array] = []
var _shadow: Texture2D
var _panes: Array[Texture2D] = []
var _tendril_len: PackedInt32Array = []
# Per source: its soft lights (pool, and the wash for a cellar window).
var _lights: Array[Array] = []
var _light_level: PackedInt32Array = []
var _signature: String = ""


## Draws from [param p_threat] (stepped by [TitleCellarLayer]) over the
## title art [param art] (for the sign), and bakes the textures.
## [param under]: balance.ui.title.threat.under (the pools) and
## [param tendrils]: balance.ui.title.threat.tendrils (their taper).
func configure(p_threat: TitleThreat, art: Texture2D, under: Dictionary = {}, tendrils: Dictionary = {}) -> void:
	threat = p_threat
	_art = art
	var alpha: Variant = under.get("pool_alpha", [])
	if alpha is Array:
		for i: int in mini((alpha as Array).size(), pool_alpha.size()):
			pool_alpha[i] = clampf(float(alpha[i]), 0.0, 1.0)
	pool_half = _vec(under.get("pool_half_px"), pool_half)
	pool_drop_px = float(under.get("pool_drop_px", pool_drop_px))
	wash_half = _vec(under.get("wash_half_px"), wash_half)
	wash_share = clampf(float(under.get("wash_share", wash_share)), 0.0, 1.0)
	tip_px = maxi(1, int(tendrils.get("tip_px", tip_px)))
	neck_px = maxi(tip_px + 1, int(tendrils.get("neck_px", neck_px)))
	edge_break_px = maxi(3, int(tendrils.get("edge_break_px", edge_break_px)))
	for group: Array in _lights:
		for s: Sprite2D in group:
			s.queue_free()
	_lights.clear()
	_build_lights()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if threat != null:
		threat.ripple_rings = TitleUnderglowArt.RING_COUNT
		var spans: PackedInt32Array = []
		for r: Rect2 in TitleUnderglowArt.GRILLES_INNER:
			spans.append(int(r.size.x))
		threat.grille_span_px = spans
	if _grille.is_empty():
		_bake()
	_signature = ""
	queue_redraw()


func _bake() -> void:
	var grilles: Array[PackedStringArray] = [TitleUnderglowArt.GRILLE_A, TitleUnderglowArt.GRILLE_B, TitleUnderglowArt.GRILLE_C]
	var spills: Array[PackedStringArray] = [TitleUnderglowArt.SPILL_0, TitleUnderglowArt.SPILL_1, TitleUnderglowArt.SPILL_2, TitleUnderglowArt.SPILL_3]
	var streaks: Array[PackedStringArray] = [TitleUnderglowArt.STREAK_0, TitleUnderglowArt.STREAK_1, TitleUnderglowArt.STREAK_2, TitleUnderglowArt.STREAK_3]
	for map: PackedStringArray in grilles:
		_grille.append(_levels(map, 0))
	for map: PackedStringArray in spills:
		_spill.append(_levels(map, 1))
	for map: PackedStringArray in streaks:
		_streak.append(_levels(map, 1))
	_shadow = TitleUnderglowArt.texture(TitleUnderglowArt.SHADOW)
	for map: PackedStringArray in [TitleUnderglowArt.PANE_MIDDLE, TitleUnderglowArt.PANE_RIGHT,
			TitleUnderglowArt.REFLECTION_MIDDLE, TitleUnderglowArt.REFLECTION_RIGHT]:
		_panes.append(TitleUnderglowArt.texture(map))
	# Each tendril's own length, so they all reach their ends together.
	var t: PackedInt32Array = TitleUnderglowArt.TENDRILS
	for i: int in range(0, t.size(), 5):
		var which: int = t[i + 3]
		if which >= _tendril_len.size():
			_tendril_len.resize(which + 1)
		_tendril_len[which] = maxi(_tendril_len[which], t[i + 2])


# [param map] at every underglow level from [param from] up (null below).
static func _levels(map: PackedStringArray, from: int) -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	for level: int in TitleUnderglowArt.MAX_LEVEL + 1:
		out.append(TitleUnderglowArt.texture(map, level) if level >= from else null)
	return out


# The shaped pools: one soft additive light on the ground under each source
# and one washing the stone round each cellar window's foot. Run-time
# lights may be soft; nothing soft is painted into the maps.
func _build_lights() -> void:
	var tex: GradientTexture2D = TitleLightsLayer.glow_texture(64)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_light_level.resize(TitleUnderglowArt.SOURCES.size())
	_light_level.fill(-1)
	for i: int in TitleUnderglowArt.SOURCES.size():
		var src: Vector2 = TitleUnderglowArt.SOURCES[i]
		var group: Array[Sprite2D] = [_light(tex, add, Vector2(src.x, src.y + pool_drop_px), pool_half)]
		if i < TitleUnderglowArt.GRILLES_AT.size():
			group.append(_light(tex, add, Vector2(src.x, float(TitleUnderglowArt.SOURCE_SILL_Y[i]) - 1.0), wash_half))
		_lights.append(group)


func _light(tex: Texture2D, mat: Material, at: Vector2, half: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.material = mat
	s.position = at
	s.scale = half * 2.0 / 64.0
	s.modulate = Color(POOL_COLOUR, 0.0)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	s.show_behind_parent = true
	add_child(s)
	return s


func _process(_delta: float) -> void:
	if threat == null:
		return
	for i: int in _lights.size():
		var level: int = _source_level(i)
		if level == _light_level[i]:
			continue
		_light_level[i] = level
		for k: int in _lights[i].size():
			(_lights[i][k] as Sprite2D).modulate.a = pool_alpha[level] * (1.0 if k == 0 else wash_share)
	var sig: String = _state_signature()
	if sig != _signature:
		_signature = sig
		queue_redraw()


# The light of source [param i] now: a cellar window's own level (a passing
# shape dims it), the bulkhead at the common level.
func _source_level(i: int) -> int:
	if not threat.enabled:
		return 0
	var level: int = threat.grille_level(i) if i < TitleUnderglowArt.GRILLES_AT.size() else threat.under_level()
	return clampi(level, 0, TitleUnderglowArt.MAX_LEVEL)


# Everything the picture depends on, so a still picture is not redrawn.
func _state_signature() -> String:
	var dx: int = threat.sign_dx()
	var windows: String = ""
	for i: int in TitleUnderglowArt.GRILLES_AT.size():
		windows += "%d,%d;" % [_source_level(i), threat.passer(i)]
	return "%d|%s|%d|%d|%d|%.2f|%.2f|%d|%d|%d" % [
		threat.under_level(), windows, threat.ripple_ring(), int(threat.tendril_reach() * 100.0),
		int(threat.feeler_reach() * 100.0), threat.window_green(0), threat.window_green(1),
		_shadow_rows(), dx, _lift() if dx != 0 else 0]


func _draw() -> void:
	if threat == null or not threat.enabled:
		return
	for i: int in TitleUnderglowArt.SOURCES.size():
		var level: int = _source_level(i)
		if level > 0:
			draw_texture(_streak[i][level], TitleUnderglowArt.STREAKS_AT[i])
			draw_texture(_spill[i][level], TitleUnderglowArt.SPILLS_AT[i])
	_draw_green()
	_draw_ripples()
	_draw_shadow()
	for i: int in TitleUnderglowArt.GRILLES_AT.size():
		draw_texture(_grille[i][_source_level(i)], TitleUnderglowArt.GRILLES_AT[i])
		_draw_passer(i)
	_draw_tendrils()
	_draw_sign()


# The shape crossing behind a window's bars: Ink, clipped to the opening,
# its shoulder a px lower at the leading edge.
func _draw_passer(i: int) -> void:
	var x: int = threat.passer(i)
	if x == TitleThreat.PASS_NONE:
		return
	var inner: Rect2 = TitleUnderglowArt.GRILLES_INNER[i]
	var body := Rect2(inner.position.x + float(x), inner.position.y + 1.0, threat.pass_width_px, inner.size.y - 1.0).intersection(inner)
	if body.size.x > 0.0:
		draw_rect(body, UiPalette.INK)
	var head := Rect2(inner.position.x + float(x) + 1.0, inner.position.y, threat.pass_width_px - 2, 1).intersection(inner)
	if head.size.x > 0.0:
		draw_rect(head, UiPalette.INK)


# The downstairs windows and their reflections gone green.
func _draw_green() -> void:
	@warning_ignore("integer_division")
	var n: int = _panes.size() / 2
	for i: int in n:
		var a: float = threat.window_green(i)
		if a <= 0.0:
			continue
		var m := Color(1, 1, 1, a)
		draw_texture(_panes[i], TitleUnderglowArt.PANES_AT[i], m)
		draw_texture(_panes[n + i], TitleUnderglowArt.PANES_AT[n + i], m)


# Stepped rings on the puddles: the newest ring bright, the one before dim.
func _draw_ripples() -> void:
	var ring: int = threat.ripple_ring()
	if ring < 0:
		return
	var r: PackedInt32Array = TitleUnderglowArt.RIPPLES
	for i: int in range(0, r.size(), 4):
		var k: int = r[i + 1]
		if k == ring:
			draw_rect(Rect2(r[i + 2], r[i + 3], 1, 1), UiPalette.FROST)
		elif k == ring - 1:
			draw_rect(Rect2(r[i + 2], r[i + 3], 1, 1), UiPalette.DAMP)


func _shadow_rows() -> int:
	var a: float = threat.shadow_amount()
	if a <= 0.0:
		return 0
	var h: int = _shadow.get_height() if _shadow != null else 0
	return h if a >= 1.0 else int(a * float(h) / float(SHADOW_STEP_PX)) * SHADOW_STEP_PX


# The wall lit from its foot with the claws across it: whole on a flash, or
# risen so far from the foot of the wall on the slow version.
func _draw_shadow() -> void:
	var rows: int = _shadow_rows()
	if rows <= 0:
		return
	var h: float = float(_shadow.get_height())
	var src := Rect2(0, h - float(rows), _shadow.get_width(), rows)
	draw_texture_rect_region(_shadow, Rect2(TitleUnderglowArt.SHADOW_AT + Vector2(0, src.position.y), src.size), src)


# Tendrils over the grass and the road, and the feeler out of the broken
# window: three px thick at the root, two along the neck, one at the tip.
# The edge that faces the cellar's light is Cellar Mould 5 (4 along the
# neck), the flesh under it Mould 3, the underside Ink, so the limb reads
# against the dark road; every [member edge_break_px] the edge drops a
# step where the limb twists.
func _draw_tendrils() -> void:
	var out: float = threat.tendril_reach()
	var feel: float = threat.feeler_reach()
	if out <= 0.0 and feel <= 0.0:
		return
	var pal: Dictionary[String, Color] = TitleUnderglowArt.PALETTE
	var t: PackedInt32Array = TitleUnderglowArt.TENDRILS
	for i: int in range(0, t.size(), 5):
		var which: int = t[i + 3]
		var feeler: bool = which == TitleUnderglowArt.FEELER
		# The feeler stays in while the big tendril uses the same window.
		var reach: float = (feel if out <= 0.0 else 0.0) if feeler else out
		if reach <= 0.0:
			continue
		var d: int = t[i + 2]
		var lit: int = int(reach * float(_tendril_len[which]))
		if d > lit:
			continue
		var behind: int = lit - d
		var thick: int = 1 if behind < tip_px else (2 if behind < neck_px or feeler else 3)
		var step := Vector2(0, 1) if t[i + 4] == 0 else Vector2(1, 0)
		var at := Vector2(t[i], t[i + 1])
		var twist: bool = d % edge_break_px == edge_break_px - 1
		if thick == 1:
			draw_rect(Rect2(at, Vector2.ONE), pal["M" if behind > 1 else "m"])
			continue
		draw_rect(Rect2(at, Vector2.ONE), pal["n" if twist or thick == 2 else "4"])
		if thick == 3:
			draw_rect(Rect2(at + step, Vector2.ONE), pal["M"])
		draw_rect(Rect2(at + step * float(thick - 1), Vector2.ONE), UiPalette.INK)


func _lift() -> int:
	return rain.lift_level() if rain != null else 0


# The inn sign swung sideways: the sky it leaves, then its rows in bands.
func _draw_sign() -> void:
	var dx: int = threat.sign_dx()
	# While lightning lifts the sky the sign hangs at rest for those few
	# frames: a flat patch of night sky behind it would show as a box.
	if dx == 0 or _art == null or _lift() > 0:
		return
	draw_rect(SIGN_SKY, UiPalette.DEEP)
	for b: int in SIGN_BANDS.size():
		var band: Vector2i = SIGN_BANDS[b]
		# Whole px, rounded away from rest so the middle band moves too.
		var shift: int = signi(dx) * ceili(absf(float(dx)) * float(b) / float(SIGN_BANDS.size() - 1))
		var src := Rect2(SIGN.position.x, band.x, SIGN.size.x, band.y)
		draw_texture_rect_region(_art, Rect2(src.position + Vector2(shift, 0), src.size), src)


static func _vec(v: Variant, fallback: Vector2) -> Vector2:
	if v is Array and (v as Array).size() >= 2:
		return Vector2(float(v[0]), float(v[1]))
	return fallback
