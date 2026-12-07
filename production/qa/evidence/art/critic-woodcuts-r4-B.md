# Critic B: tale book woodcuts, round 4

Reviewer: Critic B (senior pixel artist, player experience). Date: 2026-12-07.
Judged on disk only: the three PNGs in `assets/art/ui/tale_book/` and the round 4 evidence in
`production/qa/evidence/art/tale-book/round4/`. No notes, scripts or earlier verdicts were read.
Rubric: art bible Appendix A, criteria 1 to 8 and 10, overall is the mean of nine. Ship at 8.0
or better with no criterion under 6.

## Measurements (PIL, scratch in /tmp/criticB4/)

All eight plates: 224 x 124, RGBA, binary alpha, inks W1 Char, W2 Dark oak, W3 Oak plus
transparent paper. The 2 px ruled frame is pixel identical across the set.

| Plate | Paper inside frame | Char | Dark oak | Oak | Orphan pixels (no 4-neighbour of same colour) |
|:-|-:|-:|-:|-:|-:|
| Rat Court (new) | 11% | 50% | 23% | 16% | 147 |
| Coalhand Lantern (new) | 9% | 64% | 15% | 13% | 31 |
| Missing Brewer (new) | 7% | 27% | 42% | 24% | 358 |
| Five older siblings (range) | 27 to 36% | 52 to 58% | 5 to 10% | 4 to 9% | 111 to 303 |

The new plates carry a third to a quarter of the paper the siblings do, and the Brewer is the
only plate in the set whose dominant ink is the mid tone. Where the orphans sit matters more than
the count: in the siblings they are gouge chips inside textures; in the new plates they are
broken outlines (Rat Court), stray ray ends (Coalhand) and a checkerboard dither plus 1 px
diagonals (Brewer).

## The centre problem is solved

All three now have a clear focal subject in the middle: a crowned figure on a dais, a raised
lantern, an empty stool in a pool of light. None turns to mush. The remaining problems are
drawing errors in the focal subject and, above all, that the three no longer look like the
other five.

## Scores

| # | Criterion | Rat Court | Coalhand Lantern | Missing Brewer |
|:-|:-|:-:|:-:|:-:|
| 1 | Palette discipline | 8 | 8 | 7 |
| 2 | Silhouette and readability | 7 | 6 | 7 |
| 3 | Scale, grid and technical fit | 8 | 8 | 8 |
| 4 | Outline and line quality | 6 | 6 | 5 |
| 5 | Pixel cleanliness | 6 | 7 | 5 |
| 6 | Light, form and material | 7 | 6 | 7 |
| 7 | Value hierarchy in context | 8 | 7 | 7 |
| 8 | Style and set consistency | 5 | 5 | 4 |
| 10 | Originality and world fit | 8 | 6 | 8 |
| | **Overall (mean)** | **7.00** | **6.56** | **6.44** |
| | **Verdict** | **Does not ship** (8 under 6) | **Does not ship** (8 under 6) | **Does not ship** (8 and 4, 5 under 6) |

## Rat Court (7.00)

As a player at 1x on the page: a crowned creature on a dais of crates, flanked by two candles,
with a ring of rats facing it. "Rats have crowned a king" reads in about a second. The wager does
not appear.

- **1 Palette (8).** Three inks in order, paper used only for light. Nothing wasted, nothing
  doing meaning beyond the norm.
- **2 Readability (7).** The king reads as a king, but the head is drawn twice: a frontal face
  (two eyes and a mouth bar under the crown) and a profile snout with its own eye pointing at the
  sceptre. The crown's three square prongs read as a chess rook or as ears. The foreground rats
  are Char on a Char floor and exist only through their broken rims.
- **3 Technical (8).** Exact canvas, binary alpha, frame matches the set.
- **4 Lines (6).** The rims on all six rats and down the king's back are dashed single pixels of
  Dark oak, not a continuous line; at 1x they shimmer. The tail is a thin, jagged line that
  wanders into the crates.
- **5 Cleanliness (6).** 147 orphans, almost all in those dashed rims. The halo and floor
  hatching are deliberate and clean.
- **6 Light and form (7).** One clear source (the halo behind the king) and the floor glint
  agree. The king is a flat cut-out; the striped belly is the only form cue.
- **7 Values (8).** The eye goes to the king against the halo first, then the candles, then the
  rats. Correct order.
- **8 Set (5).** See Set consistency below.
- **10 World fit (8).** Squat crates and low dais suit Act 1's shape language; the court of rats
  adds story.

Fixes:
1. Pick one head: a profile rat head (snout to the right, one eye, one ear behind the crown) and
   delete the frontal eyes and mouth bar.
2. Make the crown a crown: a band with three pointed tines (1 px tips) and a Paper jewel, not
   three square blocks.
3. Replace the dashed rims with a continuous 1 px Oak or Paper rim along each rat's back and the
   king's shoulder, or cut the rats out of a lit floor band so they read as dark on light.
4. Put the wager in the picture: a die or a coin stack on the top crate under the king's paw.

## Coalhand Lantern (6.56)

As a player: a figure holds a lantern up in a pillared hall with light on the floor. I read
"keeper with a lantern". I do not read "smith", "cistern" or "pool".

- **1 Palette (8).** Clean three-ink use; the reflection ladder on the water is well judged.
- **2 Readability (6).** The arm and lantern are strong. The hammer on the left shoulder is a
  flat-topped block beside an equally round head, so the pair reads as a top hat or a chimney.
  The torso is filled with Dark oak rule lines, so where it crosses the halo the body becomes
  see-through and the waist dissolves into the floor. No feet, no waterline.
- **3 Technical (8).** Exact canvas, binary alpha, frame matches.
- **4 Lines (6).** The lantern rays are 1 px broken diagonals with irregular runs and isolated
  end pixels; they look scratched rather than cut. Arm and shoulder edges step unevenly.
- **5 Cleanliness (7).** Only 31 orphans, nearly all ray ends. The rest is orderly.
- **6 Light and form (6).** The lantern as source and the reflection path agree, but the backlit
  figure has light lines running through it, which contradicts a solid body against a light.
- **7 Values (7).** The lantern takes the eye first. But at 64% Char this is by far the darkest
  plate in the set; the lower half is an empty dark field that reads as a hole in the page.
- **8 Set (5).** See below.
- **10 World fit (6).** Act 2 is tall arches, S-curves, drips and ripples. Here there are
  straight posts and flat ruled walls, no arch, no ripple; the water reads as a plank floor.
  Nothing hints at the sister or the lost wager.

Fixes:
1. Make the figure solid Char inside its outline (delete the torso rule lines) and give it a
   continuous 1 px Paper rim on the lantern side only.
2. Separate the hammer from the head: hold it lower in the free hand, head down, or rest it on
   the shoulder with the haft clearly crossing the back so the head stands 3 or more px off the
   skull. A leather apron edge or bare forearm would also say "smith".
3. Stand him knee deep: a broken Paper waterline across the shins with two or three concentric
   ripple arcs, so "pool" reads.
4. Turn the flat posts into the springers of two tall arches meeting above the halo; add a few
   drips from the arch soffits.
5. Redraw the rays as a few cleaner wedges (2 px at the root tapering to 1) with consistent runs,
   or drop them: the halo already carries the light.
6. Lift the bottom third with sparse Oak water rules so the plate is not 64% Char.
7. Optional story beat: a small second figure or a ribbon tied to the lantern for the sister.

## Missing Brewer (6.44)

As a player: an empty stool in a pool of lantern light, barrels, a doorway. "Someone is gone"
reads at once; it is the best told of the three. Then the doorway reads as a tall oval mirror.

- **1 Palette (7).** Legal and ordered, but Dark oak does the whole wall (42% of the plate), so
  the image sits on the mid tone where every sibling sits on Char and paper.
- **2 Readability (7).** Stool, light and barrels read. The arch on the right is drawn as a
  complete ellipse laid over two door jambs: the lower half of the ellipse was never removed, so
  it reads as an oval mirror on legs. The hanging striped object and the small rectangle with a
  round end by the stool are both ambiguous at 1x (apron? tap? tankard?).
- **3 Technical (8).** Exact canvas, binary alpha, frame matches.
- **4 Lines (5).** The arch ellipse error above; barrel staves and hoops are fine-ruled and
  dither towards grey at 1x; the floorboard joints are 1 px diagonals made of isolated pixels.
- **5 Cleanliness (5).** 358 orphans, the most in the set: a checkerboard dither under the stool
  (the only dither in all eight plates, and it turns to grey mush at 1x), the floor diagonals,
  and dotted vertical marks inside the light cone.
- **6 Light and form (7).** Top light from a hanging lantern, a cone and a pool: correct and
  clear. The stool's shadow should be a solid Char shape, not a checker.
- **7 Values (7).** The eye lands on the stool first, which is right, but the big dark doorway is
  the second strongest shape and competes; the mid-tone wall flattens everything else.
- **8 Set (4).** The most divergent plate: brick grid, mid-value field, perspective floor and a
  dither pattern make it look like a game background, not a print.
- **10 World fit (8).** Cellar barrels and squat brick suit Act 1; the empty stool and the dropped
  object add story.

Fixes:
1. Erase the lower half of the ellipse so the arch is one Oak line from jamb to jamb over a Char
   void. Or replace it with a low barrel vault, which suits Act 1 better.
2. Replace the checker under the stool with a solid Char cast shadow (three legs as 1 px lines).
3. Make the dropped object unmistakable: a mallet and a spigot, or an overturned tankard with a
   Paper spill trailing towards the dark doorway (that also answers "where did he go").
4. Knock the wall back to Char with sparse Dark oak brick joints, keeping paper for the light
   only; this also fixes the palette balance and set consistency.
5. Draw floor joints as 2 px stepped runs or drop them; the floor needs only the light pool.
6. Clarify the hanging object: an apron needs ties and a bib; a coat needs a collar and
   shoulders.

## Set consistency (all three, the blocking criterion)

Laid out with the other five (`sheet_all_vignettes_2x.png`), the three new plates are
immediately a different hand. The siblings are gouge cuts: paper dominant (27 to 36%),
ragged vignette edges falling away to bare paper inside the frame, broken organic textures,
asymmetric compositions. The new three are ruled engravings: full-bleed dark ground to the
frame, mechanically even horizontal rule hatching, symmetric layouts. Either style is good; the
set cannot mix them.

To bring them in, for all three:
1. Let each picture fall away to bare paper inside the frame with a ragged gouged edge, as the
   siblings do, targeting 25 to 35% paper.
2. Break the ruled hatching: vary line length and end lines in chips and nicks so it reads as
   cut wood, not machine ruling. Keep the rules only where they describe light (halo, floor glint).
3. Push compositions off the central axis a little (the siblings never use mirror symmetry).

## Verdict

None of the three ships. Rat Court is closest (7.00) and needs the head, crown, rims and set
consistency fixed. Coalhand needs the figure made solid and legible as a smith in a pool. The
Brewer has the best storytelling but the arch error, the dither and the mid-tone wall must go.
