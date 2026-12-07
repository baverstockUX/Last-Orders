# Critic A: in-hand weapon strips, round 4

Scope: the Newcomer's `char_newcomer_{rapier,cleaver,chain-flail}-{attack1,attack2,attack3,heavy}` strips.
Rubric: art-bible Appendix A, with 4.3, 4.6 rule 3, 5.4, 5.5 and 8.2. Evidence read: `<weapon>_4x.png`,
`<weapon>_hit-frames_8x.png`, `cleaver_act1_2x.png`, `check.md`. Frames are 0-based.

The automated checks pass for all 12 strips: 0 off-palette pixels, binary alpha, 16 or 17 colours,
frame counts and timings exactly as in 5.5, and no opaque pixels on the cell edges. Because playback is
stretched to `data/weapons.json`, timings are not scored. Which heavy frame is held is set by shared
code and is not marked down. The body poses are shared with the Shortsword set by design.

Limits: the 4x sheets came to me downscaled to about 2x, so single-pixel claims rely on the 8x
hit-frame sheets only. I did not open the 24x24 icons, so I did not check that the weapon heads match
the icons. I opened only the cleaver's in-scene sheet.

## Scores

| # | Criterion | Rapier | Cleaver | Chain Flail |
|:-|:-|:-:|:-:|:-:|
| 1 | Palette discipline | 8 | 8 | 8 |
| 2 | Silhouette and readability | 8 | 8 | 8 |
| 3 | Scale, grid, technical fit | 9 | 9 | 9 |
| 4 | Outline and line quality | 7 | 8 | 8 |
| 5 | Pixel cleanliness | 7 | 8 | 8 |
| 6 | Light, form and material | 7 | 7 | 8 |
| 7 | Value hierarchy in context | 8 | 8 | 8 |
| 8 | Style and set consistency | 8 | 8 | 8 |
| 9 | Animation | 7 | 7 | 7 |
| 10 | Originality and world fit | 8 | 8 | 8 |
| | **Overall (mean)** | **7.7** | **7.9** | **8.0** |
| | Ship (bar 8.0, no criterion under 6) | No | No (just under) | Yes, with notes |

No criterion scored below 6.

## Rapier (7.7)

What works: attack1 (high line, blade angled up) and attack2 (low line, blade angled down) are clearly
different thrusts at 1x. The swept guard in Honey and Straw separates it from the Shortsword at a
glance. The step-in on attack3 reads well, and the tip glint on attack3 frame 2 and heavy frame 3 is a
nice touch.

Fixes:
1. **attack1 frame 1 (held):** the blade runs from the guard up to the tip in uneven stair steps,
   with notches near the tip, and its Candle and Bone highlight breaks into three separate segments,
   which reads as banding. Redraw the blade as a 2 px blade with even 4-pixel runs, a 1 px Ink
   outline and one unbroken highlight line along the top edge only (8.2, clean lines).
2. **attack2 frame 1 (held):** the blade swells to about 3 px mid-length, then narrows to a jagged
   lower edge. This looks melted, like a generation artefact. Make it the same even 2 px width as
   fix 1 all the way to a 1 px tip.
3. **heavy frame 2 (held) and attack3 frame 1 are nearly the same image:** same body, same flat
   blade, same Candle blade. The heavy does not read as heavier. Because the body is shared, give
   the heavy its weight through the weapon: add a 1-frame thrust streak (2 to 3 straight Candle
   and Straw lines trailing behind the guard, no arc) and a 2 px larger tip glint. This keeps 5.4's
   "one smear frame" rule while making the heavy unmistakable.
4. **heavy frame 1 (coil):** the blade lies across the head and scarf, so at 1x it disappears
   into the silhouette. Tilt it about 20 degrees so the tip clears the head outline by at least
   2 px behind the shoulder, keeping the coil readable.
5. **Material (criterion 6):** in all four held frames the blade is entirely Candle and Bone, with
   no steel shadow tone. Keep one row of Pewter or Ash along the underside of the blade so it stays
   steel under the top key light (4.6 rules 1 and 2), and keep Straw as the top-edge rim (4.6 rule 3).

## Butcher's Cleaver (7.9)

What works: the head is a clear, heavy rectangle with a hang hole that reads as a cleaver at 1x in
the Act 1 scene and stands out well against the brick. The arcs match the brief: attack1 is high,
then a downward chop; attack2 has the cleaver raised with the smear trailing below it, which reads
as a rising cut; attack3 is raised, then brought down. The anticipation in heavy frames 0 to 3 is
strong.

Fixes:
1. **heavy frame 2 (held): no Candle flash.** Section 5.5 says "Weapon flashes Candle on frame 3"
   (index 2), and the Shortsword's heavy frame 2 blade is flashed, but the cleaver's head stays
   Pewter grey with one light edge. Flash the head Candle N8 inside its Ink outline on this frame
   only, keeping the hang hole dark so the shape survives.
2. **attack1 frame 1 (held):** seen at this angle, the head becomes a fan or triangle and reads as a
   hatchet, not a cleaver. Keep the rectangular profile (square spine, straight edge, hang hole)
   as in attack2 frame 1, and move the smear's start 2 px clear of the hair rim. At the moment it
   touches the head outline, which flattens the head silhouette.
3. **attack3 frame 1 (held):** the head sits over the front knee and shin. Grey on the dark legs
   relies on the Ink outline alone, so the impact moment is the least readable frame in the set.
   Move the head 3 to 4 px forward of the knee, or drop the hand so the head clears the leg
   silhouette.
4. **Head size drift (criterion 9):** the head is about 10 x 12 px in attack3 frames 1 and 2, but
   only about 6 to 8 px in attack1 frames 2 and 3. Onion-skin the head across all four strips and
   hold it within 1 px (Appendix B, step 5), allowing only foreshortening that matches the rotation.
5. **Rim (4.6 rule 3):** the top of the head carries a grey or white highlight, not Straw W6. Add a
   1 px Straw run along the spine wherever the spine faces up (attack2 frame 2, attack3 frame 0,
   heavy frames 1 to 3).

## Chain Flail (8.0)

What works: this is the strongest set. The overhead spin ring in heavy frame 2 is excellent: an
elliptical smear around the head, with the ball outside it, makes "hits both sides" readable at 1x
in a single frame. The flat sweep in attack3 frame 1 has a horizontal smear under the chain, and the
overhead-to-low arc in attack1 frame 1 is very clear. The spiked ball, Pewter with Candle tips,
cannot be mistaken for any other weapon.

Notes (passes, but fix before polish):
1. **attack3 frame 4 and heavy frame 7 (recovery):** the ball sticks straight out at hand height
   on a taut chain while the body has relaxed upright. A flail at rest hangs. Let the chain sag and
   the ball drop below the hand (as in attack3 frame 3), which also improves follow-through
   (criterion 9).
2. **attack1 frame 1 (held):** the chain is about 4 px of straight line between hand and ball, so at
   1x it reads as a mace. Lengthen it by 2 to 3 links, or bow it slightly towards the smear.
3. **attack1 frame 1:** the bottom spike ends in a single Candle pixel that sits alone under the
   Ink outline. Either give it a 2 px tip or make it Ink (5.4, no single-pixel noise).
4. **attack2 frame 1** is not used by the flail's combo. Its smear starts below the ball and runs
   downwards and away from it, so it would read wrongly if it is ever wired up. This is low priority.

## Top fixes across the set

1. Rapier attack1 frame 1 and attack2 frame 1: redraw the held blades as an even 2 px blade with
   regular runs and one unbroken top highlight.
2. Rapier heavy frame 2: make it different from attack3 frame 1 (a thrust streak and a bigger glint).
3. Cleaver heavy frame 2: add the Candle flash required by 5.5.
4. Cleaver attack1 frame 1: restore the rectangular cleaver profile. Cleaver attack3 frame 1: move
   the head clear of the knee.
5. Chain Flail attack3 frame 4 and heavy frame 7: let the chain hang slack.
