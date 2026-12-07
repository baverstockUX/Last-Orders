class_name TellStyle
extends RefCounted
## How a non-boss tell looks (scorecard lane room-readability; enemies.md
## Core Rule 3, art bible 4.3): every wind-up wears a rim in its threat
## type's colour for the whole telegraph, and a shape above the head that
## says the same thing without colour (colour-blind safe):
## [codeblock]
## melee   Ember red F3   "!"            (clubs, bites, lunges, charges)
## ranged  Flame F4       reticle (+)    (arrows, bolts, ground waves)
## area    Spark F6       down chevrons  (lobs, drops, spore clouds, dice)
## [/codeblock]
## Read from balance.enemies.tells; every key falls back so a partial or
## missing block still draws a complete tell. Bosses keep their own staging.

const MELEE: StringName = &"melee"
const RANGED: StringName = &"ranged"
const AREA: StringName = &"area"

## Attack kinds per threat type ([member EnemyAttack.kind]); any other kind is area.
const MELEE_KINDS: Array[StringName] = [&"melee", &"hook", &"emerge", &"charge", &"line_dash", &"blink", &"cone"]
const RANGED_KINDS: Array[StringName] = [&"projectile", &"shockwave"]

const DEFAULT_COLOURS: Dictionary = {"melee": "#B3322F", "ranged": "#E0602F", "area": "#FFE27A"}

## False: tells draw as before the pass (debug legacy look, or data off).
var enabled: bool = true
## Threat type -> rim colour.
var colours: Dictionary = {}
## Rim width in art pixels while winding up, and in the imminent part.
var rim_px: int = 1
var imminent_rim_px: int = 2
## Share of the tell (from its end) that is "imminent", with a floor in seconds.
var imminent_share: float = 0.35
var imminent_min_s: float = 0.15
## Imminent pulse between the rim colour and Candle, in Hz (0 for steady).
var pulse_hz: float = 10.0
## Under Reduce flashing the imminent part keeps a steady rim (thicker only).
var reduce_flashing: bool = false
## Aim line (ranged) and drop marker (lob) styling, in world px.
var aim_line_px: float = 2.0
var aim_dash_px: float = 6.0
var aim_dash_speed: float = 60.0
var reticle_px: float = 9.0
var drop_ring_px: float = 3.0
## Reduce motion stops the marching dashes.
var reduce_motion: bool = false


## [param block]: balance.enemies.tells (may be empty). [param settings]:
## effective settings (reduce_flashing, photosensitivity, reduce_motion,
## readability_legacy).
func _init(block: Dictionary = {}, settings: Dictionary = {}) -> void:
	enabled = bool(block.get("enabled", true)) and not bool(settings.get("readability_legacy", false))
	var c: Variant = block.get("colours", {})
	var cd: Dictionary = c if c is Dictionary else {}
	for k: String in DEFAULT_COLOURS:
		var v: Variant = cd.get(k, DEFAULT_COLOURS[k])
		colours[k] = Color.from_string(str(v), Color(str(DEFAULT_COLOURS[k])))
	rim_px = clampi(int(_num(block, "rim_px", 1.0)), 1, 3)
	imminent_rim_px = clampi(int(_num(block, "imminent_rim_px", 2.0)), rim_px, 3)
	imminent_share = clampf(_num(block, "imminent_share", 0.35), 0.0, 1.0)
	imminent_min_s = clampf(_num(block, "imminent_min_s", 0.15), 0.0, 1.0)
	pulse_hz = clampf(_num(block, "pulse_hz", 10.0), 0.0, 15.0)
	aim_line_px = clampf(_num(block, "aim_line_px", 2.0), 1.0, 4.0)
	aim_dash_px = clampf(_num(block, "aim_dash_px", 6.0), 2.0, 32.0)
	aim_dash_speed = clampf(_num(block, "aim_dash_speed", 60.0), 0.0, 400.0)
	reticle_px = clampf(_num(block, "reticle_px", 9.0), 4.0, 24.0)
	drop_ring_px = clampf(_num(block, "drop_ring_px", 3.0), 1.0, 6.0)
	reduce_flashing = bool(settings.get("reduce_flashing", false)) or bool(settings.get("photosensitivity", false))
	reduce_motion = bool(settings.get("reduce_motion", false))


## A style from balance.enemies.tells and the effective [param settings];
## debug builds started with --readability-legacy get the pre-pass look.
static func from_tuning(block: Dictionary, settings: Dictionary) -> TellStyle:
	var s: Dictionary = settings.duplicate()
	if OS.is_debug_build() and OS.get_cmdline_user_args().has("--readability-legacy"):
		s["readability_legacy"] = true
	return TellStyle.new(block, s)


## The threat type of attack kind [param kind].
static func threat_type(kind: StringName) -> StringName:
	if MELEE_KINDS.has(kind):
		return MELEE
	if RANGED_KINDS.has(kind):
		return RANGED
	return AREA


## Rim colour of threat type [param threat].
func colour(threat: StringName) -> Color:
	return colours.get(String(threat), colours.get("melee", Color(str(DEFAULT_COLOURS["melee"]))))


## Seconds at the end of a [param tell_s] tell that count as imminent.
func imminent_s(tell_s: float) -> float:
	return clampf(maxf(tell_s * imminent_share, imminent_min_s), 0.0, maxf(tell_s, 0.0))


static func _num(d: Dictionary, key: String, fallback: float) -> float:
	var v: Variant = d.get(key, fallback)
	return float(v) if v is float or v is int else fallback
