# Icon critique, round 12 (senior art critic)

Date: 2026-12-08. One item: the House Stakes wager glyph Lean Purses. Scored fresh against
`design/art/art-bible.md` 4.1, 4.3, 4.6, 7 and Appendix A. 8 means shippable. Previous: `icons-round11.md` (7.8).

## Method

- Looked at `round12/icons/stakes_panel.png` at real size first, then the 3x row, the 4x detail and
  `glyph_oak_soot_8x.png`.
- Sampled the list icon with PIL (2x, origin about x 82, y 498): it matches the `&"purse"` grid pixel for
  pixel. All on palette (Honey, Tan, Oak, Gold, Spark, Ink), binary alpha.
- Found: grid row 0 holds the ruffle peak, so no Ink can sit above it. In the capture the pixels above the
  peak (y 496) are the row's Dark oak bevel, not Ink. Every other wager keeps row 0 clear (Thick Hides only
  has its peg corners there).
- Rendered the fix below at 2x and 8x on Oak and Soot.

## Scores

| Item | Readability | Silhouette | Palette and meaning | Consistency | Charm | Overall | Round 11 |
|:-|:-|:-|:-|:-|:-|:-|:-|
| Wager: Lean Purses | 8 | 7 | 8 | 7 | 8 | 7.6 | 7.8 |

Under the bar.

## Verdict

| Point | Note |
|:-|:-|
| Works | Reads at once as a money bag in the list. The coin is the brightest thing in the row, Gold and Spark without Candle (gold, not a crit, 4.3). The Ink split at the bottom-right corner tells the story: the last coin falling out of a torn purse. Charm is earned. |
| Silhouette | The top is open: the peak has no Ink cap (outline cannot go above row 0), so the 1 px outline rule (section 7, icons) breaks at the top and the peak sits straight on the row bevel. The body is also tall for "lean": five body rows under a 3 px neck. |
| Consistency | It is the only glyph whose fill touches the top of the 12 x 12 cell, so it sits 1 px higher than its siblings in the list and is the only one without outline all round. |
| Palette | Bag base and shadow are Oak, the selected row's own colour, so there it holds by Ink alone (as Thick Hides). Acceptable. |

## Fix (exact)

Delete row 4 (`"...edddc...."`), insert an empty row 0, and narrow the new row 5 to `"..eddddc...."` so it
does not touch the tie end at (8,4). Rows 6 to 11 are unchanged. The peak gets its Ink cap, the tie stays a
joined 2 px hook, the bag gets one row squatter (leaner) and the torn corner and coin are untouched.

```
"............",
"....edc.....",
"...eddcc....",
"...eeeeee...",
"....edc.e...",
"..eddddc....",
".edddddccc..",
".edddddc1c..",
"..cccccc1...",
".........FE.",
".........EE.",
"............",
```

Rendered at 2x on the Oak row and at 8x on Oak and Soot: outline all round, every cluster 2 px or more,
coin still clear. With it I would give Silhouette 8 and Consistency 8, an overall of 8.0.
