# Icon critique, round 11 (senior art critic)

Date: 2026-12-08. One item: the House Stakes wager glyph Lean Purses. Scored fresh against
`design/art/art-bible.md` 4.1, 4.3, 4.6, 7 and Appendix A. 8 means shippable. Previous: `icons-round10.md` (7.6).

## Method

- Looked at `round11/icons/stakes_panel.png` (1280 x 720 game capture) at real size first, then the list
  row at 3x, the detail close-up at 4x and `glyph_oak_soot_8x.png`.
- Sampled the capture with PIL: the list icon (2x) and the detail icon (4x) match the `&"purse"` grid in
  `src/meta/stakes/stakes_icons.gd` pixel for pixel. All pixels on palette (Honey W5, Tan W4, Oak W3,
  Gold F5, Spark F6, Ink N1 outline); binary alpha. The selected list row is Oak `#85502F`, the same as
  the bag's base and shadow, so there the bag is held by its Ink outline alone (true of Thick Hides too).
- Rendered the grid and a candidate fix at 2x and 8x on Oak and Soot to check the fix below.

## Scores

R = readability at size, S = silhouette, P = palette and colour meaning, C = consistency with the other
wagers, Ch = charm. Overall is the mean.

| Item | R | S | P | C | Ch | Overall | Round 10 |
|:-|:-|:-|:-|:-|:-|:-|:-|
| Wager: Lean Purses | 8 | 8 | 8 | 8 | 7 | 7.8 | 7.6 |

Still under the bar, by a little.

## Verdict

The round 10 rows land. The sack is now symmetrical (flanks 4, 3, 2, 1 and 6, 7, 8, 9 about column 5), the
neck cinches to 3 px under a Honey cord, and the tie is a joined 2 px hook. At real size in the list it
reads at once as a money bag with a gold coin, and the coin is the brightest thing in the row, which is
right for a wager about gold. Palette meaning holds: one leather ramp, Gold and Spark without Candle, so
gold and not a crit (4.3). It sits well beside Thick Hides and Dear Merchants.

What keeps it under 8:

- **Charm: it is not lean.** The bag is plump and whole; the coin just sits at its corner, outlines fused,
  so nothing says "gold is leaking away". It is a generic money bag, not this wager.
- **Underlit pixel.** Honey at source (2,8) is a highlight on the underside, against the top key light (4.6).
- **Striped shadow.** Row 6 to 7, columns 7, 8, 9 read Oak, Tan, Oak: a 1 px Tan stripe that looks like
  banding at 4x and vanishes at 1x.

## Fix (exact)

Rows 0 to 5 and the coin (rows 9 to 11) stay. Change three cells and recolour two:

- (8,6) Tan d to Oak c, and (2,8) Honey e to Oak c.
- (8,7) Tan d to Ink 1, and (8,8) Oak c to Ink 1: a split in the seam at the bag's bottom-right corner,
  pointing straight at the coin, so the coin reads as falling out of a torn purse.

```
"....edc.....",
"...eddcc....",
"...eeeeee...",
"....edc.e...",
"...edddc....",
"..edddddc...",
".edddddccc..",
".edddddc1c..",
"..cccccc1...",
".........FE.",
".........EE.",
"............",
```

I rendered this at 2x on the Oak row and at 8x on Oak and Soot: the torn corner reads at real size, the
shadow side is one clean Oak mass and every cluster is 2 px or more. With it I would give Ch 8 and an
overall of 8.0.
