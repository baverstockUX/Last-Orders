# Icon critique, round 9 (senior art critic)

Date: 2026-12-08. Scored against `design/art/art-bible.md` 4.1 (palette), 4.3 (semantic colours), 7 (HUD
visuals, icons, the d20) and Appendix A. 8 means shippable. Earlier rounds: `icons-round1.md` to
`icons-round8.md`.

## Method

- Looked at the 1x and 4x contact sheets, `before_after_round8_round9_4x.png`, the emblem close-up, the
  changed `items/` crops of both rounds side by side at 12x, the 1280 x 720 stakes panel, the stakes list
  at 2x and its glyph close-up at 4x, the two stakes detail close-ups (Lean Purses, Cold Hearths), the
  Fumbler HUD badge screenshot at real size and the badge enlarged 6x from it, and the 4x badge close-up,
  all in `production/qa/evidence/scorecard/round9/icons/`.
- **Verified the change list myself.** A pixel diff of the round 8 and round 9 1x contact sheets gives 110
  pixels in four clusters, landing only inside the Fumbler emblem (`boot`, 16 and 12), Cold Hearths and
  Lean Purses. Three items, four sprites, as `changed_items.txt` says. Nothing else moved; every other item
  keeps its round 8 score.
- Mapped every pixel of the four changed sprites in both rounds to its 4.1 palette ID with PIL: no
  off-palette pixel, binary alpha. Colours: Cold Hearths 8 plus the Soot ground, Lean Purses 7 with Ink.
  Read the `boot` source grid in `src/ui/hud/build_badge.gd` and checked where the 12 px emblem is drawn
  (only `src/run/build/dev/builds_bench.gd`, a dev bench; the HUD uses the framed 16 px).
- Scored the three changed items fresh from the pictures before rereading the claims or my round 8 notes.

## Scores

Criteria: R = readability at size, S = silhouette, P = palette and colour meaning, C = consistency with the
approved set, Ch = charm. Overall is the mean of the five. Changed this round: marked *.

| Item | R | S | P | C | Ch | Overall | Round 8 |
|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| Apprentice's Slip | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Berserker's Knot | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Blood-Ink Quill | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Brawler's Tankard | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Counting Board | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Gilded Tooth | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Hollow Hourglass | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Iron Kettle Helm | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Loose Cobble | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Moneylender's Scale | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Quake Gauntlet | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Warden's Buckler | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Emblem: The Gambler | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Emblem: The Bruiser | 8 | 8 | 9 | 8 | 7 | **8.0** | 8.0 |
| Emblem: The Spellwright | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Emblem: The Fumbler * | 8 | 8 | 9 | 8 | 7 | **8.0** | 7.8 |
| Emblem: The Purse | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Emblem: The Bulwark | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| HUD build badge | 9 | 8 | 8 | 9 | 8 | **8.4** | 8.4 |
| Set-rule card | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Tier-up flourish | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Keepsake: Mara's Bar Towel | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Keepsake: Brenna's Whetstone | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Keepsake: Ysolde's Bone Die | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Keepsake: Pip's Bent Lockpick | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Keepsake: Tobin's Tuning Fork | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Keepsake: Hal's Cinder Mitt | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Bond pips | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Travel light | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| HUD keepsake locket | 9 | 8 | 8 | 9 | 8 | **8.4** | 8.4 |
| Wager: Champions | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: Boss Forms | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: Champion Escort | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: Thick Hides | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: Dear Merchants | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: Cold Hearths * | 8 | 8 | 8 | 8 | 8 | **8.0** | 7.6 |
| Wager: Thin Broth | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: Lean Purses * | 8 | 7 | 8 | 8 | 7 | 7.6 | 7.2 |
| Wager: Ill Omen | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: The House's Cut | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |

**39 of 40 items score 8 or above (round 8: 37). Mean 8.01 (round 8: 7.99).**

| Group | Items | Mean | At 8+ |
|:-|:-:|:-:|:-:|
| Relics | 12 | 8.00 | 12 |
| Build emblems | 6 | 8.00 | 6 |
| HUD badge, set-rule card, flourish | 3 | 8.13 | 3 |
| Keepsakes, pips, Travel light, locket | 9 | 8.04 | 9 |
| Wager glyphs | 10 | 7.96 | 9 |

No criterion is below 7. One item, Lean Purses, is still under the bar.

## Overall

Two ships and one clear improvement that is not yet there.

- **Cold Hearths ships (7.6 to 8.0).** The smoke wisp is gone, and with it the television. The Bone
  mantel (source columns 1 to 10) now overhangs the stone columns (2 to 9) by 1 px each side, and the
  N4 hearth stone steps out the same way at the base, so the silhouette is a mantelpiece, not a bezel.
  The two N4 mortar pixels, at (2,6) and (9,8) in the source grid, are staggered and break the columns
  into stone. In the stakes list at real size on the Dark oak row it reads as a fireplace with a dead log
  in a black mouth. Minor, not blocking: the upper Frost pixel (source (5,5)) floats in the black mouth
  above the log, so at 4x it reads as a small blue light rather than ash; it would sit better on the
  log's top row at (5,6).
- **The Fumbler ships (7.8 to 8.0).** At 16 px the crack is now a 7 px Ink line, one step a row, from the
  upper-right facet's edge to the lower-left one, and its middle pixel takes the numeral's foot: the Soot
  "1" (4 px of Soot plus the flag) ends on the crack, so the crack does pass through the numeral as
  the bible asks. In the HUD badge at real size, and enlarged 6x from the 1280 x 720 screenshot, it reads
  as a faceted Pewter die with a 1 and a split across it, a clear echo of the GLANCE die in the tray
  below. P stays 9: N6 and N5 with an Ink crack is 4.3 to the letter. Charm stays 7: the crack runs the
  full width, so the die reads as split in two rather than cracked, and the 1 is small. The 12 px has
  its right facet (N5, columns 10 and 11) and a jagged 4 px crack and no longer reads as "no entry", but
  its crack sits flush against the N5 facet for its top two pixels, so it reads as a facet seam with a
  notch: a grey bean or a peach. It is only drawn on a dev bench, so I do not hold the item back for it.
  Note for the record: the comment in `build_badge.gd` says "5 px tall Soot 1"; the Soot is 4 px, the
  fifth pixel is the crack's Ink. That is fine visually, but the comment should say so.
- **Lean Purses is much better (7.2 to 7.6) but not there.** The owl is gone: the ruffle is solid, there
  are no Ink holes in it, and the tiers are gone. What is left is a bag on a cinched neck with a coin
  falling out, readable at real size in the list. Two faults remain. The silhouette is a cone: the
  sides are straight stairs from the neck to a flat base that is also the widest row, so at 1x it reads
  as a pile of sand as much as a sack. And the single Honey tie end at source (8,1) sticks out sideways
  from the ruffle row, which at 4x makes the top a head with a beak facing right (a sitting hen), with
  the lone Dark oak crease pixel at (6,7) as its wing or eye. A purse sags: belly wider than the base.

## Fixes (every item under 8)

Coordinates: the 12 x 12 source grid of `StakesIcons.ICONS` (column, row), before the outline is added.
(In the `items/` 4x crop, add 2 to both.)

**Lean Purses (7.6).**
- Belly over base, not a cone. Rows 5 to 8 become: row 5 columns 1 to 7, row 6 columns 0 to 8, row 7
  columns 0 to 8, row 8 columns 1 to 7 (W3 bottom row as now, with W5 at its left end). The widest rows
  are then 6 and 7 and the base corners round off, which is a sagging sack.
- Tie end: take the W5 off (8,1), so the ruffle row is columns 3 to 7 only (W5 W4 W4 W3 W3) and sits
  evenly over the 4 px cord. Hang the tie from the cord instead, down and right: W5 at (7,2) and (8,3).
  A cord end that falls reads as a cord; one that sticks out sideways reads as a beak.
- Crease: replace the single W2 at (6,7) with a 2 px W3 fold at (6,6) and (6,7). One step darker, two
  pixels long, so it is a fold, not a hole or an eye.
- Keep the falling coin exactly where it is.

## Minor notes (not blocking)

- Cold Hearths: move the floating Frost pixel from (5,5) to the log's top row at (5,6).
- The Fumbler 12 px (crop grid of `items/boot_12_4x.png` divided by 4): move the crack 1 px left, off the
  facet seam, so N6 shows between it and the N5 facet: (8,5), (8,6), (7,7), (7,8). Fix the
  `build_badge.gd` comment on the numeral's height.
- Still open from round 8: the Whetstone saddle streak, the Spellwright 2 px page line, the Tankard drip,
  the second flourish frame, the set-rule time-out capture, the Ill Omen drip, the Escort F3 pixel (9
  colours), the House's Cut handle reading as a stalk.

## Ships this round

- Relics: all twelve.
- Emblems: all six (the Fumbler new).
- HUD: the build badge, the set-rule card, the tier-up flourish.
- Keepsakes: all six, the bond pips, Travel light, the HUD keepsake locket.
- Wagers: all but Lean Purses (Cold Hearths new).

## Top fix

1. **Lean Purses**: belly wider than the base, tie end hanging from the cord instead of sticking out of
   the ruffle, and a 2 px W3 fold for the crease.
