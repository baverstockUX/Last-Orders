extends SceneTree
## Evidence (polish B 7.4): the live AudioDirector reacting to a real PauseMenu opening, a stinger under it and the menu closing.
## Prints AudioDirector.duck_state() four times a second.
var t: float = 0.0
var menu: Node
var stage: int = 0
func _process(delta: float) -> bool:
	t += delta
	var ad: Node = root.get_node_or_null(^"AudioDirector")
	if ad == null:
		if t > 2.0:
			print("no AudioDirector autoload"); return true
		return false
	if stage == 0 and t > 0.5:
		var gd: Node = root.get_node(^"GameData")
		gd.call("load_all")
		ad.call("use_data", gd.get("db"))
		print("# data loaded; AudioDirector.use_data(GameData.db)")
		menu = load("res://src/ui/menus/pause_menu.gd").new()
		root.add_child(menu)
		stage = 1
	elif stage == 1 and t > 0.7:
		menu.call("open"); print("open at %.2f" % t); stage = 2
	elif stage == 2 and t > 2.2:
		ad.call("play_stinger", &"stinger_defeat"); print("stinger at %.2f" % t); stage = 3
	elif stage == 3 and t > 3.2:
		menu.call("close"); print("close at %.2f" % t); stage = 4
	if int(t * 4.0) != int((t - delta) * 4.0):
		var d: Dictionary = ad.call("duck_state")
		print("%.2f\treasons=%s\tmusic_db=%.2f (target %.2f)\tambience_db=%.2f (target %.2f)" % [t, d["reasons"], d["music_db"], d["music_target_db"], d["ambience_db"], d["ambience_target_db"]])
	return t > 7.5
