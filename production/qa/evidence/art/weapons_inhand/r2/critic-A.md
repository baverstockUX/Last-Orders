# Critic A: Newcomer in-hand weapons, round 2

Rubric: art bible Appendix A, with 4.6 rule 3 (rim), 5.4, 5.5 and 8.2. Bar: 8.0 overall, no criterion below 6.
Evidence: `r2/<weapon>_4x.png`, `r2/cleaver_act1_2x.png`, `r2/rapier_act1_2x.png`, `r2/check.md`. Round 1 reports were not read.
Frame indices below are 0-based. Playback stretching and the held frames (index 1 of attack1/2/3, index 2 of heavy) are taken as given.

**Confidence note.** My viewer showed the 4x sheets at about 2x effective size, so I judged silhouettes, arcs, smears and value with confidence. Single-pixel claims (orphans, the exact rim pixels, doubled corners) are lower confidence, and each one is marked "verify".

## Machine checks (check.md)
- Palette: 0 off-palette pixels and 16 to 17 colours in every strip. Alpha is binary. Frame counts match 5.5 (4/4/5/8).
- **Opaque pixels on a cell edge:** the light strips show 69 to 87. That is roughly the feet on row 79 plus a little. The heavies are much higher: **rapier 141, chain flail 123, cleaver 114**. This points to weapon pixels touching the side or top cell edges in the heavies (the rapier lunge tip at heavy 2 to 4, the flail spin ellipse at heavy 2, the raised cleaver at heavy 2). A tip clipped flat at the cell edge reads as a cut-off blade. Verify each heavy frame and either pull the weapon 1 to 2 px inside the cell or confirm the tip ends cleanly.

## Scores

| # | Criterion | Rapier | Cleaver | Chain Flail |
|:-|:-|:-:|:-:|:-:|
| 1 | Palette discipline | 8 | 8 | 7 |
| 2 | Silhouette and readability | 7 | 8 | 8 |
| 3 | Scale, grid and technical fit | 7 | 8 | 7 |
| 4 | Outline and line quality | 7 | 7 | 7 |
| 5 | Pixel cleanliness | 8 | 8 | 7 |
| 6 | Light, form and material | 7 | 7 | 7 |
| 7 | Value hierarchy in context | 7 | 8 | 7 |
| 8 | Style and set consistency | 8 | 8 | 7 |
| 9 | Animation | 7 | 6 | 8 |
| 10 | Originality and world fit | 8 | 8 | 8 |
| **Overall** | | **7.4** | **7.6** | **7.3** |

No weapon reaches 8.0, so none ships yet. No criterion falls below 6, so all three are close.

## Rapier (7.4)
What works: it reads at once as a different weapon. The long thin blade, the brass guard and the straight-line thrusts contrast clearly with the Shortsword's arcs. The heavy is a real lunge, and its thrust-plus-streak lands on index 2, the frame the game holds. The Candle streak along the blade is a good thrust smear and keeps 5.4's one-smear rule.

Fixes:
1. **Blade value and width (criteria 2, 4, 6, 7).** In `rapier_act1_2x` the 1 px grey blade almost vanishes against the Act 1 brick. In all strips, on the extended frames (attack1 1 and 2, attack2 1 and 2, attack3 1 and 2, heavy 2 to 4), make the blade a 2 px cluster for the inner two-thirds: a Bone/Candle top edge (the 4.6 rule 3 "top of weapon" rim, Straw W6 at the forte) over a Pewter lower edge. Taper it to 1 px only for the last 4 to 6 px of the tip, and keep the Ink outline on the underside.
2. **The four-thrust string needs variety (criterion 9).** Attack1 index 1 and attack2 index 1 thrust along nearly the same line, so the four-hit string reads as one repeated frame. Angle attack2 index 1 to 2 by 2 to 3 px (a high-line thrust angled slightly down, or a low line) so that alternating thrusts read as distinct.
3. **The finisher must read as the biggest hit (5.5: attack3 is the "biggest arc of the combo").** Attack3 index 1 reaches only a few px beyond attack1 index 1. Extend it with a longer blade line and a longer streak (about +8 px), or add a short 2 px impact glint at the tip on index 1.
4. **Heavy edge count (criterion 3).** At heavy 2 to 4, confirm the tip is not cut by the right cell edge (see Machine checks).
5. Verify the grip contact at attack1 0 and heavy 1, where the blade hangs low behind a hand drawn for the Shortsword's raised pose. The fist must close around the grip, with no gap and no blade floating past the knuckles.

## Butcher's Cleaver (7.6)
What works: this is the strongest silhouette of the three. The square head reads at 1x even in the dark Act 1 composite. The Candle crescent smears match the Shortsword family, and the tight arc radius sells a short, heavy chopper. Attack3 index 2, where the cleaver is buried low, is a lovely weight beat.

Fixes:
1. **Attack1 and attack2 are near-duplicates (criterion 9, 5.5: "opposite arc to Attack 1").** In `cleaver_act1_2x` frames 1 to 3 and 5 to 7 share the same downward crescent, end pose and cleaver placement. The Cleaver's combo plays attack1 then attack2, so the second chop reads as a stutter. Redraw attack2 as the return stroke. At index 0 start the cleaver low behind (hip height). At index 1 draw a rising or forehand-horizontal crescent, mirrored vertically from attack1 index 1. At indices 2 and 3 finish high forward, not low.
2. **The heavy's held frame (criterion 9, readability).** Heavy index 2 is held through the active window, and it shows the cleaver straight up overhead, a wind-up silhouette, while the hit is live. Either flash the whole cleaver head Candle on heavy 2 (5.5: "weapon flashes Candle", which also tells the player "now"), or move the downward smear that now sits at heavy 4 to index 2.
3. **Material (criterion 6).** The head reads as a flat grey slab. Give it 3 tones plus highlight from one ramp: a Pewter body, a darker Ash spine at the top back, and a 1 px Candle/Bone cutting edge along the bottom. Add a Straw W6 rim along the top of the spine per 4.6 rule 3. Add a 2 px Dark oak handle with one Oak highlight so wood and steel read as two materials.
4. **Outline (criterion 4).** Verify that the head has a full Ink outline on every frame, especially where it overlaps the scarf at attack1 0 and heavy 1. Interior lines on the head should use the darkest steel tone, not Ink (8.2).
5. Heavy edge count of 114: verify that heavy 2 (cleaver raised) is not touching the top cell edge.

## Chain Flail (7.3)
What works: the heavy is the best idea in the set. The horizontal spin ellipse on heavy 2, the held frame, makes "hits both sides" readable from the silhouette alone. The attack1 index 1 arc is big and readable. The dangling head at attack1 3 and attack3 3 to 4 is real follow-through.

Fixes:
1. **Smear colour and weight (criteria 1, 8).** The flail smears (attack1 1, attack3 1, heavy 2 ellipse) are thin pale grey lines. The Shortsword and Cleaver use a thick Candle crescent. The 4.3 rule (player effect: Candle or Straw core) and set consistency both call for a Candle core. Make the arcs 2 to 3 px thick at the head end, tapering to 1 px towards the hand, in Candle with a Straw trailing edge. Do the same for the heavy ellipse, keeping a gap where it passes behind the head.
2. **The head's value against Act 1 (criterion 7).** The dark spiked ball (Pewter/Ash) sinks into the dark brick at rest frames (attack1 2 to 3, attack3 2 to 4, heavy 5 to 7). Add a 2 px Bone highlight cluster on top and a Straw W6 rim pixel run on its top-front (4.6 rule 3). Keep the Ink outline.
3. **Spikes (criterion 5).** At 4x the spikes read partly as single-pixel stubs. Rebuild the head as an 8 to 9 px round core with 4 to 6 spikes of 2 px clusters. Single-pixel spikes break 5.4's 2 px minimum cluster and boil frame to frame.
4. **The chain (criteria 4, 5).** A 1 px chain is acceptable as a line, but make it alternate two tones (Pewter link, Ash link) in 2 px runs so it reads as a chain rather than a wire. Keep curve steps consistent (1, 2, 3) where it sags at attack1 3 and attack3 3.
5. **Attack3 needs to outclass attack1 (5.5).** The finisher's arc at attack3 1 is about the same radius as attack1 1. Widen it by about 6 to 8 px and land the head on the ground plane at attack3 2 with a 2-frame dust or spark, or at least a 2 px Candle contact glint.
6. **Heavy edge count (criterion 3).** At 123 edge pixels, verify that the ellipse at heavy 2 is not clipped at the left or right cell edge, since it is the frame that sells the move.
7. Attack2 is not used in the flail combo (attack1 then attack3). It is fine as drawn. Do not spend clean-up time on it before the fixes above.

## Top fixes, ranked
- **Cleaver:** redraw attack2 as the opposite (rising) stroke, and flash or smear heavy 2.
- **Rapier:** thicken and rim the blade to 2 px with a Bone/Straw top edge, vary the attack2 thrust line, and lengthen the attack3 thrust.
- **Chain Flail:** give the smears a Candle core at 2 to 3 px, and give the head a highlight, a rim and spikes of 2 px clusters.
- **All:** resolve the heavy-strip cell-edge counts (verify clipping).
