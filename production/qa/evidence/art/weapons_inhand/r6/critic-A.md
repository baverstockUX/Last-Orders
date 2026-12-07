# Critic A: Newcomer in-hand weapon strips (r6)

Scope: rapier, cleaver and chain flail attack1/2/3 and heavy strips, 128 x 80 cells, on the
Newcomer's existing body poses. Rubric: art bible Appendix A, with 4.3, 4.6 rule 3, 5.4 and 5.5.
Frames are 0-based. Timing and holds come from data and shared code, and are not scored as art faults.

Evidence read: `check.md`, `rapier_4x.png`, `cleaver_4x.png`, `chain_flail_4x.png`, all three
`*_hit-frames_8x.png`, and `rapier_act1_2x.png`. I did not open the cleaver or flail in-scene
composites or the 24 x 24 weapon icons. Criterion 7 for those two weapons therefore comes from
the strips, and I could not compare the strips with the icons. I did not read section 8.2. The
file names in the brief follow `char_newcomer_<weapon>-<anim>_stripNN`.

Automated check: every strip has 0 off-palette colours, binary alpha and no opaque pixels on a
cell edge. Frame counts and frame_ms match 5.5 exactly (4/4/5/8).

## Scores

| # | Criterion | Rapier | Cleaver | Chain Flail |
|:-|:-|:-:|:-:|:-:|
| 1 | Palette discipline | 8 | 8.5 | 8.5 |
| 2 | Silhouette and readability | 7.5 | 8.5 | 8.5 |
| 3 | Scale, grid and technical fit | 9 | 9 | 9 |
| 4 | Outline and line quality | 8 | 8 | 8 |
| 5 | Pixel cleanliness | 7.5 | 8 | 7.5 |
| 6 | Light, form and material | 7.5 | 8 | 8 |
| 7 | Value hierarchy in context | 8 | 8.5 | 8 |
| 8 | Style and set consistency | 8.5 | 8.5 | 8.5 |
| 9 | Animation | 7.5 | 8.5 | 8.5 |
| 10 | Originality and world fit | 8 | 8 | 8.5 |
| | **Overall (mean)** | **7.95** | **8.35** | **8.30** |
| | Verdict (bar 8.0, no criterion under 6) | **Below bar, by a hair** | Passes | Passes |

## Rapier: 7.95

What works: the thrusts read as thrusts. The blade is about 22 px at the hit in attack1/2/3 and
about 27 px in the heavy, so it reads as clearly longer and finer than the Shortsword. The swept
Straw guard gives it an identity even when the blade is thin. On each hit frame the blade turns
fully bright: rising in attack1 f1, falling in attack2 f1 and level in attack3 f1, so the high,
low and deep lines are easy to tell apart. In the Act 1 composite the bright hit-frame blades stand
out clearly from the brick.

Fixes (each one lifts a criterion under 8):

1. **The heavy hit looks the same as attack3's hit (criterion 9).** `heavy` f2 and `attack3` f1
   share the same lunge body, a level blade and the same cross glint at the tip. The heavy's blade
   is only about 5 px longer. The coiled-lunge heavy should be the bigger moment. Option A: add a
   2 to 3 px Candle streak along and just behind the blade on `heavy` f2 only, a tapering thrust
   trail from the guard back towards the elbow, so the heavy gets a smear and the light thrusts
   keep their bright-blade smear. Option B: make the `heavy` f2 tip glint a larger 4-ray burst
   (5 px arms, about 2 px longer than attack3's) so its hit reads bigger. Option A is preferred
   because it also meets 5.4, "exactly one smear frame", with a visible motion shape. Keep the ray
   count under 8 so it cannot be confused with the d20 starburst (Principle 2).
2. **A possible orphan pixel (criterion 5).** In `attack2` f1 there is a single light pixel about
   1 px left of the guard, at shoulder height (top-right panel of the 8x hit-frames). If it is not
   part of the knuckle bow, remove it. If it is, join it to the bow so the cluster is 2 px or
   larger.
3. **The grey blade is lost on brick (criteria 2 and 6).** In the non-hit frames (`attack1` f0 and
   f3, `attack2` f0 and f3, `attack3` f3 and f4, `heavy` f0, f1 and f5 to f7) the 1 px Pewter
   blade nearly disappears against the mid-value Act 1 brick. Give the top or outer edge of the
   blade a Bone N7 or Straw W6 line (the 4.6 rule 3 "top of weapon" rim), or add a 1 px Ink edge
   under the blade where it crosses the wall. At 50% scale the blade otherwise drops out and only
   the guard remains.
4. **Optional:** `heavy` f1 (the coil) has the blade raised behind the head. Pulling the tip 2 px
   further back would exaggerate the anticipation by the 2 to 4 px that 5.4 asks for.

## Cleaver: 8.35

Strong set. The heavy rectangular blade with its hang hole reads as a butcher's cleaver at 1x. The
four moves are clearly different: attack1 chops down (raised overhead in f0, arc in f1, low in f2),
attack2 rises (low in f0, arc in f1 trailing below the blade, raised in f2), attack3 is an overhead
finisher that lands in a crouched impact in f2, and the heavy is a wind-up from behind, a raise
overhead and a Candle-flashed impact. The cleaver's weight shows in the crouched follow-through.

Non-blocking notes:

- **The flash and the smear merge on `heavy` f2.** The Candle-flashed cleaver head runs into the
  Candle smear, so the blade's leading edge and corner are lost and the result looks like one blob.
  Keep a 1 px Ink line between the head and the smear, or keep the cutting-edge row at Bone N7, so
  the cleaver's rectangle still reads inside the flash.
- **`attack2` f1:** the end of the smear tail breaks into 1 px-wide stubs below the blade. Trim the
  tail or thicken it to 2 px (the minimum cluster in 5.4).
- `attack3` f1 and `heavy` f2 share a pose and arc shape. The heavy's taller arc and the flash
  separate them well enough, but extending the heavy's arc start 2 to 3 px further would widen the
  gap.

## Chain Flail: 8.30

The best weight in the set. The chain sags and the ball hangs in recovery (`attack1` f3, `attack3`
f3 and f4, `heavy` f4 to f7), which gives the follow-through the 10-level description in
criterion 9 asks for. The flat sweep on `attack3` f1, a horizontal Straw/Candle wedge under the
chain, is different from the overhead arc on `attack1` f1. The heavy's overhead spin ring is
original and reads at once as hitting both sides. The spiked Pewter ball has no red, so it stays
clear of the enemy-hazard rule in 4.3.

Non-blocking notes:

- **The spin ring sits high (`heavy` f2).** The ellipse is at about head height plus, roughly 48 to
  52 px above the feet, so it looks as if it would pass over 40 to 46 px grunts. Lower it 4 to 6 px,
  or tilt it so the front arc dips to shoulder height. Check this against the actual heavy hitbox
  with the game-designer; it is a readability point, not a ruling on the hitbox.
- **Pixel cleanliness (criterion 5).** The `attack2` f1 smear tail ends in 1 px stubs, as on the
  cleaver, and the far-left end of the `heavy` f2 ring breaks into a loose Pewter fragment. Join or
  trim both. attack2 is not in the flail's combo, so it is lower priority.
- **The chain is rigid on the way up.** In `attack2` f2 and `heavy` f3 the chain is a dead-straight
  vertical line, so the weapon briefly reads as a mace on a stick. A 1 px kink near the hand would
  sell the chain.
- The `attack3` f1 smear is noticeably more yellow (Straw and Honey) than the Candle-cored arcs on
  `attack1` f1 and the other weapons. This is acceptable under 4.3 (Candle or Straw core). Keep it
  only if the different colour for the sweep is intended.

## Summary

Cleaver and Chain Flail meet the 8.0 bar. The Rapier falls just short at 7.95. Its heavy needs a hit
that reads bigger than attack3's, its thin blade needs a rim to survive the wall, and one possible
orphan pixel needs checking. With fix 1 and fix 3 the rapier would clear 8.
