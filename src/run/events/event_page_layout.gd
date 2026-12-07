class_name EventPageLayout
extends RefCounted
## Pure layout rules of the event page (no nodes), so they can be unit tested:
## where the text column sits beside the plate, whether the act line under
## the title shows, and how the footer's Luck horseshoes fill.
## Round 3 critics (production/qa/evidence/art/critic-events-r2-A.md, -B.md):
## the description now starts level with the plate's top in every layout
## (three or four options, outcome or not), and the act line hides while a
## roll panel is open, because the panel's top edge would cut it in half
## (round 3 decision 6: the Screens lane does not move the panel).
## [codeblock]
## var col: Rect2 = EventPageLayout.text_column(plate_rect, page_rect, 314.0, 14.0, 12.0)
## sub.visible = EventPageLayout.act_line_visible(roll_open)
## var shoes: Array[bool] = EventPageLayout.luck_slots(run.luck, cap)
## [/codeblock]


## The text column beside the plate: its left edge [param gap] px right of
## the plate, its top level with the plate's top, its right edge
## [param right_pad] px inside the page, down to [param bottom].
static func text_column(plate: Rect2, page: Rect2, bottom: float, gap: float, right_pad: float) -> Rect2:
	var x: float = plate.end.x + gap
	var y: float = plate.position.y
	var w: float = maxf(0.0, page.end.x - right_pad - x)
	var h: float = maxf(0.0, bottom - y)
	return Rect2(x, y, w, h)


## True when the act line under the title should show: never while a roll
## panel is open over the page.
static func act_line_visible(roll_open: bool) -> bool:
	return not roll_open


## One entry per Luck slot up to [param cap] (true: a filled horseshoe),
## filled slots first; luck beyond the cap or below 0 is clamped.
static func luck_slots(luck: int, cap: int) -> Array[bool]:
	var out: Array[bool] = []
	var n: int = maxi(0, cap)
	var filled: int = clampi(luck, 0, n)
	for i: int in n:
		out.append(i < filled)
	return out
