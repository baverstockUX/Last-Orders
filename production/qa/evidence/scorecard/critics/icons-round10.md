# Icon critique, round 10 (senior art critic)

Date: 2026-12-08. One item: the House Stakes wager glyph Lean Purses. Scored against
`design/art/art-bible.md` 4.1, 4.3, 7 and Appendix A. 8 means shippable. Previous: `icons-round9.md` (7.6).

## Method

- Looked at `round10/icons/stakes_panel.png` (1280 x 720 game capture) at real size first, then the list
  row at 3x, the detail close-up at 4x and `before_after_round9_round10_8x.png` and `_1x.png`.
- Sampled the capture with PIL: the list icon and the detail icon match the `&"purse"` source grid in
  `src/meta/stakes/stakes_icons.gd` pixel for pixel. Every pixel is on palette (Oak W3, Tan W4, Honey W5,
  Gold F5, Spark F6, Ink N1 outline); binary alpha.
- Checked the rows against my round 9 fix: they are applied exactly, then shifted 1 px right as
  `changed_items.txt` says. The shift is harmless; the faults below are in my round 9 rows themselves.

## Scores

R = readability at size, S = silhouette, P = palette and colour meaning, C = consistency with the other
wagers, Ch = charm. Overall is the mean.

| Item | R | S | P | C | Ch | Overall | Round 9 |
|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| Wager: Lean Purses | 8 | 7 | 8 | 8 | 7 | 7.6 | 7.6 |

Still under the bar.

## Verdict

The cone is gone. The belly is now wider than the base, so in the list at real size it reads as a sack
with a coin dropping out. Now two new faults, both from my own round 9 rows:

- **It leans left.** The neck and ruffle are centred on column 6 but the belly is centred on column 5.
  The left flank steps out 3 px in a long stair (columns 4, 3, 2, 1) while the right flank is almost
  straight (8, 8, 9). At 4x and 8x the bag reads as a slumped bell or a boot heel, not a sagging purse.
- **The tie is a 1 px orphan.** Honey at source (9,3) touches the cord only at a corner, so the outline
  puts Ink between them and it floats as a single-pixel nub. That breaks Appendix A criterion 5
  (clusters of 2 px or more) and reads as a boot pull tab.

Palette is right: a three-tone leather ramp, a Gold and Spark coin that means gold (4.1) without the
Candle that would make it a crit (4.3). Consistency is fine: filled silhouette, 2 to 3 tones of one
material, Ink outline, like its siblings. Minor, not blocking: the coin's outline now joins the bag's at
the bottom-right corner.

## Fix (exact)

Source grid, 12 x 12, before the outline. Rows 5 to 11 stay as now. Rows 0 to 4 move 1 px left so the
neck sits over the belly's centre (column 5), the neck cinches to 3 px, and the tie becomes a 2 px hook
joined to the cord at (8,2) and hanging to (8,3):

```
"....edc.....",
"...eddcc....",
"...eeeeee...",
"....edc.e...",
"...edddc....",
"..edddddc...",
".edddddcdc..",
".edddddcdc..",
"..ecccccc...",
".........FE.",
".........EE.",
"............",
```

Both flanks then step 4, 3, 2, 1 and 6, 7, 8, 9: a symmetrical sack whose fold (column 7) sits on its
shadow side. I rendered this with the Ink outline at 12x beside the current one: it reads as a purse,
not a boot. Keep the coin where it is.
