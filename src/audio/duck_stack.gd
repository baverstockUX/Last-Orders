class_name DuckStack
extends RefCounted
## The volume ducks held on the music and the ambience, as a pure state
## machine (no nodes, no audio server), so the rules can be unit tested.
##
## A duck is held under a reason ("dialogue", "panel", "pause", "stinger").
## Any number can be held at once. The level each channel heads for is the
## deepest held duck, plus [code]stack_db[/code] for every other reason held
## with it (a stinger under the pause menu sits a little lower than either
## alone), never below [code]floor_db[/code]. Releasing a reason in any order
## leaves what the others ask for; releasing the last one comes back to 0 dB.
##
## The game cannot low-pass on the web build (bus effects do not run there),
## so "muffled" is done here by volume alone: the pause and panel ducks are
## deep and slow, and the ambience goes down with the music.
##
## Levels and times come from [code]balance.audio.duck[/code] (music) and
## [code]balance.audio.ambience.duck[/code] (ambience):
## [code]<reason>_db[/code], [code]<reason>_attack_s[/code] and
## [code]<reason>_release_s[/code] per reason, with [code]attack_s[/code] and
## [code]release_s[/code] as the fallback times.
##
## Usage:
## [codeblock]
## var ducks := DuckStack.new()
## ducks.configure(audio_cfg.get("duck", {}), audio_cfg.get("ambience", {}).get("duck", {}))
## ducks.hold(&"pause")
## ducks.hold_for(&"stinger", 3.2)
## ducks.step(delta)
## player.volume_db = base_db + ducks.music_db()
## [/codeblock]

## Music duck for a reason the data does not name.
const DEFAULT_MUSIC_DB: float = -5.0
## Ambience duck for a reason the data does not name.
const DEFAULT_AMBIENCE_DB: float = -3.0
## Fallback times when the data names none.
const DEFAULT_ATTACK_S: float = 0.25
const DEFAULT_RELEASE_S: float = 0.6
## Lowest level any stack may reach when the data names no floor.
const DEFAULT_FLOOR_DB: float = -30.0
## A level this close to its target snaps onto it.
const SNAP_DB: float = 0.01

var _music_cfg: Dictionary = {}
var _amb_cfg: Dictionary = {}
## reason -> seconds left (INF for a duck held until released).
var _held: Dictionary = {}
var _music_db: float = 0.0
var _amb_db: float = 0.0
## The times in use: the attack of the reason held last, the release of the
## reason let go last.
var _attack_s: float = DEFAULT_ATTACK_S
var _release_s: float = DEFAULT_RELEASE_S


## Reads the duck tables: [param music] is [code]balance.audio.duck[/code],
## [param ambience] is [code]balance.audio.ambience.duck[/code]. Held ducks
## stay held.
func configure(music: Variant, ambience: Variant) -> void:
	_music_cfg = music if music is Dictionary else {}
	_amb_cfg = ambience if ambience is Dictionary else {}
	_attack_s = _time(&"", "attack_s", DEFAULT_ATTACK_S)
	_release_s = _time(&"", "release_s", DEFAULT_RELEASE_S)


## Holds the duck named [param reason] until [method release].
func hold(reason: StringName) -> void:
	if reason == &"":
		return
	_held[reason] = INF
	_attack_s = _time(reason, "attack_s", DEFAULT_ATTACK_S)


## Holds [param reason] for [param seconds] of [method step] time, then lets
## it go by itself (a stinger). A reason already held until released stays
## so; a timed one takes the longer time. 0 or less does nothing.
func hold_for(reason: StringName, seconds: float) -> void:
	if reason == &"" or seconds <= 0.0:
		return
	var left: float = float(_held.get(reason, 0.0))
	_held[reason] = maxf(left, seconds)
	_attack_s = _time(reason, "attack_s", DEFAULT_ATTACK_S)


## Lets go of [param reason]. Not held: nothing happens.
func release(reason: StringName) -> void:
	if not _held.has(reason):
		return
	_held.erase(reason)
	_release_s = _time(reason, "release_s", DEFAULT_RELEASE_S)


## Lets go of every reason at once (a scene change). The levels still ease
## back with the fallback release.
func clear() -> void:
	_held.clear()
	_release_s = _time(&"", "release_s", DEFAULT_RELEASE_S)


## True while [param reason] is held.
func is_held(reason: StringName) -> bool:
	return _held.has(reason)


## The reasons held now, sorted by name.
func reasons() -> Array[StringName]:
	var out: Array[StringName] = []
	for r: StringName in _held:
		out.append(r)
	out.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	return out


## Advances timed holds and eases both levels toward their targets over
## [param delta] seconds: with the attack time going down, the release time
## coming back.
func step(delta: float) -> void:
	var d: float = maxf(0.0, delta)
	for reason: StringName in _held.keys():
		var left: float = float(_held[reason])
		if is_inf(left):
			continue
		left -= d
		if left <= 0.0:
			release(reason)
		else:
			_held[reason] = left
	_music_db = _ease(_music_db, music_target_db(), d)
	_amb_db = _ease(_amb_db, ambience_target_db(), d)


## The music duck now, in dB (0 when nothing ducks, otherwise negative).
func music_db() -> float:
	return _music_db


## The ambience duck now, in dB.
func ambience_db() -> float:
	return _amb_db


## Where the music duck is heading, in dB.
func music_target_db() -> float:
	return _target(_music_cfg, DEFAULT_MUSIC_DB)


## Where the ambience duck is heading, in dB.
func ambience_target_db() -> float:
	return _target(_amb_cfg, DEFAULT_AMBIENCE_DB)


## True when both levels sit on their targets.
func is_settled() -> bool:
	return is_equal_approx(_music_db, music_target_db()) and is_equal_approx(_amb_db, ambience_target_db())


## The duck [param reason] asks of a channel whose table is [param cfg], in
## dB (never above 0): [code]<reason>_db[/code], or [param fallback].
static func reason_db(cfg: Dictionary, reason: StringName, fallback: float) -> float:
	return minf(0.0, _num(cfg, String(reason) + "_db", fallback))


## The level a stack of ducks [param levels] (dB, one per held reason) comes
## to: the deepest, plus [param stack_db] for each of the others, never
## below [param floor_db]. No levels: 0.
## [codeblock]
## DuckStack.combine([-12.0, -15.0], -2.0, -30.0) # -17.0
## [/codeblock]
static func combine(levels: Array[float], stack_db: float, floor_db: float) -> float:
	if levels.is_empty():
		return 0.0
	var deepest: float = 0.0
	for v: float in levels:
		deepest = minf(deepest, v)
	var extra: float = minf(0.0, stack_db) * float(levels.size() - 1)
	return maxf(minf(0.0, floor_db), deepest + extra)


func _target(cfg: Dictionary, fallback: float) -> float:
	var levels: Array[float] = []
	for reason: StringName in _held:
		levels.append(reason_db(cfg, reason, fallback))
	# The stacking rule is shared: the music table carries it.
	return combine(levels, _num(_music_cfg, "stack_db", 0.0), _num(_music_cfg, "floor_db", DEFAULT_FLOOR_DB))


func _ease(current: float, target: float, delta: float) -> float:
	if is_equal_approx(current, target):
		return target
	var t: float = _attack_s if target < current else _release_s
	if t <= 0.0:
		return target
	var next: float = lerpf(current, target, 1.0 - exp(-delta / t))
	return target if absf(next - target) < SNAP_DB else next


# <reason>_<key> from the music table, else <key>, else the fallback.
func _time(reason: StringName, key: String, fallback: float) -> float:
	var base: float = maxf(0.0, _num(_music_cfg, key, fallback))
	if reason == &"":
		return base
	return maxf(0.0, _num(_music_cfg, "%s_%s" % [reason, key], base))


static func _num(d: Dictionary, key: String, fallback: float) -> float:
	var v: Variant = d.get(key, fallback)
	return float(v) if (v is float or v is int) else fallback
