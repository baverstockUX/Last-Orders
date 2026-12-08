# Icon critique, round 3 (senior art critic)

Date: 2026-12-08. Scored against `design/art/art-bible.md` 4.1 (palette), 4.3 (semantic colours), 7 (HUD
visuals, icons, the d20) and Appendix A. 8 means shippable. Earlier rounds: `icons-round1.md`,
`icons-round2.md`.

## Method

- Read every PNG in `production/qa/evidence/scorecard/round3/icons/` (24 files), including the round 2
  comparison sheet.
- Enlarged the 24 relic sources (24 px and 16 px) from `assets/art/icons/relics/` to 10x and laid them
  beside approved relics (Tavern Tankard, Dicer's Glove, Cellar Lantern, Leaky Coin Purse, Gnawed Crown,
  Iron Knuckles, Chipped Whetstone).
- Checked the relics by script: palette, colour count, alpha, edge pixels, F3 and L3 share.
- Emblems, keepsakes, pips and wager glyphs are drawn by code. I judged them from the screenshots and
  sampled frame and fill colours from the pixels.

### Automated results, 12 relics (24 files)

| Check | Result |
|:-|:-|
| Palette | Pass. Master palette only, no accent ramp. |
| Colour count (8 or fewer) | Pass. 6 to 8 per file. |
| Alpha | Pass. 0 or 255 only. |
| Outer outline | Pass. Every edge pixel is Ink N1. |
| Semantic colours | Pass. Berserker's Knot is down from 26% F3 to 3 to 4%. No other F3 or L3 misuse. |
| Single-colour lone pixels (strict count, highlights included) | Highest: Counting Board 16 px (43), Quake Gauntlet (35 at both sizes), Knot, Quill and Hourglass (25 to 26). These are the speckled icons. |

### Frame colours sampled from the emblems

Gambler F6, Bruiser F4, Spellwright A3, Fumbler N6, Purse W5, Bulwark C5. Round 2's two frame errors are
fixed: the Bruiser is off F3 and the Fumbler is off L3.

## Scores

Criteria: R = readability at size, S = silhouette, P = palette and colour meaning, C = consistency with the
approved set, Ch = charm. Overall is the mean of the five.

| Item | R | S | P | C | Ch | Overall |
|:-|:-:|:-:|:-:|:-:|:-:|:-:|
| Apprentice's Slip | 7 | 8 | 8 | 8 | 7 | 7.6 |
| Berserker's Knot | 7 | 6 | 8 | 7 | 7 | 7.0 |
| Blood-Ink Quill | 7 | 6 | 8 | 8 | 7 | 7.2 |
| Brawler's Tankard | 8 | 8 | 8 | 8 | 8 | **8.0** |
| Counting Board | 7 | 7 | 8 | 7 | 7 | 7.2 |
| Gilded Tooth | 8 | 8 | 8 | 8 | 8 | **8.0** |
| Hollow Hourglass | 8 | 7 | 8 | 8 | 8 | 7.8 |
| Iron Kettle Helm | 8 | 8 | 8 | 8 | 7 | 7.8 |
| Loose Cobble | 7 | 7 | 8 | 8 | 6 | 7.2 |
| Moneylender's Scale | 8 | 8 | 8 | 8 | 8 | **8.0** |
| Quake Gauntlet | 7 | 6 | 8 | 7 | 7 | 7.0 |
| Warden's Buckler | 8 | 8 | 8 | 8 | 8 | **8.0** |
| Emblem: The Gambler | 8 | 8 | 8 | 8 | 8 | **8.0** |
| Emblem: The Bruiser | 8 | 8 | 9 | 8 | 7 | **8.0** |
| Emblem: The Spellwright | 7 | 7 | 8 | 8 | 6 | 7.2 |
| Emblem: The Fumbler | 6 | 5 | 9 | 7 | 6 | 6.6 |
| Emblem: The Purse | 6 | 6 | 6 | 8 | 7 | 6.6 |
| Emblem: The Bulwark | 8 | 7 | 8 | 8 | 7 | 7.6 |
| HUD build badge | 9 | 8 | 8 | 9 | 8 | **8.4** |
| Set-rule card | 8 | 8 | 8 | 8 | 8 | **8.0** |
| Tier-up flourish | 8 | 7 | 6 | 8 | 7 | 7.2 |
| Keepsake: Mara's Bar Towel | 8 | 8 | 8 | 8 | 8 | **8.0** |
| Keepsake: Brenna's Whetstone | 7 | 7 | 8 | 7 | 7 | 7.2 |
| Keepsake: Ysolde's Bone Die | 8 | 8 | 8 | 8 | 8 | **8.0** |
| Keepsake: Pip's Bent Lockpick | 7 | 7 | 6 | 8 | 7 | 7.0 |
| Keepsake: Tobin's Tuning Fork | 7 | 7 | 8 | 8 | 8 | 7.6 |
| Keepsake: Hal's Cinder Mitt | 8 | 7 | 8 | 8 | 7 | 7.6 |
| Bond pips | 8 | 8 | 8 | 8 | 8 | **8.0** |
| Travel light | 8 | 8 | 8 | 8 | 8 | **8.0** |
| HUD keepsake locket | 9 | 8 | 8 | 9 | 8 | **8.4** |
| Wager: Champions | 8 | 8 | 8 | 8 | 8 | **8.0** |
| Wager: Boss Forms | 8 | 8 | 7 | 8 | 7 | 7.6 |
| Wager: Champion Escort | 7 | 6 | 6 | 7 | 7 | 6.6 |
| Wager: Thick Hides | 6 | 7 | 8 | 7 | 7 | 7.0 |
| Wager: Dear Merchants | 6 | 4 | 7 | 7 | 5 | 5.8 |
| Wager: Cold Hearths | 6 | 5 | 7 | 7 | 6 | 6.2 |
| Wager: Thin Broth | 8 | 8 | 8 | 8 | 8 | **8.0** |
| Wager: Lean Purses | 8 | 7 | 8 | 7 | 7 | 7.4 |
| Wager: Ill Omen | 7 | 6 | 8 | 7 | 7 | 7.0 |
| Wager: The House's Cut | 6 | 7 | 8 | 7 | 7 | 7.0 |

**15 of 40 items score 8 or above. Mean 7.47.**

| Group | Items | Mean | At 8+ |
|:-|:-:|:-:|:-:|
| Relics | 12 | 7.57 | 4 |
| Build emblems | 6 | 7.33 | 2 |
| HUD badge, set-rule card, flourish | 3 | 7.87 | 2 |
| Keepsakes, pips, Travel light, locket | 9 | 7.76 | 5 |
| Wager glyphs | 10 | 7.06 | 2 |

## Overall

This is a solid round. Most of round 2's meaning errors are fixed:
- Ill Omen is now heels down.
- The Bruiser and Fumbler frames are off the semantic colours.
- The Knot is off F3.
- The set-rule card is two lines, as wide as the badge, and clear of the ledge.
- Foam is back on the bond pips.
- Travel light is its own feather.

What still holds items back:
1. **New real-world look-alikes.**
   - Dear Merchants is now the male symbol (a circle with an arrow at the top right).
   - Cold Hearths reads as an old TV with an antenna.
   - The Quill now reads as a bloody dagger.
   - The Ill Omen horseshoe reads as a magnet.
2. **Two new colour-meaning slips.**
   - The Purse emblem's coin is a flame shape in F4/F5/F6, so the emblem reads as a sack beside a fire.
     Flame means Embers and Might.
   - The tier-up flash fills the badge with flat Pewter grey, which is the fumble colour (4.3) and reads
     as "disabled".
3. **Fixes asked for in round 2 and still not done.**
   - The Fumbler is still a rock, not a d20.
   - The Spellwright's page lines are still 2 px bars.
   - The Boss Forms gem is missing.
   - The Slip's seal is still a blot.
   - The Gauntlet's fingers are still a checker.

---

## Fixes (every item under 8)

### Relics

**Apprentice's Slip (7.6).**
- The seal is still the purple blot with two legs (A2 16 px, A3 2, A1 3). It reads as a ghost or a spill.
- Draw the 4 x 4 disc asked for in round 2: A2 body, A3 top-left pixel, A1 bottom-right pixel, and two
  separate 1 px ribbon tails below with a 1 px gap between them.
- At 16 px a 3 x 3 disc and one tail is enough.

**Berserker's Knot (7.0).**
- The colour fix landed. The new silhouette is a horizontal rope, fat in the middle and forked at both
  ends. With the F4/F5 left end it reads as a wrapped sweet or a lit firecracker.
- Make the knot taller than the rope by 3 px or more and show the crossing: one 2 px Ink diagonal through
  the knot body.
- Fray only the right end. End the left tail in a plain cut with an F1 end cap, so nothing reads as a fuse.
- The twist uses single-pixel F4 and F6 flecks (about 26 lone pixels). Group them into 2 px diagonal
  stripes.

**Blood-Ink Quill (7.2).**
- The blood is now visible, but the vane is wide and straight-edged with red at its base, so at 16 px and
  on the 1x sheet it reads as a bloody knife.
- Curve the vane: give the leading edge a 1 px step every 3 px.
- Add 3 or 4 barb notches (1 px Ink nicks) on the trailing edge.
- Keep the blood on the nib and the drop only. Take it off the lowest barbs, or cut it to 1 to 2 pixels,
  so the red sits at the writing end and not at a "hilt".

**Counting Board (7.2).**
- The 24 px beads are W4/W5/W6 and the 16 px beads are F5. Use one bead colour at both sizes, F5 with an
  F6 top pixel, so the two sizes match.
- At 16 px the board has 43 lone pixels and still reads as a radio grille. Use 3 rods with 2 beads per rod
  (2 x 2 px each), not rows of single pixels.
- The feet are good. Make them 2 px wide, not 1 px pins.

**Hollow Hourglass (7.8).**
- The glints landed and the 24 px plates overhang. At 16 px the posts still meet the plate ends, so it
  still reads as a frame.
- Inset the posts 1 px at 16 px.
- Give the sand one F5 or W5 pixel so the icon has a warm focal point like the approved set. The purple
  sand is fine as the main colour.

**Iron Kettle Helm (7.8).**
- The dome proportion is fixed. The dent asked for in rounds 1 and 2 is still missing.
- Push a 1 to 2 px notch into the dome outline at the upper right, with an N5 shadow pixel under it.
- That is the icon's one story detail, and it lifts charm to 8.

**Loose Cobble (7.2).**
- The planes are better. The "loose" story is still unclear:
  - The coin is 2 px of F5 at the bottom right, and it reads as a stray orange pixel.
  - The detached chip on the left (rows 15 to 17) is still there at 24 px.
- Lift the right corner 2 px and show a 3 x 2 coin with an F6 top pixel and an Ink outline under it.
- Delete the chip.
- Make the moss a 2 to 3 px L2 tuft with one L3 pixel on the top-front edge, not a single green dash.

**Quake Gauntlet (7.0).**
- The "+" sparks are gone, which is good. Two problems remain:
  - The finger plates are still an N6/N7 checker.
  - The new slab has curled-up ends, so the fist sits on a plinth and reads as a trophy or statue.
- Draw 4 horizontal finger lames, each with an N7 top row and an N5 bottom row.
- Flatten the slab to a 2 px N5 ground line with an Ink crack under the fist. Put the F4 ember pixel in
  the crack.
- Add 2 short impact ticks angled out from each side of the fist, separate from the ground line.

### Emblems

**The Spellwright (7.2).**
- Still unchanged from round 2: the page lines are 2 px A3 bars, so each page reads as "B" or "E" and the
  small version reads as "BB".
- Draw single-pixel A2 lines, 3 per page, of staggered length.
- Curve each page top down 1 px toward the spine.
- At the small size use 2 lines per page and a 1 px A1 spine gap.

**The Fumbler (6.6).**
- The frame is fixed. The art is still a grey mound with one diagonal Ink line: a cracked rock.
- Use the bible's natural-1 die (section 7):
  - a hexagonal outer outline, point up;
  - a central triangle face in N6 with a "1" in Soot;
  - 6 facets in N5/N6/N7;
  - a 1 px Ink crack through the face and the numeral.
- At the small size keep the hexagon and the crack and drop the numeral.

**The Purse (6.6).**
- The coin moved to the bottom left as asked, but it is drawn as a teardrop in F4/F5 with an F6 core. At
  both sizes it reads as a flame or a torch beside a sack.
- Flame is Embers and Might (4.1, 4.3). Draw a round coin instead:
  - a 4 x 4 disc of F5;
  - a 1 px W5 rim;
  - an F6 top-left glint;
  - an Ink outline;
  - optionally a second coin half hidden behind it.
- No F4 on the coin.

**The Bulwark (7.6).**
- The band is good. The boss is a 2 x 3 grey rectangle that reads as a plug. Make it the 3 x 3 dome asked
  for in round 2: N7 top-left pixel, N6 body, N5 bottom row, Ink ring.
- At the small size the downward point plus C4 fill reads as a blue gem. Square the shield's top corners
  and add a 1 px N5 rim so it reads as a shield.

### HUD

**Tier-up flourish (7.2).**
- The burst is right: a 4-ray burst with a Spark centre, Gold body and Candle tips.
- The badge flash is the problem. It fills the whole badge with flat grey (#938C8B, about Pewter N6). In
  4.3 Pewter is the fumble colour, and a grey panel reads as disabled.
- Flash the badge Candle N8 for one frame (the bible's UI flash), or flash only the outline in Candle and
  keep the Soot fill.
- Capture the flash frame and the frame after it, so the swing-out can be judged.

### Keepsakes

**Brenna's Whetstone (7.2).**
- The wrap and scratches are in. With a W3 band near one end and rounded ends, it now reads as a bandaged
  bar or a bread loaf.
- Square the ends: a stone is a block.
- Bevel the top face with 1 px of N7, and put a lit N8 streak along the saddle dip.
- Make the wrap 3 px wide with one W5 lit pixel and a 1 px W2 tie tail hanging off it, so the leather
  reads as a strap and not a stripe.

**Pip's Bent Lockpick (7.0).**
- The 2 px shaft and the Honey ring are in. The hole in the ring is an Ink cross, so the head reads as a
  heal "+" or a screw head.
- That is the same "+" collision round 1 removed from other icons, and 4.3 reserves "+" for heals.
- Make the hole a round 2 x 2 Ink hole, and wrap the ring in W5 with a W3 underside.
- Make the hook end a clean 2-step pick tip, so it reads as a pick and not a key.

**Tobin's Tuning Fork (7.6).**
- The snapped right tine has an Ink notch midway that makes the tine read as a "B" or a "k".
- Snap it cleanly: end the tine 3 px short with a jagged 1 px N8 break edge.
- Drop the notch.

**Hal's Cinder Mitt (7.6).**
- The mitten shape works: thumb lobe, body and W5 cuff.
- The three F4/F5 embers sit evenly spaced on the black top, so they read as a crown or a bomb fuse.
- Stagger them: one on the rim, one 2 px above, one 4 px above and offset. Add a 1 px N5 smoke wisp.

### Wager glyphs

**Boss Forms (7.6).**
- Unchanged. Add the Wine F1 gem on the centre point in a 1 px F5 setting, and one Spark F6 pixel on the
  left point (round 2).

**Champion Escort (6.6).**
- The champion shield bears a gold "+". At glyph size that is the heal cross (4.3), and it differs from
  the Champions star. Use the same star as Champions.
- The two escort shields behind it read as grey wings or shoulder pads. Draw them as two complete shield
  shapes, each with its own point and an Ink outline, offset 3 px left and right and 2 px down.

**Thick Hides (7.0).**
- The close-up reads as a pegged hide. At 1x in the panel, the four leg lobes plus the spine read as a
  beetle.
- Widen the body by 2 px, shorten the leg lobes to 1 px stubs at the pegs, and make the neck stub longer
  than the legs, so it is a hide and not a bug.

**Dear Merchants (5.8).**
- A circle with an arrow leaving its top right at 45 degrees is the male symbol. It is a real-world mark,
  and worse than round 2's bomb.
- Use a vertical up arrow beside the coin at full glyph height (3 px head, 1 px shaft), or a short stack of
  2 coins with the arrow above.
- Never put a diagonal arrow on a circle.

**Cold Hearths (6.2).**
- The grey box with a dark mouth, Frost pixels and a wisp on top reads as an old TV with an antenna.
- Make the hearth an arch, not a box:
  - a round or pointed top;
  - a 2 px stone base wider than the arch;
  - 2 crossed Ash logs inside.
- Move the smoke wisp off-centre and curve it, so it does not read as an antenna.

**Lean Purses (7.4).**
- It reads as a purse now. It is the same drawing family as the Purse emblem sack, though, so a wager and a
  build share an icon.
- Make it visibly thin: narrow the body by 2 px, add 2 W2 crease lines, and show the falling coin as a
  2 x 2 F5 disc 2 px below the purse.

**Ill Omen (7.0).**
- The meaning is restored (heels down). Grey with dark heel tips, it now reads as a magnet or an arch.
- Make it a horseshoe:
  - flare the heels outward by 1 px;
  - add 3 Ink nail holes per arm;
  - use the same N6/N7 iron as the HUD luck tokens.
- Lengthen the A2 drip to 2 px with an A1 tip, so it reads at 1x.

**The House's Cut (7.0).**
- The halves and the gap are in. At 1x the two F5 halves read as orange slices or a peanut, and the blade is
  lost.
- Give each half a W5 rim and an Ink edge on the cut side.
- Draw the blade 1 px wider with an N8 glint, standing up out of the gap above the coin, so it reads as a
  knife.

---

## Ships this round

- Relics: Brawler's Tankard, Gilded Tooth, Moneylender's Scale, Warden's Buckler.
- Emblems: the Gambler and the Bruiser.
- HUD: the build badge and the set-rule card.
- Keepsakes: Mara's Bar Towel and Ysolde's Bone Die.
- Bond pips, Travel light, the HUD keepsake locket.
- Wagers: Champions and Thin Broth.

Minor notes on items that ship (not blocking):
- **Brawler's Tankard.** The 2 px drip under the base reads as a stick. Offset it to one side of the base.
- **The Gambler.** The frame is Spark F6. That is fine for the luck family, but keep Spark off every focus
  ring (section 7).
- **Set-rule card.** `hud_set_rule.png` still shows it up mid-fight. Confirm it times out, or shows only on
  hover or focus. A still cannot prove this.
- **Bond pips.** The empty mugs have no Ink outline, unlike the filled ones. Acceptable as the "off"
  state.

## Top fixes, in priority order

1. **Real-world marks and look-alikes.** Dear Merchants (male symbol), Cold Hearths (TV), Quill (dagger),
   Ill Omen (magnet), Knot (sweet or firecracker), Gauntlet (trophy).
2. **Colour meaning.**
   - The Purse emblem coin is drawn as a flame.
   - The tier flash is Pewter.
   - Escort's shield and the Lockpick ring carry a "+".
3. **Round 2 fixes still outstanding.** Fumbler d20, Spellwright lines, Boss Forms gem, Slip seal,
   Kettle Helm dent, Gauntlet lames.
4. **16 px cleanup.** Counting Board (bead colour, lone pixels) and the Hourglass posts.
