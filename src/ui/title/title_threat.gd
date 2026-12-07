class_name TitleThreat
extends RefCounted
## What stirs in the cellar under the title's tavern, and when: the rhythm
## of the threat beats and the state [TitleCellarLayer] and
## [TitleUnderglowLayer] draw from. Calm, a hint, calm, the big beat, and
## round again:
## [br]- always: a sickly light breathing through the cellar doors, the
##   barred cellar windows and the mortar of the whole footing, in whole
##   levels ([method glow_level] 0 to 4 at the doors, [method under_level]
##   0 to 5 along the wall and in the wet road), with short cracks of light
##   in the ground. In the seconds before a beat it swells;
## [br]- a hint: many pairs of eyes opening along the foot of the wall,
##   tendrils feeling their way out over the road and drawing back, a
##   downstairs window burning green for a moment, or rats along the wall;
## [br]- the big beat: the doors jolt from below (a thud, dust, the lantern
##   and the inn sign swinging, puddles ringing, a pulse of light running
##   out along the cracks, rats fleeing, a growl), jolt again (tendrils,
##   green windows), then lightning strikes and for the length of the flash
##   the doors stand ajar with something looking out and the walls are lit
##   from below with long clawed fingers thrown up them. When the flash
##   ends the doors are shut.
## [br]Lightning from the storm puts the eyes out and may show the same
## glimpse. Pure arithmetic with an injected [RandomNumberGenerator]
## (ADR-0004): the same seed gives the same night; unit-tested without a
## scene.
##
## Reduced motion: no jolts, no swinging lantern or sign, no dust, no rats,
## no tendrils, no puddle rings and no running pulse (the cracks fill
## slowly); a slower glow. Reduce flashing: no lightning is asked for; the
## glimpse and the fingers' shadow rise and sink slowly instead, and a
## green window fades in steps instead of flickering.
## [codeblock]
## var threat := TitleThreat.new(rng)
## threat.configure(cfg.get("threat", {}), reduced_motion, flashes_allowed)
## func _process(delta: float) -> void:
##     threat.step(delta)
##     for e: StringName in threat.events:
##         ...   # &"thud", &"growl", &"rats", &"strike", &"slam", &"eyes",
##               # &"big", &"tendrils", &"window"
## [/codeblock]

## The beats, in the order a night cycles through them.
enum Beat { CALM, EYES, RATS, BIG, TENDRILS, WINDOW }

## Events a step may raise.
const EV_THUD: StringName = &"thud"
const EV_GROWL: StringName = &"growl"
const EV_RATS: StringName = &"rats"
const EV_STRIKE: StringName = &"strike"
const EV_SLAM: StringName = &"slam"
const EV_EYES: StringName = &"eyes"
const EV_BIG: StringName = &"big"
const EV_TENDRILS: StringName = &"tendrils"
const EV_WINDOW: StringName = &"window"
## The hints, in the order the nights take them.
const HINTS: Array[Beat] = [Beat.EYES, Beat.TENDRILS, Beat.WINDOW, Beat.RATS]
## The brightest underglow level ([constant TitleUnderglowArt.MAX_LEVEL]).
const MAX_UNDER: int = 5
## The inn sign's sideways swing after a thud of the big beat, whole px.
const SIGN_SWING: PackedInt32Array = [2, 2, 1, 0, -1, -2, -1, 0, 1, 1, 0, -1, 0]
## The logo's candle glow guttering after a thud: its brightness per step
## (two dips, well under three flashes a second).
const LOGO_GUTTER: PackedFloat32Array = [0.3, 0.3, 1.0, 1.0, 0.5, 0.2, 0.2, 0.7]
## The doors' lift per jolt frame: left door, right door (px, up is negative).
const JOLT_FRAMES: Array[Vector2i] = [
	Vector2i(-1, -2), Vector2i(-1, -2), Vector2i(0, -1), Vector2i(0, 0), Vector2i(0, -1), Vector2i(0, 0),
]
## The lantern's sideways swing after a jolt, a whole px per step.
const LANTERN_SWING: PackedInt32Array = [1, 1, 0, -1, -1, 0, 1, 0, -1, 0]
## Eye states.
enum Eye { SHUT, HALF, OPEN }
## Where a rat comes out (behind the bulkhead's side wall) and where it is
## gone (behind the barrel), and the row its sprite sits on (art px).
const RAT_FROM_X: float = 404.0
const RAT_TO_X: float = 357.0
const RAT_Y: int = 296
## Where the first rat stops to sniff.
const RAT_PAUSE_X: float = 384.0

## False draws nothing and raises nothing.
var enabled: bool = true
## Seconds before the first hint, and between beats [min, max].
var first_s: float = 6.0
var calm_s: Vector2 = Vector2(9.0, 15.0)
## The first big beat begins no later than this many seconds into the
## night (0: no promise).
var first_big_by_s: float = 0.0
## The underglow along the wall: its resting breath (levels held in turn
## over [member under_period_s]), how long before a beat it starts to swell,
## the level it reaches before a hint and before the big beat, and the
## seconds a surge takes to fall one level.
var under_pattern: PackedInt32Array = [1, 1, 2, 2, 2, 1]
var under_period_s: float = 6.0
var under_build_s: float = 3.5
var under_build_hint: int = 3
var under_build_big: int = 4
var under_surge_step_s: float = 0.5
## Cracks: the share of their length lit at rest and at the top of the
## swell, the seconds a pulse takes to run their length, the seconds they
## take to go dark again, and the slow fill under reduced motion.
var crack_rest: float = 0.12
var crack_build: float = 0.4
var crack_pulse_s: float = 0.55
var crack_fade_s: float = 2.5
var crack_slow_fill_s: float = 2.0
## Puddle rings: seconds per ring, and how many rings a thud sends out.
var ripple_step_s: float = 0.09
var ripple_rings: int = 5
## Tendrils: seconds out, held and back, and the whole steps of the way.
var tendril_grow_s: float = 0.9
var tendril_hold_s: float = 1.2
var tendril_back_s: float = 0.7
var tendril_steps: int = 12
## A green window: seconds it burns, the length of a flicker frame, and
## the stepped fade used under Reduce flashing or reduced motion.
var window_on_s: float = 1.4
var window_flicker_s: float = 0.08
var window_fade_s: float = 0.9
var window_fade_steps: int = 4
## How many windows can turn ([constant TitleUnderglowLayer.PANES]).
var window_count: int = 2
## The inn sign's swing step, the logo glow's gutter step and how long the
## green stays under the logo's letters after a thud.
var sign_step_s: float = 0.12
var logo_gutter_step_s: float = 0.08
var logo_under_s: float = 2.2
## Rats fleeing at the start of the big beat [min, max] and their gap.
var rat_pour: Vector2i = Vector2i(4, 6)
var rat_pour_gap_s: float = 0.16
## The glow's resting breath: levels held in turn over [member glow_period_s].
var glow_pattern: PackedInt32Array = [1, 1, 2, 2, 3, 2, 2, 1]
var glow_period_s: float = 7.0
## Seconds a surge takes to fall one level.
var glow_surge_step_s: float = 0.4
var glow_reduced_scale: float = 2.0
## Eyes: seconds open [min, max], a blink's length, the half-lid frame, how
## many pairs [min, max] and the delay between pairs.
var eyes_open_s: Vector2 = Vector2(1.6, 2.8)
var eyes_blink_s: float = 0.1
var eyes_half_s: float = 0.09
var eyes_pairs: Vector2i = Vector2i(1, 2)
var eyes_stagger_s: float = 0.35
## How many places eyes can open ([constant TitleCellarLayer.EYE_SPOTS]).
var eye_spots: int = 4
## Rats: pace, run frame time, gap between two rats, the sniff, how many.
var rat_px_s: float = 44.0
var rat_frame_s: float = 0.08
var rat_gap_s: float = 0.4
var rat_pause_s: float = 0.35
var rat_count: Vector2i = Vector2i(1, 2)
## The big beat: jolt frame time, when the growl, the second jolt and the
## strike come after the first jolt, how long dust hangs, the lantern's
## swing step.
var jolt_frame_s: float = 0.05
var growl_s: float = 0.45
var second_jolt_s: float = 1.3
var strike_s: float = 1.9
var dust_s: float = 0.6
var lantern_step_s: float = 0.14
## The glimpse: its length on a flash, the chance a storm strike shows it,
## and the stepped fade used under Reduce flashing.
var peek_flash_s: float = 0.34
var peek_storm_chance: float = 0.35
var peek_fade_in_s: float = 0.9
var peek_hold_s: float = 1.4
var peek_fade_out_s: float = 0.9
var peek_fade_steps: int = 4
## Reduced motion and whether lightning may flash, as last configured.
var reduced: bool = false
var flashes: bool = true
## What happened on the last [method step].
var events: Array[StringName] = []
## Beats begun so far, in order (tests and the debug overlay).
var history: Array[Beat] = []

var _rng: RandomNumberGenerator
var _t: float = 0.0
var _wait: float = 0.0
var _small_since_big: int = 0
var _beat: Beat = Beat.CALM
var _beat_t: float = 0.0
var _surge: float = 0.0
var _jolt_t: float = -1.0
var _dust_t: float = -1.0
var _lantern_t: float = -1.0
var _big_stage: int = 0
var _peek_t: float = -1.0
var _peek_len: float = 0.0
var _peek_slow: bool = false
# Eye pairs awake: {spot, t (negative: not yet), open_s, blink_at}.
var _eyes: Array[Dictionary] = []
# Rats running: {t (negative: not yet), pause (bool)}.
var _rats: Array[Dictionary] = []
var _hold: StringName = &""
var _hint_i: int = 0
var _under_surge: float = 0.0
var _force_under: int = -1
var _crack_lit: float = 0.0
var _crack_t: float = -1.0
var _ripple_t: float = -1.0
var _sign_t: float = -1.0
var _tendril_t: float = -1.0
var _logo_t: float = -1.0
# Seconds each window has burned green (negative: not yet; INF: not at all).
var _green: PackedFloat32Array = []


func _init(rng: RandomNumberGenerator = null) -> void:
	_rng = rng
	if _rng == null:
		_rng = RandomNumberGenerator.new()
		_rng.seed = 40417
	configure({}, false, true)


## Applies balance.ui.title.threat [param cfg], reduced motion
## [param p_reduced] and whether lightning may flash [param p_flashes], and
## starts the night again from its first calm.
func configure(cfg: Dictionary, p_reduced: bool, p_flashes: bool) -> void:
	enabled = bool(cfg.get("enabled", enabled))
	first_s = maxf(0.0, float(cfg.get("first_s", first_s)))
	calm_s = _pair(cfg.get("calm_s"), calm_s)
	first_big_by_s = maxf(0.0, float(cfg.get("first_big_by_s", first_big_by_s)))
	var under: Dictionary = _dict(cfg.get("under"))
	var upattern: Variant = under.get("pattern")
	if upattern is Array and not (upattern as Array).is_empty():
		under_pattern = PackedInt32Array()
		for v: Variant in (upattern as Array):
			under_pattern.append(clampi(int(v), 0, MAX_UNDER))
	under_period_s = maxf(0.5, float(under.get("period_s", under_period_s)))
	under_build_s = maxf(0.0, float(under.get("build_s", under_build_s)))
	under_build_hint = clampi(int(under.get("build_hint", under_build_hint)), 0, MAX_UNDER)
	under_build_big = clampi(int(under.get("build_big", under_build_big)), 0, MAX_UNDER)
	under_surge_step_s = maxf(0.05, float(under.get("surge_step_s", under_surge_step_s)))
	var cracks: Dictionary = _dict(cfg.get("cracks"))
	crack_rest = clampf(float(cracks.get("rest", crack_rest)), 0.0, 1.0)
	crack_build = clampf(float(cracks.get("build", crack_build)), crack_rest, 1.0)
	crack_pulse_s = maxf(0.1, float(cracks.get("pulse_s", crack_pulse_s)))
	crack_fade_s = maxf(0.1, float(cracks.get("fade_s", crack_fade_s)))
	crack_slow_fill_s = maxf(0.1, float(cracks.get("slow_fill_s", crack_slow_fill_s)))
	ripple_step_s = maxf(0.03, float(_dict(cfg.get("ripples")).get("step_s", ripple_step_s)))
	var tendrils: Dictionary = _dict(cfg.get("tendrils"))
	tendril_grow_s = maxf(0.1, float(tendrils.get("grow_s", tendril_grow_s)))
	tendril_hold_s = maxf(0.0, float(tendrils.get("hold_s", tendril_hold_s)))
	tendril_back_s = maxf(0.1, float(tendrils.get("back_s", tendril_back_s)))
	tendril_steps = maxi(2, int(tendrils.get("steps", tendril_steps)))
	var window: Dictionary = _dict(cfg.get("window"))
	window_on_s = maxf(0.3, float(window.get("on_s", window_on_s)))
	window_flicker_s = maxf(0.04, float(window.get("flicker_s", window_flicker_s)))
	window_fade_s = maxf(0.1, float(window.get("fade_s", window_fade_s)))
	window_fade_steps = maxi(2, int(window.get("fade_steps", window_fade_steps)))
	var react: Dictionary = _dict(cfg.get("react"))
	sign_step_s = maxf(0.04, float(react.get("sign_step_s", sign_step_s)))
	logo_gutter_step_s = maxf(0.04, float(react.get("logo_gutter_step_s", logo_gutter_step_s)))
	logo_under_s = maxf(0.0, float(react.get("logo_under_s", logo_under_s)))
	var glow: Dictionary = _dict(cfg.get("glow"))
	var pattern: Variant = glow.get("pattern")
	if pattern is Array and not (pattern as Array).is_empty():
		glow_pattern = PackedInt32Array()
		for v: Variant in (pattern as Array):
			glow_pattern.append(clampi(int(v), 0, TitleCellarArt.MAX_GLOW))
	glow_period_s = maxf(0.5, float(glow.get("period_s", glow_period_s)))
	glow_surge_step_s = maxf(0.05, float(glow.get("surge_step_s", glow_surge_step_s)))
	glow_reduced_scale = maxf(1.0, float(glow.get("reduced_period_scale", glow_reduced_scale)))
	var eyes: Dictionary = _dict(cfg.get("eyes"))
	eyes_open_s = _pair(eyes.get("open_s"), eyes_open_s)
	eyes_blink_s = maxf(0.02, float(eyes.get("blink_s", eyes_blink_s)))
	eyes_half_s = maxf(0.02, float(eyes.get("half_s", eyes_half_s)))
	var pairs: Vector2 = _pair(eyes.get("pairs"), Vector2(eyes_pairs))
	eyes_pairs = Vector2i(maxi(1, int(pairs.x)), maxi(1, int(pairs.y)))
	eyes_stagger_s = maxf(0.0, float(eyes.get("stagger_s", eyes_stagger_s)))
	var rats: Dictionary = _dict(cfg.get("rats"))
	rat_px_s = maxf(4.0, float(rats.get("speed_px_s", rat_px_s)))
	rat_frame_s = maxf(0.02, float(rats.get("frame_s", rat_frame_s)))
	rat_gap_s = maxf(0.05, float(rats.get("gap_s", rat_gap_s)))
	rat_pause_s = maxf(0.0, float(rats.get("pause_s", rat_pause_s)))
	var count: Vector2 = _pair(rats.get("count"), Vector2(rat_count))
	rat_count = Vector2i(maxi(1, int(count.x)), maxi(1, int(count.y)))
	var pour: Vector2 = _pair(rats.get("pour"), Vector2(rat_pour))
	rat_pour = Vector2i(maxi(0, int(pour.x)), maxi(0, int(pour.y)))
	rat_pour_gap_s = maxf(0.05, float(rats.get("pour_gap_s", rat_pour_gap_s)))
	var jolt: Dictionary = _dict(cfg.get("jolt"))
	jolt_frame_s = maxf(0.02, float(jolt.get("frame_s", jolt_frame_s)))
	growl_s = maxf(0.0, float(jolt.get("growl_s", growl_s)))
	second_jolt_s = maxf(0.4, float(jolt.get("second_s", second_jolt_s)))
	strike_s = maxf(second_jolt_s + 0.3, float(jolt.get("strike_s", strike_s)))
	dust_s = maxf(0.1, float(jolt.get("dust_s", dust_s)))
	lantern_step_s = maxf(0.04, float(jolt.get("lantern_step_s", lantern_step_s)))
	var peek: Dictionary = _dict(cfg.get("peek"))
	peek_flash_s = maxf(0.05, float(peek.get("flash_s", peek_flash_s)))
	peek_storm_chance = clampf(float(peek.get("storm_chance", peek_storm_chance)), 0.0, 1.0)
	peek_fade_in_s = maxf(0.1, float(peek.get("fade_in_s", peek_fade_in_s)))
	peek_hold_s = maxf(0.0, float(peek.get("hold_s", peek_hold_s)))
	peek_fade_out_s = maxf(0.1, float(peek.get("fade_out_s", peek_fade_out_s)))
	peek_fade_steps = maxi(2, int(peek.get("fade_steps", peek_fade_steps)))
	reduced = p_reduced
	flashes = p_flashes
	_restart()


## Advances the night by [param delta] seconds; [member events] lists what
## happened in this step.
func step(delta: float) -> void:
	events.clear()
	if not enabled or delta <= 0.0 or _hold != &"":
		return
	_t += delta
	_surge = maxf(0.0, _surge - delta / glow_surge_step_s)
	_under_surge = maxf(0.0, _under_surge - delta / under_surge_step_s)
	_step_eyes(delta)
	_step_rats(delta)
	_step_large(delta)
	_jolt_t = _advance(_jolt_t, delta, jolt_frame_s * float(JOLT_FRAMES.size()))
	_dust_t = _advance(_dust_t, delta, dust_s)
	_lantern_t = _advance(_lantern_t, delta, lantern_step_s * float(LANTERN_SWING.size()))
	if _peek_t >= 0.0:
		_peek_t += delta
		if _peek_t >= _peek_len:
			_peek_t = -1.0
			# The doors are shut again, hard.
			events.append(EV_SLAM)
			_shake()
	if _beat == Beat.BIG:
		_step_big(delta)
	elif _beat == Beat.CALM:
		_wait -= delta
		if _wait <= 0.0:
			_begin(_pick())
	else:
		_beat_t += delta
		if _eyes.is_empty() and _rats.is_empty() and _tendril_t < 0.0 and not _any_green():
			_calm()


## Lightning struck (the storm's own, or the one this asked for): the eyes
## go out, and now and then the flash shows what is behind the doors.
func on_lightning() -> void:
	if not enabled or _hold != &"":
		return
	_eyes.clear()
	if _peek_t >= 0.0:
		return
	var asked: bool = _beat == Beat.BIG and _big_stage >= 3
	if asked or _rng.randf() < peek_storm_chance:
		_start_peek(false)


## The beat now.
func beat() -> Beat:
	return _beat


## Seconds until the next beat starts (0 during one).
func time_to_next() -> float:
	return maxf(_wait, 0.0) if _beat == Beat.CALM else 0.0


## The glow level now (0 to [constant TitleCellarArt.MAX_GLOW]): the slow
## breath, lifted by a surge after a jolt and held at the top while the
## doors stand ajar.
func glow_level() -> int:
	if not enabled:
		return 0
	if _peek_t >= 0.0:
		return TitleCellarArt.MAX_GLOW
	var base: int = glow_base(_t, glow_pattern, glow_period_s * (glow_reduced_scale if reduced else 1.0))
	return clampi(maxi(base, ceili(_surge)), 0, TitleCellarArt.MAX_GLOW)


## The breath alone: the level of [param pattern] held [param t] seconds
## into a cycle of [param period] seconds.
static func glow_base(t: float, pattern: PackedInt32Array, period: float) -> int:
	if pattern.is_empty() or period <= 0.0:
		return 0
	var i: int = int(fposmod(t, period) / period * float(pattern.size()))
	return pattern[clampi(i, 0, pattern.size() - 1)]


## The light along the whole foot of the wall and in the wet road now (0
## to [constant MAX_UNDER]): the calm breath (1 and 2 by default), swelling
## in the seconds before a beat, at the top after a jolt and while the
## doors stand ajar.
func under_level() -> int:
	if not enabled:
		return 0
	if _force_under >= 0:
		return _force_under
	if _peek_t >= 0.0:
		return MAX_UNDER
	var base: int = glow_base(_t, under_pattern, under_period_s * (glow_reduced_scale if reduced else 1.0))
	var build: int = 0
	if _beat == Beat.CALM:
		build = build_level(_wait, under_build_s, base, under_build_big if next_is_big() else under_build_hint)
	return clampi(maxi(maxi(base, build), ceili(_under_surge)), 0, MAX_UNDER)


## The swell before a beat: [param rest] until [param build_s] seconds
## before it, then up in whole levels to [param target] as [param wait]
## runs out.
static func build_level(wait: float, build_s: float, rest: int, target: int) -> int:
	if build_s <= 0.0 or wait >= build_s or target <= rest:
		return rest
	var f: float = 1.0 - maxf(wait, 0.0) / build_s
	return rest + clampi(ceili(f * float(target - rest)), 0, target - rest)


## True when the beat after this calm is the big one.
func next_is_big() -> bool:
	return _small_since_big >= 1


## The share of each crack's length that is lit now (0 to 1): a stub at
## rest, longer as the light swells, the whole crack once a pulse has run
## along it.
func crack_reach() -> float:
	if not enabled:
		return 0.0
	return clampf(maxf(crack_rest_for(under_level(), crack_rest, crack_build), _crack_lit), 0.0, 1.0)


## The resting share for underglow [param level]: [param rest] up to level
## 2, [param build] from level 4, half way between at 3.
static func crack_rest_for(level: int, rest: float, build: float) -> float:
	if level <= 0:
		return 0.0
	return lerpf(rest, build, clampf(float(level - 2) / 2.0, 0.0, 1.0))


## Where the bright head of a pulse is along the cracks (0 to 1), or -1
## when none is running.
func crack_head() -> float:
	if _crack_t < 0.0 or reduced:
		return -1.0
	return clampf(_crack_t / crack_pulse_s, 0.0, 1.0)


## The puddle ring showing now (0 the innermost), or -1.
func ripple_ring() -> int:
	if _ripple_t < 0.0 or reduced:
		return -1
	return ring_at(_ripple_t, ripple_step_s, ripple_rings)


## The ring [param t] seconds after a thud: one every [param step_s], gone
## after [param rings] of them.
static func ring_at(t: float, step_s: float, rings: int) -> int:
	if t < 0.0 or step_s <= 0.0:
		return -1
	var k: int = int(t / step_s)
	return k if k < rings else -1


## How far the tendrils are out now (0 to 1, in whole steps).
func tendril_reach() -> float:
	if _tendril_t < 0.0 or reduced:
		return 0.0
	return tendril_at(_tendril_t, tendril_grow_s, tendril_hold_s, tendril_back_s, tendril_steps)


## A tendril's reach [param t] seconds after it came out: out over
## [param grow], held for [param hold], back over [param back], in
## [param steps] whole steps.
static func tendril_at(t: float, grow: float, hold: float, back: float, steps: int) -> float:
	if t < 0.0 or t >= grow + hold + back:
		return 0.0
	var a: float = 1.0
	if t < grow:
		# Quick at first, then feeling its way.
		a = 1.0 - (1.0 - t / grow) * (1.0 - t / grow)
	elif t >= grow + hold:
		a = 1.0 - (t - grow - hold) / back
	var n: float = float(maxi(steps, 1))
	return clampf(ceilf(a * n) / n, 0.0, 1.0)


## How green downstairs window [param i] burns now (0 warm, 1 green): a
## flicker on and off at each end, or a stepped fade under Reduce flashing
## and reduced motion.
func window_green(i: int) -> float:
	if i < 0 or i >= _green.size() or _green[i] < 0.0 or is_inf(_green[i]):
		return 0.0
	if flashes and not reduced:
		return green_at(_green[i], window_on_s, window_flicker_s)
	return slow_alpha(_green[i], window_fade_s, maxf(window_on_s - window_fade_s, 0.0), window_fade_s, window_fade_steps)


## A green window [param t] seconds in: on for a [param flicker_s] frame,
## off for one, on until the end of [param on_s], with one more blink off
## just before it goes.
static func green_at(t: float, on_s: float, flicker_s: float) -> float:
	if t < 0.0 or t >= on_s:
		return 0.0
	if t >= flicker_s and t < flicker_s * 2.0:
		return 0.0
	if t >= on_s - flicker_s * 2.0 and t < on_s - flicker_s:
		return 0.0
	return 1.0


## How much of the fingers' shadow on the walls shows now (0 none, 1 the
## whole of it): whole for the length of a lightning flash; under Reduce
## flashing it rises slowly from the foot of the wall and sinks again.
func shadow_amount() -> float:
	if _peek_t < 0.0:
		return 0.0
	if not _peek_slow:
		return 1.0
	return slow_rise(_peek_t, peek_fade_in_s, peek_hold_s, peek_fade_out_s)


## True while the shadow is the slow one (it rises; the walls are not lit).
func shadow_slow() -> bool:
	return _peek_t >= 0.0 and _peek_slow


## The slow shadow's height [param t] seconds in (0 to 1): up over
## [param rise], held for [param hold], down over [param sink].
static func slow_rise(t: float, rise: float, hold: float, sink: float) -> float:
	if t < 0.0 or t >= rise + hold + sink:
		return 0.0
	if t < rise:
		return t / rise
	if t < rise + hold:
		return 1.0
	return 1.0 - (t - rise - hold) / sink


## The inn sign's sideways swing now (whole px at its foot).
func sign_dx() -> int:
	if _sign_t < 0.0 or reduced:
		return 0
	return SIGN_SWING[clampi(int(_sign_t / sign_step_s), 0, SIGN_SWING.size() - 1)]


## How much of the cellar's green lies under the logo's letters now (0
## none, 1 the bottom edge, 2 a deeper band while the doors stand ajar).
func logo_under() -> int:
	if not enabled or _logo_t < 0.0:
		return 0
	if _peek_t >= 0.0 and peek_alpha() >= 1.0:
		return 2
	return 1


## The brightness of the logo's candle glow now (1 as usual): it gutters
## for a moment after a thud of the big beat. Always 1 under Reduce
## flashing and reduced motion.
func logo_gutter() -> float:
	if _logo_t < 0.0 or reduced or not flashes:
		return 1.0
	var i: int = int(_logo_t / logo_gutter_step_s)
	return LOGO_GUTTER[i] if i < LOGO_GUTTER.size() else 1.0


## How far each door is lifted now: x the left door, y the right (px, up
## is negative). Zero under reduced motion.
func leaf_offsets() -> Vector2i:
	if _jolt_t < 0.0 or reduced:
		return Vector2i.ZERO
	return JOLT_FRAMES[clampi(int(_jolt_t / jolt_frame_s), 0, JOLT_FRAMES.size() - 1)]


## How much of the glimpse shows now: 0 none, 1 the doors ajar. Whole on a
## lightning flash; a stepped fade under Reduce flashing.
func peek_alpha() -> float:
	if _peek_t < 0.0:
		return 0.0
	if not _peek_slow:
		return 1.0
	return slow_alpha(_peek_t, peek_fade_in_s, peek_hold_s, peek_fade_out_s, peek_fade_steps)


## The stepped fade of the slow glimpse [param t] seconds in: up over
## [param fade_in], whole for [param hold], down over [param fade_out], in
## [param steps] equal steps.
static func slow_alpha(t: float, fade_in: float, hold: float, fade_out: float, steps: int) -> float:
	var a: float = 0.0
	if t < 0.0 or t >= fade_in + hold + fade_out:
		return 0.0
	if t < fade_in:
		a = t / fade_in
	elif t < fade_in + hold:
		return 1.0
	else:
		a = 1.0 - (t - fade_in - hold) / fade_out
	var n: float = float(maxi(steps, 1))
	return clampf(ceilf(a * n) / n, 0.0, 1.0)


## The state of the eyes at spot [param spot].
func eye_state(spot: int) -> Eye:
	for e: Dictionary in _eyes:
		if int(e["spot"]) == spot:
			return eye_at(float(e["t"]), float(e["open_s"]), float(e["blink_at"]), eyes_half_s, eyes_blink_s)
	return Eye.SHUT


## An eye pair's state [param t] seconds after it woke: a half-lid frame,
## open for [param open_s] with one blink at [param blink_at], a half-lid
## frame, shut.
static func eye_at(t: float, open_s: float, blink_at: float, half_s: float, blink_s: float) -> Eye:
	if t < 0.0 or t >= open_s + half_s * 2.0:
		return Eye.SHUT
	if t < half_s or t >= open_s + half_s:
		return Eye.HALF
	var o: float = t - half_s
	if o >= blink_at and o < blink_at + blink_s:
		return Eye.SHUT
	return Eye.OPEN


## The rats in sight: x, y of each sprite's left top (art px) and z its
## run frame (0 or 1).
func rats() -> Array[Vector3i]:
	var out: Array[Vector3i] = []
	for i: int in _rats.size():
		var r: Dictionary = _rats[i]
		var t: float = float(r["t"])
		if t < 0.0:
			continue
		var x: float = rat_x(t, rat_px_s, rat_pause_s if bool(r["pause"]) else 0.0)
		var moving: bool = not (bool(r["pause"]) and x == RAT_PAUSE_X)
		out.append(Vector3i(int(floorf(x)), RAT_Y + (i % 2), int(t / rat_frame_s) % 2 if moving else 0))
	return out


## Where a rat is [param t] seconds after it came out, running at
## [param px_s] with a stop of [param pause_s] at [constant RAT_PAUSE_X].
static func rat_x(t: float, px_s: float, pause_s: float) -> float:
	var to_pause: float = (RAT_FROM_X - RAT_PAUSE_X) / px_s
	if pause_s <= 0.0 or t <= to_pause:
		return maxf(RAT_FROM_X - t * px_s, RAT_TO_X) if pause_s <= 0.0 else RAT_FROM_X - t * px_s
	if t <= to_pause + pause_s:
		return RAT_PAUSE_X
	return maxf(RAT_PAUSE_X - (t - to_pause - pause_s) * px_s, RAT_TO_X)


## The lantern's sideways swing now (whole px).
func lantern_dx() -> int:
	if _lantern_t < 0.0 or reduced:
		return 0
	return LANTERN_SWING[clampi(int(_lantern_t / lantern_step_s), 0, LANTERN_SWING.size() - 1)]


## Seconds since dust was shaken off the doors, or -1.
func dust_age() -> float:
	return -1.0 if reduced else _dust_t


## How long the dust hangs.
func dust_life() -> float:
	return dust_s


## Debug and evidence: plays [param what] now ("eyes", "rats", "jolt",
## "big", "peek", "shadow", "glow", "tendrils", "window", "build", "calm");
## with [param hold] the picture freezes on its key pose. Returns false for
## an unknown name.
func force(what: StringName, hold: bool = false) -> bool:
	_hold = &""
	_eyes.clear()
	_rats.clear()
	_peek_t = -1.0
	_jolt_t = -1.0
	_force_under = -1
	_tendril_t = -1.0
	_clear_green()
	match what:
		&"calm":
			_force_under = 2 if hold else -1
		&"build":
			_beat = Beat.CALM
			_small_since_big = 1
			_wait = under_build_s
			if hold:
				_force_under = under_build_big
		&"tendrils":
			_begin(Beat.TENDRILS)
			if hold:
				_tendril_t = tendril_grow_s + 0.01
		&"window":
			_begin(Beat.WINDOW)
			if hold:
				_clear_green()
				_green[_green.size() - 1] = window_on_s * 0.5
		&"glow":
			_surge = float(TitleCellarArt.MAX_GLOW)
			_under_surge = float(MAX_UNDER)
		&"eyes":
			_begin(Beat.EYES)
			for e: Dictionary in _eyes:
				e["t"] = eyes_half_s + 0.01
				e["blink_at"] = 99.0
			if hold:
				for s: int in eye_spots:
					if not _eyes.any(func(e: Dictionary) -> bool: return int(e["spot"]) == s):
						_eyes.append({"spot": s, "t": eyes_half_s + 0.01, "open_s": 99.0, "blink_at": 99.0})
		&"rats":
			_begin(Beat.RATS)
			if hold:
				_rats = [{"t": 0.3, "pause": false}, {"t": 0.62, "pause": false}]
		&"jolt":
			_jolt()
			if hold:
				_dust_t = dust_s * 0.3
				_lantern_t = 0.0
		&"big":
			_begin(Beat.BIG)
			if hold:
				# The key pose: the flash, with everything out at once.
				_start_peek(not flashes)
				_peek_len = INF
				if _peek_slow:
					_peek_t = peek_fade_in_s + 0.01
				_crack_lit = 1.0
				_crack_t = -1.0
				_ripple_t = ripple_step_s * 2.5
				_sign_t = 0.0
				_dust_t = -1.0 if reduced else dust_s * 0.3
				if not reduced:
					_tendril_t = tendril_grow_s + 0.01
				for i: int in _green.size():
					_green[i] = window_on_s * 0.5
		&"peek":
			_start_peek(false)
			if hold:
				_peek_len = INF
		&"shadow":
			_start_peek(true)
			if hold:
				_peek_t = peek_fade_in_s * 0.75
		_:
			return false
	if hold:
		_hold = what
	return true


func _restart() -> void:
	_t = 0.0
	_beat = Beat.CALM
	_wait = first_s
	_small_since_big = 0
	_surge = 0.0
	_jolt_t = -1.0
	_dust_t = -1.0
	_lantern_t = -1.0
	_peek_t = -1.0
	_eyes.clear()
	_rats.clear()
	history.clear()
	_hold = &""
	_hint_i = 0
	_under_surge = 0.0
	_force_under = -1
	_crack_lit = 0.0
	_crack_t = -1.0
	_ripple_t = -1.0
	_sign_t = -1.0
	_tendril_t = -1.0
	_logo_t = -1.0
	_clear_green()


# Calm, a hint, calm, the big beat: every second beat is the big one. The
# hints take turns ([constant HINTS]); under reduced motion the rats and
# the tendrils stay home, so eyes and a green window stand in for them.
func _pick() -> Beat:
	if _small_since_big >= 1:
		return Beat.BIG
	var b: Beat = HINTS[_hint_i % HINTS.size()]
	_hint_i += 1
	if reduced and b == Beat.RATS:
		b = Beat.EYES
	if reduced and b == Beat.TENDRILS:
		b = Beat.WINDOW
	return b


func _begin(b: Beat) -> void:
	_beat = b
	_beat_t = 0.0
	history.append(b)
	match b:
		Beat.EYES:
			_small_since_big += 1
			var n: int = mini(_rng.randi_range(eyes_pairs.x, maxi(eyes_pairs.x, eyes_pairs.y)), eye_spots)
			var first: int = _rng.randi_range(0, maxi(eye_spots - 1, 0))
			for i: int in n:
				var open_s: float = _rng.randf_range(eyes_open_s.x, maxf(eyes_open_s.x, eyes_open_s.y))
				_eyes.append({
					"spot": (first + i) % maxi(eye_spots, 1), "t": -float(i) * eyes_stagger_s,
					"open_s": open_s, "blink_at": _rng.randf_range(0.35, 0.7) * open_s,
				})
			events.append(EV_EYES)
		Beat.RATS:
			_small_since_big += 1
			var n: int = _rng.randi_range(rat_count.x, maxi(rat_count.x, rat_count.y))
			for i: int in n:
				_rats.append({"t": -float(i) * rat_gap_s, "pause": i == 0 and _rng.randf() < 0.6})
			events.append(EV_RATS)
		Beat.TENDRILS:
			_small_since_big += 1
			_tendril_t = 0.0
			events.append(EV_TENDRILS)
		Beat.WINDOW:
			_small_since_big += 1
			_clear_green()
			if not _green.is_empty():
				_green[_rng.randi_range(0, _green.size() - 1)] = 0.0
			events.append(EV_WINDOW)
		Beat.BIG:
			_small_since_big = 0
			_big_stage = 0
			_eyes.clear()
			events.append(EV_BIG)
			_jolt()
			_quake()
			if not reduced:
				var n: int = _rng.randi_range(rat_pour.x, maxi(rat_pour.x, rat_pour.y))
				for i: int in n:
					_rats.append({"t": -float(i) * rat_pour_gap_s, "pause": false})
			_big_stage = 1


func _step_big(delta: float) -> void:
	_beat_t += delta
	if _big_stage == 1 and _beat_t >= growl_s:
		_big_stage = 2
		events.append(EV_GROWL)
	if _big_stage < 4:
		# The light holds at the top until the strike.
		_under_surge = float(MAX_UNDER)
	if reduced:
		_crack_lit = minf(1.0, _crack_lit + delta / crack_slow_fill_s)
	if _big_stage == 2 and _beat_t >= second_jolt_s:
		_big_stage = 3
		_jolt()
		_quake()
		if not reduced:
			_tendril_t = 0.0
		# The downstairs windows turn, the one nearest the cellar first.
		for i: int in _green.size():
			_green[i] = -0.15 * float(_green.size() - 1 - i)
	if _big_stage == 3 and _beat_t >= strike_s:
		_big_stage = 4
		if flashes:
			# The title strikes the storm, which calls on_lightning().
			events.append(EV_STRIKE)
		else:
			_start_peek(true)
	if _big_stage == 4 and _peek_t < 0.0 and _beat_t >= strike_s + 0.5 and _tendril_t < 0.0 and not _any_green():
		_calm()


func _calm() -> void:
	var first_hint: bool = history.size() == 1 and _beat != Beat.BIG
	_beat = Beat.CALM
	_wait = _rng.randf_range(calm_s.x, maxf(calm_s.x, calm_s.y))
	if first_hint and first_big_by_s > 0.0:
		# The first big beat is promised early: this calm is cut to fit,
		# but never shorter than the swell that leads into it.
		_wait = minf(_wait, maxf(first_big_by_s - _t, minf(under_build_s, _wait)))


# A bump from below: the doors lift, dust falls, the lantern swings, the
# glow leaps and the eyes go out.
func _jolt() -> void:
	events.append(EV_THUD)
	_surge = float(TitleCellarArt.MAX_GLOW)
	_under_surge = float(MAX_UNDER)
	_eyes.clear()
	_shake()
	if not reduced:
		_jolt_t = 0.0
		_ripple_t = 0.0


# A thud of the big beat reaches the whole picture: a pulse runs out along
# the cracks, the inn sign swings and the logo's glow gutters.
func _quake() -> void:
	_logo_t = 0.0
	if reduced:
		return
	_crack_t = 0.0
	_sign_t = 0.0


func _shake() -> void:
	if reduced:
		return
	_dust_t = 0.0
	_lantern_t = 0.0


func _start_peek(slow: bool) -> void:
	_peek_slow = slow
	_peek_t = 0.0
	_peek_len = peek_fade_in_s + peek_hold_s + peek_fade_out_s if slow else peek_flash_s
	_surge = float(TitleCellarArt.MAX_GLOW)
	_under_surge = float(MAX_UNDER)


func _step_eyes(delta: float) -> void:
	for e: Dictionary in _eyes:
		e["t"] = float(e["t"]) + delta
	_eyes = _eyes.filter(func(e: Dictionary) -> bool: return float(e["t"]) < float(e["open_s"]) + eyes_half_s * 2.0)


func _step_rats(delta: float) -> void:
	if reduced:
		_rats.clear()
		return
	for r: Dictionary in _rats:
		r["t"] = float(r["t"]) + delta
	_rats = _rats.filter(func(r: Dictionary) -> bool:
		var t: float = float(r["t"])
		return t < 0.0 or rat_x(t, rat_px_s, rat_pause_s if bool(r["pause"]) else 0.0) > RAT_TO_X)


# The large-scale pieces: the pulse along the cracks, the puddle rings, the
# sign, the tendrils, the green windows and the green under the logo.
func _step_large(delta: float) -> void:
	if _crack_t >= 0.0:
		_crack_t += delta
		_crack_lit = maxf(_crack_lit, clampf(_crack_t / crack_pulse_s, 0.0, 1.0))
		if _crack_t >= crack_pulse_s:
			_crack_t = -1.0
	elif _beat != Beat.BIG:
		_crack_lit = maxf(0.0, _crack_lit - delta / crack_fade_s)
	_ripple_t = _advance(_ripple_t, delta, ripple_step_s * float(ripple_rings))
	_sign_t = _advance(_sign_t, delta, sign_step_s * float(SIGN_SWING.size()))
	_tendril_t = _advance(_tendril_t, delta, tendril_grow_s + tendril_hold_s + tendril_back_s)
	if _peek_t < 0.0:
		_logo_t = _advance(_logo_t, delta, logo_under_s)
	var green_len: float = window_on_s if flashes and not reduced else window_fade_s + maxf(window_on_s, window_fade_s)
	for i: int in _green.size():
		if not is_inf(_green[i]):
			_green[i] += delta
			if _green[i] >= green_len:
				_green[i] = INF


func _any_green() -> bool:
	for t: float in _green:
		if not is_inf(t):
			return true
	return false


func _clear_green() -> void:
	_green.resize(maxi(window_count, 0))
	_green.fill(INF)


static func _advance(t: float, delta: float, length: float) -> float:
	if t < 0.0:
		return -1.0
	return t + delta if t + delta < length else -1.0


static func _dict(v: Variant) -> Dictionary:
	return v if v is Dictionary else {}


static func _pair(v: Variant, fallback: Vector2) -> Vector2:
	if v is Array and (v as Array).size() >= 2:
		return Vector2(float(v[0]), float(v[1]))
	return fallback
