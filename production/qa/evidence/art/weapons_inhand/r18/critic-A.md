# Critic A: Chain Flail in-hand attack strips (r18)

Scope: attack_1, attack_2, attack_3, heavy at 128 x 80, anchor (64,79). Body poses are the approved
Shortsword poses; judged here are the flail (haft, chain, head), its smears and the spin ring, and
how they sit with the body. Weapon icon out of scope.

Inputs: 6x close-ups for all four strips (`r18/closeup/chain_flail_*_6x.png`), `r18/chain_flail_act1_2x.png`,
`r18/check.md`; calibration against `rapier_attack_1_6x.png` and `cleaver_attack_1_6x.png`.
Bible: 4.3, 4.6, 5.4, 5.5, Appendix A.

## Automated check

All four strips pass: frame counts and frame_ms match 5.5 exactly (4/4/5/8; 50-80-80-80,
80-100-90-90-80, 90-90-80-60-60-120-110-110), binary alpha, 16 to 17 colours, 0 off-palette,
0 opaque pixels on the left, right or top cell edge.

## Scores

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Master palette only; head shaded light-top to dark-underside with a Straw top-spike rim; heavy frame 2 Candle flash as 5.5; no Gold, so the d20 trio is untouched. |
| 2 | Silhouette and readability | 8 | The four-spike head is unmistakable at 1x and 2x; the 1 px chain partly vanishes against Act 1 brick, and the heavy frame 2 ring reads as a halo or hat brim rather than a spin. |
| 3 | Scale, grid and technical fit | 8 | Canvas, alpha, edge clearance and palette clean; chain-plus-haft length drifts by several px between strips (attack_3 frame 1 is noticeably longer than attack_1 frame 1 or heavy frame 3). |
| 4 | Outline and line quality | 7 | Head and smears are clean; the chain is a 1 px Pewter line with an Ink outline only in places, and its bends step unevenly (attack_1 frame 0 hard kink, attack_2 frame 2 S-curve). |
| 5 | Pixel cleanliness | 7 | No AI artefacts, but two loose marks: the detached Straw bar under the chain in attack_3 frame 1 and the 1 to 2 px Straw contact tick in heavy frame 4, which reads as a stray pixel, not an accent. |
| 6 | Light, form and material | 8 | Top key consistent on the head and haft, steel and wood clearly different, no pillow shading; chain carries no rim on its top edge where 4.6 asks for "top of weapon". |
| 7 | Value hierarchy in context | 8 | In the Act 1 composite the head and the smears are the brightest weapon pixels and pop at well over 3:1; only the chain sinks into the background. |
| 8 | Style and set consistency | 8 | Detail level and head volume sit with the Cleaver head and Rapier guard; smear widths and colours match the Shortsword set. |
| 9 | Animation | 7 | Counts and timings exact and the recovery sag of the chain (attack_1 frames 2 to 3, heavy frames 5 to 7) sells weight, but the chain behaves as a rigid rod in anticipation and the attack_3 lunge, and the heavy slam lands without a felt impact. |
| 10 | Originality and world fit | 8 | A plain iron flail with a wood haft suits a borrowed-gear nobody in the Cellars; no IP resemblance, no text. |

**Overall mean: 7.7 / 10.** No criterion below 6; automated palette check passed.
**Verdict: does not meet the 8.0 bar.** It is close; the fixes below are local and should lift
criteria 4, 5 and 9 without touching the body.

## Fixes (0-based frames)

1. **heavy frame 2 (the held active frame, highest priority).** The spin ring is a closed ellipse
   with a continuous Ink inner band, so it reads as a halo or a solid disc sitting on the crown.
   Open the ring: break it behind the head (a 3 to 4 px gap on the far side), taper its trailing
   end from 2 px to 1 px towards the gap so it has a direction of travel, and drop the inner Ink
   band to outline only the outer edge. Keep the Candle head as the leading point of the path.
   Make sure the gripping hand reads above the crown, not hidden by the ring.
2. **heavy frame 4.** Replace the 1 to 2 px Straw tick at the head's right with a deliberate
   2 px-cluster contact accent (for example 2 short Straw ground ticks either side of the lower
   spike) so it reads as impact, not noise; consider 1 px of downward squash on the head here,
   restoring it in frame 5.
3. **attack_3 frame 1.** Remove or re-attach the detached Straw bar under the chain; if a thrust
   smear is wanted, run it as one tapered Straw-to-Candle streak trailing behind the head along
   the chain line, as the Shortsword thrust does, not as a separate stick.
4. **attack_1 frame 0 and attack_3 frame 1.** Loosen the chain: in frame 0 of attack_1 replace
   the hard right-angle kink with a curve that trails the hand (the head lags behind the motion);
   in attack_3 frame 1 let the chain bow 1 to 2 px below straight so it does not read as a rod.
5. **All strips, chain line.** Give the chain a consistent treatment: Pewter core with Ink on the
   underside throughout, and a Straw or Bone highlight on alternate top pixels (suggests links and
   satisfies the 4.6 weapon-top rim). Clean the stepping on curves (attack_2 frame 2, attack_1
   frame 3, heavy frame 1) to even 1-2-3 step runs.
6. **Chain length.** Normalise chain-plus-haft length to one value (within 1 px) across
   attack_1 frames 1 to 3, attack_3 frames 1 to 2 and heavy frames 3 to 4, except where slack is
   intended to show by curvature rather than by extra length.
7. **heavy frames 5 to 7 (minor).** The head sits on the floor almost unchanged for three frames;
   a 1 px roll or bounce of the head in frame 5 would add follow-through.
8. **attack_2 (advisory, unused in play).** The frame 1 smear starts several px below the head
   with a gap; attach its tip to the head for consistency should the strip ever be used.

## Caveats

attack_3's close-up was displayed slightly downscaled (about 1.07x), so single-pixel calls on that
strip are made with a little less certainty than the others.
