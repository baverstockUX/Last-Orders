class_name CardReveal
extends RefCounted
## The reveal of a row of choice cards (art bible 7 UI motion: cards drop in
## like hanging signs, 120 to 160 ms, with a 1 px overshoot; whole pixels
## only, no scaling). Card [i] starts [member stagger_s] after card [i-1],
## falls from [member drop_px] above its slot, passes it by
## [member overshoot_px] and settles. With Reduce motion the cards do not
## move: they fade in together. Pure timing maths, so it is unit tested;
## [LevelUpPanel] samples it every frame of the reveal.
## [codeblock]
## var r := CardReveal.from_config(db.balance_value("ui", "screens.card_reveal", {}), reduced)
## card.position.y = slot_y + r.offset_at(i, t)
## card.modulate.a = r.alpha_at(i, t)
## [/codeblock]

## Time for one card to land, seconds.
var duration_s: float = 0.14
## Delay between neighbouring cards, seconds.
var stagger_s: float = 0.04
## How far above its slot a card starts, game px.
var drop_px: int = 8
## How far below its slot a card swings before it settles, game px.
var overshoot_px: int = 1
## Share of [member duration_s] spent falling (the rest settles back).
var fall_share: float = 0.7
## Reduce motion: no movement and no stagger, a plain fade.
var reduced: bool = false


## A reveal tuned by [param cfg] (data/balance/ui.json ui.screens.card_reveal:
## duration_s, stagger_s, drop_px, overshoot_px), with [param reduced_motion].
## Missing or out-of-range keys keep the defaults.
static func from_config(cfg: Dictionary, reduced_motion: bool) -> CardReveal:
	var r := CardReveal.new()
	r.duration_s = clampf(float(cfg.get("duration_s", r.duration_s)), 0.01, 1.0)
	r.stagger_s = clampf(float(cfg.get("stagger_s", r.stagger_s)), 0.0, 0.5)
	r.drop_px = clampi(int(cfg.get("drop_px", r.drop_px)), 0, 64)
	r.overshoot_px = clampi(int(cfg.get("overshoot_px", r.overshoot_px)), 0, 4)
	r.reduced = reduced_motion
	return r


## Seconds until the last of [param count] cards has settled.
func total_s(count: int) -> float:
	if reduced:
		return duration_s
	return duration_s + stagger_s * maxi(count - 1, 0)


## Progress 0..1 of card [param index] at [param t] seconds into the reveal.
func progress(index: int, t: float) -> float:
	var start: float = 0.0 if reduced else stagger_s * index
	return clampf((t - start) / duration_s, 0.0, 1.0)


## Vertical offset (whole game px, negative is above the slot) of card
## [param index] at [param t] seconds. Always 0 under Reduce motion.
func offset_at(index: int, t: float) -> int:
	if reduced:
		return 0
	var u: float = progress(index, t)
	if u >= 1.0:
		return 0
	if u < fall_share:
		return roundi(lerpf(-drop_px, overshoot_px, u / fall_share))
	return roundi(lerpf(overshoot_px, 0.0, (u - fall_share) / (1.0 - fall_share)))


## Opacity of card [param index] at [param t] seconds (fades in over the
## first half of its fall, or over the whole duration under Reduce motion).
func alpha_at(index: int, t: float) -> float:
	var u: float = progress(index, t)
	return u if reduced else clampf(u * 2.0, 0.0, 1.0)
