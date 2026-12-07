# Critic A verdict, round 3: tavern props and tale book

Critic A (strict art director). Judged only from the files on disk and the round 3 evidence in
`production/qa/evidence/art/tavern-props/round3/` and `production/qa/evidence/art/tale-book/round3/`,
against art bible Sections 1, 2, 3, 4, 6, 7, 8 and Appendix A. Date: 2026-12-07.

Scoring: Appendix A criteria 1 to 8 and 10 (still assets, so criterion 9 is not scored); overall is
the mean of the nine. Ship rule: overall 8.0 or better with no criterion below 6.

## Automated measurements (Python + PIL, scratch in /tmp/criticA3/)

| Check | Result |
|:-|:-|
| Palette lock (32 master + accent ramps) | Pass for all 31 files: zero off-palette pixels |
| One-ramp rule | Pass. Hearthlight only: dresser, kegs, portrait, bell, spread. Velvet only: Ysolde's table, croupier card. Master only: ghost table, notes, corners, ribbon, rule, seal, all vignettes |
| Binary alpha | Pass for every file (only 0 and 255) |
| Size versus file name | Pass for every file (all `WxH` fields match the canvas) |
| Naming (8.4) | Pass: `prop_` and `ui_` categories, lowercase, hyphenated, size field present |
| Single-colour pixels (no same-colour 8-neighbour) | Ysolde's table 40 (the Gold fringe tips, deliberate), portrait 13, spread 9, ghost table 3, croupier card 2, notes 0 to 2, rule 2 (both fully detached end dots), all others 0 |
| Pixel grid in 3x screenshots | Pass. Blocks with an internal step above 40 levels: 0.08 to 0.10% in the tavern shots, 0.006% in the book shots. The remaining sub-block variation in the tavern is soft runtime light, which 4.6 rule 5 permits |
| Title type size | Jacquard title ink spans exactly 12 rows at 1x: correct size per Section 7 |
| Vignette tonal mass | W1 is 75 to 88% of the opaque pixels in every vignette (3 tones: W1, W2, W3 over the Straw page) |

## Score table

Columns: 1 Palette, 2 Silhouette and readability, 3 Scale, grid and fit, 4 Outline and line,
5 Cleanliness, 6 Light, form and material, 7 Value in context, 8 Style and set, 10 Originality and
world fit.

| Asset | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 10 | Overall | Verdict |
|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|
| Tavern dresser | 8 | 8 | 8 | 6.5 | 6 | 6.5 | 7.5 | 7 | 7 | **7.17** | RETURN |
| Keg stack | 8 | 8 | 8 | 7 | 6.5 | 6.5 | 7.5 | 7 | 6.5 | **7.22** | RETURN |
| Ysolde's fortune table | 8.5 | 8 | 7.5 | 7.5 | 7.5 | 6.5 | 8.5 | 7.5 | 8 | **7.72** | RETURN |
| Founder's portrait | 8 | 8 | 8 | 7.5 | 7.5 | 7 | 7.5 | 8 | 8.5 | **7.78** | RETURN |
| Ghost table | 8.5 | 8 | 8 | 8 | 8 | 7 | 6.5 | 7 | 8 | **7.67** | RETURN |
| Cellar bell | 8.5 | 8.5 | 8 | 8 | 7.5 | 7.5 | 6.5 | 8 | 7.5 | **7.78** | RETURN |
| Croupier card | 9 | 8 | 8 | 8 | 8 | 7.5 | 8 | 8 | 8.5 | **8.11** | SHIP |
| Tale notes (6 files) | 8.5 | 8 | 8 | 8 | 7.5 | 6.5 | 7.5 | 8 | 7 | **7.67** | RETURN |
| **Lane 1 mean** | | | | | | | | | | **7.64** | |
| Spread | 8.5 | 8.5 | 8.5 | 8 | 8 | 7.5 | 8 | 8 | 7.5 | **8.06** | SHIP |
| Seal | 8.5 | 8.5 | 8 | 8 | 8 | 7.5 | 8.5 | 8 | 8.5 | **8.17** | SHIP |
| Ribbon | 8 | 8 | 8 | 8 | 8.5 | 7 | 7 | 8 | 7 | **7.72** | RETURN |
| Corners (4 files) | 8 | 8 | 8 | 7.5 | 8 | 7 | 7 | 8 | 7 | **7.61** | RETURN |
| Rule | 8 | 7.5 | 8 | 7.5 | 6.5 | 7 | 8 | 8 | 6.5 | **7.44** | RETURN |
| Vignette: Coalhand lantern | 8 | 6 | 8 | 6.5 | 5.5 | 6.5 | 6 | 7 | 7 | **6.72** | RETURN |
| Vignette: Dealer's shadow | 8.5 | 8.5 | 8 | 7.5 | 7.5 | 8 | 8.5 | 8 | 8.5 | **8.11** | SHIP |
| Vignette: Debt called in | 8.5 | 7.5 | 8 | 7.5 | 7 | 7.5 | 8.5 | 7.5 | 8 | **7.78** | RETURN |
| Vignette: Drowned choir | 8.5 | 7.5 | 8 | 7 | 6.5 | 7 | 7.5 | 7.5 | 8.5 | **7.56** | RETURN |
| Vignette: Ember wedding | 8.5 | 7.5 | 8 | 7 | 6.5 | 7 | 7.5 | 7.5 | 8 | **7.50** | RETURN |
| Vignette: Founder's stake | 8.5 | 8 | 8 | 7.5 | 7 | 7.5 | 8 | 8 | 8.5 | **7.89** | RETURN |
| Vignette: Missing brewer | 8.5 | 6.5 | 8 | 6.5 | 6 | 6.5 | 6.5 | 7 | 7.5 | **7.00** | RETURN |
| Vignette: Rat court | 8.5 | 6.5 | 8 | 6.5 | 5.5 | 6 | 6 | 7 | 7 | **6.78** | RETURN |
| Composed book screen | 8 | 7.5 | 8.5 | 8 | 8 | 6.5 | 7.5 | 7.5 | 8 | **7.72** | RETURN |
| **Lane 2 mean** | | | | | | | | | | **7.58** | |

Overall across both lanes (22 rows): **7.60**. Four rows ship: croupier card, spread, seal and the
Dealer's Shadow vignette. Two rows have a criterion under 6 and fail outright regardless of mean:
the Coalhand Lantern and Rat Court vignettes (cleanliness 5.5).

## Lane 1 notes: tavern props

- **Tavern dresser (7.17).** Correct ramps and a believable silhouette, but the surface is
  horizontal 1 px streak noise rather than 2 px clusters (6, texture philosophy), the plates are
  muddy grey ovals and the blue jug on the top right shelf is a melted AI artefact. Shading follows
  the noise, not a top key. It is visibly a different hand from the clean, flat ghost table that
  stands in front of it.
- **Keg stack (7.22).** Rounds suit the tavern shape family. Each barrel end is wrapped in a full
  Dusk hoop ring of even value, which reads as pillow shading; the top-light highlight is a few
  Tan pixels only. Tap marks and stave lines are smeary. The crate behind and the sack are generic.
- **Ysolde's fortune table (7.72).** Best-placed object in context: the Velvet cloth is the most
  saturated thing beside Ysolde, exactly the Section 2 Fortune Roll row. Against it: the cloth body
  is one flat V3 field with straight 1 px vertical strokes for folds and no underside shadow on the
  skirt; a 1 px outline nub sticks out on the right edge at row 13.
- **Founder's portrait (7.78).** Face, beard and the sealed letter read at 1x in game; the letter
  ties to the Founder's Stake tale. The background is two flat horizontal bands that meet at eye
  level, and the coat is a single dark mass with almost no form. In x700 the hanging lantern
  passes over the frame (scene placement, not the asset).
- **Ghost table (7.67).** Clean drawing and a good story beat (the untouched pint with Frost steam
  and a Gold coin). In every screenshot it is placed in front of the dresser, oak on oak, and the
  table, mugs and steam dissolve into the dresser doors. Legs and mugs are two-tone.
- **Cellar bell (7.78).** Instantly a bell on the sheet, Hearthlight brass, highlight on top. In
  x880 and x1180 it is a dim 14 px shape on a dark wall and barely registers; an object the player
  should notice needs a lighter value or a runtime light.
- **Croupier card (8.11, ships).** Velvet is the Croupier's ramp (4.2), the diamond star is Vault
  shape language, Gold bevel top and left with Wine bottom and right is consistent. Context score
  is provisional: judged from the sheet only, as instructed.
- **Tale notes (7.67).** The lit variants add a Candle 1 px outline outside the Ink, exactly the
  4.3 interactable rule. The fill is flat Straw with one Honey strip, so there is no top-light form,
  and the three notes differ only by a dog-ear and a red seal.

## Lane 2 notes: tale book

- **Spread (8.06, ships).** Clean, calm, readable; page stacks, gutter shade and the red margin
  rule are good. Corner caps are Hearthlight orange rather than the brass Gold studs of Section 7.
- **Seal (8.17, ships).** Ember wax with a tankard emblem: reads as the Flagon's stamp and pops on
  the told page.
- **Ribbon (7.72).** Clean, forked tail, but flat: one light stripe, no fold or twist where it
  leaves the spine.
- **Corners (7.61).** Dog-ear plus arrow is a clear affordance and the lit pair uses Candle
  correctly. At 3x on the page they are small and low contrast; the arrow is a blunt blob.
- **Rule (7.44).** The two end dots are fully detached single pixels (orphans by 8.2) and the
  design is generic.
- **Vignettes as a set.** The woodcut idea is strong and the 3-tone W1 to W3 print over Straw is a
  disciplined, coherent palette. Quality splits sharply: Dealer's Shadow, Founder's Stake and Debt
  Called In read as deliberate prints; Coalhand Lantern, Missing Brewer and Rat Court still carry
  AI mush exactly where the subject should be. Scattered 1 to 2 px specks read as stipple, which
  Section 6 forbids on UI.
  - **Coalhand Lantern (6.72, fails on criterion 5).** Brenna is a muddy figure merged into the
    pillars; her dominant trait (hammer on shoulder) is absent. Mirrored pillar shapes, horizontal
    streak artefacts and an unidentifiable object at bottom centre.
  - **Dealer's Shadow (8.11, ships).** A shadow with no owner and a die on the table: the best
    storytelling in the set, one coherent light from the left.
  - **Debt Called In (7.78).** Strong composition and focal lantern. The figure is hooded, but the
    bible's Debt Collector is tall coat, tall hat and chained ledger; floor specks and the left
    barrels are mushy.
  - **Drowned Choir (7.56).** Open mouths under drowned arches fit Act 2 and the Choir Wisp. Faces
    and the right-hand figure's hands are melted.
  - **Ember Wedding (7.50).** Bride and veil read; the burning veil reads as dirt splatter, not
    flame, in monochrome, and the groom's face is mush.
  - **Founder's Stake (7.89).** Chest, deed, key and quill all read; the deed is the focal light.
    Rough chest edges and floor specks keep it under 8.
  - **Missing Brewer (7.00).** The empty stool and open door are a good idea, but the brewer
    figure is unreadable (two heads or one?) and the barrel end, not the figure or the stool, is
    the brightest shape.
  - **Rat Court (6.78, fails on criterion 5).** The rats read; the court does not. The centre,
    where the crowned king and gnawed throne should be (Section 6), is a melted mass; no crown is
    visible.
- **Composed book screen (7.72).** Legibility is excellent: Jacquard at 12 px, Jersey body, Soot
    and Wine ink on Straw, eye goes vignette, title, button. Pixel grid is perfect. Against it:
    (a) in `book_told.png` the ribbon has moved onto the right page and covers "the" in "owes the";
    (b) the turning page is a blank flat rectangle with no curl, no cast shadow and no print on its
    back, and in `book_turning_late.png` the left page's corner arrow peeks out beneath it;
    (c) the round close button breaks the UI shape language (chamfered rectangles, Section 3).

## Appendix A criteria summary

| Criterion | Lane 1 mean | Lane 2 mean | Comment |
|:-|:-|:-|:-|
| 1 Palette | 8.4 | 8.3 | Lock, one-ramp and binary alpha all pass; semantics (Candle interactable outline, Velvet for the Croupier) are right |
| 2 Silhouette | 8.1 | 7.6 | Props read; three vignettes lose their subject |
| 3 Scale and grid | 7.9 | 8.1 | All sizes exact; screenshots on the 3x grid |
| 4 Outline | 7.6 | 7.4 | Clean on flat props and UI parts; ragged in the noisy props and weaker vignettes |
| 5 Cleanliness | 7.3 | 7.0 | Dresser streaks, kegs smear, vignette mush and specks |
| 6 Light and form | 6.9 | 7.0 | The weakest criterion: flat fills (cloth, notes, coat, turning page) and pillowed hoops |
| 7 Value in context | 7.4 | 7.5 | Ghost table and bell lost in the scene; ribbon over text |
| 8 Style and set | 7.6 | 7.6 | Two hands in lane 1 (noisy dresser and kegs beside clean flat props) |
| 10 Originality and fit | 7.6 | 7.7 | Good story hooks (ghost pint, founder's letter, shadow and die); nothing resembles existing IP; no text or signatures in any asset |

## Fixes, in priority order

1. **Rat Court vignette.** Redraw the centre by hand: a rat on a gnawed stool or cork throne with a
   3 to 5 px crown, lit as the single brightest shape, the foreground rats one value darker.
2. **Coalhand Lantern vignette.** Rebuild Brenna as a clear W1 silhouette with the hammer on her
   shoulder against a lit W3 or Straw patch from the lantern; delete the mirrored pillar
   reflections, the bottom-centre object and every horizontal streak.
3. **Missing Brewer vignette.** One readable figure or none; make the empty stool the brightest
   shape. Remove all 1 to 2 px specks in the walls and floor.
4. **Speck pass on all vignettes.** Remove every opaque cluster under 2 x 2 px that is not a
   deliberate edge, and hand-redraw faces and hands in Drowned Choir and Ember Wedding (give the
   veil flame-tongue shapes, not splatter). Debt Called In: give the Collector his tall hat and
   chained ledger.
5. **Book screen.** Keep the ribbon on the spine in the told state (or below the text block);
   give the turning page a 1 px curled leading edge, a 2 to 3 px W4 cast shadow on the page beneath
   and a faint W5 back-of-page print; hide the left corner during the turn; replace the round close
   button with a chamfered square.
6. **Tavern dresser.** Merge the 1 px streak texture into 2 px plank clusters with 3 tones plus a
   top highlight per board; redraw the plates as Pewter discs with a Bone rim at the top; replace
   the melted blue jug.
7. **Keg stack.** Light the hoops from the top (Ash on the upper arc, Dusk on the lower), add a
   Tan top highlight to each barrel end, clean the tap marks.
8. **Ghost table in context.** Move it off the dresser's face or darken the dresser behind it, so
   the table reads against a darker field; give the legs and mugs a third tone.
9. **Cellar bell in context.** Add a small Hearthlight runtime light or move it beside a lit
   surface; on the sprite, add an H2 shadow under the lip.
10. **Ysolde's table.** Remove the right-edge outline nub; add V2 shadow along the skirt's lower
    third and break the straight fold strokes into tapered folds.
11. **Portrait.** One background tone with a soft-edged (stepped) shadow behind the head; give the
    coat a lit lapel in W3.
12. **Notes, corners, rule, ribbon.** Notes: a W5 shadow under the top edge and a distinct mark
    per note. Corners: a sharper arrow glyph at higher contrast. Rule: attach the end dots or drop
    them. Ribbon: a fold or twist where it leaves the spine.
