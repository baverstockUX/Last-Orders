class_name NameTagLayout
extends RefCounted
## Where a tavern regular's name tag sits and how strongly it shows (owner
## playtest 2026-12-06: "Put names above the NPCs"). Pure functions over
## rectangles and distances, so [NameTags] stays a thin view. Every number
## comes from [code]balance.ui.tavern.names[/code] through [method config].
##
## The stack over a patron, bottom up: the figure's real top
## ([method PatronView.body_rect]); a clearance of [code]gap_px[/code] plus
## the idle bob's reach, so the tag never has to move with the bob; the
## name's line box, centred on the figure on whole pixels; the fresh-line
## candle, [code]candle_gap_px[/code] clear of the name's capitals; and the
## interaction prompt, lifted only when the stack would reach it.
## [codeblock]
## var cfg: Dictionary = NameTagLayout.config(db.balance("ui").get("tavern", {}).get("names", {}))
## var clear: float = NameTagLayout.clearance(cfg, patron.bob_reach())
## var at: Vector2 = NameTagLayout.label_position(patron.body_rect(), label_size, clear)
## var a: float = NameTagLayout.distance_alpha(absf(hero_x - patron.position.x), cfg)
## [/codeblock]

## The knobs and their defaults, used for any key the data leaves out.
const DEFAULTS: Dictionary = {
	"gap_px": 1.0,
	"near_px": 72.0,
	"far_px": 224.0,
	"far_alpha": 0.55,
	"fade_per_s": 8.0,
	"candle_gap_px": 2.0,
	"prompt_gap_px": 2.0,
	"separate_px": 4.0,
	"light_clear_px": 6.0,  # [lane:screens] a plate keeps this far from a flame
	"light_shift_max_px": 56.0,  # [lane:screens] the most it slides when nothing gentler works
	"light_lift_max_px": 8.0,  # [lane:screens] screens round 6: rise this far first
	"light_near_shift_px": 12.0,  # [lane:screens] then slide at most this far
	"light_min_px": 2.0,  # [lane:screens] a flame this far above or below may stay
	"light_lift_far_px": 40.0,  # [lane:screens] last resort: rise over a flame level with it
}


## [constant DEFAULTS] overlaid with the numeric entries of [param raw]
## (balance.ui.tavern.names); anything that is not a number is ignored.
static func config(raw: Variant) -> Dictionary:
	var out: Dictionary = DEFAULTS.duplicate()
	if raw is Dictionary:
		for key: String in DEFAULTS:
			var v: Variant = (raw as Dictionary).get(key)
			if v is float or v is int:
				out[key] = float(v)
	return out


## Rows kept clear between the figure's resting top and the bottom of the
## name's line box: [code]gap_px[/code] plus [param bob_reach], the most the
## idle bob lifts the figure (whole pixels, rounded up).
static func clearance(cfg: Dictionary, bob_reach: float) -> float:
	return maxf(0.0, _num(cfg, "gap_px")) + ceilf(maxf(0.0, bob_reach))


## The top-left corner of a name's line box of [param size] over a figure
## whose box is [param body] (both in the patrons' parent coordinates):
## centred on the box, its bottom [param clear] rows above the box's top,
## on whole pixels.
static func label_position(body: Rect2, size: Vector2, clear: float) -> Vector2:
	return Vector2(roundf(body.get_center().x - size.x * 0.5), roundf(body.position.y - clear - size.y))


## Horizontal nudges, in whole pixels, that keep the name boxes
## [param rects] at least [param gap] px apart wherever two share rows (Hal
## beside Brenna at a large Text size): each overlapping pair of neighbours
## splits the overlap between them. One x offset per rect, in order; zero
## for every tag that already fits.
static func separate(rects: Array[Rect2], gap: float) -> Array[float]:
	var offs: Array[float] = []
	offs.resize(rects.size())
	offs.fill(0.0)
	var order: Array[int] = []
	for i: int in rects.size():
		order.append(i)
	order.sort_custom(func(a: int, b: int) -> bool: return rects[a].get_center().x < rects[b].get_center().x)
	for sweep: int in rects.size():
		var moved: bool = false
		for k: int in range(order.size() - 1):
			var a: int = order[k]
			var b: int = order[k + 1]
			var ra: Rect2 = rects[a]
			var rb: Rect2 = rects[b]
			if ra.end.y <= rb.position.y or rb.end.y <= ra.position.y:
				continue
			var overlap: float = (ra.end.x + offs[a]) + maxf(0.0, gap) - (rb.position.x + offs[b])
			if overlap <= 0.0:
				continue
			var left: float = floorf(overlap * 0.5)
			offs[a] -= left
			offs[b] += ceilf(overlap) - left
			moved = true
		if not moved:
			break
	return offs


## How far (x px, signed) the plate [param plate] slides so no flame box in
## [param lights] comes within [param clear] px of it: the smaller of the
## two ways out, 0 when none is near or when the way out is longer than
## [param max_shift] (the name would leave its patron). Screens round 5:
## Brenna's plate sat 4 px under the forge fire.  # [lane:screens]
static func light_shift(plate: Rect2, lights: Array[Rect2], clear: float, max_shift: float) -> float:
	var shift: float = 0.0
	for _pass: int in 2:
		var moved: bool = false
		for l: Rect2 in lights:
			var r := Rect2(plate.position + Vector2(shift, 0.0), plate.size)
			if not r.grow(clear).intersects(l):
				continue
			var right: float = l.end.x + clear - r.position.x
			var left: float = l.position.x - clear - r.end.x
			var step: float = right if absf(right) <= absf(left) else left
			if absf(shift + step) > max_shift:
				return 0.0
			shift += ceilf(step) if step > 0.0 else floorf(step)
			moved = true
		if not moved:
			break
	return shift


## Where the plate [param plate] goes (an offset, whole px) to keep clear of
## the flame boxes [param lights] (screens round 6, critic round 5: a plate
## that slid 50 px off its patron floated over empty wall). In order: where
## it stands, when every flame is [code]light_clear_px[/code] clear; else
## lifted by the least whole rows up to [code]light_lift_max_px[/code];
## else slid by the least needed up to [code]light_near_shift_px[/code], so
## it stays centred on its patron; else where it stands when the only
## flame near it is above or below it, [code]light_min_px[/code] clear and
## not overlapping (Brenna under the forge, Tobin under the hearth: a fire
## over a name, not behind it); else the round 5 slide of at most
## [code]light_shift_max_px[/code] (a flame beside the plate's rows, as
## the hearth beside Ysolde); else lifted over the flame by at most
## [code]light_lift_far_px[/code]; else where it stands.  # [lane:screens]
static func light_offset(plate: Rect2, lights: Array[Rect2], cfg: Dictionary) -> Vector2:
	var clear: float = _num(cfg, "light_clear_px")
	if _clear_of(plate, lights, clear):
		return Vector2.ZERO
	for lift: int in range(1, int(_num(cfg, "light_lift_max_px")) + 1):
		if _clear_of(Rect2(plate.position - Vector2(0.0, lift), plate.size), lights, clear):
			return Vector2(0.0, -lift)
	var near: float = light_shift(plate, lights, clear, _num(cfg, "light_near_shift_px"))
	if near != 0.0:
		return Vector2(near, 0.0)
	if _clear_of(plate, lights, _num(cfg, "light_min_px")):
		return Vector2.ZERO
	var far: float = light_shift(plate, lights, clear, _num(cfg, "light_shift_max_px"))
	if far != 0.0:
		return Vector2(far, 0.0)
	# A plate too wide to slide off a flame level with it (Ysolde's with all
	# her tankards, in front of the hearth) rises over the flame instead.
	for lift: int in range(int(_num(cfg, "light_lift_max_px")) + 1, int(_num(cfg, "light_lift_far_px")) + 1):
		if _clear_of(Rect2(plate.position - Vector2(0.0, lift), plate.size), lights, clear):
			return Vector2(0.0, -lift)
	return Vector2.ZERO


## True when no box in [param lights] comes within [param clear] px of
## [param plate].  # [lane:screens]
static func _clear_of(plate: Rect2, lights: Array[Rect2], clear: float) -> bool:
	for l: Rect2 in lights:
		if plate.grow(clear).intersects(l):
			return false
	return true


## Where the fresh-line candle stands beside the plate [param plate]: left
## of it, its glow ([param glow_r] px round the flame) [param gap] px clear
## of the plate's edge, its flame and wax centred on the plate's rows, so
## no flame ever sits over a plate (screens round 5, asked in rounds 3 and
## 4).  # [lane:screens]
static func candle_beside(plate: Rect2, gap: float, glow_r: float) -> Vector2:
	return Vector2(floorf(plate.position.x - maxf(0.0, gap) - glow_r), roundf(plate.get_center().y))


## The columns a plate keeps free on its left for the candle beside it
## ([method candle_beside]): its glow's width plus [param gap].  # [lane:screens]
static func candle_slot(gap: float, glow_r: float) -> float:
	return maxf(0.0, gap) + 2.0 * glow_r


## Where the fresh-line candle stood over the name in [param label] (its
## line box): centred on it, its lowest row (the candle reaches
## [param candle_down] rows below this point, bob included)
## [param gap] rows clear of the capitals, which start [param cap_offset]
## rows below the line box's top.
static func candle_position(label: Rect2, cap_offset: float, gap: float, candle_down: float) -> Vector2:
	return Vector2(floorf(label.get_center().x), label.position.y + cap_offset - maxf(0.0, gap) - candle_down)


## The top of the whole stack over a patron: the candle's flame, which
## reaches [param candle_up] rows above [param candle] (bob included).
## The candle's slot is kept whether it is lit or not, so the prompt above
## does not jump when a patron runs out of news.
static func stack_top(candle: Vector2, candle_up: float) -> float:
	return candle.y - candle_up


## The prompt's anchor (the bottom of its tag): the station's own height
## [param station_y], or higher when the stack topping at [param top] would
## reach it, keeping [param gap] rows clear.
static func prompt_y(station_y: float, top: float, gap: float) -> float:
	return minf(station_y, top - maxf(0.0, gap))


## A tag's opacity [param distance] px from the Newcomer: full within
## [code]near_px[/code], [code]far_alpha[/code] from [code]far_px[/code]
## out, eased between (smoothstep).
static func distance_alpha(distance: float, cfg: Dictionary) -> float:
	var d: float = absf(distance)
	var near: float = _num(cfg, "near_px")
	var far: float = _num(cfg, "far_px")
	var low: float = clampf(_num(cfg, "far_alpha"), 0.0, 1.0)
	if far <= near:
		return 1.0 if d <= near else low
	var t: float = clampf((d - near) / (far - near), 0.0, 1.0)
	return lerpf(1.0, low, t * t * (3.0 - 2.0 * t))


## The opacity a tag heads for: 0 when it must not show ([param shown]
## false: the patron is hidden, someone is talking or a panel is open, or
## the patron's own prompt is up and names them), else
## [method distance_alpha].
static func target_alpha(shown: bool, distance: float, cfg: Dictionary) -> float:
	return distance_alpha(distance, cfg) if shown else 0.0


## [param current] moved toward [param target] over [param delta] seconds
## at [code]fade_per_s[/code] (a whole fade in 1 / fade_per_s seconds; 0 or
## less snaps).
static func fade(current: float, target: float, delta: float, cfg: Dictionary) -> float:
	var rate: float = _num(cfg, "fade_per_s")
	if rate <= 0.0:
		return target
	return move_toward(current, target, rate * maxf(0.0, delta))


static func _num(cfg: Dictionary, key: String) -> float:
	var v: Variant = cfg.get(key, DEFAULTS.get(key, 0.0))
	return float(v) if (v is float or v is int) else float(DEFAULTS.get(key, 0.0))
