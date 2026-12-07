# Drowned Choirmaster v2, round 4: critic B

Lens: technical artist and animation. Scored against art bible Appendix A, with sections 4, 5.1, 5.4, 5.5 and 8.2.
Earlier critiques in this folder were not used as a baseline. Calibrated against the shipped Cellar Warden and
Croupier's Champion strips. All numbers below are my own PIL measurements on the 17 strips in
`assets/art/sprites/drowned_choirmaster/` (script kept in /tmp only), cross-checked with `metrics.md` where noted.
Frames were viewed at 2x and 5x over the Act 2 tint `#5E8A93`.

## What I measured

| Check | Choirmaster r4 | Warden (shipped) | Champion (shipped) |
|:-|:-|:-|:-|
| Off-palette colours, all 96 frames | 0 (master 32 + T only) | 0 | 0 |
| Alpha other than 0 or 255 | 0 | 0 | 0 |
| Orphan pixels (no opaque 8-neighbour) | 0 | 0 | 0 |
| Isolated-colour pixels per 1000 opaque (4-neighbour) | 5.3 to 10.3 | 7.6 to 10.6 | 21.4 to 35.8 |
| Idle figure height (no ripples) | 173 to 178 px (spec 176) | 143 to 144 (spec 144) | 157 to 163 (spec 160) |
| Idle silhouette change per step, shift removed | 8.3 to 11.8% | 0.5 to 16.0% (three near-held steps) | 6.3 to 8.6% |
| Idle interior colour change per step | 20.0 to 27.4% | 11.0 to 29.8% | 16.6 to 30.3% |
| Move silhouette change per step | 12.0 to 15.9% | 9.4 to 22.8% | 18.4 to 32.9% |
| Held tell against idle (metrics.md, confirmed visually) | 36 to 44% | 49% | n/a |
| Lowest pair between special tells | 32.3% | n/a | n/a |
| Edge pixels at 3:1 or better (metrics.md) | 91 to 94%; body 3.03 to 3.46:1 | | |
| T6 top rim run of 2 px or more, head and shoulders (metrics.md) | 93 to 98% | | |
| T6 outer rim, left edge rows 140 to 200 (my sample, idle f0) | mostly 0 px | | |

Timing (sprite.json frame_ms) against 5.5: idle, idle_p1, idle_p3 8 x 120 (exact); move 6 x 100 (exact);
hurt 2 x 80 (exact); every special tell 620 to 1220 ms (at least 500, met); attacks 60 to 80 ms plus one 100 ms
recovery hold (25% over the range on that frame only); death 10 x 100 with a 400 ms hold, longer than the enemy
baseline (6 to 8 at 80); bosses have no death row, the Warden ships 8. Smears: one per swing (attack f0 carries the
F3-rimmed arc; baton wave and crescendo slam carry F3-rimmed jagged hazards instead, which 4.3 asks for). Tells:
Candle flash on f0 and f1 (about 11,700 to 12,300 N8 pixels), then the F3/F6 glint on the held frame, as 4.3 says.

## Scores

| # | Criterion | Score | Evidence |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8.5 | 0 off-palette, one accent ramp, 21 colours. T6 rim is the right act colour; the only warm pixels are F3 eyes, glints and hazard rims, as 4.3 and 4.4 require. Four materials, each 3 tones plus a highlight, with distinct mid values (bone N7, linen N5, pipes C4). Deducted for the pale foam band along the hem's underside, which reads as a light on the bottom edge. |
| 2 | Silhouette and readability | 8.0 | The organ-pipe crown is the dominant trait and reads at 1x and at 50%. Tells move 36 to 44% from idle, and the closest pair of special tells is 32.3%. The cope cone is almost the same shape in every attack frame, so the action reads from the arm and the effect, not the whole body. Below 10 for that reason. |
| 3 | Scale, grid and technical fit | 8.5 | Figure 173 to 178 px against 176; 320 x 224 cell; anchor (160, 223); names follow 8.4; alpha is binary; nothing clips the cell edges. idle_p3's hover (to 200 px) is a phase choice, not a fault. |
| 4 | Outline and line quality | 7.5 | Ink outline is clean and the pipes step in even runs. Interior lines are selective (T2 creases, no Ink). The hem scallop's lower edge is irregular, with short 1-2-1 steps. At 5x the mask's planes break into blocky value patches, and an N8 patch beside the eye reads as a smudge rather than a cheekbone. |
| 5 | Pixel cleanliness | 8.0 | 0 orphans. Isolated-colour pixels are in the Warden's range and about a third of the Champion's; almost all are Ink stepping along diagonals. The waterline ripples still break into 2 to 4 px dashes that flicker from frame to frame. |
| 6 | Light, form and material | 7.5 | Top key is consistent: the hood shadows the upper mask and the collar shadows the linen. Materials read as distinct, with no pillow shading. Head and shoulders carry the 2 px boss rim, but the outer rim fades out down the left side of the cope below the elbow (my samples show 0 px on most rows from 140 to 200), so it is not the full rim that 4.6.3 asks for on outer edges. The bright hem underside works against the top key. |
| 7 | Value hierarchy in context | 8.0 | 91 to 94% of edge pixels reach 3:1, and the eye lands first on the pale mask and the pipes. The body reaches only 3.03:1 against the background: the 4.5 floor is met with no margin. |
| 8 | Style and set consistency | 8.0 | Same build as the shipped bosses: Ink outline, flat 4-tone materials, chunky clusters. Its fold wedges and pipe detail are a little denser than the Warden's, but within the set's range. |
| 9 | Animation | 7.5 | Counts and timings match 5.5 for idle, move, hurt and every tell; the tells are clear (2-frame flash, 2 to 4 px counter-move, glint hold). Idle shape change sits in the lead's 8 to 12% band, and interior colour change matches the shipped siblings, so there is no excess boiling. Deductions: the hem hovers 4 to 7 px above its ripple ring in every idle and move frame, so there is no contact point and the figure reads as floating rather than wading; the cope hardly follows through on attacks (crescendo slam body change f1 to f2 is 10.8%); one 100 ms attack hold and a 10-frame death are outside the enemy baseline. |
| 10 | Originality and world fit | 8.5 | A drowned conductor in a pipe-organ crown with a baton and runes made of sung marks belongs in the Cistern's "eerie song" row. Nothing resembles existing IP, and there is no text. The detail tells a story without needing words. |

## Overall

**Mean: 80.0 / 10 = 8.0.** No criterion is below 6. The automated palette check passed (0 off-palette, 0 partial alpha).

**Verdict: ship.** It meets the bar exactly, with no margin. Criteria 4, 6 and 9 hold it down.

## Fixes for the next pass (advisory; not needed to ship)

1. **Ground the hem.** Bring the cope's lowest row down to the ripple ring, or tuck the ring up under it, so each
   idle and move frame has a waterline contact. The figure now hangs 4 to 7 px above its own ripples.
   Recolour the bright foam band on the hem's underside to T3 or T4 so the bottom edge is not lit.
2. **Complete the outer rim.** Run a 1 px T6 line down both outer edges of the cope from elbow to hem (4.6.3).
   At present it stops below the elbow on the left side.
3. **Give the attacks body follow-through and clean the mask.** On attack f1 to f2, let the cope swing or flare
   2 to 4 px in the direction of the swing, so the body change exceeds 20%. Replace the N8 smudge beside the eye
   with a 2 px cheekbone highlight that steps cleanly from N7.
