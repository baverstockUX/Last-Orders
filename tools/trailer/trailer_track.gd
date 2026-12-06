extends Node
## Trailer capture helper (not shipped): loaded only through a local
## override.cfg autoload. With user arg --trailer-track=<csv path> it writes
## one line per rendered frame: frame, player x, y, nearest enemy x, y, in
## window pixels (the 640 x 360 canvas scaled to the window), so the trailer
## edit can frame each shot on the hero.

var _file: FileAccess
var _frame: int = 0


func _ready() -> void:
	process_priority = 1000
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--trailer-track="):
			_file = FileAccess.open(a.trim_prefix("--trailer-track="), FileAccess.WRITE)
			_file.store_line("frame,px,py,ex,ey")


func _process(_delta: float) -> void:
	if _file == null:
		return
	var scale: float = float(get_window().size.y) / 360.0
	var ct: Transform2D = get_viewport().get_canvas_transform()
	var px: float = -1.0
	var py: float = -1.0
	var ex: float = -1.0
	var ey: float = -1.0
	var p: Node2D = get_tree().get_first_node_in_group(&"player") as Node2D
	if p != null:
		var sp: Vector2 = ct * p.global_position * scale
		px = sp.x
		py = sp.y
		var best: float = INF
		for n: Node in get_tree().get_nodes_in_group(&"enemies"):
			var e: Node2D = n as Node2D
			if e == null or not e.is_visible_in_tree():
				continue
			var d: float = e.global_position.distance_to(p.global_position)
			if d < best:
				best = d
				var se: Vector2 = ct * e.global_position * scale
				ex = se.x
				ey = se.y
	_file.store_line("%d,%.0f,%.0f,%.0f,%.0f" % [_frame, px, py, ex, ey])
	_frame += 1
	if _frame % 30 == 0:
		_file.flush()
