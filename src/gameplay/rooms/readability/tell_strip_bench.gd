extends Node
## Debug bench for the tell rhythm evidence (art round 3, lane combat):
## starts a run, routes to a real combat room (the room's own debug args
## such as --room and --wave apply), waits for the first tell of
## --enemy=<id> (any enemy without it), then saves a frame every --step
## seconds (0.05) through the tell and a little past its release, with a
## JSON line per frame (tell time, imminent, rim colour and width, the
## enemy's image position) for the strip composer. Not routed and not
## shipped: run it directly, debug builds only.
## [codeblock]
## godot --path . res://src/gameplay/rooms/readability/tell_strip_bench.tscn -- \
##     --room=a1_fight_cask_hall --act=1 --seed=7 --wave=cellar_grunt \
##     --enemy=cellar_grunt --shots=/tmp/strip
## [/codeblock]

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
	if _args.has("on"):
		for key: String in str(_args["on"]).split(",", false):
			Profile.data.set_setting(key, true)
	AccessibilityApplier.new(preload("res://assets/ui/theme.tres")).apply(Profile.data.effective_settings())
	var run := RunData.new()
	run.run_id = 7
	run.run_seed = int(_args.get("seed", "7"))
	run.status = RunData.STATUS_ACTIVE
	run.act = int(_args.get("act", "1"))
	run.row = 3
	run.level = 3
	run.hp = 400
	run.max_hp = 400
	run.weapon_id = "shortsword"
	run.spell_id = ""
	run.node_state = {"kind": "fight", "act": run.act, "row": run.row}
	RunState.begin(run)


func _start() -> void:
	var tree: SceneTree = get_tree()
	tree.root.remove_child(self)
	SceneRouter.add_overlay(self)
	tree.current_scene = null
	SceneRouter.go(&"combat_room")
	await SceneRouter.scene_changed
	var want: String = str(_args.get("enemy", ""))
	var body: Node2D = null
	var tel: Telegraph = null
	var waited: float = 0.0
	while tel == null and waited < 25.0:
		await get_tree().physics_frame
		waited += get_physics_process_delta_time()
		for e: Node in get_tree().get_nodes_in_group(&"enemies"):
			var d: Variant = e.get(&"def")
			if want != "" and not (d is EnemyDef and (d as EnemyDef).id == want):
				continue
			var t: Variant = e.get(&"telegraph")
			if t is Telegraph and (t as Telegraph).is_active():
				body = e as Node2D
				tel = t
				break
	if tel == null:
		push_error("TellStripBench: no tell seen")
		get_tree().quit()
		return
	var dir: String = str(_args.get("shots", "/tmp/tell_strip"))
	DirAccess.make_dir_recursive_absolute(dir)
	var step: float = float(_args.get("step", "0.05"))
	var frames: int = int(_args.get("frames", "16"))
	var log := FileAccess.open(dir.path_join("frames.jsonl"), FileAccess.WRITE)
	var t0: int = Time.get_ticks_msec()
	for i: int in frames:
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		img.save_png(dir.path_join("f%02d.png" % i))
		var xf: Transform2D = get_viewport().get_final_transform() * body.get_global_transform_with_canvas() if is_instance_valid(body) else Transform2D()
		var rim: TellRim = tel.rim
		log.store_line(JSON.stringify({
			"i": i, "ms": Time.get_ticks_msec() - t0, "active": tel.is_active(),
			"imminent": tel.is_active() and tel.imminent(),
			"rim": rim.colour().to_html(false) if rim != null and tel.is_active() else "",
			"rim_px": rim.width_px() if rim != null and tel.is_active() else 0,
			"x": xf.origin.x, "y": xf.origin.y,
		}))
		await get_tree().create_timer(step, true, false, true).timeout
	log.close()
	print("TellStripBench: %d frames in %s" % [frames, dir])
	get_tree().quit()
