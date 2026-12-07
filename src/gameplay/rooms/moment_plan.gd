class_name MomentPlan
extends RefCounted
## What one staged moment will do, resolved from balance.rooms.moments and
## the accessibility settings before it starts: its [MomentTimeline] and the
## numbers the view needs (zoom, push lengths, shake, fades). Building the
## plan is pure, so the settings gates are unit tested here and nowhere else:
## [br]- Reduce motion: no slow motion, no camera push, no slides or slams
## (things appear or fade instead). The last kill keeps a short freeze so the
## beat still lands.
## [br]- Hit-stop full, reduced or off: scales every freeze.
## [br]- Screen shake percent: applied by [RoomFeedbackBus] when the shake
## is requested, so the plan carries the unscaled amplitude.
## [br]- Reduce flashing: the level-up burst is drawn dimmer.
##
## Beat ids are the constants below; [RoomMoments] acts on them.
##
## Usage:
## [codeblock]
## var a11y: Dictionary = MomentPlan.access(settings, stop_mult)
## var plan: MomentPlan = MomentPlan.last_kill(cfg, false, a11y)
## plan.timeline.advance(delta)
## camera.push_at(point, plan.f("zoom"), plan.f("push_in_s"), -1.0, plan.f("push_out_s"))
## [/codeblock]

const BEAT_START: StringName = &"start"
const BEAT_CARD: StringName = &"card"
const BEAT_BARS_OUT: StringName = &"bars_out"
const BEAT_RELEASE: StringName = &"release"
const BEAT_END: StringName = &"end"

const CUE_LAST_KILL: StringName = &"moment_last_kill"
const CUE_DEATH: StringName = &"moment_death"
const CUE_BOSS_CARD: StringName = &"moment_boss_card"
const CUE_LEVEL_UP: StringName = &"moment_levelup"

## Which moment this is: "last_kill", "boss_kill", "death", "level_up" or
## "boss_entrance".
var id: StringName = &""
var timeline: MomentTimeline
## The sound cue fired on the start beat (the boss card fires its own on the
## card beat).
var cue: StringName = &""
## True when the camera pushes in (false under Reduce motion or zoom 1).
var pushes: bool = false
var _values: Dictionary = {}


## A resolved number of the plan ([param fallback] when it has none).
func f(key: String, fallback: float = 0.0) -> float:
	return float(_values.get(key, fallback))


## A resolved text of the plan.
func text(key: String, fallback: String = "") -> String:
	return str(_values.get(key, fallback))


## The accessibility inputs every builder takes, from the effective
## [param settings] and the room's hit-stop multiplier.
## [param system_motion] stands in for the system preference in tests.
static func access(settings: Dictionary, stop_mult: float, system_motion: int = -2) -> Dictionary:
	return {
		"reduce_motion": AccessibilityApplier.motion_reduced(settings, system_motion),
		"reduce_flashing": AccessibilityApplier.reduce_flashing(settings),
		"stop_mult": clampf(stop_mult, 0.0, 1.0),
	}


## The last kill of a room: a short freeze, slow motion and a small push
## towards the kill. [param cfg] is balance.rooms.moments; [param boss]
## picks the longer, stronger "boss_kill" block. The end beat hands over to
## the "Room cleared" banner and the door chime.
static func last_kill(cfg: Dictionary, boss: bool, a11y: Dictionary) -> MomentPlan:
	var key: String = "boss_kill" if boss else "last_kill"
	var c: Dictionary = _block(cfg, key)
	var p := MomentPlan.new()
	p.id = StringName(key)
	p.cue = CUE_LAST_KILL
	var calm: bool = bool(a11y.get("reduce_motion", false))
	var stop: float = float(a11y.get("stop_mult", 1.0))
	var freeze: float = float(c.get("reduced_freeze_s" if calm else "freeze_s", 0.0)) * stop
	var slow: float = 0.0 if calm else float(c.get("slow_s", 0.0))
	var tl := MomentTimeline.new(freeze + slow)
	tl.add_time(freeze, 0.0).add_time(slow, float(c.get("slow_scale", 1.0)))
	tl.add_beat(0.0, BEAT_START).add_beat(tl.length_s, BEAT_END)
	p.timeline = tl
	p._push(c, calm)
	p._values["shake_px"] = float(c.get("shake_px", 0.0))
	p._values["shake_s"] = float(c.get("shake_s", 0.0))
	return p


## Player death: freeze on the killing blow, slow motion, the world drains
## towards the candle palette while the camera closes on the hero, the title
## card fades up, and the end beat routes to the results. Confirm skips to
## the end once [code]skip_after_s[/code] has passed.
static func death(cfg: Dictionary, a11y: Dictionary) -> MomentPlan:
	var c: Dictionary = _block(cfg, "death")
	var p := MomentPlan.new()
	p.id = &"death"
	p.cue = CUE_DEATH
	var calm: bool = bool(a11y.get("reduce_motion", false))
	var freeze: float = float(c.get("freeze_s", 0.0)) * float(a11y.get("stop_mult", 1.0))
	var slow: float = 0.0 if calm else float(c.get("slow_s", 0.0))
	var tl := MomentTimeline.new(maxf(float(c.get("length_s", 0.0)), freeze + slow))
	tl.add_time(freeze, 0.0).add_time(slow, float(c.get("slow_scale", 1.0)))
	tl.skip_after_s = float(c.get("skip_after_s", 0.0))
	tl.add_beat(0.0, BEAT_START).add_beat(float(c.get("card_at_s", 0.0)), BEAT_CARD).add_beat(tl.length_s, BEAT_END)
	p.timeline = tl
	p._push(c, calm)
	for k: String in ["drain_at_s", "drain_s", "drain_amount", "drain_dim", "card_at_s", "card_fade_s", "aim_up_px"]:
		p._values[k] = float(c.get(k, 0.0))
	p._values["title"] = str(c.get("title", ""))
	return p


## Level-up: a brief freeze and a ring bursting from the hero. The LEVEL UP
## pop-up follows the freeze.
static func level_up(cfg: Dictionary, a11y: Dictionary) -> MomentPlan:
	var c: Dictionary = _block(cfg, "level_up")
	var p := MomentPlan.new()
	p.id = &"level_up"
	p.cue = CUE_LEVEL_UP
	var freeze: float = float(c.get("freeze_s", 0.0)) * float(a11y.get("stop_mult", 1.0))
	var ring: float = float(c.get("ring_s", 0.0))
	var tl := MomentTimeline.new(maxf(freeze, ring))
	tl.add_time(freeze, 0.0)
	tl.add_beat(0.0, BEAT_START).add_beat(tl.length_s, BEAT_END)
	p.timeline = tl
	for k: String in ["ring_s", "ring_radius_px", "ring_width_px", "spokes", "aim_up_px"]:
		p._values[k] = float(c.get(k, 0.0))
	p._values["ring_alpha"] = float(c.get("reduced_alpha", 1.0)) if bool(a11y.get("reduce_flashing", false)) else 1.0
	p._values["freeze_s"] = freeze
	return p


## Boss entrance: letterbox bars slide in and the camera pushes to the boss
## (start), the name card slams in with a shake and the cue (card), the bars
## slide away and the camera eases back (bars_out), control returns (end).
## Confirm skips to the bars_out beat.
static func boss_entrance(cfg: Dictionary, a11y: Dictionary) -> MomentPlan:
	var c: Dictionary = _block(cfg, "boss_entrance")
	var p := MomentPlan.new()
	p.id = &"boss_entrance"
	var calm: bool = bool(a11y.get("reduce_motion", false))
	var slide: float = 0.0 if calm else float(c.get("bar_slide_s", 0.0))
	var bars_out: float = float(c.get("bars_out_at_s", 0.0))
	var tl := MomentTimeline.new(maxf(float(c.get("length_s", 0.0)), bars_out + slide))
	tl.skip_after_s = float(c.get("skip_after_s", 0.0))
	tl.skip_to_s = bars_out
	tl.add_beat(0.0, BEAT_START).add_beat(float(c.get("card_at_s", 0.0)), BEAT_CARD)
	tl.add_beat(bars_out, BEAT_BARS_OUT).add_beat(tl.length_s, BEAT_END)
	p.timeline = tl
	p._push(c, calm)
	p._values["bar_px"] = float(c.get("bar_px", 0.0))
	# How far to one side of the boss the camera aims, so the boss stands off
	# centre and the name card has the other side (none under Reduce motion,
	# where the camera does not move).
	p._values["aim_side_px"] = float(c.get("aim_side_px", 0.0))
	p._values["bar_slide_s"] = slide
	p._values["bars_out_at_s"] = bars_out
	p._values["card_at_s"] = float(c.get("card_at_s", 0.0))
	p._values["card_fade_s"] = float(c.get("card_fade_s", 0.0))
	p._values["card_out_s"] = float(c.get("card_out_s", 0.0))
	p._values["slam_s"] = float(c.get("slam_s", 0.0))
	# Under Reduce motion the card fades in at its resting size.
	p._values["slam_scale"] = 1.0 if calm else float(c.get("slam_scale", 1.0))
	p._values["shake_px"] = float(c.get("shake_px", 0.0))
	p._values["shake_s"] = float(c.get("shake_s", 0.0))
	# The splash card (MomentSplash) slides in so it lands on the card beat,
	# the figure a moment behind it. Under Reduce motion nothing slides: the
	# card fades in place with the name.
	var sp: Dictionary = MomentSplash.block(cfg)
	var splash_slide: float = 0.0 if calm else float(sp.get("slide_s", 0.0))
	p._values["splash_slide_s"] = splash_slide
	p._values["splash_at_s"] = maxf(float(c.get("card_at_s", 0.0)) - splash_slide, 0.0)
	p._values["splash_lag_s"] = 0.0 if calm else float(sp.get("figure_lag_s", 0.0))
	p._values["splash_reach"] = float(sp.get("figure_reach", 1.0))
	return p


## 0 to 1: how far the letterbox bars are in (boss entrance).
func bars_weight() -> float:
	var slide: float = f("bar_slide_s")
	var k_in: float = CameraPush.ease_out(timeline.progress(0.0, slide))
	var k_out: float = CameraPush.ease_in_out(timeline.progress(f("bars_out_at_s"), slide)) if timeline.elapsed() >= f("bars_out_at_s") else 0.0
	return k_in * (1.0 - k_out)


## 0 to 1: the name card's opacity (boss entrance) or the title card's
## (death). The boss card leaves with the bars.
func card_alpha() -> float:
	var a: float = timeline.progress(f("card_at_s"), f("card_fade_s"))
	if id == &"boss_entrance" and timeline.elapsed() >= f("bars_out_at_s"):
		a *= 1.0 - timeline.progress(f("bars_out_at_s"), f("card_out_s"))
	return a


## 0 to 1: the splash card's opacity (boss entrance). With motion it is
## whole from the moment it starts to slide in; under Reduce motion it fades
## in with the name. It leaves with the bars like the name does.
func splash_alpha() -> float:
	if f("splash_slide_s") <= 0.0:
		return card_alpha()
	if timeline.elapsed() < f("splash_at_s"):
		return 0.0
	if timeline.elapsed() >= f("bars_out_at_s"):
		return 1.0 - timeline.progress(f("bars_out_at_s"), f("card_out_s"))
	return 1.0


## 0 to 1: how far the splash card has slid in (1 at rest; always 1 under
## Reduce motion). [param lag_s] delays it (the figure layer passes the
## plan's splash_lag_s). It does not slide back out: the card fades where it
## stands, with the name on it.
func splash_slide(lag_s: float = 0.0) -> float:
	var slide: float = f("splash_slide_s")
	if slide <= 0.0:
		return 1.0
	return CameraPush.ease_out(timeline.progress(f("splash_at_s") + lag_s, slide))


## The name card's scale: from slam_scale down to 1 over slam_s.
func card_scale() -> float:
	return lerpf(f("slam_scale", 1.0), 1.0, CameraPush.ease_out(timeline.progress(f("card_at_s"), f("slam_s"))))


## 0 to drain_amount: how far the world has drained towards the candle
## palette (death).
func drain() -> float:
	return CameraPush.ease_in_out(timeline.progress(f("drain_at_s"), f("drain_s"))) * f("drain_amount")


## 0 to 1: how far the level-up ring has spread.
func ring_progress() -> float:
	return timeline.progress(0.0, f("ring_s"))


## The input actions that skip a skippable moment (balance.rooms.moments.skip_actions).
static func skip_actions(cfg: Dictionary) -> Array[StringName]:
	var out: Array[StringName] = []
	var raw: Variant = cfg.get("skip_actions", [])
	if raw is Array:
		for a: Variant in raw:
			out.append(StringName(str(a)))
	return out


static func _block(cfg: Dictionary, key: String) -> Dictionary:
	var v: Variant = cfg.get(key, {})
	return v if v is Dictionary else {}


func _push(c: Dictionary, calm: bool) -> void:
	var zoom: float = 1.0 if calm else float(c.get("zoom", 1.0))
	pushes = not calm and (zoom > 1.0 or float(c.get("focus_weight", 0.0)) > 0.0)
	_values["zoom"] = zoom
	_values["push_in_s"] = float(c.get("push_in_s", 0.0))
	_values["push_out_s"] = float(c.get("push_out_s", 0.0))
	_values["focus_weight"] = 0.0 if calm else float(c.get("focus_weight", 0.0))
	_values["aim_up_px"] = float(c.get("aim_up_px", 0.0))
