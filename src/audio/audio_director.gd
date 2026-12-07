extends Node
## Autoload `AudioDirector` (8 of 8): bus volumes, music and pooled SFX.
##
## Every call is safe when a cue or its file is missing (it plays nothing).
## Buses Music, SFX and Ambience (and AmbienceRain, the rain's muffled
## sub-bus of Ambience) are created at start when the project has no bus
## layout yet. Volumes are whole percentages 0 to 100
## (save-and-settings.md).
##
## Music runs on two decks with an equal-power crossfade ([MusicCrossfade]).
## The same track asked for again keeps playing (the map, rooms and events of
## an act share one continuous track); a track that is fading out and asked
## for again fades back in rather than restarting. Scene changes pick music
## by themselves: when [code]SceneRouter[/code] starts a transition, the
## target scene's entry in [code]balance.audio.scene_music[/code] names a cue
## ([code]{act}[/code] is replaced by the run's act), [code]""[/code] for
## silence (the scene plays its own music, like the tavern's lute) or
## [code]"keep"[/code]. While [code]scene_music_by_kind[/code] picked the
## scene's music (an elite fight), a room that asks for the scene's plain cue
## gets the by-kind cue instead ([method remap_request]). Music streams are
## loaded per request and dropped when silent, so a web build holds at most
## two decoded tracks.
##
## Loops: each deck has two players (voices) and a [MusicLoop]. On the web
## build every loop is spliced between the voices inside the twin the build
## tool baked into each file (Web Audio restarts a looping sample with a gap
## and ignores loop_offset); on desktop the engine loops by itself
## ([code]balance.audio.music_loop.managed[/code]). Each voice has a
## [VoiceClock], because the web build reports a new voice's position a
## second late.
##
## Ducking: [method duck] lowers all music (and world music that reads
## [method music_duck_db]) while any reason is held, for example dialogue.
## Ambience ducks too, by its own smaller amount ([method ambience_duck_db]).
## The rules live in [DuckStack]: reasons stack (the deepest wins, each
## other one adds a little), and each has its own level and fade times in
## [code]balance.audio.duck[/code]. The pause menu holds "pause" by itself
## (this node watches for a [PauseMenu] and its opened and closed signals)
## and the tavern holds "panel" while a service panel is up: both are deep,
## slow ducks of music and ambience, which is how the game sounds muffled
## without a bus effect. A one-shot listed in
## [code]balance.audio.duck.cue_s[/code] holds the "cue" duck for its seconds.
##
## Stingers: [method play_stinger] plays a short musical one-shot (the run
## results' "stinger_victory" or "stinger_defeat") and holds the "stinger"
## duck for [code]balance.audio.stinger.duck_s[/code], so the music that
## carries on under the results screen dips by volume and comes back. No
## bus effect is involved, so it works on the web build.
##
## Ambience: the rain is one looping bed ([AmbienceBed]) that lives here, so
## it carries across scene changes. Each scene's entry in
## [code]balance.audio.ambience.rain.scenes[/code] gives its level and its
## muffle (0 open air, 1 heard through the tavern's windows: a low-pass on
## the [code]AmbienceRain[/code] sub-bus); an unlisted scene (the cellar)
## fades the rain out. The tavern eases it with its own rain
## ([method set_rain_intensity]). A missing rain file plays nothing. Fires
## are [PositionalAmbience] players in their scenes.
##
## Usage:
## [codeblock]
## AudioDirector.play_sfx(&"dice_roll")
## AudioDirector.play_music(&"music_act1")
## AudioDirector.duck(&"dialogue", true)
## AudioDirector.set_volume_pct(&"Music", 70)
## AudioDirector.set_rain_intensity(0.4)
## [/codeblock]

## Buses the game uses, besides Master.
const BUSES: Array[StringName] = [&"Music", &"SFX", &"Ambience"]
## Settings key per bus.
const VOLUME_KEYS: Dictionary = {
	&"Master": "volume_master", &"Music": "volume_music", &"SFX": "volume_sfx", &"Ambience": "volume_ambience",
}
## Size of the SFX player pool.
const SFX_POOL_SIZE: int = 16
## [code]scene_music[/code] value that leaves the current music alone.
const KEEP: String = "keep"
## Sub-bus of Ambience that carries the rain through a low-pass filter.
const RAIN_BUS: StringName = &"AmbienceRain"
## Default ambience duck in dB for a reason with no
## [code]balance.audio.ambience.duck.<reason>_db[/code].
const AMBIENCE_DUCK_DB: float = -3.0

## Cue lookup. Boot replaces it once data is loaded.
var cues: AudioCues = AudioCues.new(null)
## Returns the run's act for [code]{act}[/code] in scene music cues. Defaults
## to [code]RunState.data.act[/code] (1 when there is no run).
var act_provider: Callable = _default_act
## Returns the current map node's kind ([code]"elite"[/code], [code]"fight"[/code]
## and so on) for [code]scene_music_by_kind[/code]. Defaults to
## [code]RunState.data.node_state.kind[/code] ("" when there is no run).
var kind_provider: Callable = _default_kind

var _cfg: Dictionary = {}
var _xfade := MusicCrossfade.new()
## Two voices per deck: _voices[deck][slot].
var _voices: Array = []
var _loops: Array[MusicLoop] = [MusicLoop.new(), MusicLoop.new()]
## Where each voice is in its file: _clocks[deck][slot] (see [VoiceClock]).
var _clocks: Array = []
var _deck_stream: Array[AudioStream] = [null, null]
var _deck_cue: Array[StringName] = [&"", &""]
var _deck_db: Array[float] = [0.0, 0.0]
var _music_cue: StringName = &""
var _scene_id: StringName = &""
var _duck := DuckStack.new()
var _sfx: Array[AudioStreamPlayer] = []
var _next_sfx: int = 0
var _picker := SfxPicker.new()
var _sfx_rng := RandomNumberGenerator.new()
var _amb_cfg: Dictionary = {}
var _rain := AmbienceBed.new()
var _rain_player: AudioStreamPlayer
var _rain_lowpass: AudioEffectLowPassFilter
## The fight layer beside the music voices (see [FightLayerPlayer]).
var _fight_layer := FightLayerPlayer.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# The buses live in res://default_bus_layout.tres. Adding a bus at run time
	# silences every sound in the web build (Godot's sample playback mirrors
	# the bus layout into Web Audio and loses it), so this is only a fallback
	# for a missing layout and must not run in the shipped game.
	for bus: StringName in BUSES:
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, &"Master")
	for i: int in MusicCrossfade.DECKS:
		var pair: Array[AudioStreamPlayer] = []
		for slot: int in 2:
			var voice := AudioStreamPlayer.new()
			voice.name = "MusicDeck%d%s" % [i, "AB"[slot]]
			voice.bus = &"Music"
			voice.volume_db = -80.0
			add_child(voice)
			pair.append(voice)
		_voices.append(pair)
		_clocks.append([VoiceClock.new(OS.has_feature("web")), VoiceClock.new(OS.has_feature("web"))])
	_fight_layer.name = "FightLayer"
	add_child(_fight_layer)
	if OS.has_feature("web"):
		RenderingServer.frame_post_draw.connect(_on_frame_drawn)
	for i: int in SFX_POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = &"SFX"
		add_child(p)
		_sfx.append(p)
	_build_rain_bus()
	_rain_player = AudioStreamPlayer.new()
	_rain_player.name = "Rain"
	_rain_player.bus = RAIN_BUS
	_rain_player.volume_db = AmbienceBed.SILENT_DB
	add_child(_rain_player)
	var router: Node = get_node_or_null(^"/root/SceneRouter")
	if router != null and router.has_signal(&"transition_started"):
		router.connect(&"transition_started", _on_transition_started)
	get_tree().node_added.connect(_on_node_added)


## Points cue lookup at [param db] (boot, and after a data reload) and reads
## [code]balance.audio[/code].
func use_data(db: GameDb) -> void:
	cues = AudioCues.new(db)
	_cfg = db.balance("audio") if db != null else {}
	_amb_cfg = _cfg.get("ambience", {}) if _cfg.get("ambience") is Dictionary else {}
	_duck.configure(_cfg.get("duck", {}), _amb_cfg.get("duck", {}))
	_fight_layer.configure(_cfg.get("fight_layer", {}) if _cfg.get("fight_layer") is Dictionary else {})
	var tuned := VoiceClock.from_config(music_loop_config(), OS.has_feature("web"))
	for pair: Array in _clocks:
		for c: VoiceClock in pair:
			c.lag_s = tuned.lag_s
			c.resync_s = tuned.resync_s
			c.floor_margin_s = tuned.floor_margin_s
	var rain: Dictionary = _rain_cfg()
	_rain.scale_smoothing_s = maxf(0.0, _numd(rain, "intensity_smoothing_s", 1.0))
	if _rain_lowpass != null:
		_rain_lowpass.db = _slope(int(_numd(rain, "muffle_slope_db", 12.0)))
		_rain_lowpass.resonance = clampf(_numd(rain, "muffle_resonance", 0.5), 0.0, 1.0)


## Plays a one-shot cue on the next pooled player. Missing cue: nothing.
## [param cue] resolves to its nearest generic parent when it has no entry
## ([method AudioCues.resolve_sfx]); the entry's [code]variants[/code],
## [code]pitch[/code] (base pitch scale), [code]pitch_jitter[/code] and [code]min_interval_s[/code] (data/audio.json)
## pick the file, vary the pitch and drop repeats that come too fast.
func play_sfx(cue: StringName) -> void:
	_play_one_shot(cue)


## Plays the stinger [param cue] ([StingerChoice]) as a one-shot and ducks
## the music under it by [code]balance.audio.duck.stinger_db[/code] for
## [code]balance.audio.stinger.duck_s[/code] seconds (by volume, never a bus
## effect). An empty or missing cue, or one played again inside its
## [code]min_interval_s[/code], does nothing.
func play_stinger(cue: StringName) -> void:
	if cue == &"" or not _play_one_shot(cue):
		return
	var cfg: Dictionary = _cfg.get("stinger", {}) if _cfg.get("stinger") is Dictionary else {}
	_duck.hold_for(&"stinger", StingerChoice.duck_seconds(cfg))


# Plays a one-shot; false when nothing played (no cue, no file, too soon).
func _play_one_shot(cue: StringName) -> bool:
	var id: StringName = cues.resolve_sfx(cue)
	if id == &"":
		return false
	var streams: Array[AudioStream] = cues.sfx_streams(id)
	if streams.is_empty():
		return false
	var e: Dictionary = cues.entry(id)
	if not _picker.allow(id, Time.get_ticks_msec() / 1000.0, float(e.get("min_interval_s", 0.0))):
		return false
	var p: AudioStreamPlayer = _sfx[_next_sfx]
	_next_sfx = (_next_sfx + 1) % _sfx.size()
	p.stream = streams[_picker.variant(id, streams.size(), _sfx_rng)]
	p.bus = StringName(e.get("bus", "SFX"))
	p.volume_db = float(e.get("volume_db", 0.0)) + scene_sfx_trim_db(_cfg, _scene_id)
	p.pitch_scale = float(e.get("pitch", 1.0)) * SfxPicker.pitch(float(e.get("pitch_jitter", 0.0)), _sfx_rng)
	p.play()
	# A cue that should stand clear of the music (balance.audio.duck.cue_s).
	var clear: Variant = (_cfg.get("duck", {}) as Dictionary).get("cue_s") if _cfg.get("duck") is Dictionary else null
	if clear is Dictionary:
		_duck.hold_for(&"cue", _numd(clear as Dictionary, String(id), 0.0))
	return true


## Crossfades music to [param cue] over [param crossfade_s] seconds (a
## negative value uses [code]balance.audio.crossfade_s[/code]). A cue whose
## stream is already playing keeps playing, even under another cue name. A
## missing cue fades the music out.
func play_music(cue: StringName, crossfade_s: float = -1.0) -> void:
	var fade_in: float = crossfade_s if crossfade_s >= 0.0 else _num("crossfade_s", 1.6)
	var fade_out: float = crossfade_s if crossfade_s >= 0.0 else _num("fade_out_s", 1.4)
	if _scene_id != &"":
		cue = StringName(remap_request(_cfg, _scene_id, int(act_provider.call()), str(kind_provider.call()), String(cue)))
	var path: String = _stream_path(cue)
	if path.is_empty():
		_music_cue = &""
		_xfade.request("", fade_in, fade_out)
		return
	_music_cue = cue
	var act: Dictionary = _xfade.request(path, fade_in, fade_out)
	if act["cut"] != -1:
		_silence_deck(act["cut"])
	if act["action"] == MusicCrossfade.START:
		var d: int = act["deck"]
		var s: AudioStream = load(path) as AudioStream
		if s == null:
			_xfade.request("", fade_in, fade_out)
			return
		_set_loop(s, bool(cues.entry(cue).get("loop", true)))
		_deck_stream[d] = s
		_deck_cue[d] = cue
		_deck_db[d] = float(cues.entry(cue).get("volume_db", 0.0))
		for voice: AudioStreamPlayer in _voices[d]:
			voice.volume_db = -80.0
		_loops[d] = _new_loop()
		_fight_layer.load_deck(d, cue, cues)
		_run(d, _loops[d].start(cue, 0.0))
	elif act["action"] == MusicCrossfade.RESUME:
		var d: int = act["deck"]
		var sounding: bool = false
		for voice: AudioStreamPlayer in _voices[d]:
			voice.stream_paused = false
			sounding = sounding or voice.playing
		if not sounding:
			_run(d, _loops[d].start(_deck_cue[d], 0.0))
	_apply_levels()


## Fades the music out over [param fade_s] seconds (negative: the data's
## fade_out_s).
func stop_music(fade_s: float = -1.0) -> void:
	var f: float = fade_s if fade_s >= 0.0 else _num("fade_out_s", 1.4)
	_music_cue = &""
	_xfade.request("", f, f)


## The cue last asked for (&"" after [method stop_music]).
func music_cue() -> StringName:
	return _music_cue


## Tells the fight layer how the fight stands: [param enemies_alive] live
## enemies and the player's health as a share of its maximum (0 when dead).
## A combat room calls this every physics frame; the percussion layer of the
## act's music fades in while enemies live ([FightLayerState]). Tracks
## without a layer ignore it.
func report_fight(enemies_alive: int, hp_fraction: float) -> void:
	_fight_layer.report(enemies_alive, hp_fraction)


## The room is cleared (or left): the fight layer fades out within about a
## bar. A scene change does this by itself.
func end_fight() -> void:
	_fight_layer.end_fight()


## The fight layer as it is now, for evidence and checks
## ([method FightLayerPlayer.snapshot]).
func fight_layer_state() -> Dictionary:
	return _fight_layer.snapshot(_duck.music_db())


## The loop rules for world music players ([code]balance.audio.music_loop[/code]).
func music_loop_config() -> Dictionary:
	return _cfg.get("music_loop", {}) if _cfg.get("music_loop") is Dictionary else {}


## The music decks as they are now, for evidence and checks: per deck its
## cue, crossfade level, active voice, the voices' positions as the loop
## sees them and as the engine reports them, loop gains, whether it is
## splicing and how many splices it has made.
func music_state() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for d: int in _voices.size():
		var pair: Array = _voices[d]
		out.append({
			"cue": _deck_cue[d] if not _xfade.deck_key(d).is_empty() else &"",
			"level": _xfade.level(d),
			"active": _loops[d].active_slot(),
			"positions": _positions(d, VoiceClock.now()),
			"reported": [(pair[0] as AudioStreamPlayer).get_playback_position(), (pair[1] as AudioStreamPlayer).get_playback_position()],
			"gains": [_loops[d].gain(0), _loops[d].gain(1)],
			"splicing": _loops[d].is_splicing(),
			"passes": _loops[d].passes(),
		})
	return out


## The music cue that [param scene_id] asks for ([code]"keep"[/code] leaves the
## current music, "" is silence). Unlisted scenes keep.
func music_for_scene(scene_id: StringName) -> String:
	return resolve_scene_cue(_cfg, scene_id, int(act_provider.call()), str(kind_provider.call()))


## Pure lookup behind [method music_for_scene]: [code]scene_music_by_kind[/code]
## (scene id, then node kind) wins over [code]scene_music[/code]; unlisted
## scenes keep; [code]{act}[/code] becomes [param act].
## [codeblock]
## AudioDirector.resolve_scene_cue(cfg, &"combat_room", 1, "elite") # "music_elite_act1"
## [/codeblock]
static func resolve_scene_cue(cfg: Dictionary, scene_id: StringName, act: int, kind: String) -> String:
	var cue: String = KEEP
	var by_kind: Variant = cfg.get("scene_music_by_kind", {})
	var table: Variant = cfg.get("scene_music", {})
	if by_kind is Dictionary and (by_kind as Dictionary).get(String(scene_id)) is Dictionary \
			and ((by_kind as Dictionary)[String(scene_id)] as Dictionary).has(kind):
		cue = str(((by_kind as Dictionary)[String(scene_id)] as Dictionary)[kind])
	elif table is Dictionary and (table as Dictionary).has(String(scene_id)):
		cue = str((table as Dictionary)[String(scene_id)])
	else:
		return KEEP
	if cue.contains("{act}"):
		cue = cue.replace("{act}", str(maxi(1, act)))
	return cue


## The cue to play when a room asks for [param cue] in scene
## [param scene_id]: when [code]scene_music_by_kind[/code] gives this scene
## its own cue for [param kind] and [param cue] is the scene's plain
## [code]scene_music[/code] cue, the by-kind cue (an elite fight that asks
## for the act music keeps the elite track); otherwise [param cue].
## [codeblock]
## AudioDirector.remap_request(cfg, &"combat_room", 1, "elite", "music_act1") # "music_elite_act1"
## [/codeblock]
static func remap_request(cfg: Dictionary, scene_id: StringName, act: int, kind: String, cue: String) -> String:
	var by_kind: Variant = cfg.get("scene_music_by_kind", {})
	if not (by_kind is Dictionary) or not ((by_kind as Dictionary).get(String(scene_id)) is Dictionary):
		return cue
	if not ((by_kind as Dictionary)[String(scene_id)] as Dictionary).has(kind):
		return cue
	var plain: String = resolve_scene_cue({"scene_music": cfg.get("scene_music", {})}, scene_id, act, kind)
	if plain != cue:
		return cue
	var chosen: String = resolve_scene_cue(cfg, scene_id, act, kind)
	return cue if chosen == KEEP or chosen.is_empty() else chosen


## Extra dB on every one-shot played while [param scene_id] is the current
## scene: [code]balance.audio.sfx_trim_db.<scene id>[/code], 0 when unlisted.
## Applied per player, not per bus, so it works the same in the web build.
## [codeblock]
## AudioDirector.scene_sfx_trim_db(cfg, &"combat_room") # -4.0
## [/codeblock]
static func scene_sfx_trim_db(cfg: Dictionary, scene_id: StringName) -> float:
	var table: Variant = cfg.get("sfx_trim_db", {})
	if not table is Dictionary:
		return 0.0
	return _numd(table as Dictionary, String(scene_id), 0.0)


## Holds ([param on] true) or releases a duck named [param reason]. While any
## duck is held, music is lowered by [code]balance.audio.duck.<reason>_db[/code]
## (default -5 dB) and ambience by
## [code]balance.audio.ambience.duck.<reason>_db[/code] (default -3 dB),
## with the reason's attack and release ([DuckStack]). Reasons stack.
func duck(reason: StringName, on: bool) -> void:
	if on:
		_duck.hold(reason)
	else:
		_duck.release(reason)


## The current (smoothed) music duck in dB, 0 when nothing is ducking. World
## music players add it to their own level.
func music_duck_db() -> float:
	return _duck.music_db()


## The current (smoothed) ambience duck in dB, 0 when nothing is ducking.
## Ambience players ([PositionalAmbience]) add it to their own level.
func ambience_duck_db() -> float:
	return _duck.ambience_db()


## The ducks as they are now, for evidence and checks:
## [code]{"reasons": Array[StringName], "music_db": float, "music_target_db": float,
## "ambience_db": float, "ambience_target_db": float}[/code].
func duck_state() -> Dictionary:
	return {"reasons": _duck.reasons(), "music_db": _duck.music_db(), "music_target_db": _duck.music_target_db(),
		"ambience_db": _duck.ambience_db(), "ambience_target_db": _duck.ambience_target_db()}


## Sets the rain ambience for scene [param scene_id] from
## [code]balance.audio.ambience.rain.scenes[/code]: its level and muffle,
## faded over [code]fade_s[/code]; an unlisted scene fades the rain out over
## [code]fade_out_s[/code]. Runs by itself when [code]SceneRouter[/code]
## starts a transition. No rain file: nothing plays.
func set_scene_ambience(scene_id: StringName) -> void:
	var rain: Dictionary = _rain_cfg()
	var scenes: Dictionary = rain.get("scenes", {}) if rain.get("scenes") is Dictionary else {}
	var entry: Dictionary = AmbienceBed.scene_entry(scenes, scene_id)
	if entry.is_empty():
		_rain.silence(_numd(_amb_cfg, "fade_out_s", 1.5))
		return
	if _rain_player.stream == null:
		var s: AudioStream = AmbienceBed.load_loop(str(rain.get("stream", "")))
		if s == null:
			return
		_rain_player.stream = s
	_rain.reset_scale()
	_rain.request(float(entry["db"]), float(entry["muffle"]), _numd(_amb_cfg, "fade_s", 2.0))
	if not _rain_player.playing:
		_rain_player.play()
	_apply_rain()


## Eases the rain with a scene's own weather: [param intensity] 0 (no
## rain) to 1 (downpour), shaped by
## [code]balance.audio.ambience.rain.intensity_exponent[/code]. Reset to 1
## by the next scene that has rain.
func set_rain_intensity(intensity: float) -> void:
	_rain.set_scale(AmbienceBed.intensity_scale(intensity, _numd(_rain_cfg(), "intensity_exponent", 0.5)))


## The rain's current level in dB (before the bus volumes) and muffle, for
## evidence and tests: [code]{"db": float, "muffle": float, "playing": bool}[/code].
func rain_state() -> Dictionary:
	return {"db": _rain.volume_db(_duck.ambience_db()), "muffle": _rain.muffle,
		"playing": _rain_player != null and _rain_player.playing}


## Sets [param bus] volume from a whole percentage (0 mutes).
func set_volume_pct(bus: StringName, pct: int) -> void:
	var idx: int = AudioServer.get_bus_index(bus)
	if idx == -1:
		return
	var linear: float = clampf(float(pct) / 100.0, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, linear <= 0.0)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(linear, 0.0001)))


## Applies every volume_* key in [param settings].
func apply_settings(settings: Dictionary) -> void:
	for bus: StringName in VOLUME_KEYS:
		var key: String = VOLUME_KEYS[bus]
		if settings.has(key):
			set_volume_pct(bus, int(settings[key]))


func _exit_tree() -> void:
	# Stop before the engine shuts down so no playback outlives its stream.
	for d: int in _voices.size():
		_silence_deck(d)
	if RenderingServer.frame_post_draw.is_connected(_on_frame_drawn):
		RenderingServer.frame_post_draw.disconnect(_on_frame_drawn)
	if _rain_player != null:
		_rain_player.stop()
		_rain_player.stream = null


func _process(delta: float) -> void:
	_duck.step(delta)
	for deck: int in _xfade.step(delta):
		_silence_deck(deck)
	var now: float = VoiceClock.now()
	for k: int in _voices.size():
		if _xfade.deck_key(k).is_empty():
			continue
		var pair: Array = _voices[k]
		var a: AudioStreamPlayer = pair[0]
		var b: AudioStreamPlayer = pair[1]
		_run(k, _loops[k].step(delta, _positions(k, now), [a.playing, b.playing]))
	_fight_layer.step(delta, _voices)
	_apply_levels()
	_rain.step(delta)
	if _rain_player.playing and not _rain.is_active():
		_rain_player.stop()
		_rain_player.stream = null
	_apply_rain()


func _apply_rain() -> void:
	if _rain_player == null:
		return
	_rain_player.volume_db = _rain.volume_db(_duck.ambience_db())
	var idx: int = AudioServer.get_bus_index(RAIN_BUS)
	if idx == -1 or _rain_lowpass == null:
		return
	var rain: Dictionary = _rain_cfg()
	var muffled: bool = _rain.muffle > 0.001 and _rain_player.playing
	if AudioServer.is_bus_effect_enabled(idx, 0) != muffled:
		AudioServer.set_bus_effect_enabled(idx, 0, muffled)
	if muffled:
		_rain_lowpass.cutoff_hz = _rain.cutoff_hz(_numd(rain, "open_hz", 20000.0), _numd(rain, "muffled_hz", 750.0))


# The rain's sub-bus: it sends to Ambience (so the Ambience volume applies)
# through a low-pass that muffles the rain indoors (off in the open air).
func _build_rain_bus() -> void:
	var idx: int = AudioServer.get_bus_index(RAIN_BUS)
	if idx == -1:
		# Fallback only: the layout file defines this bus (see _ready).
		AudioServer.add_bus()
		idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, RAIN_BUS)
		AudioServer.set_bus_send(idx, &"Ambience")
	if AudioServer.get_bus_effect_count(idx) > 0 and AudioServer.get_bus_effect(idx, 0) is AudioEffectLowPassFilter:
		_rain_lowpass = AudioServer.get_bus_effect(idx, 0) as AudioEffectLowPassFilter
	else:
		_rain_lowpass = AudioEffectLowPassFilter.new()
		_rain_lowpass.db = AudioEffectFilter.FILTER_12DB
		AudioServer.add_bus_effect(idx, _rain_lowpass, 0)
	AudioServer.set_bus_effect_enabled(idx, 0, false)


func _rain_cfg() -> Dictionary:
	return _amb_cfg.get("rain", {}) if _amb_cfg.get("rain") is Dictionary else {}


# The filter slope for 6, 12, 18 or 24 dB per octave (12 otherwise).
static func _slope(db_per_octave: int) -> AudioEffectFilter.FilterDB:
	match db_per_octave:
		6:
			return AudioEffectFilter.FILTER_6DB
		18:
			return AudioEffectFilter.FILTER_18DB
		24:
			return AudioEffectFilter.FILTER_24DB
	return AudioEffectFilter.FILTER_12DB


func _apply_levels() -> void:
	for d: int in _voices.size():
		if _xfade.deck_key(d).is_empty():
			continue
		var amp: float = _xfade.amplitude(d)
		for slot: int in 2:
			var g: float = amp * _loops[d].gain(slot)
			(_voices[d][slot] as AudioStreamPlayer).volume_db = _deck_db[d] + _duck.music_db() + linear_to_db(maxf(g, 0.0001))
			_fight_layer.apply_level(d, slot, g, _duck.music_db())


# A loop for one deck, tuned by balance.audio.music_loop.
func _new_loop() -> MusicLoop:
	var cfg: Dictionary = _cfg.get("music_loop", {}) if _cfg.get("music_loop") is Dictionary else {}
	var ml := MusicLoop.new(cfg, _track_info)
	ml.manage_self = MusicLoop.manages(str(cfg.get("managed", "web")), OS.has_feature("web"))
	return ml


# Carries out a deck's loop commands on its voices.
func _run(d: int, cmds: Array[Dictionary]) -> void:
	for c: Dictionary in cmds:
		match str(c["op"]):
			"play":
				var voice: AudioStreamPlayer = _voices[d][int(c["slot"])]
				var s: AudioStream = _stream_for(d, StringName(c["cue"]))
				if s == null:
					continue
				if voice.stream != s:
					voice.stream = s
				var from: float = maxf(0.0, float(c["from_s"]))
				voice.play(from)
				_fight_layer.mirror_play(d, int(c["slot"]), StringName(c["cue"]), from)
				(_clocks[d][int(c["slot"])] as VoiceClock).start(from, VoiceClock.now(), VoiceClock.current_frame())
			"stop":
				(_voices[d][int(c["slot"])] as AudioStreamPlayer).stop()
				_fight_layer.mirror_stop(d, int(c["slot"]))
				(_clocks[d][int(c["slot"])] as VoiceClock).stop()


# Each voice's position in its file on deck [param d] at [param now] (the
# engine's report on desktop, the voice's clock on the web build).
func _positions(d: int, now: float) -> Array:
	var out: Array = []
	for slot: int in 2:
		var v: AudioStreamPlayer = _voices[d][slot]
		out.append((_clocks[d][slot] as VoiceClock).position(now, v.get_playback_position(), VoiceClock.current_frame()))
	return out


# Web build: the frame that started a voice has ended, so it starts now.
func _on_frame_drawn() -> void:
	var now: float = VoiceClock.now()
	for pair: Array in _clocks:
		for c: VoiceClock in pair:
			c.stamp(now)


func _stream_for(d: int, cue: StringName) -> AudioStream:
	if cue == _deck_cue[d] and _deck_stream[d] != null:
		return _deck_stream[d]
	var path: String = _stream_path(cue)
	return load(path) as AudioStream if not path.is_empty() else null


# Length, loop_offset and loop flag of a cue's stream (for MusicLoop).
func _track_info(cue: StringName) -> Dictionary:
	var s: AudioStream = null
	for d: int in _deck_cue.size():
		if _deck_cue[d] == cue and _deck_stream[d] != null:
			s = _deck_stream[d]
	if s == null:
		var path: String = _stream_path(cue)
		s = load(path) as AudioStream if not path.is_empty() else null
	return MusicLoop.stream_info(s, bool(cues.entry(cue).get("loop", true)))


func _silence_deck(d: int) -> void:
	_loops[d].stop()
	for voice: AudioStreamPlayer in _voices[d]:
		voice.stop()
		voice.stream = null
	for c: VoiceClock in _clocks[d]:
		c.stop()
	_deck_stream[d] = null
	_deck_cue[d] = &""
	_fight_layer.silence_deck(d)


func _on_transition_started(id: StringName) -> void:
	_scene_id = id
	_fight_layer.end_fight()
	_duck.clear()
	set_scene_ambience(id)
	var cue: String = music_for_scene(id)
	if cue == KEEP:
		return
	if cue.is_empty():
		stop_music()
	else:
		play_music(StringName(cue))


# The pause menu ducks by itself: every scene attaches its own PauseMenu,
# so this node hears each one arrive and follows its opened and closed
# signals (a menu freed while open lets go too).
func _on_node_added(node: Node) -> void:
	if not node is PauseMenu:
		return
	var menu := node as PauseMenu
	menu.opened.connect(duck.bind(&"pause", true))
	menu.closed.connect(duck.bind(&"pause", false))
	menu.tree_exiting.connect(duck.bind(&"pause", false))


func _stream_path(cue: StringName) -> String:
	if cue == &"" or not cues.has(cue):
		return ""
	var path: String = str(cues.entry(cue).get("stream", ""))
	return path if ResourceLoader.exists(path) else ""


static func _set_loop(s: AudioStream, loop: bool) -> void:
	# Loop offsets live in each file's .import settings; only the flag is forced.
	if "loop" in s:
		s.set(&"loop", loop)


func _num(key: String, fallback: float) -> float:
	var v: Variant = _cfg.get(key, fallback)
	return float(v) if (v is float or v is int) else fallback


static func _numd(d: Dictionary, key: String, fallback: float) -> float:
	var v: Variant = d.get(key, fallback)
	return float(v) if (v is float or v is int) else fallback


func _default_kind() -> String:
	var rs: Node = get_node_or_null(^"/root/RunState")
	if rs == null:
		return ""
	var data: Variant = rs.get(&"data")
	if data is RunData:
		return str((data as RunData).node_state.get("kind", ""))
	return ""


func _default_act() -> int:
	var rs: Node = get_node_or_null(^"/root/RunState")
	if rs == null:
		return 1
	var data: Variant = rs.get(&"data")
	if data is RunData:
		return maxi(1, (data as RunData).act)
	return 1
