extends SceneTree
## Evidence helper (never shipped: _wip has a .gdignore): saves the old
## procedural placeholder (PixelFigures) for each patron id as a PNG, so the
## before and after can sit side by side.
## godot --headless --path . -s res://assets/art/_wip/tavern_cast/lane_a/placeholder_dump.gd -- --out=/tmp/x mara hal pip


func _initialize() -> void:
	var out: String = "/tmp/castA/placeholder"
	var ids: PackedStringArray = []
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		else:
			ids.append(a)
	DirAccess.make_dir_recursive_absolute(out)
	var pf: GDScript = load("res://src/meta/tavern/pixel_figures.gd")
	for id: String in ids:
		var tex: Texture2D = pf.texture(id)
		var img: Image = tex.get_image()
		img.save_png(out.path_join("placeholder_%s.png" % id))
		var off: Vector2 = pf.offset(id)
		print("placeholder ", id, " size ", img.get_size(), " offset ", off)
	quit(0)
