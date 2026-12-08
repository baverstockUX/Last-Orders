# Icon critique, round 4 (senior art critic)

Date: 2026-12-08. Scored against `design/art/art-bible.md` 4.1 (palette), 4.3 (semantic colours), 7 (HUD
visuals, icons, the d20) and Appendix A. 8 means shippable. Earlier rounds: `icons-round1.md` to
`icons-round3.md`.

## Method

- Read every PNG in `production/qa/evidence/scorecard/round4/icons/` (27 files): both contact sheets, the
  relic, emblem, keepsake, wager-glyph, bond-pip and Travel light close-ups, the four HUD captures and their
  close-ups, the House Stakes panel and the four stakes detail crops.
- Enlarged the 12 changed relic sources (24 px and 16 px, dated 2026-12-08 00:34) from
  `assets/art/icons/relics/` to 10x and laid them beside approved relics (Tavern Tankard, Dicer's Glove,
  Cellar Lantern, Chipped Whetstone).
- Re-enlarged the code-drawn emblems, keepsakes and wager glyphs from the 1x and 4x contact sheets.

### Automated results, 12 relics (24 files)

| Check | Result |
|:-|:-|
| Palette | Pass. Master palette only, no accent ramp. |
| Colour count (8 or fewer) | Pass. 4 to 8 per file. |
| Alpha | Pass. 0 or 255 only. |
| Outer outline | Pass. Every edge pixel is Ink N1. |
| Semantic colours | Pass. The Knot is now F1/F2/F4 only (no F3, no F5/F6). The Quill's red is 4 to 6 px of F2. No L3 misuse (Cobble has 1 px of L3 inside a moss tuft). |

## Scores

Criteria: R = readability at size, S = silhouette, P = palette and colour meaning, C = consistency with the
approved set, Ch = charm. Overall is the mean of the five.

| Item | R | S | P | C | Ch | Overall | Round 3 |
|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| Apprentice's Slip | 7 | 7 | 8 | 8 | 7 | 7.4 | 7.6 |
| Berserker's Knot | 7 | 7 | 8 | 7 | 7 | 7.2 | 7.0 |
| Blood-Ink Quill | 8 | 8 | 8 | 8 | 8 | **8.0** | 7.2 |
| Brawler's Tankard | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Counting Board | 8 | 8 | 8 | 8 | 8 | **8.0** | 7.2 |
| Gilded Tooth | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Hollow Hourglass | 8 | 8 | 8 | 8 | 8 | **8.0** | 7.8 |
| Iron Kettle Helm | 8 | 8 | 8 | 8 | 8 | **8.0** | 7.8 |
| Loose Cobble | 7 | 7 | 8 | 8 | 7 | 7.4 | 7.2 |
| Moneylender's Scale | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Quake Gauntlet | 8 | 7 | 8 | 7 | 7 | 7.4 | 7.0 |
| Warden's Buckler | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Emblem: The Gambler | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Emblem: The Bruiser | 8 | 8 | 9 | 8 | 7 | **8.0** | 8.0 |
| Emblem: The Spellwright | 7 | 7 | 8 | 8 | 6 | 7.2 | 7.2 |
| Emblem: The Fumbler | 6 | 6 | 9 | 7 | 6 | 6.8 | 6.6 |
| Emblem: The Purse | 8 | 8 | 7 | 8 | 7 | 7.6 | 6.6 |
| Emblem: The Bulwark | 8 | 8 | 8 | 8 | 7 | 7.8 | 7.6 |
| HUD build badge | 9 | 8 | 8 | 9 | 8 | **8.4** | 8.4 |
| Set-rule card | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Tier-up flourish | 8 | 8 | 8 | 8 | 8 | **8.0** | 7.2 |
| Keepsake: Mara's Bar Towel | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Keepsake: Brenna's Whetstone | 7 | 7 | 8 | 8 | 7 | 7.4 | 7.2 |
| Keepsake: Ysolde's Bone Die | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Keepsake: Pip's Bent Lockpick | 8 | 8 | 8 | 8 | 7 | 7.8 | 7.0 |
| Keepsake: Tobin's Tuning Fork | 8 | 8 | 8 | 8 | 8 | **8.0** | 7.6 |
| Keepsake: Hal's Cinder Mitt | 8 | 8 | 8 | 8 | 8 | **8.0** | 7.6 |
| Bond pips | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Travel light | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| HUD keepsake locket | 9 | 8 | 8 | 9 | 8 | **8.4** | 8.4 |
| Wager: Champions | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: Boss Forms | 8 | 8 | 8 | 8 | 7 | 7.8 | 7.6 |
| Wager: Champion Escort | 7 | 7 | 7 | 8 | 7 | 7.2 | 6.6 |
| Wager: Thick Hides | 8 | 7 | 8 | 8 | 7 | 7.6 | 7.0 |
| Wager: Dear Merchants | 8 | 8 | 7 | 8 | 7 | 7.6 | 5.8 |
| Wager: Cold Hearths | 6 | 7 | 7 | 7 | 7 | 6.8 | 6.2 |
| Wager: Thin Broth | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: Lean Purses | 7 | 7 | 8 | 7 | 7 | 7.2 | 7.4 |
| Wager: Ill Omen | 8 | 7 | 8 | 8 | 7 | 7.6 | 7.0 |
| Wager: The House's Cut | 7 | 8 | 8 | 8 | 7 | 7.6 | 7.0 |

**22 of 40 items score 8 or above (round 3: 15). Mean 7.76 (round 3: 7.47).**

| Group | Items | Mean | At 8+ |
|:-|:-:|:-:|:-:|
| Relics | 12 | 7.78 | 8 |
| Build emblems | 6 | 7.57 | 2 |
| HUD badge, set-rule card, flourish | 3 | 8.13 | 3 |
| Keepsakes, pips, Travel light, locket | 9 | 7.96 | 7 |
| Wager glyphs | 10 | 7.54 | 2 |

## Overall

The best round so far. Seven items crossed the line: Quill, Counting Board, Hourglass, Kettle Helm, the
tier-up flourish, the Tuning Fork and the Cinder Mitt. The male-symbol arrow is gone from Dear Merchants,
the flourish no longer flashes Pewter, the Lockpick has lost its "+", and the Quill now sits in an inkwell
instead of reading as a knife. All relics pass the automated check.

What still holds items back:
1. **Look-alikes that survive.** Cold Hearths now reads as a tombstone or a diving helmet, and its crossed
   logs read as the failure cross (4.3). The Fumbler's numeral reads as "2" or "?". Lean Purses reads as a
   bottle or a sausage. The Knot still reads as a strip of bacon at 24 px.
2. **Colour-meaning slips.** The Purse coin and the Champion Escort star are still shaded toward Flame F4,
   so the coin reads as fire and the star as a flame.
3. **Fixes asked for in rounds 2 and 3 and still not done.** Spellwright page lines, the Slip seal, Boss
   Forms' Spark pixel, the Cobble's lifted corner, the Gauntlet's lames.

---

## Fixes (every item under 8)

### Relics

**Apprentice's Slip (7.4, down from 7.6).**
- The seal is still a blot with drips, now spread into diagonal specks at 24 px, so it reads as a spill.
  Draw the 4 x 4 disc: A2 body, A3 top-left pixel, A1 bottom-right pixel, and two 1 px ribbon tails with a
  1 px gap. At 16 px use a 3 x 3 disc and one tail.
- The torn top edge has two upward tabs at the corners that read as cat ears. Tear it lower and unevenly:
  one 1 px step down, one 2 px step down, no tabs above the paper line.

**Berserker's Knot (7.2).**
- The fuse read is gone and the Ink crossing is in. The 24 px version is still a long horizontal rope with
  even F2/F4 mottling, so it reads as bacon or a chilli.
- Make the knot 3 px taller than the rope and cut the rope length by 4 px on each side.
- Replace the mottle with 2 px diagonal F4 stripes on F2, F1 on the underside only.
- The 16 px version reads as a knot; use it as the model for the 24 px one.

**Loose Cobble (7.4).**
- The chip is gone and the coin now has an F6 pixel, but the coin sits outside the stone at the bottom right
  and still reads as a stray orange tag. The corner is not lifted.
- Lift the stone's right end 2 px (a 1 px Ink shadow wedge under it) and tuck the coin into that gap, half
  hidden, with an Ink outline and a W5 rim pixel.
- The moss tuft is fine at 24 px; at 16 px it is a 2 px dash. Give it one L3 pixel on top.

**Quake Gauntlet (7.4).**
- The ground line, the F4 crack pixel and the impact ticks are in, which helps. The fingers are still four
  vertical columns with an N7 band across them, and the wide wrist on the ground line still reads as a
  statue on a plinth.
- Draw 4 horizontal finger lames (N7 top row, N5 bottom row each), stacked, with the thumb on the side.
- Taper the wrist so it is narrower than the fist and lift the fist 1 px off the ground line, with the crack
  directly under the knuckles.

### Emblems

**The Spellwright (7.2).** Unchanged for a third round. The page lines are still short bars, so the large
version reads "E E" and the small one "BB".
- Draw single-pixel A2 lines, 3 per page, of staggered length, with 1 px gaps.
- Curve each page top down 1 px toward the spine.
- At the small size use 2 lines per page and a 1 px A1 spine gap.

**The Fumbler (6.8).** The rock is now a faceted grey shape with a numeral, which is progress, but at both
sizes the numeral reads as "2" or "?" and the outline is closer to an octagon than a point-up hexagon.
- Point the hexagon up and flatten its sides (2 vertical edges), per section 7.
- Draw a central triangle face in N6 with a 1 px wide, 5 px tall Soot "1" with a 1 px flag at the top.
- Run the Ink crack diagonally through the face and the numeral.
- At the small size keep the hexagon and the crack and drop the numeral.

**The Purse (7.6).** The coin is now round, which fixes the teardrop. It is still shaded with Flame F4 and
has no rim, so at the small size it reads as a glowing ember.
- Coin: F5 body, 1 px W5 rim on the bottom and right, F6 top-left glint, Ink outline. No F4.

**The Bulwark (7.8).** The boss is now a dome and the large version ships on its own. At the small size the
point-down shape with a C4 fill still reads as a blue gem.
- At the small size add a 1 px N5 rim and square the top corners fully; keep the boss as a 2 x 2 N6/N7
  pair so it reads as metal.

### Keepsakes

**Brenna's Whetstone (7.4).** The strap and tie tail are in. The right end has a stepped notch and the left
end is rounded, so the stone reads as a rolled scroll or a bone.
- Square both ends; a whetstone is a block.
- Bevel the top face with 1 px of N7 and put one N8 streak along the saddle dip.
- Shift the strap 2 px toward the middle so it does not read as a scroll's end cap.

**Pip's Bent Lockpick (7.8).** The "+" is gone and the round ring works. At 1x the ring plus a wavy shaft
reads as a worm or a key.
- Straighten the first half of the shaft and put the single bend near the tip.
- End in a 2-step pick tip pointing up, 1 px wider than the shaft, so it reads as a tool.

### Wager glyphs

**Boss Forms (7.8).** A gem pixel is in, but it is a single dark pixel that reads as a hole.
- Make the gem 2 x 2 Wine F1 with an F6 glint pixel, in a 1 px F5 setting, and add the Spark F6 pixel on the
  left point (asked for since round 2).

**Champion Escort (7.2).** The escorts are now two shields with points, which fixes the wings. Two problems:
- The champion star is orange on red and reads as a flame at glyph size, and it does not match the
  Champions star. Copy the Champions star exactly (F5 with an F6 centre on F1).
- The escort shields sit level with each other and touch, so the pair reads as two teeth or claws. Offset
  them 3 px left and right and 2 px down from the champion with a 1 px gap between them.

**Thick Hides (7.6).** Wider body and shorter legs, as asked. It still sits halfway between hide and beetle.
- Add 4 Ink peg pixels at the corner stubs and make the neck stub 2 px longer than any leg.
- Give the hide one W5 highlight edge along the top so it reads as leather.

**Dear Merchants (7.6).** The male symbol is gone; the coin plus vertical arrow reads as "prices up".
- The coin is shaded F4 to F5 and reads as an orange. Use the Purse coin treatment (F5, W5 rim, F6 glint).
- Raise the coin 1 px so its top aligns with the arrow's shaft, or stack 2 coins, so the arrow reads as
  belonging to the price.

**Cold Hearths (6.8).** The box is now an arch with a base, as asked, but:
- The rounded top with a C5 rim and the base reads as a gravestone or a diving helmet.
- The crossed logs are drawn as a dark "X" and read as the failure cross (4.3).
- The wisp is still a straight vertical zigzag (an antenna).
- Fix: make the arch a fireplace, wider than tall, with Ash N5 stone blocks (2 visible joints) and no
  C5 rim on the arch. Draw the logs as two horizontal N5 bars on the hearth floor, crossing only at one end.
  Put the Frost C5 on 2 to 3 pixels of cold ash, not the rim. Curve the smoke wisp and start it from the
  chimney side, not centre top.

**Lean Purses (7.2, down from 7.4).** Thin, as asked, but the narrow long body with a tied neck now reads as
a bottle with a cork or a sausage.
- Keep the body 1 px wider than round 4 and give it a sagging, wider bottom (a pear shape), so it reads
  as an empty sack.
- Add the 2 W2 crease lines.
- Keep the falling coin, but leave a 2 px gap above it and give it an Ink outline.

**Ill Omen (7.6).** Nail holes and the A2 drip are in, and the heels flare. The arms are long and parallel,
so at 1x it still reads as an arch or magnet.
- Shorten the arms by 2 px and widen the shoe 2 px at the heels (a U, not an n).
- Use N6 body and N7 top edge to match the HUD luck tokens exactly.

**The House's Cut (7.6).** The blade now stands out of the gap. The two halves are flat F5 with darker
orange segments and read as orange slices.
- Give each half a W5 rim on the outside and an Ink edge on the cut side; remove the inner segment lines.
- Add one N8 glint pixel on the blade.

---

## Ships this round

- Relics: Blood-Ink Quill, Brawler's Tankard, Counting Board, Gilded Tooth, Hollow Hourglass, Iron Kettle
  Helm, Moneylender's Scale, Warden's Buckler.
- Emblems: the Gambler and the Bruiser.
- HUD: the build badge, the set-rule card, the tier-up flourish.
- Keepsakes: Mara's Bar Towel, Ysolde's Bone Die, Tobin's Tuning Fork, Hal's Cinder Mitt.
- Bond pips, Travel light, the HUD keepsake locket.
- Wagers: Champions and Thin Broth.

Minor notes on items that ship (not blocking):
- **Brawler's Tankard.** The 2 px drip under the base is still centred and reads as a stick. Offset it.
- **Tier-up flourish.** The Candle outline flash is right. Only one frame is captured; capture the frame
  after it as well.
- **Set-rule card.** `hud_set_rule.png` still shows it mid-fight. Confirm it times out; a still cannot prove
  this.
- **Bond pips.** The empty mugs still have no Ink outline. Acceptable as the "off" state.

## Top fixes, in priority order

1. **Cold Hearths** (gravestone, failure "X") and **the Fumbler** (numeral reads "2").
2. **Flame F4 on coins and stars**: Purse coin, Dear Merchants coin, Escort star.
3. **Outstanding since round 2**: Spellwright lines, Slip seal, Boss Forms Spark, Gauntlet lames, Cobble
   corner.
4. **Shape drift**: Lean Purses (bottle), Knot (bacon), Whetstone ends, Ill Omen proportions.
