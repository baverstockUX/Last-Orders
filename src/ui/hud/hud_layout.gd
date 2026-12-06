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
## Height of the boss bar (the kit's bar frame).
const BOSS_BAR_H: float = 10.0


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


## Tops (y) of the act line and the wave line at the top centre, for labels
## of line height [param line_h] and glyph size [param font_px]. When
## [param crowded], they sit under the left cluster instead, from
## [param below_y].
static func centre_lines(font_px: int, line_h: float, crowded: bool, below_y: float) -> PackedFloat32Array:
	var pitch: int = row_pitch(font_px)
	var first: float = below_y + 4.0 if crowded else centred_y(FIRST_ROW_Y, line_h)
	return PackedFloat32Array([first, first + pitch])


## Boss box geometry for a root of height [param root_h], a name line of
## [param name_h] and [param reserve] px kept clear under it (the key hint
## strip): the name sits on the kit's oak tag ([code]plate_h[/code] tall)
## over a [constant BOSS_BAR_H] px bar. Returns {"top", "plate_h", "bar_y",
## "bar_h", "height"}, whole px, relative to the box except "top".
static func boss_box(root_h: float, name_h: float, reserve: float = 8.0) -> Dictionary:
	var plate_h: float = ceilf(name_h) + 4.0
	var bar_y: float = plate_h + 1.0
	var height: float = bar_y + BOSS_BAR_H
	return {"top": floorf(root_h - maxf(reserve, 0.0) - height), "plate_h": plate_h, "bar_y": bar_y,
		"bar_h": BOSS_BAR_H, "height": height}


## Viewport px to keep clear along the bottom for the key hint strip
## ([KeyHintBar]): its [param bottom_px] margin, its row (the taller of a
## [param word_px] word plus 6 and a [param glyph_px] pad glyph) and
## [param gap] px of air. 0 when the strip is [param shown] false.
static func key_strip_reserve(shown: bool, word_px: int, glyph_px: int, bottom_px: float, gap: float = 2.0) -> float:
	if not shown:
		return 0.0
	return bottom_px + maxf(float(word_px) + 6.0, float(glyph_px)) + gap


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
