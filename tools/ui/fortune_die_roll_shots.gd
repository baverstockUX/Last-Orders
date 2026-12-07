extends SceneTree
# Debug capture for production/qa/evidence/ui/d20-roll: Ysolde's die mid-roll.
# xvfb-run godot --path . -s tools/ui/fortune_die_roll_shots.gd -- <out dir>
# event check die mid-tumble, into the folder given after --.
var out_dir: String

func _init() -> void:
	out_dir = OS.get_cmdline_user_args()[0]
	_run.call_deferred()

func _run() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#2A1230")
	bg.size = Vector2(640, 360)
	root.add_child(bg)
	var dies: Array[FortuneDie] = []
	for i: int in 3:
		var d := FortuneDie.new()
		d.position = Vector2(10 + i * 210, 100)
		d.size = Vector2(200, 170)
		d.set_process(false)
		root.add_child(d)
		dies.append(d)
	await process_frame
	for d: FortuneDie in dies:
		d.set_process(false)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var ks: Array[float] = [0.08, 0.22, 0.45]
	for i: int in 3:
		dies[i].throw(14, rng)
		var n: int = 30
		for f: int in n:
			dies[i]._process(dies[i].tumble_s * ks[i] / float(n))
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png(out_dir.path_join("fortune_die_rolling_3frames.png"))
	# A strip of 12 consecutive frames of one throw, 1x crop of the die.
	var strip := Image.create_empty(12 * 200, 170, false, Image.FORMAT_RGBA8)
	var d0: FortuneDie = dies[0]
	d0.throw(9, rng)
	for f: int in 12:
		d0._process(d0.tumble_s / 14.0)
		await process_frame
		await process_frame
		var full: Image = root.get_texture().get_image()
		var sx: float = float(full.get_width()) / 640.0
		var crop: Image = full.get_region(Rect2i(roundi(10 * sx), roundi(100 * sx), roundi(200 * sx), roundi(170 * sx)))
		crop.resize(200, 170, Image.INTERPOLATE_NEAREST)
		strip.blit_rect(crop, Rect2i(0, 0, 200, 170), Vector2i(f * 200, 0))
	strip.save_png(out_dir.path_join("fortune_die_roll_strip.png"))
	quit()
