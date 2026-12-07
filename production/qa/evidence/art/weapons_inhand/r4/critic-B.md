# Critic B: in-hand weapon strips, round 4

Scope: char_newcomer_{rapier,cleaver,chain-flail}-{attack1,attack2,attack3,heavy}. Rubric: art-bible Appendix A.
Evidence used: r4 `<weapon>_4x.png`, `<weapon>_hit-frames_8x.png`, `check.md`, the icons at 8x, plus pixel checks on the strips.
Frames are 0-based. The body poses are shared with the Shortsword set and the held hit frame is set by shared code. Neither counts against these strips.

## Automated and pixel checks
- check.md: 0 off-palette pixels, binary alpha, nothing touching a cell edge, frame counts 4/4/5/8. Passed.
- Isolated (orphan) opaque pixels: 0 in all 12 strips.
- Leftover Shortsword pixels: I compared each strip with the Shortsword strip and listed steel-coloured pixels that are identical at the same position. Every match is either a shared body pixel (belt buckle, the grey hair wedge in heavy f2/f3, which the Shortsword heavy has too) or a spot where the new weapon happens to cover the old blade's path. I could not see any old-sword remnant at 4x or 8x.

## Scores (criteria 1-10, then overall)

| Criterion | Rapier | Cleaver | Chain Flail |
|:-|:-:|:-:|:-:|
| 1 Palette | 8 | 8 | 8 |
| 2 Silhouette/readability | 7 | 8 | 8.5 |
| 3 Scale/grid/tech | 8 | 8 | 8 |
| 4 Outline/line | 7 | 7 | 8 |
| 5 Pixel cleanliness | 8 | 8 | 7 |
| 6 Light/form/material | 7 | 8 | 8 |
| 7 Value hierarchy | 8 | 7 | 8 |
| 8 Style/set consistency (incl. icon match) | 7 | 8.5 | 8 |
| 9 Animation | 7 | 8 | 8.5 |
| 10 Originality/world fit | 8 | 8 | 8 |
| **Overall** | **7.5** | **7.85** | **8.1** |

Bar 8.0: Rapier FAIL, Cleaver FAIL (narrowly), Chain Flail PASS. No criterion falls below 6.

## Rapier (7.5)
Good: the blade length is consistent at about 23-24 px in every hit frame. The gold curled guard matches the icon, and the hand sits inside the guard. The thrusts read as thrusts, and the heavy shows a clear coil (f1) followed by a lunge (f2-f4).
Fixes:
1. **attack1 f1 (held hit frame), blade line:** the rising blade steps unevenly (runs of 3, 2 and 3 px with a 2-to-1 px width wobble), and a mid-grey segment breaks the highlight partway along. Redraw it as an even 1:3 or 1:2 slope that is 1 px wide past the forte, with a single continuous light edge on top.
2. **attack2 f1 (held), blade design:** the blade is 3 px wide at the hilt and tapers like a dagger. That does not match attack1/attack3/heavy (1-2 px) or the needle-thin icon. Keep it 2 px at the forte and 1 px from mid-blade on.
3. **attack2 f1, line:** the "low line" points only slightly down from the same shoulder-height hand, so at 1x it is hard to tell from attack1. Drop the tip a further 4-6 px, or lower the hand to hip height, so that high line and low line are distinct at a glance.
4. **Smear/thrust accent (attack1 f1, attack2 f1, attack3 f1, heavy f2):** no thrust uses a distinct streak. The only accent is a brightened blade, which reads as a lighting change and not as motion. Add one 1 px thrust streak per swing behind the hilt along the blade axis (the same smear colour as the Cleaver and Flail arcs). Do it on the hit frame only, to keep one smear per swing.
5. **heavy f1 (coil):** the blade crosses the head horizontally, and the dark pommel lump on the left plus the white tip line on the right tangle with the hair silhouette at 1x. Move the blade so it sits above the head with 1 px of clearance, or angle it back over the shoulder, so the head outline stays unbroken.

## Cleaver (7.85)
Good: the blade matches the icon closely (rectangular slab with a hang hole and a short brown handle), and its size stays consistent across frames. The attack1 downward chop and the attack2 rising cut each read clearly, with one clean arc per swing that is lit from the top.
Fixes:
1. **attack3 f1 (held hit frame):** the cleaver head lands on the hip and thigh, and its grey ramp merges with the grey-purple trousers. The white column on the blade's left edge reads as a second smear rather than an edge highlight. Either move the blade forward of the leg so it has its own dark outline against the background, or give it a full 1 px ink outline where it overlaps the trousers. Cut the white column back to a 1 px top/edge highlight.
2. **attack3 overall:** as an "overhead finisher", f0 (raised) to f1 (strike) lands low and tucked beside the body, which reads smaller than the attack1 chop. Extend the striking arm and let the blade finish 4-6 px further out in front at f1/f2, so the finisher has the biggest silhouette in the string.
3. **attack2 f1:** the smear tail thins to a 1 px dotted line near the feet. End it 3-4 px earlier, or keep it at 2 px, to avoid the broken look.

## Chain Flail (8.1, passes)
Good: the spiked head matches the icon. The attack3 flat sweep reads at 1x, and the heavy f2 spin ring on both sides is the strongest frame in the set. The chain stays attached to the hand in every frame.
Polish, not blocking:
1. **attack3 f1:** the smear starts at the belt and runs through the hip, where it reads as a stray line across the body. Start it in front of the torso, at the hand or beyond it.
2. **attack1 f1:** the arc ends in a long flat grey tail (top left) that goes past the start of the swing. Trim it by about 6 px.
3. **Icon match:** the wooden handle shown in the icon is almost hidden in the fist in every frame. Show 2-3 px of brown handle past the fist on the hit frames.

## Light direction
The top key light holds on the Cleaver and the Flail heads (light top faces, darker undersides). On the Rapier, the blade's light and dark sides swap between attack1 f1 and attack2 f1. Fix this with the blade redraw in Rapier fixes 1-2.
