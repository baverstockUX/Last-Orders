# Critic A (art director lens): arena props, round 9

Scope: arena_chips (Act 3 ring) and arena_pulpit (Act 2 basin). Rubric: art bible Appendix A, read with sections 3, 4.1, 4.4 to 4.6, 6 and 8.2. Inputs viewed: both strips at 3x to 4x over a dark ground (own crops), contact_sheet_2x.png, metrics.md (round 9 rows and notes), and 4x crops of ingame_r9_ring_p3.png, ingame_r9_ring_fall.png and ingame_r9_basin_p3.png. Calibration: shipped arena_cask, arena_cask_fall, arena_die, arena_bell and arena_shelf on the same contact sheet. Earlier critic files were not used for scoring.

Ship rule per prop: overall 8.0 or better, no criterion below 6.

## arena_chips

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | 0 off-palette, one accent ramp (V). Velvet, Gold and Bone chips are three clear materials; Bone now shades top to bottom rather than split halves. F3 hazard rim on fall and burst 0 only, as on cask_fall. |
| 2 | Silhouette and readability | 8 | Fall reads as a chip tower with the hazard rim at 1x in the capture. The 30 degree block (burst 3) and the 56 degree pair (burst 4) read as one rigid body going over. Burst 2 (tip onset) still reads more as a stagger of offset chips than a tilt at 1x. |
| 3 | Scale, grid and technical fit | 8 | Cell 64 x 56, anchor [32, 55], bottom row 55 in every frame, binary alpha, naming correct (_strip08). |
| 4 | Outline and line quality | 8 | Ink line closed on every loose chip; the rotated block's long edges step evenly now the lean is a rotation, not a shear. |
| 5 | Pixel cleanliness | 7.5 | Bursts 1 to 7 carry no single-colour pixels; burst 0 still has 12 of 983, all in the impact puff and its rim. Minor, but it is the damaging frame the player reads first. |
| 6 | Light, form and material | 8 | Top key consistent through the rotation (lit row on up-facing edges, the block's underside a tone down). Chip faces two rows deep over a darker rim row. |
| 7 | Value hierarchy in context | 7.5 | Falling stack pops clearly over the velvet curtain (rim plus Bone bands). The settled pile in ingame_r9_ring_p3 is small and sits in the warm floor glow: the Bone base and the grey loose chips are close in value to the lit floor line, and the far left Gold chip on its rim reads as a stray orange stick, not a chip. |
| 8 | Style and set consistency | 8.5 | Same hand as arena_die and cask_fall; Act 3 velvet and gold, polished stacked edges per section 3. |
| 9 | Animation | 8.5 | 8 frames, 590 ms; contact, squash, tip onset, block, last pair, hang, land, hold. Clear weight and follow-through; chip counts match from fall to hold. |
| 10 | Originality and world fit | 8 | Chip tower from section 6's Vault dressing, made a hazard; no IP resemblance, no text. |

**Overall: 8.0** (80.0 / 10). Ships, at the line. No criterion below 7; two at 7.5.

Ranked fixes (optional polish, not blocking):
1. Settled pile in context: lift the loose Bone chips' face to N7 with an N8 glint, and turn the far left rim-standing Gold chip face up or flat so it reads as a chip, not a stick.
2. Burst 0 puff: despeckle the 12 single pixels in the puff (merge into 2 px clusters).
3. Burst 2: one more degree of turn on the upper six (or drop the separate lift of the top two) so the onset reads as one tilt, not a stagger.

## arena_pulpit

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8.5 | 0 off-palette, T ramp only; no W pixels left, so the area rule in 4.4 holds (only player, loot and Hearth warm). Stone, teal water, cold lectern and Bone hymnal are distinct. |
| 2 | Silhouette and readability | 7.5 | Idle is a clear pulpit (stair, drum, cornice, hymnal) at 1x. Topple reads in every frame. The held wreck is weaker: at 2x in the basin it reads as rubble, and the cornice cue is partly behind the stair and the boss's robe. |
| 3 | Scale, grid and technical fit | 8 | Cell 144 x 96, anchor [72, 95], bottom row 95 throughout, binary alpha, naming correct (_strip11). Frame 7's lectern comes within 1 px of the cell's right edge; legal but tight. |
| 4 | Outline and line quality | 8 | Tilted drum and cornice now step in even runs; corner-only Ink joins fixed; the tipped foot is a clean cut. |
| 5 | Pixel cleanliness | 8 | 0 to 3 single pixels per frame; spray drops are 2 x 2 clusters; no loose flecks in frames 0 to 2. |
| 6 | Light, form and material | 8 | Top key held through the rotation, the roundel boss re-lit from the top, flute shadows on the side away from the key. Stone, weed, water and paper clearly different. |
| 7 | Value hierarchy in context | 7 | Meets the brief that it sits under the boss, and the splash crown is the brightest moment, as it should be. In the held wreck the pale cyan fluted base block is the lightest stone mass and pulls the eye to the wrong end, while the cornice cue at the right is darker and smaller. |
| 8 | Style and set consistency | 8 | Matches arena_bell's cistern hand and the shelf's break structure; the splash crown now rhymes with cask_fall's ale crown. |
| 9 | Animation | 8.5 | 11 frames, 850 ms; slow tilt, break at one seam, mid-fall, contact crown, sink, hold. Clear anticipation and weight. |
| 10 | Originality and world fit | 8.5 | The drowned choir pulpit with its open hymnal adds story to the Choirmaster's basin; no IP, no text. |

**Overall: 8.0** (80.0 / 10). Ships, at the line. No criterion below 7; the weakest are value in context (7) and silhouette (7.5), both in the held wreck.

Ranked fixes (optional polish, not blocking):
1. Held wreck (frames 8 to 10): drop the fluted base block a tone (T4 body, T5 lit row only) so the brightest stone is the cornice end and the hymnal, not the drum's foot.
2. Give the proud cornice end an extra lit N7 row or 1 px more height so the pulpit cue reads at 2x beside the stair and boss robe.
3. Frame 7: pull the lectern 1 to 2 px back from the cell's right edge for margin.

## Calibration note

Against the shipped set, both props now sit level with arena_shelf and arena_cask_fall: animation and line quality match them, and both are let down only by their held end states in the live capture. Neither prop has a criterion under 7.
