# Critic A: Newcomer in-hand weapon strips (r5)

Scope: `char_newcomer_{rapier,cleaver,chain-flail}-{attack1,attack2,attack3,heavy}_stripNN.png`.
Rubric: art bible Appendix A, with 4.3, 4.6 rule 3, 5.4, 5.5 and 8.2.
Evidence read: `<weapon>_4x.png`, `<weapon>_hit-frames_8x.png`, `rapier_act1_2x.png`,
`chain_flail_act1_2x.png`, `check.md`. Frames are 0-based. "Held frame" means frame 1 of attack1/2/3
and frame 2 of heavy, which the game holds through the hit.

Automated check (check.md): all 12 strips have exact 5.5 frame counts and timings, binary alpha,
0 off-palette pixels, 16 to 17 colours, nothing touching the cell edges. Criterion 3 is strong on
all three weapons, and the palette check passes.

Not scored as faults (out of scope by design): the shared body poses and the hold behaviour.
Smears with no Ink outline are not marked down either, because the approved Shortsword smears
use the same treatment.

## Scores

| # | Criterion | Rapier | Cleaver | Chain Flail |
|:-|:-|:-:|:-:|:-:|
| 1 | Palette discipline | 8 | 8 | 8 |
| 2 | Silhouette and readability | 8 | 8 | 7 |
| 3 | Scale, grid and technical fit | 9 | 9 | 9 |
| 4 | Outline and line quality | 7 | 8 | 8 |
| 5 | Pixel cleanliness | 7 | 8 | 8 |
| 6 | Light, form and material | 8 | 8 | 8 |
| 7 | Value hierarchy in context | 8 | 8 | 8 |
| 8 | Style and set consistency | 8 | 8 | 8 |
| 9 | Animation | 8 | 7 | 8 |
| 10 | Originality and world fit | 8 | 8 | 8 |
| | **Overall (mean)** | **7.9** | **8.0** | **8.0** |

No criterion falls below 6. Cleaver and Chain Flail meet the 8.0 bar with no margin. Rapier
misses it by 0.1, and line and pixel cleanliness on two hit frames are the cause.

## Rapier (7.9, does not pass)

What works: the high-line and low-line thrusts in attack1 and attack2 read clearly as different
attacks. The coiled heavy really does coil: at frame 1 the blade is drawn back over the head.
Heavy frame 2 is a strong held frame, with a Candle blade, a crisp 5 px cross glint and a swept
Straw guard. The blade reads at 2x in the Act 1 scene, and the warm guard keeps the hero the
warmest thing on screen (Principle 3).

Fixes:
1. **attack2 frame 1 (criterion 5): orphan pixel.** A single Pewter or Bone pixel sits on its own
   just in front of the face, above the guard. Delete it. The blade also breaks into dashes
   because Ink and dark pixels interrupt its run. Redraw it as one unbroken 1 px line with
   consistent steps going down to the tip (for example runs of 3, 3, 3, 3), with no gaps.
2. **attack1 frame 1 (criterion 4): broken blade.** The last segment before the tip is offset by
   1 px and reads as detached. The step runs are uneven, roughly 4, 3, 6, 3. Use even runs
   (8.2 "Clean lines") so the thrust reads as one rigid line. A rapier must never look bent.
3. **attack3 frame 1 (criterion 9): glint on the wrong frame.** The described tip glint appears
   on frame 2, which comes after the held hit, so the player never sees it while the hit lands.
   Move the glint (the same 5 px cross as heavy frame 2) onto frame 1 and leave frame 2 as a
   plain blade.
4. Optional (criterion 2): at 50% size the 1 px blade on the non-hit frames (attack1 frame 3,
   attack2 frame 3) almost disappears. Add a 1 px Ash underside to the Pewter blade along its
   first 6 to 8 px from the guard, which gives it a 2 px base without fattening the tip.

Fixes 1 and 2 alone should lift criteria 4 and 5 to 8, giving an overall of 8.1.

## Butcher's Cleaver (8.0, passes at the bar)

What works: the cleaver head is the most readable weapon silhouette in the set, a big
rectangular chopper with a hang hole. Each of attack1, attack2 and attack3 has exactly one smear,
on its held frame (5.4). The rising cut in attack2 clearly opposes the downward chop in attack1
(5.5 "opposite arc"). The overhead finisher in attack3 starts at frame 0 with a clear 2 to 4 px
exaggerated anticipation.

Fixes:
1. **heavy frame 2 (criterion 9, the main fix): the held hit frame is a wind-up.** Frame 2 shows
   the cleaver raised straight overhead and flashed Candle. Because the game holds this frame
   through the hit, the player sees the weapon above the head while the hit lands in front. The
   Rapier and the Flail both put their strike on frame 2; the Cleaver leaves its strike and smear
   on frame 4. Keep the Candle flash as the semantic heavy cue (5.5), but draw frame 2 at the
   impact: the cleaver brought down and forward at hip height in front of the body, with the
   heavy's single smear arc from overhead down to the head. Then make frame 4 the follow-through
   with no second smear, keeping one smear per swing.
2. **heavy frame 2 (criterion 5): the hang hole reads as a face.** On the flashed, nearly flat
   Candle head, the single dark hang-hole pixel and the rounded top make the head read as a small
   ghost. While it is flashed, either drop the hole or set it in Pewter, and keep the
   square-cornered blade outline from the other frames.
3. Minor (criterion 4): in attack2 frame 1 the tail of the smear breaks into a detached grey
   step-run at its lower end. End it in a clean 1, 1 taper joined to the arc.

## Chain Flail (8.0, passes at the bar)

What works: the spin heavy at frame 2 is the best frame in the submission. The Candle and Straw
ring reads clearly as hitting both sides, the chain and the head sit on top of it, and the
"player-owned effect" rule (4.3: no red, round smooth shapes, Candle and Straw) is followed
exactly. The flat sidearm sweep in attack3 frame 1 has a distinct horizontal line of action. In
scene the Pewter head reads well against the Act 1 brick.

Fixes:
1. **attack1 frame 1 (criterion 2): it reads as a mace, not a flail.** The head sits almost at
   the fist with roughly 3 to 5 px of visible chain, so at 1x and at 50% the weapon's defining
   trait (the chain) is lost. Lengthen the visible chain to at least 8 to 10 px between the grip
   and the head, drawn as alternating Pewter and Ash 1 px links, and move the head lower and
   further forward along the smear. Do the same in the recovery frames, attack1 frames 2 and 3.
2. **attack1 frame 1 (criterion 5):** the single Candle pixel on the bottom spike is a 1 px
   cluster (5.4). Make it a 2 px glint, or drop it and rely on the smear.
3. **attack3 frame 1 (criterion 4):** the sweep smear is thin and stepped unevenly near the hand.
   Widen it to 2 px at its middle and give it a clean 1, 2, 3 taper towards the grip.

## Cross-weapon notes

- Rim (4.6 rule 3): the body's Straw rim is intact on all held frames. The weapons carry no
  separate Straw rim on their top edges on non-flash frames. This is acceptable on bright steel,
  but adding a 1 px Bone top edge to the Cleaver head and the Flail head would complete the rule.
- Value (4.5): every weapon clears the background at well over 3:1 in the Act 1 composite. No
  weapon uses the Gold, Spark and Candle trio, so Principle 2 holds.
