# Critic A (art director): event vignettes, polish wave 1, round 1

Scope: the 26 painted event plates in `assets/art/events/*.png` (256 x 192, `_wip` skipped) and the
event page they sit on, judged against the art bible sections 2, 3, 4, 6, 7 and 8 and the
Appendix A rubric, with the approved bar (`backgrounds/tavern/`, `backgrounds/title/far.png`,
`backgrounds/act1/`, `sprites/newcomer/`, `sprites/cellar_grunt/`) as the reference. Evidence used:
`contact_sheet_1x.png`, `contact_sheet_2x.png` and the nine `ingame_*.png` shots in this folder, plus
my own measurements with PIL (method at the end). I did not read the maker's notes or any other
critic's file.

## 1. Verdict

**Lane overall: 7.3. Does not ship at 8.0.**

| Part | Overall | Ship? | Blocking reason |
|:-|:-|:-|:-|
| Plate set (26) | **7.1** | No | Below 8.0; a baked rectangular vignette in all 26 plates; two plates fail the palette check |
| Event page | **7.6** | No | Below 8.0; caption contradicts the roll panel; typography outside section 7 |

Lane overall is the plate set and the page weighted two to one, (2 x 7.1 + 7.6) / 3.

Automated palette check (my census, section 4.1 and 4.2): every pixel of every plate is in the master
32 or an accent ramp, alpha is 255 everywhere, but **`grooms_toast.png` and `smiths_mark.png` use two
accent ramps** (Drowned Teal plus Hearthlight), which breaks the palette lock in 4.2. Those two fail
the check outright and cannot ship whatever their score.

## 2. Scores

Criterion 9 (animation) does not apply to the still plates. For the page I could not judge it from
stills; the motes and flicker were measured instead (section 3 below).

### By group

| Group | 1 Palette | 2 Readability | 3 Grid and tech | 4 Line | 5 Cleanliness | 6 Light and material | 7 Value in context | 8 Set consistency | 10 World fit | Overall |
|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|
| Act 1 plates (10) | 7.0 | 7.5 | 8.0 | 6.5 | 6.5 | 7.0 | 7.5 | 7.0 | 8.5 | **7.3** |
| Act 2 plates (8) | 6.5 | 6.5 | 8.0 | 6.0 | 6.0 | 6.5 | 6.5 | 7.0 | 8.0 | **6.8** |
| Act 3 plates (6) | 6.5 | 7.0 | 8.0 | 6.5 | 6.5 | 7.0 | 7.0 | 7.0 | 9.0 | **7.2** |
| Any-act plates (2) | 8.0 | 8.5 | 8.0 | 7.0 | 7.0 | 8.0 | 8.0 | 7.5 | 7.0 | **7.7** |
| **Plate set (26, weighted)** | 6.8 | 7.2 | 8.0 | 6.4 | 6.4 | 6.9 | 7.1 | 7.0 | 8.3 | **7.1** |
| **Event page** | 8.0 | 8.0 | 8.0 | 7.5 | 7.5 | 7.0 | 8.0 | 6.5 | 7.5 | **7.6** |

Act 1 group: a1_candle_shrine, a1_leaking_cask, a1_rat_dice, a1_ratcatcher, a1_strongbox,
brewer_barrels, rat_court_audience, collectors_notice, brides_ring, edrics_cellar. Act 2:
a2_reliquary, a2_audition, a2_drain_voice, a2_ledger, a2_bell_chamber, song_drowned_hymn,
grooms_toast, smiths_mark. Act 3: a3_faceless_dealer, a3_forged_chit, a3_smiths_mark,
a3_ysolde_token, dealers_table, deed_room. Any act: any_lost_verse, quiet_corner.

No set criterion is below 6, but criteria 4 and 5 sit at 6.4, and three individual plates have a
criterion below 6 (marked below).

### By plate

| Plate | Act | Overall | Weakest criterion | Main note |
|:-|:-|:-|:-|:-|
| a3_faceless_dealer | 3 | **8.2** | 1 (7) | Best in set: symmetric, diamond mask, gloves, three cards. Gilded trio present |
| deed_room | 3 | **8.0** | 1 (6.5) | Strong and symmetric; "signed twice" told by two scribbles. Heaviest trio use (F5 1243, F6 592, N8 1515 px) |
| a1_candle_shrine | 1 | 7.9 | 4 (6.5) | Clear subject, good wax material; ragged drip edges at the base |
| brides_ring | 1 | 7.8 | 5 (7) | Story reads instantly; Hearthlight correctly used for the Ember Wedding |
| any_lost_verse | any | 7.8 | 10 (7) | Clean and quiet; but Act 1 brick shown in Acts 2 and 3 |
| collectors_notice | 1 | 7.7 | 4 (7) | Scribbled lines, two underlines, red seal: no legible text, correctly |
| a1_strongbox | 1 | 7.6 | 4 (6.5) | Good iron and wood; cobwebs are grey scribble |
| a2_drain_voice | 2 | 7.6 | 5 (6.5) | Hand, eyes and coins read; warm only on loot, as 1 Principle 3 asks |
| quiet_corner | any | 7.6 | 10 (7) | Cosy and clear; same Act 1 brick issue as any_lost_verse |
| a1_leaking_cask | 1 | 7.5 | 5 (6.5) | Blotchy staves; the leak is bright Honey though the text says "something dark" |
| song_drowned_hymn | 2 | 7.4 | 5 (6.5) | The person-shaped gap is a great beat; checker noise on the torsos |
| a1_rat_dice | 1 | 7.3 | 5 (6) | Thimble hats read; wall smear top left; knucklebones read as coins or biscuits |
| brewer_barrels | 1 | 7.3 | 5 (6) | Wendel reads; 2 x 2 checker noise on his body (x 64 to 160, y 32 to 64) |
| a2_audition | 2 | 7.2 | 6 (6) | Strongest vignette step of the set (left edge +0.55) |
| a2_reliquary | 2 | 7.0 | 2 (6.5) | Mood is right; the chain to the statue's wrist is not legible |
| a3_forged_chit | 3 | 7.0 | 2 (6.5) | The ghostly clerk reads as a marble bust, not a dozing man |
| edrics_cellar | 1 | 7.0 | 5 (6) | Grate and bottles are noise; medallion instead of "E.V." correctly avoids text |
| rat_court_audience | 1 | 6.9 | 1 (6) | Ember red F3 used for carpet and banners (2792 px); red flecks on foreground rats read as wounds |
| a2_ledger | 2 | 6.8 | 2 (6) | Pages are blank blotches; no ruled lines; no gilt edge (edges are Oak) |
| a3_ysolde_token | 3 | 6.8 | 2 (6) | The token is the subject and its sigil is an illegible brown smudge |
| dealers_table | 3 | 6.6 | 7 (6) | Dark figure on dark ground; vignette box very visible; chair back blocks the table |
| a2_bell_chamber | 2 | 6.5 | 2 (6) | Lower three shapes read as buckets; no striker visible |
| a3_smiths_mark | 3 | 6.5 | 6 (6) | Chain reads gilded, not iron; no Coalhand stamp visible |
| a1_ratcatcher | 1 | 6.4 | **2 (5.5)** | The trussed man reads as a fourth ham; the lantern is the brightest thing |
| grooms_toast | 2 | 6.0 | **5 (5); palette check fail** | Raised arm is a bent orange stick; glass reads as a torch; two accent ramps |
| smiths_mark | 2 | 5.6 | **2 (4.5); palette check fail** | Hammer marks read as windows on a lighthouse; unexplained boatman; 75% near-black |

Mean of the 26 plate overalls is 7.15, which agrees with the weighted criterion table.

## 3. First read at 1x, as a player

The page opens as a warm ledger leaf with a dark, lit window on the left. My eye goes picture,
then title, then the focused choice, which is the right order. The pictures sell each event in a
second: rats in thimble hats round a candle, a faceless dealer folding white gloves, a choir with a
person-shaped gap, a bride with a smouldering veil. The surround and the plate both tell me the act
before I read the subtitle: amber for the Cellars, teal for the Cistern, velvet and gold for the
Vault. This is the right mood for section 2's "Event and Fortune Roll" row: candlelit, ritual,
breath held.

On a second look three things pull me out. First, many plates have a box inside the box: a darker
band about a tenth of the way in from each edge with a straight inner edge, most obvious along the
top of `a2_audition` and around the centre of `dealers_table`. It reads as a frame mistake, not as
light. Second, a handful of subjects are mush at 1x: the rat-catcher is a fourth ham, the drowned
pillar is a lighthouse, the groom's toast is a torch. Third, the type is a smooth modern sans laid
over hard pixel chrome; next to the 3x parchment it looks like a web form rather than Tobin's
ledger.

## 4. What works

- **Palette discipline is near total.** 26 of 26 plates are 100% on palette with 13 to 24 colours,
  alpha binary (all 255), no ICC profile. Act 2 is exemplary: warm pixels appear only on loot (coins
  in `a2_drain_voice`, the lock of `a2_reliquary`) and on the Ember Wedding's `grooms_toast`, exactly
  as Principle 3 asks. `brides_ring` uses Hearthlight, which 4.2 allows for Ember Wedding rooms.
- **No orphan pixels.** Zero pixels without a same-coloured neighbour in any plate; fewer than 0.7%
  of pixels lack a 4-way neighbour. The clean-up pass did its job.
- **Act identity at a glance.** Each act owns its accent ramp (Teal in all Act 2 plates, Velvet in
  all Act 3), and section 3's shape language comes through: Act 3 plates are symmetric with diamonds
  and banners, Act 2 has tall arches and drips, Act 1 has low vaults and casks.
- **Story in the pictures.** Thimble hats, wax carved over an altar, two signatures on the deed, a
  gap in the choir, a burning veil. No legible text anywhere: notices and deeds use scribble lines,
  and `edrics_cellar` uses a medallion rather than the letters "E.V.", which keeps criterion 10 safe.
  No IP resemblance found; the prompts name no games, studios or artists.
- **Technical integration is right.** All plates 256 x 192; import lossless (compress mode 0),
  mipmaps off, project filter nearest, 2D snap on; `_wip/` carries a `.gdignore`. In game the plate
  sits at screen (72, 186), which is game pixel (24, 62) on the 3x grid, and matches the source
  pixel for pixel apart from the runtime glow and motes. Dust and gilt motes are single game pixels on the grid, in palette (Act 1 W6 and
  N7, Act 3 F5 and F6). The candle flicker is a soft runtime glow, which 4.6 rules 5 and 7 allow.
- **Page colour is exact.** Straw W6 page, Soot N2 text (11.9:1), Dark oak W2 buttons with Candle
  labels (9.4:1), Charm in Honey W5 and Finesse in Frost C5 exactly as 4.3, failure in red with a
  cross glyph and the word, outcome lines in Moss dark L1 (the heal and success group, darkened for contrast on Straw). The act-tinted surround is a good touch.

## 5. Fixes, ranked by how much each would raise the score

### Must fix to reach 8

**P1. Remove the baked vignette from all 26 plates (largest lift, about +0.5 to +0.8 on criteria 5,
6 and 8 for every plate).**
Every plate carries a stepped vignette of concentric rounded rectangles painted into the source.
The outermost step sits at the same place in all 26: one value step darker outside x 0 to 10,
x 245 to 255, y 0 to 7 and y 184 to 191, with a straight inner edge (measured step score at those
lines 0.3 to 0.55 against a baseline of about 0.05). Some plates have a second ring further in
(`dealers_table` shows straight edges at x 18 and y 14). The straight edges cut across objects,
for example the honey shape at the top right of `a1_rat_dice` is sliced at x 244. This breaks
4.6 rule 5 (no gradients or soft shadows painted into source files) and reads as a frame error.
Worst offenders: `a2_audition` (left +0.55), `edrics_cellar` (right -0.55), `a3_smiths_mark`
(bottom -0.56), `a3_forged_chit` (left +0.48, right -0.46), `grooms_toast` (left +0.47),
`quiet_corner` (right -0.43), `a1_leaking_cask` (right -0.40).
Fix: rebuild every plate from its pre-vignette quantised image without the vignette pass. If an
edge fall-off is wanted, add it at runtime as a soft gradient over the plate node (4.6 rule 5
permits soft runtime light), or hand-paint darkness that follows the forms rather than a rectangle.

**P2. Pass the palette check on `grooms_toast.png` and `smiths_mark.png` (pass or fail gate).**
- `grooms_toast.png`: 104 Hearthlight pixels in the glass flame at x 84 to 96, y 15 to 32
  (H3 4, H4 55, H5 35, H6 10). Remap H3 to W3, H4 to F4 Flame, H5 to F5 Gold, H6 to F6 Spark. The
  master Ember ramp already carries fire, so nothing is lost.
- `smiths_mark.png`: 5 Hearthlight pixels in the torch at x 221 to 222, y 90 to 92. Remap H4 to
  F4 and H5 to F5.
- (`brewer_barrels.png` has 3 stray Cellar Mould M1 pixels at (223,180), (224,181), (224,182);
  legal, but map them to N1 for tidiness.)

**P3. Rework the six weakest plates (lifts the set mean by about 0.3 and clears the sub-6
criteria).**
- `smiths_mark.png` (5.6): the "hammer marks" are two rows of arched openings on the column
  (about x 105 to 150, y 30 to 85), so it reads as a tower or lighthouse. Repaint the column as a
  plain drowned pillar with no openings, then incise one band of hammer cuts in Brenna's rhythm,
  two beats and a rest: pairs of short 3 x 1 px N1 cuts with a C5 lower lip, a gap the width of one
  pair, repeated round the column at about y 60 to 75. Remove or explain the shadowy boat figure at
  about x 35 to 70, y 110 to 150. Lift the reflections under the column so its base reads; 75% of
  the plate is N1 or C1 at present.
- `grooms_toast.png` (6.0): the raised arm at about x 75 to 100, y 15 to 60 is a bent Oak-coloured
  stick fused to a white cuff, and the "glass of fire" reads as a torch. Redraw a sleeved arm in the
  coat colour ending in a hand holding a stemmed glass (N7 and C6 glass, F4, F5, F6 flame inside).
  The right third (x 170 to 255, y 90 to 160) is dripping smears; resolve them into pews or a
  balustrade, or drop them to C1 and C2 background. Fix the half-orange hair to one local colour.
- `a1_ratcatcher.png` (6.4): the man (about x 115 to 160, y 7 to 127) shares hue, value and a
  hanging silhouette with the three hams (x 5 to 65, y 0 to 100), and the lantern (x 225 to 250,
  y 65 to 100) is the brightest form. Drop the hams to W1 and W2, give the man a different local
  colour (Steel C3 or Ash N5 coat, Honey W5 face), draw an upside-down face with an embarrassed
  grimace, and take the lantern down one step so the man is the brightest shape.
- `a2_bell_chamber.png` (6.5): the three lower shapes (x 50 to 90, 108 to 165 and 185 to 215;
  y 105 to 165) read as buckets. Make them unmistakable reflections (broken horizontal bands with
  1 px gaps of C1), and add the striker the text names on the lower left ledge (a T-shaped mallet in
  N5 and N6, worn bright at the grip with one N7 pixel).
- `a3_smiths_mark.png` (6.5): the chain is lumpy, with random Gold blotches that make it read as
  gilded. Keep the links in N3 to N6 iron with only a 1 px F5 top rim from the chandelier, and add
  the Coalhand stamp the text promises on the central link (about x 120 to 150, y 115 to 135): a
  small hammer glyph incised in N1 with an N5 lower lip.
- `dealers_table.png` (6.6): the hooded shadow (about x 85 to 170, y 15 to 100) is dark on dark.
  Give the hood and shoulders a 1 px V5 rim (4.6 rule 3's Act 3 rim colour), keep the body dark, and
  lower or crop the chair back in the foreground (x 95 to 165, y 130 to 191) so the three hands of
  cards and the figure are not competing with it.

### Nice to have (each worth about +0.1 to +0.3 on the set)

1. **Act 1 lacks its mould.** Section 2 lists the Cellar Mould ramp as an Act 1 dominant colour,
   and the five `a1_*` plates contain no M pixels at all (`collectors_notice` 259, `rat_court_audience`
   94, `edrics_cellar` 62). The approved `backgrounds/act1/` plates are cool Dusk brick with mould
   drips; the plates read nearer tavern amber. Add M2 to M4 mould in brick joints and damp corners
   with a few M5 highlights on wet stone, and push the shadow sides to N3, N4 and M1 (4.4) so the
   warm pool is smaller.
2. **The gilded trio in Act 3.** All six Act 3 plates combine Gold F5, Spark F6 and Candle N8, and
   the d20 lands on this very page (Principle 2's design test: anything that competes with a d20
   result dims or waits). Replace N8 with N7 Bone on the cards, gloves, chips and deed paper so the
   die's Candle glint stays unique. `deed_room` needs it most.
3. **Clear subject detail on four plates.** `a3_ysolde_token`: redraw the sigil inside the token
   (about x 111 to 150, y 107 to 147) as one readable glyph in V3 and V4 on N7 (Ysolde's 2 Velvet
   colours). `a2_ledger`: add ruled lines and column ticks in N5 on the pages (about x 100 to 245,
   y 65 to 130) and a short F5 gilt fore-edge (under 20 px). `a1_rat_dice`: break up the Honey wall
   smear at x 27 to 90, y 10 to 77 into bricks, and make the "knucklebones" small Bone N7 bone
   shapes rather than coins. `a3_forged_chit`: give the clerk a slumped head on an arm with closed
   eyes so he reads as dozing.
4. **Semantic red in `rat_court_audience`.** Move the carpet and banners from Ember red F3 to Wine
   F1 and Blood F2, and keep F3 only for the courtiers' eyes, so red still means threat (4.3).
5. **Any-act plates.** `any_lost_verse` and `quiet_corner` show Act 1 warm brick in Acts 2 and 3
   (see `ingame_any_lost_verse_act2.png`). Paint the wall beyond the candle pool down to N1 and N2
   so the plate is location-neutral, or make per-act variants.
6. **Checker noise on figures.** 2 x 2 checker patterns land on characters, which 6 forbids:
   `brewer_barrels` (about 60 on Wendel, x 64 to 160, y 32 to 64), `a2_audition` and
   `song_drowned_hymn` (on the torsos, y 64 to 96). Flatten each to the majority tone.
7. **Act 3 formula.** Six of six Act 3 plates put a chandelier at top centre between banners. Vary
   one or two (a low lamp, a wheel of chance, a stanchion line) so the set does not feel stamped.
8. **Naming.** Plates are named by event id (`a1_rat_dice.png`), not by 8.4
   (`[category]_[name]_[variant]_[size]`). The approved backgrounds also break 8.4, so this is a
   project ruling to make, not a blocker here.

### Event page

Must fix to reach 8:

1. **Caption contradicts the roll.** In `ingame_a1_candle_shrine_outcome.png` the caption under the
   plate says "No roll. The outcome is certain." while the Wits check panel is open over it. Bind
   the caption to the option being rolled, or hide it while the roll panel is up.
2. **Caption widows.** "Luck reroll)" and "reroll)" fall alone on a second line in
   `ingame_a1_rat_dice.png`, `ingame_brides_ring.png` and `ingame_song_drowned_hymn.png`. Shorten
   the line (for example "+2 Charm · DC 12 · 55%, 80% with Luck"), or break before the parenthesis,
   or widen the caption to the full frame width.
3. **Stray corner marks.** A hollow Honey ring at the top right (game pixels about 620 to 630,
   7 to 13), a Honey star at the bottom left (about 11 to 19, 322 to 328) and Straw specks at the top
   left (about 12 to 18, 8 to 13) read as accidental stains. Remove them, or make all four corners
   deliberate, for example four brass tacks pinning the leaf (Gold F5 with a Spark pixel, echoing
   section 7's studs).
4. **Typography needs a ruling.** Section 7 calls for Jacquard 12 for titles of four words or fewer
   and monogram for body text; the page uses a smooth sans at full resolution. This is the single
   largest cap on page criterion 8. It is a project theme matter, not this lane's art: either adopt
   the section 7 fonts at integer multiples, or amend section 7 to record the full-resolution sans
   as the decision. Until one happens the page cannot score above 7 on set consistency.

Nice to have:

5. Focus state: section 7 says hover is a Candle outline; the focused choice uses a Gold and
   Honey ring with a Spark label. It reads well, but either follow 7 or record the change.
6. The round close button on outcome screens (screen 1805 to 1885, 35 to 115) breaks section 3's
   UI shape family (rectangles with chamfered corners) and sits tight against the torn corner.
   Replace it with a chamfered square oak button set in from the edge.
7. Buttons have square corners and 1 px studs; section 7 asks for chamfered corners and 3 x 3 brass
   studs. (UI kit lane.)
8. Odds lines have no stat icons (4.3: fist, feather, eye, tankard). Wits falls back to Candle
   text because Arcane A2 fails contrast on Dark oak; an eye icon in A3 would restore its meaning.
9. "Healed 36 HP" has no "+" glyph, which 4.3 requires for heals; write "+36 HP".
10. The lower quarter of the page is empty on choice screens and the right column is 60% empty on
    outcome screens. Centre the content block vertically, or move the caption into an oak tag under
    the plate.
11. The plate frame is a plain double Soot rule; a 1 px Honey inner line or a thin oak frame (as on
    the roll panel) would tie it to the ledger.
12. The bottom strip (HP, Gold, Luck) is plain text; section 7 asks for the HP bar, coin icon and
    horseshoes. Outside this lane.

Evidence gaps: none of the three Act 2 shots shows a drip mote (each matches its source plate
exactly), so drips were not judged; and stills cannot show the flicker or mote motion, so
criterion 9 for the page is not assessed. Please add an Act 2 capture with drips in flight and a
short clip or frame strip of the flicker.

## Expected result after fixes

P1 and P2 alone take the set to about 7.5. With P3 as well, the set should reach about 7.9 to 8.0,
and the page should reach 8.0 with page fixes 1 to 3 and a typography ruling.

## Method

- Palette census against the 32 master colours and four 6-step ramps from 4.1 and 4.2, exact
  match; ramp usage per plate; alpha histogram; ICC chunk check.
- Orphans: pixels with no same-coloured 8-neighbour (0 in all plates) and no 4-neighbour.
- Vignette: for each column and row, the share of pixel pairs that step lighter minus the share
  that step darker (15% luminance threshold), compared with a baseline from interior lines.
- 2 x 2 checker count (a = d, b = c, a not equal to b) and its location by 32 px cell.
- In-game: located each plate in the 1920 x 1080 shot by minimum difference (offset (72, 186) in
  every shot), diffed against the 3x source to isolate motes and flicker, checked every 3 x 3 cell
  for uniformity, and sampled page colours against the palette.
- Visual reading of every plate at 3x, at 1x on the contact sheet, and at 50% on Straw.
