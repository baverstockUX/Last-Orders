class_name StatBar
extends Control
## A HUD bar on the UI kit (hud-and-menus.md rule 3 and Formula 6; art bible 7
## "HUD visuals"): the kit's brass-capped bar frame and fill at 1x on the
## pixel grid, cut to the bar's width by [HudArt]. A drop leaves a pale chip
## segment ([BarChip], the kit's honey fill) that drains after a delay.
## Optional notches (boss phase thresholds, an Ink cut with a brass rivet on
## the rail) and a tick (the equipped spell's cost, a Candle line). Whole
## pixels only: the size is rounded and every rect is integer.
##
## Looks: [code]&"hp"[/code] (10 px), [code]&"mana"[/code] (slim, 6 px: the
## colour-blind cue "bar heights 10 and 6"), [code]&"boss"[/code] (the health
## frame with the fill one step hotter on the Ember ramp, hostile not ours).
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
## A tick mark at this value (spell cost), or a negative number for none.
var tick_value: float = -1.0:
	set(v):
		tick_value = v
		queue_redraw()
## Steps the fill brighter along its ramp (0 none; the low-health beat and
## the boss phase flash set 1).
var bright: int = 0:
	set(v):
		if v != bright:
			bright = v
			queue_redraw()
## A steady 1 px ring around the frame in this colour (Reduce flashing's
## stand-in for the pulse), or transparent for none.
var alert_outline: Color = Color(0, 0, 0, 0):
	set(v):
		if v != alert_outline:
			alert_outline = v
			queue_redraw()

## The damage trail state.
var chip: BarChip = BarChip.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Sets the look, [param width] in px and the slim cut; the height follows
## from the kit piece (10, or 6 when slim).
func setup(p_look: StringName, width: int, p_slim: bool = false) -> void:
	look = p_look
	slim = p_slim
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
	var cap: Vector2i = HudArt.caps(look)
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
	var cap: Vector2i = HudArt.caps(look)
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
		var fill: Texture2D = HudArt.bar_fill(look, w, slim, safe_palette, bright)
		var src := Rect2(cap.x, 0, fill_w, h)
		draw_texture_rect_region(fill, src, src)
	for f: float in notches:
		var x: int = cap.x + clampi(floori(inner_w * clampf(f, 0.0, 1.0)), 1, inner_w - 1)
		draw_rect(Rect2(x, rows.x, 1, rows.y), UiPalette.INK)
		if not slim and rows.x >= 2:
			draw_rect(Rect2(x, 1, 1, 1), UiPalette.SPARK)
	if tick_value >= 0.0 and chip.max_value > 0.0:
		var tx: int = cap.x + clampi(floori(inner_w * clampf(tick_value / chip.max_value, 0.0, 1.0)), 0, inner_w - 1)
		draw_rect(Rect2(tx, rows.x, 1, rows.y), UiPalette.CANDLE)
	if alert_outline.a > 0.0:
		draw_rect(Rect2(-1, -1, w + 2, 1), alert_outline)
		draw_rect(Rect2(-1, h, w + 2, 1), alert_outline)
		draw_rect(Rect2(-1, 0, 1, h), alert_outline)
		draw_rect(Rect2(w, 0, 1, h), alert_outline)
