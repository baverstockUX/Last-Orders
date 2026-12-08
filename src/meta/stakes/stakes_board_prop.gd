class_name StakesBoardProp
extends Node2D
## Mara's House Stakes board in the tavern (design/gdd/scorecard/house-stakes.md):
## a slate on an oak easel, drawn in art bible palette colours (no painted
## art yet). The chalk tallies are tonight's stake points, in fives; the
## prizes won dress the board (a chalk star, a brass plaque, a gilt frame,
## a lantern, a brass crown). Origin at the feet. Hidden while the board is
## shut. Sizes from balance.stakes.prop.
##
## The stakes panel calls [method refresh] through the group
## [constant GROUP] after every change.
##
## Usage:
## [codeblock]
## StakesBoardProp.place(tavern, db, profile, 880.0, 304.0)
## [/codeblock]

const P = preload("res://src/meta/tavern/tavern_palette.gd")
## Every board in the scene tree (refresh after a change).
const GROUP: StringName = &"stakes_board_prop"
const CHALK: Color = P.N8
const CHALK_DIM: Color = P.N6

var db: GameDb
var profile: ProfileData
## Debug and screenshots: draw these prizes and points instead of the profile's.
var demo_cosmetics: Array[String] = []
var demo_points: int = -1

var _w: int = 40
var _h: int = 56
var _legs: int = 18
var _points: int = 0
var _cosmetics: Array[String] = []
var _t: float = 0.0
var _crest: Texture2D

## Rows the House shield crest rises above the frame's top (it hangs over
## the rail, its lower half on the Blood band).  # [lane:screens]
const CREST_RISE: int = 5


## Adds a board to [param parent] at ([param x], [param floor_y)] and returns it.
static func place(parent: Node, p_db: GameDb, p_profile: ProfileData, x: float, floor_y: float) -> StakesBoardProp:
	var prop := StakesBoardProp.new()
	prop.db = p_db
	prop.profile = p_profile
	prop.name = "StakesBoardProp"
	prop.position = Vector2(roundf(x), roundf(floor_y))
	prop.z_index = -1
	parent.add_child(prop)
	return prop


func _ready() -> void:
	add_to_group(GROUP)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if db != null and db.balance_sections().has(Stakes.SECTION):
		_w = db.balance_int(Stakes.SECTION, "prop.width", _w)
		_h = db.balance_int(Stakes.SECTION, "prop.height", _h)
		_legs = db.balance_int(Stakes.SECTION, "prop.legs", _legs)
	refresh()


## Re-reads the board from the profile and redraws.
func refresh() -> void:
	var board := StakesBoard.new(db, profile) if db != null and profile != null else null
	visible = board != null and (board.is_open() or demo_points >= 0)
	_points = demo_points if demo_points >= 0 else (board.points() if board != null else 0)
	_cosmetics = demo_cosmetics.duplicate() if not demo_cosmetics.is_empty() else (board.cosmetics() if board != null else [] as Array[String])
	queue_redraw()


func _process(delta: float) -> void:
	if _cosmetics.has("lantern"):
		_t += delta
		queue_redraw()


func _draw() -> void:
	var board_h: int = _h - _legs
	var left: int = -_w / 2
	var top: int = -_h
	var frame_col: Color = UiPalette.GOLD if _cosmetics.has("gilt_frame") else P.W4
	var frame_dark: Color = P.W5 if _cosmetics.has("gilt_frame") else P.W3
	# Easel legs: two in front splayed to the floor, one behind.
	_rect(Rect2i(-1, top + 4, 2, _h - 4), P.W1)
	for side: int in [-1, 1]:
		var x0: int = side * (_w / 2 - 5)
		var x1: int = side * (_w / 2 - 1)
		for y: int in range(top + board_h - 2, 0):
			var f: float = float(y - (top + board_h - 2)) / float(-(top + board_h - 2))
			var x: int = roundi(lerpf(float(x0), float(x1), f))
			_rect(Rect2i(x - 1, y, 2, 1), P.W3)
			_rect(Rect2i(x - 1 + (1 if side < 0 else 0), y, 1, 1), P.W2)
	# The ledge the chalk sits on, then the crossbar.
	_rect(Rect2i(left - 1, top + board_h, _w + 2, 2), P.W3)
	_rect(Rect2i(left - 1, top + board_h + 2, _w + 2, 1), P.W1)
	_rect(Rect2i(left + 6, top + board_h - 1, 4, 1), CHALK)
	_rect(Rect2i(left + 3, -6, _w - 6, 2), P.W2)
	# Frame and slate.
	_rect(Rect2i(left, top, _w, board_h), UiPalette.INK)
	_rect(Rect2i(left + 1, top + 1, _w - 2, board_h - 2), frame_col)
	_rect(Rect2i(left + 1, top + board_h - 2, _w - 2, 1), frame_dark)
	_rect(Rect2i(left + 3, top + 3, _w - 6, board_h - 6), P.N3)
	_rect(Rect2i(left + 3, top + 3, _w - 6, 1), P.N4)
	_rect(Rect2i(left + 3, top + board_h - 4, _w - 6, 1), P.N2)
	# The heading (screens round 3: the board needs the House's mark to read
	# as the Stakes, not a menu slate): a Blood house band across the slate's
	# top between two Gold studs, the panel ribbon's colours. Round 4: the
	# House Stakes shield from the stakes panel hangs over the frame's top
	# rail as a crest, so the board's outline itself says "Stakes" at 1x.  # [lane:screens]
	var bx: int = left + 3
	var by: int = top + 3
	var bw: int = _w - 6
	_rect(Rect2i(bx, by, bw, 9), UiPalette.BLOOD)
	_rect(Rect2i(bx, by, bw, 1), UiPalette.EMBER_RED)
	_rect(Rect2i(bx, by + 8, bw, 1), UiPalette.WINE)
	for sx: int in [bx + 3, bx + bw - 6]:
		_rect(Rect2i(sx, by + 3, 3, 3), UiPalette.GOLD)
		_rect(Rect2i(sx + 1, by + 3, 1, 1), UiPalette.SPARK)
	if _crest == null:
		_crest = StakesIcons.texture(&"champion")
	if _crest != null:
		var cs: Vector2 = _crest.get_size()
		draw_texture(_crest, Vector2(-floorf(cs.x / 2.0), top - CREST_RISE))
	# Tallies: one stroke a point, struck through in fives.
	var tx: int = left + 5
	var ty: int = top + 15
	var drawn: int = 0
	var row_w: int = _w - 10
	while drawn < _points and ty + 6 <= top + board_h - 4:
		var group: int = mini(5, _points - drawn)
		for i: int in mini(group, 4):
			_rect(Rect2i(tx + i * 2, ty, 1, 6), CHALK)
		if group == 5:
			for i: int in 8:
				_rect(Rect2i(tx - 1 + i, ty + 4 - i / 2, 1, 1), CHALK)
		drawn += group
		tx += 9
		if tx + 8 > left + 5 + row_w:
			tx = left + 5
			ty += 9
	if _points == 0:
		# A clean board: a chalk zero.
		_rect(Rect2i(tx + 1, ty, 3, 1), CHALK_DIM)
		_rect(Rect2i(tx + 1, ty + 5, 3, 1), CHALK_DIM)
		_rect(Rect2i(tx, ty + 1, 1, 4), CHALK_DIM)
		_rect(Rect2i(tx + 4, ty + 1, 1, 4), CHALK_DIM)
	# Prizes.
	if _cosmetics.has("chalk_tally"):
		var sx: int = left + _w - 8
		var sy: int = top + board_h - 9
		_rect(Rect2i(sx + 2, sy, 1, 5), UiPalette.GOLD)
		_rect(Rect2i(sx, sy + 2, 5, 1), UiPalette.GOLD)
		_rect(Rect2i(sx + 1, sy + 1, 3, 3), UiPalette.SPARK)
	if _cosmetics.has("brass_plaque"):
		_rect(Rect2i(-7, -7, 14, 4), UiPalette.INK)
		_rect(Rect2i(-6, -6, 12, 2), UiPalette.GOLD)
		_rect(Rect2i(-6, -6, 12, 1), UiPalette.SPARK)
	if _cosmetics.has("crown"):
		var cx: int = -4
		var cy: int = top - CREST_RISE - 4  # [lane:screens] above the crest
		_rect(Rect2i(cx, cy + 2, 9, 3), UiPalette.GOLD)
		for i: int in 3:
			_rect(Rect2i(cx + i * 4, cy, 1, 2), UiPalette.GOLD)
		_rect(Rect2i(cx + 4, cy + 3, 1, 1), UiPalette.EMBER_RED)
	if _cosmetics.has("lantern"):
		var lx: int = left + _w + 2
		var ly: int = top - 2
		var glow: float = 0.16 + 0.04 * sin(_t * 3.1)
		draw_circle(Vector2(lx + 2, ly + 6), 14.0, Color(UiPalette.HEARTH_5, glow))
		_rect(Rect2i(lx + 1, ly - 4, 1, 4), UiPalette.INK)
		_rect(Rect2i(lx - 1, ly, 6, 9), UiPalette.INK)
		_rect(Rect2i(lx, ly + 1, 4, 7), UiPalette.HEARTH_5)
		_rect(Rect2i(lx + 1, ly + 3, 2, 3), UiPalette.CANDLE)


func _rect(r: Rect2i, c: Color) -> void:
	draw_rect(Rect2(r), c)
