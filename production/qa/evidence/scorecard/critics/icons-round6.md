# Icon critique, round 6 (senior art critic)

Date: 2026-12-08. Scored against `design/art/art-bible.md` 4.1 (palette), 4.3 (semantic colours), 7 (HUD
visuals, icons, the d20) and Appendix A. 8 means shippable. Earlier rounds: `icons-round1.md` to
`icons-round5.md`.

## Method

- Read the 1x and 4x contact sheets, `before_after_round5_round6_3x.png`, the relic, emblem, keepsake and
  wager close-ups, the `items/` crops of every changed item (enlarged a further 3x), the Whetstone bond
  close-up, the stakes list (2x and 4x glyph close-up), the Cold Hearths, Dear Merchants and Elite Escort
  detail crops and the Fumbler HUD badge close-up in `production/qa/evidence/scorecard/round6/icons/`.
- Enlarged the four changed relic sources (Slip, Knot, Cobble, Gauntlet; 24 px and 16 px) from
  `assets/art/icons/relics/` to 12x and 14x over Soot, next to the approved Iron Knuckles, Steady Grip,
  Dicer's Glove, Chipped Whetstone, Tavern Tankard and Cellar Lantern.
- `changed_items.txt` lists 19 changed sprites (13 items). Items not on it are pixel-identical to round 5
  and keep their round 5 scores; I re-checked them on the new sheets and found no regressions.
- `relic_icons_check.txt`: all 12 relics at both sizes have 0 off-palette pixels, 0 partial alpha, 0
  non-Ink edges and at most 8 colours. This closes the round 5 note that the changed relics were unchecked.

## Scores

Criteria: R = readability at size, S = silhouette, P = palette and colour meaning, C = consistency with the
approved set, Ch = charm. Overall is the mean of the five. Changed this round: marked *.

| Item | R | S | P | C | Ch | Overall | Round 5 |
|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| Apprentice's Slip * | 8 | 8 | 8 | 8 | 8 | **8.0** | 7.8 |
| Berserker's Knot * | 7 | 8 | 8 | 8 | 8 | 7.8 | 7.6 |
| Blood-Ink Quill | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Brawler's Tankard | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Counting Board | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Gilded Tooth | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Hollow Hourglass | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Iron Kettle Helm | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Loose Cobble * | 8 | 7 | 8 | 8 | 8 | 7.8 | 7.4 |
| Moneylender's Scale | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Quake Gauntlet * | 7 | 6 | 8 | 7 | 7 | 7.0 | 7.6 |
| Warden's Buckler | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Emblem: The Gambler | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Emblem: The Bruiser | 8 | 8 | 9 | 8 | 7 | **8.0** | 8.0 |
| Emblem: The Spellwright * | 8 | 8 | 8 | 8 | 8 | **8.0** | 7.8 |
| Emblem: The Fumbler * | 7 | 6 | 9 | 7 | 7 | 7.2 | 7.2 |
| Emblem: The Purse | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Emblem: The Bulwark | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| HUD build badge | 9 | 8 | 8 | 9 | 8 | **8.4** | 8.4 |
| Set-rule card | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Tier-up flourish | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Keepsake: Mara's Bar Towel | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Keepsake: Brenna's Whetstone * | 8 | 8 | 8 | 8 | 8 | **8.0** | 7.8 |
| Keepsake: Ysolde's Bone Die | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Keepsake: Pip's Bent Lockpick | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Keepsake: Tobin's Tuning Fork | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Keepsake: Hal's Cinder Mitt | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Bond pips | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Travel light | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| HUD keepsake locket | 9 | 8 | 8 | 9 | 8 | **8.4** | 8.4 |
| Wager: Champions | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: Boss Forms | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: Champion Escort * | 7 | 7 | 8 | 8 | 8 | 7.6 | 7.4 |
| Wager: Thick Hides * | 7 | 8 | 8 | 8 | 8 | 7.8 | 7.6 |
| Wager: Dear Merchants * | 8 | 8 | 8 | 8 | 8 | **8.0** | 7.8 |
| Wager: Cold Hearths * | 8 | 8 | 8 | 8 | 7 | 7.8 | 7.6 |
| Wager: Thin Broth | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: Lean Purses * | 7 | 7 | 8 | 8 | 7 | 7.4 | 7.2 |
| Wager: Ill Omen | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: The House's Cut * | 8 | 7 | 8 | 8 | 8 | 7.8 | 7.4 |

**31 of 40 items score 8 or above (round 5: 27). Mean 7.93 (round 5: 7.88).**

| Group | Items | Mean | At 8+ |
|:-|:-:|:-:|:-:|
| Relics | 12 | 7.88 | 9 |
| Build emblems | 6 | 7.87 | 5 |
| HUD badge, set-rule card, flourish | 3 | 8.13 | 3 |
| Keepsakes, pips, Travel light, locket | 9 | 8.04 | 9 |
| Wager glyphs | 10 | 7.84 | 5 |

No criterion is below 6. Two items sit at the floor on silhouette: the Fumbler (fifth round) and the
Quake Gauntlet (new this round).

## Overall

A good, tidy round. Four items now ship: the Apprentice's Slip, the Spellwright, Brenna's Whetstone and
Dear Merchants. The Cobble, House's Cut, Thick Hides and Cold Hearths lost their look-alikes and are one
small step from shipping. Every changed relic passes the automated palette check.

Two things hold the set back:
1. **The Quake Gauntlet regressed.** The forearm is gone, as asked, but the redraw went too far: a domed,
   horizontally striped body with a knob on the left now reads as a beehive, a pill bug or a lantern,
   not a fist. It is the only score that went down.
2. **The Fumbler did not get the redraw.** It changed by a few pixels. It is still a lumpy grey rock, not
   the point-up hexagon of section 7. This is the fifth round asking.

Brown-on-oak contrast in the stakes list (Thick Hides, Lean Purses) is still the main weakness of the
wager glyphs.

---

## Fixes (every item under 8)

### Relics

**Berserker's Knot (7.8).** At 24 px the loop is now closed and the stripes are regular: that size ships.
The 16 px version was not changed and is still a red smudge with an F4 dot in it.
- Redraw the 16 px from the new 24 px: one closed loop on top with an Ink crossing, two short rope ends,
  2 or 3 F4 diagonals. Drop the stray F4 pixels at the far left and right ends.

**Loose Cobble (7.8).** The domed top, shorter stone and coin rim are in. It reads as a stone now. Placed
next to the Kettle Helm on the relic row, the flat wide base and dome read as a hat brim and crown.
- Break the base line: lift the left end 1 px and make the bottom edge irregular (one 1 px step), so
  there is no straight brim.
- Add one Ink crack or a darker N4 facet on the dome's right side, so it reads as stone, not felt.

**Quake Gauntlet (7.0, down from 7.6).** The forearm is gone and the plinth is thinner, but the fist now
has no structure. Five full-width grey stripes on a rounded body read as a beehive or a pill bug, and the
grey knob on the left reads as a nose or a handle.
- Draw the fist side-on and knuckles down: 4 finger segments as vertical lobes along the bottom edge
  (each 2 to 3 px wide, Ink between them), not horizontal stripes across the whole body.
- Put the thumb across the front of the fingers as a 2 x 3 N7 block with an Ink edge, not a knob on the
  side.
- Bring back a short cuff: 3 px tall, straight up from the top, one lame line, narrower than the fist.
  Use Iron Knuckles and Dicer's Glove as the reference for how the set draws a hand.
- Keep the thin plinth and the crack under the knuckles.

### Emblems

**The Fumbler (7.2).** A few pixels moved; the outline is still a rock with a bump on top and, at the
small size and in the HUD badge, still a grey pebble.
- Redraw it from the bible's d20 (section 7): a point-up hexagon with 2 vertical sides, a central N6
  triangle face and facets in N5, N6, N7.
- A "1" in Soot, 1 px wide and 5 px tall with a 1 px flag, with the Ink crack running through it
  corner to corner.
- At the small size: hexagon outline, one facet line and the crack only.
- The Gambler is a d6 and Ysolde's die is a d6; the Fumbler must be the set's one d20 so it is not a
  third die cube or a rock.

### Wager glyphs

**Champion Escort (7.6).** The escorts are now beside the banner instead of under it. They are grey
wedges with no top edge, so at list size they read as wings or claws (a bat or a demon crest).
- Draw them as heater shields: flat top with a 1 px N7 edge, sides that taper to a point, 4 x 5 px.
- Leave 1 px of Ink between each shield and the banner, so three objects read, not one creature.

**Thick Hides (7.8).** The turtle is gone: it is now an irregular, stretched hide on cords. On the oak
list row brown on brown loses it.
- Add a W5 rim along the top-left edges and a full 1 px Ink outline, as asked for Lean Purses.
- Make the 4 peg pixels Ink or N6 so the stretching frame reads on oak.
- The X-shaped outline is near the failure cross of 4.3. Fill the hide's middle so the shape reads as a
  hide first (wider body, shorter corners).

**Cold Hearths (7.8).** Ink outline, N7 mantel, stone columns and an attached smoke wisp are all in. Two
C5 pixels under a dark log read as two blue eyes, so the hearth reads as a face or a stove.
- Break the ash into 3 C5 pixels at different heights, not 2 matched blocks side by side.
- Draw the log as a long W2 shape across the opening, not a dark centred lump.

**Lean Purses (7.4).** The tie splays and the coin has an outline. The dark spots on the sack make it read
as a cookie or a potato, and the sack is still brown on the brown oak row.
- Remove the dark spots. Use one W2 fold line and one W5 highlight.
- Add the W5 rim on the left and top edges and an Ink outline all round.
- Give the sack 1 px of sag at each bottom corner so it looks empty, not full.

**The House's Cut (7.8).** The halves are apart and the blade is diagonal with a handle. It reads as a cut
coin. The halves are tall ovals, so at 1x they read as two beans or orange peppers.
- Make the halves round, coin width (a D shape with a straight Ink cut edge), and lower them so their
  centres sit on one line.
- Give each half one F6 glint at the top-left.

---

## Ships this round

- Relics: Apprentice's Slip (new), Blood-Ink Quill, Brawler's Tankard, Counting Board, Gilded Tooth,
  Hollow Hourglass, Iron Kettle Helm, Moneylender's Scale, Warden's Buckler.
- Emblems: the Gambler, the Bruiser, the Spellwright (new), the Purse, the Bulwark.
- HUD: the build badge, the set-rule card, the tier-up flourish.
- Keepsakes: all six (Brenna's Whetstone new), the bond pips, Travel light, the HUD keepsake locket.
- Wagers: Champions, Boss Forms, Dear Merchants (new), Thin Broth, Ill Omen.

Minor notes on items that ship (not blocking):
- **Brenna's Whetstone.** The N8 saddle streak is still at the right end, not in the middle of the top
  face. Move it when convenient.
- **Spellwright.** At the large size the page lines are still 2 px at the left page's top line. Make all
  lines 1 px.
- **Round 5 notes still open:** the Tankard drip, the second flourish frame, the set-rule time-out
  capture, the Ill Omen drip.

## Top fixes, in priority order

1. **The Fumbler**: redraw from the bible's d20 hexagon (asked for five rounds).
2. **The Quake Gauntlet**: knuckle-down fist with vertical finger lobes, a front thumb and a short cuff.
3. **Oak list contrast**: Ink outlines and W5 rims on Thick Hides and Lean Purses.
4. **Small finishes**: Knot 16 px, Cobble base line, Escort shield tops, Cold Hearths ash, House's Cut
   coin halves.
