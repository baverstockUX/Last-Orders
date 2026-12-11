class_name PlayerBody
extends CharacterBody2D
## The Newcomer (player-controller.md, combat.md, architecture 8.1). A thin
## view: [PlayerMotor] owns movement and the state machine, [AttackRunner]
## the swing phases, [DamageCalc] the maths, [D20] the rolls, [SpellCaster]
## mana and spells, [CombatClock] hit-stop, [HitFeedback] the stop and shake
## requests. This node wires them to physics, hitboxes, art and the run.
##
## CONTRACT: [member health], [member mana], signals [signal died],
## [signal hp_changed], [signal mana_changed] and [method setup]. Origin at the feet.
##
## Usage (a room composition root):
## [codeblock]
## var player: PlayerBody = preload("res://src/gameplay/player/player.tscn").instantiate()
## add_child(player)
## player.setup(RunState.data, GameData.db, Rng.streams, RunState.flow.combat_mods())
## player.died.connect(func() -> void: RunState.flow.player_died())
## [/codeblock]

## Emitted [code]death_delay[/code] seconds after HP reached 0 (R12).
signal died
signal hp_changed(hp: int, max_hp: int)
signal mana_changed(mana: int, max_mana: int)
## Touched the floor after airtime; [param fall_px] is the drop height.
signal landed(fall_px: float)
signal jumped(double: bool)
signal dashed(air: bool)
## A swing started ([param move_id] e.g. &"light_2", &"heavy").
signal attacked(move_id: StringName)
## A spell completed and spent its mana.
signal spell_cast(spell_id: String)
## Motor state changed; [param state] is [method PlayerMotor.state_name].
signal state_changed(state: StringName)
## Ward absorb left (0 when it breaks or expires).
signal ward_changed(absorb_left: int)
## One of our hits landed on [param target] (relics, tutorials, stats).
signal hit_dealt(target: Hurtbox, info: HitInfo)

const ENTITY_ID: String = "newcomer"

## Health (CONTRACT). Built by [method setup].
var health: Health = null
## Current mana (CONTRACT).
var mana: int:
	get:
		return caster.mana if caster != null else 0
# The SpriteLibrary sheet the visual was last built from.
var _look: String = ""
## Hub mode (player-controller.md R13b): attack, heavy, cast and dash ignored.
var hub_mode: bool = false:
	set(value):
		hub_mode = value
		if motor != null:
			motor.hub_mode = value
## False stops reading the InputMap (cutscenes, debug autoplay).
var input_enabled: bool = true
## Debug and autoplay: when set, read instead of the InputMap.
var scripted_input: PlayerInputFrame = null
## Shows damage numbers over hits (hud-and-menus.md setting, off by default).
var show_damage_numbers: bool = false

var run: RunData = null
var db: GameDb = null
var streams: RngStreams = null
var mods: Dictionary = {}
var params: PlayerParams = null
var motor: PlayerMotor = null
var runner: AttackRunner = null
var calc: DamageCalc = null
var d20: D20 = null
## The dice tray (d20-resolution.md R14): the next attack die, face up. Null
## in the tavern, without a running run seed, or with balance.d20.tray off.
var dice_tray: DiceTray = null  # [lane:dice-tray]
var clock: CombatClock = null
var feedback: HitFeedback = null
var caster: SpellCaster = null
var weapon: Dictionary = {}
var weapon_traits: Dictionary = {}
## The relic and perk hook receiver; defaults to [code]RunState.flow[/code].
var flow: RunFlow = null
## Signal hub for hit-stop, shake and roll presentation; defaults to [code]Bus[/code].
var bus: Object = null
## [code]func(key: String, fallback: Variant) -> Variant[/code] settings reader.
var settings_lookup: Callable = Callable()
## [code]func(cue: StringName) -> void[/code]; defaults to AudioDirector.play_sfx.
var sfx: Callable = Callable()

var ward_left: int = 0
var ward_time: float = 0.0
## Last floor position held for pit_safe_hold_s (pit respawn).
var last_safe_position: Vector2 = Vector2.ZERO

var frame := PlayerInputFrame.new()
## Collision layers of this tick's floor contacts (reused, no per-tick allocation).
var _floor_layers := PackedInt32Array()
var _swing_info: HitInfo = null
var _swing_presented: bool = false
## swing_id of the last swing whose crit refunded dash cooldown (Rapier).
var _refund_swing: int = -1
var _pending_death: bool = false
var _safe_t: float = 0.0
var _air_top_y: float = 0.0
var _was_on_floor: bool = true
## Footsteps: run distance per step sound (balance.audio.footsteps.stride_px)
## and the distance left to the next one.
var _step_px: float = 96.0
var _step_left: float = 0.0
var _blink_t: float = 0.0
var _ghost_t: float = 0.0
var _wired: bool = false
## Swing trail of the current move (a child, so it travels with a lunge).
var trail: SwingTrailFx = null
## Screen-edge hurt and low-health vignette (not in the hub).
var vignette: HurtVignette = null
var _squash_cfg: Dictionary = {}
var _trail_cfg: Dictionary = {}
var _punch_cfg: Dictionary = {}
## Downward speed going into the last move (the landing squash scales by it).
var _fall_speed: float = 0.0
var _debug_fx: Dictionary = {}
var _debug_t: float = 0.0
var _setup_done: bool = false

@onready var visual: PlayerAnimator = $Visual
@onready var body_shape: CollisionShape2D = $Body
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var attack_pivot: Node2D = $AttackPivot
@onready var hitbox: Hitbox = $AttackPivot/Hitbox
@onready var hit_front: CollisionShape2D = $AttackPivot/Hitbox/Front
@onready var hit_back: CollisionShape2D = $AttackPivot/Hitbox/Back
@onready var nova: Hitbox = $Nova
@onready var interact_sensor: Area2D = $InteractSensor
@onready var fx: CombatFx = $Fx


func _ready() -> void:
	collision_layer = PhysicsLayers.PLAYER_BODY
	collision_mask = PhysicsLayers.WORLD_SOLID | PhysicsLayers.WORLD_ONEWAY
	hurtbox.collision_layer = PhysicsLayers.PLAYER_HURTBOX
	hurtbox.collision_mask = 0
	hurtbox.monitoring = false
	hurtbox.team = &"player"
	hitbox.collision_layer = PhysicsLayers.PLAYER_HITBOX
	hitbox.collision_mask = PhysicsLayers.ENEMY_HURTBOX | PhysicsLayers.ENEMY_HITBOX
	hitbox.cuts_projectiles = true
	nova.collision_layer = PhysicsLayers.PLAYER_HITBOX
	nova.collision_mask = PhysicsLayers.ENEMY_HURTBOX
	interact_sensor.collision_layer = 0
	interact_sensor.collision_mask = PhysicsLayers.INTERACTABLE | PhysicsLayers.PICKUP | PhysicsLayers.CAMERA_ZONE
	hurtbox.hurt.connect(_on_hurt)
	hitbox.landed.connect(_on_hit_landed)
	hitbox.projectile_cut.connect(_on_projectile_cut)
	nova.landed.connect(_on_hit_landed)
	if bus == null:
		bus = Bus
	if flow == null:
		flow = RunState.flow
	if not settings_lookup.is_valid():
		settings_lookup = func(key: String, fallback: Variant) -> Variant: return Profile.data.get_setting(key, fallback)
	if not sfx.is_valid():
		sfx = func(cue: StringName) -> void: AudioDirector.play_sfx(cue)
	fx.rng = Rng.streams.cosmetic() if Rng.streams != null else null
	visual.build(ENTITY_ID)
	_look = ENTITY_ID
	_wired = true
	if _setup_done:
		_apply_setup()
	if not Bus.data_reloaded.is_connected(_on_data_reloaded):
		Bus.data_reloaded.connect(_on_data_reloaded)
	if not Bus.settings_changed.is_connected(_on_settings_changed):
		Bus.settings_changed.connect(_on_settings_changed)
	if OS.is_debug_build():
		_parse_debug_fx()


func _exit_tree() -> void:
	# Room exit: the vignette and the heartbeat stop at once.
	if vignette != null:
		vignette.clear()
	if clock != null:
		clock.unbind(bus)


## CONTRACT: builds every system from the run, data, streams and the run's
## combat mods ([code]RunState.flow.combat_mods()[/code]). Safe before or
## after the node enters the tree.
func setup(p_run: RunData, p_db: GameDb, p_streams: RngStreams, p_mods: Dictionary) -> void:
	run = p_run if p_run != null else RunData.new()
	db = p_db
	streams = p_streams
	mods = p_mods.duplicate(true)
	_setup_done = true
	if _wired:
		_apply_setup()


## Replaces the combat mods mid-room (level up, relic gained) and recomputes
## max HP, mana, dash and crit numbers.
func refresh_mods(p_mods: Dictionary) -> void:
	mods = p_mods.duplicate(true)
	if motor == null:
		return
	_apply_stats()
	caster.configure(caster.spell_id, mods, weapon)
	var max_hp: int = _max_hp()
	if max_hp != health.max_hp:
		health.set_max(max_hp)


## Equips [param weapon_id] at [param tier] (swap or forge); cancels any swing.
func equip_weapon(weapon_id: String, tier: int = 0) -> void:
	run.weapon_id = weapon_id
	run.weapon_tier = tier
	_load_weapon()
	caster.configure(caster.spell_id, mods, weapon)


## Equips the spell [param spell_id] ("" clears the slot).
func equip_spell(spell_id: String) -> void:
	run.spell_id = spell_id
	caster.configure(spell_id, mods, weapon)


## Locks or unlocks control without pausing the tree (R13).
func set_locked(value: bool) -> void:
	if motor != null:
		motor.set_locked(value)
		frame.clear()
		motor.clear_buffers()


## Pit fall (player-controller.md edge case): 10% max HP (can kill), respawn
## at the last floor position held 0.5 s, 0.8 s invulnerable.
func fall_out() -> void:
	if motor == null or health.is_dead():
		return
	var dmg: int = maxi(1, roundi(health.max_hp * params.pit_damage_pct))
	global_position = last_safe_position
	velocity = Vector2.ZERO
	motor.velocity = Vector2.ZERO
	motor.grant_invuln(params.pit_invuln)
	_apply_damage_to_hp(dmg, null)


## True while hits are ignored.
func is_invulnerable() -> bool:
	return motor != null and motor.is_invulnerable()


## Current facing, +1 right or -1 left.
func facing() -> int:
	return motor.facing if motor != null else 1


# The class's sprite sheet (veterans-and-classes.md rule 8), from the run's
# saved class so a resumed run keeps it; falls back to the Newcomer's sheet
# while the class's art is missing (PlayerClasses.sprite_entity).
func _apply_look() -> void:
	# Debug scenes with no run (--route=combat_room --class=hedge_witch) wear
	# the class's whole kit, for screenshots.
	if run.run_id == 0 and run.class_id.is_empty() and not PlayerClasses.debug_class_id().is_empty():
		if run.max_hp <= 0:
			run.max_hp = params.base_max_hp
			run.hp = run.max_hp
		PlayerClasses.new(db, null).apply(run, PlayerClasses.debug_class_id())
	_rebuild_look()


# Rebuilds the figure when the class sheet or the weapon in hand changes, so
# a forged or found weapon shows its own in-hand attack strips (weapons with
# no strips for this sheet keep the sheet's base strips).
func _rebuild_look() -> void:
	var entity: String = PlayerClasses.sprite_entity(db, run.class_id)
	var wid: String = String(weapon.get("id", "")) if not weapon.is_empty() else ""
	if not SpriteLibrary.has_weapon_variant(entity, wid):
		wid = ""
	var look: String = entity + ("@" + wid if wid != "" else "")
	if look != _look:
		visual.build(entity, false, wid)
		_look = look


func _apply_setup() -> void:
	params = PlayerParams.from_db(db)
	_step_px = maxf(4.0, db.balance_float("audio", "footsteps.stride_px", 96.0))
	for line: String in params.check() + PlayerParams.check_raw(db.balance("player")):
		push_error(line)
	calc = DamageCalc.new(db)
	if clock != null:
		clock.unbind(bus)
	clock = CombatClock.new(db.balance_float("combat", "stop_cap", 0.30))
	clock.bind(bus)
	hitbox.clock = clock
	nova.clock = clock
	d20 = D20.new(streams)
	d20.configure(db.balance("d20"))
	d20.use_pity_store(run.pity)
	_bind_dice_tray()  # [lane:dice-tray]
	runner = AttackRunner.new()
	motor = PlayerMotor.new(params, runner)
	motor.hub_mode = hub_mode
	motor.state_changed.connect(_on_state_changed)
	feedback = HitFeedback.new(db, bus, settings_lookup)
	caster = SpellCaster.new(db, calc)
	caster.mana_changed.connect(_on_mana_changed)
	caster.fizzled.connect(func(_id: String) -> void: _play(&"spell_fizzle"))
	fx.cfg = db.balance_value("combat", "fx", {})
	_setup_motion_fx()
	read_damage_numbers()
	_apply_look()
	_load_weapon()
	_apply_stats()
	var max_hp: int = _max_hp()
	# A run whose hp was never set (fresh run, debug scene) starts full.
	var fresh: bool = run.hp <= 0
	health = Health.new(max_hp, max_hp if fresh else run.hp)
	health.changed.connect(_on_health_changed)
	health.died.connect(_on_health_died)
	caster.mana = run.mana
	caster.configure(run.spell_id, mods, weapon)
	if fresh:
		caster.mana = caster.max_mana
	_sync_shapes()
	floor_snap_length = params.floor_snap_px
	last_safe_position = global_position
	hp_changed.emit(health.hp, health.max_hp)
	mana_changed.emit(caster.mana, caster.max_mana)
	_sync_low_health()


func _max_hp() -> int:
	var base: int = run.max_hp if run.max_hp > 0 else params.base_max_hp
	return maxi(1, base + int(mods.get("max_hp_bonus", 0)))


func _load_weapon() -> void:
	var id: String = run.weapon_id
	if id == "" or not db.has_entry(&"weapons", id):
		id = ""
		for w: Dictionary in db.pool(&"weapons"):
			if bool(w.get("starting", false)):
				id = String(w["id"])
				break
	weapon = db.weapon(id) if id != "" else {}
	weapon_traits = db.balance_value("combat", "weapon_traits." + id, {}) if id != "" else {}
	runner.load_weapon(weapon, weapon_traits)
	if _wired:
		_rebuild_look()
	_swing_info = null
	if hitbox != null:
		hitbox.deactivate()
	motor.run_speed = float(weapon_traits.get("run_speed", params.run_speed))


func _apply_stats() -> void:
	params.apply_stats(calc.stat_mod(mods, &"finesse"), int(mods.get("light_feet", 0)), float(mods.get("dash_speed_bonus", 0.0)))


func _sync_shapes() -> void:
	var cap := CapsuleShape2D.new()
	cap.radius = params.body_size.x / 2.0
	cap.height = params.body_size.y
	body_shape.shape = cap
	body_shape.position = Vector2(0, -params.body_size.y / 2.0)
	var hurt_rect := RectangleShape2D.new()
	hurt_rect.size = params.body_size
	var hs: CollisionShape2D = hurtbox.get_node(^"Shape") as CollisionShape2D
	hs.shape = hurt_rect
	hs.position = Vector2(0, -params.body_size.y / 2.0)


# ---------------------------------------------------------------- tick

func _physics_process(delta: float) -> void:
	if motor == null:
		return
	if scripted_input != null:
		_copy_scripted()
	elif input_enabled:
		frame.read_actions()
	var dt: float = clock.advance(delta)
	var frozen: bool = clock.is_stopped()
	_tick_ward(dt)
	caster.regen(dt)
	_tick_low_health(delta)
	if frozen:
		hurtbox.invulnerable = motor.is_invulnerable()
		visual.update_visual(motor, runner, delta, true, false)
		return
	if _pending_death:
		_pending_death = false
		motor.die()
	motor.cast_available = caster.can_cast()
	motor.cast_time = caster.cast_time()
	if frame.cast_pressed and caster.has_spell() and not caster.can_cast() and not hub_mode:
		_play(&"spell_fizzle")
	if frame.luck_pressed:  # [lane:dice-tray]
		push_luck()
	var on_floor: bool = is_on_floor()
	var ev: int = motor.step(frame, on_floor, on_floor and _standing_on_one_way(), dt)
	frame.consume()
	_handle_events(ev)
	velocity = motor.move_velocity
	_fall_speed = maxf(velocity.y, 0.0)
	move_and_slide()
	motor.absorb_collision(velocity)
	_after_move(dt)
	hurtbox.invulnerable = motor.is_invulnerable()
	attack_pivot.scale.x = float(motor.facing)
	_update_blink(dt)
	visual.update_visual(motor, runner, delta, false, _blink_hidden())
	_spawn_dash_ghosts(dt)
	trail.advance(dt)
	_sync_run()


func _copy_scripted() -> void:
	var s: PlayerInputFrame = scripted_input
	frame.move_x = s.move_x
	frame.down = s.down
	frame.down_strength = s.down_strength
	frame.jump_held = s.jump_held
	frame.jump_pressed = frame.jump_pressed or s.jump_pressed
	frame.jump_released = frame.jump_released or s.jump_released
	frame.attack_pressed = frame.attack_pressed or s.attack_pressed
	frame.heavy_pressed = frame.heavy_pressed or s.heavy_pressed
	frame.dash_pressed = frame.dash_pressed or s.dash_pressed
	frame.cast_pressed = frame.cast_pressed or s.cast_pressed
	frame.drop_pressed = frame.drop_pressed or s.drop_pressed
	frame.luck_pressed = frame.luck_pressed or s.luck_pressed  # [lane:dice-tray]
	s.consume()


func _handle_events(ev: int) -> void:
	if ev == 0:
		return
	if ev & PlayerMotor.EV_DROP_STARTED:
		set_collision_mask_value(PhysicsLayers.BIT_WORLD_ONEWAY, false)
		position.y += params.drop_nudge_px
	if ev & PlayerMotor.EV_DROP_ENDED:
		set_collision_mask_value(PhysicsLayers.BIT_WORLD_ONEWAY, true)
	if ev & PlayerMotor.EV_JUMPED:
		jumped.emit(false)
		_squash(&"jump")
		fx.dust(global_position, -motor.facing)
		_play(&"player_jump")
	if ev & PlayerMotor.EV_DOUBLE_JUMPED:
		jumped.emit(true)
		visual.restart()
		_squash(&"double_jump")
		fx.puff(global_position + Vector2(0, -4), CombatPalette.CANDLE * Color(1, 1, 1, 0.5), 14.0)
		fx.ring(global_position + Vector2(0, -2), 18.0, CombatPalette.BONE, 0.25)
		_play(&"player_double_jump")
	if ev & (PlayerMotor.EV_ROLLED | PlayerMotor.EV_AIR_DASHED):
		var air: bool = (ev & PlayerMotor.EV_AIR_DASHED) != 0
		dashed.emit(air)
		hitbox.deactivate()
		_swing_info = null
		trail.clear()
		_squash(&"dash")
		fx.dust(global_position + Vector2(-motor.facing * 12, 0), motor.facing)
		_ghost_t = 0.0
		_play(&"player_air_dash" if air else &"player_roll")
	if ev & (PlayerMotor.EV_ATTACK_RECOVERY | PlayerMotor.EV_ATTACK_ENDED):
		if not runner.is_active():
			hitbox.deactivate()
	if ev & PlayerMotor.EV_ATTACK_STARTED:
		_prepare_swing()
	if ev & PlayerMotor.EV_ATTACK_ACTIVE:
		_begin_swing()
	if ev & PlayerMotor.EV_CAST_STARTED:
		_play(&"cast_start")
		fx.puff(global_position + Vector2(motor.facing * 14, -30), CombatPalette.ARCANE_LIGHT * Color(1, 1, 1, 0.6), 8.0, 0.25)
	if ev & PlayerMotor.EV_CAST_DONE:
		_fire_spell()
	if ev & PlayerMotor.EV_DIED:
		_play(_class_cue("player_death"))
		died.emit()


func _after_move(dt: float) -> void:
	var on_floor: bool = is_on_floor()
	if on_floor:
		if not _was_on_floor:
			var fall_px: float = global_position.y - _air_top_y
			landed.emit(fall_px)
			_squash_landing(_fall_speed)
			if fall_px > params.landing_dust_fall_px:
				fx.dust(global_position, 0)
				_play(&"player_land")
			_step_left = _step_px * 0.5
		_tick_steps(dt)
		_safe_t += dt
		if _safe_t >= params.pit_safe_hold_s:
			last_safe_position = global_position
	else:
		if _was_on_floor:
			_air_top_y = global_position.y
		_air_top_y = minf(_air_top_y, global_position.y)
		_safe_t = 0.0
	_was_on_floor = on_floor


## Plays a footstep every [member _step_px] of running on the floor, and
## with it a small roll of dust behind the heel when
## balance.combat.fx.painted.run_dust is on (painted effects only).
func _tick_steps(dt: float) -> void:
	if motor.state != PlayerMotor.State.RUN:
		_step_left = minf(_step_left, _step_px * 0.25)
		return
	_step_left -= absf(velocity.x) * dt
	if _step_left <= 0.0:
		_step_left += _step_px
		_play(&"player_step")
		if PaintedFx.run_dust(PaintedFx.block(fx.cfg, PaintedFx.debug_style())):
			fx.step_dust(global_position, motor.facing)


## True when the feet rest on one-way platforms only (player-controller.md
## R6): every floor contact of the last move is a plank, and no solid tile
## lies just under any part of the feet. The slide reports only what it
## touched, so where a plank meets stone at the same height the probe is what
## keeps solid floor from ever giving way.
func _standing_on_one_way() -> bool:
	_floor_layers.clear()
	for i: int in get_slide_collision_count():
		var c: KinematicCollision2D = get_slide_collision(i)
		if c.get_normal().y < -0.5:
			_floor_layers.append(PhysicsServer2D.body_get_collision_layer(c.get_collider_rid()))
	if not DropThrough.floor_is_one_way(_floor_layers):
		return false
	return not _solid_under_feet()


## True when moving down by the drop nudge (plus a pixel) would touch solid
## floor, one-way platforms ignored.
func _solid_under_feet() -> bool:
	var mask: int = collision_mask
	collision_mask = PhysicsLayers.WORLD_SOLID
	var hit: bool = test_move(global_transform, Vector2(0.0, params.drop_nudge_px + 1.0))
	collision_mask = mask
	return hit


func _update_blink(dt: float) -> void:
	if motor.invuln > 0.0 and motor.state != PlayerMotor.State.DEAD:
		_blink_t += dt
	else:
		_blink_t = 0.0


func _blink_hidden() -> bool:
	# R11: hidden every other 60 ms while invulnerable, except while rolling.
	if motor.invuln <= 0.0 or motor.rolling or motor.state == PlayerMotor.State.AIR_DASH or motor.state == PlayerMotor.State.DEAD:
		return false
	return int(_blink_t / maxf(params.hurt_blink_s, 0.001)) % 2 == 1


func _spawn_dash_ghosts(dt: float) -> void:
	if motor.state != PlayerMotor.State.ROLL and motor.state != PlayerMotor.State.AIR_DASH:
		return
	_ghost_t -= dt
	if _ghost_t > 0.0:
		return
	_ghost_t = float(fx.cfg.get("ghost_interval_s", 0.035))
	var tint: Color = CombatPalette.FROST if motor.state == PlayerMotor.State.AIR_DASH else CombatPalette.STRAW
	tint.a = 0.55
	fx.ghost(visual.current_texture(), global_position, visual.sprite_offset(), motor.facing < 0, tint, 0.16)


func _sync_run() -> void:
	if run == null:
		return
	run.hp = health.hp
	run.mana = caster.mana


# ---------------------------------------------------------------- swings

func _prepare_swing() -> void:
	var m: AttackMove = runner.move
	if m == null:
		return
	var front := RectangleShape2D.new()
	front.size = m.size
	hit_front.shape = front
	hit_front.position = m.offset
	hit_back.disabled = not m.both_sides
	if m.both_sides:
		var back := RectangleShape2D.new()
		back.size = m.size
		hit_back.shape = back
		hit_back.position = Vector2(-m.offset.x, m.offset.y)
	attacked.emit(m.id)
	if m.is_heavy:
		# Coil for the whole wind-up, then spring out on the first active frame.
		_squash(&"heavy_windup", m.startup)
	_play(StringName("swing_" + runner.weapon_id))


## R4: one d20 per swing, rolled on the first active frame; the HitInfo is
## built once and applies to every target the swing hits.
func _begin_swing() -> void:
	var m: AttackMove = runner.move
	if m == null:
		return
	var widening: int = int(weapon.get("crit_range_bonus", 0))
	var roll_out_window: float = float(weapon_traits.get("roll_out_window_s", -1.0))
	if roll_out_window >= 0.0 and not m.is_heavy and motor.since_roll_end <= roll_out_window + m.startup:
		widening += int(weapon_traits.get("roll_out_crit_bonus", 0))
	var attack_mods: Dictionary = RollModifiers.attack_mods(mods, widening, db.balance("d20"))
	var roll: RollResult = d20.roll_attack(attack_mods)
	var adj: Dictionary = _notify(&"on_attack_roll", {"natural": roll.natural, "crit": roll.is_crit, "fumble": roll.is_fumble, "move_id": m.id, "weapon_id": runner.weapon_id, "roll": roll})
	roll = _relic_reroll(roll, adj, attack_mods)  # [lane:dice-tray]
	roll = BuildRuntime.resolve_swing(self, roll, adj)  # [lane:builds]
	_on_fumble_rolled(roll, m.id)  # [lane:dice-tray]
	var info := HitInfo.new()
	info.source = self
	info.team = &"player"
	info.roll = roll
	info.is_crit = roll.is_crit
	FumbleRules.mark_hit(info, roll, db.balance("d20"))  # [lane:dice-tray]
	info.move_id = m.id
	info.swing_id = runner.swing_id
	var s: float = calc.stat_scale(weapon.get("scaling", {}), calc.stat_mod(mods, &"might"), calc.stat_mod(mods, &"finesse"), calc.stat_mod(mods, &"wits"), m.is_heavy)
	var p: float = calc.bonus_pct(mods, float(adj.get("damage_pct", 0.0)))
	info.raw_damage = calc.outgoing_raw(m.damage, s, p, run.weapon_tier, calc.roll_factor(roll, mods))
	info.damage = calc.clamp_damage(info.raw_damage)
	info.knockback = calc.knockback(m.knock, roll, motor.facing)
	info.can_stagger = not info.is_fumble  # [lane:dice-tray] a glance still flinches by poise
	info.poise_damage = DamageCalc.poise_through(calc.poise_points(m.damage, m.is_heavy, roll), float(weapon_traits.get("poise_threshold_mult", 1.0)))
	info.hit_stop_s = m.hit_stop
	info.shake = m.shake
	info.stagger_base = db.balance_float("combat", "stagger_base", 0.22)
	info.stagger_per_knock = db.balance_float("combat", "stagger_per_knock", 2800.0)
	info.tags = [&"melee", &"heavy" if m.is_heavy else &"light", StringName(runner.weapon_id)]
	if m.is_pogo:
		info.tags.append(&"pogo")
	# Butcher's Cleaver: every chop_every-th hit on one enemy deals more (EnemyBody counts).
	if int(weapon_traits.get("chop_every", 0)) > 0:
		info.tags.append(&"chop")
		info.set_meta(&"chop_every", int(weapon_traits["chop_every"]))
		info.set_meta(&"chop_bonus_pct", float(weapon_traits.get("chop_bonus_pct", 0.0)))
	_swing_info = info
	_swing_presented = false
	hitbox.activate(info, m.active + 1.0 / float(Engine.physics_ticks_per_second))
	if m.is_heavy:
		_squash(&"heavy_release")
	trail.start(m, motor.facing, SwingTrail.colour(_trail_cfg, runner.weapon_id, info.is_crit),
		SwingTrail.thickness(_trail_cfg, runner.weapon_id, m.is_finisher), float(fx.cfg.get("swing_trail_s", 0.12)))


func _on_hit_landed(target: Hurtbox, info: HitInfo) -> void:
	var at: Vector2 = _impact_point(target)
	_land_feedback(target, info, at)
	if info.has_tag(&"pogo") and not info.is_fumble:
		motor.pogo_bounce(float(weapon_traits.get("pogo_bounce_velocity", params.double_jump_velocity)), bool(weapon_traits.get("pogo_refreshes_double_jump", true)))
	if info.has_tag(&"melee"):
		var per_hit: int = int(weapon_traits.get("mana_per_hit", 0))
		if per_hit > 0:
			caster.add_mana(per_hit)
		# Rapier: a crit refunds part of the dash cooldown, once per swing.
		var refund: float = float(weapon_traits.get("crit_dash_refund_pct", 0.0))
		if refund > 0.0 and info.is_crit and info.swing_id != _refund_swing:
			_refund_swing = info.swing_id
			motor.dash_cooldown = maxf(0.0, motor.dash_cooldown - refund * params.effective_dash_cooldown())


## A kill by anyone in the room: the Hedgecraft run modifier kill_mana
## restores that much mana (veterans-and-classes.md rule 8). Called by the room.
func on_enemy_killed() -> void:
	var amount: int = int(mods.get("kill_mana", 0))
	if amount > 0 and caster != null and health != null and not health.is_dead():
		caster.add_mana(amount)
	if health != null and not health.is_dead(): BuildRuntime.apply(self, _notify(&"on_kill", {}))  # [lane:builds]


func _land_feedback(target: Hurtbox, info: HitInfo, at: Vector2) -> void:
	feedback.on_outgoing(info)
	if feedback.wants_zoom_punch(info):
		_zoom_punch()
	var dir: int = 1 if at.x >= global_position.x else -1
	var buffed: bool = float(mods.get("damage_pct", 0.0)) > 0.0 or float(mods.get("damage_mult", 1.0)) > 1.0
	fx.spark(at, HitFeedback.spark_style(info, buffed), dir)
	if show_damage_numbers:
		fx.number(at + Vector2(dir * 10, -8), info.damage_for(1.0), info.is_crit, info.is_fumble or info.is_glance)  # [lane:dice-tray]
	if info.roll != null and not _swing_presented_for(info):
		_present_roll(info.roll, at)
	_play(&"crit_ring" if info.is_crit else (&"fumble_clunk" if (info.is_fumble or info.is_glance) else StringName("hit_" + runner.weapon_id)))  # [lane:dice-tray]
	var ctx: Dictionary = {"target": target.owner if target.owner != null else target.get_parent(), "damage": info.damage, "crit": info.is_crit,
		"fumble": info.is_fumble or info.is_glance, "move_id": info.move_id, "weapon_id": runner.weapon_id, "element": info.element}
	_apply_adjustments(_notify(&"on_hit", ctx))
	if info.is_crit:
		var crit_adj: Dictionary = _notify(&"on_crit", ctx)
		_apply_adjustments(crit_adj)
		if crit_adj.get("arc") is Dictionary and not info.has_tag(BuildRuntime.ARC_TAG): BuildRuntime.apply_arc(self, crit_adj["arc"])  # [lane:builds]
	PowerReadout.on_player_hit(self, target, info)  # [lane:builds]
	hit_dealt.emit(target, info)


func _swing_presented_for(info: HitInfo) -> bool:
	if info == _swing_info:
		if _swing_presented:
			return true
		_swing_presented = true
	return false


func _present_roll(roll: RollResult, at: Vector2) -> void:
	if not (roll.is_crit or roll.is_fumble):
		return
	if bus != null:
		bus.emit_signal(&"roll_presented", roll)
	if bool(fx.cfg.get("world_roll_text", true)):
		var text: String = HitFeedback.roll_text(roll, FumbleRules.glance_text(db.balance("d20")) if FumbleRules.is_glance(roll, db.balance("d20")) else "")  # [lane:dice-tray]
		if roll.is_crit:
			fx.word(at + Vector2(0, -40), text, CombatPalette.GOLD, 1)
		else:
			fx.word(at + Vector2(0, -36), text, CombatPalette.PEWTER, 1)


func _on_projectile_cut(projectile: Area2D) -> void:
	fx.spark(projectile.global_position, HitFeedback.STYLE_BUFFED, motor.facing)
	_play(&"arrow_tink")


## Centre of the overlap between the swing and the target's hurtbox, so the
## spark lands where the blade meets the body.
func _impact_point(target: Hurtbox) -> Vector2:
	var centre: Vector2 = _hurtbox_centre(target)
	var target_rect: Rect2 = _shape_rect(target)
	var swing_rect: Rect2 = _shape_rect_of(hit_front)
	if target_rect.has_area() and swing_rect.has_area() and target_rect.intersects(swing_rect):
		return target_rect.intersection(swing_rect).get_center().round()
	return centre


func _shape_rect(area: Area2D) -> Rect2:
	for c: Node in area.get_children():
		if c is CollisionShape2D:
			return _shape_rect_of(c as CollisionShape2D)
	return Rect2()


func _shape_rect_of(cs: CollisionShape2D) -> Rect2:
	var rect_shape: RectangleShape2D = cs.shape as RectangleShape2D
	if rect_shape == null:
		return Rect2()
	var size: Vector2 = rect_shape.size * cs.global_scale.abs()
	return Rect2(cs.global_position - size / 2.0, size)


func _hurtbox_centre(target: Hurtbox) -> Vector2:
	for c: Node in target.get_children():
		if c is CollisionShape2D:
			return (c as CollisionShape2D).global_position
	return target.global_position


# ---------------------------------------------------------------- spells

func _fire_spell() -> void:
	if not caster.spend():
		return
	var e: Dictionary = caster.effect()
	var chest := global_position + Vector2(0, -params.body_size.y * 0.6)
	match caster.kind():
		SpellCaster.KIND_PROJECTILE:
			var roll: RollResult = d20.roll_attack(RollModifiers.attack_mods(mods, 0, db.balance("d20")))
			_on_fumble_rolled(roll, StringName(caster.spell_id))  # [lane:dice-tray]
			var info: HitInfo = caster.build_hit(roll, motor.facing, self)
			info.hit_stop_s = db.balance_float("combat", "spell_hit_stop_s", 0.06)
			info.shake = db.balance_float("combat", "spell_shake", 2.0)
			var bolt: SpellProjectile = SpellProjectile.create(info, Vector2(motor.facing * float(e.get("speed", 600.0)), 0.0), float(e.get("radius", 16.0)), float(e.get("life_s", 1.5)))
			bolt.clock = clock
			bolt.global_position = chest + Vector2(motor.facing * 18, 0)
			bolt.sweep_from = chest
			bolt.hit_landed.connect(func(t: Hurtbox, i: HitInfo, at: Vector2) -> void: _land_feedback(t, i, at))
			bolt.expired.connect(func(at: Vector2) -> void: fx.puff(at, CombatPalette.FLAME * Color(1, 1, 1, 0.7), 10.0))
			var host: Node = get_parent() if get_parent() != null else self
			host.add_child(bolt)
		SpellCaster.KIND_NOVA:
			var nroll: RollResult = d20.roll_attack(RollModifiers.attack_mods(mods, 0, db.balance("d20")))
			_on_fumble_rolled(nroll, StringName(caster.spell_id))  # [lane:dice-tray]
			var ninfo: HitInfo = caster.build_hit(nroll, motor.facing, self)
			var circle := CircleShape2D.new()
			circle.radius = float(e.get("radius", 112.0))
			(nova.get_node(^"Shape") as CollisionShape2D).shape = circle
			nova.activate(ninfo, 0.1)
			fx.ring(global_position + Vector2(0, -params.body_size.y / 2.0), circle.radius, CombatPalette.ICE, 0.4, CombatPalette.FROST)
			fx.burst(global_position + Vector2(0, -24), 14, [CombatPalette.ICE, CombatPalette.FROST, CombatPalette.DAMP], 260.0)
			feedback.request(db.balance_float("combat", "nova_stop_s", 0.05), db.balance_float("combat", "nova_shake", 3.0))
		SpellCaster.KIND_WARD:
			ward_left = caster.ward_absorb()
			ward_time = float(e.get("duration_s", 5.0))
			ward_changed.emit(ward_left)
			fx.ring(global_position + Vector2(0, -24), 30.0, CombatPalette.HONEY, 0.35, CombatPalette.STRAW)
		SpellCaster.KIND_BLINK:
			_blink(float(e.get("distance", 160.0)), float(e.get("invuln_s", 0.15)))
	spell_cast.emit(caster.spell_id)
	BuildRuntime.apply(self, _notify(&"on_cast", {"spell_id": caster.spell_id}))  # [lane:builds]
	_play(StringName("cast_" + caster.spell_id))


func _blink(distance: float, invuln_s: float) -> void:
	var dir: float = signf(frame.move_x) if frame.move_x != 0.0 else float(motor.facing)
	var from: Vector2 = global_position
	var offset := Vector2(dir * distance, 0.0)
	var col: KinematicCollision2D = move_and_collide(offset, true)
	if col != null:
		offset = col.get_travel()
	fx.ghost(visual.current_texture(), from, visual.sprite_offset(), motor.facing < 0, CombatPalette.ARCANE, 0.3)
	fx.puff(from + Vector2(0, -24), CombatPalette.ARCANE * Color(1, 1, 1, 0.7), 16.0)
	global_position += offset
	fx.puff(global_position + Vector2(0, -24), CombatPalette.ARCANE_LIGHT * Color(1, 1, 1, 0.7), 12.0)
	motor.grant_invuln(invuln_s)


func _tick_ward(dt: float) -> void:
	if ward_left <= 0:
		return
	ward_time -= dt
	if ward_time <= 0.0:
		ward_left = 0
		ward_changed.emit(0)


# ---------------------------------------------------------------- damage in

func _on_hurt(info: HitInfo) -> void:
	if motor == null or motor.state == PlayerMotor.State.DEAD or motor.is_invulnerable():
		return
	var saved: bool = false
	if info.save_stat != &"":
		var stat_value: int = calc.stat_mod(mods, info.save_stat)
		# save_bonus and the save advantage maps are keyed by stat, "all" or "trap".
		var vs_trap: bool = info.team == &"hazard" or info.has_tag(&"hazard") or info.has_tag(&"trap")
		var r: RollResult = d20.roll_save(info.save_stat, stat_value, info.save_dc, RollModifiers.save_bonus(mods, info.save_stat, vs_trap), RollModifiers.save_advantage(mods, info.save_stat, vs_trap))
		# One save readout only: the HUD's save card (hud-and-menus.md rule 4).
		var against: String = _save_against(info)
		if against != "":
			r.set_meta(&"against", against)
		if bus != null:
			bus.emit_signal(&"roll_presented", r)
		if r.success and info.on_save == &"negate":
			motor.grant_invuln(db.balance_float("combat", "ward_absorb_invuln_s", 0.4))
			hurtbox.invulnerable = true
			return
		saved = r.success
	var dmg: int = Assist.current().scale_damage(calc.incoming(info.damage, float(mods.get("damage_reduction", 0.0)), saved))  # [lane:gentle-nights]
	if ward_left > 0:
		var absorbed: int = mini(ward_left, dmg)
		ward_left -= absorbed
		dmg -= absorbed
		ward_changed.emit(ward_left)
		fx.ring(global_position + Vector2(0, -24), 28.0, CombatPalette.STRAW, 0.25)
		if dmg <= 0:
			motor.grant_invuln(db.balance_float("combat", "ward_absorb_invuln_s", 0.4))
			hurtbox.invulnerable = true
			_play(&"ward_block")
			return
	_apply_damage_to_hp(dmg, info)


# What a save forced by [param info] was against, for the save card: the
# attacker's display name, else its element, else nothing.
func _save_against(info: HitInfo) -> String:
	var src: Object = info.source if info.source != null and is_instance_valid(info.source) else null
	if src != null and &"display_name" in src:
		var n: String = String(src.get(&"display_name"))
		if n != "":
			return n
	if info.element != &"" and info.element != &"physical":
		return String(info.element).capitalize()
	return ""


func _apply_damage_to_hp(dmg: int, info: HitInfo) -> void:
	var lethal: bool = dmg >= health.hp
	var adj: Dictionary = _notify(&"on_damaged", {"damage": dmg, "lethal": lethal, "attacker_id": info.attacker_id if info != null else "",
		"element": info.element if info != null else &"physical"})
	if lethal and bool(adj.get("prevent_death", false)):
		dmg = health.hp - 1
		motor.grant_invuln(float(adj.get("invuln_s", db.balance_float("combat", "last_stand_invuln_s", 1.0))))
	DamageProbe.record(self, info, dmg)  # [lane:recap-restart]
	health.apply(dmg)
	hurtbox.invulnerable = true
	trail.clear()
	if vignette != null and not health.is_dead():
		vignette.hurt()
	var src_x: float = info.source.global_position.x if info != null and info.source != null and is_instance_valid(info.source) else global_position.x - motor.facing
	var from_dir: int = 1 if global_position.x >= src_x else -1
	if not health.is_dead():
		if bool(mods.get("knockback_immune", false)):  # [lane:builds] Bulwark Signature: Immovable
			motor.grant_invuln(params.hurt_invuln)
		else:
			motor.hurt(from_dir)
	feedback.on_player_hurt()
	visual.flash(CombatPalette.CANDLE * Color(1.6, 1.6, 1.6), 0.05)
	fx.puff(global_position + Vector2(0, -24), CombatPalette.EMBER_RED * Color(1, 1, 1, 0.8), 16.0)
	fx.number(global_position + Vector2(0, -params.body_size.y - 4), dmg, false, false, true)
	_play(_class_cue("player_hurt"))
	_apply_adjustments(adj)
	BuildRuntime.apply_extras(self, adj)  # [lane:builds]


func _on_health_died() -> void:
	hurtbox.invulnerable = true
	if vignette != null:
		vignette.clear()
	if clock.is_stopped():
		_pending_death = true
	else:
		motor.die()


func _on_health_changed(hp: int, max_hp: int) -> void:
	hp_changed.emit(hp, max_hp)
	_sync_low_health()


func _on_mana_changed(value: int, max_value: int) -> void:
	mana_changed.emit(value, max_value)


func _on_state_changed(_from: PlayerMotor.State, to: PlayerMotor.State) -> void:
	if to != PlayerMotor.State.ATTACK:
		hitbox.deactivate()
	state_changed.emit(StringName(PlayerMotor.state_name(to)))


func _on_data_reloaded(_file: String) -> void:
	# Debug hot reload: rebuild the numbers, keep the live state (HP, mana, position).
	if db == null or motor == null or GameData.db == null:
		return
	db = GameData.db
	params = PlayerParams.from_db(db)
	motor.params = params
	_apply_stats()
	calc = DamageCalc.new(db)
	_load_weapon()
	caster.configure(caster.spell_id, mods, weapon)
	fx.cfg = db.balance_value("combat", "fx", {})
	_setup_motion_fx()


func _on_settings_changed(_key: StringName) -> void:
	if db != null and motor != null:
		_setup_motion_fx()
		# The pause menu's Damage numbers toggle applies in this room, not the next.
		read_damage_numbers()


## Reads the Damage numbers setting into [member show_damage_numbers]
## (setup, and again whenever a setting changes).
func read_damage_numbers() -> void:
	if not settings_lookup.is_valid():
		return
	show_damage_numbers = bool(settings_lookup.call("damage_numbers", bool(fx.cfg.get("damage_numbers_default", false)) if fx != null else false))


# ---------------------------------------------------------------- motion fx

# Squash and stretch, the swing trail, the zoom punch and the vignette:
# builds the nodes once and (re)reads their config and the accessibility
# settings (Reduce motion: no squash, no punch, no vignette pulse).
func _setup_motion_fx() -> void:
	var squash_cfg: Variant = db.balance_value("player", "squash", {})
	_squash_cfg = squash_cfg if squash_cfg is Dictionary else {}
	var trail_cfg: Variant = fx.cfg.get("swing_trail", {})
	_trail_cfg = trail_cfg if trail_cfg is Dictionary else {}
	var punch_cfg: Variant = fx.cfg.get("zoom_punch", {})
	_punch_cfg = punch_cfg if punch_cfg is Dictionary else {}
	visual.squash.enabled = not feedback.motion_reduced()
	visual.squash_size = params.body_size
	if trail == null:
		trail = SwingTrailFx.new()
		trail.name = "SwingTrail"
		add_child(trail)
	trail.cfg = _trail_cfg
	if vignette == null and not hub_mode:
		vignette = HurtVignette.new()
		vignette.name = "HurtVignette"
		add_child(vignette)
	if vignette != null:
		var vig_cfg: Variant = fx.cfg.get("vignette", {})
		vignette.configure(vig_cfg if vig_cfg is Dictionary else {}, db.balance_float("ui", "low_hp_pulse_hz", 1.0),
			feedback.motion_reduced(), feedback.flashing_reduced())
		if health != null:
			_sync_low_health()


# Kicks the figure to balance.player.squash.<key>; [param hold_s] below 0
# uses the shared hold.
func _squash(key: StringName, hold_s: float = -1.0) -> void:
	if not _squash_cfg.has(String(key)):
		return
	var shape: Vector2 = SquashStretch.pair(_squash_cfg[String(key)], Vector2.ONE)
	visual.squash.kick(shape, hold_s if hold_s >= 0.0 else float(_squash_cfg.get("hold_s", 0.03)), float(_squash_cfg.get("return_s", 0.12)))


# Landing squash, deeper the faster the fall.
func _squash_landing(fall_speed: float) -> void:
	if not _squash_cfg.has("land_heavy"):
		return
	var heavy: Vector2 = SquashStretch.pair(_squash_cfg["land_heavy"], Vector2.ONE)
	var light: Vector2 = SquashStretch.pair(_squash_cfg.get("land_light"), heavy)
	var shape: Vector2 = SquashStretch.landing(fall_speed, light, heavy, float(_squash_cfg.get("land_speed_min", 250.0)), float(_squash_cfg.get("land_speed_max", 840.0)))
	visual.squash.kick(shape, float(_squash_cfg.get("hold_s", 0.03)), float(_squash_cfg.get("return_s", 0.12)))


# The camera zoom punch for a crit or a heavy that connects. The room camera
# drops it while a staged moment's push is in progress.
func _zoom_punch() -> void:
	var cam: Camera2D = get_viewport().get_camera_2d() if is_inside_tree() else null
	if cam is RoomCamera:
		(cam as RoomCamera).punch(float(_punch_cfg.get("zoom", 1.04)), float(_punch_cfg.get("in_s", 0.03)), float(_punch_cfg.get("out_s", 0.09)))


# Low health (the HUD's own threshold, balance.ui.low_hp_pct) turns the slow
# vignette pulse on; a heal, death or leaving the room turns it off at once.
func _sync_low_health() -> void:
	if vignette == null or health == null:
		return
	vignette.set_low(not hub_mode and UiFormat.is_low(health.hp, health.max_hp, db.balance_float("ui", "low_hp_pct", 0.25)))


# One "low_hp_heartbeat" cue per slow pulse while health is low. Real time:
# the heart keeps beating through a hit-stop.
func _tick_low_health(delta: float) -> void:
	if not _debug_fx.is_empty():
		_tick_debug_fx(delta)
	if vignette != null and vignette.state.take_beat():
		_play(&"low_hp_heartbeat")


# Debug builds only, for QA captures: --fx-low-hp (start at low health),
# --fx-hurt-at=N (the hurt pulse N seconds in), --fx-hurt-hold=N (hold it
# at its peak from N seconds in), --fx-punch-at=N (the zoom
# punch N seconds in), --fx-punch-hold=N (hold the punch from N seconds in), --fx-squash=<key> with --fx-squash-at=N (hold that
# squash shape from N seconds in).
func _parse_debug_fx() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--fx-"):
			var kv: PackedStringArray = a.trim_prefix("--fx-").split("=", true, 1)
			_debug_fx[kv[0]] = kv[1] if kv.size() > 1 else "true"


func _tick_debug_fx(delta: float) -> void:
	var before: float = _debug_t
	_debug_t += delta
	if _debug_fx.has("low-hp") and before == 0.0 and health != null:
		health.apply(health.hp - maxi(1, int(float(health.max_hp) * 0.2)))
	if _debug_fx.has("hurt-at") and before < float(_debug_fx["hurt-at"]) and _debug_t >= float(_debug_fx["hurt-at"]) and vignette != null:
		vignette.hurt()
	if _debug_fx.has("hurt-hold") and _debug_t >= float(_debug_fx["hurt-hold"]) and vignette != null:
		vignette.hurt()
	if _debug_fx.has("punch-at") and before < float(_debug_fx["punch-at"]) and _debug_t >= float(_debug_fx["punch-at"]):
		_zoom_punch()
	if _debug_fx.has("punch-hold") and _debug_t >= float(_debug_fx["punch-hold"]):
		_zoom_punch()
	if _debug_fx.has("squash") and _debug_t >= float(_debug_fx.get("squash-at", "0")):
		_squash(StringName(String(_debug_fx["squash"])), 0.2)


# ---------------------------------------------------------------- hooks

# ---------------------------------------------------------------- dice tray [lane:dice-tray]

## Spends Luck to reroll the tray's front die (push your luck, d20-resolution.md
## R14). True when it rerolled; a press with no tray or too little Luck plays
## the fizzle so it never passes in silence.
func push_luck() -> bool:
	if dice_tray == null or hub_mode or health == null or health.is_dead():
		return false
	if not dice_tray.spend_luck(run):
		if dice_tray.is_active():
			_play(&"spell_fizzle")
		return false
	_play(&"dice_rattle")
	if flow != null:
		flow.run_changed.emit()
	return true


# Creates the tray for a run in progress (never in the tavern, never without
# a run seed) and keeps its fumble faces in step with the build.
func _bind_dice_tray() -> void:
	var cfg: Dictionary = db.balance("d20")
	dice_tray = null
	if hub_mode or streams == null or not streams.is_running() or not DiceTray.is_enabled(cfg):
		d20.use_tray(null)
		return
	dice_tray = DiceTray.new(streams, cfg, run.pity)
	dice_tray.fumble_max = int(RollModifiers.attack_mods(mods, 0, cfg).get("fumble_max", 1))
	d20.use_tray(dice_tray)


# The Weighted Die (relic hook "reroll" on a natural 1): the attack is rolled
# again from fresh dice and the reroll stands.
func _relic_reroll(roll: RollResult, adj: Dictionary, attack_mods: Dictionary) -> RollResult:
	if not bool(adj.get("reroll", false)) or not roll.is_fumble:
		return roll
	return d20.reroll_attack(attack_mods, roll)


# Every fumble roll, whiffed or not, fires the on_fumble hooks (Snake Eyes
# Charm bursts around the player), whatever balance.d20.fumble_mode says.
func _on_fumble_rolled(roll: RollResult, move_id: StringName) -> void:
	if roll == null or not BuildRuntime.was_fumble(roll):  # [lane:builds] a Pratfall crit still fires its fumble hooks
		return
	var adj: Dictionary = _notify(&"on_fumble", {"natural": roll.natural, "fumble": true, "move_id": move_id,
		"weapon_id": runner.weapon_id, "roll": roll, "glance": FumbleRules.is_glance(roll, db.balance("d20"))})
	_apply_adjustments(adj)
	var burst: int = int(adj.get("burst_damage", 0))
	if burst > 0:
		var centre: Vector2 = global_position + Vector2(0, -params.body_size.y / 2.0)
		FumbleBurst.strike(self, centre, float(adj.get("burst_radius", 96.0)), burst, get_tree().get_nodes_in_group(&"enemies"))
		fx.ring(centre, float(adj.get("burst_radius", 96.0)), CombatPalette.PEWTER, 0.3, CombatPalette.GOLD)


func _notify(event: StringName, ctx: Dictionary) -> Dictionary:
	if flow == null:
		return {}
	var out: Variant = flow.notify(event, ctx)
	return out if out is Dictionary else {}


func _apply_adjustments(adj: Dictionary) -> void:
	if adj.is_empty():
		return
	var heal: int = int(adj.get("heal", 0))
	if heal > 0 and not health.is_dead():
		health.heal(heal)
		fx.puff(global_position + Vector2(0, -24), CombatPalette.LICHEN * Color(1, 1, 1, 0.7), 14.0)
		fx.word(global_position + Vector2(0, -params.body_size.y - 6), "+%d" % heal, CombatPalette.LICHEN, 1, 8.0, 0.6)
	var mana_gain: int = int(adj.get("mana", 0))
	if mana_gain > 0:
		caster.add_mana(mana_gain)


func _play(cue: StringName) -> void:
	if sfx.is_valid():
		sfx.call(cue)


## The class's own variant of [param base] ("player_hurt_hedge_witch"); the
## SFX picker falls back to [param base] when the class has no cue.
func _class_cue(base: String) -> StringName:
	if run == null or run.class_id.is_empty():
		return StringName(base)
	return StringName("%s_%s" % [base, run.class_id])
