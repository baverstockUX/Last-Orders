extends Node2D
## Composition root of the combat room, scene ids [code]combat_room[/code] and
## [code]boss_room[/code] (architecture sections 6.1 and 7; rooms-and-floors.md).
## The only rooms code that reads autoloads: it takes the room id and kind
## from [code]RunState.data.node_state[/code], builds the room, places the
## player, runs the waves, and reports to [code]RunState.flow[/code]:
## [method RunFlow.on_enemy_killed] per kill, [method RunFlow.complete_node]
## with [code]{"cleared": true}[/code] when the player walks out, and
## [method RunFlow.player_died] on death.
##
## node_state keys read: room_id, kind ("fight", "elite", "boss"), act, row,
## flipped, boss_id (Tale boss swap), boss_form and elite_id (Veteran
## Nights), extra_wave_enemy_id (A Debt Called In),
## first_room (scripted first fight). Missing keys fall back to RunData and,
## for the room id, to [RoomPicker].
##
## Debug builds accept user args after [code]--[/code]: --room=<id>, --act=N,
## --kind=fight|elite|boss, --row=N, --seed=N, --tale=<id>,
## --room-shot=<png path> --room-seconds=N (screenshot, then quit; named apart
## from the UI module's --shot so the two never race), --champion=<affix>
## (every non-boss spawn is that Veteran champion), --boss-form=<form id>,
## --veteran (Veteran champion rolls, see [VeteranGate]), --room-autoclear (smoke
## test: every enemy dies shortly after spawning and the player is walked to
## the open exit; prints each step), --moment=last_kill|boss_kill|level_up|death
## --moment-at=N (plays that staged moment N seconds in, for QA screenshots;
## death deals a real killing blow). Readability evidence: --readability=<json>
## (measure the shot), --shot-on-tell=<enemy id> (shoot mid-tell),
## --spawn-x=<px> (spawn at the floor marker nearest that x), --zoom-lock=Z
## (hold the camera at zoom Z, no framing pull back),
## --wave=<id,id> (one wave of those enemies), --readability-legacy (the look
## and camera before the scorecard readability lift).

const PLAYER_SCENE: String = "res://src/gameplay/player/player.tscn"
const HUD_SCENE: String = "res://src/ui/hud/hud.tscn"
const FACTORY_SCRIPT: String = "res://src/gameplay/enemies/enemy_factory.gd"
const TOUCH_SCENE: String = "res://src/input/touch_controls.tscn"
const STAND_IN_PLAYER: GDScript = preload("res://src/gameplay/rooms/stand_ins/stand_in_player.gd")
const STAND_IN_ENEMY: GDScript = preload("res://src/gameplay/rooms/stand_ins/stand_in_enemy.gd")
## Pixels of view above row 0 (the 360 px view over a 352 px room).
const TOP_BAND_PX: int = 8
const RAMPS: Array[String] = ["M", "T", "V"]

## The first-night teaching lesson ([TeachingLesson]); null in every other room.
var teaching: TeachingLesson = null
var room_id: String = ""
var kind: String = "fight"
var act: int = 1
var layout: RoomLayout
var director: WaveDirector

var _db: GameDb
var _run: RunData
var _streams: RngStreams
var _room: Dictionary = {}
var _args: Dictionary = {}
var _built: Dictionary = {}
var _world: Node2D
var _actors: Node2D
var _player: Node2D
var _player_health: Health
var _camera: RoomCamera
var _overlay: RoomOverlay
var _hud: Node
var _factory: GDScript
var _selector: SpawnSelector
var _hazard_centres: Array[Vector2] = []
var _alive: Array[Node2D] = []
var _finished: bool = false
var _feedback: RoomFeedbackBus
var _enemy_ctx: EnemyContext
var _bounds: Rect2 = Rect2()
var _water_mult: float = 1.0
var _wading: bool = false
var _wade_mult: float = 1.0
## The player's own run speed before wading or a belt buff changed it.
var _dry_speed: float = 0.0
var _speed_modified: bool = false
## Timed belt buffs (Mana Tonic regen, Flagon Ale tipsy) for this room.
var _buffs: ConsumableBuffs
var _last_hit_by: String = ""
## Staged moments (last kill, death, level-up, boss entrance).
var _moments: RoomMoments
## Where the most recent enemy died, and whether it was a boss.
var _last_kill_pos: Vector2 = Vector2.ZERO
var _last_kill_boss: bool = false
## The run level last seen, to catch a level-up in combat.
var _level_seen: int = 0
## True while a boss entrance holds the player and the other enemies.
var _intro_hold: bool = false
## True once the death moment owns the route to the results.
var _death_staged: bool = false
## The room's lighting pass (character light mask for spawned figures).
var _lighting: RoomLighting
## The boss room's arena mechanics (boss-arenas.md), or null.
var arena: BossArena = null
## Counter-tint for the boss figure (balance.rooms.ambience.<act>.boss_lift):
## the boss room's gloom stays on the walls while the boss keeps more of its
## own value. White when the act lifts nothing.
var _boss_lift: Color = Color.WHITE


func _ready() -> void:
	_db = GameData.db
	_run = RunState.data
	_streams = Rng.streams
	_args = _debug_args()
	_feedback = RoomFeedbackBus.new(Bus, Profile.data.effective_settings(), _db.balance_float("settings", "hit_stop_reduced_factor", 0.5))
	Bus.settings_changed.connect(_on_settings_changed)
	if not _streams.is_running():
		_streams.begin_run(int(_args.get("seed", _run.run_seed if _run.run_seed != 0 else 1)))
	_resolve_room()
	# First fight, elite or boss of a new player: a tip (hud-and-menus.md 16).
	TipOverlay.notify("node:" + kind)
	var t0: int = Time.get_ticks_usec()
	_build_scene()
	if _args.has("autoclear"):
		print("CombatRoom: built %s in %.1f ms" % [room_id, (Time.get_ticks_usec() - t0) / 1000.0])
	if layout == null:
		return
	_spawn_player()
	_setup_camera()
	_setup_hud()
	_setup_moments()
	if TeachingLesson.wants(_room):
		# Mara's teaching room: a dummy and chalk prompts, no waves.
		teaching = TeachingLesson.attach(self, _db, _run, _player, _built, layout, _world, _actors, _overlay, _alive)
	else:
		_setup_waves()
	_add_pause_menu()
	_start_debug_moment()
	_start_debug_capture()
	_start_debug_arena()


func _exit_tree() -> void:
	if _enemy_ctx != null and Bus.hit_stop_requested.is_connected(_enemy_ctx.clock.request):
		Bus.hit_stop_requested.disconnect(_enemy_ctx.clock.request)
	if Bus.settings_changed.is_connected(_on_settings_changed):
		Bus.settings_changed.disconnect(_on_settings_changed)
	if _camera != null and Bus.camera_shake_requested.is_connected(_camera.shake):
		Bus.camera_shake_requested.disconnect(_camera.shake)


func _on_settings_changed(_key: StringName) -> void:
	_feedback.configure(Profile.data.effective_settings(), _db.balance_float("settings", "hit_stop_reduced_factor", 0.5))
	if _moments != null:
		_moments.set_access(MomentPlan.access(Profile.data.effective_settings(), _feedback.stop_multiplier()))
	if _camera != null:
		var still: bool = AccessibilityApplier.motion_reduced(Profile.data.effective_settings())
		if still != _camera.framing.reduce_motion:
			_camera.set_reduce_motion(still)


func _add_pause_menu() -> void:
	PauseMenu.attach(self)


## Picks the room: node_state first, then debug args, then the picker.
func _resolve_room() -> void:
	var ns: Dictionary = _run.node_state
	act = int(_args.get("act", ns.get("act", _run.act)))
	kind = str(_args.get("kind", ns.get("kind", "")))
	if kind == "":
		kind = "boss" if SceneRouter.current_id() == &"boss_room" else "fight"
	room_id = str(_args.get("room", ns.get("room_id", "")))
	if room_id != "" and _db.has_entry(&"rooms", room_id):
		_room = _db.room(room_id)
		if not _args.has("act") and not ns.has("act"):
			act = int(_room.get("act", act))
		kind = str(_room.get("kind", kind))
		return
	var picker := RoomPicker.new(_db, _streams)
	room_id = picker.pick(act, kind, _row(), _run.visited, _tale_id())
	_room = _db.room(room_id) if room_id != "" else {}


func _row() -> int:
	return maxi(1, int(_args.get("row", _run.node_state.get("row", _run.row))))


func _tale_id() -> String:
	return str(_args.get("tale", _run.tale_id))


func _build_scene() -> void:
	var tuning: Dictionary = _db.balance("rooms")
	var ramp_id: String = RAMPS[clampi(act, 1, 3) - 1]
	var ambience: Dictionary = tuning.get("ambience", {}).get(str(act), {})
	var canvas := CanvasLayer.new()
	canvas.layer = 10
	add_child(canvas)
	_overlay = RoomOverlay.new()
	canvas.add_child(_overlay)
	if _room.is_empty():
		push_error("CombatRoom: no room for act %d kind %s" % [act, kind])
		_overlay.status("No room data for act %d" % act, 2.0)
		get_tree().create_timer(2.0).timeout.connect(func() -> void: _finish({"cleared": true}))
		return
	layout = RoomParser.parse(_room, bool(_run.node_state.get("flipped", false)))
	if not layout.errors.is_empty():
		push_error("CombatRoom: %s: %s" % [room_id, ", ".join(layout.errors)])
	var look_settings: Dictionary = Profile.data.effective_settings().duplicate()
	look_settings["readability_legacy"] = _args.has("legacy")
	var lighting_cfg := RoomLightingConfig.new(tuning.get("lighting", {}), look_settings)
	var backdrop := RoomBackdrop.new()
	backdrop.name = "Backdrop"
	add_child(backdrop)
	backdrop.setup(str(_room.get("backdrop", "act%d" % act)), ramp_id, tuning.get("parallax", {}), ambience,
		layout.bounds_px(), kind == "boss", float(tuning.get("ambience", {}).get("boss_modulate_scale", 1.0)), lighting_cfg, act)
	_boss_lift = boss_lift_colour(Color(str(ambience.get("modulate", "#ffffff"))) * float(tuning.get("ambience", {}).get("boss_modulate_scale", 1.0)),
		float(ambience.get("boss_lift", 0.0)))
	_world = Node2D.new()
	_world.name = "World"
	add_child(_world)
	var tiles := RoomTileset.new(RoomTileset.biome_for(_room, ambience, act), ambience.get("fallback_ramp", ramp_id))
	var ctx := HazardContext.new()
	ctx.d20 = D20.new(_streams)
	ctx.stat_lookup = func(stat_name: StringName) -> int: return RunState.flow.stat(stat_name)
	ctx.on_roll = func(r: RollResult) -> void: Bus.roll_presented.emit(r)
	ctx.on_hit_stop = func(s: float) -> void: _feedback.hit_stop(s)
	ctx.on_shake = func(a: float, d: float) -> void: _feedback.shake(a, d)
	ctx.on_sfx = func(cue: StringName) -> void: AudioDirector.play_sfx(cue)
	ctx.cosmetic = _streams.cosmetic()
	var builder := RoomBuilder.new(tiles, tuning.get("hazards", {}), act, kind == "elite", ctx)
	builder.light_params = tuning.get("lights", {})
	builder.settings = look_settings
	builder.water_speed_mult = float(tuning.get("water_speed_mult", 1.0))
	builder.spike_phase_step = float(tuning.get("hazards", {}).get("spikes", {}).get("phase_step_s", 0.0))
	var hook: Dictionary = tuning.get("tale_hooks", {}).get(_tale_id(), {})
	if str(hook.get("theme", "")) == "ember" and (hook.get("theme_acts", []) as Array).has(act) and kind == "fight":
		builder.hazard_swaps = {"mould": "ember"}
	var arena_rules: ArenaRules = _arena_rules()
	var shelf_run: Array[Vector2i] = BossArena.prepare_layout(arena_rules, layout) if arena_rules != null else ([] as Array[Vector2i])
	_built = builder.build(layout, _world)
	_lighting = _built.get("lighting") as RoomLighting
	if _lighting != null:
		_lighting.add_character_light(kind == "boss")
	_bounds = layout.bounds_px()
	_water_mult = builder.water_speed_mult
	_hazard_centres = layout.hazard_centres_px()
	_actors = Node2D.new()
	_actors.name = "Actors"
	_actors.z_index = 3
	_world.add_child(_actors)
	_build_arena(arena_rules, ctx, shelf_run)
	AudioDirector.play_music(StringName("music_boss_act%d" % act if kind == "boss" else "music_act%d" % act))


## The room's arena rules (boss-arenas.md), or null for rooms without one.
func _arena_rules() -> ArenaRules:
	var arena_id: String = str(_room.get("arena", ""))
	if arena_id == "":
		return null
	var r := ArenaRules.new(_db.balance("arenas"), arena_id, act)
	if not r.is_known():
		push_warning("CombatRoom: unknown arena '%s'" % arena_id)
		return null
	return r


## Boss rooms with an [code]arena[/code] field get their props and phase
## changes (design/gdd/boss-arenas.md).
func _build_arena(r: ArenaRules, ctx: HazardContext, shelf_run: Array[Vector2i]) -> void:
	if r == null:
		return
	arena = BossArena.new()
	arena.name = "Arena"
	arena.shelf_run = shelf_run
	_world.add_child(arena)
	arena.setup(r, ctx, layout, _built.get("oneway") as TileMapLayer)
	if _lighting != null:  # [lane:combat] art round 9: the shelf lip in the act's edge colour
		_lighting.clamp_lips(arena)  # [lane:combat]


func _spawn_player() -> void:
	if ResourceLoader.exists(PLAYER_SCENE):
		var scene: PackedScene = load(PLAYER_SCENE) as PackedScene
		_player = scene.instantiate() as Node2D if scene != null else null
	if _player == null:
		_player = STAND_IN_PLAYER.new()
	_player.name = "Player"
	_player.add_to_group(&"player")
	if _player.has_method(&"setup"):
		_player.call(&"setup", _run, _db, _streams, RunState.flow.combat_mods())
	_player.position = layout.feet_px(CameraFraming.entry_for(layout, _db.balance("rooms").get("camera", {})))  # [lane:combat] opening frame
	_actors.add_child(_player)
	_player.z_index = 1  # [lane:combat] the hero draws over enemies (a boss never swallows him)
	_mark_figure(_player)
	_halo_figure(_player)
	# Parts the player scene adds on its first frames (weapon strips) too.
	get_tree().process_frame.connect(_mark_figure.bind(_player), CONNECT_ONE_SHOT)
	var h: Variant = _player.get(&"health")
	_player_health = h as Health
	if _player_health != null:
		# The killing blow itself: the death moment starts on this frame.
		_player_health.died.connect(_on_player_killing_blow)
	if _player.has_signal(&"died"):
		Signal(_player, &"died").connect(_on_player_died)
	var hurt: Node = _player.get_node_or_null(^"Hurtbox")
	if hurt != null and hurt.has_signal(&"hurt"):
		Signal(hurt, &"hurt").connect(_on_player_hurt)
	FeatService.watch_player(_player, _run)
	var entry: RoomDoor = _built.get("entry")
	if entry != null:
		get_tree().create_timer(_db.balance_float("rooms", "entry_bar_delay_s", 0.5)).timeout.connect(func() -> void:
			entry.set_open(false, true, 0.25)
			AudioDirector.play_sfx(&"door_slam")
			_feedback.shake(2.0, 0.15))
	var exit: RoomDoor = _built.get("exit")
	if exit != null:
		exit.set_open(false, false)
		exit.player_exited.connect(_on_player_exited)


func _setup_camera() -> void:
	_camera = RoomCamera.new()
	_camera.name = "Camera"
	add_child(_camera)
	var cam_tuning: Dictionary = _db.balance("rooms").get("camera", {}).duplicate()
	if _args.has("legacy"):
		cam_tuning["zoom"] = 1.0
		cam_tuning["boss_zoom"] = 1.0
	if _args.has("zoom_lock"):
		for k: String in ["zoom", "zoom_min", "boss_zoom"]:
			cam_tuning[k] = float(_args["zoom_lock"])
	_camera.configure(cam_tuning, layout.bounds_px(), TOP_BAND_PX)
	_camera.target = _player
	_camera.threats = _alive
	_camera.framing.set_boss(kind == "boss")
	_camera.set_reduce_motion(AccessibilityApplier.motion_reduced(Profile.data.effective_settings()))
	# Every shake reaching the bus is already scaled at its source (the
	# player's HitFeedback and this room's RoomFeedbackBus).
	_camera.shake_scale = 1.0
	_camera.make_current()
	_camera.snap_to_target()
	_overlay.bind_camera(_camera)
	Bus.camera_shake_requested.connect(_camera.shake)


func _setup_hud() -> void:
	if ResourceLoader.exists(HUD_SCENE):
		var scene: PackedScene = load(HUD_SCENE) as PackedScene
		if scene != null:
			_hud = scene.instantiate()
			add_child(_hud)
			if _hud.has_method(&"bind_player"):
				_hud.call(&"bind_player", _player)
	if ResourceLoader.exists(TOUCH_SCENE):
		var touch_scene: PackedScene = load(TOUCH_SCENE) as PackedScene
		if touch_scene != null:
			var touch: Node = touch_scene.instantiate()
			add_child(touch)
			var controls: Node = touch.get_node_or_null(^"TouchControls")
			if controls != null and controls.has_method(&"setup"):
				controls.call(&"setup", _db.controls().get("touch", {}), Profile.data.effective_settings())


## Staged moments: the node gets the camera, the feedback bus (so shakes
## follow the shake setting), the world speed setter and the sound call.
func _setup_moments() -> void:
	_moments = RoomMoments.new()
	_moments.name = "Moments"
	add_child(_moments)
	_moments.setup(_db.balance_value("rooms", "moments", {}),
		MomentPlan.access(Profile.data.effective_settings(), _feedback.stop_multiplier()),
		_camera, _world, _feedback, _set_world_speed,
		func(cue: StringName) -> void: AudioDirector.play_sfx(cue))
	_level_seen = _run.level


## World speed for a staged moment: the player's [CombatClock] and the
## enemies' [MomentEnemyClock] (0 frozen, 1 normal). UI, tweens and audio are
## untouched; Engine.time_scale is never used.
func _set_world_speed(scale: float) -> void:
	if _player != null and is_instance_valid(_player):
		var player_clock: CombatClock = _player.get(&"clock") as CombatClock
		if player_clock != null:
			player_clock.time_scale = scale
	if _enemy_ctx != null and _enemy_ctx.clock is MomentEnemyClock:
		(_enemy_ctx.clock as MomentEnemyClock).time_scale = scale


func _setup_waves() -> void:
	if ResourceLoader.exists(FACTORY_SCRIPT):
		_factory = load(FACTORY_SCRIPT) as GDScript
	var t: Dictionary = _db.balance("rooms")
	_selector = SpawnSelector.new(_streams, &"rooms", float(t.get("spawn_min_distance_px", 192)),
		float(t.get("spawn_hazard_clearance_px", 96)), float(t.get("spawn_edge_pref_px", 160)))
	var ns: Dictionary = _run.node_state
	_enemy_ctx = EnemyFactory.make_context(act, _db, _streams, _tale_id())
	# The room's clock adds slow motion for the staged moments.
	_enemy_ctx.clock = MomentEnemyClock.new()
	_enemy_ctx.arena = _bounds
	# Saves read out once, on the HUD's save card (hud-and-menus.md rule 4).
	_enemy_ctx.show_save_popups = false
	_enemy_ctx.has_arena = true
	_enemy_ctx.spawn_parent = _actors
	_enemy_ctx.bus = _feedback
	_enemy_ctx.audio = AudioDirector
	_enemy_ctx.stat_lookup = func(stat_name: StringName) -> int: return RunState.flow.stat(stat_name)
	_enemy_ctx.gold_taker = func(pct: float, minimum: int) -> int: return RunState.flow.take_gold(pct, minimum)
	_enemy_ctx.gold_returner = func(amount: int) -> void: RunState.flow.return_gold(amount)
	Bus.hit_stop_requested.connect(_enemy_ctx.clock.request)
	var ctx: Dictionary = {
		"act": act, "row": _row(), "tale_id": _tale_id(),
		"budget": int(ns.get("fight_budget", 0)), "extra_tags": ns.get("fight_tags", []),
		"extra_grunt": int(ns.get("extra_grunt", 0)),
		"boss_id": str(ns.get("boss_id", "")),
		"boss_form": str(_args.get("boss_form", ns.get("boss_form", ""))),
		"elite_id": str(ns.get("elite_id", "")),
		"veteran": Stakes.champions_on(_run), "stakes": Stakes.active(_run),  # [lane:house-stakes]
		"extra_wave_enemy_id": str(ns.get("extra_wave_enemy_id", "")),
		"first_room": bool(ns.get("first_room", act == 1 and _row() == 1 and int(Profile.data.get_flag("runs_started", 0)) == 1 and not _args.has("room"))),
	}
	var waves: Array[Dictionary] = WavePlanner.new(_db, _streams).plan(_room, ctx)
	if _args.has("wave"):
		waves = _debug_wave(str(_args["wave"]))
	if _args.has("champion"):
		for w: Dictionary in waves:
			for s: Dictionary in w["spawns"]:
				if str(_db.enemy(str(s["enemy_id"])).get("tier", "")) != "boss":
					s["champion"] = str(_args["champion"])
	var size: String = RoomValidator.size_class(kind, layout.width, t.get("size_widths", {}))
	director = WaveDirector.new(waves, {
		"entry_s": float(t.get("entry_delay_s", 1.0)),
		"wave_pause_s": float(t.get("wave_pause_s", 1.6)),
		"spawn_stagger_s": float(t.get("spawn_stagger_s", 0.0)),
		"straggler_s": float(t.get("straggler_arrow_s", 10.0)),
		"alive_cap": int(t.get("alive_cap", {}).get(size, 8)),
	})
	director.spawn_requested.connect(_on_spawn_requested)
	director.wave_started.connect(_on_wave_started)
	director.straggler_flagged.connect(_on_straggler)
	director.room_cleared.connect(_on_room_cleared)
	director.start()


func _physics_process(delta: float) -> void:
	if director != null:
		director.tick(delta)
		# The music's fight layer follows the fight (AudioDirector.report_fight).
		AudioDirector.report_fight(director.alive, float(_player_health.hp) / float(_player_health.max_hp) if _player_health != null else 1.0)
	if _player != null and is_instance_valid(_player) and layout != null and not _finished:
		_check_fall()
		_update_wading()
		_tick_buffs(delta)
		_check_level_up()
		if Input.is_action_just_pressed(&"use_item"):
			_use_item()


## A level gained in combat gets its beat: a brief freeze and a ring from
## the hero, just before the HUD's LEVEL UP pop-up.
func _check_level_up() -> void:
	if _run.level == _level_seen:
		return
	var gained: bool = _run.level > _level_seen and _level_seen > 0
	_level_seen = _run.level
	if gained and _moments != null:
		_moments.play_level_up(_player)


## Pit safety net (player-controller.md edge case): falling below the room
## costs the pit damage and puts the player back on the last safe floor.
func _check_fall() -> void:
	if _player.global_position.y > _bounds.end.y + float(RoomLayout.TILE_PX) * 2.0 and _player.has_method(&"fall_out"):
		_player.call(&"fall_out")


## Water zones (group water_zone, metadata speed_mult) slow the player while
## the feet are inside one (rooms-and-floors.md: channels are wadeable).
func _update_wading() -> void:
	var feet: Vector2 = _player.global_position + Vector2(0, -2)
	var mult: float = 1.0
	var wading: bool = false
	for zone: Node in get_tree().get_nodes_in_group(&"water_zone"):
		var area := zone as Area2D
		if area == null:
			continue
		for child: Node in area.get_children():
			var cs := child as CollisionShape2D
			if cs == null or not (cs.shape is RectangleShape2D):
				continue
			var half: Vector2 = (cs.shape as RectangleShape2D).size * 0.5
			if Rect2(cs.global_position - half, half * 2.0).has_point(feet):
				wading = true
				mult = minf(mult, float(area.get_meta(&"speed_mult", _water_mult)))
	if wading == _wading:
		return
	_wading = wading
	_wade_mult = mult if wading else 1.0
	_apply_speed()


## Run speed = the player's own speed x wading x belt buffs (tipsy).
func _apply_speed() -> void:
	var motor: Object = _player.get(&"motor") if _player != null and is_instance_valid(_player) else null
	if motor == null or not ("run_speed" in motor):
		return
	if not _speed_modified:
		_dry_speed = float(motor.get(&"run_speed"))
	var buff_mult: float = _buffs.mult(ConsumableBuffs.RUN_SPEED) if _buffs != null else 1.0
	var total: float = _wade_mult * buff_mult
	_speed_modified = not is_equal_approx(total, 1.0)
	motor.set(&"run_speed", _dry_speed * total)


## Ticks the belt buffs: extra mana regeneration while a regen buff lasts,
## and the run speed put back when a speed buff wears off.
func _tick_buffs(delta: float) -> void:
	if _buffs == null:
		return
	var regen_pct: float = _buffs.pct(ConsumableBuffs.MANA_REGEN)
	if regen_pct > 0.0:
		var caster: Object = _player.get(&"caster")
		if caster != null and caster.has_method(&"regen"):
			caster.call(&"regen", delta * regen_pct / 100.0)
	if _buffs.tick(delta):
		_apply_speed()


func _on_buff_expired(id: String) -> void:
	if id == "tipsy":
		_overlay.status("The ale wears off", 1.0)


## use_item: drinks or throws the first filled belt slot through [method Belt.use].
func _use_item() -> void:
	var belt := Belt.new(_db, _run, Profile.data.forge_level(_db.balance_string("economy", "belt.pouch_forge_id")))
	var slot: int = -1
	for i: int in belt.capacity():
		if belt.item(i) != "":
			slot = i
			break
	if slot < 0:
		_overlay.status("Belt empty", 1.0)
		return
	var item_id: String = belt.item(slot)
	var ctx: EffectContext = EventEffects.make_context(_db, _streams, _run, Profile.data, StringName("consumable:" + item_id))
	if _player_health != null:
		ctx.extra["health"] = _player_health
	if not belt.use(slot, GameData.effects, ctx):
		return
	AudioDirector.play_sfx(&"item_use")
	_overlay.status(str(_db.consumable(item_id).get("name", item_id)), 1.2)
	for intent: Variant in ctx.extra.get("realtime", []):
		if intent is Dictionary:
			_apply_realtime(intent)
	RunState.flow.run_changed.emit()


## Real-time consumable intents left by Belt.use: mana refills the caster, a
## buff starts or refreshes a timed [ConsumableBuffs] entry, a throw bursts
## on the nearest enemy in range (run-economy.md Consumables).
func _apply_realtime(intent: Dictionary) -> void:
	match str(intent.get("type", "")):
		"mana":
			var caster: Object = _player.get(&"caster")
			if caster != null and caster.has_method(&"add_mana"):
				caster.call(&"add_mana", int(intent.get("amount", 0)))
		"buff":
			if _buffs == null:
				_buffs = ConsumableBuffs.new(_db.balance_value("economy", "belt.buff_stats", {}))
				_buffs.expired.connect(_on_buff_expired)
				if _hud != null and _hud.has_method(&"bind_buffs"):
					_hud.call(&"bind_buffs", _buffs)
			_buffs.add_intent(intent)
			_apply_speed()
		"throw":
			var dmg: int = int(intent.get("damage", 0)) + int(intent.get("damage_per_act", 0)) * maxi(0, act - 1)
			var radius: float = float(intent.get("radius", 64.0))
			var reach: float = float(intent.get("range", 256.0))
			var face: int = int(_player.call(&"facing")) if _player.has_method(&"facing") else 1
			var centre: Vector2 = _player.global_position + Vector2(face * reach * 0.5, -16)
			var best: float = INF
			for body: Node2D in _alive:
				if is_instance_valid(body):
					var d: float = body.global_position.distance_to(_player.global_position)
					if d <= reach and d < best:
						best = d
						centre = body.global_position
			_feedback.shake(4.0, 0.25)
			for body: Node2D in _alive.duplicate():
				if is_instance_valid(body) and body.global_position.distance_to(centre) <= radius:
					var h: Health = body.get(&"health") as Health
					if h != null and h.hp > 0:
						h.apply(dmg)


## Remembers what last hurt the player (run_stats.killed_by): the enemy, the
## enemy that fired a projectile or left a patch, or the room hazard's id.
func _on_player_hurt(info: HitInfo) -> void:
	var id: String = killer_id(info)
	if id != "":
		_last_hit_by = id


## The story id of whatever dealt [param info]: an enemy id, the owner of an
## enemy projectile or patch, or the room hazard id ("spikes", "mould").
static func killer_id(info: HitInfo) -> String:
	if info == null or not is_instance_valid(info.source):
		return ""
	var src: Node = info.source
	var id: Variant = src.get(&"enemy_id")
	if id != null and str(id) != "":
		return str(id)
	var owner_body: Variant = src.get(&"owner_body")
	# is_instance_valid first: "is" on a freed instance is a script error.
	if is_instance_valid(owner_body) and owner_body is Node:
		var oid: Variant = (owner_body as Node).get(&"enemy_id")
		if oid != null and str(oid) != "":
			return str(oid)
	if info.element != &"" and str(info.element).is_valid_identifier():
		return str(info.element)
	return ""


func _on_wave_started(index: int, total: int) -> void:
	if _args.has("autoclear"):
		print("CombatRoom: wave %d / %d" % [index + 1, total])
	if _hud != null and _hud.has_method(&"set_wave"):
		_hud.call(&"set_wave", index + 1, total if kind != "boss" else 0)
	if total > 1 or kind != "boss":
		if _hud != null and _hud.has_method(&"show_banner"):
			_hud.call(&"show_banner", "Wave %d / %d" % [index + 1, total])
		else:
			_overlay.banner("Wave %d / %d" % [index + 1, total], _db.balance_float("rooms", "wave_banner_s", 2.0))
	AudioDirector.play_sfx(&"wave_start")


func _on_spawn_requested(enemy_id: String, spawn_point: String, bodies: int) -> void:
	var seen: Vector2 = get_viewport_rect().size / _camera.zoom
	var view := Rect2(_camera.get_screen_center_position() - seen * 0.5, seen)
	var marker: Dictionary = _selector.choose(_built.get("markers", [] as Array[Dictionary]), spawn_point, _player.global_position, _hazard_centres, view)
	if _args.has("spawn_x"):
		marker = _debug_marker_near(float(_args["spawn_x"]))
	var pos: Vector2 = marker.get("pos", layout.feet_px(layout.player_spawn) + Vector2(256, 0))
	var group: Array[Node2D] = _make_enemies(enemy_id, director.last_spawn)
	if group.is_empty():
		director.adjust_alive(1 - bodies)
		director.on_enemy_died()
		return
	# The director counts [param bodies] deaths for this draw: spread them
	# over the bodies actually made (a Rat Swarm pack is several bodies).
	if group.size() != bodies:
		director.adjust_alive(group.size() - bodies)
	var body: Node2D = group[0]
	LedgerHooks.foe_met(body)
	for b: Node2D in group:
		b.set_meta(&"room_bodies", 1)
		b.position = pos + b.position
		b.position.x = clampf(b.position.x, _bounds.position.x + 24.0, _bounds.end.x - 24.0)
		_actors.add_child(b)
		_mark_figure(b)
		_halo_figure(b)
		_overlay.watch_threat(b)
		if b.has_signal(&"telegraphed"):  # [lane:combat] art round 6: a tell clears the wave banner
			Signal(b, &"telegraphed").connect(func(_b: Node, _a: Variant, _s: float) -> void: _hush_banner())  # [lane:combat]
		if b.has_method(&"set_target"):
			b.call(&"set_target", _player)
		_alive.append(b)
		if b.has_signal(&"killed"):
			Signal(b, &"killed").connect(_on_enemy_killed.bind(b), CONNECT_ONE_SHOT)
		if not view.has_point(b.position):
			_overlay.track(b, 1.2, RoomPalette.EMBER_RED)
		if _intro_hold and not bool(b.get(&"is_boss")):
			b.process_mode = Node.PROCESS_MODE_DISABLED
		if _args.has("shot_on_tell"):
			_debug_watch_tell(b)
	if _args.has("autoclear"):
		print("CombatRoom: spawned %s at %s" % [enemy_id, pos])
		get_tree().create_timer(0.6).timeout.connect(func() -> void:
			var h: Health = body.get(&"health") as Health if is_instance_valid(body) else null
			if h != null and h.hp > 0:
				h.apply(h.hp))
	if bool(body.get(&"is_boss")):
		if arena != null and body is EnemyBody:
			arena.set_player(_player)
			arena.set_boss(body as EnemyBody)
		var look: EnemyVisual = body.get(&"visual") as EnemyVisual
		if look != null and look.sprite != null:
			look.sprite.self_modulate = _boss_lift
		_boss_intro(body)


## The self_modulate that moves a figure under room tint [param tint] a
## share [param lift] (0 to 1) of the way back to its own colours: the
## figure renders at lerp(tint, white, lift) instead of at tint.
static func boss_lift_colour(tint: Color, lift: float) -> Color:
	if lift <= 0.0:
		return Color.WHITE
	var k: float = clampf(lift, 0.0, 1.0)
	return Color(_lift_channel(tint.r, k), _lift_channel(tint.g, k), _lift_channel(tint.b, k), 1.0)


static func _lift_channel(t: float, k: float) -> float:
	return lerpf(t, 1.0, k) / maxf(t, 0.05)


## Boss entrance (enemies.md boss intro), staged by [RoomMoments]: the bars
## slide in while the player and the other enemies hold and the camera
## pushes to the boss; the name card slams in with the Tale's boss line as
## the boss strikes its intro pose (its own shake and cue land there too);
## the bars leave, the HUD returns with the boss bar, and the fight starts.
## Confirm skips to the bars leaving.
func _boss_intro(body: Node2D) -> void:
	var boss_health: Health = body.get(&"health") as Health
	var title: String = str(body.get(&"display_name"))
	var has_hud: bool = _hud != null and _hud.has_method(&"show_boss")
	if not has_hud and boss_health != null:
		_overlay.show_boss(title, boss_health)
	var line: String = str(_db.tale(_tale_id()).get("boss_line", "")) if _tale_id() != "" and _db.has_entry(&"tales", _tale_id()) else ""
	# Harmless from the first frame; the pose waits for the card.
	var brain: Object = body.get(&"brain") as Object
	if brain != null and brain.has_method(&"start_intro"):
		brain.call(&"start_intro")
	_set_intro_hold(true)
	if _hud is CanvasLayer:
		(_hud as CanvasLayer).visible = false
	_moments.play_boss_entrance(body, title, line,
		func() -> void:
			if is_instance_valid(body) and body.has_method(&"play_intro"):
				body.call(&"play_intro"),
		func() -> void:
			if _hud is CanvasLayer:
				(_hud as CanvasLayer).visible = true
			if has_hud and is_instance_valid(body):
				_hud.call(&"show_boss", body),
		func() -> void:
			_set_intro_hold(false)
			if is_instance_valid(body) and body.has_method(&"finish_intro"):
				body.call(&"finish_intro"))


## Holds (or frees) the player's control and every enemy but the boss for
## the boss entrance. The boss holds itself in its intro state.
func _set_intro_hold(on: bool) -> void:
	_intro_hold = on
	if _player != null and is_instance_valid(_player) and _player.has_method(&"set_locked"):
		_player.call(&"set_locked", on)
	for b: Node2D in _alive:
		if is_instance_valid(b) and not bool(b.get(&"is_boss")):
			b.process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT


## The bodies for one spawn draw: [method EnemyFactory.create_group] with the
## room's shared context (a Rat Swarm is a pack), else one stand-in.
func _make_enemies(enemy_id: String, spawn: Dictionary = {}) -> Array[Node2D]:
	var out: Array[Node2D] = []
	if _factory != null and _db.has_entry(&"enemies", enemy_id):
		var opts: Dictionary = {}
		# Veteran Nights: the planned champion affix and boss form (veterans-and-classes.md).
		for k: String in ["champion", "boss_form"]:
			if str(spawn.get(k, "")) != "":
				opts[k] = str(spawn[k])
		var scale: float = float(_run.node_state.get("enemy_scale", {}).get(enemy_id, 0.0)) if _run.node_state.get("enemy_scale") is Dictionary else 0.0
		if scale > 0.0:
			opts["scale"] = scale
		for b: Variant in EnemyFactory.create_group(enemy_id, act, _db, _streams, opts, _enemy_ctx):
			if b is Node2D:
				out.append(b)
	if out.is_empty():
		var single: Node2D = _make_enemy(enemy_id)
		if single != null:
			out.append(single)
	Stakes.toughen(out, _run, _db)  # [lane:house-stakes]
	return out


## The stand-in enemy (no factory or an unknown id).
func _make_enemy(enemy_id: String) -> Node2D:
	var body: Node2D = null
	if body == null:
		var stand_in: Node2D = STAND_IN_ENEMY.new()
		var tier: String = str(_db.enemy(enemy_id).get("tier", "boss" if kind == "boss" else "normal"))
		stand_in.call(&"configure", enemy_id, act, _db, tier == "boss")
		body = stand_in
	return body


func _on_enemy_killed(_signal_body: Node, body: Node2D) -> void:
	_alive.erase(body)
	_overlay.untrack(body)
	_last_kill_pos = body.global_position
	_last_kill_boss = bool(body.get(&"is_boss"))
	LedgerHooks.foe_felled(body)
	var xp: int = int(body.get(&"xp_value"))
	var gold: int = int(body.get(&"gold_value"))
	if bool(body.get(&"is_boss")):
		RunState.flow.on_boss_killed(str(body.get(&"enemy_id")))
	RunState.flow.on_enemy_killed(str(body.get(&"enemy_id")), xp, gold)
	var embers: Variant = body.get(&"bonus_embers")
	if embers != null and int(embers) > 0:
		RunState.flow.add_bonus_embers(int(embers))
	if _player != null and is_instance_valid(_player) and _player.has_method(&"on_enemy_killed"):
		_player.call(&"on_enemy_killed")
	_coin_burst(body.global_position + Vector2(0, -16), gold)
	_xp_burst(body, xp)
	if bool(body.get(&"is_boss")):
		if _hud != null and _hud.has_method(&"hide_boss"):
			_hud.call(&"hide_boss")
		_overlay.hide_boss()
	for i: int in int(body.get_meta(&"room_bodies", 1)):
		director.on_enemy_died()


func _on_straggler() -> void:
	for body: Node2D in _alive:
		if is_instance_valid(body):
			_overlay.track(body, -1.0, RoomPalette.GOLD)


## CLEARED: the release beat (rooms-and-floors.md Game Feel): the last kill
## is staged (freeze, slow motion and a push towards it; longer and stronger
## for a boss), then the banner, the chime and the exit follow.
func _on_room_cleared() -> void:
	AudioDirector.end_fight()
	if _args.has("autoclear"):
		print("CombatRoom: cleared")
		get_tree().create_timer(2.0).timeout.connect(func() -> void:
			var exit_door: RoomDoor = _built.get("exit")
			if exit_door != null:
				_player.global_position = exit_door.centre() + Vector2(0, 30))
	if _hud != null and _hud.has_method(&"set_wave"):
		_hud.call(&"set_wave", 0, 0)
	if _moments != null and not _death_staged:
		_moments.play_last_kill(_last_kill_pos if _last_kill_pos != Vector2.ZERO else _player.global_position, _last_kill_boss, _after_last_kill)
	else:
		_after_last_kill()


## The follow-up to the last kill: banner, room-clear rewards, then the
## chime and the open exit.
func _after_last_kill() -> void:
	if _death_staged or not is_inside_tree():
		return
	var clear: Dictionary = _db.balance_value("rooms", "clear", {})
	if _hud != null and _hud.has_method(&"show_banner"):
		_hud.call(&"show_banner", "Room cleared")
	var adjust: Dictionary = RunState.flow.notify(&"on_room_cleared", {"kind": kind, "act": act, "room_id": room_id})
	if _player_health != null and int(adjust.get("heal", 0)) > 0:
		_player_health.heal(int(adjust["heal"]))
	var exit: RoomDoor = _built.get("exit")
	get_tree().create_timer(float(clear.get("exit_arrow_delay_s", 0.8))).timeout.connect(func() -> void:
		AudioDirector.play_sfx(&"door_open_chime")
		_overlay.status("The way is open", 1.6)
		if exit != null:
			exit.set_open(true, true, float(clear.get("door_lift_s", 0.6)))
			var marker := Node2D.new()
			marker.position = exit.centre()
			_world.add_child(marker)
			_overlay.track(marker, -1.0, RoomPalette.SPARK)
		elif not _finished:
			_finish({"cleared": true}))


func _on_player_exited() -> void:
	# The teaching room is practice: no clear reward, nothing for the tally.
	_finish({"cleared": teaching == null, "teaching": teaching != null})


func _finish(result: Dictionary) -> void:
	if _finished:
		return
	_finished = true
	result["room_id"] = room_id
	result["kind"] = kind
	if _player_health != null:
		result["hp"] = _player_health.hp
	var mana: Variant = _player.get(&"mana") if _player != null else null
	if mana is int:
		result["mana"] = mana
	if _args.has("autoclear"):
		print("CombatRoom: complete_node %s" % str(result))
		get_tree().quit()
	RunState.flow.complete_node(result)


## The killing blow (Health.died): the death moment takes over. Freeze,
## slow motion, the world drains towards the candle palette, the camera
## closes on the hero, "The night ends" fades up, then the results. Confirm
## skips to the results.
func _on_player_killing_blow() -> void:
	if _finished or _moments == null:
		return
	_finished = true
	_death_staged = true
	director.player_died()
	_moments.play_death(_player, func() -> void: RunState.flow.player_died(_last_hit_by))


## PlayerBody.died (after its death delay). The death moment already owns
## the route when the hero has a Health; this is the fallback without one.
func _on_player_died() -> void:
	if _finished:
		return
	_finished = true
	director.player_died()
	# Let the death animation read before the run-end fade.
	await get_tree().create_timer(_db.balance_float("rooms", "death_linger_s", 1.2)).timeout
	RunState.flow.player_died(_last_hit_by)


## XP motes arc out of a kill and fly to the HUD's level badge, which fills
## as they land (cosmetic; the XP itself is granted by
## RunFlow.on_enemy_killed). Counts and caps: balance.ui.hud.xp_motes.
func _xp_burst(body: Node2D, xp: int) -> void:
	if xp > 0 and _hud != null and _hud.has_method(&"xp_motes"):
		_hud.call(&"xp_motes", body.get_global_transform_with_canvas().origin + Vector2(0, -16), xp)


## Coins arc out of a kill and fly to the player (cosmetic; the gold itself
## is granted by RunFlow.on_enemy_killed).
func _coin_burst(from: Vector2, gold: int) -> void:
	var rng: RandomNumberGenerator = _streams.cosmetic()
	var fly_s: float = _db.balance_float("rooms", "clear.coin_fly_s", 0.55)
	if gold > 0:
		get_tree().create_timer(0.25 + fly_s).timeout.connect(func() -> void: AudioDirector.play_sfx(&"coins_kill"))
	for i: int in mini(gold, 8):
		var coin := Polygon2D.new()
		coin.polygon = PackedVector2Array([Vector2(-2, -1), Vector2(-1, -2), Vector2(1, -2), Vector2(2, -1), Vector2(2, 1), Vector2(1, 2), Vector2(-1, 2), Vector2(-2, 1)])
		coin.color = RoomPalette.GOLD
		coin.position = from
		coin.z_index = 20
		_world.add_child(coin)
		var burst: Vector2 = from + Vector2(rng.randf_range(-28.0, 28.0), rng.randf_range(-34.0, -12.0))
		var t: Tween = coin.create_tween()
		t.tween_property(coin, "position", burst, 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		t.tween_method(_coin_follow.bind(coin, burst), 0.0, 1.0, fly_s).set_delay(0.05 * i)
		t.tween_callback(coin.queue_free)


func _coin_follow(k: float, coin: Polygon2D, start: Vector2) -> void:
	if is_instance_valid(_player) and is_instance_valid(coin):
		coin.position = start.lerp(_player.global_position + Vector2(0, -24), k * k)


func _debug_args() -> Dictionary:
	var out: Dictionary = {}
	if not OS.is_debug_build():
		return out
	for arg: String in OS.get_cmdline_user_args():
		if not arg.begins_with("--") or not arg.contains("="):
			continue
		var kv: PackedStringArray = arg.trim_prefix("--").split("=", true, 1)
		match kv[0]:
			"room", "kind", "tale", "champion", "moment", "arena-poke":
				out[kv[0]] = kv[1]
			"boss-form":
				out["boss_form"] = kv[1]
			"room-shot":
				out["shot"] = kv[1]
			"readability", "shot-on-tell", "wave":
				out[kv[0].replace("-", "_")] = kv[1]
			"act", "row", "seed", "arena-phase":
				out[kv[0]] = kv[1].to_int()
			"zoom-lock":
				out["zoom_lock"] = kv[1].to_float()
			"spawn-x":
				out["spawn_x"] = kv[1].to_float()
			"room-seconds":
				out["seconds"] = kv[1].to_float()
			"moment-at":
				out["moment_at"] = kv[1].to_float()
	if OS.get_cmdline_user_args().has("--room-autoclear"):
		out["autoclear"] = true
	if OS.get_cmdline_user_args().has("--readability-legacy"):
		out["legacy"] = true
	return out


## Puts [param node] (the hero or an enemy) under the room's character
## light (the scorecard readability lift).
func _mark_figure(node: Node) -> void:
	if _lighting != null and is_instance_valid(node):
		RoomLighting.mark_character(node, _lighting.config().character_mask(), _lighting.config().figures_room_lit or node.is_in_group(&"player"))  # [lane:combat] art round 5: foes only
		if node.is_in_group(&"player"):  # [lane:combat] art round 6: hero capped at Candle, Straw rim
			RoomLighting.cap_hero(node, _gloom_tint(), _lighting.config())  # [lane:combat]


# Art round 6 ([lane:combat]): a hostile tell fades the wave banner at
# once, so the tell's marks never cross a fading banner.
func _hush_banner() -> void:
	if _hud != null and is_instance_valid(_hud) and _hud.has_method(&"_yield_banner"):
		_hud.call(&"_yield_banner")


# Art round 6 ([lane:combat]): the room tint (the Gloom CanvasModulate), white without one.
func _gloom_tint() -> Color:
	for n: Node in find_children("Gloom", "CanvasModulate", true, false):
		return (n as CanvasModulate).color
	return Color.WHITE


## The figure halo behind the hero or an enemy (once per figure; art round
## 4 gives bosses one too, for their 3:1 against the wall).
func _halo_figure(node: Node2D) -> void:
	if _lighting == null or not is_instance_valid(node) or node.has_node(^"FigureHalo"):  # [lane:combat] art round 4: bosses too
		return
	var size := Vector2(24, 48)
	var def: Variant = node.get(&"def")
	if def is Object and (def as Object).get(&"body_size") is Vector2:
		size = (def as Object).get(&"body_size")
	_lighting.add_halo(node, size)


## Debug (evidence captures, boss-arenas.md): --arena-phase=N moves the boss
## into phase N, then --arena-poke=cask|bell|die strikes the first tool as a
## player hit would, and moves the boss under a hanging tool (--arena-miss
## leaves him where he is, so the drop lands in the open).
func _start_debug_arena() -> void:
	if arena == null or not (_args.has("arena-phase") or _args.has("arena-poke")):
		return
	await get_tree().create_timer(3.5).timeout
	var p: int = int(_args.get("arena-phase", 0))
	if p > 1 and arena.has_boss():
		for k: int in range(2, p + 1):
			arena.boss.brain.begin_phase_shift(k, 0.2)
			await get_tree().create_timer(0.3).timeout
	var poke: String = str(_args.get("arena-poke", ""))
	if poke != "" and arena.props.has(poke):
		var prop: Node2D = arena.props[poke][0]
		var info := HitInfo.new()
		info.team = &"player"
		for i: int in (3 if poke == "die" else 1):
			prop.call(&"_on_hit", info)
		if prop.get(&"hang") != null and arena.has_boss() and not OS.get_cmdline_user_args().has("--arena-miss"):
			arena.boss.global_position.x = (prop.get(&"hang") as Vector2).x


## Debug: plays the --moment staged moment --moment-at seconds in.
func _start_debug_moment() -> void:
	if not _args.has("moment") or _moments == null:
		return
	await get_tree().create_timer(float(_args.get("moment_at", 2.0))).timeout
	var at: Vector2 = _player.global_position + Vector2(48, 0)
	for b: Node2D in _alive:
		if is_instance_valid(b):
			at = b.global_position
			break
	match str(_args["moment"]):
		"last_kill":
			_moments.play_last_kill(at, false)
		"boss_kill":
			_moments.play_last_kill(at, true)
		"level_up":
			_moments.play_level_up(_player)
		"death":
			if _player_health != null:
				_player_health.apply(_player_health.hp)


## Debug: saves a screenshot after --room-seconds and quits (QA evidence).
## With --shot-on-tell=<enemy id> the shot is taken instead part way through
## the first tell of that enemy (--room-seconds is then the give-up time);
## with --readability=<json path> the frame is also measured
## ([ReadabilityCapture]) and the numbers written there and printed.
func _start_debug_capture() -> void:
	if not _args.has("shot"):
		return
	if _args.has("shot_on_tell"):
		get_tree().create_timer(float(_args.get("seconds", 12.0))).timeout.connect(_debug_shoot)
		return
	await get_tree().create_timer(float(_args.get("seconds", 2.0))).timeout
	_debug_shoot()


var _debug_shot_taken: bool = false


func _debug_shoot() -> void:
	if _debug_shot_taken:
		return
	_debug_shot_taken = true
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var path: String = str(_args["shot"])
	var err: Error = img.save_png(path)
	print("CombatRoom: screenshot %s -> %s (zoom %.3f, %d fps)" % [path, error_string(err), _camera.zoom.x if _camera != null else 1.0, Engine.get_frames_per_second()])
	if _args.has("readability"):
		_debug_measure(img)
	get_tree().quit()


## Debug: measures the captured frame for the readability evidence.
func _debug_measure(img: Image) -> void:
	var view: Vector2 = get_viewport().get_visible_rect().size
	var xf: Transform2D = Transform2D.IDENTITY.scaled(Vector2.ONE * float(img.get_width()) / view.x) * get_viewport().get_canvas_transform()
	var foes: Array[Dictionary] = []
	for b: Node2D in _alive:
		if is_instance_valid(b):
			var def: Variant = b.get(&"def")
			var size: Vector2 = def.get(&"body_size") if def is Object else Vector2(28, 44)
			var foe: Dictionary = {"id": str(b.get(&"enemy_id")), "pos": b.global_position, "size": size}
			var drawn: Rect2 = ReadabilityCapture.drawn_rect(b)  # [lane:combat] art round 4: the art's own bounds
			if drawn.size.x > 0.0:  # [lane:combat]
				foe["rect"] = drawn  # [lane:combat]
				foe["points"] = ReadabilityCapture.drawn_points(b)  # [lane:combat] its own opaque pixels
			foes.append(foe)
	var m: Dictionary = ReadabilityCapture.measure(img, layout, xf, view, _player.global_position, Vector2(24, 48), foes, ReadabilityCapture.drawn_points(_player))  # [lane:combat] art round 7: the hero by his own pixels
	m["room"] = room_id
	m["act"] = act
	m["zoom"] = snappedf(_camera.zoom.x, 0.001) if _camera != null else 1.0
	print("CombatRoom: readability %s act %d: %s" % [room_id, act, ReadabilityCapture.summary(m)])
	var f: FileAccess = FileAccess.open(str(_args["readability"]), FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(m, "  "))


## Debug: one wave of the listed enemy ids (--wave=cellar_archer,tallow_moth)
## in place of the planned waves.
func _debug_wave(ids: String) -> Array[Dictionary]:
	var spawns: Array = []
	for id: String in ids.split(",", false):
		spawns.append({"enemy_id": id.strip_edges(), "spawn_point": "", "bodies": 1})
	return [{"spawns": spawns}]


## Debug: the floor spawn marker nearest x [param x] (--spawn-x, evidence).
func _debug_marker_near(x: float) -> Dictionary:
	var best: Dictionary = {}
	for m: Dictionary in _built.get("markers", [] as Array[Dictionary]):
		var floor_kind: bool = str(m.get("kind", "")) == "floor"
		var best_floor: bool = not best.is_empty() and str(best.get("kind", "")) == "floor"
		if best_floor and not floor_kind:
			continue
		if best.is_empty() or (floor_kind and not best_floor) or absf(Vector2(m["pos"]).x - x) < absf(Vector2(best["pos"]).x - x):
			best = m
	return best


## Debug: --shot-on-tell watches each spawned body's tells.
func _debug_watch_tell(body: Node2D) -> void:
	if not _args.has("shot_on_tell") or str(body.get(&"enemy_id")) != str(_args["shot_on_tell"]) or not body.has_signal(&"telegraphed"):
		return
	Signal(body, &"telegraphed").connect(func(_b: Node, _a: Variant, tell_s: float) -> void:
		get_tree().create_timer(tell_s * 0.6, false).timeout.connect(_debug_shoot))
