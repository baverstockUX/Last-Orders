class_name FightLayerState
extends RefCounted
## How loud the fight layer is (pure state, no nodes). The fight layer is a
## percussion loop that plays in step with an act's music
## ([code]tools/audio/fight_layers.py[/code]); [code]AudioDirector[/code]
## starts it silent beside the music and asks this class for its gain.
##
## Rules:
## [br]- Enemies alive: the layer fades in over [member fade_in_s].
## [br]- No enemy alive: it holds for [member hold_s] (the pause between two
##   waves is not the end of the fight), then fades out.
## [br]- [method clear] (the room is cleared) fades it out at once, over
##   [member fade_out_bars] bars of the track ([method set_bar_s]), or
##   [member fade_out_s] when the bar length is not known.
## [br]- The player at or under [member low_hp_fraction] of their health
##   lifts it by [member low_hp_boost_db]; one enemy left out of several by
##   [member last_enemy_boost_db]. The lift eases over [member boost_fade_s].
## [br]- A dead player (health 0) is no fight: it fades out.
##
## The fade is a level from 0 to 1 that moves in a straight line; the gain
## is its equal-power curve times the lift.
##
## Usage:
## [codeblock]
## var fl := FightLayerState.new(balance_audio.get("fight_layer", {}))
## fl.set_bar_s(2.52)
## fl.report(3, 0.8)             # every physics frame of a fight
## fl.clear()                    # room cleared
## player.volume_db = base_db + fl.gain_db(fl.step(delta))
## [/codeblock]

## Gain in dB that counts as silent.
const SILENT_DB: float = -80.0

## Seconds to fade in when a fight starts.
var fade_in_s: float = 0.6
## Bars of the track to fade out over.
var fade_out_bars: float = 1.0
## Seconds to fade out when the bar length is unknown.
var fade_out_s: float = 2.0
## Seconds the layer holds with no enemy alive before it fades.
var hold_s: float = 2.5
## Health share at or under which the layer lifts.
var low_hp_fraction: float = 0.3
## The lift in dB at low health.
var low_hp_boost_db: float = 1.5
## The lift in dB on the last enemy of several.
var last_enemy_boost_db: float = 1.0
## Seconds the lift takes to ease in and out.
var boost_fade_s: float = 0.8

var _bar_s: float = 0.0
var _alive: int = 0
var _peak_alive: int = 0
var _hp: float = 1.0
var _hold_left: float = 0.0
var _level: float = 0.0
var _boost_db: float = 0.0


## [param cfg] is balance.audio.fight_layer (fade_in_s, fade_out_bars,
## fade_out_s, hold_s, low_hp_fraction, low_hp_boost_db,
## last_enemy_boost_db, boost_fade_s).
func _init(cfg: Dictionary = {}) -> void:
	fade_in_s = maxf(0.0, _num(cfg, "fade_in_s", fade_in_s))
	fade_out_bars = maxf(0.0, _num(cfg, "fade_out_bars", fade_out_bars))
	fade_out_s = maxf(0.0, _num(cfg, "fade_out_s", fade_out_s))
	hold_s = maxf(0.0, _num(cfg, "hold_s", hold_s))
	low_hp_fraction = clampf(_num(cfg, "low_hp_fraction", low_hp_fraction), 0.0, 1.0)
	low_hp_boost_db = _num(cfg, "low_hp_boost_db", low_hp_boost_db)
	last_enemy_boost_db = _num(cfg, "last_enemy_boost_db", last_enemy_boost_db)
	boost_fade_s = maxf(0.0, _num(cfg, "boost_fade_s", boost_fade_s))


## Sets the playing track's bar length in seconds (0: unknown).
func set_bar_s(bar_s: float) -> void:
	_bar_s = maxf(0.0, bar_s)


## Reports the fight as it is now: [param enemies_alive] live enemies and
## the player's health as a share of its maximum ([param hp_fraction], 0
## when dead).
func report(enemies_alive: int, hp_fraction: float) -> void:
	_alive = maxi(0, enemies_alive)
	_hp = clampf(hp_fraction, 0.0, 1.0)
	if _alive > 0:
		_peak_alive = maxi(_peak_alive, _alive)
		_hold_left = hold_s
	else:
		_peak_alive = 0


## The room is cleared (or left): no enemies, no hold; the layer fades out.
func clear() -> void:
	_alive = 0
	_peak_alive = 0
	_hold_left = 0.0


## Silent at once (a new track, a new scene with no fight).
func reset() -> void:
	clear()
	_hp = 1.0
	_level = 0.0
	_boost_db = 0.0


## True while the layer should sound: an enemy alive or the hold running,
## and the player alive.
func is_fighting() -> bool:
	return _hp > 0.0 and (_alive > 0 or _hold_left > 0.0)


## The fade level the layer is moving to (0 or 1).
func target_level() -> float:
	return 1.0 if is_fighting() else 0.0


## The lift in dB the layer is moving to.
func target_boost_db() -> float:
	if not is_fighting():
		return 0.0
	var db: float = 0.0
	if _hp <= low_hp_fraction:
		db += low_hp_boost_db
	if _alive == 1 and _peak_alive > 1:
		db += last_enemy_boost_db
	return db


## The gain the layer is moving to, linear (0 silent, 1 full, above 1 lifted).
func target_gain() -> float:
	return target_level() * db_to_linear(target_boost_db())


## Seconds a full fade out takes on the current track.
func fade_out_seconds() -> float:
	return fade_out_bars * _bar_s if _bar_s > 0.0 and fade_out_bars > 0.0 else fade_out_s


## Advances by [param delta] seconds and returns the gain now (linear).
func step(delta: float) -> float:
	if _alive <= 0 and _hold_left > 0.0:
		_hold_left = maxf(0.0, _hold_left - delta)
	var target: float = target_level()
	var seconds: float = fade_in_s if target > _level else fade_out_seconds()
	_level = target if seconds <= 0.0 else move_toward(_level, target, delta / seconds)
	var boost: float = target_boost_db()
	_boost_db = boost if boost_fade_s <= 0.0 else lerpf(_boost_db, boost, 1.0 - exp(-delta / boost_fade_s))
	return gain()


## The gain now, linear.
func gain() -> float:
	return sin(clampf(_level, 0.0, 1.0) * PI * 0.5) * db_to_linear(_boost_db)


## The fade level now (0 to 1, a straight line in time).
func level() -> float:
	return _level


## [param linear_gain] in dB, [constant SILENT_DB] at or near zero.
static func gain_db(linear_gain: float) -> float:
	return SILENT_DB if linear_gain <= 0.0001 else linear_to_db(linear_gain)


## The fight layer of music cue [param cue] in [param cfg]
## (balance.audio.fight_layer): [code]{"layer": cue id, "bar_s": float}[/code],
## or empty when the track has none (not listed, or listed with an empty
## layer because its tempo could not be trusted).
static func track(cfg: Dictionary, cue: StringName) -> Dictionary:
	var tracks: Variant = cfg.get("tracks", {})
	if not (tracks is Dictionary) or not ((tracks as Dictionary).get(String(cue)) is Dictionary):
		return {}
	var t: Dictionary = (tracks as Dictionary)[String(cue)]
	var layer: String = str(t.get("layer", ""))
	if layer.is_empty():
		return {}
	return {"layer": layer, "bar_s": maxf(0.0, _num(t, "bar_s", 0.0))}


static func _num(d: Dictionary, key: String, fallback: float) -> float:
	var v: Variant = d.get(key, fallback)
	return float(v) if (v is float or v is int) else fallback
