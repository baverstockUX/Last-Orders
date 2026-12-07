class_name FeatsMotes
extends Control
## Embers flying from a claimed line to the Ember counter on Mara's tab
## (the mote look of the HUD's XP motes and the card token trail: small
## stepped squares on the ember ramp, whole pixels). No randomness: each
## mote's arc comes from its index. The panel adds it as an overlay.
##
## Usage:
## [codeblock]
## var motes := FeatsMotes.new()
## add_child(motes)
## motes.launch(tag_centre, purse_centre, FeatsMotes.count_for(40, 5, 3, 12), func(i: int, n: int) -> void: _tick(i, n))
## [/codeblock]

const P = preload("res://src/meta/tavern/tavern_palette.gd")

## Seconds between launches, seconds per flight, how far the arc bows (px).
var gap_s: float = 0.05
var fly_s: float = 0.42
var arc_px: float = 26.0
var _motes: Array[Dictionary] = []


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)


## How many motes [param embers] is worth: one per [param per] Embers,
## between [param lo] and [param hi] (0 for nothing).
static func count_for(embers: int, per: int, lo: int, hi: int) -> int:
	if embers <= 0:
		return 0
	return clampi(int(ceil(float(embers) / float(maxi(per, 1)))), lo, maxi(lo, hi))


## Where mote [param index] is at [param u] (0 to 1) of its flight from
## [param from] to [param to]: an eased arc bowing [param arc] px to one
## side, alternating by index. Whole pixels.
static func position_at(from: Vector2, to: Vector2, arc: float, index: int, u: float) -> Vector2:
	var k: float = clampf(u, 0.0, 1.0)
	var e: float = k * k * (3.0 - 2.0 * k)
	var across: Vector2 = to - from
	var normal: Vector2 = Vector2(-across.y, across.x).normalized() if across.length() > 0.0 else Vector2.UP
	var side: float = (1.0 if index % 2 == 0 else -1.0) * (0.4 + 0.2 * float(index % 4))
	var mid: Vector2 = from.lerp(to, 0.5) + normal * arc * side
	var a: Vector2 = from.lerp(mid, e)
	var b: Vector2 = mid.lerp(to, e)
	return a.lerp(b, e).round()


## Sends [param count] motes from [param from] to [param to] (this
## control's coordinates). [param on_land] is called as each lands with
## (index, count).
func launch(from: Vector2, to: Vector2, count: int, on_land: Callable = Callable()) -> void:
	for i: int in count:
		_motes.append({"from": from, "to": to, "t": -gap_s * float(i), "i": i, "n": count, "land": on_land})
	set_process(not _motes.is_empty())
	queue_redraw()


## Motes still in the air.
func live_count() -> int:
	return _motes.size()


func _process(delta: float) -> void:
	advance(delta)


## Moves every mote on by [param delta] seconds and lands those that arrive.
func advance(delta: float) -> void:
	var keep: Array[Dictionary] = []
	for m: Dictionary in _motes:
		m["t"] = float(m["t"]) + delta
		if float(m["t"]) >= fly_s:
			var land: Callable = m["land"]
			if land.is_valid():
				land.call(int(m["i"]), int(m["n"]))
		else:
			keep.append(m)
	_motes = keep
	set_process(not _motes.is_empty())
	queue_redraw()


func _draw() -> void:
	for m: Dictionary in _motes:
		var t: float = float(m["t"])
		if t < 0.0:
			continue
		var u: float = t / maxf(fly_s, 0.01)
		for back: int in [4, 3, 2, 1]:
			var tail: Vector2 = position_at(m["from"], m["to"], arc_px, int(m["i"]), u - 0.05 * float(back))
			var half: int = 2 if back <= 2 else 1
			draw_rect(Rect2(tail - Vector2(half, half), Vector2(half * 2, half * 2)), Color(P.F3 if back > 2 else P.F4, 0.8 - 0.15 * float(back)))
		var at: Vector2 = position_at(m["from"], m["to"], arc_px, int(m["i"]), u)
		draw_rect(Rect2(at - Vector2(3, 3), Vector2(7, 7)), P.N1)
		draw_rect(Rect2(at - Vector2(2, 2), Vector2(5, 5)), P.F4)
		draw_rect(Rect2(at - Vector2(1, 1), Vector2(3, 3)), P.F5)
		draw_rect(Rect2(at - Vector2(1, 1), Vector2(2, 2)), P.F6)
