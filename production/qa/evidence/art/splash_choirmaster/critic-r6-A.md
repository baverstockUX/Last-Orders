# Critic A (art director lens): Tidal Choirmaster splash figure, round 6

Asset: `assets/art/ui/splash/ui_splash-tidal-choirmaster_figure_128x120.png` on its shipped backdrop.
Viewed: the round 5 to round 6 sheet at 1x and 3x, the in-game entrance capture, my own composites at 4x and 6x
(curl close-up on magenta), a black silhouette at 1x and 50 %, and the Cellar Warden and Croupier's Champion cards at
3x for calibration. Rubric: art bible Appendix A, read with 4.5, 4.6, 5.3, 5.4 and 8.2. Still asset, so the overall
is the mean of nine criteria (9, Animation, does not apply).

## What round 6 fixed

The wave is now one body of water rising to a curl over the figure, not three hills. At 1x and in the entrance
banner the first read is "a wave breaking towards the boss", which round 5 did not give. The foam line is a clean
diagonal from the near corner into the lip, the face ridges fan from under the curl, and the claw, baton and cuff
stand clear of the water. The face, red eyes and pipe crown still lead.

## Criteria

| # | Criterion | Score | Notes |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | 0 off-palette; T for cloth, N for bone and metal, C for water, F only for eyes and throat. C ramp is a second material ramp, not a second accent; used in order (C6 foam, C5 lip, C4 lit backs, C3 body, C2 faces, C1 pocket). T6 rim per 4.6 for Act 2. |
| 2 | Silhouette and readability | 8 | Pipe crown is the dominant trait at 1x and at 50 %. The wave adds nothing to the silhouette (the curl sits inside a smooth dome on the left), but it does not muddy the crown either; same as round 5 in this respect. |
| 3 | Scale, grid and technical fit | 8 | 128 x 120, binary alpha, bbox 0,2,127,118, open bottom row as on the passed siblings, name correct, 0 orphans. |
| 4 | Outline and line quality | 8 | Ink outline closed; the curl's outer contour steps cleanly (runs 1, 2, 3 going round the back). Interior lines are selective and in local darks. |
| 5 | Pixel cleanliness | 7 | No orphans, but the face ridges are long slivers 1 px tall running 8 to 20 px, which at 4x read as streaks or brushed hatching rather than the 2 px-plus chunky clusters of the Warden's boulder or the Champion's coat. 114 single pixels across the figure; most of the remaining ones on the wave sit on ridge tips. |
| 6 | Light, form and material | 7 | Top key holds: lit lip, foam on top, lit C4 ridge backs, darks underneath. Water is clearly a different material from the teal cope. Weak point: the tube is a flat C1 oval (about 22 x 16 px) ringed by a lip of near uniform thickness and value, so at 3x to 6x it reads as the open mouth of a jug or a pipe end seen from above. It rhymes with the organ pipe tops (pale lip round a dark mouth), which confuses the water read. The lip does not thin to its tip and the hollow has no back wall. |
| 7 | Value hierarchy in context | 7 | Eye goes face, eyes, then the pale lip; the lip and foam line are now the brightest large mass after the face and pull a little. Rows 72 to 117 still have 37.2 % of pixels under 1.5:1 against the backdrop, against 32.3 % (Drowned) and 25.4 % (Bellwether); the foot of the wave is mostly C2 and C1 where the siblings show cope teal, so the bottom left of the card sinks into the backdrop. |
| 8 | Style and set consistency | 8 | Same rig, crown, skull, hood and claw as the passed Drowned card; sits in the row. The wave's rendering (long thin streaks) is finer grained than the set's chunky planes, which is the only drift. |
| 10 | Originality and world fit | 8 | The wave makes the Veteran form legible and belongs to the Choir Basin's drowned theme. No IP resemblance; no text or marks. |

**Overall: 7.7** (69 / 9). Lowest criterion 7. Does not meet the ship rule (8.0).

## Ranked fixes

1. **Make the tube water, not a mouth.** Taper the lip: 4 to 5 px thick at the back, 2 px at the tip, and let the tip
   hook down and break into the face (2 or 3 short C6 or C5 clusters, not a closed ring). Drop the pale C6 ring on
   the lip's inner edge so the underside of the lip is C4 then C3. Inside the hollow add a back wall: a C2 band
   (3 to 5 px) along the upper back where light comes through the lip, with C1 kept only to the lower front pocket,
   so the flat C1 oval shrinks to about half its area and reads as a curling hollow. This alone should lift 6 to 8
   and remove the pipe-mouth rhyme with the crown.
2. **Lift the foot of the wave.** Replace the C2 and C1 foot rows with C3 and carry one C4 ridge back to the bottom
   edge on the right half, so rows 72 to 117 under 1.5:1 come down to the Drowned card's 32 % or below. Keep the
   one dark pocket directly under the curl.
3. **Chunk the ridges.** Three ridges, not four; make each lit back 2 px tall at its widest and taper over 3 or 4
   steps (runs 3, 2, 1) instead of long 1 px slivers, matching the facet size on the Cellar Warden's boulder.
4. **Spray (minor).** The two 2 x 2 C6 clusters are lost at 1x; either make one of them 3 x 2 or remove both. Not
   blocking.

Fix 1 is the one that matters; 2 and 3 are small and can go in the same pass.
