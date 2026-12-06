extends Node
## Trailer capture helper (not shipped): loaded only through a local
## override.cfg autoload. With user arg --trailer-walk=<x1:s1,x2:s2,...>
## it walks the tavern player right, holding at each x for s seconds.

var _plan: Array = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--trailer-walk="):
			for step: String in a.trim_prefix("--trailer-walk=").split(","):
				var kv: PackedStringArray = step.split(":")
				_plan.append([kv[0].to_float(), kv[1].to_float()])
	if _plan.is_empty():
		return
	await get_tree().create_timer(2.5).timeout
	for step: Array in _plan:
		var target: float = step[0]
		var guard: int = 0
		while _player_x() < target and guard < 2000:
			Input.action_press(&"move_right")
			await get_tree().process_frame
			guard += 1
		Input.action_release(&"move_right")
		await get_tree().create_timer(step[1]).timeout


func _player_x() -> float:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return 0.0
	var p: Node = scene.find_child("Player", true, false)
	if p == null:
		for n: Node in scene.find_children("*", "CharacterBody2D", true, false):
			p = n
			break
	return (p as Node2D).global_position.x if p is Node2D else 0.0
