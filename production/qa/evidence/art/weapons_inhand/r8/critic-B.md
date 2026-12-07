# Critic B: in-hand weapon strips, r8

Scope: char_newcomer_{rapier,cleaver,chain-flail}-{attack1,attack2,attack3,heavy}. Rubric: art bible Appendix A (criteria 1-10, all apply, animated). Body poses, the grey wedge on the heavy body and the timing stretch are out of scope as briefed.

Evidence used: `<weapon>_4x.png`, `<weapon>_hit-frames_8x.png`, `check.md`, icons at 8x, plus one pixel check of my own: a connected-component pass (8-connectivity) over every frame of every strip.

## Automated facts (check.md + my pass)
- All 12 strips: binary alpha, 16-17 colours, 0 off-palette, nothing on the cell edges.
- No orphan pixels or clusters under 2 px in any weapon frame.
- Detached components (besides the shared front-boot island at (71,70), which the shortsword strip also has):
  - **chain-flail attack1 f1: the smear crescent (147 px) does not touch the flail head or chain.**
  - chain-flail attack2 f1: the smear (125 px) is detached. This strip is not in the combo, so the weight is low.
  - Rapier and cleaver: every smear and blade joins the hand or the body.

## Rapier: overall 8.3 (passes)
| # | Criterion | Score |
|:-|:-|:-|
| 1 | Palette | 8.5 |
| 2 | Silhouette | 8.5 |
| 3 | Scale/grid | 8.5 |
| 4 | Line | 8.0 |
| 5 | Cleanliness | 8.5 |
| 6 | Light/form | 8.0 |
| 7 | Value | 8.5 |
| 8 | Set consistency | 8.5 |
| 9 | Animation | 8.0 |
| 10 | Originality | 8.0 |

- The four thrusts read at 1x. High line (a1 f1) and low line (a2 f1) are clearly different. The a3 f1 step-in has the cross glint, and the heavy f2 has a bigger glint, so the heavy is the stronger tell.
- The swept hilt and knuckle bow sit in the fist in every hit frame. Blade length holds at roughly 25-28 px across the hit frames and matches the icon's slim profile.
- Each thrust has one smear, the bright blade, as specified.
- Optional polish:
  - heavy f2: the short loose quillon stroke above the guard reads slightly detached at 8x. Join it to the guard ring or drop it.
  - a2 f1: the single light pixel left of the knuckle bow, at chin height, looks like a stray at 4x. It is joined to the hilt, but it would read cleaner merged into the bow curve.

## Butcher's Cleaver: overall 8.2 (passes)
| # | Criterion | Score |
|:-|:-|:-|
| 1 | Palette | 8.5 |
| 2 | Silhouette | 8.5 |
| 3 | Scale/grid | 8.5 |
| 4 | Line | 8.0 |
| 5 | Cleanliness | 8.0 |
| 6 | Light/form | 7.5 |
| 7 | Value | 8.5 |
| 8 | Set consistency | 8.5 |
| 9 | Animation | 8.0 |
| 10 | Originality | 8.5 |

- The swings read well:
  - a1: chop from overhead (f0) to low (f1), with the crescent leading down.
  - a2: rising cut, with the blade high and the smear trailing below it (f1).
  - a3: finisher from overhead (f0) to low (f1).
- The rectangular blade, spine hole and brown handle match the icon. The hole shows in a2 f1. Head size is stable across frames, and the wrist meets the handle in every frame.
- **Fix (criterion 6), heavy f2:** the Candle flash pushes the whole cleaver head to near-white, and its right edge fuses with the smear. The cleaver silhouette and the hole are lost on the frame the game holds. Fixes:
  - Keep a 1 px ink outline down the blade's leading edge between blade and smear.
  - Keep the spine-hole pixel dark.
  - Flash only the edge and the face's upper 2/3, so the bottom row stays a steel mid-tone.
  - Optional: the smear's warm rim band runs on the inner (left) edge. Under the top key light, putting it on the outer and upper curve would read more consistently with the blade rims. This applies to a1 f1, a3 f1 and heavy f2.
- Note (criterion 9): heavy f2 and a3 f1 are near-identical silhouettes, and only the flash and the longer smear separate them. That is acceptable because the bodies are shared by design. A 2-3 px longer or wider heavy smear would sharpen the tell.

## Chain Flail: overall 8.0 (passes at the bar, with the least margin)
| # | Criterion | Score |
|:-|:-|:-|
| 1 | Palette | 8.5 |
| 2 | Silhouette | 8.0 |
| 3 | Scale/grid | 8.5 |
| 4 | Line | 8.0 |
| 5 | Cleanliness | 7.5 |
| 6 | Light/form | 8.0 |
| 7 | Value | 8.0 |
| 8 | Set consistency | 8.0 |
| 9 | Animation | 7.5 |
| 10 | Originality | 8.5 |

- What works:
  - a3 f1, the sidearm sweep, is the best frame in the set. The smear runs along the chain into the head, and the head lands at the arc's end.
  - heavy f2: the spin ellipse reads instantly as an overhead whirl, and the front edge passes over the arm, which gives correct depth.
  - The handle, chain and spiked head match the icon, and the head is one consistent drawing as briefed.
- **Fix 1 (criteria 5 and 9), a1 f1, the held hit frame:**
  - The problem: the crescent is a floating island. Its lower end stops about 6-8 px up and to the right of the spiked head, so at 1x the head and the arc read as two objects. Every other held smear in the three weapons touches its weapon.
  - The fix: bend the crescent's tail down and in so it ends on the head's trailing spikes, or move the head to the arc's end. Taper the tail into the head, in the same way a3 f1 joins its smear.
- **Fix 2 (criterion 9), a2 f1** (not in the combo, so do it only if a2 will ever ship): the smear is detached below the raised head in the same way. Join it or remove it.
- Fix 3 (criterion 2, optional), heavy f2: the raised handle and the chain form a closed triangle over the head, which reads like a tent frame at 1x. Bowing the chain outward 1-2 px, or breaking the chain into links where it crosses the ellipse, would read as motion.

## Summary
| Weapon | Overall | Lowest criterion |
|:-|:-|:-|
| Rapier | 8.3 | 8.0 |
| Cleaver | 8.2 | 7.5 (light) |
| Chain Flail | 8.0 | 7.5 (cleanliness and animation) |

All three meet the 8.0 bar, no criterion is below 6, and the palette check passed. Priority fixes:
1. Chain-flail a1 f1: connect the floating smear to the head.
2. Cleaver heavy f2: restore the blade's outline and spine hole under the flash.
3. Chain-flail heavy f2: loosen the triangular chain.
