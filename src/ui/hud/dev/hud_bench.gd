extends Node
## Debug bench for the Combat HUD lane's evidence (production/qa/evidence/ui/hud/):
## starts a run, routes to a real combat or boss room through SceneRouter
## (the real room, player, enemies, HUD and key hint strip), then stages one
## HUD moment and saves screenshots. Not routed and not shipped: run it
## directly, debug builds only.
## [codeblock]
## godot --path . res://src/ui/hud/dev/hud_bench.tscn -- --moment=crit_save --shots=/tmp/hud --name=crit_save
## [/codeblock]
## Moments: normal (a fight, a Luck token gained, gold picked up), low (HP
## under the low-health line), crit_save (a natural 20 and a failed save in
## the same frame, then a level up), boss (the boss room with its bar, a
## phase change), banner (a room banner), hits (a crit with its starburst
## and damage numbers on the nearest enemy, three quick hits that stack, and
## an enemy hit on the player that forces a save), statuses (a Ward and both
## timed belt buffs showing under the level badge), spell (mana set to
## --mana=<n>, then to --mana-to=<n> so the ready glint plays), motes (XP
## motes from the nearest enemy to the level badge; --mote-xp=<n>).
## Options: --spell=<id>|none (the held spell), --belt=<consumable id> (an
## item on the belt), --hint-nights=<n> (the key strip's night count, read by
## KeyHintBar), --reminder (keep the "New spell" reminder plate, hidden
## otherwise), --hud-scale=125|150,
## --text=125|150, --on=<setting>[,<setting>] (switch toggles on, e.g.
## reduce_motion,reduce_flashing,colourblind_palette), --off=<setting>[,...]
## (switch toggles off, e.g. damage_numbers), --roll-speed=normal|fast|instant,
## --player-x=<px> (stand the player there first), --banner=<text> (crit_save
## with a room banner up), --hover-relic=<n> (normal: point at relic n of the
## strip so its tooltip shows),
## --at=<s,s,...> (shot
## times in seconds after the moment), --name=<prefix>, --shots=<dir>.

var _args: Dictionary = {}
var _hud: Hud
var _buffs: ConsumableBuffs


func _ready() -> void:
	if not OS.is_debug_build():
		queue_free()
		return
	for a: String in OS.get_cmdline_user_args():
		var kv: PackedStringArray = a.trim_prefix("--").split("=", true, 1)
		_args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_boot()
	get_tree().create_timer(40.0, true, false, true).timeout.connect(get_tree().quit)
	_start.call_deferred()


func _boot() -> void:
	Composition.register_effects(GameData.effects)
	GameData.load_all()
	var db: GameDb = GameData.db
	var defaults: Variant = db.balance_value("settings", "defaults", {})
	Profile.data.setting_defaults = defaults if defaults is Dictionary else {}
	SceneRouter.input_service.apply_controls(db.controls())
	SceneRouter.fade_s = 0.0
	if _args.has("text"):
		Profile.data.set_setting("text_scale_pct", int(_args["text"]))
	if _args.has("hud-scale"):
		Profile.data.set_setting("ui_scale_pct", int(_args["hud-scale"]))
	if _args.has("on"):
		for key: String in str(_args["on"]).split(",", false):
			Profile.data.set_setting(key, true)
	if _args.has("off"):
		for key: String in str(_args["off"]).split(",", false):
			Profile.data.set_setting(key, false)
	if _args.has("roll-speed"):
		Profile.data.set_setting("roll_speed", str(_args["roll-speed"]))
	AccessibilityApplier.new(preload("res://assets/ui/theme.tres")).apply(Profile.data.effective_settings())
	var boss: bool = str(_args.get("moment", "normal")) == "boss"
	var run := RunData.new()
	run.run_id = 7
	run.run_seed = int(_args.get("seed", "20261206"))
	run.status = RunData.STATUS_ACTIVE
	run.act = 1
	run.row = 8 if boss else 4
	run.level = 3
	run.xp = 61
	run.gold = 87
	run.embers_pending = 12
	run.luck = 1
	run.hp = 110
	run.max_hp = 110
	run.weapon_id = "shortsword"
	var spell: String = str(_args.get("spell", "firebolt"))
	run.spell_id = "" if spell == "none" else spell
	# The "New spell" reminder plate (TipOverlay) stays off the evidence
	# unless asked for: the spell counts as already cast once.
	if not _args.has("reminder") and not run.spell_id.is_empty():
		var cast: Variant = Profile.data.onboarding.get("cast")
		if not (cast is Dictionary):
			cast = {}
			Profile.data.onboarding["cast"] = cast
		(cast as Dictionary)[run.spell_id] = true
	if _args.has("belt"):
		run.consumables = [str(_args["belt"]), null]
	run.relics = [{"id": "weighted_die", "state": {}}, {"id": "cellar_lantern", "state": {}},
		{"id": "tavern_tankard", "state": {}}]
	run.node_state = {"kind": "boss" if boss else "fight", "act": 1, "row": run.row}
	RunState.begin(run)


func _start() -> void:
	# Outlive the scene swap: the router frees the current scene.
	var tree: SceneTree = get_tree()
	tree.root.remove_child(self)
	SceneRouter.add_overlay(self)
	tree.current_scene = null
	var moment: String = str(_args.get("moment", "normal"))
	SceneRouter.go(&"boss_room" if moment == "boss" else &"combat_room")
	await SceneRouter.scene_changed
	await get_tree().create_timer(float(_args.get("settle", "1.6"))).timeout
	_hud = _find_hud(get_tree().current_scene)
	if _hud == null:
		push_error("HudBench: no HUD in the room")
		get_tree().quit()
		return
	await _stage(moment)
	get_tree().quit()


func _stage(moment: String) -> void:
	var player: Node = get_tree().get_first_node_in_group(&"player")
	if _args.has("player-x") and player is Node2D:
		# Stand the player under the room banner (the save card must step aside).
		(player as Node2D).global_position.x = float(_args["player-x"])
		await get_tree().create_timer(0.3).timeout
	match moment:
		"low":
			var h: Health = player.get(&"health") as Health if player != null else null
			if h != null:
				h.apply(h.hp - maxi(1, roundi(h.max_hp * 0.18)))
		"crit_save":
			if _args.has("banner"):
				_hud.show_banner(str(_args["banner"]))
			var crit := RollResult.new()
			crit.kind = &"attack"
			crit.natural = 20
			crit.is_crit = true
			var save := RollResult.new()
			save.kind = &"save"
			save.stat = &"wits"
			save.natural = 6
			save.modifier = 2
			save.modifier_parts = [{"label": "Wits", "value": 2}]
			save.dc = 12
			save.success = false
			Bus.roll_presented.emit(save)
			Bus.roll_presented.emit(crit)
		"boss":
			# Wait for the boss to land (its intro runs first), then take it
			# past the half-way phase line.
			var bh: Health = null
			var boss: Node = null
			for _try: int in 40:
				for b: Node in get_tree().get_nodes_in_group(&"enemies"):
					if bool(b.get(&"is_boss")) and b.get(&"health") is Health:
						bh = b.get(&"health") as Health
						boss = b
				if bh != null:
					break
				await get_tree().create_timer(0.1).timeout
			await get_tree().create_timer(float(_args.get("boss-wait", "0.6"))).timeout
			if bh != null:
				bh.apply(roundi(bh.max_hp * float(_args.get("boss-dmg", "0.55"))))
				# Direct damage skips the hurtbox, so start the phase shift
				# the way a real hit past the line would.
				var brain: Variant = boss.get(&"brain")
				if brain is Object and (brain as Object).has_method(&"begin_phase_shift"):
					(brain as Object).call(&"begin_phase_shift", 2, 1.5)
			print("HudBench: boss found=%s" % [bh != null])
		"hits":
			_stage_hits(player)
		"banner":
			_hud.show_banner("Room cleared")
		"statuses":
			# The hero's real timed states: the Ward's own fields on the
			# player, and a room's belt buffs bound the way CombatRoom does.
			if player != null:
				player.set(&"ward_left", 30)
				player.set(&"ward_time", float(_args.get("ward-s", "5")))
			_buffs = ConsumableBuffs.new(GameData.db.balance_value("economy", "belt.buff_stats", {}))
			_buffs.add("mana_regen", 50.0, 10.0)
			_buffs.add("tipsy", -10.0, 20.0)
			_hud.bind_buffs(_buffs)
			# Let the HUD see each state at its full length, then spend some.
			await get_tree().process_frame
			await get_tree().process_frame
			_buffs.tick(float(_args.get("buff-elapsed", "4")))
			if player != null:
				player.set(&"ward_time", float(_args.get("ward-left", "1.5")))
		"spell":
			var caster: Object = player.get(&"caster") as Object if player != null else null
			if caster != null:
				_set_mana(caster, int(_args.get("mana", "10")))
				if _args.has("mana-to"):
					await get_tree().create_timer(0.4).timeout
					_set_mana(caster, int(_args["mana-to"]))
		"motes":
			var from: Vector2 = get_viewport().get_visible_rect().size * Vector2(0.6, 0.6)
			for e: Node in get_tree().get_nodes_in_group(&"enemies"):
				if e is Node2D:
					from = (e as Node2D).get_global_transform_with_canvas().origin + Vector2(0, -16)
					break
			var xp: int = int(_args.get("mote-xp", "20"))
			RunState.data.xp += xp
			_hud.xp_motes(from, xp)
		"normal":
			RunState.data.luck += 1
			RunState.data.gold += 9
			if _args.has("hover-relic"):
				await _hover_relic(int(_args["hover-relic"]))
	var times: PackedStringArray = str(_args.get("at", "0.12,0.5")).split(",", false)
	var t_prev: float = 0.0
	var i: int = 0
	for t: String in times:
		var wait: float = maxf(t.to_float() - t_prev, 0.0)
		t_prev = t.to_float()
		if moment == "crit_save" and i == 1:
			# A level up lands while both are still on screen.
			RunState.data.xp = 104
			RunState.data.level = 4
		await get_tree().create_timer(wait).timeout
		await RenderingServer.frame_post_draw
		_shot("%s_%d" % [str(_args.get("name", moment)), i])
		i += 1


# Sets the caster's mana to [param value] and tells its listeners.
func _set_mana(caster: Object, value: int) -> void:
	caster.set(&"mana", value)
	caster.emit_signal(&"mana_changed", value, int(caster.get(&"max_mana")))


# A crit on the nearest enemy through the player's own CombatFx (starburst,
# gold puff, a 2x Spark number), three quick hits on the same spot (the
# numbers stack, never overlapping), then the enemy's Finesse save on the
# player (one readout: the HUD's save card) and a red number on the player.
func _stage_hits(player: Node) -> void:
	if player == null:
		return
	var fx: CombatFx = player.get(&"fx") as CombatFx
	var foe: Node2D = null
	var best: float = INF
	for e: Node in get_tree().get_nodes_in_group(&"enemies"):
		var n2: Node2D = e as Node2D
		if n2 != null and n2.global_position.distance_to((player as Node2D).global_position) < best:
			best = n2.global_position.distance_to((player as Node2D).global_position)
			foe = n2
	var at: Vector2 = (foe.global_position if foe != null else (player as Node2D).global_position + Vector2(60, 0)) + Vector2(0, -18)
	var crit := RollResult.new()
	crit.kind = &"attack"
	crit.natural = 20
	crit.is_crit = true
	Bus.roll_presented.emit(crit)
	fx.spark(at, HitFeedback.STYLE_CRIT, 1)
	fx.number(at + Vector2(10, -8), 34, true)
	for i: int in 3:
		fx.number(at + Vector2(10, -8), 7 + i)
	# The enemy's own save path. Its world SavePopup is switched off here the
	# way the Combat HUD lane asks combat_room.gd to (one save readout only).
	if foe != null and foe.has_method(&"roll_save"):
		var ctx: Object = foe.get(&"ctx") as Object
		if ctx != null and &"show_save_popups" in ctx:
			ctx.set(&"show_save_popups", false)
		foe.call(&"roll_save", &"finesse", 14, 0, &"half")
	var pp: Vector2 = (player as Node2D).global_position
	fx.number(pp + Vector2(0, -40), 9, false, false, true)


# Points the mouse at relic [param index] of the HUD strip, so its tooltip
# (name, rarity, stat chip, rules) opens for the shot.
func _hover_relic(index: int) -> void:
	var icons: Array[Node] = _hud.find_children("*", "RelicIcon", true, false)
	if icons.is_empty():
		return
	var icon: Control = icons[clampi(index, 0, icons.size() - 1)] as Control
	await get_tree().process_frame
	var at: Vector2 = icon.get_global_rect().get_center()
	var xf: Transform2D = icon.get_viewport().get_final_transform()
	get_viewport().warp_mouse(xf * at)
	var move := InputEventMouseMotion.new()
	move.position = at
	move.global_position = at
	get_viewport().push_input(move)
	await get_tree().create_timer(float(_args.get("hover-wait", "1.2"))).timeout


func _shot(name: String) -> void:
	var dir: String = str(_args.get("shots", "/tmp/hud_bench"))
	DirAccess.make_dir_recursive_absolute(dir)
	var img: Image = get_viewport().get_texture().get_image()
	var path: String = dir.path_join(name + ".png")
	img.save_png(path)
	var overlap: bool = false
	if _hud != null:
		var ps: Array[RollPopup] = _hud.popups()
		var at := PackedVector2Array()
		var sizes: Array[Vector2] = []
		for p: RollPopup in ps:
			at.append(p.position)
			sizes.append(p.size)
		overlap = PopupStack.any_overlap(at, sizes)
		print("HudBench: %s popups=%d overlap=%s" % [path, ps.size(), overlap])


func _find_hud(n: Node) -> Hud:
	if n == null:
		return null
	if n is Hud:
		return n as Hud
	for c: Node in n.get_children():
		var h: Hud = _find_hud(c)
		if h != null:
			return h
	return null
