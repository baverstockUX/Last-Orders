class_name TitleUnderglowLayer
extends Node2D
## The cellar threat at the size of the whole title picture, drawn over the
## painting on its own 640 x 360 grid and under [TitleCellarLayer]'s close
## detail. Few elements, each with a real source:
## [br]- three low cellar windows, each its own shape, dark inside with the
##   light leaking up from below, and now and then a shape crossing behind
##   the bars and blocking it;
## [br]- a pool of light under each window and under the bulkhead, from
##   the sill down to the edge of the road: a run-time light (art bible 4.6
##   rule 4) in hard-edged rings, as the painting steps its own light, with
##   a few short runs of Cellar Mould pixels where it lands on stone and
##   moss;
## [br]- one streak in the wet road under each of those four sources, drawn
##   like the painting's own window reflections, and nothing else;
## [br]- the slow feeler out of the broken window in the calm, and tendrils
##   on a beat, none further than about thirty px from where it comes out
##   (two px thick, a pixel at the tip, the upper edge lit);
## [br]- puddles ringing on a thud, the downstairs windows burning green
##   for a moment, the inn sign swinging;
## [br]- for the length of a lightning flash, the ground-floor wall lit
##   from its foot in three stepped bands with the shadows of three hooked
##   fingers across it (a slow rise and fall under Reduce flashing).
## [br][TitleThreat] decides what and when; [TitleUnderglowArt] holds the
## pixels, read off the painting by its generator.
##
## Cost: about fifty small textures baked once at start (one per map and
## glow level, and one per pool); the node redraws only when the picture
## changes, and a redraw is about twenty small texture blits plus, while a
## tendril is out, up to a hundred small rects. No shader, no full-screen
## work.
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
## True on the "threat" painting, where the cellar is painted in and
## [TitleBreachLayer] animates it: set before [method configure]. Only the
## pieces that belong to the unchanged inn are then drawn (the downstairs
## windows burning green and the swinging sign); the cellar windows, pools,
## streaks, tendrils, wall shadow and puddle rings of the calm painting
## are left out.
var painted: bool = false
## The pool under a source, an ellipse from the sill down to the road:
## its half width (art px), how far past the road's edge it reaches, its
## alpha at underglow level 0 to 5, and its rings from the rim inwards as
## [share of the radius, share of the light]
## (balance.ui.title.threat.under.pool_*).
var pool_half_w: int = 21
var pool_reach_px: int = 3
var pool_alpha: PackedFloat32Array = [0.0, 0.7, 0.9, 1.0, 1.0, 1.0]
var pool_rings: Array[Vector2] = [Vector2(1.0, 0.2), Vector2(0.72, 0.42), Vector2(0.42, 0.7)]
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
# Per source: its pool of light.
var _lights: Array[Sprite2D] = []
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
	pool_half_w = clampi(int(under.get("pool_half_w_px", pool_half_w)), 4, 64)
	pool_reach_px = clampi(int(under.get("pool_reach_px", pool_reach_px)), 0, 12)
	var rings: Variant = under.get("pool_rings", [])
	if rings is Array and not (rings as Array).is_empty():
		pool_rings.clear()
		for r: Variant in (rings as Array):
			var ring: Vector2 = _vec(r, Vector2.ZERO)
			if ring.x > 0.0:
				pool_rings.append(Vector2(minf(ring.x, 1.0), clampf(ring.y, 0.0, 1.0)))
	tip_px = maxi(1, int(tendrils.get("tip_px", tip_px)))
	neck_px = maxi(tip_px + 1, int(tendrils.get("neck_px", neck_px)))
	edge_break_px = maxi(3, int(tendrils.get("edge_break_px", edge_break_px)))
	for s: Sprite2D in _lights:
		s.queue_free()
	_lights.clear()
	if not painted:
		_build_lights()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if threat != null and not painted:
		threat.ripple_rings = TitleUnderglowArt.RING_COUNT
		var spans: PackedInt32Array = []
		for r: Rect2 in TitleUnderglowArt.GRILLES_INNER:
			spans.append(int(r.size.x))
		threat.grille_span_px = spans
		threat.eye_source = TitleUnderglowArt.EYE_SOURCE
		var xs: PackedFloat32Array = []
		for src: Vector2 in TitleUnderglowArt.SOURCES:
			xs.append(src.x)
		threat.source_x = xs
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


# The pools: one additive light under each source, from its sill down to
# just past the edge of the road, in hard-edged rings on whole pixels (nothing soft,
# nothing scaled).
func _build_lights() -> void:
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_light_level.resize(TitleUnderglowArt.SOURCES.size())
	_light_level.fill(-1)
	for i: int in TitleUnderglowArt.SOURCES.size():
		var top: int = TitleUnderglowArt.SOURCE_SILL_Y[i]
		var foot: int = int(TitleUnderglowArt.STREAKS_AT[i].y) + pool_reach_px
		@warning_ignore("integer_division")
		var half_h: int = maxi((foot - top) / 2, 2)
		var s := Sprite2D.new()
		s.texture = ImageTexture.create_from_image(pool_image(pool_half_w, half_h, pool_rings))
		s.material = add
		s.centered = false
		s.position = Vector2(int(TitleUnderglowArt.SOURCES[i].x) - pool_half_w, top)
		s.modulate = Color(POOL_COLOUR, 0.0)
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.show_behind_parent = true
		add_child(s)
		_lights.append(s)


## A pool of light as an image [param half_w] * 2 by [param half_h] * 2 px:
## an ellipse in hard-edged rings, white with each ring's own alpha.
## [param rings]: from the rim inwards, x the ring's share of the radius
## and y its share of the light. Opaque steps only: no gradient.
static func pool_image(half_w: int, half_h: int, rings: Array[Vector2]) -> Image:
	var w: int = maxi(half_w, 1) * 2
	var h: int = maxi(half_h, 1) * 2
	var img: Image = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	for y: int in h:
		for x: int in w:
			var d: float = Vector2((float(x) + 0.5 - float(half_w)) / float(half_w), (float(y) + 0.5 - float(half_h)) / float(half_h)).length()
			var a: float = 0.0
			for ring: Vector2 in rings:
				if d <= ring.x:
					a = maxf(a, ring.y)
			if a > 0.0:
				img.set_pixel(x, y, Color(1, 1, 1, a))
	return img


func _process(_delta: float) -> void:
	if threat == null:
		return
	for i: int in _lights.size():
		var level: int = _source_level(i)
		if level == _light_level[i]:
			continue
		_light_level[i] = level
		_lights[i].modulate.a = pool_alpha[level]
	var sig: String = _state_signature()
	if sig != _signature:
		_signature = sig
		queue_redraw()


# The light of source [param i] now ([method TitleThreat.source_level]: a
# passing shape or the large thing under the building dims it, a glancing
# pair of eyes lifts it).
func _source_level(i: int) -> int:
	return clampi(threat.source_level(i), 0, TitleUnderglowArt.MAX_LEVEL)


# Everything the picture depends on, so a still picture is not redrawn.
func _state_signature() -> String:
	var dx: int = threat.sign_dx()
	var windows: String = ""
	for i: int in TitleUnderglowArt.SOURCES.size():
		windows += "%d,%d;" % [_source_level(i), threat.passer(i) if i < TitleUnderglowArt.GRILLES_AT.size() else 0]
	return "%d|%s|%d|%d|%d|%.2f|%.2f|%d|%d|%d" % [
		threat.under_level(), windows, threat.ripple_ring(), int(threat.tendril_reach() * 100.0),
		int(threat.feeler_reach() * 100.0), threat.window_green(0), threat.window_green(1),
		_shadow_rows(), dx, _lift() if dx != 0 else 0]


func _draw() -> void:
	if threat == null or not threat.enabled:
		return
	if painted:
		_draw_green()
		_draw_sign()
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
		# On the threat painting the cellar's own light lies where one of
		# the reflections was: a green window shows none there.
		if not (painted and TitleBreachArt.REPAINTED_REFLECTIONS.has(i)):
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


# The wall lit from its foot with the fingers' shadows across it: whole on
# a flash, or risen so far from the foot of the wall on the slow version.
func _draw_shadow() -> void:
	var rows: int = _shadow_rows()
	if rows <= 0:
		return
	var h: float = float(_shadow.get_height())
	var src := Rect2(0, h - float(rows), _shadow.get_width(), rows)
	draw_texture_rect_region(_shadow, Rect2(TitleUnderglowArt.SHADOW_AT + Vector2(0, src.position.y), src.size), src)


# Tendrils over the grass, and the feeler out of the broken window: a
# tapering body two px thick (three only beyond [member neck_px], which
# these short limbs do not reach) and one px at the tip. The edge that
# faces the cellar's light is Cellar Mould 5 near the tip and 4 along the
# body, the flesh under it Mould 3 (and Ink under that where it is three
# thick), so both px of the body read against the dark ground; every
# [member edge_break_px] the edge drops a step where the limb twists.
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
		draw_rect(Rect2(at, Vector2.ONE), pal["n" if twist or (thick == 2 and d > tip_px) else "4"])
		draw_rect(Rect2(at + step, Vector2.ONE), pal["M"])
		if thick == 3:
			draw_rect(Rect2(at + step * 2.0, Vector2.ONE), UiPalette.INK)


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
