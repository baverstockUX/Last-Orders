# Critic A: Newcomer Chain Flail in-hand attack strips (r11)

Asset set: `char_newcomer_chain-flail-attack1_strip04.png`, `-attack2_strip04`, `-attack3_strip05`,
`-heavy_strip08` (128 x 80 cells, anchor (64,79)). Body poses are the approved Shortsword poses;
this review judges the flail, its smears and how it sits in the hand. Frame numbers are 0-based.
Active (held) frames: attack_1/2/3 frame 1, heavy frame 2 (Candle flash per 5.5). attack_2 is
unused in play, so its findings are noted but weighted lightly.

Evidence viewed: `chain_flail_4x.png`, `chain_flail_act1_2x.png`, `chain_flail_hit-frames_8x.png`,
the raw heavy and attack_1 strips, the 24 x 24 icon, and `check.md` (all four strips: binary alpha,
16 to 17 colours, 0 off-palette, 0 edge pixels; frame counts and frame_ms match 5.5 exactly).

## Scores (Appendix A)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Master palette only, 0 off-palette; smears use a Candle/Straw core as 4.3 asks for player effects; head is a neutral Pewter/Ash/Bone ramp in order. |
| 2 | Silhouette and readability | 7 | The spiked head reads instantly at 1x and is clearly not a sword, but the 1 px chain vanishes against the Act 1 wall, so in attack_1 frames 2 to 3 the head reads as a floating ball. |
| 3 | Scale, grid and technical fit | 9 | Canvas, anchor, naming, binary alpha and edge clearance all pass; the head stays inside the cell even overhead on attack_2 frame 2 and heavy frame 2. |
| 4 | Outline and line quality | 7 | Head and handle carry a clean Ink outline, but spike tips are 1 px Ink-capped nubs that break into separate dots at 1x, and the chain has no consistent line treatment (outlined in places, bare grey in others). |
| 5 | Pixel cleanliness | 7 | No AI artefacts, but the spike tips and the heavy frame 2 flare rays leave single-pixel islands around the head (below the head on attack_1 frame 1, the corner rays on heavy frame 2). |
| 6 | Light, form and material | 7 | Head shading has 3 tones plus a highlight and the handle reads as Oak, but the head's highlight sits upper-left rather than top (4.6 rule 1), and there is no Straw rim on the top of the weapon (4.6 rule 3). |
| 7 | Value hierarchy in context | 8 | In the Act 1 composite the hero and the bright head pop well above the wall at better than 3:1; the eye lands on the hero then the head. Only the chain loses. |
| 8 | Style and set consistency | 7 | The heavy spin ring is new and well judged, but the attack_1 and attack_2 smears are the Shortsword crescents carried over, sized for a blade, not re-drawn around the flail's pivot. |
| 9 | Animation | 7 | Counts and timings exact, one smear per swing, good anticipation (head cocked behind on attack_1 frame 0, trailing on the floor on attack_3 frame 0), but chain length drifts and the heavy 3 to 4 slam pops. |
| 10 | Originality and world fit | 7 | A plain iron flail fits the cellar mood and resembles no IP, but nothing about it hints at its owner or a Tale; it is generic. |

**Overall mean: 7.4 / 10.** Does **not** meet the 8.0 ship bar. No criterion is below 6, and the
automated palette check passed, so this returns to clean-up rather than to regeneration.

## What works

- The heavy frame 2 overhead spin ring is the strongest frame in the set: a flat ellipse about
  52 px wide centred on the raised hands, radius matching the chain, Ash on the back edge and
  Straw/Candle on the front, so depth and direction both read. It is exactly the right image to
  hold during a damaging spin.
- attack_3 frame 1's taut chain with a flat Straw/Candle streak under it reads well as a lunge
  throw and is the best-fitted body-plus-weapon pose in the light combo.
- Follow-through after every swing (head dropping and swinging on frames 2 to 3 of attack_1 and
  attack_3, and dragging along the floor on heavy frames 5 to 6) gives the weapon weight the
  Shortsword never had.

## Concrete fixes (0-based frames)

1. **attack_1 frame 1 (held active frame): smear and chain disagree.** The hand is at about
   (71,70) and the head at about (86,74), so the chain is roughly 15 px, yet the crescent reaches
   up to about y=37, some 33 px from the hand. A flail cannot trace that arc. Either lengthen
   handle plus chain to about 22 to 24 px (to match attack_3 and heavy) and re-draw the smear as an
   arc centred on the hand with that radius, ending at the head; or keep the short chain and shrink
   the smear to a 15 px radius arc. The first option is preferred: it fixes item 2 as well.
2. **Chain length drift across the set.** Hand-to-head distance is about 15 px on attack_1 frame
   1 but about 22 px on attack_2 frame 1 and about 24 px on attack_3 frame 1 and heavy frame 2.
   Pick one length (about 22 to 24 px taut) and hold it in every frame where the chain is under
   tension (attack_1 frames 1 to 2, attack_2 frames 1 to 2, attack_3 frames 1 to 2, heavy frames 1
   to 4); only slack frames may read shorter, and they should show a sag, not a straight line.
3. **attack_2 frame 1 (unused, low priority):** the smear runs below and detached from the head,
   ending at about (83,77), around 32 px from the hand. Re-centre it on the hand and join it to the
   head, or leave it if attack_2 will never ship for this weapon.
4. **heavy frame 3 to frame 4 pop.** The head jumps from up and behind the left shoulder (frame 3)
   to the floor in front (frame 4) in one 60 ms step, which flickers rather than slams. Move the
   frame 3 head to the top-front of the arc (above and slightly ahead of the head, around the
   12 o'clock to 1 o'clock position) so the 3 to 4 travel reads as one downward stroke. Do not add a
   second smear; 5.4 allows one per swing and the spin ring is it.
5. **Spike tips (every frame with the head visible; worst on attack_1 frame 1, attack_3 frame 1,
   heavy frame 2).** Replace the 1 px Ink-capped spike nubs with 4 short 2 px spikes (top, bottom,
   front, back) joined to the ball's outline, so no spike pixel touches the ball only at a corner.
   This removes the orphan-looking dots and keeps clusters at 2 px or more.
6. **heavy frame 2 Candle flare.** The Candle head plus radiating rays reads as a hit spark or a
   small starburst. It is not the reserved Gold/Spark/Candle trio, so it does not break Principle 2,
   but it sits close to the crit language. Keep the head Candle (5.5) but drop the detached rays, or
   keep at most 4 short attached rays, so the starburst shape stays reserved for the d20.
7. **Chain readability at 1x (all frames).** Give the chain an alternating 2-tone link pattern
   (Bone and Pewter, 2 px per link) with Ink outline on its underside only, so it survives against
   the Act 1 wall. Today it disappears at 1x in attack_1 frames 2 and 3 and heavy frames 5 and 6.
8. **Head lighting (all frames).** Move the head's highlight cluster to the top of the ball and
   add a 1 px Straw W6 rim on its upper edge and on the top of the handle (4.6 rules 1 and 3). The
   current upper-left highlight will appear to swap sides when the sprite flips.
9. **Icon (`icon_weapon-chain-flail_24x24.png`), low confidence.** At 1x the icon reads as a mace
   or axe head on a short haft; I could not make out a chain. Check that it shows a visible chain
   segment and the same Oak handle as the in-hand sprite so inventory and hand match.

## Verdict

7.4 overall, below the 8.0 bar; return to clean-up. Fixes 1, 2, 4 and 5 are the ones that move
the score: they lift criteria 4, 5, 8 and 9. With them done and the spin ring left as it is, I
would expect this set to reach about 8.
