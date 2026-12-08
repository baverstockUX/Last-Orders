class_name TellStyle
extends RefCounted
## How a non-boss tell looks (scorecard lane room-readability, art round 2;
## enemies.md Core Rule 3, art bible 4.3): every wind-up wears an Ember red
## F3 rim for the whole telegraph. Ember red is the one hostile colour: the
## threat types share it, and a shape above the head says which attack is
## coming (the colour-blind safe cue):
## [codeblock]
## glyph     kinds                                   over the head
## bang      melee, hook, emerge, blink, cone        "!" (plus a swing arc at the weapon)
## charge    charge, line_dash                       two chevrons pointing the way it runs
## reticle   projectile, shockwave                   reticle (+)
## drop      anything else (lobs, drops, dice)       two down chevrons
## [/codeblock]
## "Imminent" is said by shape and rhythm, never by another colour: the rim
## thickens, its pulse quickens (to Flame F4, the light step of the same
## ramp), and the aim line goes solid. Candle and Spark stay the player's
## and the crit's colours.
## Read from balance.enemies.tells; every key falls back so a partial or
## missing block still draws a complete tell. Bosses keep their own staging.

const MELEE: StringName = &"melee"
const RANGED: StringName = &"ranged"
const AREA: StringName = &"area"

## Attack kinds per threat type ([member EnemyAttack.kind]); any other kind is area.
const MELEE_KINDS: Array[StringName] = [&"melee", &"hook", &"emerge", &"charge", &"line_dash", &"blink", &"cone"]
const RANGED_KINDS: Array[StringName] = [&"projectile", &"shockwave"]

## Glyphs over the head, one per attack class ([method glyph_for]).
const GLYPH_BANG: StringName = &"bang"
const GLYPH_CHARGE: StringName = &"charge"
const GLYPH_RETICLE: StringName = &"reticle"
const GLYPH_DROP: StringName = &"drop"
const CHARGE_KINDS: Array[StringName] = [&"charge", &"line_dash"]

const DEFAULT_COLOURS: Dictionary = {"melee": "#B3322F", "ranged": "#B3322F", "area": "#B3322F"}
## The light beat of the pulse: Flame F4, one step up the Ember ramp.
const DEFAULT_PULSE_COLOUR: String = "#E0602F"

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
## Imminent pulse between the rim colour and [member pulse_colour], in Hz
## (0 for steady).
var pulse_hz: float = 10.0
## The slower pulse while winding up, in Hz (0 for a steady rim).
var wind_pulse_hz: float = 3.0
## The light beat of either pulse (Flame F4 by default).
var pulse_colour: Color = Color(DEFAULT_PULSE_COLOUR)
## Under Reduce flashing the imminent part keeps a steady rim (thicker only).
var reduce_flashing: bool = false
## Aim line (ranged) and drop marker (lob) styling, in world px.
var aim_line_px: float = 2.0
var aim_dash_px: float = 6.0
var aim_dash_speed: float = 60.0
var reticle_px: float = 9.0
var drop_ring_px: float = 3.0
## Aim brackets: the gap between the hero's box and the brackets at their
## tightest, and the box (feet centred, world px) they frame.
var bracket_px: float = 3.0
var hero_box_px: Vector2 = Vector2(24, 48)
## Art round 6 ([lane:combat]): how long after a tell's nominal end its
## release is first drawn (the body's flash frames and the physics step
## put it a couple of frames late), so the imminent beats are counted to
## the frame the release really shows on. 0 counts to the nominal end.
var release_lag_s: float = 0.0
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
	wind_pulse_hz = clampf(_num(block, "wind_pulse_hz", 3.0), 0.0, pulse_hz)
	pulse_colour = Color.from_string(str(block.get("pulse_colour", DEFAULT_PULSE_COLOUR)), Color(DEFAULT_PULSE_COLOUR))
	aim_line_px = clampf(_num(block, "aim_line_px", 2.0), 1.0, 4.0)
	aim_dash_px = clampf(_num(block, "aim_dash_px", 6.0), 2.0, 32.0)
	aim_dash_speed = clampf(_num(block, "aim_dash_speed", 60.0), 0.0, 400.0)
	reticle_px = clampf(_num(block, "reticle_px", 9.0), 4.0, 24.0)
	drop_ring_px = clampf(_num(block, "drop_ring_px", 3.0), 1.0, 6.0)
	bracket_px = clampf(_num(block, "bracket_px", 3.0), 1.0, 12.0)
	var box: Variant = block.get("hero_box_px", [24, 48])
	if box is Array and (box as Array).size() >= 2 and ((box as Array)[0] is float or (box as Array)[0] is int) and ((box as Array)[1] is float or (box as Array)[1] is int):
		hero_box_px = Vector2(clampf(float(box[0]), 8.0, 96.0), clampf(float(box[1]), 8.0, 128.0))
	release_lag_s = clampf(_num(block, "release_lag_s", 0.0), 0.0, 0.25)  # [lane:combat] art round 6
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


## The glyph over the head for attack kind [param kind] (see the class
## description): melee and ranged never share a shape.
static func glyph_for(kind: StringName) -> StringName:
	if CHARGE_KINDS.has(kind):
		return GLYPH_CHARGE
	match threat_type(kind):
		MELEE:
			return GLYPH_BANG
		RANGED:
			return GLYPH_RETICLE
	return GLYPH_DROP


## Rim colour of threat type [param threat].
func colour(threat: StringName) -> Color:
	return colours.get(String(threat), colours.get("melee", Color(str(DEFAULT_COLOURS["melee"]))))


## Seconds at the end of a [param tell_s] tell that count as imminent.
func imminent_s(tell_s: float) -> float:
	return clampf(maxf(tell_s * imminent_share, imminent_min_s), 0.0, maxf(tell_s, 0.0))


## Art round 6 ([lane:combat]): length of one imminent beat, the light or
## the dark half of a pulse period (1 / (2 x [member pulse_hz])); 0 for a
## steady rim. At 7.5 Hz a beat is exactly 4 frames at 60 fps.
func beat_s() -> float:
	return 0.5 / pulse_hz if pulse_hz > 0.0 else 0.0


## Art round 6 ([lane:combat]): the imminent part of a [param tell_s] tell
## as the rim draws it: [method imminent_s] rounded to the nearest odd whole
## number of beats ([method beat_s]), so the imminent pulse is an even
## alternation that starts and ends on a full light beat. Never longer than
## the tell (fewer beats then); unchanged for a steady rim.
func imminent_span_s(tell_s: float) -> float:
	var raw: float = imminent_s(tell_s)
	var beat: float = beat_s()
	if beat <= 0.0 or tell_s <= 0.0:
		return raw
	var n: int = maxi(1, int(roundf(raw / beat)))
	if n % 2 == 0:
		n += 1 if raw / beat >= float(n) else -1
	n = maxi(n, 1)
	while n > 1 and float(n) * beat > tell_s + 0.0001:
		n -= 2
	return minf(float(n) * beat, maxf(tell_s, 0.0))


static func _num(d: Dictionary, key: String, fallback: float) -> float:
	var v: Variant = d.get(key, fallback)
	return float(v) if v is float or v is int else fallback
