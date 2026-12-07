class_name NaturalMoment
extends RefCounted
## Which presentation a d20 gets when it shows a natural 20 or a natural 1,
## and the curves that presentation follows (presentation hook only: it
## never touches the roll). Pure and static, so it is unit tested; the views
## ([NaturalBurst], [RollPanel], [FortuneDie], [CombatFx]) draw what it says.
##
## A natural 20: the die turns gold and pops, a ring of light opens, gold
## sparks and coins fly, the screen takes a brief warm tint, cue "nat20".
## A natural 1: the die cracks and drops a pixel or two, the screen loses
## its colour for a moment, a dust puff, cue "nat1".
##
## Every number comes from [code]balance.d20.moments[/code]. The settings
## gate it: Reduce motion drops everything that moves (pop, ring, sparks,
## drop, dust, shake) and keeps the colour changes; Reduce flashing swaps
## the tint for a softer one that eases in and drops the flash frame;
## Screen shake scales the shake.
## [codeblock]
## var kind: StringName = NaturalMoment.for_roll(result, db.balance("d20"))
## var plan: Dictionary = NaturalMoment.plan(kind, NaturalMoment.PANEL, db.balance("d20"), settings)
## if not plan.is_empty():
##     AudioDirector.play_sfx(plan["cue"])
## [/codeblock]

## No moment: an ordinary face.
const NONE: StringName = &""
const NAT20: StringName = &"nat20"
const NAT1: StringName = &"nat1"

## Contexts a die is shown in (balance.d20.moments.contexts).
const PANEL: StringName = &"panel"
const FORTUNE: StringName = &"fortune"
const COMBAT: StringName = &"combat"

## Longest a combat moment may run, whatever the data says (it never takes
## input and must stay out of the fight's way).
const COMBAT_CAP_S: float = 0.35
## Longest a panel moment may run, whatever the data says.
const PANEL_CAP_S: float = 0.8
## The golden angle: spreads sparks evenly without a random stream.
const GOLDEN: float = 2.39996323


## The moment for die face [param natural]: [constant NAT20] on
## [param crit_natural], [constant NAT1] on [param fumble_natural], else
## [constant NONE].
static func kind_of(natural: int, crit_natural: int = 20, fumble_natural: int = 1) -> StringName:
	if natural == crit_natural:
		return NAT20
	if natural == fumble_natural:
		return NAT1
	return NONE


## The moment for [param r] (null gives [constant NONE]). [param d20] is
## [code]balance.d20[/code] (its crit_natural and fumble_natural).
static func for_roll(r: RollResult, d20: Dictionary = {}) -> StringName:
	if r == null:
		return NONE
	return kind_of(r.natural, int(_num(d20, "crit_natural", 20.0)), int(_num(d20, "fumble_natural", 1.0)))


## The die look at rest for [param kind]: gold, cracked, or [param plain].
static func look(kind: StringName, plain: StringName = &"bone") -> StringName:
	match kind:
		NAT20:
			return &"crit"
		NAT1:
			return &"fumble"
	return plain


## The words on the verdict plaque for [param kind] ("" for none).
static func plaque_text(kind: StringName) -> String:
	match kind:
		NAT20:
			return "NATURAL 20"
		NAT1:
			return "NATURAL 1"
	return ""


## What the views show for [param kind] in [param context], after the
## [param settings] gates; empty for [constant NONE]. [param d20] is
## [code]balance.d20[/code]. Keys (all present): kind, cue, look,
## duration_s (the whole moment, capped for the context), pop_px, pop_s,
## ring_px, ring_s, sparks, spark_travel_px, spark_s, tint_alpha, tint_in_s,
## tint_s, flash (the die's one-frame flash), drop_px, drop_delay_s,
## desaturate, desaturate_s, dust_px, dust_s, shake_px.
static func plan(kind: StringName, context: StringName, d20: Dictionary, settings: Dictionary = {}) -> Dictionary:
	if kind != NAT20 and kind != NAT1:
		return {}
	var moments: Dictionary = _dict(d20, "moments")
	var ctx: Dictionary = _dict(_dict(moments, "contexts"), String(context))
	var m: Dictionary = _dict(moments, String(kind))
	var cap: float = COMBAT_CAP_S if context == COMBAT else PANEL_CAP_S
	var max_s: float = clampf(_num(ctx, "max_s", cap), 0.05, cap)
	var scale: float = clampf(_num(ctx, "scale", 0.5 if context == COMBAT else 1.0), 0.1, 2.0)
	var still: bool = bool(settings.get("reduce_motion", false))
	var soft: bool = bool(settings.get("reduce_flashing", false))
	var shake_mult: float = clampf(float(settings.get("screen_shake_pct", 100)) / 100.0, 0.0, 1.0)
	var out: Dictionary = {
		"kind": kind,
		"cue": StringName(str(m.get("cue", String(kind))) + str(ctx.get("cue_suffix", ""))),
		"look": look(kind),
		"pop_px": 0, "pop_s": 0.0, "ring_px": 0.0, "ring_s": 0.0,
		"sparks": 0, "spark_travel_px": 0.0, "spark_s": 0.0,
		"tint_alpha": 0.0, "tint_in_s": 0.0, "tint_s": 0.0, "flash": false,
		"drop_px": 0, "drop_delay_s": 0.0, "desaturate": 0.0, "desaturate_s": 0.0,
		"dust_px": 0.0, "dust_s": 0.0, "shake_px": 0.0,
	}
	if kind == NAT20:
		out["tint_alpha"] = clampf(_num(m, "tint_soft_alpha", 0.09) if soft else _num(m, "tint_alpha", 0.2), 0.0, 0.5)
		out["tint_in_s"] = minf(_num(m, "tint_soft_in_s", 0.2), max_s * 0.5) if soft else 0.0
		out["tint_s"] = minf(_num(m, "tint_s", 0.6), max_s)
		out["flash"] = not soft
		if not still:
			out["pop_px"] = maxi(0, roundi(_num(m, "pop_px", 4.0) * scale))
			out["pop_s"] = minf(_num(m, "pop_s", 0.14), max_s)
			out["ring_px"] = maxf(0.0, _num(m, "ring_px", 72.0) * scale)
			out["ring_s"] = minf(_num(m, "ring_s", 0.45), max_s)
			out["sparks"] = maxi(0, roundi(_num(m, "sparks", 14.0) * scale))
			out["spark_travel_px"] = maxf(0.0, _num(m, "spark_travel_px", 58.0) * scale)
			out["spark_s"] = minf(_num(m, "spark_s", 0.75), max_s)
	else:
		out["desaturate"] = clampf(_num(m, "desaturate", 0.85), 0.0, 1.0)
		out["desaturate_s"] = minf(_num(m, "desaturate_s", 0.7), max_s)
		if not still:
			out["drop_px"] = clampi(roundi(_num(m, "drop_px", 2.0)), 0, 3)
			out["drop_delay_s"] = minf(_num(m, "drop_delay_s", 0.06), max_s * 0.5)
			out["dust_px"] = maxf(0.0, _num(m, "dust_px", 20.0) * scale)
			out["dust_s"] = minf(_num(m, "dust_s", 0.5), max_s)
	if not still:
		out["shake_px"] = maxf(0.0, _num(m, "shake_px", 0.0)) * shake_mult
	var longest: float = 0.0
	for key: String in ["pop_s", "ring_s", "spark_s", "tint_s", "desaturate_s", "dust_s"]:
		longest = maxf(longest, float(out[key]))
	out["duration_s"] = minf(longest, max_s)
	return out


## Whole pixels the die has grown [param t] seconds into [param p]: the
## full pop at once, stepping back to none by pop_s (it never scales by a
## fraction; see [member D20Glyph.pop_px]).
static func pop_px_at(t: float, p: Dictionary) -> int:
	var s: float = float(p.get("pop_s", 0.0))
	var px: int = int(p.get("pop_px", 0))
	if px <= 0 or s <= 0.0 or t < 0.0 or t >= s:
		return 0
	return maxi(0, ceili(float(px) * (1.0 - t / s)))


## Whole pixels the cracked die has dropped [param t] seconds in: none
## until drop_delay_s, then drop_px for good.
static func drop_px_at(t: float, p: Dictionary) -> int:
	return int(p.get("drop_px", 0)) if t >= float(p.get("drop_delay_s", 0.0)) else 0


## Radius of the ring of light [param t] seconds in, from [param start_px]
## (the die's edge) out to ring_px on an ease-out; 0 when there is no ring
## or it has gone.
static func ring_radius_at(t: float, p: Dictionary, start_px: float = 0.0) -> float:
	var s: float = float(p.get("ring_s", 0.0))
	var r: float = float(p.get("ring_px", 0.0))
	if r <= 0.0 or s <= 0.0 or t < 0.0 or t >= s:
		return 0.0
	var k: float = t / s
	return lerpf(start_px, maxf(r, start_px), 1.0 - pow(1.0 - k, 2.0))


## Opacity of the ring (and of the dust puff, with [param key] "dust_s")
## [param t] seconds in: whole at the start, gone at the end.
static func fade_at(t: float, p: Dictionary, key: String = "ring_s") -> float:
	var s: float = float(p.get(key, 0.0))
	if s <= 0.0 or t < 0.0 or t >= s:
		return 0.0
	return 1.0 - t / s


## Opacity of the warm tint [param t] seconds in: straight to tint_alpha
## (or eased up over tint_in_s with Reduce flashing), then a fade to none
## by tint_s. Never above tint_alpha.
static func tint_at(t: float, p: Dictionary) -> float:
	var s: float = float(p.get("tint_s", 0.0))
	var a: float = float(p.get("tint_alpha", 0.0))
	if a <= 0.0 or s <= 0.0 or t < 0.0 or t >= s:
		return 0.0
	var rise: float = float(p.get("tint_in_s", 0.0))
	if rise > 0.0 and t < rise:
		return a * (t / rise)
	return a * (1.0 - (t - rise) / maxf(s - rise, 0.01))


## How much colour the screen has lost [param t] seconds in (0 none, 1
## grey): the full amount at once, easing back by desaturate_s.
static func desaturate_at(t: float, p: Dictionary) -> float:
	var s: float = float(p.get("desaturate_s", 0.0))
	var a: float = float(p.get("desaturate", 0.0))
	if a <= 0.0 or s <= 0.0 or t < 0.0 or t >= s:
		return 0.0
	var k: float = t / s
	return a * (1.0 - k * k)


## Where spark [param i] of the shower is [param t] seconds in, as a whole
## pixel offset from the die's centre: thrown out on the golden angle (so
## no random stream is needed), fast then slowing, falling as it goes.
## [param start_px] is how far out they start (the die's edge, so they are
## not hidden behind it). [constant Vector2.INF] once the spark has gone.
static func spark_offset(i: int, t: float, p: Dictionary, start_px: float = 0.0) -> Vector2:
	var s: float = float(p.get("spark_s", 0.0))
	if s <= 0.0 or t < 0.0:
		return Vector2.INF
	# Each spark lives a slightly different time, so the shower thins out.
	var life: float = s * (0.6 + 0.4 * float((i * 7) % 5) / 4.0)
	if t >= life:
		return Vector2.INF
	var k: float = t / life
	var reach: float = float(p.get("spark_travel_px", 0.0)) * (0.55 + 0.45 * float((i * 3) % 4) / 3.0)
	# Thrown upwards and outwards: angles spread over the upper half first.
	var a: float = -PI * 0.5 + (fposmod(float(i) * GOLDEN, TAU) - PI) * 0.62
	var out: float = 1.0 - pow(1.0 - k, 2.0)
	var fall: float = reach * 0.9 * k * k
	var far: float = start_px + reach * out
	return Vector2(roundf(cos(a) * far), roundf(sin(a) * far + fall))


## True when spark [param i] is drawn as a coin (a 3 px disc) rather than a
## spark pixel: every third one.
static func is_coin(i: int) -> bool:
	return i % 3 == 0


static func _dict(d: Dictionary, key: String) -> Dictionary:
	var v: Variant = d.get(key, {})
	return v if v is Dictionary else {}


static func _num(d: Dictionary, key: String, fallback: float) -> float:
	var v: Variant = d.get(key, fallback)
	return float(v) if (v is float or v is int) else fallback
