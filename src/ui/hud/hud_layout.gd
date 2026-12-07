class_name HudLayout
extends RefCounted
## Pure layout maths for the HUD (hud-and-menus.md rule 3), in the HUD
## root's own px (viewport px divided by the HUD scale). Rows are spaced from
## the HUD font size, so Text size 125% and 150% grow the rows instead of
## overlapping them. Unit-tested; [Hud] only places nodes where this says.
## [codeblock]
## var rows: PackedFloat32Array = HudLayout.left_rows(12)  # [12, 26, 43]
## [/codeblock]

## Centre of the first row (heart, HP bar, gold) from the top edge.
const FIRST_ROW_Y: float = 12.0
## Smallest gap between the centres of two text rows.
const MIN_PITCH: int = 14
## Diameter of the level badge ([constant XpRing.SIZE]).
const BADGE: int = 24
## Height of the boss bar (the HUD's bar frame).
const BOSS_BAR_H: float = 10.0
## Top (y) of the boss box's name tag at the top centre.
const BOSS_TOP_Y: float = 4.0
## Margin either side of the boss bar when it drops under the clusters.
const BOSS_SIDE_MARGIN: float = 20.0


## Distance between the centres of two stacked HUD rows for text of
## [param font_px]: the cap height plus breathing room, never under 14.
static func row_pitch(font_px: int) -> int:
	return maxi(MIN_PITCH, font_px + 2)


## Centres (y) of the left cluster's rows: HP, mana and the level badge.
static func left_rows(font_px: int) -> PackedFloat32Array:
	var pitch: int = row_pitch(font_px)
	var hp: float = FIRST_ROW_Y
	var mana: float = hp + pitch
	# The badge is taller than a text row: clear the mana bar by 3 px.
	var badge: float = mana + maxf(pitch, 3.0 + 3.0 + BADGE / 2.0)
	return PackedFloat32Array([hp, mana, badge])


## Top (y) for a control of height [param h] centred on row [param centre],
## on a whole pixel.
static func centred_y(centre: float, h: float) -> float:
	return roundf(centre - h / 2.0)


## Top (y) of the status row (the hero's timed states) under the level
## badge, whose bottom edge is [param badge_bottom]: [param gap] px clear.
static func status_top(badge_bottom: float, gap: float = 3.0) -> float:
	return roundf(badge_bottom + gap)


## Tops (y) of the wave line and a second line under it at the top centre, for labels
## of line height [param line_h] and glyph size [param font_px]. When
## [param crowded], they sit under the left cluster instead, from
## [param below_y].
static func centre_lines(font_px: int, line_h: float, crowded: bool, below_y: float) -> PackedFloat32Array:
	var pitch: int = row_pitch(font_px)
	var first: float = below_y + 4.0 if crowded else centred_y(FIRST_ROW_Y, line_h)
	return PackedFloat32Array([first, first + pitch])


## Boss box geometry at the top centre (round 3 decision 4; hud-and-menus.md
## rule 3, Boss bar): the name on the oak tag, the bar under it and the
## phase studs hanging off the bar's right cap, clear of the player's left
## cluster and the right cluster.
## [param root_w] is the HUD root's width; [param free_left] and
## [param free_right] bound the room the two clusters leave along the top;
## [param plate_w] x [param name_h] is the name tag's text; [param studs_w]
## the row of phase studs; [param below_y] the bottom of the taller
## cluster. The bar is centred on the screen and as wide as fits, up to
## [param max_bar]; if a centred bar would be shorter than [param min_bar]
## it slides along the free band, and if that is still too short (large UI
## scale) the whole box drops under the clusters, centred, at full width.
## Returns {"x", "top", "bar_w", "plate_h", "bar_y", "bar_h", "height",
## "studs_x", "width", "below"}; whole px; "x" and "top" in root px, the
## rest relative to the box.
static func boss_box(root_w: float, free_left: float, free_right: float, plate_w: float, name_h: float,
		studs_w: float, below_y: float, max_bar: float = 300.0, min_bar: float = 120.0, gap: float = 4.0) -> Dictionary:
	var plate_h: float = ceilf(name_h) + 4.0
	var bar_y: float = plate_h + 1.0
	var height: float = bar_y + BOSS_BAR_H
	var hang: float = studs_w + 1.0 if studs_w > 0.0 else 0.0
	var centre: float = roundf(root_w / 2.0)
	var lo: float = free_left + gap
	var hi: float = free_right - gap
	var top: float = BOSS_TOP_Y
	var below: bool = false
	# Centred: the bar's half-width is held by both clusters.
	var bar_w: float = floorf(minf(max_bar, minf((centre - lo) * 2.0, (hi - hang - centre) * 2.0)))
	var x: float = centre - floorf(bar_w / 2.0)
	if bar_w < min_bar or plate_w > bar_w:
		# Slide along the free band.
		bar_w = floorf(minf(max_bar, hi - lo - hang))
		x = clampf(centre - floorf(bar_w / 2.0), lo, hi - hang - bar_w)
	if bar_w < min_bar or plate_w > bar_w:
		# Under both clusters, centred, at full width.
		below = true
		bar_w = floorf(minf(max_bar, root_w - 2.0 * BOSS_SIDE_MARGIN - hang))
		x = centre - floorf(bar_w / 2.0)
		top = roundf(below_y + gap)
	return {"x": roundf(x), "top": top, "bar_w": bar_w, "plate_h": plate_h, "bar_y": bar_y,
		"bar_h": BOSS_BAR_H, "height": height, "studs_x": bar_w + 1.0, "width": bar_w + hang, "below": below}


## Top (y) for a room banner of height [param banner_h] whose usual centre
## is [param band_mid]: pushed down to clear a box ending at
## [param clear_bottom] (the boss box) by [param gap] px. Whole px.
static func banner_top(band_mid: float, banner_h: float, clear_bottom: float = -INF, gap: float = 4.0) -> float:
	var top: float = roundf(band_mid - banner_h / 2.0)
	return maxf(top, ceilf(clear_bottom + gap))


## How far (0 or less, whole px) a banner at [param home_y], [param banner_h]
## tall, must lift to end [param gap] px above a popup column whose top is
## [param column_top]; NAN when that would take it above [param min_top]
## (the top clusters), so it must give way instead.
static func banner_lift(home_y: float, banner_h: float, column_top: float, min_top: float, gap: float = 4.0) -> float:
	var lift: float = minf(0.0, floorf(column_top - gap - banner_h - home_y))
	if home_y + lift < min_top:
		return NAN
	return lift


## The HUD scale actually used for the chosen [param ui_scale] on a screen
## showing [param screen_px] screen pixels per viewport pixel: rounded (half
## up) to a whole number of screen pixels per HUD art pixel, so the pixel
## art stays square at 125% and 150% (art bible 8.1, no mixed pixel sizes).
## 100%, a fractional stretch (the web build) or a screen under 2x keep the
## chosen scale. At 1080p (3x) 125% gives 4/3 and 150% gives 5/3; at 720p
## (2x) both give 3/2; at 1440p (4x) they are exact.
static func snapped_scale(ui_scale: float, screen_px: float) -> float:
	if ui_scale <= 1.0 or screen_px < 2.0 or absf(screen_px - roundf(screen_px)) > 0.001:
		return ui_scale
	var s: float = roundf(screen_px)
	return maxf(roundf(s * ui_scale), s) / s
