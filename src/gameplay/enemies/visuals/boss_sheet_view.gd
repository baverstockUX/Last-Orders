class_name BossSheetView
extends RefCounted
## State-named animations and state props for the three bosses whose look
## depends on fight state (the Rat King, the Lantern-Keeper, the Croupier).
## [EnemyVisual] owns one when the boss has a sprite sheet; [EnemyBody] feeds
## it the brain each frame with [method sync], and [method resolve] turns the
## body's generic animation (idle, move, windup, attack, hurt, death) into
## the most specific strip the sheet has:
## [codeblock]
## windup + attack "chain_lash"   -> windup_chain_lash, else windup
## PHASE_SHIFT                    -> phase, else windup
## DAZED                          -> dazed, else hurt
## Rat King before he dismounts   -> the same names with "throne_" in front
## [/codeblock]
## A borrowed Veteran attack with no strip of its own falls back to the
## generic one (veterans-and-classes.md). Props: the Lantern-Keeper's lantern
## and chain ([BossLanternProp]), the Croupier's hand emblem (dice, cards,
## wheel), the Rat King's empty litter, left where he got down, and the
## Croupier's remains (empty coat, split mask and hat), left where he fell;
## both stay in the room after the body has gone. Visual
## only: hitboxes, hurtboxes and timings stay with the body and the data.

const P = preload("res://src/gameplay/enemies/visuals/enemy_palette.gd")
## Bosses this view serves.
const IDS: Array[String] = ["rat_king", "lantern_keeper", "croupier"]
## Sheet prefix while the Rat King rides his litter.
const THRONE: String = "throne_"

var boss_id: String = ""
## &"" (none), &"phase", &"dazed", &"intro" or &"dead".
var mode: StringName = &""
## Id of the attack being told or struck (kept through the recover frames).
var attack_id: String = ""
## Rat King: true until he has got down from the litter.
var seated: bool = false
## Lantern-Keeper: chains broken (0 to 3) and whether the lantern hangs low.
var chains_broken: int = 0
var lantern_low: bool = false
## Croupier: "dice", "cards" or "wheel".
var hand: String = "dice"

var _visual: EnemyVisual
var _spec: Dictionary = {}
var _synced: bool = false
var _t: float = 0.0
var _reduced: bool = false
var _lantern_glow: BossLanternProp
var _lantern: BossLanternProp
var _lantern_at: Vector2 = Vector2.ZERO
var _lantern_high: Vector2 = Vector2(40, -150)
var _lantern_low: Vector2 = Vector2(48, -40)
var _hand_sprite: AnimatedSprite2D
var _hand_glow: BossLanternProp
var _hand_at: Vector2 = Vector2(-40, -214)
var _hand_pop: float = 0.0
var _throne: AnimatedSprite2D
var _throne_left: bool = false
var _remains: AnimatedSprite2D
var _remains_left: bool = false
var _body: Node2D


## A view for [param def] on [param visual], or null when the boss is not one
## of [constant IDS] or has no sprite sheet.
static func attach(visual: EnemyVisual, def: EnemyDef) -> BossSheetView:
	if def == null or not IDS.has(def.art_id) or visual.sprite == null:
		return null
	var v := BossSheetView.new()
	v._setup(visual, def)
	return v


## Animation names to try, most specific first, for the body's generic
## [param anim] in [param p_mode] with [param p_attack] under way.
## [param prefix] ("throne_" or "") goes in front of every name; a prefixed
## list never falls through to unprefixed strips, it ends on the prefixed idle.
static func candidates(anim: StringName, p_mode: StringName, p_attack: String, prefix: String = "") -> Array[StringName]:
	var names: Array[String] = []
	if p_mode == &"dead":
		names.append("death")
	else:
		if p_mode != &"":
			names.append(String(p_mode))
		if (anim == &"windup" or anim == &"attack") and p_attack != "":
			names.append("%s_%s" % [anim, p_attack])
		names.append(String(anim))
		names.append("idle")
	var out: Array[StringName] = []
	for n: String in names:
		var full := StringName(prefix + n)
		if not out.has(full):
			out.append(full)
	return out


## The first of [param names] that [param has] (a Callable taking a
## StringName) accepts, or [param fallback].
static func pick(names: Array[StringName], has: Callable, fallback: StringName = &"idle") -> StringName:
	for n: StringName in names:
		if bool(has.call(n)):
			return n
	return fallback


## The lantern prop frame for [param broken] chains (clamped to 0..3) with
## [param per_chain] flicker frames each, at flicker step [param flicker].
static func lantern_frame(broken: int, per_chain: int, flicker: int) -> int:
	var per: int = maxi(1, per_chain)
	return clampi(broken, 0, 3) * per + posmod(flicker, per)


## The strip to play for the body's generic [param anim].
func resolve(anim: StringName) -> StringName:
	var frames: SpriteFrames = _visual.sprite.sprite_frames
	var prefix: String = THRONE if seated and mode != &"dead" else ""
	return pick(candidates(anim, mode, attack_id, prefix), frames.has_animation, anim)


## Reads the fight state from [param brain]; [param body] is where the Rat
## King's litter is left. Call once a frame before the body plays its animation.
func sync(brain: EnemyBrain, body: Node2D) -> void:
	_synced = true
	_body = body
	match brain.state:
		EnemyBrain.State.DEAD:
			mode = &"dead"
		EnemyBrain.State.PHASE_SHIFT:
			mode = &"phase"
		EnemyBrain.State.DAZED:
			mode = &"dazed"
		EnemyBrain.State.INTRO:
			mode = &"intro"
		_:
			mode = &""
	if brain.current != null:
		attack_id = brain.current.id
	elif brain.state == EnemyBrain.State.MOVE:
		attack_id = ""
	if brain is RatKingBrain:
		var was: bool = seated
		# He stays on the litter through the phase change that gets him down.
		if not (mode == &"phase" and was):
			seated = not (brain as RatKingBrain).dismounted and mode != &"dead"
		if was and not seated:
			_leave_throne(body)
	elif brain is LanternKeeperBrain:
		var lk := brain as LanternKeeperBrain
		chains_broken = lk.chains_broken() + (1 if mode == &"dead" else 0)
		lantern_low = lk.lantern_low() or mode == &"dead"
	elif brain is CroupierBrain:
		var h: String = String((brain as CroupierBrain).hand())
		if h != hand:
			hand = h
			_hand_pop = 1.0


## Advances the props by [param delta] seconds of world time.
func tick(delta: float) -> void:
	_t += delta
	if _lantern != null:
		_tick_lantern(delta)
	if _hand_sprite != null:
		_tick_hand(delta)
	if mode == &"dead" and not _remains_left and remains_due(_visual.sprite):
		_remains_left = true
		_remains = _leave_prop(_body, "remains")


## True when [param sprite] shows the last frame of its death strip: the
## moment the remains prop takes over from the body.
static func remains_due(sprite: AnimatedSprite2D) -> bool:
	if sprite == null or sprite.sprite_frames == null or sprite.animation != &"death":
		return false
	return sprite.frame >= sprite.sprite_frames.get_frame_count(&"death") - 1


func _setup(visual: EnemyVisual, def: EnemyDef) -> void:
	_visual = visual
	boss_id = def.art_id
	_spec = SpriteLibrary.spec(boss_id)
	var settings: Dictionary = Profile.data.effective_settings() if Profile.data != null else {}
	_reduced = AccessibilityApplier.motion_reduced(settings)
	match boss_id:
		"lantern_keeper":
			_lantern_high = _vec(def.param("lantern_high", null), _lantern_high)
			_lantern_low = _vec(def.param("lantern_low", null), _lantern_low)
			_lantern_at = _lantern_high
			_lantern_glow = _make_lantern(true)
			_lantern = _make_lantern(false)
			_lantern.material = visual.material_fx
			_tick_lantern(0.0)
		"croupier":
			_hand_at = _vec(_spec.get("hand_at", null), _hand_at)
			_hand_glow = BossLanternProp.new()
			_hand_glow.glow_only = true
			_hand_glow.glow_px = float(_spec.get("hand_glow_px", 24.0))
			_hand_glow.glow_flare_px = 8.0
			visual.add_child(_hand_glow)
			_hand_sprite = AnimatedSprite2D.new()
			_hand_sprite.sprite_frames = prop_frames(boss_id, ["hand_dice", "hand_cards", "hand_wheel"])
			_hand_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_hand_sprite.material = visual.material_fx
			visual.add_child(_hand_sprite)
			_tick_hand(0.0)


## SpriteFrames holding the sidecar props [param names] of [param entity_id]
## (sprite.json "props": file, frames, cell, frame_ms, loop), one animation each.
static func prop_frames(entity_id: String, names: Array) -> SpriteFrames:
	var spec: Dictionary = SpriteLibrary.spec(entity_id)
	var props: Dictionary = spec.get("props", {})
	var sf := SpriteFrames.new()
	sf.remove_animation(&"default")
	for n: Variant in names:
		var a: Dictionary = props.get(str(n), {})
		var path: String = SpriteLibrary.ROOT + entity_id + "/" + str(a.get("file", ""))
		if a.is_empty() or not ResourceLoader.exists(path):
			continue
		var cell: Array = a.get("cell", [48, 48])
		SpriteLibrary.add_strip(sf, str(n), a, load(path), int(cell[0]), int(cell[1]))
	return sf


func _prop_texture(prop: String) -> Texture2D:
	var a: Dictionary = (_spec.get("props", {}) as Dictionary).get(prop, {})
	var path: String = SpriteLibrary.ROOT + boss_id + "/" + str(a.get("file", ""))
	return load(path) if not a.is_empty() and ResourceLoader.exists(path) else null


func _make_lantern(glow: bool) -> BossLanternProp:
	var n := BossLanternProp.new()
	n.glow_only = glow
	n.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if not glow:
		var a: Dictionary = (_spec.get("props", {}) as Dictionary).get("lantern", {})
		n.lantern_tex = _prop_texture("lantern")
		n.link_tex = _prop_texture("chain_link")
		var cell: Array = a.get("cell", [40, 48])
		var anchor: Array = a.get("anchor", [20, 28])
		n.cell = Vector2i(int(cell[0]), int(cell[1]))
		n.anchor = Vector2i(int(anchor[0]), int(anchor[1]))
	_visual.add_child(n)
	return n


func _tick_lantern(delta: float) -> void:
	var goal: Vector2 = _lantern_low if lantern_low else _lantern_high
	var drop_s: float = float(_spec.get("lantern_drop_s", 0.12))
	var step: float = _lantern_high.distance_to(_lantern_low) / maxf(0.01, drop_s) * delta
	_lantern_at = goal if not _synced or _reduced else _lantern_at.move_toward(goal, step)
	var per: int = int(_spec.get("lantern_frames_per_chain", 2))
	var flare: float = 1.0 if attack_id == "banked_fire" and _visual.current() == &"windup" else 0.0
	for n: BossLanternProp in [_lantern_glow, _lantern]:
		n.tip = _crook_tip()
		n.at = _lantern_at.round()
		n.frame = lantern_frame(chains_broken, per, int(_t / 0.14))
		n.flare = move_toward(n.flare, flare, delta * 4.0)
		n.queue_redraw()


## The crook tip of the frame on screen (sprite.json "points"), in the
## visual's local space; the sheet's rest point when a strip has none.
func _crook_tip() -> Vector2:
	var spr: AnimatedSprite2D = _visual.sprite
	var anchor: Array = _spec.get("anchor", [160, 223])
	var a: Dictionary = (_spec.get("anims", {}) as Dictionary).get(String(spr.animation), {})
	var pts: Array = a.get("points", [])
	if spr.frame < pts.size() and pts[spr.frame] is Array:
		var p: Array = pts[spr.frame]
		return Vector2(float(p[0]) - float(anchor[0]), float(p[1]) - float(anchor[1]) - 1.0)
	return _lantern_high + Vector2(0, -22)


func _tick_hand(delta: float) -> void:
	_hand_pop = move_toward(_hand_pop, 0.0, delta * 3.0)
	var bob: float = 0.0 if _reduced else roundf(sin(_t * 2.0) * 3.0)
	var at: Vector2 = _hand_at + Vector2(0, bob)
	var anim := StringName("hand_" + hand)
	if _hand_sprite.sprite_frames.has_animation(anim) and _hand_sprite.animation != anim:
		_hand_sprite.play(anim)
	elif not _hand_sprite.is_playing() and _hand_sprite.sprite_frames.has_animation(anim):
		_hand_sprite.play(anim)
	_hand_sprite.position = at
	_hand_sprite.visible = mode != &"dead"
	_hand_glow.visible = mode != &"dead"
	_hand_glow.at = at
	_hand_glow.flare = _hand_pop
	_hand_glow.modulate = P.ARCANE_LIGHT.lerp(Color.WHITE, 0.35)
	_hand_glow.queue_redraw()


## Leaves the empty litter in the world where the Rat King got down.
func _leave_throne(body: Node2D) -> void:
	if _throne_left or body == null or body.get_parent() == null:
		return
	_throne_left = true
	_throne = _leave_prop(body, "throne_empty")


## Stands the sidecar prop [param prop] in the world at [param body]'s feet,
## one layer under it, facing the way the boss faces. It is the room's from
## then on: it outlives the body. Null when the sheet has no such prop.
func _leave_prop(body: Node2D, prop: String) -> AnimatedSprite2D:
	if body == null or body.get_parent() == null:
		return null
	var sf: SpriteFrames = prop_frames(boss_id, [prop])
	if not sf.has_animation(StringName(prop)):
		return null
	var a: Dictionary = (_spec.get("props", {}) as Dictionary).get(prop, {})
	var cell: Array = a.get("cell", [320, 224])
	var anchor: Array = a.get("anchor", [160, 223])
	var n := AnimatedSprite2D.new()
	n.name = "Boss" + prop.to_pascal_case()
	n.sprite_frames = sf
	n.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	n.centered = true
	n.offset = Vector2(float(cell[0]) / 2.0 - float(anchor[0]), float(cell[1]) / 2.0 - float(anchor[1]) - 1.0)
	n.scale = Vector2(_visual.scale.x, 1.0)
	n.z_index = body.z_index - 1
	n.material = _throne_material()
	body.get_parent().add_child(n)
	n.global_position = body.global_position
	n.play(StringName(prop))
	return n


## A left prop wears the boss form's tint, but not his flashes or dissolve.
func _throne_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = EnemyVisual.FX_SHADER
	m.set_shader_parameter(&"tint_color", _visual.material_fx.get_shader_parameter(&"tint_color"))
	m.set_shader_parameter(&"tint_amount", _visual.base_tint_amount())
	return m


static func _vec(v: Variant, fallback: Vector2) -> Vector2:
	if v is Array and (v as Array).size() >= 2:
		return Vector2(float(v[0]), float(v[1]))
	return fallback
