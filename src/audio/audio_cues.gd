class_name AudioCues
extends RefCounted
## Maps cue ids to audio streams from data/audio.json (architecture section 4
## row 20). Streams load lazily and are cached. A missing cue, or a cue whose
## stream file is missing, resolves to null so callers play nothing.
##
## Usage:
## [codeblock]
## var cues := AudioCues.new(GameData.db)
## var stream: AudioStream = cues.stream(&"dice_roll")  # may be null
## var id: StringName = cues.resolve_sfx(&"death_rat_swarm")  # &"death" unless the rat has its own
## [/codeblock]
##
## Sound effects resolve from specific to generic: a cue with no entry of its
## own drops its last [code]_word[/code] until an entry matches, so
## [code]swing_twin_daggers[/code] plays [code]swing_twin[/code], then
## [code]swing[/code]. Game code can name the most specific cue it knows
## (per weapon, per enemy) and the data decides how far to share a sound.
## An entry may list [code]variants[/code] (more files, one picked per play).

var _db: GameDb
var _cache: Dictionary = {}
var _warned: Dictionary = {}


func _init(db: GameDb) -> void:
	_db = db


## True when audio.json has an entry for [param cue].
func has(cue: StringName) -> bool:
	return _db != null and _db.has_entry(&"audio", String(cue))


## The cue's data entry ({id, stream, bus, volume_db, loop}), or empty.
func entry(cue: StringName) -> Dictionary:
	return _db.audio_cue(String(cue)) if _db != null else {}


## The loaded stream for [param cue], or null (logged once in debug builds).
func stream(cue: StringName) -> AudioStream:
	if _cache.has(cue):
		return _cache[cue]
	var e: Dictionary = entry(cue)
	var s: AudioStream = null
	if not e.is_empty() and ResourceLoader.exists(str(e.get("stream", ""))):
		s = load(str(e["stream"])) as AudioStream
	if s == null and OS.is_debug_build() and not _warned.has(cue):
		_warned[cue] = true
		print("AudioCues: cue '%s' has no playable stream; playing nothing" % cue)
	_cache[cue] = s
	return s


## The cue id that plays for [param cue]: [param cue] itself when it has an
## entry, else the nearest generic parent (see the class notes), else
## [code]&""[/code].
func resolve_sfx(cue: StringName) -> StringName:
	return SfxPicker.resolve(cue, has)


## The streams for a resolved cue: its [code]stream[/code] then each of its
## [code]variants[/code], skipping any that fail to load. Cached.
func sfx_streams(cue: StringName) -> Array[AudioStream]:
	var key := StringName("%s#all" % cue)
	if _cache.has(key):
		return _cache[key]
	var out: Array[AudioStream] = []
	var first: AudioStream = stream(cue)
	if first != null:
		out.append(first)
	var e: Dictionary = entry(cue)
	if e.get("variants") is Array:
		for path: Variant in e["variants"]:
			if ResourceLoader.exists(str(path)):
				var s: AudioStream = load(str(path)) as AudioStream
				if s != null:
					out.append(s)
	_cache[key] = out
	return out


## Forgets cached streams (after a data reload).
func clear_cache() -> void:
	_cache.clear()
