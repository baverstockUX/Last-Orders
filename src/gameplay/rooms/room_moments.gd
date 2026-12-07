class_name RoomMoments
extends Node
## Stages the room's big moments (design intent: the last kill, the hero's
## death, a level-up and a boss entrance each get a beat of their own):
## [br]- [method play_last_kill]: freeze, slow motion and a small push
## towards the kill, then the room's "cleared" follow-up.
## [br]- [method play_death]: freeze, slow motion, the world drains towards
## the candle palette, the camera closes on the hero, "The night ends" fades
## up, then the route to the results.
## [br]- [method play_level_up]: a brief freeze and a ring from the hero.
## [br]- [method play_boss_entrance]: letterbox bars, a push to the boss, the
## name card slams in with a shake and the cue, the bars leave.
##
## Each moment is a [MomentPlan] (numbers from balance.rooms.moments, gated
## by the accessibility settings) run on real frame time, so it plays through
## its own slow motion. World speed goes through the injected
## [code]set_time_scale[/code] callable (the room points it at the player's
## [CombatClock] and the enemies' [MomentEnemyClock]); Engine.time_scale is
## never touched, so tweens, UI, music and the pause menu behave as before.
## The node reads no autoloads: the room injects the camera, the feedback bus
## and the sound callable. It pauses with the tree (pause menu).

## A moment ran to its end (or was skipped to it).
signal moment_finished(id: StringName)

## Layer of world-space effects (the level-up ring): it follows the camera
## like the world but sits outside the room's CanvasModulate and lights, so
## palette colours read true.
const FX_LAYER: int = 1
## Layer of the colour drain: over the world, under the HUD (layer 10).
const DRAIN_LAYER: int = 5
## Layer of the bars and cards: over the HUD, under the pause menu (20).
const CARD_LAYER: int = 12
const DRAIN_SHADER: Shader = preload("res://src/gameplay/rooms/canvas_room_drain.gdshader")
## Warm end stops of the death duotone (art bible 4.2 hearth ramp step 1,
## master palette Candle).
const DRAIN_DARK: Color = Color("#2A140F")

var _cfg: Dictionary = {}
var _a11y: Dictionary = {}
var _camera: RoomCamera
var _world: Node2D
var _feedback: RoomFeedbackBus
var _set_time_scale: Callable
var _play_sfx: Callable
var _skip_actions: Array[StringName] = []
## Running moments: {"plan": MomentPlan, "then": Callable, ...}.
var _active: Array[Dictionary] = []
var _cards: MomentCards
var _fx: CanvasLayer
var _drain: ColorRect
var _drain_material: ShaderMaterial
var _time_scale: float = 1.0


## Wires the moments. [param cfg] is balance.rooms.moments; [param a11y]
## comes from [method MomentPlan.access]; [param set_time_scale] takes the
## world speed (0 to 1); [param play_sfx] takes a cue id (an unknown cue is
## silent in AudioDirector).
func setup(cfg: Dictionary, a11y: Dictionary, camera: RoomCamera, world: Node2D, feedback: RoomFeedbackBus,
		set_time_scale: Callable, play_sfx: Callable) -> void:
	_cfg = cfg
	_a11y = a11y
	_camera = camera
	_world = world
	_feedback = feedback
	_set_time_scale = set_time_scale
	_play_sfx = play_sfx
	_skip_actions = MomentPlan.skip_actions(cfg)
	if _cards == null:
		_build_layers()


## Re-reads the accessibility inputs (settings changed mid-room). Moments
## already running keep the plan they started with.
func set_access(a11y: Dictionary) -> void:
	_a11y = a11y


## True while moment [param id] is running.
func is_playing(id: StringName) -> bool:
	for m: Dictionary in _active:
		if (m["plan"] as MomentPlan).id == id:
			return true
	return false


## The last kill at world point [param at] ([param boss]: the longer boss
## version). [param then] runs when it ends (banner, chime, door).
func play_last_kill(at: Vector2, boss: bool, then: Callable = Callable()) -> void:
	var plan: MomentPlan = MomentPlan.last_kill(_cfg, boss, _a11y)
	_start({"plan": plan, "then": then, "at": at + Vector2(0, -plan.f("aim_up_px"))})


## The hero's death. [param then] runs at the end (the route to the
## results); confirm skips to it.
func play_death(hero: Node2D, then: Callable = Callable()) -> void:
	if is_playing(&"death"):
		return
	_abort_others()
	_start({"plan": MomentPlan.death(_cfg, _a11y), "then": then, "node": hero})


## The level-up burst from [param hero].
func play_level_up(hero: Node2D) -> void:
	if is_playing(&"death") or hero == null or not is_instance_valid(hero):
		return
	var plan: MomentPlan = MomentPlan.level_up(_cfg, _a11y)
	var ring := MomentRing.new()
	ring.radius_px = plan.f("ring_radius_px")
	ring.width_px = plan.f("ring_width_px")
	ring.spokes = int(plan.f("spokes"))
	ring.alpha = plan.f("ring_alpha", 1.0)
	ring.position = hero.global_position + Vector2(0, -plan.f("aim_up_px"))
	_fx.add_child(ring)
	_start({"plan": plan, "ring": ring})


## The boss entrance for [param boss] with name [param title] and the Tale
## line [param caption] (may be empty). [param on_card] runs as the card
## slams in (the boss strikes its pose), [param on_release] as the bars
## start to leave (the HUD returns), [param then] when control returns.
## Every callable still runs when the entrance is skipped or cut short.
func play_boss_entrance(boss: Node2D, title: String, caption: String, on_card: Callable = Callable(),
		on_release: Callable = Callable(), then: Callable = Callable()) -> void:
	if is_playing(&"death"):
		for c: Callable in [on_card, on_release, then]:
			if c.is_valid():
				c.call()
		return
	var plan: MomentPlan = MomentPlan.boss_entrance(_cfg, _a11y)
	# The boss takes one side of the frame and the card the other.
	var side: int = card_side(boss.global_position.x if boss != null else 0.0, _room_centre_x())
	var ids: PackedStringArray = MomentSplash.ids_of(boss)
	var splash: Dictionary = MomentSplash.load_card(_cfg, MomentSplash.card_id(_cfg, _debug_card(ids[0]), ids[1]))
	_cards.show_boss_card(title, caption, side, splash, MomentSplash.block(_cfg))
	_start({"plan": plan, "then": then, "node": boss, "on_card": on_card, "on_release": on_release, "fired": {},
		"aim_x": float(side) * plan.f("aim_side_px")})


## Which side the boss card takes (-1 left, 1 right): the side away from
## the boss, judged by which half of the room it stands in.
static func card_side(boss_x: float, room_centre_x: float) -> int:
	return -1 if boss_x >= room_centre_x else 1


func _exit_tree() -> void:
	_apply_time_scale(1.0)


func _process(delta: float) -> void:
	if _active.is_empty():
		return
	var skip: bool = _skip_pressed()
	for m: Dictionary in _active.duplicate():
		_step(m, delta, skip)
	_refresh_time_scale()


func _start(m: Dictionary) -> void:
	_active.append(m)
	# The beats at 0 fire now, so the freeze starts on the frame of the blow.
	_step(m, 0.0, false)
	_refresh_time_scale()


func _step(m: Dictionary, delta: float, skip: bool) -> void:
	var plan: MomentPlan = m["plan"]
	var tl: MomentTimeline = plan.timeline
	var beats: Array[StringName] = tl.advance(delta)
	if skip and tl.can_skip():
		beats.append_array(tl.skip())
	for beat: StringName in beats:
		_on_beat(m, beat)
	_update_view(m)
	if tl.is_done():
		_active.erase(m)
		moment_finished.emit(plan.id)


func _on_beat(m: Dictionary, beat: StringName) -> void:
	var plan: MomentPlan = m["plan"]
	match beat:
		MomentPlan.BEAT_START:
			if plan.cue != &"":
				_sfx(plan.cue)
			_push(m)
			if plan.id != &"boss_entrance":
				_shake(plan)
		MomentPlan.BEAT_CARD:
			if plan.id == &"boss_entrance":
				_sfx(MomentPlan.CUE_BOSS_CARD)
				_shake(plan)
				_fire(m, "on_card")
			elif plan.id == &"death":
				_cards.show_death_title(plan.text("title"))
		MomentPlan.BEAT_BARS_OUT:
			if _camera != null:
				_camera.release_push()
			_fire(m, "on_release")
		MomentPlan.BEAT_END:
			match plan.id:
				&"last_kill", &"boss_kill":
					if _camera != null:
						_camera.release_push()
				&"level_up":
					_free_ring(m)
				&"boss_entrance":
					_cards.set_boss_card(0.0, 1.0)
					_cards.set_boss_splash(0.0, 1.0, 1.0)
					_cards.set_bars(0.0, 0.0)
			_fire(m, "then")


func _update_view(m: Dictionary) -> void:
	var plan: MomentPlan = m["plan"]
	match plan.id:
		&"death":
			_set_drain(plan.drain(), plan.f("drain_dim"))
			_cards.set_death_title(plan.card_alpha())
		&"level_up":
			var ring: MomentRing = m.get("ring")
			if ring != null and is_instance_valid(ring):
				ring.progress = plan.ring_progress()
		&"boss_entrance":
			if not plan.timeline.is_done():
				_cards.set_bars(plan.bars_weight(), plan.f("bar_px"))
				_cards.set_boss_card(plan.card_alpha(), plan.card_scale())
				_cards.set_boss_splash(plan.splash_alpha(), plan.splash_slide(), plan.splash_slide(plan.f("splash_lag_s")),
					plan.f("splash_reach", 1.0))


func _push(m: Dictionary) -> void:
	var plan: MomentPlan = m["plan"]
	if not plan.pushes or _camera == null:
		return
	var node: Node2D = m.get("node")
	var aim := Vector2(float(m.get("aim_x", 0.0)), -plan.f("aim_up_px"))
	if node != null and is_instance_valid(node):
		_camera.push_node(node, aim, plan.f("zoom"), plan.f("push_in_s"), -1.0, plan.f("push_out_s"), plan.f("focus_weight"))
	elif m.has("at"):
		_camera.push_at(m["at"], plan.f("zoom"), plan.f("push_in_s"), -1.0, plan.f("push_out_s"), plan.f("focus_weight"))


func _shake(plan: MomentPlan) -> void:
	if _feedback != null and plan.f("shake_px") > 0.0:
		_feedback.shake(plan.f("shake_px"), plan.f("shake_s"))


func _sfx(cue: StringName) -> void:
	if _play_sfx.is_valid():
		_play_sfx.call(cue)


# Runs a moment's callable once (a skip and an abort may both reach it).
func _fire(m: Dictionary, key: String) -> void:
	var fired: Dictionary = m.get("fired", {})
	if fired.has(key):
		return
	fired[key] = true
	m["fired"] = fired
	var c: Callable = m.get(key, Callable())
	if c.is_valid():
		c.call()


func _free_ring(m: Dictionary) -> void:
	var ring: MomentRing = m.get("ring")
	if ring != null and is_instance_valid(ring):
		ring.queue_free()


# Death takes the stage: every other moment ends at once, with its
# follow-ups run so the room is left in a sound state.
func _abort_others() -> void:
	for m: Dictionary in _active.duplicate():
		_free_ring(m)
		for key: String in ["on_card", "on_release", "then"]:
			_fire(m, key)
	_active.clear()
	if _camera != null:
		_camera.release_push(0.0)
	if _cards != null:
		_cards.set_boss_card(0.0, 1.0)
		_cards.set_boss_splash(0.0, 1.0, 1.0)
		_cards.set_bars(0.0, 0.0)


# Debug builds: --splash-card=<card id> shows that card's art whatever boss
# walks in (evidence captures of cards whose boss needs a Tale or the Final
# Hand to reach). The name still comes from the boss on stage.
static func _debug_card(boss_id: String) -> String:
	if OS.is_debug_build():
		for a: String in OS.get_cmdline_user_args():
			if a.begins_with("--splash-card="):
				return a.trim_prefix("--splash-card=")
	return boss_id


func _room_centre_x() -> float:
	return float(_camera.limit_left + _camera.limit_right) * 0.5 if _camera != null else 0.0


func _refresh_time_scale() -> void:
	var s: float = 1.0
	for m: Dictionary in _active:
		s = minf(s, (m["plan"] as MomentPlan).timeline.time_scale())
	_apply_time_scale(s)


func _apply_time_scale(s: float) -> void:
	if is_equal_approx(s, _time_scale):
		return
	_time_scale = s
	if _set_time_scale.is_valid():
		_set_time_scale.call(s)


func _skip_pressed() -> bool:
	for a: StringName in _skip_actions:
		if InputMap.has_action(a) and Input.is_action_just_pressed(a):
			return true
	return false


func _set_drain(amount: float, dim: float) -> void:
	if _drain == null:
		return
	_drain.visible = amount > 0.0
	_drain_material.set_shader_parameter(&"amount", amount)
	_drain_material.set_shader_parameter(&"dim", dim)


func _build_layers() -> void:
	_fx = CanvasLayer.new()
	_fx.name = "MomentFx"
	_fx.layer = FX_LAYER
	_fx.follow_viewport_enabled = true
	add_child(_fx)
	var drain_layer := CanvasLayer.new()
	drain_layer.name = "MomentDrain"
	drain_layer.layer = DRAIN_LAYER
	add_child(drain_layer)
	_drain = ColorRect.new()
	_drain.set_anchors_preset(Control.PRESET_FULL_RECT)
	_drain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_drain_material = ShaderMaterial.new()
	_drain_material.shader = DRAIN_SHADER
	_drain_material.set_shader_parameter(&"warm_dark", DRAIN_DARK)
	_drain_material.set_shader_parameter(&"warm_light", RoomPalette.CANDLE)
	_drain.material = _drain_material
	_drain.visible = false
	drain_layer.add_child(_drain)
	var card_layer := CanvasLayer.new()
	card_layer.name = "MomentCards"
	card_layer.layer = CARD_LAYER
	add_child(card_layer)
	_cards = MomentCards.new()
	card_layer.add_child(_cards)
