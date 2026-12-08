# Icon critique, round 13 (senior art critic)

Date: 2026-12-08. One item: the House Stakes wager glyph Lean Purses. Scored fresh against
`design/art/art-bible.md` 4.1, 4.3, 7 (icons) and Appendix A. 8 means shippable. Previous: `icons-round12.md` (7.6).

## Method

- Looked at `round13/icons/stakes_panel.png` at real size first, then the 3x list, the 4x detail and
  `glyph_oak_soot_8x.png`.
- Sampled the selected-row icon with PIL (2x, origin about x 82, y 496): matches the `&"purse"` grid pixel for
  pixel, with a full Ink outline all round, the peak now capped. Colours: Ink, Honey, Tan, Oak, Gold, Spark
  (6, under the 8 cap), all master palette, binary alpha.

## Scores

| Item | Readability | Silhouette | Palette and meaning | Consistency | Charm | Overall | Round 12 |
|:-|:-|:-|:-|:-|:-|:-|:-|
| Wager: Lean Purses | 8 | 8 | 9 | 8 | 7 | 8.0 | 7.6 |

At the bar. Ships.

## Verdict

| Point | Note |
|:-|:-|
| Readability | At real size it reads as a tied money bag with a gold coin beside it. The ruffle, Honey tie and bulb are clear. Slight risk of a bell read (flared body, bright "clapper" low right), but the tie band settles it. |
| Silhouette | Outline now closed all round; the bag sits one row lower, level with its siblings. Neck, tie hook and body are distinct masses. The coin is a detached 2 x 2, which is the point. |
| Palette and meaning | Leather on the Oak ramp, light from top left; the coin is Gold F5 with one Spark F6 glint and no Candle, so it says gold, not crit (4.3). Nothing wasted. |
| Consistency | Same 12 x 12 cell, outline weight and detail level as Thick Hides and Thin Broth. On the selected Oak row the Oak shadow holds by Ink alone, as Thick Hides does. |
| Charm | The torn corner, a 1 px Ink split at (8,7) with the coin escaping, is a good joke, but at 1x the split merges into the bottom outline and the bag still looks well fed, so most players see "purse plus coin" rather than "purse leaking its last coin". |

## Optional polish (not required to ship)

To sell "lean" and the tear at 1x, slacken the body one step: row 6 `".edddddccc.."` becomes `"..eddddccc.."`
(lose the Honey at (1,6), so the sag starts lower), and add a second falling coin glint by setting (10,8)
from `.` to `F`. Rows 0 to 5 and 7 to 11 unchanged. Render at 2x on Oak before adopting.
