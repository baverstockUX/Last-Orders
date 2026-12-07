class_name CardMotion
extends RefCounted
## Timings and whole-pixel maths shared by every card in the game (level-up,
## Training and Spoils cards today; merchant stock and event rewards may
## adopt it): the focus lift, the pointer tilt, the pick sequence's phase
## lengths, and the arc a picked card flies along to where it lives in the
## HUD. Pure maths, unit tested; the nodes ([CardLift], [CardFx],
## [CardPicker]) sample it. Art bible 7 UI motion: whole pixels, stepped,
## a 1 px overshoot like the deal-in ([CardReveal]). With Reduce motion
## nothing lifts, tilts, burns or flies: [member reduced_fade_s] of plain
## fade replaces the sequence.
## [codeblock]
## var m := CardMotion.from_config(db.balance_value("ui", "cards", {}), reduced)
## card.position.y = slot.y - m.lift_at(seconds_since_focus)
## token.position = m.arc_point(from, to, u)   # u = 1 is exactly [code]to[/code]
## [/codeblock]

## How far a focused or hovered card rises, game px.
var lift_px: int = 3
## Seconds the rise takes (it passes the top by [member overshoot_px] first).
var lift_s: float = 0.09
## The rise passes its rest height by this many px, then settles.
var overshoot_px: int = 1
## Drop shadow offset of a card at rest, game px.
var shadow_px: int = 2
## A card nudges this many px towards the pointer's side of it (the "tilt":
## an offset of the frame, never a rotation).
var tilt_px: int = 1
## Seconds the picked card pulses before the others burn.
var pulse_s: float = 0.12
## Seconds the cards that were not picked take to burn away.
var burn_s: float = 0.3
## Seconds the picked card flies to its home.
var fly_s: float = 0.3
## Seconds of the landing pulse at the home.
var land_s: float = 0.14
## Reduce motion: the whole pick is one fade of this length.
var reduced_fade_s: float = 0.15
## How far above the straight line the flight's arc bows, game px.
var arc_px: int = 36
## Edge of the square cells a burning card chars and crumbles in, game px.
var burn_cell_px: int = 6
## Edge of the token a flying card shrinks to, game px.
var token_px: int = 28
## Share of the flight spent shrinking from card to token.
var shrink_share: float = 0.45
## Sizes the shrink steps through (whole steps, so nothing is blurred).
var shrink_steps: int = 4
## Reduce motion: no lift, tilt, burn or flight.
var reduced: bool = false


## A motion tuned by [param cfg] (data/balance/ui.json ui.cards), with
## [param reduced_motion]. Missing or out-of-range keys keep the defaults.
static func from_config(cfg: Dictionary, reduced_motion: bool) -> CardMotion:
	var m := CardMotion.new()
	m.lift_px = clampi(int(cfg.get("lift_px", m.lift_px)), 0, 8)
	m.lift_s = clampf(float(cfg.get("lift_s", m.lift_s)), 0.01, 0.5)
	m.overshoot_px = clampi(int(cfg.get("overshoot_px", m.overshoot_px)), 0, 4)
	m.shadow_px = clampi(int(cfg.get("shadow_px", m.shadow_px)), 0, 8)
	m.tilt_px = clampi(int(cfg.get("tilt_px", m.tilt_px)), 0, 2)
	m.pulse_s = clampf(float(cfg.get("pulse_s", m.pulse_s)), 0.0, 1.0)
	m.burn_s = clampf(float(cfg.get("burn_s", m.burn_s)), 0.01, 2.0)
	m.fly_s = clampf(float(cfg.get("fly_s", m.fly_s)), 0.01, 2.0)
	m.land_s = clampf(float(cfg.get("land_s", m.land_s)), 0.0, 1.0)
	m.reduced_fade_s = clampf(float(cfg.get("reduced_fade_s", m.reduced_fade_s)), 0.01, 1.0)
	m.arc_px = clampi(int(cfg.get("arc_px", m.arc_px)), 0, 200)
	m.burn_cell_px = clampi(int(cfg.get("burn_cell_px", m.burn_cell_px)), 2, 32)
	m.token_px = clampi(int(cfg.get("token_px", m.token_px)), 8, 64)
	m.shrink_share = clampf(float(cfg.get("shrink_share", m.shrink_share)), 0.05, 1.0)
	m.shrink_steps = clampi(int(cfg.get("shrink_steps", m.shrink_steps)), 1, 12)
	m.reduced = reduced_motion
	return m


## The live motion: balance.ui.cards and the player's Reduce motion setting.
static func live() -> CardMotion:
	var cfg: Variant = GameData.db.balance_value("ui", "cards", {}) if GameData.db != null else {}
	return from_config(cfg if cfg is Dictionary else {}, AccessibilityApplier.motion_reduced(UiThemeBuilder.live_settings()))


## How many px (whole, upwards) a card has risen [param t] seconds after it
## took focus: up past [member lift_px] by the overshoot, then settled.
## Always 0 under Reduce motion.
func lift_at(t: float) -> int:
	if reduced or lift_px <= 0:
		return 0
	var u: float = clampf(t / lift_s, 0.0, 1.0)
	if u >= 1.0:
		return lift_px
	if u < 0.7:
		return roundi(lerpf(0.0, float(lift_px + overshoot_px), u / 0.7))
	return roundi(lerpf(float(lift_px + overshoot_px), float(lift_px), (u - 0.7) / 0.3))


## Drop shadow offset (game px, down and right) of a card lifted [param lift] px.
func shadow_at(lift: int) -> int:
	return shadow_px + maxi(lift, 0)


## Sideways nudge (whole px) of a card whose pointer sits at [param pointer_u]
## across it (-1 left edge, 0 centre, 1 right edge): towards the pointer in
## the outer thirds, none in the middle or under Reduce motion.
func tilt_at(pointer_u: float) -> int:
	if reduced or tilt_px <= 0:
		return 0
	if pointer_u < -0.34:
		return -tilt_px
	if pointer_u > 0.34:
		return tilt_px
	return 0


## Seconds a pick takes from the press to [signal CardPicker.finished];
## [param flies] is false when the card has no home to fly to.
func pick_total_s(flies: bool = true) -> float:
	if reduced:
		return reduced_fade_s
	return pulse_s + burn_s + ((fly_s + land_s) if flies else 0.0)


## Where a card flying from [param from] to [param to] is at progress
## [param u] (0..1): whole game px along an arc that bows [member arc_px]
## above the straight line. At 1 (and beyond) it is exactly [param to].
func arc_point(from: Vector2, to: Vector2, u: float) -> Vector2:
	if u >= 1.0:
		return to
	if u <= 0.0:
		return from.round()
	# Ease in: the card leaves slowly and arrives fast.
	var e: float = u * u
	var ctrl := Vector2((from.x + to.x) * 0.5, minf(from.y, to.y) - float(arc_px))
	var p: Vector2 = from.lerp(ctrl, e).lerp(ctrl.lerp(to, e), e)
	return p.round()


## Size of the flying card at flight progress [param u]: from
## [param card_size] down to the square token in [member shrink_steps] whole
## steps over the first [member shrink_share] of the flight.
func shrink_size(card_size: Vector2, u: float) -> Vector2:
	var token := Vector2(token_px, token_px)
	var s: float = clampf(u / shrink_share, 0.0, 1.0)
	var step: float = floorf(s * float(shrink_steps)) / float(shrink_steps)
	return card_size.lerp(token, step).round()
