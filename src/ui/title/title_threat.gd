class_name TitleThreat
extends RefCounted
## What stirs in the cellar under the title's tavern, and when: the rhythm
## of the threat beats and the state [TitleCellarLayer] and
## [TitleUnderglowLayer] draw from. Calm, a hint, calm, the big beat, and
## round again:
## [br]- always: a sickly light breathing behind the bars of three cellar
##   windows and through the bulkhead doors, in whole levels
##   ([method glow_level] 0 to 4 at the doors, [method under_level] 0 to 5
##   at the windows, their pools and their streaks in the wet road). In the
##   seconds before a beat it swells;
## [br]- in the calm, a few small things that say something is down there: a
##   shape crossing behind the bars of one window and blocking its light for
##   a moment ([method passer]), a feeler curling slowly out of the broken
##   window and drawing back ([method feeler_reach]), one pair of eyes
##   opening in the dark, glancing about and closing ([method eye_state],
##   [method eye_look]; the first within a second of the title appearing),
##   the light behind it pulsing with every glance ([method eye_pulse]),
##   the bulkhead doors straining a pixel against their bar
##   ([method leaf_offsets]), and every few seconds the lights going out
##   one after another along the wall and coming back, as something large
##   moves along under the building ([method sweep_dim_at]);
## [br]- a hint: two or three pairs of eyes behind the bars and the broken
##   door plank, tendrils feeling their way out over the road and drawing
##   back, a downstairs window burning green for a moment, or rats along
##   the wall;
## [br]- the big beat: the doors jolt from below (a thud, dust, the lantern
##   and the inn sign swinging, puddles ringing, rats fleeing, a growl),
##   jolt again (tendrils, green windows until the strike), then
##   lightning strikes and for
##   the length of the flash the doors stand ajar with something looking
##   out and the ground-floor wall is lit from its foot with the shadows of
##   three hooked fingers across it. When the flash ends the doors are shut.
## [br]Lightning from the storm puts the eyes out and may show the same
## glimpse. Pure arithmetic with an injected [RandomNumberGenerator]
## (ADR-0004): the same seed gives the same night; unit-tested without a
## scene.
##
## Reduced motion: no jolts or straining, no swinging lantern or sign, no
## dust, no rats, no tendrils or feeler, no passing shape and no puddle
## rings; a slower glow. Reduce flashing: no lightning is asked for; the
## glimpse and the shadows rise and sink slowly instead, and a green window
## fades in steps instead of flickering. Under either setting the big beat
## always sinks back to the calm (the glow and a pair of eyes): not even a
## held debug pose keeps it up.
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
## (two dips, well under three flashes a second). The letters stay gold.
const LOGO_GUTTER: PackedFloat32Array = [0.3, 0.3, 1.0, 1.0, 0.5, 0.2, 0.2, 0.7]
## The doors' lift per jolt frame: left door, right door (px, up is negative).
const JOLT_FRAMES: Array[Vector2i] = [
	Vector2i(-1, -2), Vector2i(-1, -2), Vector2i(0, -1), Vector2i(0, 0), Vector2i(0, -1), Vector2i(0, 0),
]
## The lantern's sideways swing after a jolt, a whole px per step.
const LANTERN_SWING: PackedInt32Array = [1, 1, 0, -1, -1, 0, 1, 0, -1, 0]
## Eye states.
enum Eye { SHUT, HALF, OPEN }
## Where a pair of eyes looks over its time open: whole px sideways, a step
## every [member eyes_look_s] (mirrored for every other pair).
const EYE_LOOK: PackedInt32Array = [0, 0, 1, 1, 0, -1, -1, 0]
## [method passer] when no shape is crossing that window.
const PASS_NONE: int = -1000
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
## The inn sign's swing step and the logo glow's gutter step.
var sign_step_s: float = 0.12
var logo_gutter_step_s: float = 0.08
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
## In the calm one pair opens by itself: the first after
## [member eyes_first_s] seconds, then every [member eyes_ambient_s] [min,
## max]. Seconds per glance step, and how many pairs a held "eyes" pose shows.
var eyes_first_s: float = 0.8
var eyes_ambient_s: Vector2 = Vector2(4.0, 7.0)
var eyes_look_s: float = 0.45
var eyes_hold_pairs: int = 3
## Levels the light behind a pair of eyes rises while they glance sideways.
var eyes_pulse: int = 1
## The light source behind each eye spot
## ([constant TitleUnderglowArt.EYE_SOURCE]).
var eye_source: PackedInt32Array = [1, 3, 2, 0]
## The x of each light source on the art
## ([constant TitleUnderglowArt.SOURCES]).
var source_x: PackedFloat32Array = [114.0, 333.0, 379.0, 422.0]
## Something large moving along under the building: the first pass after
## [member sweep_first_s], then every [member sweep_gap_s] [min, max]. It
## travels at [member sweep_px_s] from one end of the wall to the other and
## each light it passes under drops [member sweep_dim] levels for
## [member sweep_hold_s].
var sweep_first_s: float = 3.6
var sweep_gap_s: Vector2 = Vector2(5.0, 8.0)
var sweep_px_s: float = 150.0
var sweep_hold_s: float = 0.7
var sweep_dim: int = 2
## A shape crossing behind a cellar window's bars: the first after
## [member pass_first_s], then every [member pass_gap_s] [min, max]; a px
## every [member pass_step_s]; its width; and how many levels that window's
## light drops while the shape stands in front of it.
var pass_first_s: float = 1.4
var pass_gap_s: Vector2 = Vector2(3.5, 6.5)
var pass_step_s: float = 0.12
var pass_width_px: int = 5
var pass_dim: int = 2
## The width of each cellar window's opening in px
## ([constant TitleUnderglowArt.GRILLES_INNER]).
var grille_span_px: PackedInt32Array = [16, 16, 12]
## The slow feeler out of the broken window: the first after
## [member feeler_first_s], then every [member feeler_gap_s] [min, max];
## seconds out, held and back, and the whole steps of the way.
var feeler_first_s: float = 2.2
var feeler_gap_s: Vector2 = Vector2(5.0, 9.0)
var feeler_out_s: float = 1.8
var feeler_hold_s: float = 1.6
var feeler_back_s: float = 1.2
var feeler_steps: int = 14
## The doors straining against their bar: every [member strain_gap_s] [min,
## max], lifted a px for [member strain_s].
var strain_gap_s: Vector2 = Vector2(5.0, 9.0)
var strain_s: float = 0.3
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
## The least a flash's glimpse is held (peek.flash_min_s): the risen pose
## is never shorter than this, whatever [member peek_flash_s] says.
var peek_flash_min_s: float = 0.3
## True when the downstairs windows turn green on the big beat's second
## jolt (the painted threat keeps them warm: its light falls round the
## arch only).
var big_green_windows: bool = true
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
var _eye_wait: float = 0.0
var _pass_wait: float = 0.0
var _pass_t: float = -1.0
var _pass_i: int = 0
var _pass_dir: int = 1
var _feeler_wait: float = 0.0
var _feeler_t: float = -1.0
var _strain_wait: float = 0.0
var _strain_t: float = -1.0
var _sweep_wait: float = 0.0
var _sweep_t: float = -1.0
var _sweep_dir: int = 1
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
	eyes_first_s = maxf(0.0, float(eyes.get("first_s", eyes_first_s)))
	eyes_ambient_s = _pair(eyes.get("ambient_s"), eyes_ambient_s)
	eyes_look_s = maxf(0.1, float(eyes.get("look_s", eyes_look_s)))
	eyes_hold_pairs = maxi(1, int(eyes.get("hold_pairs", eyes_hold_pairs)))
	eyes_pulse = clampi(int(eyes.get("pulse_levels", eyes_pulse)), 0, MAX_UNDER)
	var sweep: Dictionary = _dict(cfg.get("sweep"))
	sweep_first_s = maxf(0.0, float(sweep.get("first_s", sweep_first_s)))
	sweep_gap_s = _pair(sweep.get("gap_s"), sweep_gap_s)
	sweep_px_s = maxf(10.0, float(sweep.get("speed_px_s", sweep_px_s)))
	sweep_hold_s = maxf(0.1, float(sweep.get("hold_s", sweep_hold_s)))
	sweep_dim = clampi(int(sweep.get("dim_levels", sweep_dim)), 0, MAX_UNDER)
	var passing: Dictionary = _dict(cfg.get("passer"))
	pass_first_s = maxf(0.0, float(passing.get("first_s", pass_first_s)))
	pass_gap_s = _pair(passing.get("gap_s"), pass_gap_s)
	pass_step_s = maxf(0.03, float(passing.get("step_s", pass_step_s)))
	pass_width_px = maxi(2, int(passing.get("width_px", pass_width_px)))
	pass_dim = clampi(int(passing.get("dim_levels", pass_dim)), 0, MAX_UNDER)
	var feeler: Dictionary = _dict(cfg.get("feeler"))
	feeler_first_s = maxf(0.0, float(feeler.get("first_s", feeler_first_s)))
	feeler_gap_s = _pair(feeler.get("gap_s"), feeler_gap_s)
	feeler_out_s = maxf(0.1, float(feeler.get("out_s", feeler_out_s)))
	feeler_hold_s = maxf(0.0, float(feeler.get("hold_s", feeler_hold_s)))
	feeler_back_s = maxf(0.1, float(feeler.get("back_s", feeler_back_s)))
	feeler_steps = maxi(2, int(feeler.get("steps", feeler_steps)))
	var strain: Dictionary = _dict(cfg.get("strain"))
	strain_gap_s = _pair(strain.get("gap_s"), strain_gap_s)
	strain_s = maxf(0.05, float(strain.get("hold_s", strain_s)))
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
	peek_flash_min_s = maxf(0.0, float(peek.get("flash_min_s", peek_flash_min_s)))
	peek_flash_s = maxf(maxf(0.05, peek_flash_min_s), float(peek.get("flash_s", peek_flash_s)))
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
	_step_ambient(delta)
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
	if _strain_t >= 0.0:
		# The seam opens a hair as the doors strain.
		base += 1
	return clampi(maxi(base, ceili(_surge)), 0, TitleCellarArt.MAX_GLOW)


## The breath alone: the level of [param pattern] held [param t] seconds
## into a cycle of [param period] seconds.
static func glow_base(t: float, pattern: PackedInt32Array, period: float) -> int:
	if pattern.is_empty() or period <= 0.0:
		return 0
	var i: int = int(fposmod(t, period) / period * float(pattern.size()))
	return pattern[clampi(i, 0, pattern.size() - 1)]


## The light behind the cellar windows, in their pools and in the wet road
## now (0 to [constant MAX_UNDER]): the calm breath (1 and 2 by default),
## swelling in the seconds before a beat, at the top after a jolt and while
## the doors stand ajar.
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


## Where the shape crossing behind cellar window [param grille] is now: the
## x of its left edge in px from the left of the opening (it enters from
## outside, so this starts negative), or [constant PASS_NONE].
func passer(grille: int) -> int:
	if not enabled or reduced or _pass_t < 0.0 or grille != _pass_i:
		return PASS_NONE
	return pass_x(_pass_t, pass_step_s, pass_width_px, _span(grille), _pass_dir)


## The left edge of a shape [param width] px wide, [param t] seconds into
## crossing an opening of [param span] px a px every [param step_s]:
## [param dir] 1 left to right, -1 right to left.
static func pass_x(t: float, step_s: float, width: int, span: int, dir: int) -> int:
	var k: int = int(t / maxf(step_s, 0.001))
	return -width + k if dir >= 0 else span - k


## The light of cellar window [param grille] now: [method under_level],
## less [member pass_dim] while the passing shape stands in front of its
## middle (never under 0).
func grille_level(grille: int) -> int:
	var level: int = under_level()
	var x: int = passer(grille)
	if x == PASS_NONE:
		return level
	@warning_ignore("integer_division")
	var mid: int = _span(grille) / 2
	return maxi(level - pass_dim, 0) if x <= mid and x + pass_width_px > mid else level


## Levels the light of source [param source] is up now because a pair of
## eyes in front of it is glancing sideways (0 or [member eyes_pulse]).
func eye_pulse(source: int) -> int:
	if not enabled:
		return 0
	for e: Dictionary in _eyes:
		var spot: int = int(e["spot"])
		if spot < eye_source.size() and eye_source[spot] == source \
				and eye_state(spot) == Eye.OPEN and eye_look(spot) != 0:
			return eyes_pulse
	return 0


## Levels the light of source [param source] is down now because the large
## thing moving along under the building is passing it (0 or
## [member sweep_dim]).
func sweep_dim_at(source: int) -> int:
	if not enabled or _sweep_t < 0.0 or source < 0 or source >= source_x.size():
		return 0
	return sweep_dim if sweep_hits(_sweep_t, source_x[source], _sweep_from(), sweep_px_s, sweep_hold_s) else 0


## True while a pass that set out from [param from_x] [param t] seconds ago
## at [param px_s] stands under the light at [param x]: from the moment it
## arrives, for [param hold_s].
static func sweep_hits(t: float, x: float, from_x: float, px_s: float, hold_s: float) -> bool:
	if t < 0.0 or px_s <= 0.0:
		return false
	var arrives: float = absf(x - from_x) / px_s
	return t >= arrives and t < arrives + hold_s


## The light of source [param source] now (a cellar window, or the bulkhead
## last), 0 to [constant MAX_UNDER]: [method grille_level] (the common
## [method under_level] at the bulkhead), up while eyes in front of it
## glance, down while the large thing passes under it.
func source_level(source: int) -> int:
	if not enabled:
		return 0
	var level: int = grille_level(source) if source < grille_span_px.size() else under_level()
	return clampi(level + eye_pulse(source) - sweep_dim_at(source), 0, MAX_UNDER)


## How far the slow feeler is out of the broken window now (0 to 1, in
## whole steps). Nothing under reduced motion.
func feeler_reach() -> float:
	if not enabled or reduced or _feeler_t < 0.0:
		return 0.0
	return tendril_at(_feeler_t, feeler_out_s, feeler_hold_s, feeler_back_s, feeler_steps)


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


## The brightness of the logo's candle glow now (1 as usual): it gutters
## for a moment after a thud of the big beat (the letters keep their gold;
## the cellar's light never reaches them). Always 1 under Reduce flashing
## and reduced motion.
func logo_gutter() -> float:
	if _logo_t < 0.0 or reduced or not flashes:
		return 1.0
	var i: int = int(_logo_t / logo_gutter_step_s)
	return LOGO_GUTTER[i] if i < LOGO_GUTTER.size() else 1.0


## How far each door is lifted now: x the left door, y the right (px, up
## is negative): the frames of a jolt, or the right door a px up while the
## doors strain in the calm. Zero under reduced motion.
func leaf_offsets() -> Vector2i:
	if reduced:
		return Vector2i.ZERO
	if _jolt_t < 0.0:
		return Vector2i(0, -1) if _strain_t >= 0.0 else Vector2i.ZERO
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


## Where the eyes at [param spot] look now: whole px sideways (-1, 0 or 1).
func eye_look(spot: int) -> int:
	for e: Dictionary in _eyes:
		if int(e["spot"]) == spot:
			return look_at(float(e["t"]) - eyes_half_s, eyes_look_s) * int(e.get("dir", 1))
	return 0


## The glance of a pair open for [param o] seconds, a step of
## [constant EYE_LOOK] every [param step_s].
static func look_at(o: float, step_s: float) -> int:
	if o < 0.0 or step_s <= 0.0:
		return 0
	return EYE_LOOK[int(o / step_s) % EYE_LOOK.size()]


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
## with [param p_hold] the picture freezes on its key pose. Under reduced
## motion or Reduce flashing the big beat, the glimpse and the shadow are
## never held: they play through and sink back to the calm. Returns false
## for an unknown name.
func force(what: StringName, p_hold: bool = false) -> bool:
	var hold: bool = p_hold and not ((reduced or not flashes) and what in [&"big", &"peek", &"shadow"])
	_hold = &""
	_sweep_t = -1.0
	_eyes.clear()
	_rats.clear()
	_peek_t = -1.0
	_jolt_t = -1.0
	_force_under = -1
	_tendril_t = -1.0
	_pass_t = -1.0
	_feeler_t = -1.0
	_strain_t = -1.0
	_clear_green()
	match what:
		&"calm":
			if hold:
				# The key pose: a moment the calm really passes through. A
				# shape coming across the first window, the feeler out, one
				# pair of eyes.
				_force_under = 2
				_pass_i = 0
				_pass_dir = 1
				_pass_t = pass_step_s * (float(pass_width_px) + 2.5)
				_feeler_t = feeler_out_s + 0.01
				_eyes.append({"spot": 0, "t": _glance_t(), "open_s": 99.0, "blink_at": 99.0, "dir": 1})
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
				_eyes.clear()
				for s: int in mini(eyes_hold_pairs, eye_spots):
					_eyes.append({"spot": s, "t": _glance_t(), "open_s": 99.0, "blink_at": 99.0, "dir": 1 if s % 2 == 0 else -1})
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
				_ripple_t = ripple_step_s * 2.5
				_sign_t = 0.0
				_dust_t = -1.0 if reduced else dust_s * 0.3
				if not reduced:
					_tendril_t = tendril_grow_s + 0.01
		&"peek":
			_start_peek(not flashes)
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
	_ripple_t = -1.0
	_sign_t = -1.0
	_tendril_t = -1.0
	_logo_t = -1.0
	_pass_t = -1.0
	_feeler_t = -1.0
	_strain_t = -1.0
	_eye_wait = eyes_first_s
	_pass_wait = pass_first_s
	_feeler_wait = feeler_first_s
	_strain_wait = _between(strain_gap_s)
	_sweep_t = -1.0
	_sweep_wait = sweep_first_s
	_clear_green()


# A moment into a pair's time open at which it glances sideways (held poses).
func _glance_t() -> float:
	return eyes_half_s + eyes_look_s * 2.0 + 0.01


# The first and last light along the wall: x the leftmost, y the rightmost.
func _sweep_ends() -> Vector2:
	if source_x.is_empty():
		return Vector2.ZERO
	var ends := Vector2(source_x[0], source_x[0])
	for x: float in source_x:
		ends.x = minf(ends.x, x)
		ends.y = maxf(ends.y, x)
	return ends


# Where the pass under the building sets out from: the first light on its way.
func _sweep_from() -> float:
	var ends: Vector2 = _sweep_ends()
	return ends.x if _sweep_dir >= 0 else ends.y


# Seconds a pass takes from the first light to the end of the last one's dip.
func _sweep_len() -> float:
	var ends: Vector2 = _sweep_ends()
	return (ends.y - ends.x) / sweep_px_s + sweep_hold_s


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
					"open_s": open_s, "blink_at": _rng.randf_range(0.35, 0.7) * open_s, "dir": 1 if i % 2 == 0 else -1,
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
	if _big_stage == 2 and _beat_t >= second_jolt_s:
		_big_stage = 3
		_jolt()
		_quake()
		if not reduced:
			_tendril_t = 0.0
		# The downstairs windows turn, the one nearest the cellar first.
		if big_green_windows:
			for i: int in _green.size():
				_green[i] = -0.15 * float(_green.size() - 1 - i)
	if _big_stage == 3 and _beat_t >= strike_s:
		_big_stage = 4
		if flashes:
			# The title strikes the storm, which calls on_lightning(). The
			# green goes out of the windows on the strike: in the flash they
			# are warm again, and the fingers' shadows keep off them (under
			# reduced motion their stepped fade runs on instead).
			if not reduced:
				_clear_green()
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
# glow leaps, the eyes go out and the feeler is snatched back.
func _jolt() -> void:
	events.append(EV_THUD)
	_feeler_t = -1.0
	_strain_t = -1.0
	_sweep_t = -1.0
	_surge = float(TitleCellarArt.MAX_GLOW)
	_under_surge = float(MAX_UNDER)
	_eyes.clear()
	_shake()
	if not reduced:
		_jolt_t = 0.0
		_ripple_t = 0.0


# A thud of the big beat reaches the whole picture: the inn sign swings
# and the logo's glow gutters.
func _quake() -> void:
	_logo_t = 0.0
	if reduced:
		return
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


# The small things of the calm: a pair of eyes, a shape behind the bars,
# the feeler, the straining doors and the pass under the building. Each
# waits its own seeded time and starts only in the calm; one already out
# plays to its end. The pass is a change of light, not of place, so it
# stays under reduced motion (slowed like the glow).
func _step_ambient(delta: float) -> void:
	_sweep_t = _advance(_sweep_t, delta / (glow_reduced_scale if reduced else 1.0), _sweep_len())
	_pass_t = _advance(_pass_t, delta, pass_step_s * float(pass_width_px + _span(_pass_i) + 1))
	_feeler_t = _advance(_feeler_t, delta, feeler_out_s + feeler_hold_s + feeler_back_s)
	_strain_t = _advance(_strain_t, delta, strain_s)
	if _beat != Beat.CALM or _peek_t >= 0.0:
		return
	_eye_wait -= delta
	if _eye_wait <= 0.0:
		_eye_wait = _between(eyes_ambient_s)
		if _eyes.is_empty() and eye_spots > 0:
			var open_s: float = _rng.randf_range(eyes_open_s.x, maxf(eyes_open_s.x, eyes_open_s.y))
			_eyes.append({
				"spot": _rng.randi_range(0, eye_spots - 1), "t": 0.0, "open_s": open_s,
				"blink_at": _rng.randf_range(0.35, 0.7) * open_s, "dir": 1 if _rng.randf() < 0.5 else -1,
			})
	_sweep_wait -= delta
	if _sweep_wait <= 0.0 and _sweep_t < 0.0:
		_sweep_wait = _between(sweep_gap_s) + _sweep_len()
		_sweep_dir = 1 if _rng.randf() < 0.5 else -1
		# Not into the swell before a beat: the lights are busy rising.
		if _wait > under_build_s + _sweep_len():
			_sweep_t = 0.0
	if reduced:
		return
	_pass_wait -= delta
	if _pass_wait <= 0.0 and _pass_t < 0.0:
		_pass_wait = _between(pass_gap_s)
		_pass_i = _rng.randi_range(0, maxi(grille_span_px.size() - 1, 0))
		_pass_dir = 1 if _rng.randf() < 0.5 else -1
		_pass_t = 0.0
	_feeler_wait -= delta
	if _feeler_wait <= 0.0 and _feeler_t < 0.0:
		_feeler_wait = _between(feeler_gap_s) + feeler_out_s + feeler_hold_s + feeler_back_s
		_feeler_t = 0.0
	_strain_wait -= delta
	if _strain_wait <= 0.0 and _strain_t < 0.0:
		_strain_wait = _between(strain_gap_s)
		_strain_t = 0.0


func _span(grille: int) -> int:
	return grille_span_px[grille] if grille >= 0 and grille < grille_span_px.size() else 0


func _between(pair: Vector2) -> float:
	return _rng.randf_range(pair.x, maxf(pair.x, pair.y))


# The large-scale pieces: the puddle rings, the sign, the tendrils, the
# green windows and the logo glow's gutter.
func _step_large(delta: float) -> void:
	_ripple_t = _advance(_ripple_t, delta, ripple_step_s * float(ripple_rings))
	_sign_t = _advance(_sign_t, delta, sign_step_s * float(SIGN_SWING.size()))
	_tendril_t = _advance(_tendril_t, delta, tendril_grow_s + tendril_hold_s + tendril_back_s)
	_logo_t = _advance(_logo_t, delta, logo_gutter_step_s * float(LOGO_GUTTER.size()))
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
