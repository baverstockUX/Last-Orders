# Critic A: Newcomer in-hand weapon strips (r8)

Scope: `char_newcomer_{rapier,cleaver,chain-flail}-{attack1,attack2,attack3,heavy}_strip0N.png`.
Rubric: art bible Appendix A, plus 4.3, 4.6 rule 3, 5.4, 5.5 and 8.2.
Evidence used: `<weapon>_4x.png`, `<weapon>_hit-frames_8x.png`, `<weapon>_act1_2x.png`, `check.md`.
Frames are 0-based. Out of scope (per brief): stretched playback and held frames, and the shared body poses, including the grey wedge over the head.

Automated check (check.md): every strip passes. Frame counts and timings match 5.5 exactly, alpha is binary, there are 0 off-palette pixels and 16 or 17 colours per strip, and no pixels touch the cell edges.

## Scores

| # | Criterion | Rapier | Cleaver | Chain Flail |
|:-|:-|:-:|:-:|:-:|
| 1 | Palette discipline | 8 | 8 | 8 |
| 2 | Silhouette and readability | 8.5 | 8.5 | 8 |
| 3 | Scale, grid and technical fit | 8 | 8 | 8 |
| 4 | Outline and line quality | 8 | 8 | 7.5 |
| 5 | Pixel cleanliness | 7.5 | 8 | 7.5 |
| 6 | Light, form and material | 7.5 | 7.5 | 7 |
| 7 | Value hierarchy in context | 8.5 | 8.5 | 8 |
| 8 | Style and set consistency | 8 | 8 | 8 |
| 9 | Animation | 8.5 | 7.5 | 7.5 |
| 10 | Originality and world fit | 8 | 8.5 | 8 |
| | **Overall (mean)** | **8.05: passes, narrowly** | **8.05: passes, narrowly** | **7.75: fails** |

No criterion is below 6, so the ship rule depends on the overall score alone.

## Rapier (8.05)

Strengths: the thrusts read clearly at 1x. Attack1 and attack2 differ by line, high versus low. Attack3 frame 1 adds the tip glint, and heavy frame 2 has the larger cross glint, which builds up nicely. Drawing the blade in Candle as the smear on each hit frame meets the 5.4 rule of one smear per swing, and suits a thrusting weapon. The upright salute in attack3 frame 4 and heavy frame 7 gives the weapon character.

Fixes:
1. **The blade reads as brass, not steel, outside the hit frames (criterion 6).** On a blade 1 to 2 px thick, the Straw top-edge rim covers most of the blade. In the act 1 composite, attack1 frames 2 and 3, attack2 frames 2 and 3, attack3 frames 2 and 3, and heavy frames 3 to 6 all look gold. Fix: keep the Straw W6 rim only on the forte, the first 4 to 6 px from the guard, and on 1 px at the outer bend. Draw the rest of the top edge in Bone N7 and the underside in Pewter N6. Rule 4.6.3 asks for a rim on the top of the weapon. It does not ask for the whole weapon to be rim.
2. **Orphan pixel in attack2 frame 1 (criterion 5).** A single pale pixel floats between the cheek and the raised hand, just above the cup guard. Delete it.
3. **Floating quillon in heavy frame 2.** A horizontal Straw bar sits above the cup, separated from it by background pixels. Join it to the guard with an Ink pixel, or drop it 1 px so it touches the guard.
4. Optional, toward 9 on criterion 9: the heavy frame 1 "coil" holds the blade straight overhead, so it reads as a raise rather than a coil. Angling the tip back and down, behind the shoulder, by 2 to 4 px (the 5.4 anticipation exaggeration) would wind the spring.

## Butcher's Cleaver (8.05)

Strengths: the cleaver is the most readable of the three weapons. Its chunky rectangle is unmistakable at 1x, and the dark hanging-hole pixel in attack2 frame 1 is a good touch for the world. The chop, the rising cut and the overhead arcs all follow their bodies correctly, and each smear ends on the weapon.

Fixes:
1. **The three downward hit frames look alike (criterion 9).** Attack1 frame 1, attack3 frame 1 and heavy frame 2 all use the same right-hand crescent ending low in front, at nearly the same size. The heavy also shares attack3's body pose. The combo finisher and the heavy should each be the biggest arc of their move (5.5 Attack 3 note). Make attack3 frame 1's smear start 4 to 6 px higher and wider behind the head. Give heavy frame 2's smear its full 2 to 3 px extra thickness at the bottom, ending in a flat impact chip at the feet, so its silhouette differs from attack3's.
2. **The Candle flash merges with the smear in heavy frame 2 (criterion 6).** The Candle-flashed cleaver touches the Candle and Bone smear, and the blade's outline disappears into it. Keep a 1 px Ink N1 gap or outline along the cleaver's edge where it meets the smear, so the weapon's shape survives the flash.
3. **Rim check on the spine (criterion 6).** At 8x I cannot confirm a Straw W6 rim on the top or spine of the cleaver in the non-flash frames, for example attack1 frame 3 and heavy frames 6 and 7. The spine reads as Bone or Ash. If it has no Straw, add a 1 px Straw run along the spine, which 4.6.3 requires for the top of the weapon.

## Chain Flail (7.75): returns to clean-up

Strengths: the spiked head reads at 1x. The chain hangs straight down in the recovery frames (attack3 frames 3 and 4, heavy frame 7), which sells its weight, and the sidearm sweep in attack3 frame 1 is the clearest flail moment in the set.

Fixes, highest impact first:
1. **No Candle flash in heavy frame 2 (criteria 6 and 9; 5.5 Heavy: "Weapon flashes Candle on frame 3").** The rapier and cleaver both flash on that held frame, but the flail head stays Pewter and Bone. Because the head is one fixed drawing, add one variant of the head for heavy frame 2 only, with a Candle N8 fill, Bone N7 shading and an Ink outline. Of the three weapons, only the flail misses this rule.
2. **The chain is tangled in heavy frame 2 (criteria 2 and 4).** The chain is drawn as a triangle, with lines from an apex above the head running down-left and down-right. It reads as a tent frame rather than one chain from the fist. Draw a single chain from the raised fist to the head on the right. Let the elliptical smear carry the "both sides" read, and keep the fist visible above the ellipse's front edge instead of buried under its Straw and Candle band.
3. **The smear is detached in attack1 frame 1 (criterion 9).** The crescent stops about 7 px above the head, so it reads as a separate effect rather than the path of the head. Extend the smear's lower end so it meets the head's trailing (upper-left) side. Attack2 frame 1 has the same gap, though attack2 is outside the combo, so this is lower priority.
4. **The head has no Straw rim (criterion 6, 4.6.3).** At 8x the head's top spikes carry only a Bone highlight. Add 1 to 2 Straw W6 pixels on the top spikes, and on the top edge of the handle, to match the rapier's treatment.
5. Optional, toward 9 on criterion 9: a 45-degree rotated variant of the head, alternated through heavy frames 1 to 4, would make the spin turn instead of slide. The fixed drawing is acceptable at 8 but caps this criterion.

## Shared notes

- All three keep the scarf's follow-through from the body set, the Ink outline and the player's warm read against the cool act 1 walls. Value hierarchy in context is good, and no weapon competes with the gilded d20 trio. The rapier's 4-ray Candle glint uses only Candle, so it does not trip Principle 2.
- The Rapier and Cleaver pass only by 0.05. Rapier fix 1 and Cleaver fix 1 are the two changes that would give them real margin.
