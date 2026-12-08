# Splash figures, Drowned Choirmaster set: critic A (art director), round 1

Date: 2026-12-07. Rubric: `design/art/art-bible.md` Appendix A, read with sections 4.5, 4.6, 5.3, 5.4 and 8.2.
Still assets, so the overall is the mean of criteria 1 to 8 and 10. Ship rule: 8.0 or better, nothing below 6.

Viewed: each figure at 1x and 4x over a flat teal ground, 7x crops of the far cope, chest and bell,
`sheet_old_new_1x_3x.png`, `ingame_entrance_tidal_choirmaster.png`, and the idle strip of
`assets/art/sprites/drowned_choirmaster/` (via `choirmaster_v2/contact_sheet_2x.png` and a 3x crop).
Calibration: shipped Cellar Warden, Croupier's Champion and Croupier figures in `assets/art/ui/splash/`.

## Measured (my own count, 8-neighbour, same colour)

| Figure | Colours | Orphan px | Note |
|:-|:-|:-|:-|
| drowned-choirmaster | 15 | 23 | singles on pipe mouths (43,35), (43,44), (42,48) and a run on the claw and baton (94 to 106, 74 to 90) |
| tidal-choirmaster | 23 | 27 | as above plus two in the wave (45,104), (35,109) and two on the throat (71,66), (72,71) |
| bellwether | 20 | 18 | pipe singles plus the bell claw (108,82), (108,83) |
| cellar-warden / croupiers-champion / croupier | 22 / 22 / 26 | 24 / 35 / 40 | calibration |

Orphan counts are at or below the shipped set, so cleanliness is judged on what the orphans and clusters are, not their number.
Binary alpha, canvas and palette check as reported in `metrics.md`; I did not re-run the palette check.

## Common to all three cards

The redraw is a large step towards the sprite: pipe crown, bone skull with Ember eyes and broken teeth, teal hood,
grey linen chest. It now reads as the same boss on the entrance screen. Three things hold all three cards under 8:

1. **One grey ramp does every job.** Skull (bone), pipes (metal), linen chest (cloth) and, on the Bellwether, the bell
   all sit on Pewter N4 to N7 at nearly the same values. At 1x the face does not separate from the crown or from the
   chest below it; the head reads as a grey blob at the hub of grey rays, and the face and chest form one grey column.
   This costs criterion 1 (ramp doing every job), 6 (materials not distinct) and 7 (the eye is not led to the face first;
   only the red eyes rescue it).
2. **Likeness drift in the crown and hair.** The sprite carries the pipes as an upright organ bank close behind the
   shoulders, tallest in the centre, all within roughly 20 degrees of vertical, and has long dark teal strands of hair
   or weed hanging either side of a long gaunt face down to the chest. The card fans seven pipes radially, two of them
   nearly horizontal, like a sunburst, and the face is short and round with only a short beard. Recognisable, but the
   silhouette is a different shape from the one the player fights.
3. **The baton is lost.** A 1 px grey N5 to N8 diagonal with no outline. On the sprite the baton is the brightest thing
   on the figure (bone white, lit tip); on the card it disappears against the backdrop's diagonal light shafts at 1x.

Smaller: the chest linen is shaded in vertical 1 px stripes that read as banding at 3x; the far cope (left) is
broken into many small irregular teal clusters that are busier than the Warden's or Champion's cloth; pipe mouth notches are
single Ink pixels (5.4: minimum cluster 2 px).

## 1. Drowned Choirmaster (`ui_splash-drowned-choirmaster_figure_128x120.png`)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 7.5 | T plus N plus F3 eyes only, Ember used semantically; N carries bone, metal and cloth |
| 2 | Silhouette and readability | 8 | crown makes a strong, unique silhouette at 1x and 50% |
| 3 | Scale, grid and technical fit | 8 | correct canvas, binary alpha, palette pass, same rig as set |
| 4 | Outline and line quality | 7 | clean Ink outer and selective interior; baton has no outline; jagged runs on far cope edge |
| 5 | Pixel cleanliness | 7 | single-pixel pipe notches, chest stripe banding, busy far-cope clusters |
| 6 | Light, form and material | 7 | top key and T6 rim correct; bone, metal and linen not distinguished |
| 7 | Value hierarchy in context | 7 | eyes pop, but face competes with crown and chest at the same grey |
| 8 | Style and set consistency (incl. sprite likeness) | 7 | same game and rig; crown arrangement, missing long hair, round face and faint baton drift from the sprite |
| 10 | Originality and world fit | 8 | organ-pipe choirmaster is ownable and belongs to the Choir Basin |
| | **Overall** | **7.4** | does not ship |

Fixes, ranked:
1. Split the greys: keep the skull as the lightest grey block (N6 to N8 highlight on brow and cheekbones), drop the
   linen chest two steps (N3 to N5), and move the pipes to a tarnished metal read (N3 to N6 body with T4 to T6 verdigris
   lips and a T3 tarnish band), so face, crown and chest are three values and the face is first.
2. Regroup the crown as the sprite's upright organ bank: pipes rising behind the hood within about 20 degrees of
   vertical, tallest at centre, none near horizontal. The silhouette keeps its width from the cope, not the pipes.
3. Add the sprite's long teal weed hair falling either side of the face to the chest (T2 to T4, 2 to 3 px strands),
   and lengthen the face 2 to 3 px towards the sprite's gaunt proportion.
4. Baton: 2 px wide, bone N7 with an N8 tip, Ink outlined, so it reads at 1x over the light shafts.
5. Clean-up: 2 px pipe mouth notches, replace the chest's vertical stripes with 2 to 3 broad folds, merge the far-cope
   clusters into 3 tones plus highlight.

## 2. Tidal Choirmaster (`ui_splash-tidal-choirmaster_figure_128x120.png`)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 7 | adds C1 to C6 wave and F1 F2 throat on top of T: two accent ramps beyond Ember eyes |
| 2 | Silhouette and readability | 8 | as base, the wave gives a strong horizontal base the base card lacks |
| 3 | Scale, grid and technical fit | 8 | as base |
| 4 | Outline and line quality | 7 | as base; wave crest line is clean |
| 5 | Pixel cleanliness | 7 | as base plus two orphans in the wave; foam blobs are round pillowed lumps |
| 6 | Light, form and material | 7 | as base; foam is pillow shaded (4.6.2) |
| 7 | Value hierarchy in context | 7 | the navy wave frames the bust well, but the grey problem at the head remains |
| 8 | Style and set consistency (incl. sprite likeness) | 7 | as base; Veteran mark consistent with the old Tidal card |
| 10 | Originality and world fit | 8 | the rising wave tells the Veteran's story clearly |
| | **Overall** | **7.3** | does not ship |

Fixes, ranked:
1. Fixes 1 to 5 of the base card (shared rig).
2. Foam: replace the round white blobs with flat stepped crest caps that follow the wave line (top-lit, shadowed on
   the underside), no outline-following shading.
3. Remove the wave orphans at (45,104) and (35,109).
4. Palette: if C is the Veteran mark, drop F1 F2 from the throat (keep Ember for the eyes only) so the card carries one
   accent ramp beyond T; or record the exception in the bible.

## 3. Bellwether (`ui_splash-bellwether_figure_128x120.png`)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 7.5 | W1 to W3 only on the handle and F1 F2 throat; the bell adds a fourth job to N |
| 2 | Silhouette and readability | 8 | the bell is large and obvious at 1x, the right Veteran tell |
| 3 | Scale, grid and technical fit | 8 | as base |
| 4 | Outline and line quality | 7 | bell outline and lip clean; claw on the handle is a shapeless blob |
| 5 | Pixel cleanliness | 7 | fewest orphans of the three, but the claw cluster and chest banding remain |
| 6 | Light, form and material | 7 | bell has a good specular stripe, but bell, pipes and face are the same metal-grey |
| 7 | Value hierarchy in context | 7 | bell competes with the face for first look; the bell top overlaps the lowest right pipe |
| 8 | Style and set consistency (incl. sprite likeness) | 7 | as base; the hand holding the bell does not read as a hand |
| 10 | Originality and world fit | 8 | clear Veteran identity, fits the Basin's bell motif (bell hangs in the room) |
| | **Overall** | **7.4** | does not ship |

Fixes, ranked:
1. Fixes 1 to 5 of the base card (shared rig), with the bell given its own material: a tarnished bronze or
   verdigris read (T ramp body with N highlight stripe), not the pipe and face grey, to match the bell hanging in the room.
2. Redraw the claw on the handle: three bone knuckles (2 px each) with dark finger gaps wrapped round the handle, the
   thumb over the top, like the base card's baton claw.
3. Separate bell and pipe: move the bell 3 to 4 px down and right, or shorten the lowest right pipe, so the bell
   silhouette is not stacked on a pipe.

## Verdict

None of the three ships at round 1 (7.4, 7.3, 7.4; no criterion below 6). The single highest-value change is the
same on all three: separate bone, metal and cloth into distinct values so the face leads, then regroup the crown and add
the hanging hair to match the sprite's silhouette.
