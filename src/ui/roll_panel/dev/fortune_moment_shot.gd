extends SceneTree
## Debug capture for production/qa/evidence/polish-a/p1/dice: Ysolde's
## Fortune die on her velvet cloth, a moment after it lands on a natural 20
## or a natural 1 (the real FortuneDie, its NaturalBurst and the shipped
## balance.d20.moments). Not shipped: run it directly.
## [codeblock]
## xvfb-run godot --path . --rendering-driver opengl3 --resolution 1280x720 -s res://src/ui/roll_panel/dev/fortune_moment_shot.gd -- <face> <seconds into the moment> <out.png>
## [/codeblock]

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var face: int = int(args[0])
	var at: float = float(args[1])
	var data: Node = root.get_node(^"GameData")
	data.call(&"load_all")
	var holder := Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.theme = preload("res://assets/ui/theme.tres")
	root.add_child(holder)
	var bg := TextureRect.new()
	bg.texture = load("res://assets/art/backgrounds/act1/far.png") as Texture2D
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.modulate = Color(0.45, 0.4, 0.5)
	holder.add_child(bg)
	var frame := PanelContainer.new()
	frame.theme_type_variation = &"PanelOak"
	frame.position = Vector2(140, 60)
	holder.add_child(frame)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 12)
	frame.add_child(row)
	var cloth := PanelContainer.new()
	cloth.theme_type_variation = &"PanelFelt"
	row.add_child(cloth)
	var die := FortuneDie.new()
	cloth.add_child(die)
	var words := VBoxContainer.new()
	words.custom_minimum_size = Vector2(140, 0)
	row.add_child(words)
	for text: String in ["Ysolde's Fortune Roll", "%s   Row %d" % [NaturalMoment.plaque_text(NaturalMoment.kind_of(face)), face]]:
		var l := Label.new()
		l.theme_type_variation = &"LabelBody"
		l.text = text
		words.add_child(l)
	await process_frame
	await process_frame
	die.set_process(false)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	die.throw(face, rng)
	# Land it, then run the moment to the asked time in small steps.
	die._process(die.tumble_s + 0.01)
	var burst: NaturalBurst = null
	for c: Node in die.get_children():
		if c is NaturalBurst:
			burst = c
	burst.self_driven = false
	var t: float = 0.0
	while t < at:
		die._process(0.02)
		burst.advance(0.02)
		t += 0.02
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png(args[2])
	quit()
