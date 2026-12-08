extends Node
## Debug bench for the tell rhythm evidence (art round 3, lane combat):
## starts a run, routes to a real combat room (the room's own debug args
## such as --room and --wave apply), waits for the first tell of
## --enemy=<id> (any enemy without it), then saves a frame every --step
## seconds (0.05) through the tell and a little past its release, with a
## JSON line per frame (tell time, imminent, rim colour and width, the
## enemy's image position) for the strip composer. Not routed and not
## shipped: run it directly, debug builds only.
## Art round 4: run it with Godot's [code]--fixed-fps 60[/code] so each
## rendered frame is exactly 1/60 s of game time however slowly the PNGs
## save; [code]--every=N[/code] keeps every Nth frame (1: all) and each line
## carries the game time in ms, the tell flash, and the enemy's drawn box.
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
	# Art round 4: wait on the body's telegraphed signal, so the first
	# frame kept is the tell's first (the first of its 2 flash frames).
	var hooked: Dictionary = {}
	var seen: Array = []
	while seen.is_empty() and waited < 25.0:
		# process_frame comes after the physics step that began the tell and
		# before its render, so that render is the first frame kept.
		await get_tree().process_frame
		waited += get_process_delta_time()
		for e: Node in get_tree().get_nodes_in_group(&"enemies"):
			var d: Variant = e.get(&"def")
			if want != "" and not (d is EnemyDef and (d as EnemyDef).id == want):
				continue
			if not hooked.has(e) and e.has_signal(&"telegraphed"):
				hooked[e] = true
				Signal(e, &"telegraphed").connect(func(b: Node, _a: Variant, _s: float) -> void: seen.append(b), CONNECT_ONE_SHOT)
	if not seen.is_empty():
		body = seen[0] as Node2D
		tel = body.get(&"telegraph") as Telegraph
	if tel == null:
		push_error("TellStripBench: no tell seen")
		get_tree().quit()
		return
	var dir: String = str(_args.get("shots", "/tmp/tell_strip"))
	DirAccess.make_dir_recursive_absolute(dir)
	var every: int = maxi(int(_args.get("every", "1")), 1)
	var frames: int = int(_args.get("frames", "48"))
	var log := FileAccess.open(dir.path_join("frames.jsonl"), FileAccess.WRITE)
	var f0: int = Engine.get_process_frames()
	var vis: EnemyVisual = body.get(&"visual") as EnemyVisual if is_instance_valid(body) else null
	var saved: int = 0
	var n: int = 0
	while saved < frames:
		await RenderingServer.frame_post_draw
		n += 1
		if (n - 1) % every != 0:
			continue
		var img: Image = get_viewport().get_texture().get_image()
		img.save_png(dir.path_join("f%02d.png" % saved))
		var vxf: Transform2D = get_viewport().get_final_transform() * get_viewport().get_canvas_transform()
		var xf: Transform2D = get_viewport().get_final_transform() * body.get_global_transform_with_canvas() if is_instance_valid(body) else Transform2D()
		var box: Rect2 = ReadabilityCapture.drawn_rect(body) if is_instance_valid(body) else Rect2()
		var ia: Vector2 = vxf * box.position
		var ib: Vector2 = vxf * box.end
		var rim: TellRim = tel.rim
		var flash: float = float(vis.material_fx.get_shader_parameter(&"flash_amount")) if vis != null and vis.material_fx != null else 0.0
		log.store_line(JSON.stringify({
			"i": saved, "frame": Engine.get_process_frames() - f0,
			"ms": roundi(float(Engine.get_process_frames() - f0) * 1000.0 / 60.0),
			"active": tel.is_active(),
			"imminent": tel.is_active() and tel.imminent(),
			"flash": flash > 0.0,
			"rim": rim.colour().to_html(false) if rim != null and tel.is_active() else "",
			"rim_px": rim.width_px() if rim != null and tel.is_active() else 0,
			"x": xf.origin.x, "y": xf.origin.y,
			"box": [minf(ia.x, ib.x), minf(ia.y, ib.y), maxf(ia.x, ib.x), maxf(ia.y, ib.y)],
		}))
		saved += 1
	log.close()
	print("TellStripBench: %d frames in %s" % [frames, dir])
	get_tree().quit()
