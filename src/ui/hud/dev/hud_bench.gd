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
## phase change), banner (a room banner). Options: --hud-scale=125|150,
## --text=125|150, --on=<setting>[,<setting>] (switch toggles on, e.g.
## reduce_motion,reduce_flashing,colourblind_palette), --off=<setting>[,...]
## (switch toggles off, e.g. damage_numbers), --roll-speed=normal|fast|instant,
## --at=<s,s,...> (shot
## times in seconds after the moment), --name=<prefix>, --shots=<dir>.

var _args: Dictionary = {}
var _hud: Hud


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
	run.spell_id = "firebolt"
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
	match moment:
		"low":
			var h: Health = player.get(&"health") as Health if player != null else null
			if h != null:
				h.apply(h.hp - maxi(1, roundi(h.max_hp * 0.18)))
		"crit_save":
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
		"banner":
			_hud.show_banner("Room cleared")
		"normal":
			RunState.data.luck += 1
			RunState.data.gold += 9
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
