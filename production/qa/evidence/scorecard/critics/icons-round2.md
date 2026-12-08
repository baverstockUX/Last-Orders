# Icon critique, round 2 (senior art critic)

Date: 2026-12-07. Scored against `design/art/art-bible.md` sections 3, 4.1 to 4.3, 7 (HUD visuals, icons,
the d20) and 8.2, and Appendix A. The ship bar is 8.0 overall (Appendix A). 8 means shippable. Round 1:
`icons-round1.md`.

## Method

- Read every PNG in `production/qa/evidence/scorecard/round2/icons/` at 1x, plus crops of my own at 3x to 8x
  (nearest neighbour).
- Loaded the 12 revised relic sources (24x24 and 16x16) from `assets/art/icons/relics/` and checked them by
  script:
  - palette;
  - colour count;
  - alpha;
  - whether every edge pixel is Ink N1;
  - isolated pixels;
  - how much of each icon is in the semantic colours F3 and L3.
- Laid them side by side with 12 approved relics: Tavern Tankard, Dicer's Glove, Cellar Lantern, Leaky Coin
  Purse, Heart of the Hearth, The Loaded Die, Gnawed Crown, Edric's Signet, Iron Knuckles, Choir Tuning Fork,
  Chipped Whetstone and Croupier's Marked Card.
- Code draws the emblems, keepsakes, pips and wager glyphs (for example `src/meta/bonds/bond_icon_sheet.gd`),
  so they have no source PNG. I judged them from the screenshots and sampled frame colours from the pixels.

### Automated results for the 12 relics (all 24 files)

| Check | Result |
|:-|:-|
| Palette | Pass. Master palette only; no accent ramp. |
| Colour count (8 or fewer) | Pass. Every file has 6 to 8 colours. Round 1's 9 and 10 colour files are fixed. |
| Alpha | Pass. Alpha is 0 or 255 only. |
| Outer outline | Pass. No edge pixel is anything but Ink N1. |
| Isolated pixels | 0 in every file. |
| Semantic colours | Berserker's Knot is still 26% Ember red F3 at 24 px and 28% at 16 px. F3 is its main mid tone, not a shadow. |

## Overall

This round is a real step up: the batch mean went from 6.0 to 7.2. Round 1's collisions are mostly fixed:
- the copyright "C";
- the medkit cross;
- the mana-drop copy;
- the heal "+" sparkle;
- the dog-head mitt;
- the Ink interior lines.

The relics now have materials, 3/4 views and story details. The HUD badge and the keepsake locket now pass.

What still holds most items under 8 falls into three groups:
1. **New look-alikes.** The knot reads as an awareness ribbon. The Gilded Tooth reads as a mushroom at
   16 px. Dear Merchants reads as a bomb, Lean Purses as a pear, and the Purse emblem as a chick.
2. **One meaning lost, and two colour misuses.**
   - The Ill Omen horseshoe is upright, the same way as the HUD luck tokens, so the omen is gone.
   - The Fumbler frame is in the heal green.
   - The Bruiser frame is in the hostile red.
3. **Some items are still weak at 16 px or 1x.** These are Counting Board, Buckler, Lockpick and Hides.

---

## A. Relic icons (24 px / 16 px)

| Icon | Score | Verdict |
|:-|:-:|:-|
| Brawler's Tankard | 7.5 | Now clearly pewter and dented, with a foam drip. The crack is ambiguous. |
| Loose Cobble | 7.0 | Reads as a mossy stone block. The face planes and the gold underneath are unclear. |
| Quake Gauntlet | 7.0 | Reads as a gauntlet. "Quake" is not shown, and the fingers are a waffle grid. |
| Blood-Ink Quill | 7.0 | The vane is fixed. The blood is a 3 px afterthought, and the feather twins with Travel light. |
| Gilded Tooth | 6.5 | Fine at 24 px. At 16 px it reads as a mushroom or jellyfish. |
| Apprentice's Slip | 7.5 | Good parchment ramp and torn edge. The seal is a shapeless purple blot. |
| Iron Kettle Helm | 7.5 | Rivets, a leather band and brim shadow are in. The 16 px version reads as a cone on a plate. |
| Counting Board | 6.5 | Better rods. The middle bead row vanishes, and it is still a framed box. |
| Hollow Hourglass | 7.5 | The stand and empty top bulb work. It needs a glass glint, and at 16 px it still twins with the Board. |
| Moneylender's Scale | **8.0** | Ships. A rigged tilt, wood post, brass pans and Spark coins. |
| Warden's Buckler | 7.0 | Has an iron rim and a domed boss. It still reads as a barrel lid, and at 16 px as a barrel or door. |
| Berserker's Knot | 6.5 | The twist texture is good. The silhouette is an awareness ribbon, and it is still mostly F3. |

Relic mean: **7.2**. 1 of 12 ships.

### Fixes (all relics under 8)

**Brawler's Tankard (7.5).**
- The crack is a Honey/Tan zigzag. It reads as a gold seam or as rust, not damage.
- Draw the crack in Dusk N4 with a 1 px Ash N5 lip.
- If beer leaking is the story, end the crack in a single 2 px Honey W5 drip below the body.
- Push the dent into the right body outline by 2 px, so the silhouette shows the dent and not only the
  shading. This also separates it in silhouette from Tavern Tankard, whose foam cap it still copies.

**Loose Cobble (7.0).**
- Make the planes explicit:
  - top face N7;
  - front face N6;
  - shadow side N5;
  - a 1 px N5 edge between the top and front faces.

  The green vertical stroke on the front reads as a crack and as moss at once. Keep moss on the top-front
  edge only (L2 with one L3 pixel).
- The F5 pixels underneath read as stray orange. Lift the stone's right corner by 2 px and show a real
  coin under it: 3 x 2 px of F5 with an F6 top pixel. That is the "loose" story.
- At 16 px, drop the detached chip on the left; at that size it reads as noise.

**Quake Gauntlet (7.0).**
- The finger plates are a checker of N6/N7 squares, which reads as chain mail or a waffle. Use 4 horizontal
  finger lames, each with a lit N7 top row and an N5 underside, and step the knuckles.
- The two orange "+" sparks at the top corners read as plus signs and say nothing about a quake. Remove them.
  Instead:
  - put 2 to 3 short 1 px impact ticks under the fist, angled out;
  - add a cracked slab or ground line, 2 px of N5 with an Ink crack, under the cuff.

  The F4 stays as one ember pixel in the crack.

**Blood-Ink Quill (7.0).**
- The vane is all grey and white, and the "blood" is a 3 px nib. Run F2 up the shaft for 4 to 5 px and stain
  the lowest 2 to 3 barbs F1 or F2. Hang a 2 px F2 drop with an F3 highlight pixel below the nib.
- Widen the vane by 1 px at 16 px so the icon is not a hairline. Its bounding box is the thinnest of the set.
- The Travel light feather (section D) is the same drawing. Change one of the two.

**Gilded Tooth (6.5).**
- At 16 px, a flat orange cap over a narrow grey body with two legs reads as a mushroom.
  - Give the gold cap 2 cusps: a 1 px Ink dip in its top edge.
  - Make the crown of the tooth (the white part) wider than the roots by 2 px.
  - Give the roots a 1 px Ink gap between them for their whole length.
- At 24 px, add one Spark F6 glint on the gold and an Oak W3 decay line at the gumline. The decay pixel is
  there now but reads as a mark.

**Apprentice's Slip (7.5).**
- The purple seal is a blot with legs, and it reads as a flower or a spill. Make it a clear wax seal: a
  4 x 4 px A2 disc with an A3 top-left pixel and an A1 bottom-right pixel, with two 1 px ribbon tails below.
- Draw the text lines in W3 with uneven lengths. They are fine now; keep them.

**Iron Kettle Helm (7.5).**
- At 16 px the dome is too small against the brim, so it reads as a cone on a plate or a UFO. Make the dome
  at least 6 px tall against a brim of 12 px or less, and make the brim the same width on both sides of the
  dome. The 3/4 brim can tilt, but should not slide left.
- Round 1 asked for one dent in the dome outline. It is still missing, and it is the icon's one story detail.

**Counting Board (6.5).**
- The middle row's Oak W3 beads on the Soot interior almost disappear. Use Honey/Tan in rows 1 and 3, and
  W4 with a W6 top pixel in row 2. Every bead needs a lit top pixel at 3:1 contrast or better against N2.
- At 16 px it reads as a window, a radio or a cabinet. Keep 3 rods and 2 beads per rod, and make the beads
  F5 or W5, all the same colour.
- Break the square silhouette. Add 2 px feet under the bottom rail, or let the rods overhang the frame by
  1 px each side, so it does not twin with the Hourglass at 16 px.

**Hollow Hourglass (7.5).**
- Add a single Ice C6 glint pixel on the upper-left of each bulb. Now the glass is outline only, so it reads
  as wire.
- At 16 px the posts plus plates still make a closed rectangle. Inset the posts 1 px from the plate ends so
  the plates overhang. That turns it into a stand, not a frame.

**Warden's Buckler (7.0).**
- The vertical planks in alternating Char/Oak with an iron rim are a barrel lid. Add one horizontal iron
  strap through the boss: 2 px of N5 with an N6 top row.
- Add a 2 px chip out of the rim at the upper right, with a pale W4 scar on the wood under it. That is the
  "warden" story: it has taken blows.
- At 16 px it is taller than wide and reads as a barrel end or a door. Make it a true circle using the 3, 2,
  1, 1 step per quarter (round 1), and keep the strap and the boss.

**Berserker's Knot (6.5).**
- The silhouette is a loop on top with two crossed tails. That is the awareness-ribbon symbol, a real-world
  mark. Re-pose it as a tight overhand knot. The two tails should leave horizontally in opposite directions,
  as if pulled taut, and the body should be a compact 10 x 8 px knot, not an open loop.
- Colour: F3 is 26 to 28% of the pixels and the main mid tone. Section 4.3 reserves F3 for hostile tells.
  Remap it this way:
  - mid tone F2 (Blood);
  - light F4;
  - shadow F1;
  - F3 only in the crossing shadows (10% or less).
- The frayed end at the bottom right breaks into 1 px Ink spikes with single F4 pixels. Make it a 3 px fan
  of F4/F5 fibres with no lone pixels.

---

## B. Build family emblems (6)

The set is much more consistent now:
- every emblem has the same frame (Ink, Soot fill, family-colour ring);
- they have 3/4 shading;
- each has hand-made small versions.

Set mean: **6.6**.

| Emblem | Score | Verdict |
|:-|:-:|:-|
| The Gambler | **8.0** | Ships. A Bone d6 in 3/4, readable at every size. |
| The Bruiser | 6.0 | Reads as an open hand or a "stop" glove, not a fist. The frame is hostile F3. |
| The Spellwright | 6.5 | Still reads "BB" at the big size and as a butterfly or moth at the small size. |
| The Fumbler | 5.5 | A grey mound with an "I" reads as a rock, a warning sign or a bell. The frame is Lichen L3. |
| The Purse | 6.5 | Reads as a purse at the big size. At the small size the side coin makes it a chick with a beak. |
| The Bulwark | 7.0 | A clear shield. The boss reads as a small grey figure, and the band is weak. |

### Fixes (all emblems under 8)

**The Bruiser (6.0).**
- The fingers are vertical stripes pointing up, with a thumb sticking out left, so the hand is open. Make it
  a clenched fist:
  - 4 stepped knuckle bumps across the top (2 px each, a W6 lit pixel on each);
  - horizontal finger creases in W3;
  - the thumb folded across the front of the middle fingers in W3 with a W2 underside.
- The frame is Ember red F3 (`#B3322F`, sampled), the hostile semantic colour. Use Flame F4, the Might stat
  colour. That was round 1's fix, and it was applied to the art but not to the frame.

**The Spellwright (6.5).**
- The page lines are 2 px chunky A1 blocks joined by vertical bars, so each page reads as a "B" or an "E".
  - Draw 3 single-pixel lines per page, of staggered length, with no vertical connectors.
  - Curve the page tops down 1 px toward the spine.
- The small version reads as a butterfly. Drop it to 2 lines per page and widen the spine gap to 1 px of A1.

**The Fumbler (5.5).**
- **Concept.** The mound shape says nothing. Use the bible's own natural-1 language (section 7): a face-on
  hexagonal d20, point up, in Pewter N6 and Ash N5, with a 1 px Ink crack across the face. Dice are the only
  hexagons in the UI, so it reads at once and ties into "GLANCE".
- **Frame.** The frame is Lichen L3 (`#94B04A`, sampled), the heal and success colour. That is the same
  collision round 1 flagged, moved from the fill to the frame. Use Pewter N6, or Ash N5 with an N6 top edge.
  The Fumbler family colour should be the fumble colour.

**The Purse (6.5).**
- The coin at the right edge, at mid height, plus the tied top, reads as a bird with a beak and tuft at small
  sizes. Move the coin so it spills from the mouth at the top left, or put 2 stacked coins at the bottom left
  against the belly.
- Add a drawstring: 1 px W2 cord ends hanging from the neck, plus 1 px W3 crease lines on the belly.

**The Bulwark (7.0).**
- The boss is an irregular N6/N7 blob that reads as a pawn or a tooth. Make it a 3 x 3 px dome: N7 top-left
  pixel, N6 body, N5 bottom row, Ink ring.
- Make the band 2 px of C4 with a C5 top row across the full width.
- At the small size, drop the boss to 2 x 2 px.

---

## C. HUD build badge and set-rule flourish

### HUD build badge (hud_badge.png): 8.0, ships
- It now sits on a panel: Ink outer, Soot fill and a Honey edge.
- It uses the 16 px die emblem.
- The pips are 4 x 4 with outlines: Gold filled, Dusk empty.
- It reads at 1x, is aligned under the relic slots, and is clearly part of the HUD system.
- Minor, not blocking: the panel has square corners, while section 3 asks for chamfered UI corners with
  brass studs. Cut the corners by 1 px to match the dice tray panel.

### Tier-up flourish and set-rule card (hud_flourish.png, hud_set_rule.png): 7.0
- **Good:**
  - It is on a real card (Honey edge, Soot fill).
  - The rule header is in the family colour and the body is in Candle.
  - Its leading is readable.
- **Fixes:**
  - **The flourish is still nearly invisible.** At 1x the spark on the new pip is about a 3 px diamond after
    a square. It reads as an arrow ("■→"), not a burst.
    - Draw it as a 5 x 5 4-ray burst: Gold F5 rays, a Spark F6 centre and a 1 px Candle tip on each ray.
    - Add the one-frame Candle flash on the badge (round 1). Neither can be judged from a still. Capture the
      flash frame as evidence.
  - **Size and placement.** The card is 4 lines and about 165 x 70 game px, wider than the relic column, and
    hud_set_rule.png shows it still up during play. Its bottom edge sits over the right-hand ledge, where
    enemies stand.
    - Cap it at 2 lines: "Hot streak: crits make your next swing +20%."
    - Keep it no wider than the badge.
    - Time it out (the `ui.panels` swing in and out). If the set rule must stay readable, show it on badge
      hover or focus, not permanently.
  - **Possible conflict.** "Gambler 3" sits next to 2 pips, so the tier number and the pip count disagree at
    a glance. Either show 3 pip slots or drop the number. This is a UX note for the ux-designer.

---

## D. Keepsake icons, bond pips, Travel light

| Keepsake | Score | Verdict |
|:-|:-:|:-|
| Mara's Bar Towel | 7.0 | Draped on a rod with stripes and a fringe. The T shape now reads as a shirt with sleeves. |
| Brenna's Whetstone | 6.0 | The heal "+" is gone. It is now a plain grey bar (soap or an ingot), with no accent and no story. It twins with the Chipped Whetstone relic. |
| Ysolde's Bone Die | 6.5 | The Velvet pip is good. The rounded octagon with scattered pits reads as a rock or a meteorite. |
| Pip's Bent Lockpick | 6.5 | The ring, kink and hook are all there, but in 1 px line art. It has no mass at 1x and no accent. |
| Tobin's Tuning Fork | 7.5 | The snapped tine and Honey wrap separate it from the Choir fork. |
| Hal's Cinder Mitt | 6.5 | The dog head is gone. It now reads as a wicker basket or a crown with flames, and it is close to Dicer's Glove. |
| Bond pips | 7.5 | Same silhouette in both states, handles drawn, even spacing. Charm was lost: there is no foam. |
| Travel light (feather) | 7.0 | Better than an empty ring, but it is the Blood-Ink Quill's feather. |

The round locket frames on the cards (12 px icons in a Gold/Flame ring) are a good fix. They read and
separate keepsakes from relics by shape.

### Fixes

**Bar Towel (7.0).**
- The rod sticking out on both sides at shoulder height, plus the bevelled top corners, makes a T-shirt.
  - Hang the towel off-centre over the rod, with the back flap 3 px shorter than the front.
  - Square off the shoulders.
  - Put a 1 px N5 shadow row under the fold.
  - Make the rod a 2 px Oak plank that runs past the cloth by 3 px or more on each side, with Ink end caps.

**Brenna's Whetstone (6.0).**
- Give it a worn saddle: dip the top edge 1 px in the middle and leave a lit N8 streak along the dip.
- Add Brenna, the smith: a 2 px Oak W3/W2 leather wrap band around one end, or 2 to 3 diagonal 1 px N8
  sharpening scratches.
- Use a warm grey-tan, or at least one W5 pixel. Every approved relic has a warm focal accent, and this has
  none.
- It must not read as the blue Chipped Whetstone relic. Keep it grey with a wrap.

**Ysolde's Bone Die (6.5).**
- Make it a die, not a stone:
  - square corners, with only 1 px rounded off;
  - a crisp vertical N5 edge between the front and right faces;
  - a lit N8 top-face edge.
- Arrange the pips as real faces: 1 on top (Velvet, as now), 2 on the right and 3 diagonal on the front. Use
  2 x 2 px pips, Ink or V2, not scattered single pits. Put Velvet on all the pips so the die is unmistakably
  hers.

**Pip's Bent Lockpick (6.5).**
- Thicken the shaft to 2 px (an N6 lit row over N5).
- Make the kink a clean 90 degree step.
- Wrap the ring handle in 2 px of Honey W5 cloth. That gives Pip a warm accent and gives the icon mass at
  1x.
- In the "from Pip" mini at about 8 px it is a single diagonal hairline. Draw it as just the ring plus the
  kinked shaft, at 2 px.

**Hal's Cinder Mitt (6.5).**
- Make it an oven mitt, not a glove:
  - one big thumb lobe angled out at the side, separated by 1 px of Ink;
  - a single rounded mitten body;
  - a quilted cuff band in W5.
- Blacken the fingertip end with a scorch gradient: Char W1, then W2, then W3 going down.
- Keep embers to 2 to 3 F4/F5 pixels rising off the burnt top. Now they are scattered red specks on the
  body, which read as dirt.
- The silhouette must differ from Dicer's Glove (5 fingers, leather), and a mitten does that.

**Bond pips (7.5).**
- Put a 1 px Candle N8 foam row on the filled mugs, with one pixel spilling over the lip. Round 1's foam was
  the charm, and it has gone.
- Fill the empty mugs with Dusk N4 rather than the background. Now they read as holes at 1x.
- That should take them to 8.

**Travel light (7.0).**
- Make it its own drawing, different from the quill:
  - a curved, drifting down feather (S-curve shaft, soft rounded vane);
  - Bone N7/N8 with a Honey W5 shaft;
  - no nib;
  - 1 to 2 Candle motion ticks beside it.

  Or use an empty peg or hook. Never ship two identical feathers with different meanings.

### HUD keepsake locket (hud_keepsake_badge.png): 8.0, ships
- It has a round Gold/Flame locket frame. Its shape separates it from the square relic slots.
- Its top is aligned with the slot row, and the 12 px die inside reads.
- Minor: the die inside inherits the "rock" problem above. Fixing the Bone Die fixes this too.
- Watch the orange ring right under the round orange coin counter. If playtesters confuse them, switch the
  ring to Honey W5 or Hearthlight H5.

---

## E. House Stakes wager glyphs (stakes_panel.png, 10 rows)

All 10 glyphs are now filled silhouettes with an Ink outline. That is the unification round 1 asked for.
Set mean: **6.7**.

| Wager | Score | Verdict |
|:-|:-:|:-|
| Champions | **8.0** | Ships. A Wine/Blood shield with a Gold star. The medkit read is gone, and the detail-panel version is clean. |
| Boss Forms | 7.5 | A clear Gold crown with an F4 base. It still lacks the gem. |
| Champion Escort | 6.5 | Reads as one red shield on a grey collar or heart, not as an escort. |
| Thick Hides | 6.5 | Pegged corners are in. The body reads as a bread roll or cushion. |
| Dear Merchants | 6.5 | The up arrow is in. The coin plus the arrow at its top right reads as a bomb with a fuse. |
| Cold Hearths | 6.5 | The arch with a dead fire is in. It reads as a helmet visor or tombstone at 1x. |
| Thin Broth | 7.0 | The bowl is clear. The Ink-outlined steam squiggles read as "88" or "ZZ". |
| Lean Purses | 6.0 | The slim purse is now a brown teardrop: a pear or onion. |
| Ill Omen | 5.5 | **Meaning lost:** the horseshoe is upright (U, heels up), the same way as the HUD luck tokens. |
| The House's Cut | 6.5 | The coin and blade are in. At 1x it reads as an orange on a stick or a lollipop. |

### Fixes

**Boss Forms (7.5).**
- Add the Wine F1 gem pixel on the centre point, with a 1 px F5 setting.
- Add one Spark F6 pixel on the left point.

**Champion Escort (6.5).**
- Draw two smaller escort shields, one each side behind the champion, each offset 3 px. Give each its own
  Ink outline in Dusk N4 with an Ash N5 top row.
- Now the grey reads as one big shape behind the red one.

**Thick Hides (6.5).**
- Give the pelt a hide silhouette: 4 leg lobes pulled out to the pegs, and a straight neck stub at the top.
- Add an Oak W3 darker spine stripe and 1 px W2 stitch marks.
- The tan oval reads as bread.

**Dear Merchants (6.5).**
- Separate the arrow from the coin by 1 px and centre it above the coin, or set it right of the coin at full
  glyph height. A 3 px wide head and a 1 px shaft, 5 px tall.
- Give the coin a rim (an F5 body, a 1 px W5 inner ring, an F6 top-left glint) so it reads as a coin and not
  a ball.

**Cold Hearths (6.5).**
- Make the arch wider than tall, with a 2 px hearthstone base wider than the arch.
- Draw 2 crossed Ash N5 logs inside, with one N6 ember-dead pixel.
- Add 1 to 2 Frost C5 icicle pixels hanging from the arch lip.
- Add a single 1 px Pewter smoke wisp rising out of the top.
- Now the dark interior with a teal pixel reads as a visor.

**Thin Broth (7.0).**
- Draw the steam as 1 px Pewter N6/Candle wavy lines with no Ink outline. Thin steam for thin broth: one or
  two wisps, about 4 px tall.

**Lean Purses (6.0).**
- Draw the purse, not a drop:
  - a pinched drawstring neck with 2 cord ends (W2);
  - a slumped, creased belly (1 px W2 fold lines);
  - a flat bottom.
- Optionally hang one coin falling from it, or a 1 px moth.

**Ill Omen (5.5).**
- Flip it vertically: heels down (∩). The HUD luck tokens are U (heels up), so the wager glyph must be the
  exact token inverted.
- Move the Arcane A2 drip so it hangs from one heel, 2 px long.
- That single flip is the whole joke. Without it the glyph says "more luck".

**The House's Cut (6.5).**
- Split the coin into two halves with a visible 1 px gap. Drop the right half 1 px, so it reads as cut.
- Give the halves a W5 rim.
- Shorten the blade so it does not run off the coin like a stick. Draw a 6 px Pewter blade with an Ink edge
  and an N8 glint, sitting in the gap.

---

## Summary

| Asset | R1 | R2 |
|:-|:-:|:-:|
| Brawler's Tankard | 5.5 | 7.5 |
| Loose Cobble | 5.0 | 7.0 |
| Quake Gauntlet | 6.0 | 7.0 |
| Blood-Ink Quill | 5.0 | 7.0 |
| Gilded Tooth | 6.0 | 6.5 |
| Apprentice's Slip | 6.5 | 7.5 |
| Iron Kettle Helm | 7.0 | 7.5 |
| Counting Board | 5.5 | 6.5 |
| Hollow Hourglass | 7.0 | 7.5 |
| Moneylender's Scale | 7.5 | **8.0** |
| Warden's Buckler | 6.5 | 7.0 |
| Berserker's Knot | 5.0 | 6.5 |
| Emblem: Gambler / Bruiser / Spellwright / Fumbler / Purse / Bulwark | 7.0 / 4.5 / 6.5 / 3.5 / 4.0 / 6.5 | **8.0** / 6.0 / 6.5 / 5.5 / 6.5 / 7.0 |
| HUD build badge | 6.0 | **8.0** |
| Tier flourish / set-rule card | 5.5 | 7.0 |
| Keepsakes: Towel / Whetstone / Bone Die / Lockpick / Fork / Mitt | 7.0 / 6.0 / 5.5 / 5.0 / 5.0 / 4.5 | 7.0 / 6.0 / 6.5 / 6.5 / 7.5 / 6.5 |
| Bond pips | 6.5 | 7.5 |
| Travel light | 5.0 | 7.0 |
| HUD keepsake locket | 5.5 | **8.0** |
| Wagers: Champions / Boss Forms / Escort / Hides / Merchants / Cold Hearths / Broth / Purses / Ill Omen / Cut | 6.0 / 7.5 / 4.0 / 6.0 / 5.0 / 5.0 / 6.5 / 6.5 / 6.0 / 4.5 | **8.0** / 7.5 / 6.5 / 6.5 / 6.5 / 6.5 / 7.0 / 6.0 / 5.5 / 6.5 |

**Verdict: 6 items ship this round:**
- Moneylender's Scale;
- the Gambler emblem;
- the HUD build badge;
- the HUD keepsake locket;
- the Champions glyph.

Everything else returns to clean-up.

### Top fixes, in priority order
1. **Meaning errors.**
   - Flip Ill Omen to heels down.
   - Recolour the Fumbler frame off Lichen L3 and the Bruiser frame off Ember red F3.
   - Remap the Knot off F3.
2. **Look-alikes.**
   - Knot: awareness ribbon.
   - Tooth at 16 px: mushroom.
   - Dear Merchants: bomb.
   - Lean Purses: pear.
   - Purse emblem: chick.
   - Towel: shirt.
   - Travel light and the Quill: the same feather.
   - Whetstone: twins the Chipped Whetstone relic.
3. **Redraw the 16 px and 1x versions.**
   - Counting Board.
   - Buckler (make it round).
   - Kettle Helm (dome proportion).
   - Lockpick (2 px shaft).
   - Spellwright small (butterfly).
4. **Charm and accent.** Give the Whetstone, Lockpick, Quill, Gauntlet and Cobble one warm focal detail and
   one story detail each, as the approved set has. Put the foam back on the bond pips.
5. **Flourish.** Draw a real 5 x 5 burst. Cut the card to 2 lines and time it out. Capture the flash frame as
   evidence.
