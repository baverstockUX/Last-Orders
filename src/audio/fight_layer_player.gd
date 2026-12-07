class_name FightLayerPlayer
extends Node
## The fight layer's players: a percussion loop beside each music voice,
## silent until enemies are alive. A child of [code]AudioDirector[/code],
## which tells it everything its music voices do.
##
## How it stays in step: each music deck has two voices ([MusicLoop]); each
## has a layer voice here. When a music voice starts somewhere, its layer
## voice starts in the same frame from the same place, and when it stops,
## so does the layer. The layer file has the track's exact sample length and
## loop_offset (tools/audio/fight_layers.py), so the engine's loop (desktop)
## and the hand-made splice (web) carry both the same way; on the web every
## splice restarts the pair together, which also clears any drift. On
## desktop [FightLayerSync] compares the positions and restarts a layer
## voice that is off.
##
## Level: the layer cue's own volume_db, plus the music's crossfade and
## loop gains and the music duck (so it ducks and fades exactly like its
## track), times the fight gain ([FightLayerState]). Volume only: no bus,
## no bus effect.
##
## Which track has a layer: [code]balance.audio.fight_layer.tracks[/code]
## (music cue -> layer cue and bar length). A track without one plays as
## before.
##
## With [code]--fight-layer-log[/code] (debug builds) it prints the gain
## and the two positions four times a second, for the evidence.

## Bus the layer plays on (the music's).
const BUS: StringName = &"Music"
## Seconds between two lines of the debug log.
const LOG_EVERY_S: float = 0.25

## The gain rules; [code]AudioDirector.report_fight[/code] feeds them.
var state := FightLayerState.new()

var _cfg: Dictionary = {}
## _voices[deck][slot].
var _voices: Array = []
var _sync: Array = []
var _stream: Array[AudioStream] = [null, null]
var _cue: Array[StringName] = [&"", &""]
var _db: Array[float] = [0.0, 0.0]
var _bar_s: Array[float] = [0.0, 0.0]
var _web: bool = OS.has_feature("web")
var _log: bool = false
var _log_left: float = 0.0
var _log_t: float = 0.0
var _alive: int = 0


func _ready() -> void:
	for d: int in MusicCrossfade.DECKS:
		var pair: Array[AudioStreamPlayer] = []
		var syncs: Array[FightLayerSync] = []
		for slot: int in 2:
			var voice := AudioStreamPlayer.new()
			voice.name = "FightLayer%d%s" % [d, "AB"[slot]]
			voice.bus = BUS
			voice.volume_db = FightLayerState.SILENT_DB
			add_child(voice)
			pair.append(voice)
			syncs.append(FightLayerSync.new(_cfg))
		_voices.append(pair)
		_sync.append(syncs)
	_log = OS.is_debug_build() and OS.get_cmdline_user_args().has("--fight-layer-log")


## Reads [param cfg] (balance.audio.fight_layer). The fight in progress, if
## any, carries on.
func configure(cfg: Dictionary) -> void:
	_cfg = cfg
	var fresh := FightLayerState.new(cfg)
	state.fade_in_s = fresh.fade_in_s
	state.fade_out_bars = fresh.fade_out_bars
	state.fade_out_s = fresh.fade_out_s
	state.hold_s = fresh.hold_s
	state.low_hp_fraction = fresh.low_hp_fraction
	state.low_hp_boost_db = fresh.low_hp_boost_db
	state.last_enemy_boost_db = fresh.last_enemy_boost_db
	state.boost_fade_s = fresh.boost_fade_s
	for syncs: Array in _sync:
		for i: int in syncs.size():
			syncs[i] = FightLayerSync.new(cfg)


## Music deck [param d] is about to start [param music_cue]: loads its
## fight layer, if the data gives it one and the file is there.
func load_deck(d: int, music_cue: StringName, cues: AudioCues) -> void:
	silence_deck(d)
	var t: Dictionary = FightLayerState.track(_cfg, music_cue)
	if t.is_empty() or cues == null:
		return
	var layer_cue := StringName(str(t["layer"]))
	var e: Dictionary = cues.entry(layer_cue)
	var path: String = str(e.get("stream", ""))
	if e.is_empty() or not ResourceLoader.exists(path):
		return
	var s: AudioStream = load(path) as AudioStream
	if s == null:
		return
	if "loop" in s:
		s.set(&"loop", bool(e.get("loop", true)))
	_stream[d] = s
	_cue[d] = music_cue
	_db[d] = float(e.get("volume_db", 0.0))
	_bar_s[d] = float(t["bar_s"])
	state.set_bar_s(_bar_s[d])


## Music voice [param slot] of deck [param d] has just started
## [param music_cue] at [param from_s] seconds: its layer voice starts there
## too (or stops, when that cue is not the deck's track, like a song change).
func mirror_play(d: int, slot: int, music_cue: StringName, from_s: float) -> void:
	var voice: AudioStreamPlayer = _voices[d][slot]
	if _stream[d] == null or music_cue != _cue[d]:
		voice.stop()
		return
	if voice.stream != _stream[d]:
		voice.stream = _stream[d]
	voice.volume_db = FightLayerState.SILENT_DB
	voice.play(maxf(0.0, from_s))
	(_sync[d][slot] as FightLayerSync).restart()


## Music voice [param slot] of deck [param d] has stopped.
func mirror_stop(d: int, slot: int) -> void:
	(_voices[d][slot] as AudioStreamPlayer).stop()


## Music deck [param d] is silent: its layer stops and its file is let go.
func silence_deck(d: int) -> void:
	if _voices.is_empty():
		return
	for voice: AudioStreamPlayer in _voices[d]:
		voice.stop()
		voice.stream = null
	_stream[d] = null
	_cue[d] = &""


## Sets layer voice [param slot] of deck [param d] to its level:
## [param music_gain] is the music voice's own linear gain (crossfade times
## loop splice) and [param duck_db] the music duck.
func apply_level(d: int, slot: int, music_gain: float, duck_db: float) -> void:
	if _stream[d] == null:
		return
	var g: float = music_gain * state.gain() * (_sync[d][slot] as FightLayerSync).gain()
	(_voices[d][slot] as AudioStreamPlayer).volume_db = _level_db(d, g, duck_db)


## Advances the gain by [param delta] seconds and, on desktop, checks each
## playing layer voice against its music voice ([param music_voices]:
## [code][deck][slot][/code] players).
func step(delta: float, music_voices: Array) -> void:
	state.step(delta)
	if not _web:
		for d: int in _voices.size():
			if _stream[d] == null:
				continue
			var loop_s: float = _stream[d].get_length() - float(MusicLoop.stream_info(_stream[d], true)["loop_offset_s"])
			for slot: int in 2:
				var music: AudioStreamPlayer = music_voices[d][slot]
				var layer: AudioStreamPlayer = _voices[d][slot]
				if not music.playing or not layer.playing:
					continue
				var to: float = (_sync[d][slot] as FightLayerSync).step(delta, music.get_playback_position(), layer.get_playback_position(), loop_s)
				if to >= 0.0:
					layer.play(to)
	if _log:
		_log_step(delta, music_voices)


## The fight as it is now (see [method FightLayerState.report]).
func report(enemies_alive: int, hp_fraction: float) -> void:
	_alive = enemies_alive
	state.report(enemies_alive, hp_fraction)


## The room is cleared or left: the layer fades out.
func end_fight() -> void:
	_alive = 0
	state.clear()


## For evidence and checks: the gain, where it is heading, and per deck the
## layer's track, level in dB (before the bus) and how far each layer voice
## is from its music voice in ms (the last check; desktop only).
func snapshot(duck_db: float = 0.0) -> Dictionary:
	var decks: Array[Dictionary] = []
	for d: int in _voices.size():
		decks.append({
			"cue": _cue[d],
			"db": _level_db(d, state.gain(), duck_db) if _stream[d] != null else FightLayerState.SILENT_DB,
			"error_ms": [(_sync[d][0] as FightLayerSync).last_error_s() * 1000.0, (_sync[d][1] as FightLayerSync).last_error_s() * 1000.0],
			"restarts": (_sync[d][0] as FightLayerSync).restarts() + (_sync[d][1] as FightLayerSync).restarts(),
		})
	return {"gain": state.gain(), "target": state.target_gain(), "fighting": state.is_fighting(), "decks": decks}


func _level_db(d: int, linear_gain: float, duck_db: float) -> float:
	if linear_gain <= 0.0001:
		return FightLayerState.SILENT_DB
	return _db[d] + duck_db + linear_to_db(linear_gain)


func _log_step(delta: float, music_voices: Array) -> void:
	_log_t += delta
	_log_left -= delta
	if _log_left > 0.0:
		return
	_log_left = LOG_EVERY_S
	for d: int in _voices.size():
		if _stream[d] == null:
			continue
		for slot: int in 2:
			var music: AudioStreamPlayer = music_voices[d][slot]
			var layer: AudioStreamPlayer = _voices[d][slot]
			if not music.playing or not layer.playing:
				continue
			var mp: float = music.get_playback_position()
			var lp: float = layer.get_playback_position()
			print("FightLayer: t=%.2f cue=%s alive=%d target=%.2f gain=%.3f music_db=%.1f layer_db=%.1f music_pos=%.4f layer_pos=%.4f diff_ms=%.2f restarts=%d" % [
				_log_t, _cue[d], _alive, state.target_gain(), state.gain(), music.volume_db, layer.volume_db, mp, lp, (lp - mp) * 1000.0,
				(_sync[d][slot] as FightLayerSync).restarts()])
