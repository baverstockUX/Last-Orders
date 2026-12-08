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


## Rim thickness in art px: 2 on a boss's head and shoulders, else 1.
static func rim_px_for(boss: bool) -> int:
	return 2 if boss else 1


## The elite rim's strength at [param t] seconds: a 1 Hz pulse between
## [constant ELITE_RIM_LOW] and 1 that never drops to the body colour.
static func elite_pulse(t: float) -> float:
	return ELITE_RIM_LOW + (1.0 - ELITE_RIM_LOW) * (0.5 + 0.5 * sin(t * TAU))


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
		sprite.material = material_fx
		sprite.centered = true
		add_child(sprite)
		# Art rounds 2 and 3 ([lane:combat]): the rim light inside the outline
		# (art bible 4.6.3): the act colour, Gold for an elite, and 2 px on a
		# boss's head and shoulders.
		material_fx.set_shader_parameter(&"rim_color", rim_colour_for(def.home_act, def.is_elite() and not def.is_champion()))
		material_fx.set_shader_parameter(&"rim_amount", RIM_AMOUNT)
		material_fx.set_shader_parameter(&"rim_px", rim_px_for(def.is_boss()))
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
	elif art != null:
		art.play(anim)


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
	if _gold_rim:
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
