extends SceneTree
## Evidence log for the volume ducks (polish B 7.4): drives a [DuckStack]
## configured from the shipped data/balance/audio.json through a pause,
## a stinger under the pause, resume, and a panel, at 60 steps a second,
## and prints the music and ambience duck levels every quarter second.
## Run: godot --headless --path . -s res://tools/audio/duck_log.gd > out.txt

const STEP_S: float = 1.0 / 60.0
const LOG_EVERY: int = 15
## [time s, action, reason, seconds (hold_for only)]
const SCRIPT: Array = [
	[0.5, "hold", &"pause", 0.0],
	[2.0, "hold_for", &"stinger", 3.2],
	[3.0, "release", &"pause", 0.0],
	[7.0, "hold", &"panel", 0.0],
	[8.5, "hold", &"dialogue", 0.0],
	[9.5, "release", &"panel", 0.0],
	[10.5, "release", &"dialogue", 0.0],
]
const END_S: float = 12.5


func _init() -> void:
	var root: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/audio.json"))
	var audio: Dictionary = root["audio"]
	var ducks := DuckStack.new()
	ducks.configure(audio.get("duck", {}), (audio.get("ambience", {}) as Dictionary).get("duck", {}))
	print("# DuckStack over pause, stinger under pause, resume, panel, dialogue under panel")
	print("# shipped balance.audio.duck and balance.audio.ambience.duck; levels in dB added to each player's own level")
	print("# (after its volume_db and the scene trim), so the duck composes with both.")
	print("t_s\tevent\treasons\tmusic_db\tmusic_target\tambience_db\tambience_target")
	var frames: int = int(roundf(END_S / STEP_S))
	var next: int = 0
	for f: int in frames + 1:
		var t: float = float(f) * STEP_S
		var event: String = ""
		while next < SCRIPT.size() and t + 0.0001 >= float(SCRIPT[next][0]):
			var s: Array = SCRIPT[next]
			match str(s[1]):
				"hold":
					ducks.hold(s[2])
				"hold_for":
					ducks.hold_for(s[2], float(s[3]))
				"release":
					ducks.release(s[2])
			event += "%s %s " % [s[1], s[2]]
			next += 1
		if f % LOG_EVERY == 0 or not event.is_empty():
			print("%.2f\t%s\t%s\t%.2f\t%.2f\t%.2f\t%.2f" % [t, event.strip_edges() if not event.is_empty() else "-",
				",".join(ducks.reasons().map(func(r: StringName) -> String: return String(r))) if not ducks.reasons().is_empty() else "none",
				ducks.music_db(), ducks.music_target_db(), ducks.ambience_db(), ducks.ambience_target_db()])
		ducks.step(STEP_S)
	quit()
