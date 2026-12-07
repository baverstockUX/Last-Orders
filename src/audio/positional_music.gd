class_name PositionalMusic
extends AudioStreamPlayer2D
## Music that comes from a place in the world (Tobin's lute in the tavern).
##
## Plays on the Music bus, so the Music volume setting applies. Loudness
## follows [MusicProximity] from the horizontal distance to
## [member listener] (the Newcomer): full beside the source, quieter across
## the room, never silent. Godot's own distance attenuation is switched off
## (the curve replaces it); its stereo panning stays on, scaled by
## [code]panning_strength[/code], and an [AudioListener2D] that follows the
## listener makes the pan relative to the Newcomer rather than the camera.
## The global music duck ([code]AudioDirector.music_duck_db()[/code]) is
## added on top, and [method fade_in] / [method fade_out] give smooth starts
## and exits (it fades by itself when [code]SceneRouter[/code] starts a
## transition, and keeps running while the tree is paused for it).
##
## Loops and song changes go through a [MusicLoop] on two voices: this
## player and a partner child at the same spot with the same settings. On
## the web build each loop is spliced inside the file's baked twin (Web Audio
## restarts a looping sample with a gap); song changes are spliced
## everywhere. [method start_songs] plays a set of songs that change through
## their exits ([code]balance.audio.music_loop[/code]). Each voice has a
## [VoiceClock] (the web build reports a new voice's position a second late).
##
## Usage:
## [codeblock]
## var music := PositionalMusic.new()
## add_child(music)
## music.configure(GameData.db.balance("audio").get("lute", {}), AudioDirector, player)
## music.start(AudioDirector.cues.stream(&"music_tavern"), 0.0)
## # or several songs, chosen at each pass:
## music.start_songs(&"music_tavern", 0.0, 2.5, loop, func(cue: StringName) -> AudioStream: return load(path_of(cue)))
## [/codeblock]

## Distance curve.
var curve := MusicProximity.new()
## The node whose distance sets the level and the pan (null: full level).
var listener: Node2D = null
## Extra level in dB on top of the cue's own (the 2D pan law's make-up).
var makeup_db: float = 0.0
## Seconds of the fade when a scene transition starts.
var exit_fade_s: float = 0.25

## Loop rules (balance.audio.music_loop): set by [method configure].
var loop_cfg: Dictionary = {}

var _audio: Node = null
var _partner: AudioStreamPlayer2D
var _loop := MusicLoop.new()
var _clocks: Array[VoiceClock] = [VoiceClock.new(OS.has_feature("web")), VoiceClock.new(OS.has_feature("web"))]
var _stream_for: Callable = Callable()
var _prepared: Dictionary = {}
var _held: Dictionary = {}
var _base_db: float = 0.0
var _distance_db: float = 0.0
var _fade: float = 0.0
var _fade_tween: Tween
var _listener2d: AudioListener2D


## Reads the tuning from [param cfg] (balance.audio.lute: near_px, rolloff,
## floor_db, smoothing_s, panning_strength, makeup_db) and takes the
## [param audio] director (for the duck, and its
## [code]music_loop_config()[/code] for the loop rules) and the
## [param who_listens] node.
func configure(cfg: Dictionary, audio: Node, who_listens: Node2D) -> void:
	curve = MusicProximity.new(cfg)
	_audio = audio
	listener = who_listens
	panning_strength = _f(cfg, "panning_strength", 1.0)
	makeup_db = _f(cfg, "makeup_db", 0.0)
	exit_fade_s = _f(cfg, "exit_fade_s", exit_fade_s)
	if audio != null and audio.has_method(&"music_loop_config"):
		var v: Variant = audio.call(&"music_loop_config")
		loop_cfg = v if v is Dictionary else {}
	var tuned := VoiceClock.from_config(loop_cfg, OS.has_feature("web"))
	for c: VoiceClock in _clocks:
		c.lag_s = tuned.lag_s
		c.resync_s = tuned.resync_s
		c.floor_margin_s = tuned.floor_margin_s
	if _partner != null:
		_partner.panning_strength = panning_strength


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	bus = &"Music"
	# The curve does the distance law; Godot's would reach silence at max_distance.
	attenuation = 0.0
	max_distance = 1.0e6
	_partner = AudioStreamPlayer2D.new()
	_partner.name = "Partner"
	_partner.process_mode = Node.PROCESS_MODE_ALWAYS
	_partner.bus = bus
	_partner.attenuation = attenuation
	_partner.max_distance = max_distance
	_partner.panning_strength = panning_strength
	_partner.area_mask = area_mask
	_partner.volume_db = -80.0
	add_child(_partner)
	_listener2d = AudioListener2D.new()
	_listener2d.top_level = true
	add_child(_listener2d)
	if listener != null:
		_listener2d.make_current()
	var router: Node = get_node_or_null(^"/root/SceneRouter")
	if router != null and router.has_signal(&"transition_started"):
		router.connect(&"transition_started", func(_id: StringName) -> void: fade_out(exit_fade_s))
	if OS.has_feature("web"):
		RenderingServer.frame_post_draw.connect(_on_frame_drawn)


## Starts [param s] looping at [param cue_db], fading in over
## [param fade_in_s] seconds. A null stream plays nothing.
func start(s: AudioStream, cue_db: float, fade_in_s: float = 1.5) -> void:
	if s == null:
		return
	var key: StringName = &"stream"
	var info: Dictionary = MusicLoop.stream_info(s, true)
	start_songs(key, cue_db, fade_in_s, new_loop(func(_c: StringName) -> Dictionary: return info),
		func(_c: StringName) -> AudioStream: return s)


## Starts cue [param first] at [param cue_db], fading in over
## [param fade_in_s] seconds, looping and changing song as [param loop]
## says (its [code]chooser[/code] picks the next song at each pass).
## [param stream_for] returns the stream of a cue. Nothing plays when the
## first cue has no stream.
func start_songs(first: StringName, cue_db: float, fade_in_s: float, loop: MusicLoop, stream_for: Callable) -> void:
	_stream_for = stream_for
	if _stream(first) == null:
		return
	_loop = loop
	_prepared.clear()
	_base_db = cue_db
	_distance_db = _target_distance_db()
	_fade = 0.0
	_run(_loop.start(first, 0.0))
	_apply()
	fade_in(fade_in_s)


## A [MusicLoop] for this player: [member loop_cfg]'s rules, spliced by
## hand on the web build (or as [code]managed[/code] says), with
## [param track_info] (see [MusicLoop]).
func new_loop(track_info: Callable) -> MusicLoop:
	var ml := MusicLoop.new(loop_cfg, track_info)
	ml.manage_self = MusicLoop.manages(str(loop_cfg.get("managed", "web")), OS.has_feature("web"))
	return ml


## Loads the streams of [param cues] now and keeps them while this player
## lives. On the web build each also becomes a Web Audio sample now: Godot
## decodes the whole file to do that, which stalls the game for a moment, so
## it belongs while the scene loads, not at a song change.
func hold(cues: Array[StringName]) -> void:
	for c: StringName in cues:
		var s: AudioStream = _stream(c)
		if s == null:
			continue
		_held[c] = s
		_register(s)


## True while either voice plays.
func is_sounding() -> bool:
	return playing or (_partner != null and _partner.playing)


## Seconds into the file of the voice that carries the music.
func song_position() -> float:
	var slot: int = _loop.active_slot()
	var v: AudioStreamPlayer2D = _voice(slot)
	if v == null or not v.playing:
		return 0.0
	return _clocks[slot].position(VoiceClock.now(), v.get_playback_position(), VoiceClock.current_frame())


## The cue that carries the music now (&"" when silent).
func current_cue() -> StringName:
	return _loop.active_cue()


## The loop driving the two voices (for evidence and checks).
func music_loop() -> MusicLoop:
	return _loop


## Fades to full level over [param seconds].
func fade_in(seconds: float) -> void:
	_tween_fade(1.0, seconds)


## Fades to silence over [param seconds] and stops.
func fade_out(seconds: float) -> void:
	if not is_sounding():
		return
	_tween_fade(0.0, seconds)


## The current fade factor (0 silent to 1 full).
func fade_level() -> float:
	return _fade


## The level from distance alone, in dB (smoothed).
func distance_db() -> float:
	return _distance_db


func _exit_tree() -> void:
	_stop_all()
	if RenderingServer.frame_post_draw.is_connected(_on_frame_drawn):
		RenderingServer.frame_post_draw.disconnect(_on_frame_drawn)


func _process(delta: float) -> void:
	if listener != null and is_instance_valid(listener):
		_listener2d.global_position = listener.global_position
	_distance_db = curve.follow(_distance_db, _target_distance_db(), delta)
	if _loop.state() != MusicLoop.IDLE and _partner != null:
		var now: float = VoiceClock.now()
		var f: int = VoiceClock.current_frame()
		var pos: Array = [_clocks[0].position(now, get_playback_position(), f),
			_clocks[1].position(now, _partner.get_playback_position(), f)]
		_run(_loop.step(delta, pos, [playing, _partner.playing]))
	_apply()


func _target_distance_db() -> float:
	if listener == null or not is_instance_valid(listener):
		return 0.0
	return curve.gain_db(listener.global_position.x - global_position.x)


func _apply() -> void:
	var duck: float = 0.0
	if _audio != null and is_instance_valid(_audio) and _audio.has_method(&"music_duck_db"):
		duck = float(_audio.call(&"music_duck_db"))
	# Equal-power fade shape, like the director's decks.
	var amp: float = sin(clampf(_fade, 0.0, 1.0) * PI * 0.5)
	var level: float = _base_db + makeup_db + _distance_db + duck
	volume_db = level + linear_to_db(maxf(amp * _loop.gain(0), 0.0001))
	if _partner != null:
		_partner.volume_db = level + linear_to_db(maxf(amp * _loop.gain(1), 0.0001))


# Carries out the loop's commands on the two voices.
func _run(cmds: Array[Dictionary]) -> void:
	var fresh: bool = true
	for c: Dictionary in cmds:
		match str(c["op"]):
			"play":
				var voice: AudioStreamPlayer2D = _voice(int(c["slot"]))
				var s: AudioStream = _stream(StringName(c["cue"]))
				if voice == null or s == null:
					continue
				if voice.stream != s:
					voice.stream = s
				var from: float = maxf(0.0, float(c["from_s"]))
				voice.play(from)
				_clocks[int(c["slot"])].start(from, VoiceClock.now(), VoiceClock.current_frame())
			"stop":
				var voice: AudioStreamPlayer2D = _voice(int(c["slot"]))
				if voice != null:
					voice.stop()
					voice.stream = null
				_clocks[int(c["slot"])].stop()
			"prepare":
				# Load the next cue now (and on the web build turn it into a
				# Web Audio sample now) so the splice later costs nothing.
				if fresh:
					_prepared.clear()
					fresh = false
				var s: AudioStream = _stream(StringName(c["cue"]))
				if s != null:
					_prepared[StringName(c["cue"])] = s
					_register(s)


# Web build: the frame that started a voice has ended, so it starts now.
func _on_frame_drawn() -> void:
	var now: float = VoiceClock.now()
	for c: VoiceClock in _clocks:
		c.stamp(now)


func _voice(slot: int) -> AudioStreamPlayer2D:
	return self if slot == 0 else _partner


func _stream(cue: StringName) -> AudioStream:
	if _held.has(cue):
		return _held[cue]
	if _prepared.has(cue):
		return _prepared[cue]
	if not _stream_for.is_valid():
		return null
	var v: Variant = _stream_for.call(cue)
	return v as AudioStream if v is AudioStream else null


# Web build: makes [param s] a Web Audio sample now if it is not one yet.
static func _register(s: AudioStream) -> void:
	if OS.has_feature("web") and not AudioServer.is_stream_registered_as_sample(s):
		AudioServer.register_stream_as_sample(s)


func _stop_all() -> void:
	_loop.stop()
	_prepared.clear()
	stop()
	if _partner != null:
		_partner.stop()
		_partner.stream = null
	for c: VoiceClock in _clocks:
		c.stop()


func _tween_fade(target: float, seconds: float) -> void:
	if _fade_tween != null:
		_fade_tween.kill()
	if seconds <= 0.0:
		_fade = target
		if target <= 0.0:
			_stop_all()
		return
	_fade_tween = create_tween()
	_fade_tween.tween_property(self, "_fade", target, seconds * absf(target - _fade) if absf(target - _fade) > 0.0 else 0.01)
	if target <= 0.0:
		_fade_tween.tween_callback(_stop_all)


static func _f(cfg: Dictionary, key: String, fallback: float) -> float:
	var v: Variant = cfg.get(key, fallback)
	return float(v) if (v is float or v is int) else fallback
