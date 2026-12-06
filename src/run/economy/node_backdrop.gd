class_name NodeBackdrop
extends Control
## Full-screen backdrop for interlude scenes (events, merchant, treasure,
## hearth): a painted wall of the act's stone (or warm brick for the
## Hearth), drawn 1:1 on the 640 x 360 grid and centred. With
## [member results] on, it is the end-of-night tavern table under the run
## results ledger instead: oak planks, a candle in a brass dish whose flame
## burns in 6 frames at 100 ms (art bible 6) and whose light breathes, a
## tankard, the cellar key, coins and dice.
##
## Also home to the interlude scenes' art helpers ([method art],
## [method draw_cell]) shared by [ChestView], [CampfireView] and
## [ShopCounterView]. Art: assets/art/scenes/ (built by _src/build.py).
##
## Usage:
## [codeblock]
## var backdrop := NodeBackdrop.new()
## backdrop.act = run.act            # or backdrop.warm = true for the Hearth
## backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
## add_child(backdrop)
## var table := NodeBackdrop.new()
## table.results = true              # the run results table
## [/codeblock]

## Folder of the scene art.
const ART_DIR := "res://assets/art/scenes/"
## Size of the painted backdrops, game px.
const SIZE := Vector2i(640, 360)
## Candle flame on the results table: cell, frames, seconds per frame, and
## where its foot sits on the table (game px from the table's top left).
const CANDLE_CELL := Vector2i(7, 12)
const CANDLE_FRAMES: int = 6
const CANDLE_FRAME_S: float = 0.1
const CANDLE_AT := Vector2i(69, 107)

## Act 1 to 3 (which stone the wall is built of).
var act: int = 1:
	set(v):
		act = clampi(v, 1, 3)
		queue_redraw()
## Use the Hearth's warm brick instead of the act's stone.
var warm: bool = false:
	set(v):
		warm = v
		queue_redraw()
## Draw the end-of-night tavern table (run results) instead of a wall.
var results: bool = false:
	set(v):
		results = v
		set_process(v)
		queue_redraw()

var _t: float = 0.0

static var _cache: Dictionary = {}


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)


## The scene texture [param file] in [constant ART_DIR] (cached), or null
## when it is missing.
static func art(file: String) -> Texture2D:
	if _cache.has(file):
		return _cache[file]
	var path: String = ART_DIR + file
	var tex: Texture2D = load(path) as Texture2D if ResourceLoader.exists(path) else null
	_cache[file] = tex
	return tex


## Draws frame [param index] of the horizontal strip [param tex] (cells of
## [param cell] px) on [param ci] with its top left at [param at], snapped
## to whole pixels. A null texture draws nothing.
static func draw_cell(ci: CanvasItem, tex: Texture2D, cell: Vector2i, index: int, at: Vector2, tint: Color = Color.WHITE) -> void:
	if tex == null:
		return
	var frames: int = maxi(1, tex.get_width() / cell.x)
	var i: int = posmod(index, frames)
	ci.draw_texture_rect_region(tex, Rect2(at.round(), Vector2(cell)), Rect2(Vector2(i * cell.x, 0), Vector2(cell)), tint)


## Frame of a looping strip of [param frames] frames, [param frame_s]
## seconds each, at time [param t] (whole frames, wraps).
static func loop_frame(t: float, frames: int, frame_s: float) -> int:
	if frames <= 0 or frame_s <= 0.0:
		return 0
	return posmod(int(floor(t / frame_s)), frames)


## The candle's breath on the results table, 0 to 1 at time [param t]: a
## slow swell with a quicker flutter (runtime light, art bible 4.6 rule 5).
static func candle_breath(t: float) -> float:
	return clampf(0.55 + 0.3 * sin(t * 2.1) + 0.15 * sin(t * 5.3 + 1.0), 0.0, 1.0)


## The painted backdrop file for this act (or the Hearth, or the table).
func backdrop_file() -> String:
	if results:
		return "bg_results-table_640x360.png"
	if warm:
		return "bg_interlude_hearth_640x360.png"
	return "bg_interlude_act%d_640x360.png" % act


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), NodeUiKit.INK)
	var at := Vector2(floorf((size.x - SIZE.x) * 0.5), floorf((size.y - SIZE.y) * 0.5))
	var tex: Texture2D = art(backdrop_file())
	if tex != null:
		draw_texture(tex, at)
	if not results:
		return
	var glow: Texture2D = art("bg_results-table-glow_640x360.png")
	if glow != null:
		draw_texture(glow, at, Color(1, 1, 1, candle_breath(_t)))
	var flame: Texture2D = art("vfx_candle-flame_table_strip06.png")
	draw_cell(self, flame, CANDLE_CELL, loop_frame(_t, CANDLE_FRAMES, CANDLE_FRAME_S), at + Vector2(CANDLE_AT))
