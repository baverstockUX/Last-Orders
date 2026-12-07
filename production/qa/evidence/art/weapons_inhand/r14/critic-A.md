# Critic A: Chain Flail in-hand attack strips (r14)

**Asset:** `char_newcomer_chain-flail-attack1_strip04.png`, `-attack2_strip04.png`, `-attack3_strip05.png`, `-heavy_strip08.png` (128 x 80 cells, anchor (64,79)).
**Scope:** the weapon, its smears and how it sits with the body. The body poses are reused from the approved Shortsword strips and are not re-scored. The icon is out of scope. Frame numbers are 0-based.
**Evidence viewed:** `chain_flail_4x.png`, `chain_flail_hit-frames_8x.png`, `chain_flail_act1_2x.png`, `check.md`; calibration against `cleaver_4x.png` (approved at 8+).
**Bible sections used:** 4.3, 4.6, 5.4, 5.5, Appendix A.

## Verdict

**Overall 7.3 / 10. Does not meet the 8.0 bar.** No criterion is below 6, and the automated check passes, so this is a clean-up return rather than a regeneration. The flail head is well designed and reads strongly in context, and the slack chain in the recovery frames has real weight. The set falls short on one dominant problem: in most anticipation and active frames the chain is drawn as a straight, rigid line, so at 1x the weapon reads as a morning star on a stick rather than a flail. The smears are also thinner and less anchored than the Cleaver's and Shortsword's.

## Scores

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | 0 off-palette, 16 to 17 colours, master palette only; Candle on heavy frame 2 per 5.5; player effects carry no red (4.3); the ring's Straw and Candle edge avoids the gilded d20 trio. |
| 2 | Silhouette and readability | 7 | The spiked head is the clearest shape in every frame, but the rigid chain in attack_1 frame 0, attack_3 frames 0 to 2 and heavy frames 0 to 1 hides the weapon's defining trait (a loose chain) in silhouette. |
| 3 | Scale, grid and technical fit | 8 | Canvas, anchor, binary alpha, frame counts and naming all correct; no opaque pixels on cell edges; head rests on the feet row in recovery without clipping. |
| 4 | Outline and line quality | 7 | Head outline is clean, but the chain's Ink outline is intermittent, and there is a stray Ink notch where the attack_1 frame 1 smear meets the head. |
| 5 | Pixel cleanliness | 7 | The chain is a 1 px run with no link rhythm (reads as wire); the attack_3 frame 1 streak starts inside the torso and crosses the belt; the attack_1 frame 1 junction artefact. |
| 6 | Light, form and material | 7 | The head has a good steel ramp (Ash, Pewter, Bone, Candle highlight) but its highlight sits centrally rather than on the top face, the head carries no Straw top rim (4.6.3), and chain and handle are barely differentiated from each other. |
| 7 | Value hierarchy in context | 8 | Over the Act 1 wall the head and smears pop well above 3:1; the smear frames are the brightest weapon pixels as intended; nothing competes with the hero's face or scarf. |
| 8 | Style and set consistency | 7 | Proportions sit with the body, but the smears are thin, detached crescents next to the Cleaver's and Shortsword's full, hand-anchored arcs; the heavy ring is a sanctioned new device and fits. |
| 9 | Animation | 7 | Counts and timings match 5.5 exactly and every swing has one smear frame; recovery follow-through is good; but anticipation frames show a taut chain where the head should lag and sag, which undercuts weight. |
| 10 | Originality and world fit | 7 | A plain iron flail suits a borrowed-gear cellar crawler and the Act 1 mood; no IP resemblance; no story detail beyond that. |

**Mean:** (8 + 7 + 8 + 7 + 7 + 7 + 8 + 7 + 7 + 7) / 10 = **7.3**.

## What works

- The four-point spiked head is a strong, readable shape at 1x and 2x, larger than the Shortsword tip without crowding the body.
- Recovery frames (attack_1 frames 2 and 3, attack_3 frames 3 and 4, heavy frames 4 to 7) give the chain a believable sag with the head resting near the ground: this is the best weight in the set and the model for the fixes below.
- Heavy frame 2: the overhead ring is round and smooth (4.3 player-owned effect), the Candle head flash lands on the correct frame, and the held hold-frame reads clearly as a spin.
- Heavy frames 3 and 4 do carry the head up and forward, then down in front, as briefed.

## Required fixes (to reach 8.0)

1. **Give the chain slack in the wind-ups.** attack_1 frame 0, attack_3 frame 0, heavy frame 0 and heavy frame 1: replace the straight hand-to-head line with a curve of 2 to 4 px sag, the head lagging behind and below the hand. The chain may stay taut only where the head is moving fastest (active frames and heavy frame 3).
2. **attack_3 frame 2:** the chain is still ruler-straight after the lunge; start the droop here (1 to 2 px sag towards the head) so frames 2 to 4 read as the head losing speed.
3. **Draw the chain as links, not wire.** Across all strips, break the 1 px line into an alternating Pewter N6 / Ash N5 rhythm every 2 px with a consistent Ink N1 outline, so it reads as chain at 1x and satisfies the 2 px cluster rule (5.4).
4. **attack_1 frame 1 smear:** remove the Ink notch at the smear and head junction; thicken the crescent's belly to 3 to 4 px to match the Shortsword and Cleaver smears; root the arc's trailing end nearer the hand so the arc's centre reads as the wrist, not a point in mid-air.
5. **attack_3 frame 1 smear:** stop the Straw and Candle streak at the forearm (it currently begins inside the torso and crosses the belt), and give it a slight downward curve following the head's path rather than a flat rule parallel to the chain.
6. **Head lighting:** move the Candle highlight to the head's top face and add a 1 px Straw W6 rim along its top edge in every frame (4.6.1 and 4.6.3), matching the top-of-weapon rim on the approved siblings.
7. **Handle versus chain:** make the grip a 2 px Dark oak W2 / Oak W3 block distinct from the steel chain, so the hand-to-chain join reads in heavy frames 2 and 3 and attack_1 frame 1.

## Advisory (not blocking)

- attack_2 is unused in play for this weapon, so its issues (straight chain in frames 0 and 2, smear tail detached at the bottom of frame 1) are noted but did not drive scores. If the strip ships at all, apply fixes 1 and 3 to it for consistency.
- Heavy frame 2: the ring's upper Pewter arc has no lower-value edge, so against lighter Act 2 or Act 3 walls it may soften; check it over those backgrounds before sign-off.
- The art bible 5.5 Heavy row says "Weapon flashes Candle on frame 3"; that is 1-based and agrees with the 0-based frame 2 used here. Worth clarifying in the bible alongside the known 5.1 anchor error.

## Re-review

Fixes 1, 3 and 4 alone should lift criteria 2, 5, 8 and 9 to 8; with fixes 5 to 7 the set should sit at 8.0 or just above, level with the Cleaver.
