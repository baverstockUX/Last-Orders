# Icon critique, round 1 (senior art critic)

Date: 2026-12-07. Scored against `design/art/art-bible.md` sections 3, 4.1 to 4.3, 4.6, 7 (HUD visuals,
icons) and 8.2, and Appendix A. Ship bar: 8.0 overall from every critic (Appendix A).

## Method

- Read every evidence image named in the brief at 1x and cropped/zoomed (nearest neighbour, 4x to 12x).
- Loaded the 12 new relic sources from `assets/art/icons/relics/` (24x24 and 16x16) and checked them by
  script: palette against the 32 master colours plus ramps H/M/T/V, colour count, binary alpha, and
  whether every edge pixel is Ink N1.
- Compared with existing approved relics: Croupier's Marked Card, Edric's Signet, Gnawed Crown, Heart
  of the Hearth, Leaky Coin Purse, Snake Eyes Charm, Cellar Lantern, Dicer's Glove, Iron Knuckles,
  Tavern Tankard, The Loaded Die, Choir Tuning Fork.
- Keepsake icons, build emblems, pips and wager glyphs were judged only from the screenshots: I did not
  find their source PNGs under `assets/art/`. So I could not run palette or alpha checks on them.

### Automated results for the 12 new relics (all 24 files)

| Check | Result |
|:-|:-|
| Palette | Pass. Every pixel is a master colour and no accent ramp is used. |
| Alpha | Pass. Alpha is 0 or 255 only. |
| Outer outline | Pass. Every edge pixel is Ink N1. |
| Colour count (cap of 8, section 7) | Over the cap at 24 px: Hollow Hourglass 10, Blood-Ink Quill 10, Counting Board 9. Every 16 px version is within 8. Some older 24 px relics are also over 8 (Tavern Tankard 10, Marked Card 10), so ask the art director whether the cap covers 24 px at all. |

The technical side is clean. The weaknesses are in drawing, readability and consistency, not in the
pipeline.

### The main gap against the existing set

The approved relics (Tavern Tankard, Dicer's Glove, Cellar Lantern, Leaky Coin Purse, Heart of the
Hearth) share four things:
1. each object is a clear material (wood, leather, gold, glass) shaded with 3 tones plus a highlight;
2. a warm accent is the focal point;
3. one story detail (a coin falling out, a lit wick, foam spilling);
4. a 3/4 view with some depth.

Most of the new batch has none of these. Six of the 12 are mainly Ash, Pewter and Bone grey (Tankard,
Cobble, Gauntlet, Tooth, Helm, Slip). They look flat, almost front-on, and read as one grey family.
On a relic shelf next to the old icons they will look like placeholders.

---

## A. New relic icons (24 px / 16 px)

| Icon | Score | Verdict |
|:-|:-:|:-|
| Brawler's Tankard | 5.5 | Duplicates the existing Tavern Tankard concept, but weaker |
| Loose Cobble | 5.0 | Reads as a lumpy potato or a grey face |
| Quake Gauntlet | 6.0 | Reads as a bucket or bin, not a fist |
| Blood-Ink Quill | 5.0 | No feather vane: reads as chopsticks or tweezers |
| Gilded Tooth | 6.0 | Tooth is grey metal; the gold cap is a crown copy |
| Apprentice's Slip | 6.5 | Competent paper, but generic |
| Iron Kettle Helm | 7.0 | Best grey icon; the 16 px version is lopsided |
| Counting Board | 5.5 | Abacus at 24 px; noise at 16 px |
| Hollow Hourglass | 7.0 | Reads at once; framed like a painting |
| Moneylender's Scale | 7.5 | Clear and charming; only one material |
| Warden's Buckler | 6.5 | Reads at 24 px; at 16 px the shape turns into a diamond |
| Berserker's Knot | 5.0 | Red scribble; the rope is not drawn |

Batch mean: 6.0. No icon reaches the 8.0 bar.

### Brawler's Tankard: 5.5
- **Concept clash.** The existing Tavern Tankard is a wooden tankard with foam. A grey tankard with
  foam beside it will be mistaken for it in the relic bar. Pick one of two fixes:
  - (a) Make this a dented pewter tankard: a 2 px dent notch in the right body outline, and a crack
    across one band.
  - (b) Make it a tankard held in a fist: four Tan W4 knuckles over the body, 1 px Oak W3 shadow
    under each.
- **Banding.** The body is four horizontal Ash/Pewter stripes of equal height. That is the banding
  section 8.2 forbids, and it reads as a barrel, not metal.
  - Use one pewter ramp instead: N5 shadow on the left and the underside, N6 mid, N7 lit band, and a
    single N8 highlight column 2 px in from the left edge.
  - Keep at most 2 hoops, in Dusk N4.
- **Foam.** The foam (N7/N8) is as bright as the body highlight, so the top is lost.
  - Drop the body's lightest tone to N6.
  - Add a 2 to 3 px foam drip over the lip on the right. This is the existing tankard's charm, and
    the new one has no story detail.
- **16 px.** The handle merges with the body. Leave a 1 px gap of transparency inside the handle loop.

### Loose Cobble: 5.0
- The two crack marks (a "<" and a "\\") sit side by side like eyes and a mouth, so it reads as a
  face. Replace them with one jagged crack from the top edge to the centre, Ash N5 with a Dusk N4 core,
  stepping 1, 2, 1.
- **Shape.** A cobble is a squared setts stone. Redraw it as a chamfered rectangle in 3/4 view:
  - a lit top face in N7;
  - a front face in N6;
  - a shadow side in N5;
  - Ink below.

  This is the Act 1 "squat rectangle, rough broken edges" shape language (section 3). Right now it is
  a round blob.
- **Story.** Add a mortar crumb or a 2 px chip missing from one corner, so it says "loose".
- **Moss.** The two moss tufts are flat L2 discs with a 1 px L1 edge.
  - Give each 3 tones (L1 underside, L2 body, L3 single top pixel).
  - Move them into the seams. Moss grows in cracks, not on the corners.
- **16 px.** There is an orphan 1 px nub hanging under the bottom outline. Remove it. The crack marks
  become noise at this size: keep only one 2 px crack.

### Quake Gauntlet: 6.0
- **No thumb, no knuckles.** The three vertical finger plates plus a cuff read as a bin or a toast
  rack.
  - Add a thumb plate crossing the front at a diagonal (Pewter N6 with an N7 top edge).
  - Make a stepped knuckle row 2 px proud of the fingers. Compare the clear knuckle row of the existing
    Iron Knuckles.
- **Quake lines.** These are three 1 px Ink diagonals floating outside the silhouette, under the base.
  They look like stray marks (orphan pixels, section 8.2), and they vanish at 16 px.
  - Replace them with a ground crack under the fist: a 2 px Ink zigzag joined to the bottom outline.
  - Add 2 to 3 debris chips in Ash N5 with Ink outlines.
  - Or add a Flame F4/Gold F5 impact spark at the knuckles. That would also give the icon the warm
    focal point it lacks.
- **Cuff.** The cuff stripe (Straw W6 over Oak W3) is the only warm colour, and it is in the least
  important place. Move the warm accent to the impact.

### Blood-Ink Quill: 5.0
- **No vane.** The feather is two parallel N7/N8 shafts, so it reads as chopsticks, tweezers or a
  tuning fork. A quill needs a vane: a leaf shape 4 to 5 px wide at 24 px.
  - Bone N7 body, Pewter N6 on the underside, a Candle N8 rachis line.
  - 2 or 3 notches cut into the outline for barbs.
- **Ink drop.** The blood drop (F1/F2/F3) is good: keep it. Shape it as a teardrop that clearly falls
  from the nib, with a 1 px gap between nib and drop, and a Candle N8 1 px glint.
- **Nib.** The nib and the Honey/Tan grip are mushy. Give the nib a clean Pewter N6 point with a 1 px
  Ink slit, and the grip 2 tones only.
- **Colours.** It has 10 colours at 24 px. Drop the extra mid-tones to get to 8.
- **16 px.** The feather is a 2 px stripe that blends into the outline. Widen the vane to 3 px.

### Gilded Tooth: 6.0
- **Material.** The tooth is Pewter/Ash, so it reads as an iron stool or a robot leg. A tooth is
  Bone: N7 body, N6 shadow side and between the roots, N8 highlight top-left, and Ash N5 only in the
  root gap.
- **Gold cap.** It has three spikes, which copies the Gnawed Crown silhouette in the same relic bar.
  - Make it a smooth gold cap that hugs the crown of the molar: a rounded top, Gold F5 body, Flame F4
    underside, a Spark F6 2 px highlight.
  - Add a dull Oak W3 seam line where the gold meets the enamel.
- **Story.** Add 1 px of Oak W3 decay or a Dark oak W2 chip on one root, so it is a tooth someone
  lost.
- **16 px.** The cap is nearly half the height. Reduce it to 4 px so the tooth body reads.

### Apprentice's Slip: 6.5
- Clean, readable paper, but generic. It stands too close to Merchant's Ledger Page and Receipt in Full
  in the same set.
- **Differentiate:**
  - Make it a narrow torn strip, not a full sheet: about 10 x 20 px at 24, rotated about 15 degrees
    with a stepped 1/2 edge.
  - A ragged torn top edge (2 px zigzag in Honey W5 per the parchment spec).
  - 2 lines of scrawl.
- **Material.** The paper is Bone/Pewter (grey). Parchment in this game is Straw W6 with Honey W5 and
  Tan W4 edges (section 7). Recolour it so it stops reading as metal.
- **Seal.** The Arcane seal (A2/A3) is 3 x 3 px. Make it 4 x 4 with a round outline, and add a 1 px
  Arcane-deep A1 drip below it.
- **16 px.** The seal is a single pixel. Make it 2 x 2.

### Iron Kettle Helm: 7.0
- Best of the grey group: the brim and band read at once.
- **Fixes:**
  - The 16 px version has a lopsided dome. The left half has a 2 px step and the right a 1 px step
    with a notch: mirror the dome.
  - At 24 px the brim's underside is the same Ash as the dome shadow. Put Dusk N4 under the brim, so
    the top light (section 4.6) shows the brim casting shadow on itself.
  - Add 2 to 3 rivets along the band (1 px Bone N7 with an Ash N5 shadow pixel), and one 2 px dent in
    the dome outline, to give it character.
  - The Straw/Oak band is the only warm accent. It is fine, but swap the Straw for Honey W5 so it reads
    as leather, not gold.

### Counting Board: 5.5
- **24 px.** It reads as an abacus. But the beads are dumbbell shapes in three different reds and
  golds (F3, F4, F5, F6) with no row logic, so it looks like fire in a box.
  - Use one bead colour per row: row 1 Honey W5, row 2 Oak W3, row 3 Gold F5.
  - Give each bead a 2 x 3 px oval with a lit top pixel.
  - Draw the rods as visible 1 px Dusk N4 lines across the full width.
- **16 px.** Fails: it is abstract orange blocks. Redraw it rather than downscale:
  - 3 rods;
  - 2 beads per rod, 2 x 2 px each;
  - a 1 px frame;
  - no other detail.
- **Frame.** The square oak frame is the same as Hollow Hourglass. Tilt the board to 3/4 (a 2 px
  thicker bottom rail in Dark oak W2) so the two do not twin.
- **Colours.** It has 9 colours at 24 px. Trim to 8.

### Hollow Hourglass: 7.0
- Reads at once, and the Frost/Ice glass with Arcane sand is a nice, unexpected choice.
- **Fixes:**
  - It is enclosed in a full square picture frame, which turns it into a painting of an hourglass.
    Draw an hourglass stand instead: a top plate and a bottom plate (Oak W3, 2 px tall, 1 px wider than
    the glass each side) joined by two 1 px turned posts. That frees the side bays and kills the twin
    with Counting Board.
  - "Hollow" is not shown. Leave the top bulb empty: Soot interior with a single Ice C6 glint. Make
    the bottom bulb only a third full.
  - It has 10 colours. Merge the two lighter glass tones.
  - At 16 px, the frame takes 30% of the area. With the stand redesign, the glass can grow to 8 px
    wide.

### Moneylender's Scale: 7.5
- Strongest of the set: a clear silhouette at both sizes, charming coin piles, good symmetry.
- **Fixes to reach 8:**
  - The whole icon is one Honey/Tan ramp, so the beam, post and pans merge in value. Make the post and
    beam Dark oak W2 to Oak W3 (wood), and keep the pans brass (Honey W5 with a Straw W6 top lip).
  - Tip the beam by 1 px so one pan sits lower. A moneylender's scale should be rigged, and that one
    pixel adds the story.
  - The coins are Gold F5 blobs. Add a Spark F6 top pixel to each pile and one coin edge-on.
  - At 16 px, the pans merge with the coin piles into "E" shapes. Drop the piles to 1 px tall Gold
    rows on top of 1 px pans.

### Warden's Buckler: 6.5
- **Interior lines.** The cross braces are drawn in Ink N1. Section 8.2: interior lines use the darkest
  tone of the local material, never Ink. Use Char W1 for the gaps between planks and Ash N5 for any
  iron strap.
- **Boss.** The boss (Pewter with an Ice glint) is good. Add a 1 px N7 top highlight and an N5 bottom
  shadow, so it domes under the top light.
- **Rim.** Add an iron rim: a 1 px Ash N5 ring inside the Ink, lit Pewter N6 on the top arc. A
  warden's shield should look banded and defended. Now it reads as a wooden barrel lid.
- **16 px.** The silhouette becomes a diamond/octagon with 45 degree sides. It must stay round:
  - use a 3, 2, 1, 1 step on each quarter;
  - drop the Ink cross;
  - keep only the boss and a 1 px rim.

### Berserker's Knot: 5.0
- **Not rope.** It is 4 colours of flat Ember red/Flame loops with no twist, so it reads as a scribble
  or a pretzel with a stick.
  - Rope needs a diagonal twist texture: alternating 1 px F4 and F2 strokes at 45 degrees along each
    strand.
  - Make the strand 3 px wide with a lit top edge.
- **Crossings.** Where strands cross, the one in front must break the one behind with a 1 px gap of
  the darker tone. Now they merge, so the knot cannot be read.
- **Semantic.** Ember red F3 is the enemy-tell and hostile colour (section 4.3). The main body of a
  player relic should not be F3. Make the rope Blood F2 to Flame F4 with an F3 shadow only, or use
  Wine F1 to F3 with a Gold F5 binding wrap as the accent.
- **Shapes.** The two loose stick ends (top-right, bottom-left) read as a skewer. Make one a frayed end
  (2 to 3 px fan) and tuck the other into the knot.
- **16 px.** Unreadable. Redraw it as a single overhand loop with two ends, not a downscale.

---

## B. Build family emblems (6)

These are flat, single-fill glyphs with an Ink border and no shading. Flat is acceptable for a HUD
emblem, but then each must be a perfect silhouette, and three are not. They also break the "one colour
accent on Soot ink" rule for map icons (section 7), and they do not share a frame. Score as a set:
**5.5**.

| Emblem | Score | Issue and fix |
|:-|:-:|:-|
| The Gambler (die) | 7.0 | Clear d6 face. The Spark F6 fill is the natural 20 colour (4.3). Use Bone N7 with Soot pips (the Bone die standard), and give the emblem's frame the family colour. Add 1 px of Pewter shading on the right and bottom edges so it matches the 3/4 relics. |
| The Bruiser (fist) | 4.5 | Reads as a red mitten or crown. The fingers are four Ink stripes on top, and the thumb is a lone Ink dash. Redraw it as a side-on clenched fist: four stepped knuckles, a thumb wrapped across the front in a darker tone, and Tan/Honey skin. Fill colour: Ember red F3 is the hostile semantic, so use Flame F4 (the Might stat colour, which fits a brawler). |
| The Spellwright (book) | 6.5 | Reads as an open book, but the page lines are Ink blocks, so at 1x it reads "BB". Use 1 px Arcane-deep A1 lines, and add a 1 px Arcane light A3 spark above the spine. |
| The Fumbler (boot?) | 3.5 | A green "L" block reads as a Tetris piece, a boot or a chair. Lichen L3 is the heal and success colour, which is the opposite of fumbling. Make it a cracked d20 or a dropped tankard on its side (spilling) in Pewter N6/Ash N5 (the fumble semantic, 4.3). |
| The Purse (coin "C") | 4.0 | Reads as the copyright symbol, a legal mark in a game UI. Replace it with a coin-purse silhouette (a drawstring neck and a round belly) or a stack of 3 coins. Honey is fine; add a Gold F5 coin peeking out. |
| The Bulwark (shield) | 6.5 | A clear heater shield. The Ink cross reads as a Templar/crusader mark. Use a horizontal band and a central boss instead, and add a 1 px top-lit edge. |

The small sizes (about 8 to 10 px) of Bruiser, Fumbler and Purse are illegible. Every emblem needs a
hand-drawn small version, not a downscale.

## C. HUD build badge

### hud_badge.png: 6.0
- **No panel.** The badge ("die + The Gambler + pips") floats over the brick wall. Every other HUD
  element sits on a panel, on the bar frame, or in a slot.
  - Put it on a small oak tag: the 9-slice panel, 1 px Ink outer, Soot fill, Honey top highlight. The
    UI shape language (section 3) is chamfered rectangles with brass studs.
  - Its text is already Spark-coloured with an outline, so the panel is about cohesion, not contrast.
- **Pips.** The progress pips after the name are 2 to 3 px squares (one filled, one hollow). They are
  too small to read as progress, and they do not match the tankard bond pips.
  - Use 4 x 4 pips with an Ink outline: filled Gold F5, empty Dusk N4.
  - Or reuse the bond-pip language (a mini emblem per step).
- **Emblem size.** The die emblem is about 9 px, smaller than the 10 px cap height of the text beside
  it. Use the 16 px emblem.

### hud_flourish.png: 5.5
- The tier-up flourish is three lines of Candle text, right-aligned, with no backing. It sits over the
  playfield's upper right, where enemies on high ledges appear. Readability depends on an outline
  alone.
- **Fixes:**
  - Give it a parchment or oak card that swings in (`ui.panels` motion), and show it for a fixed time.
  - Keep it no wider than the relic column, and wrap to 2 lines.
  - Colour the rule word ("Hot streak") in the family colour, with the rest in Candle.
- **The "flourish" is not visible.** Nothing in the frame marks the event, so it is just text.
  - Add a one-frame Candle flash on the badge.
  - Add a 4-ray Gold spark on the new pip (a smaller cousin of the crit starburst, 4.3).
- **Relic slot.** The third relic slot (orange frame) holds an icon (a box with a white object) that
  is muddy at 1x. The slot itself is fine.

## D. Keepsake icons and bond pips (bond_icons.png)

The keepsakes are drawn flat and front-on, without the 3/4 view or light the relics have. They also
come in a third size (about 20 px in the card, about 8 px in the corner badge).

| Keepsake | Score | Issue and fix |
|:-|:-:|:-|
| Mara's Bar Towel | 7.0 | Reads as a striped towel, and the fringe is a nice touch. Drape it: put a 2 px fold over an implied bar edge, with a Pewter shadow under the fold, so it is not a flag. The red stripes (F2) are fine. |
| Brenna's Whetstone | 6.0 | The steel and blue lozenge reads as a pill or a hot dog. A whetstone is grey or tan stone: use Ash N5/Pewter N6 with a Bone N7 worn top face, plus a 1 px chip or a worn saddle in the middle. The yellow "+" sparkle copies the heal "+" glyph (4.3). Use a 4-point star (a 1 px cross with a gap in the centre) or a 2 px Candle glint on the edge. |
| Ysolde's Bone Die | 5.5 | A flat square with 3 diagonal pips and no shading. The relic set's dice (Loaded Die, Weighted Die, Ysolde's Shaved Die) are 3/4 with 3 tones. Show the top and right faces (N7 top, N6 right, N8 corner glint), with pips on two faces. Ysolde's identity colour is Velvet (5.3, 7): put 1 to 2 px of Velvet V3 on the pips or the edge so it is hers. |
| Pip's Bent Lockpick | 5.0 | The round brown handle with an orange dot reads as a banjo or a ladle, and the pick is straight, so "bent" is not shown. Use a ring handle (a 4 x 4 Pewter loop, hollow) and a shaft with a 90 degree kink and a 2 px hook tip. Use one metal ramp (N5 to N7), not Steel blue. |
| Tobin's Cracked Tuning Fork | 5.0 | Same silhouette as the existing Choir Tuning Fork relic. "Cracked" is not shown. Add a 1 px Ink zigzag crack down one tine, with that tine 1 px shorter (snapped). Add a Honey W5 cloth wrap on the handle so it is Tobin's, not the choir's. The label "Tobin's Cracked Tuning..." also overflows the card: that is a UI bug, not art. |
| Hal's Cinder Mitt | 4.5 | At both sizes it reads as a dog's head in profile: the cuff is the collar and a dark pixel is the eye. It also twins with the existing Dicer's Glove. Show an open palm or clear fingers (4 stepped finger tips), char it (Char W1 scorch patches with Flame F4 ember pixels in the scorch), and move the sparks from above the "head" to rise off the fingertips. |

**Corner mini-icons (about 8 px, bottom-right of each card).** Shrunk smudges: the whetstone, lockpick
and mitt are unreadable. Either draw dedicated 12 px versions or drop the mini-icon. The card already
shows the large one.

### Bond pips (tankard pips, 1x and 2x): 6.5
- **Good:** the concept fits (a tankard for each bond step). The filled Honey/Flame mug with Candle
  foam reads at 2x.
- **Fixes:**
  - **Silhouette.** The filled mug has no handle (it is lost into the Ink drop shadow), while the empty
    mug is all handle-and-outline. The silhouette changes between states. Draw the handle on the filled
    mug (1 px Oak W3 loop).
  - **Contrast.** The empty mugs are Ash N5 outline on Soot, about 2:1, and read as nothing at 1x.
    Use Dusk N4 fill with a Pewter N6 outline.
  - **At 1x.** The pips are 4 px wide and read as dots. Bump them to 6 x 7.
  - **Spacing.** The spacing between pips is uneven at 1x: look at the "2 filled, 2 empty" state.
    Space them evenly.

### "Travel light" empty ring: 5.0
- A plain grey circle that says "missing", not "chosen to travel light".
- Draw an empty hook or an empty satchel outline in Pewter N6, or a 1 px dashed ring with a small
  Candle feather.

## E. HUD keepsake badge (hud_keepsake_badge.png): 5.5

- **Frame.** The keepsake slot (top right, left of the relic slots) is a 1 px Honey outline square
  that floats with a transparent gap around the icon. It looks unfinished next to the relic slot to
  its right, which has a filled frame and a colour bar.
  - Give the slot the same frame structure as the relic slots: Ink outer, Soot fill, and a Honey or
    Hearthlight H5 "bond" frame colour to separate it.
  - Or make it a round locket frame (keepsakes are personal). That would separate it from relics by
    shape, not only colour.
- **Size.** The die inside is about 8 px. It is unreadable at 1x and has the same flat-square issue as
  in D. Use the 16 px keepsake icon.
- **Placement.** The slot touches the top edge of the relic slot row but is offset vertically by 2 to
  3 px. Align the tops.

## F. House Stakes wager glyphs (stakes_panel.png)

The brief says 8 glyphs; the board shows 10 rows. All 10 are scored. The glyphs sit well on the oak
rows with brass studs. As a set: **5.5**.

| Wager | Score | Issue and fix |
|:-|:-:|:-|
| Champions (red shield, white cross) | 6.0 | A white cross on red reads as a first-aid or medkit sign, which in games means healing. The elite marker in this game is the horned crest and a Gold rim (4.3). Put a horned crest or a Gold F5 star on the shield, and keep the shield Wine/Blood. |
| Boss Forms (crown) | 7.5 | Clear. Add a Wine F1 gem pixel on the centre point and a Flame F4 shadow row at the base. It is close to the Gnawed Crown relic, but acceptable in a different screen. |
| Champion Escort | 4.0 | Two tiny shapes (a grey arrowhead and a mini shield) do not read at all. Use a large shield with 2 small ones behind it (offset 3 px, Dusk N4), meaning "a champion with an escort". |
| Thick Hides | 6.0 | A blue heart reads as health or mana, not hide. Use a hide or pelt shape (stretched leather with 4 pegged corners, Oak W3/Tan W4) or a heart with a stitched patch. Steel blue is not a hide colour. |
| Dear Merchants | 5.0 | The plain gold coin is identical to the HUD gold icon, so it reads as "gold", not "prices up". Add an up arrow (Ember-free: Candle N8 with Ink outline) beside the coin, or show a price tag with the coin. |
| Cold Hearths | 5.0 | The teal drop copies the HUD mana drop icon exactly (top left of the HUD). Use a hearth arch with a dead, grey fire (Ash logs, one Frost C5 pixel of frost), which matches the map's Hearth icon (a flame in an arch, section 7). |
| Thin Broth | 6.5 | A bowl with steam reads. The steam is two "<" chevrons, which look like a rewind button. Use 2 wavy 1 px lines (step 1, 1). Show the broth as one thin Honey line at the bottom of an almost empty bowl. |
| Lean Purses | 6.5 | Clear purse. Make it visibly thin and empty: a narrower belly, a slumped top, and no coin, or a single 1 px coin. |
| Ill Omen (inverted horseshoe) | 6.0 | A good idea (a horseshoe upside down means bad luck), but the drawing is a plain grey arch that reads as a magnet or a doorway. Add 3 nail holes per arm (Ink), widen the heel ends, and use Pewter iron with an Ash shadow. Add a 1 px Arcane A2 or Ember drip, or a crack, to say "omen". It must also be distinct from the HUD's luck horseshoes, which point up. That contrast is the point, so make the shape identical to those, inverted. |
| The House's Cut | 4.5 | A thin diagonal blue line reads as a stick or a pen. Use a knife cutting a coin in half (2 coin halves 1 px apart, Gold F5, with a Pewter blade over them), or a coin with a wedge missing. |

**General note for the glyphs.** Several are 1 px line art (Escort, Ill Omen, House's Cut) next to
filled shapes (coin, shield, heart). Unify them: all filled silhouettes with an Ink outline and 2 to 3
tones, as the relic icons do.

---

## Summary

| Asset | Score |
|:-|:-:|
| Brawler's Tankard | 5.5 |
| Loose Cobble | 5.0 |
| Quake Gauntlet | 6.0 |
| Blood-Ink Quill | 5.0 |
| Gilded Tooth | 6.0 |
| Apprentice's Slip | 6.5 |
| Iron Kettle Helm | 7.0 |
| Counting Board | 5.5 |
| Hollow Hourglass | 7.0 |
| Moneylender's Scale | 7.5 |
| Warden's Buckler | 6.5 |
| Berserker's Knot | 5.0 |
| Build emblems (set) | 5.5 (Gambler 7.0, Bruiser 4.5, Spellwright 6.5, Fumbler 3.5, Purse 4.0, Bulwark 6.5) |
| HUD build badge | 6.0 |
| HUD tier flourish | 5.5 |
| Keepsakes | Towel 7.0, Whetstone 6.0, Bone Die 5.5, Lockpick 5.0, Tuning Fork 5.0, Cinder Mitt 4.5 |
| Bond pips | 6.5 |
| Travel light ring | 5.0 |
| HUD keepsake badge | 5.5 |
| Wager glyphs (set) | 5.5 (Champions 6.0, Boss Forms 7.5, Escort 4.0, Thick Hides 6.0, Dear Merchants 5.0, Cold Hearths 5.0, Thin Broth 6.5, Lean Purses 6.5, Ill Omen 6.0, House's Cut 4.5) |

**Verdict: nothing in this round ships (bar: 8.0).**

### Top fixes, in priority order
1. **Semantic and icon collisions.** These will confuse players at once:
   - The Purse reads as a copyright symbol.
   - Fumbler uses the heal green.
   - Champions uses a medkit cross.
   - Cold Hearths copies the mana drop.
   - Dear Merchants copies the gold coin.
   - Brenna's sparkle copies the heal "+".
   - Brawler's Tankard and Tobin's fork duplicate existing relics.
   - Hal's mitt reads as a dog head.
2. **Redraw the 16 px versions by hand.** Counting Board, Berserker's Knot, Loose Cobble and the
   Buckler (whose 16 px shape turns into a diamond) fail as downscales.
3. **Bring the grey six up to the existing set.** That means material ramps (Bone for the tooth,
   parchment Straw for the slip, real pewter shading for the tankard), one warm focal accent and one
   story detail each. The main specific fixes:
   - a quill vane;
   - a fist and thumb on the gauntlet;
   - rope twist on the knot.
4. **Fix the rule violations:**
   - no Ink interior lines (the Buckler braces, emblem details);
   - no banding (the Tankard);
   - no orphan pixels (the Cobble nub, the Gauntlet quake lines);
   - trim the Hourglass, Quill and Board to 8 colours.
5. **HUD.** Put the build badge and the flourish on oak or parchment panels. Make the build pips 4 px
   or larger. Give the keepsake slot a real frame (a locket shape) matching the relic slots. Draw the
   keepsakes in 3/4 with 3 tones, as the relics are.
