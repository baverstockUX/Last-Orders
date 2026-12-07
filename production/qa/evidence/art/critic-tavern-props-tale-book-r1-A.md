# Critic A verdict: tavern props and tale book, round 1

> **Critic**: A (art director, strict)
> **Date**: 2026-12-07
> **Scored against**: `design/art/art-bible.md` sections 1, 2, 3, 4, 6, 7, 8 and Appendix A
> **Inputs**: the PNGs on disk and the round 1 evidence folders only. No notes, prompts, scripts or
> earlier verdicts were read.
> **Rubric**: criteria 1 to 8 and 10, still assets, overall = mean of the nine. Ship = overall 8.0 or
> better and no criterion below 6.

## Verdict in one line

**Nothing ships this round.** No asset reaches 8.0. The closest are the tale book rule (7.44), the
"A Debt Called In" vignette (7.44), the tale notes (7.33) and the "Founder's Stake" vignette (7.33).
Six assets or groups also have at least one criterion below 6.

## Automated measurements (Python and PIL, scratch in `/tmp/criticA/`)

| Check | Result |
|:-|:-|
| Palette lock (master 32 plus at most one accent ramp) | **Pass on every file.** No off-palette pixels. Props use H or V only; book parts use master plus H. |
| Alpha binary (0 or 255) | **Pass on every file.** |
| Size versus name | **Fail on all four page corners**: named `_26x26`, files are **24 x 24**. Every other file matches its name. |
| Ink outer outline (share of edge pixels that are N1) | Props 97 to 100%. Spread 0% (edge is W2). Page corners 67% (the diagonal is not Ink). Rule 0% (acceptable for ink on paper). Vignettes 0% (acceptable as printed plates). |
| Single-pixel orphans (no same-colour 4-neighbour) | Kegs 18, ghost table 7, each tale note 9, spread 69, seal 27, **each corner 46**, dresser 5, bell 3, Ysolde table 3 (plus detached Ink islands, see below). |
| Speckle in vignettes (same-colour clusters of 2 px or fewer) | 334 to 515 per vignette. 1 px orphans have been stripped (0 or 1 each) but the noise survives as 2 px flecks. |
| Stray colours | Dresser: 2 px of Blood F2 at (1,127) and (1,128) on the left foot. Dresser also brings in the Stone ramp (C2, C3) for one plate. |
| Text contrast on Straw W6 | Body Soot N2 11.9:1; title Char W1 10.1:1; subheads Oak W3 4.4:1 (just under 4.5:1); Blood F2 bullets 6.8:1. |

## Score table

Key: 1 Palette, 2 Silhouette, 3 Scale and technical fit, 4 Outline, 5 Cleanliness, 6 Light and
material, 7 Value in context, 8 Set consistency, 10 Originality and world fit.

### Lane 1: tavern props

| Asset | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 10 | Overall | Ships? |
|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-|
| Dresser `prop_tavern-dresser_84x132` | 7 | 8 | 8 | 7 | 6 | 7 | 7 | 7 | 7 | **7.11** | No (under 8.0) |
| Keg stack `prop_tavern-kegs_116x66` | 8 | 8 | 7 | 7 | 7 | 7 | 6 | 8 | 7 | **7.22** | No (under 8.0) |
| Ysolde's fortune table `prop_ysolde-table_55x40` | 6 | 6 | 8 | 6 | **5** | 6 | 7 | 6 | 6 | **6.22** | No (criterion 5 below 6) |
| Founder's portrait `prop_founder-portrait_39x54` | 7 | 6 | 8 | 6 | **5** | 6 | 6* | 6 | 7 | **6.33** | No (criterion 5 below 6) |
| Ghost table `prop_ghost-table_53x30` | 7 | 8 | 7 | 7 | 7 | **5** | 7 | 6 | 6 | **6.67** | No (criterion 6 below 6) |
| Cellar bell `prop_cellar-bell_14x18` | 8 | 8 | 8 | 7 | 8 | **5** | 6 | 8 | 7 | **7.22** | No (criterion 6 below 6) |
| Croupier card `prop_croupier-card_12x16` | 7 | 6 | 8 | 7 | 7 | 6 | 6* | 7 | 6 | **6.67** | No (under 8.0) |
| Tale notes, group (`prop_tale-note_0..2` and `-lit`) | 7 | 8 | 8 | 8 | 7 | 6 | 8 | 7 | 7 | **7.33** | No (under 8.0) |

\* The founder's portrait and the croupier card do not appear in any of the five in-game
screenshots. Criterion 7 is scored from the sheets over the dark tavern tone and is provisional;
round 2 evidence must show both in place.

### Lane 2: tale book

| Asset | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 10 | Overall | Ships? |
|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-|
| Spread `ui_tale-book_spread_584x330` | 8 | 8 | 8 | 6 | 7 | 6 | 8 | 7 | 7 | **7.22** | No (under 8.0) |
| Seal `ui_tale-book_seal_30x30` | 7 | 7 | 8 | 7 | 6 | 6 | 7 | 7 | 8 | **7.00** | No (under 8.0) |
| Ribbon `ui_tale-book_ribbon_9x40` | 8 | 7 | 8 | 8 | 8 | **5** | 6* | 7 | 6 | **7.00** | No (criterion 6 below 6) |
| Page corners, group (left, right, `-lit`) | 7 | 7 | **4** | **5** | **5** | 6 | 7 | 7 | 7 | **6.11** | No (criteria 3, 4, 5 below 6) |
| Rule `ui_tale-book_rule_120x5` | 8 | 7 | 8 | 7 | 8 | 7 | 8 | 8 | 6 | **7.44** | No (under 8.0) |
| Vignette: Coalhand's Lantern | 8 | 6 | 8 | 6 | **5** | 7 | 7 | 6 | 6 | **6.56** | No (criterion 5 below 6) |
| Vignette: Dealer's Shadow | 8 | **4** | 8 | **5** | 6 | **5** | **5** | 6 | 6 | **5.89** | No (four criteria below 6) |
| Vignette: A Debt Called In | 8 | 8 | 8 | 7 | 6 | 8 | 8 | 7 | 7 | **7.44** | No (under 8.0) |
| Vignette: The Drowned Choir | 8 | 7 | 8 | 6 | **5** | 7 | 7 | 6 | 8 | **6.89** | No (criterion 5 below 6) |
| Vignette: The Ember Wedding | 7 | 7 | 8 | 6 | **5** | 7 | 7 | 6 | 7 | **6.67** | No (criterion 5 below 6) |
| Vignette: The Founder's Stake | 8 | 8 | 8 | 7 | 6 | 7 | 8 | 7 | 7 | **7.33** | No (under 8.0) |
| Vignette: The Missing Brewer | 8 | 7 | 8 | 6 | **5** | 7 | 7 | 6 | 8 | **6.89** | No (criterion 5 below 6) |
| Vignette: Rat Court | 8 | **5** | 8 | **5** | **4** | 6 | 6 | 6 | 6 | **6.00** | No (three criteria below 6) |
| Composed screen (open, page 2, turning, told) | 8 | 8 | 7 | 7 | 7 | 6 | 8 | 6 | 7 | **7.11** | No (under 8.0) |

\* The ribbon does not appear in any of the four composed screenshots, so it cannot be judged in
context. Criterion 7 is provisional.

## What works

- **Palette discipline is good across both lanes.** Every file passes the lock, alpha is binary,
  and the vignettes hold to a strict four-step W1 to W4 ramp, which makes them sit on the Straw
  page like printed plates rather than pasted pictures.
- **The book reads as a book at a glance**, and its hierarchy is right: blackletter title, then
  the vignette, then Soot body text, then one strong orange "Tell this tale" call to action.
  Body text on Straw is 11.9:1. The ledger-style Blood margin rule is a good diegetic touch that
  ties it to Tobin's Ledger.
- **Kegs and notes read well in place.** In `ingame_x450` and `x150` the three notes on the wall are
  instantly legible as pinned tales, and the keg stack in `x1050` has a convincing tavern weight.
- **The seal's tankard emblem** is the right idea: it says "the Flagon" without words.
- **"A Debt Called In" and "The Founder's Stake"** are clear, well composed plates with a single
  readable subject.

## Fixes, asset by asset (everything under 8.0)

### Dresser (7.11)
1. Delete the two Blood F2 pixels at (1,127) and (1,128) on the left foot; repaint as Char W1 to
   continue the foot shadow.
2. **Wood grain is AI streaking, not a material ramp.** The carcass and doors are a dense rain of
   1 px W1, W2 and W4 vertical streaks. Repaint each panel as three flat bands: W3 body, W2 shadow
   under each shelf lip and down the inner stiles, W4 on the top edge of each moulding, and at most
   three or four 2 px W1 grain knots per door. This alone lifts criteria 5, 6 and 8.
3. The blue-patterned plate (top shelf, right) is the only Stone ramp use and reads as a smear.
   Either recolour it to the Pewter plates (N5, N6, N7 with one N8 glint) or make the pattern a
   clean 2 px ring of C3 around a C4 centre.
4. The tilted grey jug at the right of the bottom shelf reads as a rotated sprite floating off the
   shelf. Stand it upright, base on the shelf line.
5. Shelf lips: give each a 1 px W5 top edge across its full width so the top key light is
   consistent; currently it breaks into dashes.

### Keg stack (7.22)
1. **Placement**: in `ingame_x1050` and `x1300` the stack's base is about 40 game pixels above the
   floor line with nothing under it. Drop it to the floor, or add the ledge it stands on.
2. **Value**: the large W4 Tan barrel faces with W5 highlights are brighter than Ysolde and the
   Newcomer standing near them. Drop each barrel face one step (W4 to W3 for the body, W3 to W2
   for the lower third) and keep W5 only on a 2 to 3 px highlight at the top of each barrel.
3. Hoops are a single flat Dusk N4. Give each hoop N5 on its top arc and N3 on its bottom arc so
   they read as iron under top light.
4. Tap holes are muddled 3 to 4 px blobs. Make each a clean 2 x 3 W1 rectangle with one W3 pixel
   spigot.
5. The crate on top is a featureless W2 box with a black notch under it; add a 1 px W4 lid edge
   and a W1 plank seam, or remove it.

### Ysolde's fortune table (6.22, fails on cleanliness)
1. **Delete the detached Ink islands under the cloth**: the 2 px wide Ink stubs at columns 2 to 3,
   16 to 18, 36 to 37 and 52 to 53, rows 18 to 22. They are not connected to the cloth or the
   pedestal and read as four phantom legs beside a pedestal table.
2. **One red family, not two.** The cloth mixes Velvet (V1 to V4) with Ember Wine F1 and Blood F2
   in a speckle. Recolour all F1 to V2 and all F2 to V3, then shade the cloth in order: V4 on the
   flat top plane (top light), V3 on the hanging face, V2 in the folds, V1 only in the deepest fold
   bottoms. Fold lines should be 2 px wide vertical runs, not scattered pixels.
3. **Put the Fortune die on the table.** Section 7 makes Ysolde's die Velvet with Gold numerals; it
   is the one story object her table needs. Replace the unreadable brown object at centre top
   (columns 20 to 29, rows 3 to 7) with a 7 x 7 Bone or V4 die with a single Gold F5 pip.
4. The pedestal narrows to 1 px at rows 28 to 29 (the `#o#` waist). Keep it at least 2 px wide.
5. The red block on the right of the table top (rows 6 to 8, columns 40 to 49) is unreadable; make
   it a clear closed book or remove it.

### Founder's portrait (6.33, fails on cleanliness)
1. **The face is AI mush.** At 1x the sitter is a brown blur. Repaint the head at this size as a
   clear simplified bust: an H1 background, a W3 face plane with W4 forehead and nose bridge, a W1
   shadow under the brow and chin, and one dominant trait readable in silhouette (a beard, a hat or
   a raised tankard). The founder should be identifiable at 1x.
2. **The frame is speckled.** Remove the scattered 1 px W5 and W6 flecks along all four sides.
   Repaint as a clean three-tone moulding: outer W2, middle W4, inner 1 px W1, with a W5 top edge.
3. "Gilded" needs gold: the frame is Oak brown, so it reads as a wooden frame. Use H4 and H5 on the
   top and corner ornaments (Hearthlight is permitted for portraits) and H3 on the sides.
4. The orange H4 pixels on the bottom rail are lit like a candle shelf; move them to the top rail.
5. Supply an in-game screenshot with the portrait on the wall.

### Ghost table (6.67, fails on light and material)
1. **The tabletop is one flat Oak W3 run.** Add the material ramp: W4 top surface 2 px deep, W3
   front face, W2 bottom row of the front face, W5 only on the existing top lip.
2. Legs: add a W4 1 px highlight on the outer edge of each leg and W1 on the inner edge.
3. The Pewter and Ash blob under the tabletop on the left leg (columns 9 to 13, rows 14 to 17)
   reads as a stray artefact. Remove it, or if it is a ghostly drip, make it a deliberate 2 px wide
   Frost C5 drip so it reads as the "ghost".
4. Fix the outline: the right leg foot at (52,27) has no Ink; the left tankard has a doubled left
   outline (rows 3 to 7, columns 6 to 9). Make it a single Ink handle loop.
5. **Story**: nothing says "ghost". Suggested: a third tankard turned upside down, a chair pushed in
   with a cold Frost rim, or Candle N8 foam on one untouched tankard only.

### Cellar bell (7.22, fails on light and material)
1. **Wrong light direction.** The H6 streak runs down the left side and the H3 shadow down the
   right edge, so the bell is lit from the left (section 4.6 rule 1). Move the highlight to the
   bell's shoulder: H6 on the top 2 rows of the crown, H5 across the upper third, H4 mid, H3 on the
   lower third, H2 on the lip underside.
2. In context (`x1300`, right wall) it is lost against the wall. Add a 1 px H5 rim along the
   shoulder and a 2 px H2 shadow on the wall under the bracket so it separates.
3. The clapper below the lip is an Ink lump; make it a 2 x 2 N5 ball with one N6 pixel.

### Croupier card (6.67)
1. The centre emblem is an unreadable 3 px gold squiggle. Make it an Act 3 diamond: a 5 x 7
   lozenge in F5 with a single F6 pixel at the top, centred.
2. The Gold border runs on the top and left only, lighting the card from the top left. Run the
   border on all four sides (F5 top and sides, V2 shadow under the bottom border).
3. Add 1 px V4 on the top inside edge of the field so the card face has a top light, not one flat V3.
4. Supply an in-game screenshot; a dark Velvet card on a dark wall is at risk of vanishing.

### Tale notes, group (7.33)
1. **The `-lit` state does not follow section 4.3.** It recolours the whole paper to Candle; the
   bible's interactable state is a 1 px Candle outline outside the Ink. Keep the paper Straw in the
   lit variant and add the Candle outline (the canvas has room at the edges if the note is drawn at
   13 x 18 inside the 15 x 20 canvas).
2. The torn bottom edge is 9 single-pixel alternations of W4 and W5. Make the tear 2 px notches:
   three or four bites of transparent pixels, each 2 px wide.
3. Add a pin or nail: a 2 x 2 N5 head with one N6 pixel at top centre, so they hang rather than float.
4. Add a W5 shadow column 1 px wide under the dog-ear and down the right edge only; the current
   right and bottom shadow reads as a drop shadow rather than paper thickness.

### Spread (7.22)
1. **UI outline (section 8.2): add a 1 px Ink N1 outer outline** around the whole cover; the current
   outer edge is Dark oak W2, so the book bleeds into the dim tavern.
2. **The pages are flat slabs.** Add page curvature: a 6 to 8 px W5 band fading to a 2 px W4 band
   against the gutter on both pages (hard steps, no gradient), and lift the outer top corners of
   each page by 1 px with a W5 under-edge. This is the single biggest step towards "polished book".
3. The 69 single foxing specks scattered over the pages break the no-orphans rule and read as dirt
   under the text. Remove them from the text areas; if foxing is wanted, keep three or four 2 x 2
   W5 clusters in the outer margins only.
4. The brass corners have a large flat H6 triangle outside the cover at top left and bottom left.
   Cut the H6 to a 1 px highlight on the corner's outer edge and use H4 and H3 for its body.

### Seal (7.00)
1. **The wax is lit from the top left with a broad flat Flame F4 crescent**, so it reads orange and
   off-centre. Make it a raised disc lit from the top: F3 rim on the top arc (2 px), F2 body, F1
   under the bottom arc and in the pressed recess.
2. Give the pressed emblem depth: F1 on the top and left inside edges of the recessed tankard,
   F3 on its bottom and right inside edges.
3. Remove the 27 isolated F3 and F4 flecks in the upper band and the two F3 dots at the rim
   (left and right, mid height).
4. In `book_told` the seal is the same value as the Blood "Tonight's Tale" label beside it. Either
   set the label in Soot, or give the seal its full top-lit F3 rim so it pops.

### Ribbon (7.00, fails on light and material)
1. It is side-lit (F3 stripe down the left). Light it from the top: F3 on the top 3 px and on the
   upper edge of the fold, F2 body, F1 under the fold and in the bottom 3 px above the notch.
2. Add a twist: shift the lower half 1 px right below the fold so it hangs like fabric.
3. **It is not visible in any composed screenshot.** Place it (hanging from the top edge over the
   gutter or out of the bottom edge of the right page) and supply evidence.

### Page corners, group (6.11, fails on technical fit, outline and cleanliness)
1. **Name and canvas disagree**: files are 24 x 24 but named `_26x26`. Either rename to `_24x24` or
   redraw at 26 x 26. Update every reference.
2. **The fold diagonal is a checker of alternating Ink and Dark oak single pixels**: 46 orphans
   per file. Draw the fold edge as one consistent 1 px Ink stair (1,1 steps) with a solid 1 px W2
   line inside it.
3. Add a 1 px W2 or W3 shadow cast on the page under the lifted corner (just outside the diagonal)
   so the curl lifts off the page.
4. The arrow is W2 in the normal state and F2 in the lit state; good. Enlarge it by 1 px in each
   direction so it reads at 1x.

### Rule (7.44)
1. The centre ornament is a 1 px tick. Make it a 3 x 3 lozenge (W1 centre, W2 points).
2. Taper both ends: the last 8 px on each side to 1 px W3 dashes (2 on, 1 off), so the rule reads
   as engraved rather than a stretched bar.
3. Optional story touch: a tiny tankard or die in place of the lozenge on "Tonight" pages.

### Vignettes (all eight)
Shared fixes, which apply to every plate:
1. **Clean the 2 px speckle.** 334 to 515 same-colour clusters of 2 px or fewer per plate. Merge
   flecks into their neighbouring mass, and keep hatching as deliberate parallel lines of
   consistent width (1 px W1 lines with 1 px gaps) rather than photographic noise.
2. **Clean the mask edge.** The ragged oval vignette edge throws off loose debris (bottom edges of
   Missing Brewer and Debt Called In, the right edge of Coalhand's Lantern). Use a cleaner torn edge
   built from 2 to 4 px bites, and delete detached specks outside it.
3. Keep the four-tone W1 to W4 ramp; it is the best part of the set.

Per plate:
- **Coalhand's Lantern (6.56)**: the figure merges with the pillars and lacks Brenna's dominant
  trait (broad, hammer on shoulder, section 3). Make her broader and add the hammer; clear a W4
  halo of 6 to 8 px around her silhouette so she separates from the columns. The water reflections
  in the lower third are the noisiest area: reduce to four or five horizontal W3 ripple lines.
- **Dealer's Shadow (5.89)**: the weakest plate. The top right is a solid W1 rectangle about 70 x
  60 px that dominates the whole page and has no subject. The shadow figure at top left centre is
  vague. Recompose: a dealer's table in the foreground with cards readable in W4, the shadow cast
  large on the wall behind in W2 (not W1), and the W1 mass broken up so no single dark block
  exceeds about a fifth of the plate.
- **A Debt Called In (7.44)**: closest to shipping. The Collector should carry his section 3
  traits: a tall hat instead of the hood, and the chained ledger at his hip. Clean the floor
  speckle under his feet.
- **The Drowned Choir (6.89)**: good concept and the open mouths fit the Choir Wisp. Clean the
  water chop (the densest speckle), and give the arch a clear W4 top edge so the frame reads.
- **The Ember Wedding (6.67)**: the plate touches the canvas at the top and the right (bounding box
  (4, 0, 224, 121)), so the oval is clipped flat. Pull it in by 2 px. The fire at the bride's hem
  is unreadable in monochrome: draw it as clear flame tongues in W4 with W1 outlines so "ember"
  reads. The veil is the noisiest area; simplify it to three or four long W4 strands.
- **The Founder's Stake (7.33)**: clear and well staged. "Stake" is not explicit: put a coin stack
  or a die on the chest lid. Clean the floor speckle around the key.
- **The Missing Brewer (6.89)**: the empty stool is excellent storytelling. The brewer crouched
  behind the barrel on the left third is a tangle; simplify him to a clear silhouette with face and
  lantern hand, and remove the hatching noise across his body.
- **Rat Court (6.00)**: the centre is AI mush; the court and its king are illegible, and section 6
  asks for tiny crowns and gnawed thrones. Recompose around one readable throne with a crowned rat
  king on it, with the courtier rats in the foreground kept as they are (they read well).

### Composed screen (7.11)
1. **`book_page2` shows "Tale 2 of 3" with the same tale as page 1** (The Missing Brewer, same text,
   same reward). Either the page content is not updating or the evidence is stale. Fix and recapture.
2. **The round close button** breaks the UI shape language (section 3: rectangles with chamfered
   corners and brass studs; dice are the only hexagons, and nothing is round). Replace it with a
   chamfered oak tab with an X in Candle, and do not let it overlap the top right brass corner.
3. **The turning page** is a flat trapezoid with ruled lines and no outline or cast shadow, and its
   top corner rises above the cover's top edge. Give it a 1 px W2 outline, a W5 shading band along
   its spine edge, a 2 to 3 px W2 shadow cast on the page beneath, and drop the ruled lines (the
   real pages are not ruled). Keep it inside the cover's top edge.
4. **Told state**: after the seal is stamped, "Tell this tale" is still shown as a live button.
   Change it to a disabled or "Told" state so the seal is the confirmation.
5. Widow: "Cask of Healing Ale: 3 draughts of 20 HP" leaves "HP" alone on a line. Use a non-breaking
   space between "20" and "HP".
6. The lower half of the left page is empty under the reward. Either move "Tale 1 of 3" up under the
   reward with the rule between, or enlarge the vignette by one step.
7. Subheads in Oak W3 are 4.4:1 on Straw; acceptable for headings, but do not use W3 for any body
   text.

## Evidence notes for round 2
- Show the founder's portrait, croupier card and ribbon in place; none appear this round.
- Capture each tale page with its own content (page 2 is currently a duplicate).
- Include a 1x crop of the composed book so readability at native size can be judged.
