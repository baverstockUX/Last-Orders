class_name TitleUnderglowLayer
extends Node2D
## The cellar threat at the size of the whole title picture, drawn over the
## painting on its own 640 x 360 grid and under [TitleCellarLayer]'s close
## detail: the sickly light leaking through the mortar of the whole footing,
## under the bench and the door step and through three low barred windows,
## lying green in the wet road beside the warm reflections; cracks of light
## in the ground that a pulse runs along on the big beat; puddles ringing
## on each thud; tendrils feeling their way out over the road; the
## downstairs windows burning green for a moment; the inn sign swinging;
## and, for the length of a lightning flash, the walls lit from below with
## long clawed fingers thrown up them (a slow rise and fall under Reduce
## flashing). [TitleThreat] decides what and when; [TitleUnderglowArt]
## holds the pixels, read off the painting by its generator.
##
## Cost: about twenty small textures baked once at start (one per map and
## glow level); the node redraws only when the picture changes, and a
## redraw is a handful of texture blits plus, during a beat, a few hundred
## one-pixel rects. No shader, no full-screen work.
## [codeblock]
## underglow.configure(cellar.threat, art_texture)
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
## Px of a crack behind the pulse's head that burn brighter.
const PULSE_TAIL_PX: int = 14
## Soft green light in the air over the leaks (runtime lights may be soft,
## art bible 4.6 rule 5): centre x, y and half width, half height (art px).
## The three cellar windows, the foot of the main wall and of the gable,
## the door step and the bulkhead.
const HALOS: Array[Vector4] = [
	Vector4(130, 274, 34, 24), Vector4(330, 279, 34, 24), Vector4(382, 279, 34, 24),
	Vector4(315, 294, 120, 22), Vector4(131, 286, 46, 16), Vector4(195, 294, 26, 10), Vector4(422, 298, 34, 18),
]
## The halos' colour (Lichen) and their alpha at each underglow level.
const HALO_COLOUR := Color("#94B04A")

## The beats (shared with [TitleCellarLayer]).
var threat: TitleThreat
## The rain, for the sky's colour behind the swinging sign during lightning.
var rain: RainLayer

var _art: Texture2D
var _found: Array[Texture2D] = []
var _road: Array[Texture2D] = []
var _window: Array[Texture2D] = []
var _shadow: Texture2D
var _panes: Array[Texture2D] = []
var _tendril_len: PackedInt32Array = []
var _halos: Array[Sprite2D] = []
var _halo_alpha: PackedFloat32Array = [0.0, 0.5, 0.65, 0.8, 0.9, 1.0]
var _halo_level: int = -1
var _signature: String = ""


## Draws from [param p_threat] (stepped by [TitleCellarLayer]) over the
## title art [param art] (for the sign), and bakes the textures.
## [param halo_alpha]: the soft halos' alpha at underglow level 0 to 5
## (balance.ui.title.threat.under.halo_alpha).
func configure(p_threat: TitleThreat, art: Texture2D, halo_alpha: Array = []) -> void:
	threat = p_threat
	_art = art
	for i: int in mini(halo_alpha.size(), _halo_alpha.size()):
		_halo_alpha[i] = clampf(float(halo_alpha[i]), 0.0, 1.0)
	if _halos.is_empty():
		_build_halos()
	_halo_level = -1
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if threat != null:
		threat.ripple_rings = TitleUnderglowArt.RING_COUNT
	if _found.is_empty():
		_bake()
	_signature = ""
	queue_redraw()


func _bake() -> void:
	for level: int in TitleUnderglowArt.MAX_LEVEL + 1:
		_found.append(TitleUnderglowArt.texture(TitleUnderglowArt.FOUND, level) if level > 0 else null)
		_road.append(TitleUnderglowArt.texture(TitleUnderglowArt.ROAD, level) if level > 0 else null)
		_window.append(TitleUnderglowArt.texture(TitleUnderglowArt.WINDOW, level))
	_shadow = TitleUnderglowArt.texture(TitleUnderglowArt.SHADOW)
	for map: PackedStringArray in [TitleUnderglowArt.PANE_MIDDLE, TitleUnderglowArt.PANE_RIGHT,
			TitleUnderglowArt.REFLECTION_MIDDLE, TitleUnderglowArt.REFLECTION_RIGHT]:
		_panes.append(TitleUnderglowArt.texture(map))
	# Each tendril's own length, so they all reach their ends together.
	var t: PackedInt32Array = TitleUnderglowArt.TENDRILS
	for i: int in range(0, t.size(), 4):
		var which: int = t[i + 3]
		if which >= _tendril_len.size():
			_tendril_len.resize(which + 1)
		_tendril_len[which] = maxi(_tendril_len[which], t[i + 2])


func _build_halos() -> void:
	var tex: GradientTexture2D = TitleLightsLayer.glow_texture(64)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	for h: Vector4 in HALOS:
		var s := Sprite2D.new()
		s.texture = tex
		s.material = add
		s.position = Vector2(h.x, h.y)
		s.scale = Vector2(h.z, h.w) * 2.0 / 64.0
		s.modulate = Color(HALO_COLOUR, 0.0)
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		s.show_behind_parent = true
		add_child(s)
		_halos.append(s)


func _process(_delta: float) -> void:
	if threat == null:
		return
	var level: int = clampi(threat.under_level(), 0, TitleUnderglowArt.MAX_LEVEL) if threat.enabled else 0
	if level != _halo_level:
		_halo_level = level
		for s: Sprite2D in _halos:
			s.modulate.a = _halo_alpha[level]
	var sig: String = _state_signature()
	if sig != _signature:
		_signature = sig
		queue_redraw()


# Everything the picture depends on, so a still picture is not redrawn.
func _state_signature() -> String:
	var dx: int = threat.sign_dx()
	return "%d|%d|%d|%d|%d|%.2f|%.2f|%d|%d|%d" % [
		threat.under_level(), _crack_px(), _head_px(), threat.ripple_ring(),
		int(threat.tendril_reach() * 100.0), threat.window_green(0), threat.window_green(1),
		_shadow_rows(), dx, _lift() if dx != 0 else 0]


func _draw() -> void:
	if threat == null or not threat.enabled:
		return
	var level: int = clampi(threat.under_level(), 0, TitleUnderglowArt.MAX_LEVEL)
	if level > 0:
		draw_texture(_road[level], TitleUnderglowArt.ROAD_AT)
		draw_texture(_found[level], TitleUnderglowArt.FOUND_AT)
	for at: Vector2 in TitleUnderglowArt.WINDOWS_AT:
		draw_texture(_window[level], at)
	_draw_green()
	_draw_cracks(level)
	_draw_ripples()
	_draw_shadow()
	_draw_tendrils()
	_draw_sign()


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


func _crack_px() -> int:
	return int(threat.crack_reach() * float(TitleUnderglowArt.CRACK_LEN))


func _head_px() -> int:
	var h: float = threat.crack_head()
	return int(h * float(TitleUnderglowArt.CRACK_LEN)) if h >= 0.0 else -1


# Cracks of light in the ground: lit from the root out to the reach, the
# tip dim, and brighter behind the head of a pulse.
func _draw_cracks(level: int) -> void:
	var reach: int = _crack_px()
	if reach <= 0:
		return
	var head: int = _head_px()
	var base: Color = UiPalette.MOSS if level <= 2 else UiPalette.LICHEN
	var c: PackedInt32Array = TitleUnderglowArt.CRACKS
	for i: int in range(0, c.size(), 3):
		var d: int = c[i + 2]
		if d > reach:
			continue
		var col: Color = base
		if head >= 0 and d <= head and head - d <= 3:
			col = TitleUnderglowArt.PALETTE["5"]
		elif head >= 0 and d <= head and head - d <= PULSE_TAIL_PX:
			col = TitleUnderglowArt.PALETTE["4"]
		elif d > reach - 3:
			col = UiPalette.MOSS_DARK
		elif d < 5 and level >= 2:
			col = UiPalette.LICHEN
		draw_rect(Rect2(c[i], c[i + 1], 1, 1), col)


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


# The walls lit from below with the fingers' shadow across them: whole on
# a flash, or risen so far from the foot of the wall on the slow version.
func _draw_shadow() -> void:
	var rows: int = _shadow_rows()
	if rows <= 0:
		return
	var h: float = float(_shadow.get_height())
	var src := Rect2(0, h - float(rows), _shadow.get_width(), rows)
	draw_texture_rect_region(_shadow, Rect2(TitleUnderglowArt.SHADOW_AT + Vector2(0, src.position.y), src.size), src)


# Roots out over the grass and the road: Ink, two px thick, thinning to a
# pale tip, with a damp highlight here and there.
func _draw_tendrils() -> void:
	var reach: float = threat.tendril_reach()
	if reach <= 0.0:
		return
	var t: PackedInt32Array = TitleUnderglowArt.TENDRILS
	for i: int in range(0, t.size(), 4):
		var d: int = t[i + 2]
		var lit: int = int(reach * float(_tendril_len[t[i + 3]]))
		if d > lit:
			continue
		var at := Vector2(t[i], t[i + 1])
		if d > lit - 2:
			draw_rect(Rect2(at, Vector2.ONE), TitleUnderglowArt.PALETTE["M"])
		elif d > lit - 8:
			draw_rect(Rect2(at, Vector2.ONE), UiPalette.INK)
		else:
			draw_rect(Rect2(at, Vector2(2, 2)), UiPalette.INK)
			if d % 6 == 0:
				draw_rect(Rect2(at, Vector2.ONE), TitleUnderglowArt.PALETTE["m"])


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
