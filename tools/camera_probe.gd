extends Node
## Run: override.cfg [autoload] CameraProbe="*res://tools/camera_probe.gd", then
## godot --path . -- --route=combat_room --room=<id> --autoplay --probe=<dir>;
## summarise with python3 tools/camera_probe_stats.py <dir>/cam.csv.
## QA capture helper (not shipped: only loaded through override.cfg): logs the combat camera every
## physics frame and saves screenshots at fixed times.
var _t: float = 0.0
var _f: FileAccess
var _dir: String = ""
var _shots: Array = [4.0, 7.0, 10.0, 13.0]
var _last: Vector2 = Vector2.INF

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--probe="):
			_dir = a.trim_prefix("--probe=")
	if _dir != "":
		_f = FileAccess.open(_dir + "/cam.csv", FileAccess.WRITE)
		_f.store_line("t,x,y,zoom")

func _physics_process(delta: float) -> void:
	if _f == null:
		return
	var cam: Camera2D = get_viewport().get_camera_2d()
	if cam == null or not (cam is RoomCamera):
		return
	_t += delta
	var c: Vector2 = cam.get_screen_center_position()
	_f.store_line("%.4f,%.2f,%.2f,%.4f" % [_t, c.x, c.y, cam.zoom.x])
	if not _shots.is_empty() and _t >= float(_shots[0]):
		var s: float = _shots.pop_front()
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(_dir + "/shot_%02d.png" % int(s))
