extends SceneTree
## Evidence harness (never shipped: _wip has a .gdignore): boots the game to
## the tavern on its in-memory demo profile, then for each requested patron
## walks the Newcomer beside them, opens their dialogue and saves a
## screenshot; plus plain walk-about shots. Hal is shown (his story flag is
## set on the demo profile only).
##
## xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-driver opengl3
##   --resolution 1920x1080 -s res://assets/art/_wip/tavern_cast/lane_a/talk_shot.gd
##   -- --route=tavern --tavern-runs=1 --tavern-quiet --out=/tmp/x --talk=mara,hal,pip --walk=250,462,820

var _out: String = "/tmp/castA/shots"
var _talk: PackedStringArray = []
var _walk: PackedStringArray = []


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.trim_prefix("--out=")
		elif a.begins_with("--talk="):
			_talk = a.trim_prefix("--talk=").split(",", false)
		elif a.begins_with("--walk="):
			_walk = a.trim_prefix("--walk=").split(",", false)
	DirAccess.make_dir_recursive_absolute(_out)
	change_scene_to_file("res://src/app/boot.tscn")
	_run.call_deferred()


func _find_tavern(n: Node) -> Node:
	if n.has_method(&"tap_targets") and n.has_method(&"_talk"):
		return n
	for c: Node in n.get_children():
		var t: Node = _find_tavern(c)
		if t != null:
			return t
	return null


func _wait(s: float) -> void:
	await create_timer(s).timeout


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = root.get_viewport().get_texture().get_image()
	img.save_png(_out.path_join(name + "_3x.png"))
	var small: Image = img.duplicate()
	small.resize(img.get_width() / 3, img.get_height() / 3, Image.INTERPOLATE_NEAREST)
	small.save_png(_out.path_join(name + "_1x.png"))
	print("talk_shot: saved ", name)


func _run() -> void:
	var tv: Variant = null
	for i: int in 200:
		await _wait(0.1)
		tv = _find_tavern(root)
		if tv != null and tv.get(&"_player") != null:
			break
	if tv == null:
		push_error("talk_shot: no tavern")
		quit(1)
		return
	tv.flags.set_value("brenna_brother_found", true)
	tv._refresh()
	await _wait(1.5)
	for x: String in _walk:
		tv._player.position.x = float(x) - 40.0
		tv._camera.position.x = float(x)
		tv._camera.reset_smoothing()
		await _wait(2.5)
		await _shot("walk_%s" % x)
	for id: String in _talk:
		tv._player.position.x = tv._station_x(id) - 36.0
		tv._camera.reset_smoothing()
		await _wait(1.6)
		tv._talk(id)
		await _wait(2.2)
		if tv._view.is_typing():
			tv._view.complete_line()
		await _wait(0.3)
		await _shot("talk_%s" % id)
		# the same moment with the dialogue box hidden: the box covers the
		# bottom third, so this is the only way to see the talk loop itself
		var box: Variant = tv._view
		if box is CanvasLayer:
			(box as CanvasLayer).visible = false
			await _wait(0.25)
			await _shot("talk_%s_nobox" % id)
			(box as CanvasLayer).visible = true
		tv._end_talk()
		await _wait(0.5)
	quit(0)
