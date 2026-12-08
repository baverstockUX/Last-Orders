# Icon critique, round 7 (senior art critic)

Date: 2026-12-08. Scored against `design/art/art-bible.md` 4.1 (palette), 4.3 (semantic colours), 7 (HUD
visuals, icons, the d20) and Appendix A. 8 means shippable. Earlier rounds: `icons-round1.md` to
`icons-round6.md`.

## Method

- Looked at the 1x and 4x contact sheets, `before_after_round6_round7_3x.png`, the relic, emblem and wager
  close-ups, the `items/` crops of every changed item (enlarged a further 3x and 4x), the stakes panel, the
  stakes list glyph close-up (4x), the five stakes detail crops and the Fumbler HUD badge close-up in
  `production/qa/evidence/scorecard/round7/icons/`.
- **Verified the change list myself.** A pixel diff of the round 6 and round 7 1x contact sheets changes
  only: Loose Cobble (24 and 16), Quake Gauntlet (24 and 16), Berserker's Knot (16 only), the Fumbler
  emblem (`boot`, both sizes) and five wager glyphs (Champion Escort, Thick Hides, Cold Hearths, Lean
  Purses, The House's Cut). Nine items, as `changed_items.txt` says. Every other item is pixel-identical
  and keeps its round 6 score.
- Sampled every changed sprite pixel by pixel with PIL and mapped each pixel to its 4.1 palette ID. The
  wager glyphs were also sampled as drawn on the oak list rows. `relic_icons_check.txt`: all 12 relics at
  both sizes still pass (0 off-palette, 0 partial alpha, 0 non-Ink edges, at most 8 colours).
- Judged at real size (1x sheet, 1280 x 720 stakes panel, HUD badge) as well as zoomed.

## Scores

Criteria: R = readability at size, S = silhouette, P = palette and colour meaning, C = consistency with the
approved set, Ch = charm. Overall is the mean of the five. Changed this round: marked *.

| Item | R | S | P | C | Ch | Overall | Round 6 |
|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| Apprentice's Slip | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Berserker's Knot * | 8 | 8 | 8 | 8 | 8 | **8.0** | 7.8 |
| Blood-Ink Quill | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Brawler's Tankard | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Counting Board | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Gilded Tooth | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Hollow Hourglass | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Iron Kettle Helm | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Loose Cobble * | 8 | 7 | 8 | 8 | 8 | 7.8 | 7.8 |
| Moneylender's Scale | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Quake Gauntlet * | 7 | 8 | 8 | 8 | 8 | 7.8 | 7.0 |
| Warden's Buckler | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Emblem: The Gambler | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Emblem: The Bruiser | 8 | 8 | 9 | 8 | 7 | **8.0** | 8.0 |
| Emblem: The Spellwright | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Emblem: The Fumbler * | 7 | 7 | 9 | 7 | 7 | 7.4 | 7.2 |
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
| Wager: Champion Escort * | 8 | 8 | 8 | 7 | 8 | 7.8 | 7.6 |
| Wager: Thick Hides * | 8 | 8 | 8 | 8 | 8 | **8.0** | 7.8 |
| Wager: Dear Merchants | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: Cold Hearths * | 7 | 8 | 8 | 8 | 7 | 7.6 | 7.8 |
| Wager: Thin Broth | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: Lean Purses * | 8 | 7 | 8 | 8 | 8 | 7.8 | 7.4 |
| Wager: Ill Omen | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: The House's Cut * | 8 | 8 | 8 | 7 | 8 | 7.8 | 7.8 |

**33 of 40 items score 8 or above (round 6: 31). Mean 7.97 (round 6: 7.93).**

| Group | Items | Mean | At 8+ |
|:-|:-:|:-:|:-:|
| Relics | 12 | 7.97 | 10 |
| Build emblems | 6 | 7.90 | 5 |
| HUD badge, set-rule card, flourish | 3 | 8.13 | 3 |
| Keepsakes, pips, Travel light, locket | 9 | 8.04 | 9 |
| Wager glyphs | 10 | 7.90 | 6 |

No criterion is below 7. The two floor scores of round 6 (Fumbler and Gauntlet silhouette at 6) are gone.

## Overall

A real step forward on the two worst items and two clean finishes.

- **Berserker's Knot ships.** The 16 px is now a closed loop with an Ink hole, an Ink crossing and two rope
  ends with F4 diagonals; the stray F4 end pixels are gone. At 1x it reads as a knotted red cord.
- **Thick Hides ships.** Full Ink outline, W5 rim top-left, Ink pegs with N6 tips and a fuller body. On the
  oak row it now separates from the wood.
- **Quake Gauntlet recovered (7.0 to 7.8).** The 24 px is a good armoured fist: narrow two-band cuff, domed
  back of hand, N4 knuckle line, thumb bar across the front, four finger lobes down, plinth and shock
  ticks. The 16 px does not hold up at 1x.
- **The Fumbler is better but still not the d20.** The outline is finally a symmetric point-up hexagon with
  vertical sides. Inside, the full-width Umbra band and the 2 px stepped crack make it read as a spinning
  top or a cut gem, and the Soot "1" is invisible.
- **Cold Hearths went down (7.8 to 7.6).** The round 6 fix was done to the letter and made a new misread:
  three C5 pixels on a diagonal over an N4 fill is the pixel-art shorthand for glass glare, so the hearth
  now reads as a small stove door or an old television.

## Fixes (every item under 8)

Coordinates are (column, row) in the sprite's own grid, 0-based from the top-left of the sprite canvas.

### Relics

**Loose Cobble (7.8).** The base step and the dome are in; the hat reading is gone. A new one replaced it:
on the 16 px the lone Ink pixel above the coin (the "crack") sits like an eye, and the F5/W5 coin pokes
out of the right side at mid-height like a beak, so the stone reads as a sleeping pigeon. The 24 px has
the same eye-over-beak pairing, and it shows in the HUD relic slot.
- 16 px: delete the isolated Ink pixel above the coin. Draw the crack instead as a 2 px N4 diagonal on the
  dome's top-right (from the N7 highlight down-right), touching the outline.
- Move the coin out of the stone's flank: show it as a 3 x 2 F5 disc with one F6 glint under the bottom
  edge of the stone, half hidden, so it reads as a coin under a cobble. Same change at 24 px (4 x 2 disc).

**Quake Gauntlet (7.8).** The 24 px is shippable. The 16 px at 1x is a grey grille: the four finger columns
are separated by full-height Ink and the cuff is two flat stripes, so it reads as a barred visor.
- 16 px: three finger lobes, not four, each 2 px wide with an N7 top pixel and a rounded Ink end; the
  Ink between them only 2 px tall, not the full height of the fingers.
- 16 px: cuff as one band (N7 top row, N5 under it), not two stripes, so it cannot be read as a helm.
- 24 px, minor: the fingertip row ends in single N5 pixels with Ink either side (ragged tips). Give each
  finger a 2 px rounded tip.

### Emblems

**The Fumbler (7.4).** Point-up hexagon with vertical sides: done. The face is not.
- Remove the full-width N3 band (row 12 of the 16 px crop, row 9 of the 12 px). It cuts the die into a
  top and a waist. Replace it with two lower facets meeting at the bottom vertex: N5 on the left, N4 on
  the right.
- Central face: an upward N6 triangle, apex on the top vertex, base 6 px wide one row above the lower
  facets. Upper-left facet N7, upper-right facet N5, as the bible's three-tone d20.
- The Soot "1" (column 10) sits beside Ink crack pixels and vanishes. Put it in the middle of the N6 face,
  1 px wide and 5 px tall with a 1 px flag on top-left, Soot on N6 only.
- Crack: one Ink pixel per step (it is now 2 px pairs, which read as a heavy zigzag), running corner to
  corner through the numeral with a single pixel of overlap.
- 12 px: hexagon outline, one N7 facet line from the top vertex down-left, the crack. No band.
- Check the HUD badge afterwards: there it still reads as a grey rock with a "K" on it.

### Wager glyphs

**Champion Escort (7.8).** Shields now have flat N7 tops, gold bosses and an Ink gap from the banner, so
three objects read. But the shields fill the glyph's full 12 px width and have no Ink on their outer
sides: sampled on the oak row, N7, N6 and N6 at column 1 (and N7, N5, N5 at column 12) sit straight on
W2 oak. Every approved wager glyph keeps a 1 px Ink outline inside the 12 px cell.
- Narrow each shield to 3 px of fill plus Ink: Ink at columns 1 and 12, fill at 2 to 4 and 9 to 11.
- Taper the bottom to a 1 px point (row 14) so they read as heater shields, not grey bowls.

**Cold Hearths (7.6).** See Overall: it now reads as glass.
- Fill the opening with N1 and N2 (a cold black mouth), not N4.
- Move the log to the bottom of the opening, directly on the hearth stone: 6 px of W2 with a W3 top edge.
  It now hangs under the lintel like a shelf.
- Put the ash as 2 or 3 C5 pixels on and beside the log, not in a diagonal line in mid-air.
- Round the top corners of the opening by 1 px so it reads as an arch (section 7: "a flame in an arch").

**Lean Purses (7.8).** Spots gone, fold line and W5 rim in, full Ink outline, separates from oak. Two
silhouette problems at list size: the tie ends at rows 4 and 5 stick out sideways like ears, and the two
W3 bottom-corner sags read as feet.
- Tie ends point up and out at 45 degrees, 1 px each, inside the silhouette width of the neck plus 1.
- Drop the corner sags. Show emptiness by pinching both sides in 1 px at mid-height and letting the top
  third fold over (one W2 line), with a flat bottom.

**The House's Cut (7.8).** Halves are now D-shaped, coin-proportioned, on one centre line, each with an F6
glint: done. Like the Escort, the halves touch the 12 px cell edges with W5 and have no outer Ink;
sampled on the oak row, W5 sits straight on W2 at columns 1 and 12.
- Narrow each half by 1 px (W5 rim plus 2 px F5) and add a 1 px Ink outline on the outer curve, columns 1
  and 12.

---

## Ships this round

- Relics: Apprentice's Slip, Berserker's Knot (new), Blood-Ink Quill, Brawler's Tankard, Counting Board,
  Gilded Tooth, Hollow Hourglass, Iron Kettle Helm, Moneylender's Scale, Warden's Buckler.
- Emblems: the Gambler, the Bruiser, the Spellwright, the Purse, the Bulwark.
- HUD: the build badge, the set-rule card, the tier-up flourish.
- Keepsakes: all six, the bond pips, Travel light, the HUD keepsake locket.
- Wagers: Champions, Boss Forms, Thick Hides (new), Dear Merchants, Thin Broth, Ill Omen.

Minor notes still open from round 6 (not blocking): the Whetstone saddle streak, the Spellwright 2 px page
line, the Tankard drip, the second flourish frame, the set-rule time-out capture, the Ill Omen drip.

## Top fixes, in priority order

1. **The Fumbler**: remove the Umbra waist band, add the N6 central face with a visible Soot "1", 1 px crack.
2. **Cold Hearths**: dark opening, log on the hearth floor, scattered ash (undo the glass-glare reading).
3. **Outer Ink on Escort and House's Cut**: both touch the cell edge with no outline on the oak row.
4. **Small finishes**: Gauntlet 16 px fingers and cuff, Cobble eye and beak, Lean Purses ears and feet.
