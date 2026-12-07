class_name StatBar
extends Control
## A HUD bar (hud-and-menus.md rule 3 and Formula 6; art bible 7 "HUD
## visuals"): the HUD's oak-framed bar with brass caps at 1x on the pixel
## grid, cut to the bar's width by [HudArt]. A drop leaves an Oak trail
## ([BarChip]) that drains after a delay; a 1 px Candle line marks where
## health ends. Optional notches (boss phase thresholds, an Ink cut with a
## Spark rivet on the frame) and a spell-cost mark (an Ink cut through the
## fill under a 3 px notch in the frame that lights Straw while the spell is
## affordable). Whole pixels only: the size is rounded and every rect is
## integer.
##
## Looks: [code]&"hp"[/code] (10 px), [code]&"mana"[/code] (slim, 6 px: the
## colour-blind cue "bar heights 10 and 6"), [code]&"boss"[/code] (the health
## bar's frame and fill).
## [codeblock]
## var bar := StatBar.new()
## bar.setup(&"mana", 120, true)
## bar.set_value(18, 50)
## [/codeblock]

## Bar look (a key of [constant HudArt.BAR_PIECES]).
var look: StringName = &"hp"
## True for the 6 px bar.
var slim: bool = false
## Colour-blind safe palette.
var safe_palette: bool = false:
	set(v):
		safe_palette = v
		queue_redraw()
## Fractions 0..1 where notches are drawn (boss phases).
var notches: PackedFloat32Array = PackedFloat32Array():
	set(v):
		notches = v
		queue_redraw()
## A cost mark at this value (spell cost), or a negative number for none.
var tick_value: float = -1.0:
	set(v):
		tick_value = v
		queue_redraw()
## Steps the fill brighter along its ramp (0 none; the low-health beat sets 1).
var bright: int = 0:
	set(v):
		if v != bright:
			bright = v
			queue_redraw()
## True draws the fill in Candle (the hit flash and the boss phase flash,
## art bible 4.1).
var flash: bool = false:
	set(v):
		if v != flash:
			flash = v
			queue_redraw()
## A steady 1 px ring round the frame in this colour, following its cut
## corners (the low-health frame), or transparent for none.
var alert_outline: Color = Color(0, 0, 0, 0):
	set(v):
		if v != alert_outline:
			alert_outline = v
			queue_redraw()
## True draws the 1 px Candle line at the end of the fill (health and boss).
var edge_line: bool = true

## The damage trail state.
var chip: BarChip = BarChip.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Sets the look, [param width] in px and the slim cut; the height follows
## from the kit piece (10, or 6 when slim).
func setup(p_look: StringName, width: int, p_slim: bool = false) -> void:
	look = p_look
	slim = p_slim
	edge_line = look == &"hp" or look == &"boss"
	set_width(width)


## Sets the bar width in whole px (the height stays the kit's).
func set_width(width: int) -> void:
	custom_minimum_size = Vector2(maxi(width, 12), HudArt.bar_height(look, slim))
	size = custom_minimum_size
	queue_redraw()


## Sets the timing of the trail (balance.ui.chip_delay_s, chip_drain_per_s).
func set_timing(delay_s: float, drain_per_s: float) -> void:
	chip.delay_s = delay_s
	chip.drain_per_s = drain_per_s


## New value; drops leave a trail.
func set_value(v: float, max_v: float) -> void:
	chip.set_value(v, max_v)
	queue_redraw()


## New value with no trail.
func reset(v: float, max_v: float) -> void:
	chip.reset(v, max_v)
	queue_redraw()


## Width in px of the fill for the current value (Formula 6 on the inner width).
func fill_px() -> int:
	return UiFormat.bar_fill(inner_width(), chip.value, chip.max_value)


## Width in px of the fill area between the caps.
func inner_width() -> int:
	var cap: Vector2i = HudArt.caps(look, slim)
	return maxi(int(size.x) - cap.x - cap.y, 1)


func _process(delta: float) -> void:
	if chip.has_chip():
		chip.tick(delta)
		queue_redraw()


func _draw() -> void:
	var w: int = int(size.x)
	var h: int = int(size.y)
	if w < 8 or h < 4:
		return
	var cap: Vector2i = HudArt.caps(look, slim)
	var rows: Vector2i = HudArt.inner_rows(look, slim)
	var inner_w: int = inner_width()
	draw_texture(HudArt.bar_frame(look, w, slim, safe_palette), Vector2.ZERO)
	var chip_w: int = UiFormat.bar_fill(inner_w, chip.chip, chip.max_value)
	var fill_w: int = UiFormat.bar_fill(inner_w, chip.value, chip.max_value)
	if chip_w > fill_w:
		var trail: Texture2D = HudArt.bar_fill(&"chip", w, slim, false)
		var src := Rect2(cap.x + fill_w, 0, chip_w - fill_w, h)
		draw_texture_rect_region(trail, src, src)
	if fill_w > 0:
		var fill: Texture2D = HudArt.bar_fill(look, w, slim, safe_palette, bright, flash)
		var src := Rect2(cap.x, 0, fill_w, h)
		draw_texture_rect_region(fill, src, src)
		if edge_line:
			draw_rect(Rect2(cap.x + fill_w - 1, rows.x, 1, rows.y), UiPalette.CANDLE)
	for f: float in notches:
		var x: int = cap.x + clampi(floori(inner_w * clampf(f, 0.0, 1.0)), 1, inner_w - 1)
		draw_rect(Rect2(x, rows.x, 1, rows.y), UiPalette.INK)
		if rows.x >= 2:
			draw_rect(Rect2(x, 1, 1, 1), UiPalette.SPARK)
	if tick_value >= 0.0 and chip.max_value > 0.0:
		var tx: int = cap.x + clampi(floori(inner_w * clampf(tick_value / chip.max_value, 0.0, 1.0)), 0, inner_w - 1)
		var ready: bool = chip.value >= tick_value
		# The cost mark: an Ink cut through the fill (Steel on the empty
		# track) under a 3 px notch in the frame's lit top row.
		draw_rect(Rect2(tx, rows.x, 1, rows.y), UiPalette.INK if tx < cap.x + fill_w else UiPalette.STEEL)
		draw_rect(Rect2(tx - 1, 1, 3, 1), UiPalette.STRAW if ready else UiPalette.DARK_OAK)
	if alert_outline.a > 0.0:
		for r: Rect2 in alert_rects(w, h):
			draw_rect(r, alert_outline)


## The low-health frame for a bar [param w] x [param h]: a 1 px ring just
## outside the bar that steps in at the corners the way the bar's own
## chamfer does (the corner pixels of the bar are clear), so it reads as
## part of the frame. Whole-pixel rects in the bar's space.
static func alert_rects(w: int, h: int) -> Array[Rect2]:
	return [
		Rect2(1, -1, w - 2, 1), Rect2(1, h, w - 2, 1),
		Rect2(-1, 1, 1, h - 2), Rect2(w, 1, 1, h - 2),
		Rect2(0, 0, 1, 1), Rect2(w - 1, 0, 1, 1), Rect2(0, h - 1, 1, 1), Rect2(w - 1, h - 1, 1, 1),
	]
