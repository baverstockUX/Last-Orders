# Critic B: Newcomer in-hand weapon strips (r1)

Scope: the `rapier`, `cleaver` and `chain-flail` strips for attack1/2/3 and heavy, compared with the shipped `shortsword` strips and the 24x24 icons. Rubric: art bible Appendix A, plus sections 3, 4.1, 4.6, 5.4, 5.5 and 8.2.
Method: I viewed the evidence sheets, the 2x scene shots and my own 6x and 14x crops. I ran pixel checks with PIL and numpy: frame-identity hashing, a diff against the shortsword, detached-island search, a count of non-Ink pixels that touch transparency, and the highlight centroid against the metal-cluster centroid.

## Machine-backed observations

- All 12 strips use the palette with binary alpha and match the 5.5 frame counts and timings. None has a detached island, and none clips the top, left or right of its cell.
- **The Rapier lights are one animation.** attack1 frames 0-3 are pixel-identical to attack3 frames 0-3. attack2 frames 0-2 are also identical to them; only attack2 f3 differs, and it equals attack3 f4. Every rapier light uses the shortsword *attack3* lunge body.
- **The Rapier heavy is mostly reused light frames.** heavy f0 = attack1 f0, f3 = f4 = attack1 f2, f5 = f6 = attack1 f3, and f7 = attack3 f4. Only f1 (the draw-back) and f2 (the smear) are new art.
- **Cleaver attack3 frames 0-4 are pixel-identical to cleaver heavy frames 3-7.** The same holds for Chain Flail attack3 and heavy frames 3-7. The finisher and the heavy share their whole strike and recovery.
- **Cleaver light direction is wrong.** On the main metal cluster, the Bone and Candle highlight sits *below* the cluster centre in 7 non-smear frames: attack1 f0 (+1.4 px), f2 (+2.6) and f3 (+2.1); attack2 f3 (+2.3); attack3 f3 (+2.4) and f4 (+1.2); heavy f6 and f7 (the same frames as attack3 f3-f4). On the shortsword the highlight is almost always above centre. This is the mark of one pre-shaded cleaver rotated per frame, which rotates its light with it (4.6 rule 1).
- **The smear outline changed.** The shortsword smears have non-Ink pixels on the open edge (117 and 67 in attack1 and attack2 f1). The cleaver smears have 0, so they were re-outlined in Ink. That is a style drift from the shipped set.
- **The Chain Flail has unoutlined single pixels.** Its spikes and chain links leave 1-5 bare single pixels per frame. The heavy f2 spin ring has 106 unoutlined pixels, and its bright Candle half is at the *bottom* (highlight +7.9 px below centre).

## Rapier

| # | Criterion | Score | Note |
|:-|:-|:-:|:-|
| 1 | Palette | 8 | On palette. Bone/Ash blade, Honey guard matches the icon. |
| 2 | Silhouette / readability | 7 | A thrust reads at 2x in scene. The long 1px blade is clearly a rapier. |
| 3 | Scale / technical fit | 8 | Canvas, anchor and alpha correct. |
| 4 | Outline / line | 7 | The f1 smear is three parallel streaks split by Ink gaps, so it reads as a fork or trident at 1x and 2x. The f0 trailing blade steps cleanly. |
| 5 | Cleanliness | 8 | No orphans or leftover sword pixels found. |
| 6 | Light / form | 7 | The blade is neutral. Heavy f2 lacks the Candle weapon flash that 5.5 asks for on frame 3; only the tip is Candle. |
| 7 | Value in context | 7 | The 1px blade thins out over dark stone at 1x. |
| 8 | Set consistency | 7 | All lights are a deep lunge. The figure never stands for a quick jab, so the rapier set looks heavier than the shortsword set. |
| 9 | Animation | **5** | Three identical light strips. The heavy is a light with one extra windup frame and duplicated holds (f3=f4, f5=f6, which read as a hitch). The heavy does not read differently from the lights. |
| 10 | World fit | 7 | Fits. |
| | **Overall** | **7.1** | Fails: below 8, and criterion 9 is below 6. |

Top 5 fixes:
1. **Give attack1, attack2 and attack3 distinct thrust lines.** attack1 should be a quick high-line jab from the shortsword attack1/2 standing body (short step, blade at shoulder height in f1-f2). attack2 should be a low-line jab with the blade angled down about 15 degrees in f1-f2. Keep the deep lunge only for attack3, so the 4-hit string (attack1 reused for the 4th hit?) shows variety.
2. **Make the heavy a real lunge.** In heavy f2-f4 the front foot should travel 6-10 px further than the attack3 lunge, the torso should drop 2 px, and the blade should reach about 8 px beyond the light reach (currently both end at x=114). Replace the duplicate f4 and f6 with an overextension frame and a recover-with-settle frame.
3. **Flash the blade on heavy f2.** Per 5.5, draw the whole blade Candle N8 on heavy f2, not just the tip.
4. **Redraw the thrust smear in attack1, attack2 and attack3 f1 and heavy f2.** Use one solid tapering wedge (3 px at the hilt to 1 px at the tip, Candle core with Bone edge) instead of three parallel streaks separated by Ink.
5. **Hold the blade at 2 px where it stays on screen.** In f2 and f3 of each light, add a 1px Ash underside to the blade so it holds at 1x over Act 1 stone. Alternatively, give it a Straw W6 top rim per 4.6 rule 3, which the guard already implies.

## Butcher's Cleaver

| # | Criterion | Score | Note |
|:-|:-|:-:|:-|
| 1 | Palette | 8 | On palette; the Ash/Pewter/Bone blade matches the icon. |
| 2 | Silhouette / readability | 8 | The best of the three. The slab shape reads at 1x and 2x in scene, and the raised windups are clear. |
| 3 | Scale / technical fit | 8 | Metal cluster is a consistent 64-84 px across frames. |
| 4 | Outline / line | 7 | Rotated blade edges are mostly clean. The smear crescents are now Ink-outlined, unlike the shipped shortsword smears. |
| 5 | Cleanliness | 7 | attack2 f2 has Straw pixels inside the hanging hole, and the Ash spur below the fist there sits where the shortsword pommel was. |
| 6 | Light / form | **5** | The highlight is on the underside in 7 frames (listed above). The rotated sprite carries its light with it. |
| 7 | Value in context | 8 | Pops over Act 1 stone. |
| 8 | Set consistency | 7 | The hanging hole appears in some frames and is missing in others (attack1 f3, attack2 f3). The icon's long wooden handle is mostly absent; in attack1 f3 the blade butts straight onto the fist. |
| 9 | Animation | 6 | attack2 is an upward cut (blade rises from low-back to overhead across f0-f2), not a chop. attack3 equals the heavy tail, so the heavy differs only by its windup. The smear is the sword-width crescent. |
| 10 | World fit | 7 | A butcher's cleaver in a tavern dungeon fits. |
| | **Overall** | **7.1** | Fails: below 8. |

Top 5 fixes:
1. **Fix the light direction.** Re-shade the blade per frame rather than rotating one sprite. Bone N7 and Candle N8 belong on the top and spine edge, Ash N5 on the underside. Frames: attack1 f0, f2 and f3; attack2 f3; attack3 f3 and f4 (= heavy f6 and f7).
2. **Make attack2 a chop.** Re-pose it as a downward diagonal chop from the opposite shoulder. f0 should raise the cleaver behind the head on the far side, and f1's smear should sweep down to the front of the hip. This keeps 5.5's opposite-arc rule while honouring "3 heavy chops".
3. **Separate the heavy from attack3.** attack3 should be a shorter overhead chop (less windup height, a smaller crescent). The heavy keeps the full overhead and gets a 2-4 px deeper crouch on f4/f5 plus a heavier impact pose. At the moment attack3 frames 0-4 are byte-identical to heavy frames 3-7.
4. **Clean up attack2 f2 and keep the design consistent.** Remove the Straw pixels inside the hole and the old pommel spur below the fist. Show the hole (2x2 Ink) and 3-4 px of W3 Oak handle in every non-smear frame where the blade face is visible, including attack1 f3 and attack2 f3, so it matches the icon.
5. **Match the smears to the shipped set.** Either restore the shortsword smear treatment (open Candle edge, no outer Ink) or get art-director sign-off on outlined smears for all weapons. Widen the crescent by 1-2 px at the leading end to carry the cleaver's mass.

## Chain Flail

| # | Criterion | Score | Note |
|:-|:-|:-:|:-|
| 1 | Palette | 7 | The head is Ash/Dusk, but the icon's head is Pewter/Bone, so the material ramp drifts. |
| 2 | Silhouette / readability | **5** | The head is about 6 px and the chain is Ink with single Pewter specks. At 1x and 2x it reads as a mace or a pebble on a stick. In the attack1 f0 windup the weapon is a dark knot over the fist. |
| 3 | Scale / technical fit | 8 | Canvas, anchor and alpha correct. |
| 4 | Outline / line | 6 | The spikes are bare 1px pixels without Ink, and the spin ring has no outline. The chain reads as broken Ink noise. |
| 5 | Cleanliness | 6 | 1px spikes and links break the 5.4 minimum cluster of 2 px. The attack1 f0 tangle is noise. |
| 6 | Light / form | 7 | The head's highlight is mostly up. In the heavy f2 ring the bright half is at the bottom. |
| 7 | Value in context | **5** | The Ash head sinks into the Act 1 stone at 2x (`chain_flail_act1_2x.png`). |
| 8 | Set consistency | 6 | The head is much smaller and darker than the icon's spiked ball. |
| 9 | Animation | **5** | attack2 f1: the chain is rigid and straight up from the fist, with no drag or lag. The arcs are no wider than the sword crescent, so "wide" does not read. The heavy has two smears (f2 ring, f4 crescent) and only hits forward, not both sides. attack3 equals the heavy tail. |
| 10 | World fit | 7 | Fits. |
| | **Overall** | **6.2** | Fails: below 8, with 4, 5 and 8 at the floor and 2, 7 and 9 below it. |

Top 5 fixes:
1. **Enlarge and relight the head.** Make it an 8-9 px Pewter N6 / Bone N7 ball with Ash shadow underneath, a Candle highlight top-centre and 4-6 spikes of 2 px clusters with Ink outline, matching the icon. Do this in every frame, and recheck its value against Act 1 stone at 2x.
2. **Draw the chain as readable links.** Use alternating 2 px Pewter/Ash links with an Ink outline at least 6-10 px long, and make it sag or trail behind the motion. attack2 f1 should curve the chain behind the head's arc instead of standing it straight up. attack1 and attack2 f2 and f3 should trail the head 1 frame behind the hand.
3. **Make the arcs wide.** In attack1 and attack2 f1 the smear should follow the head's path at full chain length, a radius about 8-12 px larger than the sword crescent and sweeping about 180 degrees. Keep exactly one smear per swing.
4. **Make the heavy a spin that hits both sides.** Keep the f2 overhead ring and give it an Ink outline, with Candle on the top half. Then replace the shared forward chop (f3-f7) with a full-body spin: the head passes behind the figure in f3, and the ring or a low horizontal smear wraps both sides in one smear frame (f4). Drop the second crescent so 5.4's one-smear rule holds.
5. **Fix the attack1 f0 windup.** Show the head clearly above and behind the shoulder, clear of the hair and fist, with 3-4 visible links. Also settle whether attack3 is used at all: the brief says the flail has 2 arcs, but a 3rd light strip exists and duplicates the heavy.

## Notes for the caller (not scored against the art)

- The brief says "Rapier = 4 fast thrusts", but sprite.json carries 3 light strips. The brief says "Chain Flail = 2 wide arcs", but it carries attack_3. Confirm with gameplay which strips are used.
- The heavy's active-hold frame (index 2) works for all three: the rapier smear, the cleaver Candle flash and the flail ring.
