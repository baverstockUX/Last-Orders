class_name RowWindow
extends RefCounted
## Whole-row scrolling for a list of equal rows in a scroll view (settings,
## polish round 3): the view is sized to a whole number of rows, the scroll
## offset is always a whole number of rows, and moving focus scrolls just
## far enough to show the focused row. No row is ever cut in half at the top
## or bottom, and a padding band above and below the rows leaves room for
## the focus ring, which reaches past a row's edge. Pure and static.
## [codeblock]
## var rows: int = RowWindow.rows_fit(view_h, pitch, sep, pad)
## scroll.size.y = RowWindow.window_height(rows, pitch, sep, pad)
## first = RowWindow.first_for(focused_index, first, rows, count)
## scroll.scroll_vertical = first * pitch
## [/codeblock]
## [param pitch] is a row's height plus the gap between rows ([param sep]);
## [param pad] is the padding above the first row and below the last. Keep
## [param pad] equal to [param sep]: the band at each edge of the view is
## then exactly one gap, whatever row is first, so no sliver of a hidden row
## shows.


## How many whole rows fit in a view [param view_h] px tall (at least 1).
static func rows_fit(view_h: float, pitch: float, sep: float, pad: float) -> int:
	if pitch <= 0.0:
		return 1
	return maxi(1, floori((view_h - pad * 2.0 + sep) / pitch))


## Height of a view showing exactly [param rows] rows with their padding.
static func window_height(rows: int, pitch: float, sep: float, pad: float) -> float:
	return float(maxi(rows, 1)) * pitch - sep + pad * 2.0


## The first visible row after focus moves to row [param index], when rows
## [param first] to [param first] + [param rows] - 1 of [param count] were
## showing: unchanged when [param index] is already in view, else the
## smallest move that shows it, never past the end of the list.
static func first_for(index: int, first: int, rows: int, count: int) -> int:
	var f: int = first
	if index < f:
		f = index
	elif index >= f + rows:
		f = index - rows + 1
	return clampi(f, 0, maxi(0, count - rows))


## A scroll offset [param offset] moved to a whole row: down to the row at
## or above it when [param down] is false, up to the next row when true.
static func snap(offset: float, pitch: float, down: bool) -> int:
	if pitch <= 0.0:
		return roundi(offset)
	var rows: float = offset / pitch
	var whole: int = ceili(rows - 0.001) if down else floori(rows + 0.001)
	return maxi(0, whole) * roundi(pitch)
