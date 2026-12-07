class_name TitleBreachLayer
extends TitleCellarLayer
## The animated part of the title's "threat" painting
## (assets/art/title/threat.png), where the cellar's burst arch and the
## thing in it are painted in. It takes [TitleCellarLayer]'s place on that
## painting: the same [TitleThreat] rhythm, events and debug arguments, but
## nothing is laid over the picture that the picture does not already
## hold. Every piece is the painting's own pixels or a patch cut from its
## second, lightning frame by the same generator:
## [br]- the light out of the arch breathes: the lightning frame's lit
##   wall, arch, doors, mud and puddles shown at an alpha stepped by
##   [method TitleThreat.under_level] (it swells before a beat and surges
##   on a thud);
## [br]- eyes in the dark (two great ones and pinpricks round them): the painted five stay open, blink and now and then glance
##   aside together; the others open, glance and shut with the threat's
##   eye spots; on the eyes hint every eye goes out for a moment and they
##   come back more than before; all of them move with the thing when it
##   lunges ([method TitleThreat.leaf_offsets]: a pixel now and then in the
##   calm, the frames of a jolt on the big beat), and its right hand
##   shifts a pixel with it;
## [br]- the roots along the verge lift (their second frame) with the
##   threat's feeler and tendrils, and the left hand flexes a pixel on the
##   tendrils hint;
## [br]- the threat's rats flee the arch over the lit mud and along the
##   verge into the shadow under the bench (a pair on the hint, more on
##   the big beat);
## [br]- on a thud dust falls from the arch's crown into its dark and the
##   wall lantern swings;
## [br]- on the big beat's lightning the whole lightning frame shows for
##   the flash: the thing risen in the arch, rim-lit, mouth open
##   ([method TitleThreat.peek_alpha]; a stepped slow fade under Reduce
##   flashing, which always sinks back).
## [br]Reduced motion: the light breathes and the eyes blink; no lunge,
## hands, rats, dust, swing or lifting roots.
## [br]- a soft halo in the rain in front of the arch follows the light
##   (nothing in the calm; a run-time light, art bible 4.6 rule 5).
## [br]Cost: three small textures, one halo sprite and a handful of eye
## blits, redrawn only when the picture changes. No shader, no full-screen
## work.
## [codeblock]
## breach.set_patches(light_tex, creature_tex, roots_tex)
## breach.configure(cfg.get("threat", {}), reduced_motion, flashes_allowed, rng, art_texture)
## breach.beat_event.connect(_on_threat_event)
## [/codeblock]

## The light patch's alpha at underglow level 0 to 5
## (balance.ui.title.threat.painted.light_alpha).
var light_alphas: PackedFloat32Array = [0.0, 0.0, 0.22, 0.42, 0.62, 0.82]
## The awake eyes blink for blink_s every blink_every_s, each one
## blink_stagger_s after the one before (painted.eyes.*).
var blink_every_s: float = 4.2
var blink_s: float = 0.12
var blink_stagger_s: float = 0.9
## The awake eyes glance aside together every glance_every_s, and every
## eye goes out for dark_s when the eyes hint begins (painted.eyes.*).
var glance_every_s: float = 9.0
var eyes_dark_s: float = 0.45
## The roots show lifted from this much reach of the threat's tendrils or
## feeler (painted.roots_lift_at).
var roots_lift_at: float = 0.25
## The halo's alpha when the lightning frame's light is whole
## (painted.halo_alpha); it follows [method light_now].
var halo_alpha: float = 0.06

var _light: Texture2D
var _creature: Texture2D
var _roots: Texture2D
var _eye_tex: Dictionary[int, Texture2D] = {}
var _clock: float = 0.0
var _halo: Sprite2D
var _dark_t: float = 0.0
var _last_beat: TitleThreat.Beat = TitleThreat.Beat.CALM


## The patches cut from the lightning frame: the light, the thing itself
## and the lifted roots (null leaves that piece out).
func set_patches(light: Texture2D, creature: Texture2D, roots: Texture2D) -> void:
	_light = light
	_creature = creature
	_roots = roots
	_signature = ""
	queue_redraw()


## Sets up the threat from balance.ui.title.threat [param cfg] (its
## "painted" block holds this layer's values) with reduced motion
## [param reduced], whether lightning may flash [param flashes], a
## cosmetic [param rng] and the title art [param art] (for the lantern).
func configure(cfg: Dictionary, reduced: bool, flashes: bool, rng: RandomNumberGenerator, art: Texture2D) -> void:
	_art = art
	if threat == null:
		threat = TitleThreat.new(rng)
	threat.eye_spots = TitleBreachArt.spot_count()
	var sources := PackedInt32Array()
	sources.resize(TitleBreachArt.spot_count())
	threat.eye_source = sources
	threat.configure(cfg, reduced, flashes)
	var p: Variant = cfg.get("painted", {})
	var painted: Dictionary = p if p is Dictionary else {}
	var alphas: Variant = painted.get("light_alpha", [])
	if alphas is Array and not (alphas as Array).is_empty():
		light_alphas = PackedFloat32Array()
		for v: Variant in (alphas as Array):
			light_alphas.append(clampf(float(v), 0.0, 1.0))
	var e: Variant = painted.get("eyes", {})
	var eyes: Dictionary = e if e is Dictionary else {}
	blink_every_s = maxf(0.0, float(eyes.get("blink_every_s", blink_every_s)))
	blink_s = maxf(0.0, float(eyes.get("blink_s", blink_s)))
	blink_stagger_s = maxf(0.0, float(eyes.get("blink_stagger_s", blink_stagger_s)))
	glance_every_s = maxf(0.0, float(eyes.get("glance_every_s", glance_every_s)))
	eyes_dark_s = maxf(0.0, float(eyes.get("dark_s", eyes_dark_s)))
	roots_lift_at = clampf(float(painted.get("roots_lift_at", roots_lift_at)), 0.0, 1.0)
	halo_alpha = clampf(float(painted.get("halo_alpha", halo_alpha)), 0.0, 1.0)
	# The cellar's light is seen where it falls, round the arch: the
	# tavern's windows keep their fire through the big beat unless asked.
	threat.big_green_windows = bool(painted.get("big_beat_green_windows", false))
	if _halo == null:
		_build_halo()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_signature = ""
	queue_redraw()


func _process(delta: float) -> void:
	# A held evidence pose keeps its eyes open.
	if not _debug_hold or _debug_wait >= 0.0:
		_clock += delta
	_dark_t = maxf(0.0, _dark_t - delta)
	super._process(delta)
	if threat != null:
		note_beat(threat.beat())
	if _halo != null:
		_halo.modulate.a = light_now() * halo_alpha


func _build_halo() -> void:
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var h: Vector3 = TitleBreachArt.HALO
	_halo = Sprite2D.new()
	_halo.texture = TitleLightsLayer.glow_texture(64)
	_halo.material = add
	_halo.position = Vector2(h.x, h.y)
	_halo.scale = Vector2.ONE * (h.z * 2.0 / 64.0)
	_halo.modulate = Color(TitleBreachArt.HALO_COLOUR, 0.0)
	# Soft light, not pixel art (as the windows' halos).
	_halo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(_halo)


## How much of the lightning frame's light shows now (0 to 1): stepped by
## the threat's underglow level, whole on the flash. Under Reduce flashing
## it never leaps.
func light_now() -> float:
	if threat == null or not threat.enabled:
		return 0.0
	var level: int = threat.under_level()
	if not threat.flashes:
		# Reduce flashing: a thud's surge stops at the hint's swell, so the
		# light never leaps; the lit frame itself comes and goes in steps.
		level = mini(level, threat.under_build_hint)
	return TitleBreachArt.light_alpha(level, light_alphas, maxf(threat.peek_alpha(), _stepped(threat.shadow_amount())))


## Tells the layer the threat's beat now: when the eyes hint begins every
## eye goes out for [member eyes_dark_s] before they return (not in a held
## evidence pose, which shows them open).
func note_beat(beat: TitleThreat.Beat) -> void:
	if beat == TitleThreat.Beat.EYES and _last_beat != beat and not _debug_hold:
		_dark_t = eyes_dark_s
		_signature = ""
	_last_beat = beat


## True while every eye is out (the start of the eyes hint).
func eyes_dark() -> bool:
	return _dark_t > 0.0


## True while the roots show their lifted frame: with the feeler and the
## tendrils, and in the lightning frame. Never under reduced motion.
func roots_lifted() -> bool:
	if threat == null or not threat.enabled or threat.reduced:
		return false
	return threat.peek_alpha() > 0.0 or maxf(threat.tendril_reach(), threat.feeler_reach()) >= roots_lift_at


## How far hand [param i] of [constant TitleBreachArt.HANDS] is shifted now
## (px, up is negative): the right hand with the thing's lunge, the left
## while the tendrils are out. Zero under reduced motion and while the
## lightning frame shows (its hands are its own).
func hand_lift(i: int) -> int:
	if threat == null or not threat.enabled or threat.reduced or threat.peek_alpha() > 0.0:
		return 0
	if i == TitleBreachArt.HAND_RIGHT:
		return -1 if threat.leaf_offsets() != Vector2i.ZERO else 0
	return -1 if threat.tendril_reach() >= roots_lift_at else 0


## The fleeing rats in sight: x, y of each sprite's left top (art px) and z
## its run frame, from the threat's rats moved on to the painting's path.
func rats_now() -> Array[Vector3i]:
	var out: Array[Vector3i] = []
	if threat == null or not threat.enabled:
		return out
	var span: float = TitleThreat.RAT_FROM_X - TitleThreat.RAT_TO_X
	for r: Vector3i in threat.rats():
		var at: Vector2 = TitleBreachArt.rat_at((TitleThreat.RAT_FROM_X - float(r.x)) / span, r.y - TitleThreat.RAT_Y)
		out.append(Vector3i(int(at.x), int(at.y), r.z))
	return out


## The state of eye [param i] of [constant TitleBreachArt.EYES] now.
func eye_state_of(i: int) -> TitleThreat.Eye:
	if eyes_dark():
		return TitleThreat.Eye.SHUT
	if i < TitleBreachArt.EYES_AWAKE:
		var shut: bool = TitleBreachArt.blinking(i, _clock, blink_every_s, blink_s, blink_stagger_s)
		return TitleThreat.Eye.SHUT if shut else TitleThreat.Eye.OPEN
	return threat.eye_state(i - TitleBreachArt.EYES_AWAKE)


# The slow rise in the same steps as the slow glimpse.
func _stepped(a: float) -> float:
	var n: float = float(maxi(threat.peek_fade_steps, 1))
	return clampf(ceilf(a * n) / n, 0.0, 1.0)


# Everything the picture depends on, so a still picture is not redrawn.
func _state_signature() -> String:
	var eyes: String = ""
	for i: int in TitleBreachArt.EYES.size():
		var spot: int = i - TitleBreachArt.EYES_AWAKE
		eyes += "%d%d" % [int(eye_state_of(i)), _look_of(i) + 1]
	var dust: int = int(threat.dust_age() / 0.05) if threat.dust_age() >= 0.0 else -1
	return "%.2f|%.2f|%s|%s|%d|%d|%d|%s|%d%d" % [
		light_now(), threat.peek_alpha(), threat.leaf_offsets(), eyes, int(roots_lifted()), threat.lantern_dx(), dust,
		rats_now(), hand_lift(TitleBreachArt.HAND_LEFT), hand_lift(TitleBreachArt.HAND_RIGHT)]


# Where eye [param i] looks now: the awake eyes glance together now and
# then, the others as the threat's eye spots do.
func _look_of(i: int) -> int:
	var spot: int = i - TitleBreachArt.EYES_AWAKE
	if spot >= 0:
		return threat.eye_look(spot)
	return TitleBreachArt.glance(_clock, glance_every_s, threat.eyes_look_s)


func _draw() -> void:
	if threat == null or not threat.enabled:
		return
	var light: float = light_now()
	if _light != null and light > 0.0:
		draw_texture(_light, TitleBreachArt.LIGHT_AT, Color(1, 1, 1, light))
	if _roots != null and roots_lifted():
		draw_texture(_roots, TitleBreachArt.ROOTS_AT)
	_draw_rats()
	for i: int in TitleBreachArt.HANDS.size():
		var up: int = hand_lift(i)
		if up != 0:
			_draw_shifted(TitleBreachArt.HANDS[i], Vector2(0, up), light)
	_draw_eyes()
	_draw_dust()
	var peek: float = threat.peek_alpha()
	if _creature != null and peek > 0.0:
		draw_texture(_creature, TitleBreachArt.CREATURE_AT, Color(1, 1, 1, peek))
	var dx: int = threat.lantern_dx()
	if dx != 0:
		_draw_shifted(TitleBreachArt.LANTERN, Vector2(dx, 0), light)


# Rect [param r] of the picture as it shows now (the painting with
# [param light] of the lit frame over it) drawn [param by] px aside, so a
# moved piece carries the light that is on it and leaves no unlit box.
func _draw_shifted(r: Rect2, by: Vector2, light: float) -> void:
	if _art == null:
		return
	draw_texture_rect_region(_art, Rect2(r.position + by, r.size), r)
	if _light != null and light > 0.0:
		var lit: Rect2 = r.intersection(Rect2(TitleBreachArt.LIGHT_AT, TitleBreachArt.LIGHT_SIZE))
		if lit.has_area():
			draw_texture_rect_region(_light, Rect2(lit.position + by, lit.size),
				Rect2(lit.position - TitleBreachArt.LIGHT_AT, lit.size), Color(1, 1, 1, light))


# The fleeing rats: the cellar layer's two run frames on this painting's
# path, cut off where they run in under the bench.
func _draw_rats() -> void:
	for r: Vector3i in rats_now():
		var tex: Texture2D = _texture(TitleCellarArt.RAT_A if r.z == 0 else TitleCellarArt.RAT_B, 0)
		var cut: float = clampf(TitleBreachArt.RAT_HIDE_X - float(r.x), 0.0, float(tex.get_width()))
		if cut >= float(tex.get_width()):
			continue
		var src := Rect2(cut, 0, float(tex.get_width()) - cut, tex.get_height())
		draw_texture_rect_region(tex, Rect2(Vector2(r.x + cut, r.y), src.size), src)


# The eyes: the painting's own are covered with the dark they sit in, then
# every open one is drawn where the thing is now (it lunges a pixel or two
# up and to the fore on a strain or a jolt).
func _draw_eyes() -> void:
	for i: int in TitleBreachArt.EYES_PAINTED:
		draw_rect(Rect2(TitleBreachArt.EYES[i], TitleBreachArt.EYE_SIZE), UiPalette.INK)
	var lift: Vector2i = threat.leaf_offsets()
	var lunge := Vector2i(0, maxi(mini(lift.x, lift.y), -TitleBreachArt.LUNGE_MAX))
	for i: int in TitleBreachArt.EYES.size():
		var map: PackedStringArray = TitleBreachArt.eye_map(eye_state_of(i), _look_of(i), i)
		if map.is_empty():
			continue
		var id: int = hash(map)
		if not _eye_tex.has(id):
			_eye_tex[id] = TitleBreachArt.texture(map)
		draw_texture(_eye_tex[id], TitleBreachArt.eye_at(i, lunge))


func _draw_dust() -> void:
	var age: float = threat.dust_age()
	if age < 0.0:
		return
	# Stepped: the motes move every 50 ms and thin out as they fall.
	var t: float = floorf(age / 0.05) * 0.05
	var left: float = 1.0 - age / threat.dust_life()
	for i: int in TitleBreachArt.DUST.size():
		if float(i) / float(TitleBreachArt.DUST.size()) > left + 0.2:
			continue
		var d: Vector4 = TitleBreachArt.DUST[i]
		var p := Vector2(floorf(d.x + d.z * t), floorf(d.y + d.w * t + 14.0 * t * t))
		draw_rect(Rect2(p, Vector2.ONE), TitleBreachArt.DUST_COLOURS[0 if left > 0.5 else 1])
