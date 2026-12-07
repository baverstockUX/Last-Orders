class_name SfxPicker
extends RefCounted
## Pure rules for one-shot sound effects (no nodes, no audio server), so they
## can be unit tested: which cue id answers a request, which variant plays,
## the pitch, and whether a repeat is too soon.
##
## Usage:
## [codeblock]
## var picker := SfxPicker.new()
## var id := SfxPicker.resolve(&"death_rat_swarm", cues.has)  # &"death"
## if picker.allow(id, now_s, 0.05):
##     var i := picker.variant(id, 3, rng)  # never the same file twice running
##     var pitch := SfxPicker.pitch(0.06, rng)
## [/codeblock]

var _last_play: Dictionary = {}
var _last_variant: Dictionary = {}


## The cue id to play for [param cue]: itself when [param has_cue] says it
## exists, else [param cue] with its last [code]_word[/code] removed, repeated
## until one exists. [code]&""[/code] when none does.
static func resolve(cue: StringName, has_cue: Callable) -> StringName:
	var id: String = String(cue)
	while id != "":
		if bool(has_cue.call(StringName(id))):
			return StringName(id)
		var cut: int = id.rfind("_")
		if cut <= 0:
			break
		id = id.substr(0, cut)
	return &""


## Random pitch scale in [1 - [param jitter], 1 + [param jitter]]; 1.0 when
## [param jitter] is 0 or less.
static func pitch(jitter: float, rng: RandomNumberGenerator) -> float:
	if jitter <= 0.0:
		return 1.0
	return 1.0 + rng.randf_range(-jitter, jitter)


## Index of the variant to play out of [param count], never the one this cue
## played last time when there is a choice.
func variant(cue: StringName, count: int, rng: RandomNumberGenerator) -> int:
	if count <= 1:
		_last_variant[cue] = 0
		return 0
	var last: int = int(_last_variant.get(cue, -1))
	var i: int = rng.randi_range(0, count - 1)
	if i == last:
		i = (i + 1 + rng.randi_range(0, count - 2)) % count
	_last_variant[cue] = i
	return i


## True when [param cue] may play at [param now_s]: at least
## [param min_interval_s] seconds after its last allowed play. Records the
## play when it returns true.
func allow(cue: StringName, now_s: float, min_interval_s: float) -> bool:
	if min_interval_s > 0.0 and _last_play.has(cue) and now_s - float(_last_play[cue]) < min_interval_s:
		return false
	_last_play[cue] = now_s
	return true
