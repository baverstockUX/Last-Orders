class_name Assist
extends RefCounted
## Gentle Nights, the assist options (design/gdd/scorecard/gentle-nights.md).
## Pure: built from the effective settings, the profile's assist record and
## the balance.assist section, so every rule is unit-tested without a scene.
## Gameplay reads it through one marked hook each:
## [codeblock]
## var dmg: int = Assist.current().scale_damage(calc.incoming(...))   # player hurt path
## var tell: float = authored * Assist.current().telegraph_mult()     # enemy tell start
## run.luck += Assist.current().starting_luck()                       # RunFlow.start_run
## [/codeblock]
## Settings keys: "assist_gentle" (the master switch), "assist_damage_pct",
## "assist_tell_pct", "assist_luck" and "assist_steadying". The profile's
## [member ProfileData.assist] holds "steadying_falls" (see [GentleNights]).

## Setting keys, in Assist tab order.
const KEY_GENTLE: String = "assist_gentle"
const KEY_DAMAGE: String = "assist_damage_pct"
const KEY_TELL: String = "assist_tell_pct"
const KEY_LUCK: String = "assist_luck"
const KEY_STEADYING: String = "assist_steadying"
const KEYS: PackedStringArray = [KEY_GENTLE, KEY_DAMAGE, KEY_TELL, KEY_LUCK, KEY_STEADYING]
## Profile record key: falls counted while Steadying was on.
const STEADYING_FALLS: String = "steadying_falls"

## Used when balance.assist is missing (tests, a broken data file). Mirrors
## data/balance/assist.json.
const FALLBACK: Dictionary = {
	"options": {
		"assist_damage_pct": [[100, "100%"], [80, "80%"], [60, "60%"], [40, "40%"]],
		"assist_tell_pct": [[100, "Normal"], [125, "+25%"], [150, "+50%"]],
		"assist_luck": [[0, "None"], [1, "+1"], [2, "+2"]],
	},
	"labels": {
		"assist_gentle": "Gentle Nights", "assist_damage_pct": "Damage taken",
		"assist_tell_pct": "Longer enemy tells", "assist_luck": "Extra starting Luck",
		"assist_steadying": "Steadying",
	},
	"preset": {"assist_damage_pct": 60, "assist_tell_pct": 125, "assist_luck": 1, "assist_steadying": true},
	"steadying": {"per_fall_pct": 2, "cap_pct": 20},
	"offer": {"deaths_in_a_row": 3, "max_act": 1, "delay_s": 1.4, "card_width_px": 380, "card_width_per_text_pct": 1.6},
	"text": {},
}

var _settings: Dictionary
var _state: Dictionary
var _cfg: Dictionary


## [param settings] is the effective settings, [param state] the profile's
## assist record and [param cfg] the balance.assist section ({} uses
## [constant FALLBACK]).
func _init(settings: Dictionary = {}, state: Dictionary = {}, cfg: Dictionary = {}) -> void:
	_settings = settings
	_state = state
	_cfg = config(cfg)


## The assist in force now: the live profile and the loaded data. Safe
## before boot (everything neutral).
static func current() -> Assist:
	var db: GameDb = GameData.db
	var cfg: Dictionary = db.balance("assist") if db != null and db.balance_sections().has("assist") else {}
	return Assist.new(Profile.data.effective_settings(), Profile.data.assist, cfg)


## [param cfg] with every missing block taken from [constant FALLBACK].
static func config(cfg: Dictionary) -> Dictionary:
	var out: Dictionary = FALLBACK.duplicate(true)
	for k: String in cfg.keys():
		if cfg[k] is Dictionary and out.get(k) is Dictionary:
			(out[k] as Dictionary).merge(cfg[k] as Dictionary, true)
		else:
			out[k] = cfg[k]
	return out


## The [value, label] options of [param key] ("assist_damage_pct",
## "assist_tell_pct", "assist_luck"); the first is the neutral value.
static func options(cfg: Dictionary, key: String) -> Array:
	var o: Variant = (config(cfg)["options"] as Dictionary).get(key, [])
	return o if o is Array and not (o as Array).is_empty() else [[0, "0"]]


## The neutral (no help) value of every assist key.
static func neutral(cfg: Dictionary) -> Dictionary:
	return {
		KEY_GENTLE: false, KEY_STEADYING: false,
		KEY_DAMAGE: int(options(cfg, KEY_DAMAGE)[0][0]),
		KEY_TELL: int(options(cfg, KEY_TELL)[0][0]),
		KEY_LUCK: int(options(cfg, KEY_LUCK)[0][0]),
	}


## The settings-screen specs of the Assist tab ([SettingsModel] kinds).
static func setting_specs(cfg: Dictionary) -> Array[Dictionary]:
	var c: Dictionary = config(cfg)
	var labels: Dictionary = c["labels"]
	var out: Array[Dictionary] = []
	out.append({"key": KEY_GENTLE, "tab": &"assist", "kind": &"toggle", "label": str(labels.get(KEY_GENTLE, "Gentle Nights"))})
	for key: String in [KEY_DAMAGE, KEY_TELL, KEY_LUCK]:
		out.append({"key": key, "tab": &"assist", "kind": &"choice", "label": str(labels.get(key, key)),
			"options": options(c, key)})
	out.append({"key": KEY_STEADYING, "tab": &"assist", "kind": &"toggle", "label": str(labels.get(KEY_STEADYING, "Steadying"))})
	return out


## The values the master switch sets: the preset when [param on], every key
## neutral when off. Includes the switch itself.
static func master_values(cfg: Dictionary, on: bool) -> Dictionary:
	var out: Dictionary = neutral(cfg)
	if on:
		var preset: Dictionary = config(cfg)["preset"]
		for k: String in [KEY_DAMAGE, KEY_TELL, KEY_LUCK]:
			if preset.has(k):
				out[k] = int(preset[k])
		out[KEY_STEADYING] = bool(preset.get(KEY_STEADYING, false))
	out[KEY_GENTLE] = on
	return out


## True when any help is in force in [param settings] (what the master
## switch shows after a single option changes).
static func any_help(settings: Dictionary, cfg: Dictionary = {}) -> bool:
	var n: Dictionary = neutral(cfg)
	for k: String in [KEY_DAMAGE, KEY_TELL, KEY_LUCK]:
		if legal(cfg, k, settings.get(k, n[k])) != int(n[k]):
			return true
	return settings.get(KEY_STEADYING, false) == true


## [param v] when it is one of [param key]'s option values, else the
## neutral value (a hand-edited or stale save never gives odd help).
static func legal(cfg: Dictionary, key: String, v: Variant) -> int:
	var opts: Array = options(cfg, key)
	if v is int or v is float:
		for o: Variant in opts:
			if o is Array and int((o as Array)[0]) == int(v):
				return int(v)
	return int(opts[0][0])


## True when any Gentle Nights help is on.
func is_on() -> bool:
	return any_help(_settings, _cfg)


## Multiplier on damage the player takes from the Damage taken option and
## Steadying together, in (0, 1]: pct / 100 x (1 - steadying).
func damage_taken_mult() -> float:
	var pct: int = legal(_cfg, KEY_DAMAGE, _settings.get(KEY_DAMAGE, 100))
	return clampf(float(pct) / 100.0, 0.0, 1.0) * (1.0 - steadying_resist())


## Damage the player takes after help: [param dmg] x [method damage_taken_mult],
## rounded, never below 1 for a hit that did damage (help softens, it never
## makes the player untouchable). 0 or less passes through.
func scale_damage(dmg: int) -> int:
	if dmg <= 0:
		return dmg
	return maxi(1, roundi(float(dmg) * damage_taken_mult()))


## Multiplier on every enemy tell (wind-up) length, never below 1.0.
func telegraph_mult() -> float:
	var pct: int = legal(_cfg, KEY_TELL, _settings.get(KEY_TELL, 100))
	return maxf(1.0, float(pct) / 100.0)


## Extra Luck tokens a new night starts with (0 or more).
func starting_luck() -> int:
	return maxi(0, legal(_cfg, KEY_LUCK, _settings.get(KEY_LUCK, 0)))


## Steadying damage resistance, 0.0 to cap: falls x per_fall_pct while
## Steadying is on, else 0.
func steadying_resist() -> float:
	if _settings.get(KEY_STEADYING, false) != true:
		return 0.0
	return float(steadying_pct()) / 100.0


## Steadying as whole percent from the falls counted (whether or not it is
## on now): min(falls x per_fall_pct, cap_pct).
func steadying_pct() -> int:
	var st: Dictionary = _cfg["steadying"]
	var falls: int = maxi(0, int(_state.get(STEADYING_FALLS, 0)))
	return clampi(falls * int(st.get("per_fall_pct", 2)), 0, maxi(0, int(st.get("cap_pct", 20))))


## Combat game speed. Always 1.0: "slower fights" is not offered, because
## the player's movement integrates the real physics delta and only part of
## combat follows the combat clock, so a partial slow-down would feel wrong
## (gentle-nights.md Edge Cases). Kept so callers have one place to ask.
func time_scale() -> float:
	return 1.0


## The balance.assist section with fallbacks filled in.
func settings_config() -> Dictionary:
	return _cfg

