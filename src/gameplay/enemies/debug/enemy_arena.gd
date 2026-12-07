extends Node2D
## Debug arena for enemies (debug builds; composition root, so it reads the
## autoloads). Spawns any enemy against a dummy target in an Act 1 cellar
## room. User args (after --):
##   --enemy=<id>[,<id>...]  spawn these (default cellar_grunt)
##   --act=<n>               spawn act (default each enemy's home act)
##   --swing                 the dummy auto-swings (hit reactions, staggers)
##   --pace                  the dummy paces left and right
##   --intro                 play the boss intro first
##   --debug                 state labels over enemies
##   --suite                 run the evidence suite, save screenshots, quit
##   --archers               run the shooter evidence suite in real rooms (facing,
##                           sight line, shots stopping on terrain), then quit
##   --room=<room id>        fight in a real room from data/rooms.json (same
##                           builder, tiles and backdrop as a combat room)
##   --smoke                 spawn every enemy id for a few seconds, then quit
##   --out=<res path>        screenshot folder (default production/qa/evidence/enemies)
##   --poses=<list>          no fight: stand each --enemy sprite on the floor once per
##                           entry of the comma list, frozen on that pose. An entry is
##                           <anim>[:<frame>], e.g. idle,windup_f4:3,hurt_broken:1,death:6
##                           (frame defaults to the last). With --room the real room is behind.
##   --shot=<png> [--shot-delay=<s>]  save a screenshot after the delay and quit
##                           (interactive and --poses modes; [UiShot])

const P = preload("res://src/gameplay/enemies/visuals/enemy_palette.gd")
const FLOOR_Y: float = 328.0
const ARENA := Rect2(16.0, 8.0, 608.0, 320.0)
const TILES: String = "res://assets/art/tiles/act1/tiles.png"
const BG: Array[String] = ["res://assets/art/backgrounds/act1/far.png", "res://assets/art/backgrounds/act1/mid.png"]
const ACT1: Array[String] = ["cellar_grunt", "rat_swarm", "cellar_archer", "mould_caster", "cinder_guest", "barrel_brute"]
const PROCEDURAL_SMALL: Array[String] = ["drowned_thrall", "eel_lurker", "choir_wisp", "siren_matron", "hollow_cantor", "debt_collector"]
## Bosses whose procedural drawing is kept only as the fallback for a missing
## sheet: all five ship sprite sheets now (assets/art/sprites/<id>/sprite.json).
const FALLBACK_BOSSES: Array[String] = ["rat_king", "drowned_choirmaster", "lantern_keeper", "croupiers_champion", "croupier"]

var db: GameDb
var streams: RngStreams
var ctx: EnemyContext
var world: Node2D
## Room geometry (flat arena or a real room); rebuilt by [method _load_room].
var room_root: Node2D
## Arena rectangle and floor surface of the current room.
var arena: Rect2 = ARENA
var floor_y: float = FLOOR_Y
var dummy: EnemyArenaDummy
var caption: Label
var cam: Camera2D
var out_dir: String = "res://production/qa/evidence/enemies"
var args: Dictionary = {}
var _shake_amp: float = 0.0
var _shake_left: float = 0.0
var _shots: int = 0


func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		var kv: PackedStringArray = a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "true"
	out_dir = String(args.get("out", out_dir))
	if GameData.db == null or not GameData.db.is_loaded():
		GameData.load_all()
	db = GameData.db
	_report_data()
	streams = Rng.streams
	if not streams.is_running():
		streams.begin_run(20261205)
	_build_room()
	Bus.hit_stop_requested.connect(func(s: float) -> void: ctx.clock.request(s))
	Bus.camera_shake_requested.connect(_on_shake)
	_new_context(1)
	if args.has("room") and not args.has("archers"):
		await _load_room(String(args["room"]))
	if args.has("suite"):
		await _suite()
		get_tree().quit()
	elif args.has("archers"):
		await _archer_suite()
		get_tree().quit()
	elif args.has("smoke"):
		await _smoke()
		get_tree().quit()
	else:
		if args.has("poses"):
			await _poses()
		else:
			_interactive()
		var shot := UiShot.new()
		if shot.configure(OS.get_cmdline_user_args()):
			add_child(shot)


func _process(delta: float) -> void:
	if _shake_left > 0.0:
		_shake_left -= delta
		var r: RandomNumberGenerator = streams.cosmetic()
		cam.offset = Vector2(r.randf_range(-1.0, 1.0), r.randf_range(-1.0, 1.0)) * _shake_amp
		_shake_amp *= 0.9
	else:
		cam.offset = Vector2.ZERO


func _on_shake(amp: float, seconds: float) -> void:
	_shake_amp = maxf(_shake_amp, amp)
	_shake_left = maxf(_shake_left, seconds)


func _report_data() -> void:
	var errs: int = 0
	var warns: int = 0
	for e: DataError in db.errors():
		if e.file == "enemies.json" or e.file == "balance/enemies.json":
			if e.is_error():
				errs += 1
				print(e.format())
			else:
				warns += 1
	print("ENEMY DATA: %d enemies, %d errors, %d warnings" % [db.ids(&"enemies").size(), errs, warns])


# --- Room -----------------------------------------------------------------------------

func _build_room() -> void:
	room_root = Node2D.new()
	room_root.name = "Room"
	add_child(room_root)
	_build_flat()
	world = Node2D.new()
	world.name = "World"
	# Same layer as a combat room's actors (combat_room.gd): over the one-way
	# platforms, the decor tiles and the water.
	world.z_index = 3
	add_child(world)
	cam = Camera2D.new()
	cam.position = Vector2(320, 180)
	add_child(cam)
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	caption = Label.new()
	caption.position = Vector2(8, 6)
	UiThemeBuilder.style_world_label(caption, &"micro", P.CANDLE)
	layer.add_child(caption)


func _build_flat() -> void:
	for path: String in BG:
		if ResourceLoader.exists(path):
			var s := Sprite2D.new()
			s.texture = load(path)
			s.centered = false
			s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			room_root.add_child(s)
	var art := ArenaArt.new()
	art.tiles = load(TILES) if ResourceLoader.exists(TILES) else null
	room_root.add_child(art)
	_solid(Rect2(0, FLOOR_Y, 640, 32), PhysicsLayers.WORLD_SOLID, false)
	_solid(Rect2(-32, -200, 48, 560), PhysicsLayers.WORLD_SOLID, false)
	_solid(Rect2(624, -200, 48, 560), PhysicsLayers.WORLD_SOLID, false)
	_solid(Rect2(264, 248, 112, 8), PhysicsLayers.WORLD_ONEWAY, true)
	arena = ARENA
	floor_y = FLOOR_Y


## Replaces the room with [param room_id] from data/rooms.json, built by
## [RoomBuilder] with the act's tiles and backdrop like a combat room (no
## hazards, doors open). The floor is the row the player spawns on.
func _load_room(room_id: String) -> void:
	var entry: Dictionary = db.room(room_id) if db.has_entry(&"rooms", room_id) else {}
	if entry.is_empty():
		push_warning("enemy_arena: unknown room '%s'; keeping the flat arena" % room_id)
		return
	for c: Node in room_root.get_children():
		c.queue_free()
	await get_tree().physics_frame
	var act: int = int(entry.get("act", 1))
	var ramp: String = ["M", "T", "V"][clampi(act, 1, 3) - 1]
	var tuning: Dictionary = db.balance("rooms")
	var ambience: Dictionary = tuning.get("ambience", {}).get(str(act), {})
	var layout: RoomLayout = RoomParser.parse(entry, false)
	layout.hazards.clear()
	var backdrop := RoomBackdrop.new()
	room_root.add_child(backdrop)
	backdrop.setup(str(entry.get("backdrop", "act%d" % act)), ramp, tuning.get("parallax", {}), ambience,
		layout.bounds_px(), false, 1.0)
	var geo := Node2D.new()
	room_root.add_child(geo)
	var tiles := RoomTileset.new(str(entry.get("tileset", "act%d" % act)), ambience.get("fallback_ramp", ramp))
	var hctx := HazardContext.new()
	hctx.cosmetic = streams.cosmetic()
	RoomBuilder.new(tiles, {}, act, false, hctx).build(layout, geo)
	arena = layout.bounds_px()
	floor_y = layout.feet_px(layout.player_spawn).y
	cam.position = Vector2(arena.get_center().x, arena.end.y - 180.0)


func _solid(r: Rect2, layer: int, one_way: bool) -> void:
	var b := StaticBody2D.new()
	b.collision_layer = layer
	b.collision_mask = 0
	var cs := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = r.size
	cs.shape = shape
	cs.position = r.get_center()
	cs.one_way_collision = one_way
	b.add_child(cs)
	room_root.add_child(b)


func _new_context(act: int) -> void:
	ctx = EnemyFactory.make_context(act, db, streams, String(args.get("tale", "")))
	ctx.arena = arena
	ctx.has_arena = true
	ctx.spawn_parent = world
	ctx.bus = Bus
	ctx.audio = AudioDirector
	ctx.stat_lookup = func(_stat: StringName) -> int: return 1
	ctx.gold_taker = func(pct: float, minimum: int) -> int: return maxi(minimum, roundi(100.0 * pct))
	ctx.debug_draw = args.has("debug")


func _reset(act: int, dummy_x: float = 200.0) -> void:
	for c: Node in world.get_children():
		c.queue_free()
	await get_tree().physics_frame
	await get_tree().physics_frame
	_new_context(act)
	dummy = EnemyArenaDummy.new()
	dummy.position = Vector2(dummy_x, floor_y)
	world.add_child(dummy)


func _spawn(id: String, x: float, act: int = -1, options: Dictionary = {}) -> Array[EnemyBody]:
	var home: int = int(db.enemy(id).get("act", 1))
	var a: int = act if act > 0 else home
	var group: Array[EnemyBody] = EnemyFactory.create_group(id, a, db, streams, options, ctx)
	for b: EnemyBody in group:
		var flyer: bool = String(b.def.param("move", "")) == "flyer"
		b.position = Vector2(x + b.position.x, floor_y - (120.0 if flyer else 0.0))
		b.set_target(dummy)
		world.add_child(b)
	return group


func _interactive() -> void:
	await _reset(int(args.get("act", "1")))
	dummy.auto_swing = args.has("swing")
	dummy.pace = args.has("pace")
	var ids: PackedStringArray = String(args.get("enemy", "cellar_grunt")).split(",")
	var x: float = 440.0
	for id: String in ids:
		var g: Array[EnemyBody] = _spawn(id, x, int(args.get("act", "-1")))
		if args.has("intro") and not g.is_empty() and g[0].is_boss:
			await get_tree().physics_frame
			g[0].play_intro()
		x -= 60.0
	caption.text = "Enemy arena: " + ", ".join(ids)


## Stands every --enemy sprite on the floor once per --poses entry, frozen
## on that frame, with the same material the fight uses ([EnemyVisual]).
func _poses() -> void:
	await _reset(int(args.get("act", "1")), -200.0)
	var ids: PackedStringArray = String(args.get("enemy", "cellar_grunt")).split(",")
	var poses: PackedStringArray = String(args["poses"]).split(",")
	var total: int = ids.size() * poses.size()
	var left: float = cam.position.x - 300.0
	var step: float = 600.0 / float(maxi(total, 1))
	var n: int = 0
	for id: String in ids:
		var entry: Dictionary = db.enemy(id)
		var def: EnemyDef = EnemyDef.from_entry(entry, int(entry.get("act", 1)), EnemyTuning.from_dict(db.balance("enemies")))
		for pose: String in poses:
			var kv: PackedStringArray = pose.split(":")
			var v := EnemyVisual.new()
			v.build(def, true)
			v.position = Vector2(left + step * (float(n) + 0.5), floor_y)
			world.add_child(v)
			n += 1
			if v.sprite == null:
				continue
			var anim := StringName(kv[0])
			if not v.sprite.sprite_frames.has_animation(anim):
				continue
			v.sprite.play(anim)
			v.sprite.pause()
			var last: int = v.sprite.sprite_frames.get_frame_count(anim) - 1
			v.sprite.frame = clampi(int(kv[1]), 0, last) if kv.size() > 1 else last
			v.tick(0.0)
	caption.text = "Poses: " + ", ".join(ids)


# --- Evidence suite ----------------------------------------------------------------------

func _wait(s: float) -> void:
	await get_tree().create_timer(s, false).timeout


func _wait_tell(b: EnemyBody, frac: float, timeout_s: float = 8.0, attack_id: String = "") -> bool:
	var seen: Array = [false, 0.0]
	var cb := func(_body: EnemyBody, a: EnemyAttack, tell: float) -> void:
		if not seen[0] and (attack_id == "" or a.id == attack_id):
			seen[0] = true
			seen[1] = tell
	b.telegraphed.connect(cb)
	var waited: float = 0.0
	while not seen[0] and waited < timeout_s:
		await get_tree().physics_frame
		waited += 1.0 / 60.0
	if is_instance_valid(b):
		b.telegraphed.disconnect(cb)
	if seen[0]:
		await _wait(float(seen[1]) * frac)
	return bool(seen[0])


func _shot(file: String, text: String) -> void:
	caption.text = text
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
	var path: String = ProjectSettings.globalize_path(out_dir.path_join(file))
	var err: Error = img.save_png(path)
	_shots += 1
	print("SHOT %s %s" % [file, "ok" if err == OK else "FAILED %d" % err])


func _hit(b: EnemyBody, dmg: int, tags: Array[StringName] = []) -> void:
	var info := HitInfo.new()
	info.team = &"player"
	info.damage = dmg
	info.source = dummy
	info.tags = tags
	info.knockback = Vector2(200, -100)
	b.hurtbox.receive(info)


func _suite() -> void:
	# 1. Act 1 line-up, idle (no target).
	await _reset(1, -100.0)
	var x: float = 64.0
	for id: String in ACT1:
		var g: Array[EnemyBody] = _spawn(id, x)
		for b: EnemyBody in g:
			b.set_target(null)
		x += 96.0 if id != "barrel_brute" else 0.0
	await _wait(1.2)
	await _shot("enemies_act1_lineup.png", "Act 1 roster: Grunt, Rat Swarm, Archer, Mould Caster, Cinder Guest (Tale), Barrel Brute (elite)")

	# 2. Each Act 1 enemy mid-tell against the dummy.
	var tells: Dictionary = {
		"cellar_grunt": "Cellar Grunt: club raised, red glint and closing ring (0.45 s tell)",
		"rat_swarm": "Rat Swarm: three rats bunch and squeak before the leap (0.40 s)",
		"cellar_archer": "Cellar Archer: aim line brightens (0.75 s), arrow is cuttable",
		"mould_caster": "Mould Caster: ring under the target, Wits save (1.00 s)",
		"cinder_guest": "Cinder Guest (The Ember Wedding): grunt moveset, leaves a fire patch",
		"barrel_brute": "Barrel Brute (elite): gold rim pulse and crest pip, 0.60 to 0.80 s tells",
	}
	for id: String in ACT1:
		var near: bool = id == "cellar_grunt" or id == "rat_swarm" or id == "cinder_guest" or id == "barrel_brute"
		await _reset(1, 250.0)
		var g: Array[EnemyBody] = _spawn(id, 330.0 if near else 520.0)
		await _wait_tell(g[0], 0.6)
		await _shot("tell_%s.png" % id, String(tells[id]))
	# 2b. The arrow in flight and the spore burst.
	await _reset(1, 200.0)
	var archer: Array[EnemyBody] = _spawn("cellar_archer", 520.0)
	await _wait_tell(archer[0], 1.0)
	await _wait(0.25)
	await _shot("projectile_arrow.png", "Cellar Archer: arrow in flight (Ember red rim, cuttable)")
	await _reset(1, 200.0)
	var caster: Array[EnemyBody] = _spawn("mould_caster", 520.0)
	await _wait_tell(caster[0], 1.0)
	await _wait(0.5)
	await _shot("mould_patch.png", "Mould Caster: spore burst leaves a 6 s poison mould patch; save pop-up above the target")

	# 3. Hit reaction: flash, HP bar, stagger.
	await _reset(1, 300.0)
	dummy.auto_swing = true
	var grunt: Array[EnemyBody] = _spawn("cellar_grunt", 360.0)
	var flashed: Array = [false]
	grunt[0].damaged.connect(func(_b: EnemyBody, _a: int) -> void: flashed[0] = true)
	var w: float = 0.0
	while not flashed[0] and w < 6.0:
		await get_tree().physics_frame
		w += 1.0 / 60.0
	await get_tree().physics_frame
	await _shot("hit_reaction_grunt.png", "Hit reaction: Candle flash 0.12 s, knockback, stagger, HP bar once damaged")
	dummy.auto_swing = false

	# 4. Cellar Warden: intro, tell, Lockdown, phase 2.
	await _reset(1, 160.0)
	var wg: Array[EnemyBody] = _spawn("cellar_warden", 470.0)
	var warden: EnemyBody = wg[0]
	await get_tree().physics_frame
	warden.play_intro(1.6)
	await _wait(1.0)
	await _shot("boss_cellar_warden_intro.png", "The Cellar Warden: intro hook (harmless, invulnerable; the room shows the name card)")
	await _wait_tell(warden, 0.6)
	await _shot("boss_cellar_warden_tell.png", "The Cellar Warden: standard tell (keys rattle), 0.60 s floor for boss attacks")
	await _wait(1.6)
	(warden.brain as BossBrain).forced = warden.def.attack("lockdown")
	await _wait_tell(warden, 0.7, 8.0, "lockdown")
	await _shot("boss_cellar_warden_lockdown.png", "Lockdown: 3 of 5 lanes glow (Wits tint); platforms and dark lanes are safe")
	await _wait(0.45)
	await _shot("boss_cellar_warden_lockdown_bars.png", "Lockdown: bars spring from the lit lanes; Wits save halves 30 to 15")
	await _wait(1.2)
	_hit(warden, 640)
	await _wait(0.3)
	await _shot("boss_cellar_warden_phase_shift.png", "Phase shift below 50%: 1.5 s invulnerable, projectiles cleared, phase_changed(2)")
	await _wait(1.4)
	(warden.brain as BossBrain).forced = warden.def.attack("summon_grunts")
	await _wait_tell(warden, 1.0, 8.0, "summon_grunts")
	await _wait(0.4)
	await _shot("boss_cellar_warden_p2_summon.png", "Phase 2: two Cellar Grunts summoned (no XP), max 2 alive")
	await _wait(1.0)
	(warden.brain as BossBrain).forced = warden.def.attack("keg_toss")
	await _wait_tell(warden, 1.0, 8.0, "keg_toss")
	await _wait(0.45)
	await _shot("boss_cellar_warden_p2_kegs.png", "Phase 2 Keg Toss: three kegs, landing domes shown for the 1.0 s flight")

	# 5. Rat King (Tale boss, procedural): throne and Plague Cough.
	await _reset(1, 160.0)
	var rk: Array[EnemyBody] = _spawn("rat_king", 470.0)
	await _wait(1.0)
	(rk[0].brain as BossBrain).forced = rk[0].def.attack("plague_cough")
	await _wait_tell(rk[0], 0.6, 8.0, "plague_cough")
	await _shot("boss_rat_king_plague_cough.png", "The Rat King (The Rat Court's Wager): Plague Cough outlines its half (Might save)")

	# 6. Champion Roulette Floor (procedural, Act 3).
	await _reset(3, 200.0)
	var ch: Array[EnemyBody] = _spawn("croupiers_champion", 470.0)
	await _wait(0.8)
	_hit(ch[0], 1600)
	await _wait(1.7)
	(ch[0].brain as BossBrain).forced = ch[0].def.attack("roulette_floor")
	await _wait_tell(ch[0], 0.6, 8.0, "roulette_floor")
	await _shot("boss_champion_roulette.png", "The Croupier's Champion P2: Roulette Floor, visible d20 lights 2 + roll / 5 segments")

	# 7. Procedural fallback gallery.
	await _gallery(PROCEDURAL_SMALL, "procedural_gallery_normals_elites.png", "Procedural fallbacks: Thrall, Eel, Wisp, Siren Matron, Hollow Cantor, Debt Collector", 1)
	await _gallery(FALLBACK_BOSSES, "procedural_gallery_bosses.png", "Fallback drawings only (every boss here now ships a sprite sheet): Rat King, Choirmaster, Lantern-Keeper, Champion, Croupier", 2)
	print("SUITE DONE shots=%d" % _shots)


# --- Shooter evidence (play-test fixes) ---------------------------------------------------

## Shooters in real rooms: the archer faces the target while drawing and
## looses from the bow on either side, holds its draw while the cask stack
## blocks the line from its bow to the target, and its arrow stops on the
## stack when the target ducks behind it mid-draw; the Act 2 wisp faces what
## it casts at; the Barrel Brute's barrel rolls on the floor surface.
func _archer_suite() -> void:
	if not args.has("out"):
		out_dir = "res://production/qa/evidence/enemies/archers"
	await _load_room("a1_fight_cask_hall")

	# 1. Target on the left: draws facing left, looses from the bow side.
	await _reset(1, 400.0)
	var a: Array[EnemyBody] = _spawn("cellar_archer", 600.0)
	_add_sight_line(a[0])
	await _wait_tell(a[0], 0.75)
	await _shot("archer_draw_facing_left.png", "Cellar Archer, target on its left: faces it while drawing; the aim line leaves the bow")
	await _wait_projectile(1.0)
	await _wait(0.06)
	await _shot("archer_loose_facing_left.png", "The arrow leaves from the bow side, towards the target")

	# 2. Target on the right.
	await _reset(1, 250.0)
	a = _spawn("cellar_archer", 40.0)
	_add_sight_line(a[0])
	await _wait_tell(a[0], 0.75)
	await _shot("archer_draw_facing_right.png", "Cellar Archer, target on its right: faces it while drawing")

	# 3. No sight line: the cask stack hides the target, so the archer holds its draw.
	await _reset(1, 250.0)
	ctx.debug_draw = true
	a = _spawn("cellar_archer", 600.0)
	_add_sight_line(a[0])
	var tells: Array = [0]
	a[0].telegraphed.connect(func(_b: EnemyBody, _at: EnemyAttack, _t: float) -> void: tells[0] += 1)
	await _wait(3.0)
	await _shot("archer_holds_without_sight.png", "Stack between bow and target (dashed red): no shot in 3 s (%d tells); the archer closes in and waits" % int(tells[0]))
	dummy.position.x = 420.0
	await _wait_tell(a[0], 0.6, 4.0)
	await _shot("archer_draws_when_sight_returns.png", "Target steps into view (solid line): the archer draws at once, 0.75 s tell unchanged")

	# 4. The target ducks behind the stack mid-draw: the arrow stops on it with a puff.
	await _reset(1, 420.0)
	a = _spawn("cellar_archer", 600.0)
	await _wait_tell(a[0], 0.8)
	dummy.position.x = 250.0
	var p: EnemyProjectile = await _wait_projectile(1.0)
	var near_shot: bool = false
	var w: float = 0.0
	while is_instance_valid(p) and not p.is_queued_for_deletion() and w < 2.0:
		if not near_shot and p.global_position.x < 392.0:
			near_shot = true
			await _shot("arrow_flying_at_wall.png", "Target ducked behind the cask stack after the draw: the arrow flies on at the stack")
		await get_tree().physics_frame
		w += 1.0 / 60.0
	await _shot("arrow_stopped_at_wall.png", "The arrow stops on the stack with a puff; nothing passes through")

	# 5. Act 2: the Choir Wisp faces what it casts at.
	await _load_room("a2_fight_sluice_gate")
	await _reset(2, 180.0)
	var wisp: Array[EnemyBody] = _spawn("choir_wisp", 460.0)
	await _wait_tell(wisp[0], 0.7)
	await _shot("wisp_cast_facing_left.png", "Choir Wisp (Act 2), target on its left: faces it while the orb gathers")

	# 6. The Barrel Brute's barrel rolls on the floor surface of a real room.
	await _load_room("a1_elite_brute_den")
	await _reset(1, 200.0)
	var brute: Array[EnemyBody] = _spawn("barrel_brute", 600.0)
	for o: EnemyAttack in brute[0].def.attacks:
		brute[0].brain.set_cooldown(o.id, 0.0 if o.id == "barrel_roll" else 99.0)
	await _wait_tell(brute[0], 1.0, 4.0, "barrel_roll")
	await _wait(0.35)
	await _shot("barrel_roll_on_floor.png", "Barrel Brute: the barrel rolls on the floor surface (rooms keep bedrock rows below it)")
	print("ARCHER SUITE DONE shots=%d" % _shots)


## Waits up to [param timeout_s] for an enemy projectile and returns the newest, or null.
func _wait_projectile(timeout_s: float) -> EnemyProjectile:
	var waited: float = 0.0
	while ctx.projectiles.is_empty() and waited < timeout_s:
		await get_tree().physics_frame
		waited += 1.0 / 60.0
	return ctx.projectiles.back() as EnemyProjectile if not ctx.projectiles.is_empty() else null


func _add_sight_line(b: EnemyBody) -> void:
	var line := SightLine.new()
	line.body = b
	line.target = dummy
	world.add_child(line)


func _gallery(ids: Array[String], file: String, text: String, mode: int) -> void:
	await _reset(1, -100.0)
	var step: float = 608.0 / float(ids.size())
	for i: int in ids.size():
		var a := ProceduralEnemyArt.new()
		a.archetype = ids[i]
		var e: Dictionary = db.enemy(ids[i])
		a.act = int(e.get("act", 1))
		a.elite = String(e.get("tier", "")) == "elite"
		a.position = Vector2(16.0 + step * (float(i) + 0.5), FLOOR_Y - (100.0 if ids[i] == "choir_wisp" else 0.0))
		a.play(&"hurt" if ids[i] == "eel_lurker" else (&"windup" if mode == 2 and i % 2 == 1 else &"idle"))
		a.extra = {"lantern": Vector2(40, -150), "hand": "wheel", "die_face": 4}
		world.add_child(a)
	await _wait(0.4)
	await _shot(file, text)


func _smoke() -> void:
	for id: String in db.ids(&"enemies"):
		var home: int = int(db.enemy(id).get("act", 1))
		await _reset(home, 200.0)
		dummy.auto_swing = true
		var g: Array[EnemyBody] = _spawn(id, 420.0)
		var b: EnemyBody = g[0]
		await _wait(0.8)
		for a: EnemyAttack in b.def.attacks:
			if not is_instance_valid(b) or b.is_dead():
				break
			b.brain.phase = maxi(b.brain.phase, a.phase_min)
			if b.brain is BossBrain:
				(b.brain as BossBrain).forced = a
			else:
				for o: EnemyAttack in b.def.attacks:
					b.brain.set_cooldown(o.id, 0.0 if o == a else 99.0)
			await _wait(maxf(1.6, a.telegraph_s + a.active_s + 0.4))
		if is_instance_valid(b) and not b.is_dead():
			_hit(b, b.health.hp, [&"heavy"])
			await _wait(1.5)
		print("SMOKE ok %s alive_bodies=%d projectiles=%d" % [id, ctx.bodies.size(), ctx.projectiles.size()])


## Evidence overlay: the sight line an archer checks (bow height on its
## centre line to the target's body centre), solid when clear, dashed Ember
## red when terrain blocks it. Debug arena only.
class SightLine:
	extends Node2D
	var body: EnemyBody = null
	var target: Node2D = null

	func _process(_delta: float) -> void:
		queue_redraw()

	func _draw() -> void:
		if not is_instance_valid(body) or not is_instance_valid(target) or body.is_dead():
			return
		var pal = preload("res://src/gameplay/enemies/visuals/enemy_palette.gd")
		var atk: EnemyAttack = body.def.sight_attack()
		if atk == null:
			return
		var from: Vector2 = EnemyAim.sight_from(body.global_position, atk.pv("muzzle", EnemyAim.DEFAULT_MUZZLE))
		var to: Vector2 = EnemyAim.body_centre(target.global_position)
		if body.has_line_of_sight():
			draw_line(from, to, Color(pal.FROST, 0.55), 1.0)
		else:
			draw_dashed_line(from, to, pal.TELL, 1.0, 4.0)
		draw_rect(Rect2(to - Vector2(1, 1), Vector2(2, 2)), pal.CANDLE)


## Draws the cellar floor, walls and platform from the Act 1 tile sheet (or palette blocks).
class ArenaArt:
	extends Node2D
	var tiles: Texture2D = null

	func _draw() -> void:
		var pal = preload("res://src/gameplay/enemies/visuals/enemy_palette.gd")
		for x: int in range(0, 640, 16):
			if tiles != null:
				draw_texture_rect_region(tiles, Rect2(x, 328, 16, 16), Rect2(16 * ((x / 16) % 8), 0, 16, 16))
				draw_texture_rect_region(tiles, Rect2(x, 344, 16, 16), Rect2(16 * ((x / 16 + 3) % 8), 16, 16, 16))
			else:
				draw_rect(Rect2(x, 328, 16, 32), pal.UMBRA)
				draw_rect(Rect2(x, 328, 16, 1), pal.ASH)
		for y: int in range(-16, 328, 16):
			for wx: int in [0, 624]:
				if tiles != null:
					draw_texture_rect_region(tiles, Rect2(wx, y, 16, 16), Rect2(16 * ((y / 16 + wx) % 8), 16, 16, 16))
				else:
					draw_rect(Rect2(wx, y, 16, 16), pal.SOOT)
		for i: int in 7:
			var src: int = 0 if i == 0 else (2 if i == 6 else 1)
			if tiles != null:
				draw_texture_rect_region(tiles, Rect2(264 + i * 16, 248, 16, 16), Rect2(16 * src, 32, 16, 16))
			else:
				draw_rect(Rect2(264 + i * 16, 248, 16, 6), pal.OAK)
