class_name BubbleLayout
extends RefCounted
## Where the tavern's speech bubbles sit and how they move (pure functions
## over rectangles, text widths and times, unit tested), so [SpeechBubble]
## and [SpeechBubbles] stay thin views. Every number comes from
## [code]balance.barks.bubble[/code] through [method config].
##
## A bubble is a small paper box over its speaker with a tail pointing down
## at them. Its text wraps to at most [code]max_lines[/code] lines; the box
## is sized to the text. [method arrange] places every bubble that is up at
## once: centred over its speaker, kept inside the screen, stepped sideways
## off its neighbours (the tail stays under the box, pointing at the
## speaker) and, when sideways is not enough, lifted over what is in the
## way (another bubble, a name tag, a prompt).
## [codeblock]
## var cfg: Dictionary = BubbleLayout.config(db.balance("barks").get("bubble", {}))
## var lines: PackedStringArray = BubbleLayout.fit_lines("Mind the step.", cfg, text_pct, 632.0, measure)
## var placed: Array[Dictionary] = BubbleLayout.arrange(items, view, obstacles, cfg)
## [/codeblock]

## The knobs and their defaults, used for any key the data leaves out.
const DEFAULTS: Dictionary = {
	"max_width_px": 132.0,
	"max_lines": 2.0,
	"pad_x_px": 5.0,
	"pad_y_px": 2.0,
	"line_gap_px": 0.0,
	"tail_h_px": 5.0,
	"tail_max_px": 16.0,
	"tail_inset_px": 7.0,
	"gap_px": 1.0,
	"margin_px": 4.0,
	"top_margin_px": 4.0,
	"separate_px": 3.0,
	"follow_per_s": 14.0,
	"pop_s": 0.2,
	"pop_from": 0.6,
	"pop_overshoot": 1.12,
	"fade_in_s": 0.08,
	"fade_out_s": 0.3,
	"chars_per_s": 30.0,
	"hold_s": 1.6,
	"hold_per_char_s": 0.05,
	"blip_every_chars": 3.0,
	"dots_period_s": 0.9,
	"dots_bounce_px": 2.0,
}
## How many times [method fit_lines] may widen the box.
const WIDEN_STEPS: int = 24
## Sweeps [method arrange] makes before it settles for what it has.
const SWEEPS: int = 8


## [constant DEFAULTS] overlaid with the numeric entries of [param raw]
## (balance.barks.bubble); anything that is not a number is ignored.
static func config(raw: Variant) -> Dictionary:
	var out: Dictionary = DEFAULTS.duplicate()
	if raw is Dictionary:
		for key: String in DEFAULTS:
			var v: Variant = (raw as Dictionary).get(key)
			if v is float or v is int:
				out[key] = float(v)
	return out


## [param text] broken into lines no wider than [param max_width], greedily
## at spaces. [param measure] is [code]func(text: String) -> float[/code].
## A word wider than the line keeps a line to itself.
static func wrap_text(text: String, max_width: float, measure: Callable) -> PackedStringArray:
	var out := PackedStringArray()
	var line: String = ""
	for word: String in text.split(" ", false):
		var tried: String = word if line.is_empty() else "%s %s" % [line, word]
		if line.is_empty() or float(measure.call(tried)) <= max_width:
			line = tried
		else:
			out.append(line)
			line = word
	if not line.is_empty():
		out.append(line)
	return out


## The lines of a bubble saying [param text]: wrapped to
## [code]max_width_px[/code] scaled by [param text_pct] (the player's Text
## size), and widened a step at a time, up to [param cap_width], until the
## text takes [code]max_lines[/code] lines or fewer.
static func fit_lines(text: String, cfg: Dictionary, text_pct: int, cap_width: float, measure: Callable) -> PackedStringArray:
	var most: int = maxi(1, int(_num(cfg, "max_lines")))
	var cap: float = maxf(8.0, cap_width - 2.0 * _num(cfg, "pad_x_px"))
	var width: float = minf(cap, _num(cfg, "max_width_px") * float(maxi(100, text_pct)) / 100.0)
	var lines: PackedStringArray = wrap_text(text, width, measure)
	var step: float = maxf(4.0, (cap - width) / float(WIDEN_STEPS))
	for i: int in WIDEN_STEPS:
		if lines.size() <= most or width >= cap:
			break
		width = minf(cap, width + step)
		lines = wrap_text(text, width, measure)
	return lines


## The box around [param lines] (tail not included): the widest line plus
## the side padding, by the lines' height plus the top and bottom padding,
## in whole pixels. [param line_h] is one line's height.
static func box_size(lines: PackedStringArray, line_h: float, cfg: Dictionary, measure: Callable) -> Vector2:
	var widest: float = 0.0
	for line: String in lines:
		widest = maxf(widest, float(measure.call(line)))
	var n: int = maxi(1, lines.size())
	var h: float = float(n) * line_h + float(n - 1) * _num(cfg, "line_gap_px") + 2.0 * _num(cfg, "pad_y_px")
	return Vector2(ceilf(widest + 2.0 * _num(cfg, "pad_x_px")), ceilf(h))


## Places every bubble in [param items] at once. An item is
## [code]{"anchor": Vector2, "size": Vector2}[/code]: the point over the
## speaker's head the tail aims at, and the box. [param view] is the part
## of the room on screen; [param obstacles] are boxes to stay off (name
## tags, prompts). All in the patrons' parent coordinates. Returns, in
## order, [code]{"rect": Rect2, "tail": Vector2}[/code]: the box, and the
## tail's tip (under the box, as near the anchor as the box allows).
##
## Earlier items win: a later bubble is the one that lifts.
##
## [param ceilings] are boxes hanging from the top of the screen (the HUD's
## checklist and purse): a bubble never rises into one. It steps sideways
## clear of it when its tail allows, else it stays under it.
static func arrange(items: Array[Dictionary], view: Rect2, obstacles: Array[Rect2], cfg: Dictionary,
		ceilings: Array[Rect2] = []) -> Array[Dictionary]:
	var sep: float = maxf(0.0, _num(cfg, "separate_px"))
	var rects: Array[Rect2] = []
	var lo: Array[float] = []
	var hi: Array[float] = []
	# The lowest row each tail may reach: the top of whatever it was lifted over.
	var floor_y: Array[float] = []
	var tail_h: float = _num(cfg, "tail_h_px")
	for it: Dictionary in items:
		var anchor: Vector2 = it["anchor"]
		var size: Vector2 = it["size"]
		var range_x: Vector2 = x_range(anchor.x, size.x, view, cfg)
		lo.append(range_x.x)
		hi.append(range_x.y)
		floor_y.append(INF)
		var x: float = clampf(roundf(anchor.x - size.x * 0.5), range_x.x, range_x.y)
		var y: float = roundf(anchor.y - _num(cfg, "gap_px") - _num(cfg, "tail_h_px") - size.y)
		rects.append(Rect2(Vector2(x, y), size))
	var order: Array[int] = []
	for i: int in rects.size():
		order.append(i)
	order.sort_custom(func(a: int, b: int) -> bool:
		var ax: float = (items[a]["anchor"] as Vector2).x
		var bx: float = (items[b]["anchor"] as Vector2).x
		return ax < bx if not is_equal_approx(ax, bx) else a < b)
	for sweep: int in SWEEPS:
		var moved: bool = false
		# Neighbours step apart sideways, as far as their tails allow.
		for k: int in range(order.size() - 1):
			var a: int = order[k]
			var b: int = order[k + 1]
			if not _rows_meet(rects[a], rects[b], sep):
				continue
			var overlap: float = rects[a].end.x + sep - rects[b].position.x
			if overlap <= 0.0:
				continue
			var left: float = minf(floorf(overlap * 0.5), rects[a].position.x - lo[a])
			var right: float = minf(ceilf(overlap) - left, hi[b] - rects[b].position.x)
			left = minf(ceilf(overlap) - right, rects[a].position.x - lo[a])
			if left > 0.0 or right > 0.0:
				rects[a].position.x -= left
				rects[b].position.x += right
				moved = true
		# What still touches lifts: the later bubble over the earlier one.
		for i: int in rects.size():
			for j: int in i:
				if _touch(rects[i], rects[j], sep):
					floor_y[i] = rects[j].position.y - sep
					rects[i].position.y = floor_y[i] - tail_h - rects[i].size.y
					moved = true
		# Name tags and prompts: sideways if the tail allows, else over them.
		for i: int in rects.size():
			for ob: Rect2 in obstacles:
				if not _touch(rects[i], ob, sep):
					continue
				var to_left: float = rects[i].end.x + sep - ob.position.x
				var to_right: float = ob.end.x + sep - rects[i].position.x
				if rects[i].position.x - to_left >= lo[i] and (to_left <= to_right or rects[i].position.x + to_right > hi[i]):
					rects[i].position.x -= ceilf(to_left)
				elif rects[i].position.x + to_right <= hi[i]:
					rects[i].position.x += ceilf(to_right)
				else:
					floor_y[i] = ob.position.y - sep
					rects[i].position.y = floor_y[i] - tail_h - rects[i].size.y
				moved = true
		# HUD boxes at the top: sideways if the tail allows, else under them.
		for i: int in rects.size():
			for c: Rect2 in ceilings:
				if not _touch(rects[i], c, sep):
					continue
				var to_right: float = ceilf(c.end.x + sep - rects[i].position.x)
				var to_left: float = ceilf(rects[i].end.x + sep - c.position.x)
				if rects[i].position.x + to_right <= hi[i] and (to_right <= to_left or rects[i].position.x - to_left < lo[i]):
					rects[i].position.x += to_right
				elif rects[i].position.x - to_left >= lo[i]:
					rects[i].position.x -= to_left
				else:
					rects[i].position.y = c.end.y + sep
				moved = true
		if not moved:
			break
	_settle(rects, floor_y, obstacles, sep, tail_h)
	var out: Array[Dictionary] = []
	var top: float = view.position.y + _num(cfg, "top_margin_px")
	for i: int in rects.size():
		var r: Rect2 = rects[i]
		r.position.y = maxf(r.position.y, top)
		for c: Rect2 in ceilings:
			if _touch(r, c, 0.0):
				r.position.y = maxf(r.position.y, c.end.y + sep)
		out.append({"rect": r, "tail": tail_tip(r, items[i]["anchor"], cfg, floor_y[i])})
	return out


## The left edges a box [param width] wide may take for a speaker at
## [param anchor_x] (x = lowest, y = highest): inside [param view] by
## [code]margin_px[/code], and with the anchor at least
## [code]tail_inset_px[/code] inside the box so the tail can point at them.
## Near a screen edge the screen wins and the two ends meet.
static func x_range(anchor_x: float, width: float, view: Rect2, cfg: Dictionary) -> Vector2:
	var margin: float = _num(cfg, "margin_px")
	var inset: float = minf(_num(cfg, "tail_inset_px"), width * 0.5)
	var view_lo: float = view.position.x + margin
	var view_hi: float = maxf(view_lo, view.end.x - margin - width)
	var lo: float = clampf(ceilf(anchor_x - (width - inset)), view_lo, view_hi)
	var hi: float = clampf(floorf(anchor_x - inset), view_lo, view_hi)
	return Vector2(minf(lo, hi), maxf(lo, hi))


## The tail's tip for a box at [param rect] whose speaker is at
## [param anchor]: under the box, [code]tail_inset_px[/code] inside its
## ends, as near the anchor's x as that allows; it reaches down toward the
## anchor, [code]tail_h_px[/code] at least and [code]tail_max_px[/code] at
## most, and never below [param floor_y] (the top of what the box was
## lifted over).
static func tail_tip(rect: Rect2, anchor: Vector2, cfg: Dictionary, floor_y: float = INF) -> Vector2:
	var inset: float = minf(_num(cfg, "tail_inset_px"), rect.size.x * 0.5)
	var x: float = clampf(roundf(anchor.x), rect.position.x + inset, rect.end.x - inset)
	var reach: float = clampf(anchor.y - _num(cfg, "gap_px") - rect.end.y, _num(cfg, "tail_h_px"), maxf(_num(cfg, "tail_h_px"), _num(cfg, "tail_max_px")))
	return Vector2(x, maxf(rect.end.y + 1.0, minf(rect.end.y + reach, floor_y)))


## A bubble's times for a line of [param chars] characters:
## [code]{"type_s", "hold_s", "fade_s", "total_s"}[/code]. The text types at
## [code]chars_per_s[/code], stays [code]hold_s[/code] plus
## [code]hold_per_char_s[/code] a character, then fades.
static func life(chars: int, cfg: Dictionary) -> Dictionary:
	var cps: float = _num(cfg, "chars_per_s")
	var type_s: float = float(maxi(0, chars)) / cps if cps > 0.0 else 0.0
	var hold_s: float = maxf(0.0, _num(cfg, "hold_s") + _num(cfg, "hold_per_char_s") * float(maxi(0, chars)))
	var fade_s: float = maxf(0.0, _num(cfg, "fade_out_s"))
	return {"type_s": type_s, "hold_s": hold_s, "fade_s": fade_s, "total_s": type_s + hold_s + fade_s}


## Characters shown [param age] seconds in, out of [param chars].
static func revealed(age: float, chars: int, cfg: Dictionary) -> int:
	var cps: float = _num(cfg, "chars_per_s")
	if cps <= 0.0:
		return chars
	return clampi(int(maxf(0.0, age) * cps), 0, chars)


## The pop-in scale [param age] seconds after a bubble appears: from
## [code]pop_from[/code] up past 1 to [code]pop_overshoot[/code] and back to
## 1 over [code]pop_s[/code] (a small bounce). Always 1 with
## [param reduced] motion.
static func pop_scale(age: float, cfg: Dictionary, reduced: bool) -> float:
	var pop_s: float = _num(cfg, "pop_s")
	if reduced or pop_s <= 0.0 or age >= pop_s:
		return 1.0
	var t: float = clampf(age / pop_s, 0.0, 1.0)
	var from: float = _num(cfg, "pop_from")
	var over: float = maxf(1.0, _num(cfg, "pop_overshoot"))
	if t < 0.6:
		var u: float = t / 0.6
		return lerpf(from, over, 1.0 - (1.0 - u) * (1.0 - u))
	var d: float = (t - 0.6) / 0.4
	return lerpf(over, 1.0, d * d * (3.0 - 2.0 * d))


## A bubble's opacity: fading in over [code]fade_in_s[/code] from
## [param age] 0, and out over the last [param fade_s] of [param total_s].
static func alpha(age: float, total_s: float, fade_s: float, cfg: Dictionary) -> float:
	var a: float = 1.0
	var in_s: float = _num(cfg, "fade_in_s")
	if in_s > 0.0:
		a = clampf(age / in_s, 0.0, 1.0)
	if fade_s > 0.0 and age > total_s - fade_s:
		a = minf(a, clampf((total_s - age) / fade_s, 0.0, 1.0))
	elif age >= total_s:
		a = 0.0
	return a


## Where a box at [param current] is after [param delta] seconds on its way
## to [param target]: eased at [code]follow_per_s[/code], on whole pixels
## once it arrives. [param snap] (reduced motion, or a new bubble) jumps.
static func follow(current: Vector2, target: Vector2, delta: float, cfg: Dictionary, snap: bool) -> Vector2:
	var rate: float = _num(cfg, "follow_per_s")
	if snap or rate <= 0.0 or current.distance_to(target) < 0.5:
		return target
	return current.lerp(target, 1.0 - exp(-rate * maxf(0.0, delta)))


## How far up dot [param index] of [param count] sits [param t] seconds
## into the "..." bubble's loop: each dot hops in turn, one hop per
## [code]dots_period_s[/code], [code]dots_bounce_px[/code] high. 0 when
## [param still].
static func dot_lift(index: int, count: int, t: float, cfg: Dictionary, still: bool) -> float:
	var period: float = _num(cfg, "dots_period_s")
	if still or period <= 0.0 or count <= 0:
		return 0.0
	var phase: float = fposmod(t / period - float(index) / float(count + 1), 1.0)
	var hop: float = 1.0 / float(count + 1)
	if phase >= hop:
		return 0.0
	return roundf(sin(phase / hop * PI) * _num(cfg, "dots_bounce_px"))


# The sweeps can run out while a bubble is pinned between a neighbour and a
# prompt (each pushes it back into the other). Settles what still touches by
# lifting only: a later bubble goes over every earlier one and every
# obstacle it touches, so nothing is left overlapping. Lifts only move up,
# so this ends.
static func _settle(rects: Array[Rect2], floor_y: Array[float], obstacles: Array[Rect2], sep: float, tail_h: float) -> void:
	for i: int in rects.size():
		var guard: int = rects.size() + obstacles.size() + 1
		var lifted: bool = true
		while lifted and guard > 0:
			lifted = false
			guard -= 1
			var others: Array[Rect2] = obstacles.duplicate()
			for j: int in i:
				others.append(rects[j])
			for o: Rect2 in others:
				if _touch(rects[i], o, sep):
					floor_y[i] = minf(floor_y[i], o.position.y - sep)
					rects[i].position.y = floor_y[i] - tail_h - rects[i].size.y
					lifted = true


static func _rows_meet(a: Rect2, b: Rect2, sep: float) -> bool:
	return a.position.y < b.end.y + sep and b.position.y < a.end.y + sep


static func _touch(a: Rect2, b: Rect2, sep: float) -> bool:
	return a.position.x < b.end.x + sep and b.position.x < a.end.x + sep and _rows_meet(a, b, sep)


static func _num(cfg: Dictionary, key: String) -> float:
	var v: Variant = cfg.get(key, DEFAULTS.get(key, 0.0))
	return float(v) if (v is float or v is int) else float(DEFAULTS.get(key, 0.0))
