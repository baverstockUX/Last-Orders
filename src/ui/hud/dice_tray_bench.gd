extends Node
## Debug bench for the dice tray's evidence (production/qa/evidence/scorecard/
## dice-tray/): starts a run, routes to a real combat room (room, player,
## enemies, HUD, key strip), sets the tray and saves screenshots. Not routed
## and not shipped: run it directly, debug builds only.
## [codeblock]
## godot --path . res://src/ui/hud/dice_tray_bench.tscn -- --tray=20 --shots=/tmp/tray --name=crit
## [/codeblock]
## Options: --tray=<n>[,<n>] (the waiting dice, front first; two numbers
## show two dice), --dice=2 (balance.d20.tray.dice for the night),
## --luck=<n> (Luck held), --push (spend Luck on the tray: shots at --at
## seconds after the press catch the reroll), --swing (press attack once
## first, so a die is used and the next rolls in), --at=<s,s,...> (shot
## times after staging), --on=<setting>[,...] (e.g. reduce_motion,
## reduce_flashing, colourblind_palette), --hud-scale=<pct>, --text=<pct>,
## --pad (show pad glyphs), --loaded (hold the Loaded Die: fumbles on 1 or 2),
## --use (stand beside the nearest enemy and swing, spending the front die
## on it: with --tray=1 the glancing blow shows), --name=<prefix>,
## --shots=<dir>, --crop (also save the top-left corner at
## 3x for a close look).

var _args: Dictionary = {}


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
	AccessibilityApplier.new(preload("res://assets/ui/theme.tres")).apply(Profile.data.effective_settings())
	if _args.has("dice"):
		(db.balance("d20")["tray"] as Dictionary)["dice"] = int(_args["dice"])
	var run := RunData.new()
	run.run_id = 7
	run.run_seed = 20261207
	run.status = RunData.STATUS_ACTIVE
	run.act = 1
	run.row = 3
	run.level = 3
	run.xp = 61
	run.gold = 54
	run.luck = int(_args.get("luck", "2"))
	run.hp = 110
	run.max_hp = 110
	run.weapon_id = "shortsword"
	run.spell_id = ""
	if _args.has("loaded"):
		run.relics = [{"id": "the_loaded_die", "state": {}}]
	run.node_state = {"kind": "fight", "act": 1, "row": run.row}
	RunState.begin(run)


func _start() -> void:
	var tree: SceneTree = get_tree()
	tree.root.remove_child(self)
	SceneRouter.add_overlay(self)
	tree.current_scene = null
	SceneRouter.go(&"combat_room")
	await SceneRouter.scene_changed
	await get_tree().create_timer(float(_args.get("settle", "1.6"))).timeout
	if _args.has("pad"):
		SceneRouter.input_service.set_scheme(InputService.SCHEME_GAMEPAD)
	var player: Node = get_tree().get_first_node_in_group(&"player")
	var tray: Variant = player.get(&"dice_tray") if player != null else null
	if not (tray is DiceTray):
		push_error("DiceTrayBench: the player has no dice tray")
		get_tree().quit()
		return
	var t: DiceTray = tray
	if _args.has("swing"):
		Input.action_press(&"attack")
		await get_tree().physics_frame
		await get_tree().physics_frame
		Input.action_release(&"attack")
		await get_tree().create_timer(0.5).timeout
	if _args.has("tray"):
		t.set_dice(Array(str(_args["tray"]).split(",", false)).map(func(v: String) -> int: return int(v)))
		await get_tree().create_timer(0.4).timeout
	if _args.has("use"):
		await _use_on_nearest(player)
	if _args.has("push"):
		player.call(&"push_luck")
	var times: PackedStringArray = str(_args.get("at", "0.5")).split(",", false)
	var elapsed: float = 0.0
	for i: int in times.size():
		var at: float = float(times[i])
		if at > elapsed:
			await get_tree().create_timer(at - elapsed).timeout
			elapsed = at
		_shot("%s_%d" % [str(_args.get("name", "tray")), i])
	print("DiceTrayBench: tray=%s luck=%d" % [t.dice(), RunState.data.luck])
	get_tree().quit()


func _use_on_nearest(player: Node) -> void:
	var body: Node2D = player as Node2D
	var best: Node2D = null
	for e: Node in get_tree().get_nodes_in_group(&"enemies"):
		if e is Node2D and (best == null or body.global_position.distance_to((e as Node2D).global_position) < body.global_position.distance_to(best.global_position)):
			best = e as Node2D
	if best != null:
		var side: float = -1.0 if best.global_position.x > 200.0 else 1.0
		body.global_position = best.global_position + Vector2(side * 34.0, 0.0)
		var motor: Object = player.get(&"motor") as Object
		if motor != null:
			motor.set(&"facing", -int(side))
		await get_tree().physics_frame
	Input.action_press(&"attack")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release(&"attack")


func _shot(shot_name: String) -> void:
	var dir: String = str(_args.get("shots", "/tmp/dice_tray_bench"))
	DirAccess.make_dir_recursive_absolute(dir)
	var img: Image = get_viewport().get_texture().get_image()
	img.save_png(dir.path_join(shot_name + ".png"))
	if _args.has("crop"):
		var w: int = img.get_width()
		var region := Rect2i(0, roundi(img.get_height() * 0.12), roundi(w * 0.3), roundi(img.get_height() * 0.25))
		var c: Image = img.get_region(region)
		c.resize(region.size.x * 2, region.size.y * 2, Image.INTERPOLATE_NEAREST)
		c.save_png(dir.path_join(shot_name + "_close.png"))
	print("DiceTrayBench: %s" % dir.path_join(shot_name + ".png"))
