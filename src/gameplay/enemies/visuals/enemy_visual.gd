class_name EnemyVisual
extends Node2D
## The look of one enemy: the sprite from [SpriteLibrary] when art exists,
## otherwise [ProceduralEnemyArt]; both share one [code]enemy_fx[/code]
## ShaderMaterial for the hit flash (Candle, 0.12 s), the tell flash (Candle
## for 2 frames, art bible 4.3), the elite Gold rim pulse (1 Hz), status tints
## and the death dissolve. Veteran champions pulse a rim in their affix
## colour; boss forms tint the boss. Flip with [method set_facing].
##
## Squash and stretch ([method kick_squash]) scales the sprite or the
## procedural art about the feet on whole pixels: a brief squash when hit, a
## stretch on a lunge or a leap. Visual only; the body's shapes never change.

const FX_SHADER: Shader = preload("res://src/gameplay/enemies/visuals/enemy_fx.gdshader")
const P = preload("res://src/gameplay/enemies/visuals/enemy_palette.gd")

## The sprite when art exists, else null.
var sprite: AnimatedSprite2D = null
## The procedural fallback when there is no art, else null.
var art: ProceduralEnemyArt = null
## State-named strips and state props for the bosses in [constant BossSheetView.IDS], else null.
var boss_sheet: BossSheetView = null
var material_fx: ShaderMaterial = null
var elite_rim: bool = false
var _flash_left: float = 0.0
var _flash_frames: int = 0
var _flash_color: Color = P.CANDLE
var _anim: StringName = &""
## The strip actually playing: [member _anim] or its state-named variant.
var _played: StringName = &""
var _t: float = 0.0
var _base_tint: Color = Color.WHITE
var _base_tint_amount: float = 0.0
var _status_tint: Color = Color.WHITE
var _status_tint_amount: float = 0.0
## Squash and stretch of the look node (world time: holds in a hit-stop).
var squash: SquashStretch = SquashStretch.new()
var _look_scale: float = 1.0
var _body_size: Vector2 = Vector2(24, 32)


## How far the act rim colour replaces the top inner edge (art round 2).
const RIM_AMOUNT: float = 0.85
## The low beat of the elite rim's 1 Hz pulse (art round 3).
const ELITE_RIM_LOW: float = 0.55
var _gold_rim: bool = false
## Art round 5: true while a tell rim shows (the act rim is then off), and
## the rim strength to restore after it.
var _tell_on: bool = false
var _rim_base: float = RIM_AMOUNT


## The act rim light of art bible 4.6.3 for an enemy of [param act]: Bone N7
## in Act 1, T6 in Act 2, V6 in Act 3. ([lane:combat])
static func act_rim(act: int) -> Color:
	match act:
		2:
			return P.TEAL[5]
		3:
			return P.VELVET[5]
	return P.BONE


## The rim colour of an enemy of [param act]: Gold F5 for an
## [param elite], else [method act_rim] (art bible 4.6.3, art round 3).
static func rim_colour_for(act: int, elite: bool) -> Color:
	return P.GOLD if elite else act_rim(act)


## Art round 4: a boss's rim (art bible 4.6.3, "the act colour 2px thick on
## the head and shoulders"). Art round 8: the act rim itself, Bone N7 in
## Act 1, T6 in Act 2, V6 in Act 3 (M6 read as a pale Spark yellow on the
## Cellar Warden). The boss light cap holds the body under this colour's
## luma, so the rim stays the brightest line on the figure.
static func boss_rim_for(act: int) -> Color:
	return act_rim(act)


## Art round 8: the luma a lit pixel of a foe of [param act] may not pass
## (the light cap's ceiling): its rim colour's luma, the act rim for a boss
## and for an ordinary foe alike (Bone N7 in Act 1, V6 in Act 3).
static func lit_luma_cap_for(act: int, boss: bool) -> float:
	return luma(boss_rim_for(act) if boss else rim_colour_for(act, false))


## Art round 4: how far down the figure (share of its opaque height) the
## side rim runs: the upper figure for most, head and shoulders on a boss.
const SIDE_SHARE: float = 0.6
const BOSS_SIDE_SHARE: float = 0.4


## Art round 4: the local y (sprite px) above which [param spr]'s side rim
## is drawn: [param share] of the way down the opaque part of its first
## frame. A huge value (no limit) when the frame cannot be read.
static func side_rim_limit(spr: AnimatedSprite2D, share: float) -> float:
	if spr == null or spr.sprite_frames == null:
		return 100000.0
	var anims: PackedStringArray = spr.sprite_frames.get_animation_names()
	if anims.is_empty():
		return 100000.0
	var anim: StringName = &"idle" if spr.sprite_frames.has_animation(&"idle") else StringName(anims[0])
	var tex: Texture2D = spr.sprite_frames.get_frame_texture(anim, 0)
	var img: Image = tex.get_image() if tex != null else null
	if img == null or img.is_empty():
		return 100000.0
	var used: Rect2i = img.get_used_rect()
	var top: float = float(used.position.y) - (float(img.get_height()) * 0.5 if spr.centered else 0.0) + spr.offset.y
	return top + float(used.size.y) * clampf(share, 0.0, 1.0)


## Rim thickness in art px: 2 on a boss's head and shoulders, else 1.
static func rim_px_for(boss: bool) -> int:
	return 2 if boss else 1


## The elite rim's strength at [param t] seconds: a 1 Hz pulse between
## [constant ELITE_RIM_LOW] and 1 that never drops to the body colour.
static func elite_pulse(t: float) -> float:
	return ELITE_RIM_LOW + (1.0 - ELITE_RIM_LOW) * (0.5 + 0.5 * sin(t * TAU))


## Art round 5: the ramps a palette shift may name (art bible 4.2).
static func ramp_named(id: String) -> Array[Color]:
	match id:
		"M":
			return P.MOULD
		"T":
			return P.TEAL
		"V":
			return P.VELVET
		"H":
			return P.HEARTH
	return [] as Array[Color]


## Art round 5: the colour pairs [from, to] of a palette shift
## [code]{"ramp": "M", "steps": -1, "from_step": 3}[/code]: every step of
## the ramp from [code]from_step[/code] (1 based, default 1) up moves
## [code]steps[/code] along it, clamped to the ramp's ends. The shifted
## colours stay in the same ramp, so the art stays on palette (4.1).
## Anything malformed gives no pairs.
static func remap_pairs(shift: Variant) -> Array:
	var out: Array = []
	if not (shift is Dictionary):
		return out
	var d: Dictionary = shift
	var ramp: Array[Color] = ramp_named(str(d.get("ramp", "")))
	var steps: int = int(d.get("steps", 0)) if (d.get("steps", 0) is int or d.get("steps", 0) is float) else 0
	if ramp.is_empty() or steps == 0:
		return out
	var first: int = clampi(int(d.get("from_step", 1)) - 1, 0, ramp.size() - 1)
	for i: int in range(first, ramp.size()):
		var j: int = clampi(i + steps, 0, ramp.size() - 1)
		if j != i:
			out.append([ramp[i], ramp[j]])
	return out


## Art round 5: hands [param pairs] ([from, to] colours, at most 6) to the
## shader's palette remap.
func apply_remap(pairs: Array) -> void:
	if material_fx == null:
		return
	var from := PackedVector3Array()
	var to := PackedVector3Array()
	for p: Array in pairs.slice(0, 6):
		var a: Color = p[0]
		var b: Color = p[1]
		from.append(Vector3(a.r, a.g, a.b))
		to.append(Vector3(b.r, b.g, b.b))
	while from.size() < 6:
		from.append(Vector3(-1, -1, -1))
		to.append(Vector3.ZERO)
	material_fx.set_shader_parameter(&"remap_from", from)
	material_fx.set_shader_parameter(&"remap_to", to)
	material_fx.set_shader_parameter(&"remap_n", mini(pairs.size(), 6))


## Art round 5: the local y (px above the feet are negative) of the top of
## the art's opaque pixels in its idle frame, art scale included; the
## procedural fallback's body top when there is no sprite.
func art_top_y() -> float:
	if sprite == null:
		return -_body_size.y
	var top: float = side_rim_limit(sprite, 0.0)
	if top > 10000.0:
		return -_body_size.y
	return minf(top * sprite.scale.y + sprite.position.y, -_body_size.y)


var _half_w: float = -1.0


## Art round 5: half the width, px from the feet, of the widest side of the
## art's opaque pixels over every frame of every strip (art scale included;
## measured once and cached), or half the body width with no sprite. For
## framing a boss whose art is far wider than its body box.
func art_half_width() -> float:
	if _half_w >= 0.0:
		return _half_w
	_half_w = _body_size.x * 0.5
	if sprite == null or sprite.sprite_frames == null:
		return _half_w
	var sf: SpriteFrames = sprite.sprite_frames
	var widest: float = 0.0
	for anim: StringName in sf.get_animation_names():
		for i: int in sf.get_frame_count(anim):
			var tex: Texture2D = sf.get_frame_texture(anim, i)
			var img: Image = tex.get_image() if tex != null else null
			if img == null or img.is_empty():
				continue
			var used: Rect2i = img.get_used_rect()
			if used.size.x <= 0:
				continue
			var left: float = float(used.position.x) - (float(img.get_width()) * 0.5 if sprite.centered else 0.0) + sprite.offset.x
			widest = maxf(widest, maxf(absf(left), absf(left + float(used.size.x))))
	_half_w = maxf(widest * absf(sprite.scale.x), _half_w)
	return _half_w


func _ready() -> void:
	match_room_tint(room_tint(self))


## Art round 6: sets the swing smear's gain from the room tint [param tint]
## (the Gloom CanvasModulate), so the smear samples Ember red and Straw.
func match_room_tint(tint: Color) -> void:
	if material_fx != null:
		material_fx.set_shader_parameter(&"smear_gain", smear_gain_for(tint))
		material_fx.set_shader_parameter(&"room_tint", Vector3(tint.r, tint.g, tint.b))  # [lane:combat] art round 7


var _light_cap: bool = false


## Art round 7 ([lane:combat]): true when balance rooms.lighting.characters
## enemy_light_cap is on (and the debug --legacy look is not).
static func light_cap_enabled() -> bool:
	if OS.get_cmdline_user_args().has("--readability-legacy"):
		return false
	var db: GameDb = GameData.db if GameData != null else null
	return db != null and bool(db.balance_value("rooms", "lighting.characters.enemy_light_cap", false))


## Art round 7 ([lane:combat]): how far over its own art colour a lit foe
## pixel may go (balance enemy_light_cap_gain, 1 to 1.5).
static func light_cap_gain() -> float:
	var db: GameDb = GameData.db if GameData != null else null
	return clampf(float(db.balance_value("rooms", "lighting.characters.enemy_light_cap_gain", 1.0)) if db != null else 1.0, 1.0, 1.5)


## Art round 7: the Rec. 601 luma of [param c], as the shaders measure it.
static func luma(c: Color) -> float:
	return c.r * 0.299 + c.g * 0.587 + c.b * 0.114


## Art round 7: the colour a lit enemy pixel of art colour [param art]
## shows on screen, under room tint [param tint] and light [param light]
## (colour times energy), with the cap on: never brighter than the art
## times [param art_gain] in any channel and never over luma
## [param luma_cap]. Mirrors the light()
## function of enemy_fx.gdshader, for tests.
static func capped_lit(art: Color, tint: Color, light: Color, luma_cap: float, art_gain: float = 1.0) -> Color:
	var base := Color(art.r * tint.r, art.g * tint.g, art.b * tint.b)
	var want := Color(minf(base.r + art.r * light.r, art.r * art_gain), minf(base.g + art.g * light.g, art.g * art_gain), minf(base.b + art.b * light.b, art.b * art_gain))
	var l: float = luma(want)
	if l > luma_cap and l > 0.0:
		want = Color(want.r * luma_cap / l, want.g * luma_cap / l, want.b * luma_cap / l)
	return Color(maxf(want.r, base.r), maxf(want.g, base.g), maxf(want.b, base.b))


## Art round 6: the per-channel inverse of [param tint], floored so a black
## tint cannot blow up.
static func smear_gain_for(tint: Color) -> Vector3:
	return Vector3(1.0 / maxf(tint.r, 0.05), 1.0 / maxf(tint.g, 0.05), 1.0 / maxf(tint.b, 0.05))


## Art round 6: the tint of the room [param n] is in (its Gloom
## CanvasModulate), white when there is none.
static func room_tint(n: Node) -> Color:
	if n == null or not n.is_inside_tree():
		return Color.WHITE
	for g: Node in n.get_tree().root.find_children("Gloom", "CanvasModulate", true, false):
		return (g as CanvasModulate).color
	return Color.WHITE


## Builds the look for [param def]; [param use_art] false forces the fallback.
func build(def: EnemyDef, use_art: bool = true) -> void:
	material_fx = ShaderMaterial.new()
	material_fx.shader = FX_SHADER
	material_fx.set_shader_parameter(&"flash_color", P.CANDLE)
	material_fx.set_shader_parameter(&"outline_color", P.GOLD)
	material_fx.set_shader_parameter(&"dissolve_edge", P.FLAME)
	# Debug builds: --fx-enemy-procedural draws every enemy with the fallback
	# art (QA captures of the procedural path).
	if use_art and not (OS.is_debug_build() and OS.get_cmdline_user_args().has("--fx-enemy-procedural")):
		sprite = SpriteLibrary.make_sprite(def.art_id)
	if sprite != null:
		# Art round 6 ([lane:combat]): a non-boss swing smear in the hostile look.
		if not def.is_boss():
			sprite.sprite_frames = EnemySmear.frames_for(def.art_id, sprite.sprite_frames)
		sprite.material = material_fx
		sprite.centered = true
		add_child(sprite)
		# Art rounds 2 and 3 ([lane:combat]): the rim light inside the outline
		# (art bible 4.6.3): the act colour, Gold for an elite, and 2 px on a
		# boss's head and shoulders.
		material_fx.set_shader_parameter(&"rim_color", boss_rim_for(def.home_act) if def.is_boss() else rim_colour_for(def.home_act, def.is_elite() and not def.is_champion()))
		_rim_base = 1.0 if def.is_boss() else RIM_AMOUNT  # [lane:combat] art round 5
		material_fx.set_shader_parameter(&"rim_amount", _rim_base)
		material_fx.set_shader_parameter(&"rim_px", rim_px_for(def.is_boss()))
		# Art round 7 ([lane:combat]): a lit foe never shows brighter than
		# its own art nor than the act rim's luma; its Ember, Flame, Gold and
		# Spark pixels, its tell rim and its Candle flash show exactly.
		# Art round 8: bosses take the cap too (the Cellar Warden clipped to
		# #FFFAFB), and their 2 px rim shows exactly the act rim colour.
		_light_cap = light_cap_enabled()
		material_fx.set_shader_parameter(&"lit_cap_on", _light_cap)
		material_fx.set_shader_parameter(&"lit_luma_cap", lit_luma_cap_for(def.home_act, def.is_boss()))
		material_fx.set_shader_parameter(&"rim_exact", _light_cap and def.is_boss())
		material_fx.set_shader_parameter(&"lit_art_gain", light_cap_gain())
		material_fx.set_shader_parameter(&"rim_side_y", side_rim_limit(sprite, BOSS_SIDE_SHARE if def.is_boss() else SIDE_SHARE))
		if def.is_boss():
			material_fx.set_shader_parameter(&"rim_top_y", side_rim_limit(sprite, BOSS_SIDE_SHARE))
		# Art round 4: a boss whose art has no Ink outline gets one (art
		# bible 4.5, the outline is always Ink), outside the silhouette.
		if def.is_boss() and not def.is_champion():
			material_fx.set_shader_parameter(&"outline_color", P.INK)
			material_fx.set_shader_parameter(&"outline_amount", 1.0)
	else:
		art = ProceduralEnemyArt.new()
		art.archetype = def.id
		art.act = def.home_act
		art.elite = def.is_elite()
		art.body_size = def.body_size
		art.material = material_fx
		add_child(art)
	elite_rim = def.is_elite() or def.is_champion()
	# An elite's Gold rim is the inner rim light, pulsing (below); only a
	# veteran champion keeps the outer affix outline. ([lane:combat])
	_gold_rim = sprite != null and def.is_elite() and not def.is_champion()
	# Veteran champions wear their affix colour as the rim (veterans-and-classes.md rule 3).
	if def.is_champion() and def.champion_rim.a > 0.0:
		material_fx.set_shader_parameter(&"outline_color", def.champion_rim)
	_look_scale = def.art_scale
	_body_size = def.body_size
	# Art round 5 ([lane:combat]): a data palette shift (params.palette_shift).
	if sprite != null:
		apply_remap(remap_pairs(def.param("palette_shift", {})))
	if not is_equal_approx(def.art_scale, 1.0):
		var look: Node2D = sprite if sprite != null else art
		look.scale = Vector2.ONE * def.art_scale
	match String(def.param("tint", "")):
		"ember":
			_base_tint = P.HEARTH[3]
			_base_tint_amount = 0.55
	# A Veteran boss form tints the whole boss (rule 4).
	if def.form_id != "" and def.form_tint.a > 0.0:
		_base_tint = def.form_tint
		_base_tint_amount = def.form_tint_amount
	_apply_tint()
	boss_sheet = BossSheetView.attach(self, def)


## True when real art is shown.
func has_art() -> bool:
	return sprite != null


## Faces right (1) or left (-1).
func set_facing(f: int) -> void:
	scale.x = float(f)


## Plays [param anim]. With [param length_s] > 0 a non-looping animation
## that is longer than that is sped up to fit it; a shorter one plays at its
## authored frame times (sprite.json frame_ms) and holds its last frame, the
## tell glint, for the rest (tells match their data time).
## [param variant] asks for the sheet's state-named strip
## [code]<anim>_<variant>[/code] ([EnemyAnimVariants]); a sheet without it
## plays [param anim].
func play(anim: StringName, length_s: float = -1.0, variant: StringName = &"") -> void:
	var use: StringName = EnemyAnimVariants.resolve(anim, variant, sprite.sprite_frames if sprite != null else null)
	if boss_sheet != null:
		use = boss_sheet.resolve(anim)
	if anim == _anim and use == _played:
		return
	_anim = anim
	_played = use
	if sprite != null:
		var frames: SpriteFrames = sprite.sprite_frames
		sprite.speed_scale = 1.0
		if length_s > 0.0 and frames.has_animation(use) and not frames.get_animation_loop(use):
			var n: int = frames.get_frame_count(use)
			var natural: float = float(n) / maxf(0.001, frames.get_animation_speed(use))
			if natural > length_s:
				sprite.speed_scale = natural / length_s
		sprite.play(use)
		# Art round 4: a strip whose first frames are painted Candle
		# silhouettes (a baked tell flash) starts after them: the shader's
		# 2-frame flash is the tell flash (art bible 4.3), and the two
		# together held the Candle for about 160 ms.
		var skip: int = painted_flash_frames(frames, use)
		if skip > 0:
			sprite.set_frame_and_progress(skip, 0.0)
	elif art != null:
		art.play(anim)


static var _painted_flash: Dictionary = {}


## Art round 4: how many leading frames of [param anim] in [param frames]
## are painted flash frames (nine in ten opaque pixels near Candle), never
## the whole strip. Cached per strip.
static func painted_flash_frames(frames: SpriteFrames, anim: StringName) -> int:
	if frames == null or not frames.has_animation(anim):
		return 0
	var key: String = "%d|%s" % [frames.get_instance_id(), anim]
	if _painted_flash.has(key):
		return _painted_flash[key]
	var n: int = frames.get_frame_count(anim)
	var count: int = 0
	while count < n - 1 and is_flash_frame(frames.get_frame_texture(anim, count)):
		count += 1
	_painted_flash[key] = count
	return count


## Art round 4: true when nine in ten of [param tex]'s opaque fill pixels
## (the Ink outline aside) are brighter than luma 0.85 (a Candle silhouette).
static func is_flash_frame(tex: Texture2D) -> bool:
	var img: Image = tex.get_image() if tex != null else null
	if img == null or img.is_empty():
		return false
	if img.is_compressed():
		img.decompress()
	var lit: int = 0
	var opaque: int = 0
	for y: int in range(0, img.get_height(), 2):
		for x: int in range(0, img.get_width(), 2):
			var c: Color = img.get_pixel(x, y)
			var l: float = c.r * 0.299 + c.g * 0.587 + c.b * 0.114
			# The Ink outline is not counted: only the fill.
			if c.a > 0.5 and l > 0.12:
				opaque += 1
				if l > 0.85:
					lit += 1
	return opaque > 8 and float(lit) >= float(opaque) * 0.9


## True when the sprite sheet has [param anim] (false for procedural art).
func has_anim(anim: StringName) -> bool:
	return sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim)


## Current animation.
func current() -> StringName:
	return _anim


## Strength of the standing tint (ember variant, Veteran boss form), 0 to 1.
func base_tint_amount() -> float:
	return _base_tint_amount


## A flash of [param color] for [param seconds].
func flash(color: Color, seconds: float) -> void:
	_flash_color = color
	_flash_left = maxf(_flash_left, seconds)
	_flash_frames = 0


## A flash of [param color] for exactly [param frames] rendered frames (tell flash).
func flash_frames(color: Color, frames: int) -> void:
	_flash_color = color
	_flash_frames = frames
	_flash_left = 0.0


## A status tint (frost blue, daze gold); amount 0 clears.
func set_status_tint(color: Color, amount: float) -> void:
	_status_tint = color
	_status_tint_amount = amount
	_apply_tint()


## Dissolve 0 (whole) to 1 (gone).
func set_dissolve(v: float) -> void:
	material_fx.set_shader_parameter(&"dissolve", clampf(v, 0.0, 1.0))


## Kicks the look to [param shape] (x, y scale about the feet), held
## [param hold_s] then eased back over [param return_s]. Nothing happens
## while [code]squash.enabled[/code] is false (Reduce motion).
func kick_squash(shape: Vector2, hold_s: float, return_s: float) -> void:
	squash.kick(shape, hold_s, return_s)


## Pauses or resumes sprite animation (hit-stop).
func set_paused(paused: bool) -> void:
	if sprite != null:
		if paused:
			sprite.pause()
		elif not sprite.is_playing() and sprite.frame < sprite.sprite_frames.get_frame_count(sprite.animation) - 1:
			sprite.play()


## Per frame update; [param delta] is world time (0 during hit-stop).
func tick(delta: float) -> void:
	_t += delta
	if art != null:
		art.advance(delta)
	if boss_sheet != null:
		boss_sheet.tick(delta)
	if squash.is_active():
		squash.advance(delta)
		var look: Node2D = sprite if sprite != null else art
		look.scale = SquashStretch.snapped_scale(squash.value(), _body_size) * _look_scale
	var amount: float = 0.0
	if _flash_frames > 0:
		_flash_frames -= 1
		amount = 1.0
	elif _flash_left > 0.0:
		_flash_left -= maxf(delta, 1.0 / 60.0)
		amount = 1.0
	material_fx.set_shader_parameter(&"flash_color", _flash_color)
	material_fx.set_shader_parameter(&"flash_amount", amount)
	if _tell_on and sprite != null:
		material_fx.set_shader_parameter(&"rim_amount", 0.0)
	elif _gold_rim:
		material_fx.set_shader_parameter(&"rim_amount", elite_pulse(_t))
	elif elite_rim:
		material_fx.set_shader_parameter(&"outline_amount", 0.55 + 0.45 * sin(_t * TAU))


## The tell rim (scorecard readability, [TellRim]): [param colour] at
## [param width_px] art pixels around the sprite; width 0 clears it.
## Procedural art (no texture edge to trace) gets a partial body tint in the
## rim colour instead, [param fill] of the way.
func set_tell_rim(colour: Color, width_px: int, fill: float = 0.45) -> void:
	if material_fx == null:
		return
	var on: bool = width_px > 0 and colour.a > 0.0
	material_fx.set_shader_parameter(&"tell_color", colour)
	# Art round 5: the tell is one rim. While it shows, the act rim light
	# inside the outline is off and the art's own painted pale rim is
	# dropped (shader rim_drop): it read as a second, white rim inside the
	# tell rim on the archer and the grunt. Both come back when it ends.
	if sprite != null and on != _tell_on:
		material_fx.set_shader_parameter(&"rim_amount", 0.0 if on else _rim_base)
		material_fx.set_shader_parameter(&"rim_drop", 1.0 if on else 0.0)
	_tell_on = on
	if sprite != null:
		material_fx.set_shader_parameter(&"tell_amount", 1.0 if on else 0.0)
		material_fx.set_shader_parameter(&"tell_px", maxi(width_px, 1))
	else:
		material_fx.set_shader_parameter(&"tell_fill", fill if on else 0.0)


func _apply_tint() -> void:
	if _status_tint_amount > 0.0:
		material_fx.set_shader_parameter(&"tint_color", _status_tint)
		material_fx.set_shader_parameter(&"tint_amount", _status_tint_amount)
	else:
		material_fx.set_shader_parameter(&"tint_color", _base_tint)
		material_fx.set_shader_parameter(&"tint_amount", _base_tint_amount)


## Art round 5: true while a tell rim shows (the act rim light is off).
func tell_rim_on() -> bool:
	return _tell_on
