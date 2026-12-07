# Critic A: Newcomer Chain Flail in-hand attack strips (r12)

**Scope.** Weapon, smears and weapon-to-body fit only. Body poses are the approved Shortsword
poses and are not rescored. Frame numbers are 0-based. Anchor (64,79) accepted per the known 5.1
doc error. attack_2 is unused in play, so its issues are weighted lightly.

**Inputs viewed.** `chain_flail_4x.png`, `chain_flail_hit-frames_8x.png`, `chain_flail_act1_2x.png`,
`icon_weapon-chain-flail_24x24.png`, raw `char_newcomer_chain-flail-heavy_strip08.png` and
`char_newcomer_chain-flail-attack1_strip04.png` at 1x, `r12/check.md`. Art bible 4.3, 4.6, 5.4,
5.5, 8.2 and Appendix A.

**Automated check.** All four strips pass: frame counts and frame_ms match 5.5 exactly
(4/4/5/8), binary alpha, 16 to 17 colours, 0 off-palette pixels, no opaque pixels on cell edges.

## Scores

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Master palette only, 0 off-palette; Pewter/Ash/Bone head, Oak haft, Candle-core player smears with no red (4.3); weapon top has no Straw W6 rim (4.6.3). |
| 2 | Silhouette and readability | 7 | Ball, chain and haft read as a flail in attack_1/3 and heavy 3 to 7, but at 1x heavy frame 2 reads as a halo with an arrowhead, and attack_1 frame 0 reads as an axe overhead. |
| 3 | Scale, grid and technical fit | 8 | Canvas, anchor, alpha, naming and cell margins all correct; weapon reach (about 32 px from hand) suits the 48 px figure. |
| 4 | Outline and line quality | 7 | Head and chain carry a clean Ink outline; spikes are single-pixel stubs, and the heavy ring is Ink-outlined while the light smears (and the approved Shortsword smears) are not. |
| 5 | Pixel cleanliness | 7 | No AI artefacts; parallel grey bands in the heavy ring's back half and in the attack_3 streak, plus a single-pixel staircase at the attack_2 smear tail. |
| 6 | Light, form and material | 7 | Top-lit head with a Bone highlight is consistent; the chain is effectively one or two tones and the head lacks the Straw rim, so steel and chain are barely separated. |
| 7 | Value hierarchy in context | 7 | Ink outline keeps the head visible on Act 1 brick, but the thin Pewter chain sits close in value to the Ash/Dusk wall and drops out at 1x. |
| 8 | Style and set consistency | 8 | Smear language (Candle crescent, Straw edge, Pewter taper) matches the approved Shortsword; the outlined perspective ring is a new device that is only half consistent. |
| 9 | Animation | 7 | Exact counts and timings, one smear per swing, good weight as the head settles on the floor in heavy 5 to 7; the attack_3 frame 1 rigid straight thrust is physically wrong for a flail. |
| 10 | Originality and world fit | 7 | A plain iron flail suits the Act 1 cellar mood and the borrowed-kit Newcomer, but it is generic with no story detail; no IP resemblance, no text. |

**Overall mean: 7.3 / 10.** No criterion below 6; palette check passed.
**Verdict: does not meet the 8.0 ship bar.** Return to clean-up with the fixes below.

## Fixes (0-based frames)

1. **heavy frame 2 (the held active frame, top priority).** Redraw the Candle flash head as the
   same four-spike ball silhouette used in frames 3 to 7, recoloured Candle, instead of the current
   right-pointing chevron that reads as a spear or arrowhead. Open a 1 px gap (or Ink break)
   between the ring's lower Straw edge and the hero's hair so the ring stops reading as a halo or
   hat at 1x. Thin the ring's back half to two tones (Pewter over Ash) to remove the Bone/Pewter/Ash
   banding, and let the haft line pass behind the back half of the ring so the depth reads.
   Confirm with the game-designer that the full 360 degree ring matches the heavy's hitbox; if the
   hitbox is frontal only, the back half should be visibly weaker.
2. **heavy frame 2 versus light smears.** Pick one rule for smear outlines. Either drop the Ink
   outline from the heavy ring to match the attack_1/2/3 smears and the approved Shortsword, or
   document the outlined ring as the heavy-only exception in 5.4.
3. **attack_3 frame 1.** A taut, perfectly straight chain with a straight streak reads as a spear
   thrust. Give the chain a slight trailing sag (2 to 3 px) behind the head and curve the streak
   into a shallow arc that starts at the hand, not under the arm near the belt; collapse the
   paired Straw and Candle lines into one tapered streak to remove the banding.
4. **attack_3 frame 2.** Let the chain start to droop (head 2 to 3 px lower than frame 1) so the
   transition to the ground contact in frames 3 and 4 has follow-through.
5. **attack_1 frame 0.** Separate the head from the haft overhead (offset the head 2 px from the
   hand and show 2 to 3 chain links) so it reads as a flail rather than a cross-hilted axe at 1x.
6. **All frames, weapon head.** Add a 1 px Straw W6 rim on the top edge of the head per 4.6.3
   (the brightest step stays Bone/Candle for the highlight). Thicken the spikes to 2 px at the base
   so they survive the 5.4 two-pixel cluster rule at 1x.
7. **All frames, chain.** Alternate Pewter and Bone links in 2 px segments with Ash underside so the
   chain has 3 tones and separates from the Ash/Dusk Act 1 brick; check it at 1x over the composite.
8. **attack_2 frame 1 (low priority, unused).** Replace the single-pixel staircase at the smear tail
   with consistent 1-2-3 runs per 8.2.
9. **Icon (advisory, not scored).** The 24 x 24 icon matches the in-hand haft and head materials,
   but the head reads more as a mace than a flail at size; showing 2 to 3 chain links would tie it
   to the strips. Its 24 x 24 size differs from the 16 x 16 icon rule in Section 7; confirm that
   weapon icons are an intended exception.

## What already works

- Timings and frame counts are exact, and the hold frames carry the smear as the game expects.
- The heavy's head path (behind at frame 1, spin at 2, up and forward at 3, down in front at 4,
  settling 5 to 7) is coherent and gives the weapon real weight.
- Player-owned smear colours obey 4.3 (no red, Candle core, round shapes), and the weapon sits
  naturally in the reused Shortsword hands in attack_1 and heavy.
