# Critic B, round 6: hand-drawn tale-book woodcuts

Reviewer: Critic B (senior pixel artist, player-experience view). Date: 2026-12-07.
Judged only from the files on disk and the round 6 evidence sheets. Rubric: art bible Appendix A,
criteria 1 to 8 and 10 (still assets, criterion 9 not applicable); overall is the mean of the nine.
Ship rule: overall 8.0 or better and no criterion under 6.

## Measurements (PIL, scratch in /tmp/criticB6/)

| Plate | Canvas | Alpha | Colours (share of canvas) | 8-isolated px | 4-isolated px |
|:-|:-|:-|:-|:-|:-|
| rat-court | 224 x 124 | binary (0, 255) | W1 47.3%, W3 7.9%, W2 6.0%, paper 38.8% | 0 | 80 |
| coalhand-lantern | 224 x 124 | binary | W1 43.5%, W2 15.6%, W3 5.9%, paper 35.1% | 0 | 93 |
| missing-brewer | 224 x 124 | binary | W1 39.3%, W3 9.5%, W2 8.9%, paper 42.3% | 0 | 31 |
| dealers-shadow (processed sibling, for reference) | 224 x 124 | binary | W1 51.6%, W2 9.4%, W3 5.7% | 0 | 238 |

All three use exactly the three oak inks (Char W1, Dark oak W2, Oak W3) on transparent paper, and
the ruled frame (1 px rule, 1 px gap, 1 px rule) matches the processed siblings pixel for pixel.
No true orphans; the 4-isolated pixels are hatch and ray ends.

## Scores

| # | Criterion | Rat Court | Coalhand Lantern | Missing Brewer |
|:-|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | 8 | 8 |
| 2 | Silhouette and readability | 6 | 8 | 7 |
| 3 | Scale, grid and technical fit | 8 | 8 | 8 |
| 4 | Outline and line quality | 7 | 7 | 7 |
| 5 | Pixel cleanliness | 7 | 7 | 7 |
| 6 | Light, form and material | 7 | 6 | 8 |
| 7 | Value hierarchy in context | 8 | 7 | 7 |
| 8 | Style and set consistency | 6 | 6 | 8 |
| 10 | Originality and world fit | 8 | 7 | 8 |
| | **Overall (mean)** | **7.22** | **7.11** | **7.56** |
| | **Verdict** | Return | Return | Return (closest) |

None ships. No criterion is under 6, so all three are clean-up rather than redraw.

## The Rat Court's Wager (7.22)

**At a glance on the page (book_rat-court.png, 3x):** a crowned figure enthroned in a sunburst
between two candles, with dark shapes in the foreground. "A court with a king" lands. "Rats" does
not: the king is a crowned bell or hooded shape, and the four foreground rats, being tail-less
blobs with a single ear bump, sitting on rows of horizontal dashes, read as ducks on a pond.

- **2 Readability (6).** The king has no rat traits that survive at 1x: the crown replaces the ears,
  the snout is a 2 px nub towards the sceptre, and there is no tail. The pale vertical bar inside
  the body (between flank and sceptre, about 5 x 25 px of paper) reads as a gap or a pillar, not a
  lit flank. Fix: give the king a clear wedge snout in profile with a paper eye pixel, one round ear
  poking past the crown, and a long tail curling down over the front of the dais (W1, 1 to 2 px,
  a clean S). Close the pale bar to a 1 to 2 px lit edge. Give every foreground rat a tail of 8 to
  12 px trailing behind, a pointed snout, and a paper eye pixel; tails are the one rat signifier
  that never reads as anything else.
- **Floor hatching.** The rows of evenly spaced horizontal dashes are the bible's own water
  shorthand and they turn the court into a lake. Fix: break the floor into flagstones or straw
  (short irregular strokes at mixed angles, or a few cracked slab outlines), and drop the dash
  density towards the frame so the rats stand on ground.
- **4 Lines (7).** Burst rays step in uneven runs and several fragment mid-ray; the outer burst
  edge is ragged against the W1 mass. Fix: redraw rays as clean 1 px lines with consistent run
  lengths per angle, and end them on a clean circle or let them taper deliberately in 2 or 3 steps.
- **5 Cleanliness (7).** Ray fragments and the hatch marks on the king's chest (a stack of short W3
  dashes) look like noise rather than fur. Fix: either commit to 3 or 4 curved fur strokes that
  follow the belly, or remove them and let the silhouette work.
- **6 Light and form (7).** Candles and burst give a credible light, the stacked crates have good
  wood grain, but the king is one flat mass with no rim facing the candles. Fix: a 1 px paper or
  W3 rim on the king's shoulders and crown on the candle side.
- **8 Set consistency (6).** Beside the processed plates (dense engraved texture, varied marks)
  this is a flat, geometric sunburst graphic, and it uses the same burst device as Coalhand, so the
  two hand-drawn plates read as a pair from a different book. Fix: change one of the two devices
  (here: a ring of candlelight on the cellar wall, or a curtain of hanging sacks behind the
  throne) and add engraved texture to the large W1 mass (stone courses, gnaw marks, a banner).
- **10 World fit (8).** Die beside the throne is a good wager detail; candles and crates fit the
  Cellars. Keep.

## Coalhand's Lantern (7.11)

**At a glance (sheet, 1x):** a figure in a radiant glow holding out a lantern. "Lantern-Keeper"
lands immediately; it is the clearest single read of the three. "Cistern" and "deepest pool" do
not: the two posts and staggered dash band read as a timber hall with a brick floor.

- **6 Light and form (6).** The burst is centred near the figure's chest (about x 121 at 1x) while
  the lantern sits at about x 138, so the light comes from behind the man, not from the thing the
  tale is about. The lantern is an empty frame with no flame. Fix: centre the burst on the lantern,
  draw a 2 to 3 px flame in paper with a W3 core inside it, and put a 1 px paper rim down the
  figure's lantern-side arm, shoulder and face.
- **2 Readability (8).** Apron and outstretched arm read as a working man; the hammer over the
  shoulder is ambiguous (a detached square on a stick reads as a picture frame or a sign). Fix:
  make the hammer head a horizontal bar, about 6 x 3 px, joined to a visible haft, so the smith
  reads without the caption.
- **4 Lines (7) and 5 Cleanliness (7).** The figure is a stiff block (straight sides, no neck, no
  shoulder slope); rays at the top break into dashes and the fan of converging rays under the
  lantern is the noisiest area in the three plates. Fix: slope the shoulders, notch the neck, taper
  the apron; thin the fan below the lantern to every other ray.
- **7 Value (7).** The eye goes to the torso, the largest dark mass in the brightest area, before
  the lantern. The lantern-centred burst above fixes this.
- **8 Set consistency (6).** Same flat sunburst as Rat Court, large flat W1 masses with no
  engraved texture, unlike the processed Drowned Choir sibling that shares its act. Fix: as above,
  one burst device across the set at most; give the walls engraved stone courses.
- **10 World fit (7).** Act 2 calls for tall arches, long verticals, ripples. Fix: replace the two
  posts with the springing of two tall arches, make the water band ripple (short curved strokes,
  wider apart towards the front) and show the man knee-deep with a broken reflection of his legs,
  not standing on a floor. A single tale detail (a small second figure's shape in the reflection,
  or a ribbon tied to the lantern ring) would carry the sister and lift this to 8 or 9.

## The Missing Brewer (7.56)

**At a glance (book_missing-brewer.png, 3x):** casks, an empty stool in a pool of light, and an
open arch with steps going down. "Someone went below and did not come back" reads in about a
second; this is the strongest storytelling of the three and sits most comfortably with the
processed siblings.

- **2 Readability (7).** The object on the floor right of the stool (about 5 x 6 px) is illegible
  at 1x: lantern, basket or tool tote. Nothing ties the scene to a brewer beyond casks. Fix: make it
  an unmistakable dropped lantern on its side (ring handle, horizontal body, paper glass), or a
  cask tap and mallet; set a tankard on the stool seat so "his stool" has an owner.
- **4 Lines (7) and 5 Cleanliness (7).** Barrel ends and the arch are clean. The brick wall doubles
  its marks: W1 mortar dashes and W2/W3 shading dashes run along the same courses, leaving many 1 px
  high broken fragments, and the patch above and left of the barrels is mottled. Fix: one system
  per tone, for example W1 mortar lines only in the shadow ring and W3 short strokes only in the
  lit centre, with 2 px minimum dash length.
- **7 Value (7).** The three cask ends are as bright and as large as the stool's pool of light and
  pull the eye left. Fix: drop the cask ends a step (W3 hatching across the lower half) so the
  stool and the arch are the two brightest, most isolated shapes.
- **6, 8, 10 (8 each).** Top key from the wall lamp, lit floor pool and the cast shadow under the
  stool are consistent; Act 1 squat vaults and casks fit; the steps down into the dark are the
  right detail. Keep.

## Top fixes, in order of value

1. **Rat Court: make the rats rats.** Tails on every rat and the king, wedge snouts, eye pixels;
   re-hatch the floor as stone or straw so it stops reading as water.
2. **Coalhand: let the lantern be the light.** Centre the burst on it, draw the flame, rim the
   figure on that side.
3. **Set consistency: one sunburst at most.** Rat Court and Coalhand share a flat clip-art burst
   that the processed plates never use; replace it in at least one and add engraved texture to the
   big W1 masses in both.
4. **Coalhand: build the cistern.** Tall arches, rippling water, knee-deep figure with a broken
   reflection; a hint of the sister.
5. **Missing Brewer: name the absent man.** A clear dropped lantern or tap and mallet, a tankard on
   the stool, calmer brick hatching and dimmer cask ends.
