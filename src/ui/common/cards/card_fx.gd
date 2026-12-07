class_name CardFx
extends Control
## The code-drawn effects of a card pick, as one overlay above the cards
## (art bible 7: whole pixels, stepped frames, the palette's ember ramp):
## the pulse around the picked card, the other cards charring from the
## bottom up and crumbling away with a few rising embers, the picked card
## shrinking to a token that flies along an arc with a spark trail, and
## the stepped ring where it lands. It only draws what it is told:
## [CardPicker] sets the progress values every frame. No randomness: the
## burn pattern is a hash of the cell and the card's seed.
## [codeblock]
## var fx := CardFx.new()
## fx.motion = CardMotion.live()
## overlay.add_child(fx)
## fx.burns = [card.get_global_rect()]; fx.burn_u = 0.4
## fx.token_from = card.get_global_rect(); fx.home = Vector2(250, 11); fx.fly_u = 0.5
## fx.queue_redraw()
## [/codeblock]

## Frames the burn steps through (it never moves between them).
const BURN_STEPS: int = 12
## Frames the flight steps through.
const FLY_STEPS: int = 14
## Share of the burn spent charring; the rest crumbles the char away.
const CHAR_SHARE: float = 0.55
## Rings of the landing pulse, as half-edges in game px.
const LAND_RINGS: PackedInt32Array = [3, 6, 9, 11]

## Timings and sizes.
var motion: CardMotion = CardMotion.new()
## Rect (canvas coordinates) of the picked card while it pulses; no size: none.
var pulse_rect: Rect2 = Rect2()
## Pulse progress 0..1 (-1: not shown).
var pulse_u: float = -1.0
## Rects (canvas coordinates) of the cards burning away.
var burns: Array[Rect2] = []
## Burn progress 0..1 (-1: not shown).
var burn_u: float = -1.0
## Rect (canvas coordinates) the flying card starts from.
var token_from: Rect2 = Rect2()
## Where the flight ends (canvas coordinates): the card's home in the HUD.
var home: Vector2 = Vector2.ZERO
## Flight progress 0..1 (-1: not shown).
var fly_u: float = -1.0
## Landing pulse progress 0..1 (-1: not shown).
var land_u: float = -1.0
## The flying token's icon (1x) and frame colour (the card's rarity).
var token_icon: Texture2D
var token_colour: Color = UiPalette.HONEY
## Reduce flashing: the pulse is a steady outline, not a blink.
var steady: bool = false


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Clears every effect.
func reset() -> void:
	pulse_u = -1.0
	burn_u = -1.0
	fly_u = -1.0
	land_u = -1.0
	burns.clear()
	queue_redraw()


## A stable 0..1 value for cell ([param cx], [param cy]) of card [param card_seed]
## ([param salt] gives a second, unrelated value for the same cell).
static func cell_hash(cx: int, cy: int, card_seed: int, salt: int = 0) -> float:
	var h: int = (cx * 73856093) ^ (cy * 19349663) ^ ((card_seed + 1) * 83492791) ^ (salt * 2971215073)
	h = (h ^ (h >> 13)) * 1274126177
	return float((h ^ (h >> 16)) & 0xFFFF) / 65535.0


## When (0..1 of the char share) the cell in row [param cy] of [param rows]
## chars: the bottom row first, the top last, ragged by [param noise] (0..1).
static func char_at(cy: int, rows: int, noise: float) -> float:
	var up: float = 1.0 - float(cy) / float(maxi(rows - 1, 1))
	return up * 0.75 + noise * 0.25


## What a burn cell shows at burn progress [param u] (0..1), given when it
## chars ([param char_t]) and crumbles ([param gone_t]), both 0..1:
## 0 the card still shows, 1 Spark, 2 Gold, 3 Flame (the ember front),
## 4 char, 5 gone.
static func cell_stage(u: float, char_t: float, gone_t: float) -> int:
	var a: float = u / CHAR_SHARE
	if a < char_t:
		return 0
	var b: float = (u - CHAR_SHARE) / (1.0 - CHAR_SHARE)
	if b >= gone_t:
		return 5
	var since: float = a - char_t
	if since < 0.05:
		return 1
	if since < 0.11:
		return 2
	if since < 0.2:
		return 3
	return 4


## True once a burning card is wholly covered by char (the card itself can
## be hidden under the overlay from here on).
static func covered(u: float) -> bool:
	return u >= CHAR_SHARE


func _local(r: Rect2) -> Rect2:
	var inv: Transform2D = get_global_transform().affine_inverse()
	return Rect2((inv * r.position).round(), r.size.round())


func _draw() -> void:
	if pulse_u >= 0.0 and pulse_rect.size.x > 0.0:
		_draw_pulse(_local(pulse_rect))
	if burn_u >= 0.0:
		var u: float = floorf(clampf(burn_u, 0.0, 1.0) * BURN_STEPS) / BURN_STEPS
		for i: int in burns.size():
			_draw_burn(_local(burns[i]), i, u)
	if fly_u >= 0.0 and fly_u < 1.0:
		_draw_flight()
	if land_u >= 0.0 and land_u < 1.0:
		_draw_landing()


# A Candle outline that steps outwards from the picked card.
func _draw_pulse(r: Rect2) -> void:
	var step: int = 1 if steady else 1 + mini(int(pulse_u * 3.0), 2)
	var g: Rect2 = r.grow(float(step))
	draw_rect(Rect2(g.position + Vector2(0.5, 0.5), g.size - Vector2.ONE), UiPalette.SPARK if step == 2 and not steady else UiPalette.CANDLE, false, 1.0)
	if step >= 2:
		var g2: Rect2 = r.grow(float(step + 2))
		draw_rect(Rect2(g2.position + Vector2(0.5, 0.5), g2.size - Vector2.ONE), Color(UiPalette.GOLD, 0.7), false, 1.0)


func _draw_burn(r: Rect2, card_seed: int, u: float) -> void:
	var cell: int = motion.burn_cell_px
	var cols: int = ceili(r.size.x / cell)
	var rows: int = ceili(r.size.y / cell)
	var b: float = (u - CHAR_SHARE) / (1.0 - CHAR_SHARE)
	for cy: int in rows:
		for cx: int in cols:
			var n: float = cell_hash(cx, cy, card_seed)
			var char_t: float = char_at(cy, rows, n)
			var gone_t: float = char_at(cy, rows, cell_hash(cx, cy, card_seed, 1))
			var stage: int = cell_stage(u, char_t, gone_t)
			var at := Vector2(r.position.x + cx * cell, r.position.y + cy * cell)
			var sz := Vector2(minf(cell, r.end.x - at.x), minf(cell, r.end.y - at.y))
			match stage:
				1:
					draw_rect(Rect2(at, sz), UiPalette.SPARK)
				2:
					draw_rect(Rect2(at, sz), UiPalette.GOLD)
				3:
					draw_rect(Rect2(at, sz), UiPalette.FLAME if n > 0.3 else UiPalette.EMBER_RED)
				4:
					draw_rect(Rect2(at, sz), UiPalette.INK if n < 0.22 else (UiPalette.DARK_OAK if n > 0.9 else UiPalette.CHAR))
				5:
					# One cell in nine leaves an ember that rises and dies.
					if n < 0.11:
						var age: float = b - gone_t
						if age < 0.45:
							var rise: float = floorf(age * 60.0 / 2.0) * 2.0
							var c: Color = UiPalette.SPARK if age < 0.15 else (UiPalette.GOLD if age < 0.3 else UiPalette.FLAME)
							draw_rect(Rect2(at + Vector2(2, -rise), Vector2(2, 2)), c)


func _draw_flight() -> void:
	var u: float = floorf(clampf(fly_u, 0.0, 1.0) * FLY_STEPS) / FLY_STEPS
	var from: Rect2 = _local(token_from)
	var to: Vector2 = (get_global_transform().affine_inverse() * home).round()
	# The trail: three cooling sparks behind the token.
	var colours: Array[Color] = [UiPalette.SPARK, UiPalette.GOLD, UiPalette.FLAME]
	for k: int in 3:
		var tu: float = u - float(k + 1) / FLY_STEPS
		if tu <= 0.0:
			continue
		var tp: Vector2 = motion.arc_point(from.get_center(), to, tu)
		var e: float = float(4 - k)
		draw_rect(Rect2(tp - Vector2(e, e) * 0.5, Vector2(e, e)).abs(), colours[k])
	var size_now: Vector2 = motion.shrink_size(from.size, u)
	var centre: Vector2 = motion.arc_point(from.get_center(), to, u)
	var r := Rect2((centre - size_now * 0.5).round(), size_now)
	draw_rect(r, UiPalette.INK)
	draw_rect(r.grow(-1.0), token_colour)
	draw_rect(r.grow(-3.0), UiPalette.STRAW)
	draw_rect(Rect2(r.position + Vector2(3, 3), Vector2(r.size.x - 6.0, 1)), UiPalette.CANDLE)
	if token_icon != null and token_icon.get_width() <= r.size.x - 4.0 and token_icon.get_height() <= r.size.y - 4.0:
		var isz := Vector2(token_icon.get_size())
		draw_texture(token_icon, (r.get_center() - isz * 0.5).round())


func _draw_landing() -> void:
	var to: Vector2 = (get_global_transform().affine_inverse() * home).round()
	var frame: int = mini(int(land_u * LAND_RINGS.size()), LAND_RINGS.size() - 1)
	var e: float = float(LAND_RINGS[frame])
	var c: Color = [UiPalette.CANDLE, UiPalette.SPARK, UiPalette.GOLD, UiPalette.FLAME][frame]
	draw_rect(Rect2(to - Vector2(e, e) + Vector2(0.5, 0.5), Vector2(e, e) * 2.0 - Vector2.ONE), c, false, 1.0)
	# Four sparks thrown out along the diagonals.
	var d: float = e + 2.0
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		draw_rect(Rect2(to + s * d - Vector2.ONE, Vector2(2, 2)), UiPalette.SPARK if frame < 2 else UiPalette.GOLD)
