# Art manifest: characters (A1)

Producer A1, round 3, 2026-12-06. Game files under `assets/art/sprites/<id>/` (one horizontal strip per animation plus `sprite.json`, read by `SpriteLibrary`). **Ids, file names, cells, anchors, frame counts and timings are unchanged from round 2** (sprite.json rewritten with the same values). Evidence per animation under `production/qa/evidence/art/<id>_<anim>/`: `raw.jpg`, the strip, `preview_4x.png` on Umbra N3, `contact.png` (4x, Dusk baseline guide outside the sprite), `anim_4x.gif` at the `frame_ms` timings. Per entity `production/qa/evidence/art/<id>/contact_all.png` and `model_sheet_raw.jpg`. Line-ups `lineup_act1_{1x,4x}.png` and over the Act 1 far and mid layers `lineup_act1_on_bg_{1x,3x}.png`. Checks `production/qa/evidence/art/check_characters_round3.md`: 0 off-palette, 0 semi-transparent pixels, every canvas equals cell x frames, plus heights, onion-skin spreads and rim share.

## Generation record

- **Round 3: 3 generations of the 40 allowed**, all for the Cellar Archer (flow `Ay2WVHoMn4j9cDIiTjGq`, gpt-image-2.5-sunburst, `generations_count` 1): R3-1 model sheet (text to image, node `yOo2vZz299gxPcKnpOl7`), R3-2 tell and attack and R3-3 hurt and death (edits with `connect_from` R3-1). Log: `assets/art/_wip/a1_r3/gens_r3.log`. Every other entity reuses its round 2 generations (ids in the tables). No retries, no failures. No names of games, studios or artists in any prompt.

## Pipeline (reproducible): `assets/art/_wip/a1_r3/build_r3.py <id>` then `evidence_r3.py` and `manifest_r3.py`

1. `tools/asset-pipeline/matpix.py` runs on the round 2 raws with the round 2 sheet settings (`a1_r2/specs.py`), but with **marker ramps**: each material renders in unique intermediate colours, and the source's selective interior lines in a marker of their own (new optional `lock_colours` key; the CLI is unchanged). The material map is therefore exact.
2. `tools/asset-pipeline/volshade.py` (new) re-shades each material as a **top-lit volume**: a vertical run term (lit top, mid, shadow at the bottom of each run, smoothed across columns so no stair bands follow the outline) plus a Lambert term on a smoothed height field; quantised to the material's ramp from `a1_r3/cfg/<id>.json` (3 tones plus a highlight), clusters of 1 px merged, source lines kept, optional selective lines between materials, a fresh 1 px Ink outline, then the **rim**: 1 px (boss 2 px) inside the outline on up- and side-facing edges of the upper figure, in the act's rim colour, lone rim pixels dropped. CLI: `volshade.py shade CONFIG IN OUT --frames N`.
3. Per-entity hand fixes in code (`a1_r3/hooks.py`, `a1_r3/archer.py`): see each entity. Every idle is volume-locked: frames shifted so the torso centroid matches frame 0 (spreads in the check file).
4. Round 2 effects re-applied on final colours: Candle flash on windup frames 1 and 2 for every enemy (bible 4.3 asks for 2 frames), F3 glint frame, smears, orb.

## Scoring key

Own honest scores against Appendix A, criteria in order: P palette, S silhouette, T scale/technical, O outline, C cleanliness, L light/form, V value, St set consistency, A animation, Or originality. By my reading only the Newcomer clears 8.0; the Brute is closest of the enemies. The critics decide.

## newcomer (The Newcomer (player, 46 px))

Score **8.1** (P8.5 S8 T9 O8 C8 L7.5 V8 St8 A8 Or8).

Cell 128 x 80, anchor [64, 79] (feet, bottom centre). Shading config `assets/art/_wip/a1_r3/cfg/newcomer.json`.

| Animation | File | Frames | fps | frame_ms | Loop | Generation | Prompt (Change part) |
|:-|:-|:-|:-|:-|:-|:-|:-|
| idle | `char_newcomer_idle_strip06.png` | 6 | 6.67 | [150, 150, 150, 150, 150, 150] | True | `tOxoGN0Yb4lfzeQWt6lj` (R2-3) | row of 6 idle breathing frames, sword sheathed, narrow Honey scarf tails with fold stripes |
| run | `char_newcomer_run_strip08.png` | 8 | 12.5 | [80, 80, 80, 80, 80, 80, 80, 80] | True | `u8e9nYYpZ0mPmNUQzcwj` (R2-4) | two rows of 4: 8-frame run cycle (contact, down, passing, up per leg), scarf streaming back |
| jump | `char_newcomer_jump_strip04.png` | 4 | 14.29 | [60, 60, 80, 80] | False | `qv3RxgiA4PYIJvjWz7ym` (R2-5) | two rows of 4: crouch, take-off, rise, apex tuck; fall x2 legs extending, land x2 squash |
| fall | `char_newcomer_fall_strip02.png` | 2 | 12.5 | [80, 80] | True | `qv3RxgiA4PYIJvjWz7ym` (R2-5) | two rows of 4: crouch, take-off, rise, apex tuck; fall x2 legs extending, land x2 squash |
| land | `char_newcomer_land_strip02.png` | 2 | 20.0 | [50, 50] | False | `qv3RxgiA4PYIJvjWz7ym` (R2-5) | two rows of 4: crouch, take-off, rise, apex tuck; fall x2 legs extending, land x2 squash |
| double_jump | `char_newcomer_double-jump_strip04.png` | 4 | 16.67 | [60, 60, 60, 60] | False | `UiTxZ1lTPGxyjJpX30uZ` (R2-9) | row of 6 roll (dive, tucked ball turning, exit crouch), row of 3 air dash, row of 4 double-jump flip |
| air_dash | `char_newcomer_air-dash_strip03.png` | 3 | 21.43 | [40, 50, 50] | False | `UiTxZ1lTPGxyjJpX30uZ` (R2-9) | row of 6 roll (dive, tucked ball turning, exit crouch), row of 3 air dash, row of 4 double-jump flip |
| roll | `char_newcomer_roll_strip06.png` | 6 | 21.43 | [50, 45, 45, 45, 45, 50] | False | `UiTxZ1lTPGxyjJpX30uZ` (R2-9) | row of 6 roll (dive, tucked ball turning, exit crouch), row of 3 air dash, row of 4 double-jump flip |
| attack_1 | `char_newcomer_shortsword-attack1_strip04.png` | 4 | 13.79 | [50, 80, 80, 80] | False | `HczprWWIMMZfbttsDyMw` (R2-6) | two rows of 4: slash 1 (wind-up, downward slash, follow-through, guard); slash 2 (low guard, rising slash, sword high, guard) |
| attack_2 | `char_newcomer_shortsword-attack2_strip04.png` | 4 | 13.79 | [50, 80, 80, 80] | False | `HczprWWIMMZfbttsDyMw` (R2-6) | two rows of 4: slash 1 (wind-up, downward slash, follow-through, guard); slash 2 (low guard, rising slash, sword high, guard) |
| attack_3 | `char_newcomer_shortsword-attack3_strip05.png` | 5 | 11.36 | [80, 100, 90, 90, 80] | False | `3wX9eKU7kDMcZc0FEyKU` (R2-8) | row of 5 lunge thrust (pull-back, lunge, held lunge, recover x2) and row of 3 cast (gather at chest, palm thrust, hold) |
| heavy | `char_newcomer_shortsword-heavy_strip08.png` | 8 | 11.11 | [90, 90, 80, 60, 60, 120, 110, 110] | False | `ltxlB8at6DXE2oJFE4tS` (R2-7) | two rows of 4: two-handed overhead heavy chop, 8 frames from crouch wind-up to recovery |
| cast | `char_newcomer_cast_strip03.png` | 3 | 8.57 | [80, 120, 150] | False | `3wX9eKU7kDMcZc0FEyKU` (R2-8) | row of 5 lunge thrust (pull-back, lunge, held lunge, recover x2) and row of 3 cast (gather at chest, palm thrust, hold) |
| hurt | `char_newcomer_hurt_strip03.png` | 3 | 12.0 | [50, 100, 100] | False | `t21eeoRQftD3zi3jfyiX` (R2-10) | row of 2 hurt (struck, stagger) and 8 death (buckle, kneel, topple, lie still) |
| death | `char_newcomer_death_strip10.png` | 10 | 7.69 | [100, 100, 100, 100, 100, 100, 100, 100, 100, 400] | False | `t21eeoRQftD3zi3jfyiX` (R2-10) | row of 2 hurt (struck, stagger) and 8 death (buckle, kneel, topple, lie still) |

Round 2 pixels kept (it passed at 8.0). Change: the Straw W6 rim now runs inside the outline on the head, the back of the hair, the shoulders and the outer arm in every upright frame (art bible 4.6 rule 3), not only on top of the hair (rim share in idle frame 0: 7.5 % of pixels). Nothing else was touched. Still weak, as the critic noted: few Damp C4 lights on the tunic, the idle scarf and rear arm share Honey values, Heavy frame 3 hides the head.

## cellar_grunt (Cellar Grunt (40 px))

Score **7.6** (P8 S8 T8 O8 C7.5 L7.5 V7.5 St7.5 A7.5 Or7).

Cell 96 x 80, anchor [48, 79] (feet, bottom centre). Shading config `assets/art/_wip/a1_r3/cfg/cellar_grunt.json`.

| Animation | File | Frames | fps | frame_ms | Loop | Generation | Prompt (Change part) |
|:-|:-|:-|:-|:-|:-|:-|:-|
| idle | `enemy_cellar-grunt_idle_strip04.png` | 4 | 6.67 | [150, 150, 150, 150] | True | `Dso53Nx7qfQWf1IsGFFM` (R2-11) | row of 4 idle breathing frames, then 6-frame walk cycle |
| move | `enemy_cellar-grunt_move_strip06.png` | 6 | 10.0 | [100, 100, 100, 100, 100, 100] | True | `Dso53Nx7qfQWf1IsGFFM` (R2-11) | row of 4 idle breathing frames, then 6-frame walk cycle |
| windup | `enemy_cellar-grunt_windup_strip04.png` | 4 | 7.14 | [60, 100, 100, 300] | False | `rugqZH27Hr0IiFTSi36m` (R2-17) | row of 3 tell frames (wind-up, the third with a small red glint on the weapon), then 4 attack frames (strike with a flat cream crescent smear, impact, recovery x2) |
| attack | `enemy_cellar-grunt_attack_strip04.png` | 4 | 13.33 | [70, 70, 80, 80] | False | `rugqZH27Hr0IiFTSi36m` (R2-17) | row of 3 tell frames (wind-up, the third with a small red glint on the weapon), then 4 attack frames (strike with a flat cream crescent smear, impact, recovery x2) |
| hurt | `enemy_cellar-grunt_hurt_strip02.png` | 2 | 12.5 | [80, 80] | False | `3I7hSRgcZ988E9YfbFRH` (R2-18) | row of 2 hurt frames (recoil, stagger), then 7 death frames (collapse to lying still) |
| death | `enemy_cellar-grunt_death_strip07.png` | 7 | 7.95 | [80, 80, 80, 80, 80, 80, 400] | False | `3I7hSRgcZ988E9YfbFRH` (R2-18) | row of 2 hurt frames (recoil, stagger), then 7 death frames (collapse to lying still) |

Re-shaded as one top-lit volume per material: M5 on the head, hump and top of the belly, M4 mid, M3 under the belly, an M6 highlight cluster on the crown; the club is a clean W2 to W4 ramp with a W5 highlight. Bone N7 rim on head, hump and the top of the club. Club scaled 1.4 times about the hand (about 1.5 heads, Section 3). Candle flash now on windup frames 1 and 2 (bible 4.3), then the F3 glint frame. Eye 2 px. Weak: the arm over the belly is no longer drawn (the source mottle carried it; the new volume shading does not), so the body reads as one smooth pear; the enlarged club makes the bounding box 40 to 44 px in idle and walk (body still 40).

## cellar_archer (Cellar Archer (44 px))

Score **7.5** (P8 S8 T8 O7.5 C7 L7.5 V7.5 St7.5 A7 Or7.5).

Cell 96 x 80, anchor [48, 79] (feet, bottom centre). Shading config `assets/art/_wip/a1_r3/cfg/cellar_archer.json`.

| Animation | File | Frames | fps | frame_ms | Loop | Generation | Prompt (Change part) |
|:-|:-|:-|:-|:-|:-|:-|:-|
| idle | `enemy_cellar-archer_idle_strip04.png` | 4 | 6.67 | [150, 150, 150, 150] | True | `lU2PtQe0YjomPK4LKpCT` (R3-1) | t2i: hunched hooded poacher, mouldy cape, quiver, tall bow; row of 4 idle, row of 6 walk |
| move | `enemy_cellar-archer_move_strip06.png` | 6 | 10.0 | [100, 100, 100, 100, 100, 100] | True | `lU2PtQe0YjomPK4LKpCT` (R3-1) | t2i: hunched hooded poacher, mouldy cape, quiver, tall bow; row of 4 idle, row of 6 walk |
| windup | `enemy_cellar-archer_windup_strip04.png` | 4 | 7.14 | [60, 100, 100, 300] | False | `HkmwFBa3EWi49XQUPVwc` (R3-2) | Change: 3 tell frames (reach to quiver, nock and half draw, full draw with red glint on the tip), 4 attack frames (release, follow-through, lower, idle) |
| attack | `enemy_cellar-archer_attack_strip04.png` | 4 | 13.33 | [70, 70, 80, 80] | False | `HkmwFBa3EWi49XQUPVwc` (R3-2) | Change: 3 tell frames (reach to quiver, nock and half draw, full draw with red glint on the tip), 4 attack frames (release, follow-through, lower, idle) |
| hurt | `enemy_cellar-archer_hurt_strip02.png` | 2 | 12.5 | [80, 80] | False | `Jgr71vfEUMvrh7auLV7H` (R3-3) | Change: 2 hurt frames (struck, stagger), 7 death frames (buckle, drop bow, fall forward, lie still) |
| death | `enemy_cellar-archer_death_strip07.png` | 7 | 7.95 | [80, 80, 80, 80, 80, 80, 400] | False | `Jgr71vfEUMvrh7auLV7H` (R3-3) | Change: 2 hurt frames (struck, stagger), 7 death frames (buckle, drop bow, fall forward, lie still) |

New model (R3-1 to R3-3): a hunched, forward-leaning poacher in a deep Mould-ramp hood and ragged cape with M5 and M6 mould stains, W-ramp leather jerkin and quiver with Bone fletchings, Soot to Dusk legs, Ash face, 2 px F3 eye. Standing height 45 px with the bow (44 at the hood), was 40; Ink share is far lower (cloth and leather masses instead of limbs). The generated bow is removed and one code-drawn bow (43 px, the same parabola every frame) is placed at the grip: rest bend 3 px, half draw 4, full draw 5 with the string pulled 11 px to the cheek, a nocked arrow with an F3 head on tell frames 2 to 4 and a Candle glint on frame 4; the release frame has a Candle and Straw streak. Weak: the hurt frames had no bow in the source, so the bow is placed at the leading hand; flash frames show small gaps between bow and body; death keeps the generated (cleaned) bow lying on the ground.

## mould_caster (Mould Caster (46 px))

Score **7.6** (P8 S8 T8 O7.5 C7.5 L7.5 V7.5 St7.5 A7.5 Or8).

Cell 96 x 80, anchor [48, 79] (feet, bottom centre). Shading config `assets/art/_wip/a1_r3/cfg/mould_caster.json`.

| Animation | File | Frames | fps | frame_ms | Loop | Generation | Prompt (Change part) |
|:-|:-|:-|:-|:-|:-|:-|:-|
| idle | `enemy_mould-caster_idle_strip04.png` | 4 | 6.67 | [150, 150, 150, 150] | True | `fnzHgdOjiW40OhOZ6EXk` (R2-13) | row of 4 idle breathing frames, then 6-frame walk cycle |
| move | `enemy_mould-caster_move_strip06.png` | 6 | 10.0 | [100, 100, 100, 100, 100, 100] | True | `fnzHgdOjiW40OhOZ6EXk` (R2-13) | row of 4 idle breathing frames, then 6-frame walk cycle |
| windup | `enemy_mould-caster_windup_strip04.png` | 4 | 7.14 | [60, 100, 100, 300] | False | `2jb9Sa0OIFdDTa0JpvqI` (R2-21) | row of 3 tell frames (wind-up, the third with a small red glint on the weapon), then 4 attack frames (strike with a flat cream crescent smear, impact, recovery x2) |
| attack | `enemy_mould-caster_attack_strip04.png` | 4 | 13.33 | [70, 70, 80, 80] | False | `2jb9Sa0OIFdDTa0JpvqI` (R2-21) | row of 3 tell frames (wind-up, the third with a small red glint on the weapon), then 4 attack frames (strike with a flat cream crescent smear, impact, recovery x2) |
| hurt | `enemy_mould-caster_hurt_strip02.png` | 2 | 12.5 | [80, 80] | False | `6YFaA7H5zzkIgcJrCfXI` (R2-22) | row of 2 hurt frames (recoil, stagger), then 7 death frames (collapse to lying still) |
| death | `enemy_mould-caster_death_strip07.png` | 7 | 7.95 | [80, 80, 80, 80, 80, 80, 400] | False | `6YFaA7H5zzkIgcJrCfXI` (R2-22) | row of 2 hurt frames (recoil, stagger), then 7 death frames (collapse to lying still) |

Robe re-shaded M2 to M4 from the top (lit hood and shoulders at M4, hem in M2), Bone rim on the hood and shoulders; spore sacs stay emissive (M4 to M6) and get an M2 selective line where they meet the robe, so they no longer melt into the hood. Eye cut from 3 x 5 to a 2 px glint under the hood. Hurt: frame 1 leans back 4 px, frame 2 3 px (knock-back). Weak: the robe folds are broad and the sacs still dominate the upper silhouette.

## rat_swarm (Rat Swarm (a pack of 3, 22 px))

Score **7.3** (P8 S7.5 T7.5 O7 C7 L7 V7 St7.5 A7 Or7.5).

Cell 128 x 48, anchor [64, 47] (feet, bottom centre). Shading config `assets/art/_wip/a1_r3/cfg/rat_swarm.json`.

| Animation | File | Frames | fps | frame_ms | Loop | Generation | Prompt (Change part) |
|:-|:-|:-|:-|:-|:-|:-|:-|
| idle | `enemy_rat_idle_strip04.png` | 4 | 6.67 | [150, 150, 150, 150] | True | `J5eMtZ9NpTc8NxUS7GMC` (R2-14) | row of 4 idle breathing frames, then 6-frame walk cycle |
| move | `enemy_rat_move_strip06.png` | 6 | 10.0 | [100, 100, 100, 100, 100, 100] | True | `J5eMtZ9NpTc8NxUS7GMC` (R2-14) | row of 4 idle breathing frames, then 6-frame walk cycle |
| windup | `enemy_rat_windup_strip04.png` | 4 | 7.14 | [60, 100, 100, 300] | False | `uipBf9YhlX3culYwmi6w` (R2-23) | row of 3 tell frames (wind-up, the third with a small red glint on the weapon), then 4 attack frames (strike with a flat cream crescent smear, impact, recovery x2) |
| attack | `enemy_rat_attack_strip04.png` | 4 | 13.33 | [70, 70, 80, 80] | False | `uipBf9YhlX3culYwmi6w` (R2-23) | row of 3 tell frames (wind-up, the third with a small red glint on the weapon), then 4 attack frames (strike with a flat cream crescent smear, impact, recovery x2) |
| hurt | `enemy_rat_hurt_strip02.png` | 2 | 12.5 | [80, 80] | False | `TJSjqhxXgTeaoE2Jp0VI` (R2-24) | row of 2 hurt frames (recoil, stagger), then 7 death frames (collapse to lying still) |
| death | `enemy_rat_death_strip07.png` | 7 | 7.95 | [80, 80, 80, 80, 80, 80, 400] | False | `TJSjqhxXgTeaoE2Jp0VI` (R2-24) | row of 2 hurt frames (recoil, stagger), then 7 death frames (collapse to lying still) |

The front rat (lowest, right-most body) keeps warm W fur and is the lightest; the rats behind are recoloured to mould-matted fur one step darker on the M ramp (M1 to M4), with an M1 selective line where the front rat's back crosses them (Act 1 tie and separation in one). F3 only on eyes: red pixels away from a snout are removed and each eye is 2 px. Bone rim along the backs. Death: from frame 3 the pack splits, the front rat sliding forward and the rear rats back, each with its own outline. Weak: the front/rear split is a geometric estimate (half ellipse), so the boundary is not always where a hand would put it; the rear rats are dark against the Act 1 floor.

## barrel_brute (Barrel Brute, Act 1 elite (72 px))

Score **7.8** (P8 S9 T8 O8 C7.5 L8 V8 St7.5 A7.5 Or8).

Cell 160 x 112, anchor [80, 111] (feet, bottom centre). Shading config `assets/art/_wip/a1_r3/cfg/barrel_brute.json`.

| Animation | File | Frames | fps | frame_ms | Loop | Generation | Prompt (Change part) |
|:-|:-|:-|:-|:-|:-|:-|:-|
| idle | `enemy_barrel-brute_idle_strip04.png` | 4 | 6.67 | [150, 150, 150, 150] | True | `iX74TYTaLKundkhgUUhC` (R2-15) | row of 4 idle breathing frames, then 6-frame walk cycle |
| move | `enemy_barrel-brute_move_strip06.png` | 6 | 10.0 | [100, 100, 100, 100, 100, 100] | True | `iX74TYTaLKundkhgUUhC` (R2-15) | row of 4 idle breathing frames, then 6-frame walk cycle |
| windup | `enemy_barrel-brute_windup_strip04.png` | 4 | 7.14 | [60, 100, 100, 300] | False | `nTmUxa7sT2RQIIQnBcJB` (R2-25) | row of 3 tell frames (wind-up, the third with a small red glint on the weapon), then 4 attack frames (strike with a flat cream crescent smear, impact, recovery x2) |
| attack | `enemy_barrel-brute_attack_strip04.png` | 4 | 13.33 | [70, 70, 80, 80] | False | `nTmUxa7sT2RQIIQnBcJB` (R2-25) | row of 3 tell frames (wind-up, the third with a small red glint on the weapon), then 4 attack frames (strike with a flat cream crescent smear, impact, recovery x2) |
| hurt | `enemy_barrel-brute_hurt_strip02.png` | 2 | 12.5 | [80, 80] | False | `lsuntVMzvNOTnRC3fvUP` (R2-26) | row of 2 hurt frames (recoil, stagger), then 7 death frames (collapse to lying still) |
| death | `enemy_barrel-brute_death_strip07.png` | 7 | 7.95 | [80, 80, 80, 80, 80, 80, 400] | False | `lsuntVMzvNOTnRC3fvUP` (R2-26) | row of 2 hurt frames (recoil, stagger), then 7 death frames (collapse to lying still) |

Skin re-shaded M3 to M5 with an M6 highlight from the top; barrel and hoops lit as one cylinder (W1 to W4); a W1 selective line where the near arm crosses the barrel. Gold F5 elite rim on the barrel top, head and down the outer arm. Idle held at 72 to 73 px (was 72 to 76). Slam: attack frame 1 carries a tapered Candle and Bone crescent from overhead to the ground in front, frame 2 a dust burst (Bone and Pewter puffs) at contact. Eye 2 px; stray F3 marks removed. Weak: the barrel's stave grain is gone (smooth wood); the windup's raised fists read a little like extra heads.

## cellar_warden (The Cellar Warden, Act 1 boss (144 px))

Score **7.5** (P8 S8 T8 O7.5 C7.5 L7.5 V8 St7 A7.5 Or8).

Cell 320 x 224, anchor [160, 223] (feet, bottom centre). Shading config `assets/art/_wip/a1_r3/cfg/cellar_warden.json`.

| Animation | File | Frames | fps | frame_ms | Loop | Generation | Prompt (Change part) |
|:-|:-|:-|:-|:-|:-|:-|:-|
| idle | `boss_cellar-warden_idle_strip08.png` | 8 | 8.33 | [120, 120, 120, 120, 120, 120, 120, 120] | True | `GaAEyFPAPsDTXHBxsKa5` (R2-16) | row of 8 idle frames (breathing, key ring swaying in the front hand) |
| move | `boss_cellar-warden_move_strip06.png` | 6 | 10.0 | [100, 100, 100, 100, 100, 100] | True | `3RqKVyh9t4bufQcEXVGq` (R2-28) | two rows of 4: 6-frame heavy walk, 2 hurt frames |
| windup | `boss_cellar-warden_windup_strip04.png` | 4 | 6.45 | [60, 120, 140, 300] | False | `OwiWdE3ViyuTr0XJ1be2` (R2-27) | two rows of 4: tell (crouch, swing the key ring back, overhead, overhead with red glint), slam attack (smash down with smear, impact, drag, recover) |
| attack | `boss_cellar-warden_attack_strip04.png` | 4 | 11.76 | [70, 70, 80, 120] | False | `OwiWdE3ViyuTr0XJ1be2` (R2-27) | two rows of 4: tell (crouch, swing the key ring back, overhead, overhead with red glint), slam attack (smash down with smear, impact, drag, recover) |
| hurt | `boss_cellar-warden_hurt_strip02.png` | 2 | 12.5 | [80, 80] | False | `3RqKVyh9t4bufQcEXVGq` (R2-28) | two rows of 4: 6-frame heavy walk, 2 hurt frames |
| death | `boss_cellar-warden_death_strip08.png` | 8 | 7.55 | [80, 80, 80, 80, 80, 80, 80, 500] | False | `qVJrocHoLjUSsh7bkS9R` (R2-29) | two rows of 4: 8-frame death (stagger, kneel, fall, lie still, keys dropped) |

Material map majority-smoothed and specks merged before shading, so the forms are clean stepped shapes, not posterised blobs. Coat re-shaded Soot N2 (hem), Umbra N3, Ash N5 lit planes and a Pewter N6 highlight on the shoulders, so it no longer sits at the stone's Dusk value; moss only in deliberate patches on the lit upper cloak. 2 px M6 act-colour rim on head and shoulders. Walk frames scaled to the idle's height (146 to 148 px, were 161 to 164; the key ring scales with them); idle breathing held to 143 to 144 px (was 143 to 152). Weak: the coat folds are now broad and plain; the leather coat keeps some irregular tone bands; the eyes are small for a boss.

## lute_player (Old Tobin playing the lute, tavern patron, seated 36 px)

Round 4 (final clean-up pass before the play test), not yet re-scored. Round 3 scored **7.4** and **7.6** from two independent critics (`production/qa/evidence/art/critic-lute_player-round3-A.md` and `-B.md`); round 4 applies their shared fix list: stooped back instead of the armchair read, hands separated from the lute, a third coat tone, a clean flourish, and the quick wins listed under Flow.

Who: Old Tobin, the bard who lost his voice (`design/gdd/dialogue-and-story.md`), so he plays and never sings (mouth hidden under the moustache, no open-mouth frame). Look matched to `assets/art/portraits/tobin.png`: bald crown, white tufts above the ears, bushy white moustache, scarf wound high, patched moss coat with brown patches. **Discrepancies for the lead:** the portrait shows a fiddle with a scroll; the sprite has a small round-backed lute with a bent-back pegbox (bible 5.3 says "a lute-like stringed instrument"). The portrait's scarf is gold (F5); the sprite's is Hearthlight orange (H3/H4), kept so it does not echo the Newcomer's amber scarf. `tavern-hub.md` seats Tobin in a rocking chair turning Ledger pages; this asset is him on a stool with the lute, so code or design must pick where it is used. File names use the role (`patron_lute-player_*`) where bible 8.4's example uses the character name; rename to `patron_old-tobin_*` or record the exception.

Cell 96 x 80 (patron canvas, bible 5.1), anchor [48, 79]: soles and stool legs end on row 78 with a solid Ink sole row on 79; figure inside x 33 to 63 (x 33 to 63 in every frame, the flung hand included). Faces right, towards the hearth; the H5 rim is on the top edges and on the hearth (right) side only. Seated height 36 px (35 in head-dip frames, 37 in the nod lift and flourish lift); floor to knee top 17 px. Stooped: the back slopes from the back of the neck (row 50) out to a hump at x 33 (rows 56 to 59) and tucks in to x 37 (rows 66 to 70); the head sits forward of the hump. Head about 14 px wide including outline, the same as the Newcomer's (see `scene_scale_4x.png`).

| Animation | File | Frames | fps | frame_ms | Loop | What moves |
|:-|:-|:-|:-|:-|:-|:-|
| idle_play | `patron_lute-player_idle-play_strip08.png` | 8 | 6.67 | [150 x 8] | True | two strums per loop: hand wound up (frames 1, 5), up-strum above the bowl (0), mid (4), down-strum across the strings (2, 6), follow-through to row 65 (3, 7); head and scarf sway 1 px towards the hearth on frames 4 to 7 (the coat and back edge never move); head dips 1 px on each down-strum (2, 6); the scarf tail follows the sway and the dip one frame late; chord change on the fret hand (2, 3, 6, 7); front toe lifts 1 then 2 px (0, 1 and 4, 5) and taps down on the strum |
| nod | `patron_lute-player_nod_strip04.png` | 4 | 8.33 | [120, 120, 120, 120] | False | head lifts 1 px, then bows 1 px with the face tilting down while the hand strums down; frame 3 is identical to idle_play frame 0. Play once when the player comes in range, then return to idle_play |
| pause | `patron_lute-player_pause_strip04.png` | 4 | 2.70 | [120, 300, 900, 160] | True | strumming stops, eye opens, the strum hand lifts off the strings and opens palm out ("wait"); frame 2 (hand raised, head down 1 px) holds 900 ms so the pose reads as a rest |
| idle | same file as idle_play | 8 | 6.67 | [150 x 8] | True | alias so `SpriteLibrary.make_sprite()` starts the strum loop by itself |
| flourish | `patron_lute-player_flourish_strip08.png` | 8 | 6.15 | [120, 80, 80, 240, 160, 360, 140, 120] | False | signature gesture: wind-up, big strum, the arm swings out with a W5 smear while the neck lifts, open palm held out (240 ms), hand to the scarf at his throat, bow (360 ms), back to the strings; frame 7 is identical to idle_play frame 0 |

Colour ramps used (master palette plus the Hearthlight ramp H2 to H5 only, 19 colours; no F5, F6, W6, no H1 or H6): Ink N1 outline; skin W3/W4/W5 with an H5 crown rim; hair and moustache N6/N7 (no N8); scarf H2/H3/H4 with H5 on its lit top; coat L1/L2/L3 with the H5 rim on the hump and N3 in the pockets under the lute (L3 only as the light tone under the rim and along the sleeve top); patches W2/W3/W4 (fixed 3 x 3 squares, identical in all 24 frames); lute body W2/W3/W4 with a 3 px W5 shine, W1 underside and bridge, H5 rim, N2 sound hole, N6 string; neck and pegbox H5/W2/W1 with W4 pegs; strumming hand W5 with an H5 knuckle rim and a W3 underside, L1 cuff; trousers N3/N4/N5/N6 with an H5 knee rim; boots W1/W2/W3/W4; stool W2/W3/W4 with a W5 front corner on the seat. The open eye's pupil is a 1 px Ink dot (pause only).

Flow and generation ids: flow `sMiRN36RoKFbnS09qoAh` (the portrait flow P3). Reference node `6jekct6MOIqMOdEksKkP` = portrait sheet generation `LxaL3d6YPAv8OeWlBI4n` pinned with `creative_add_flow_asset_node`. One `creative_generate_image` call, gpt-image-2.5-sunburst, `generations_count` 2, node `331TrQm16sjCBs3AAmfN`: **L-2 `tNe48FBv3ywoKVH4fWbg`** (used as the tracing guide in round 1; magenta background) and L-1 `2LuzGV38NuLhAlJM8jsK` (unused: white background). **2 generations of the 20 allowed**, none since. Log `assets/art/_wip/lute/gens.log`; full prompt `assets/art/_wip/lute/prompt.txt`.

Flow (reproducible: `python3 assets/art/_wip/lute/evidence4.py` builds the strips and `sprite.json` from `tobin4.py` into this folder, then all evidence):
1. Every part is a hand-placed palette-letter layer in cell coordinates (`_wip/lute/tobin4.py`): one static BODY layer (stooped coat, stool, both legs), the near thigh, lute bowl, neck, fret arm, upper arm, scarf, scarf tail, head, and per-pose forearm and hand layers. Frames are rigid offsets and pose swaps only, so head, coat, lute and stool volumes are identical in every frame.
2. Round 4 changes: stooped back with an H5 rim and L3 under it on the hump; sagging hem that hangs to row 74 at the back over a 2 px stool seat (W4 top, W2 under) that shows 2 px past the coat tail and again in front; two splayed stool legs, the front one split from the far boot by Ink; knee 3 px lower; lute body one step darker than the hands; sound hole moved to (49..50, 61..62) with the string run through it; strum hand W5/H5 with a W3 underside, a 1 px cast shadow on the lute, an L1 cuff, and on downstrokes an H5 forearm top with L1 under it, entering the bowl over its top-left rim so the lute's left edge stays visible; strum travel from row 56 (wind-up) to row 65 (follow-through); coat lower third L1 with N3 pockets; flourish palm solid (no Ink finger gaps or checker) and the hand-to-throat arm a single sleeve; scarf tail 2 px wide that lags one frame; pause frame_ms [120, 300, 900, 160]; solid Ink row 79 under boots and stool legs; no Ink as an interior line except the stool leg and boot split and the open eye; moustache N8 to N7.
3. A 1 px Ink N1 outline is added outside the silhouette only; enclosed transparent pockets take the local fill, 1 px Ink pockets take the darkest neighbouring fill (bible 8.2), and a clean-up pass merges any single-pixel colour cluster into its neighbours.
4. Checks (`production/qa/evidence/art/lute_player/palette_check.md`): 0 off-palette pixels with the H ramp, alpha 0 or 255 only, every canvas equals cell x frames, 0 single-pixel colour clusters (8-connected, Ink excluded) in all 24 frames, bottom row 79 in every frame, nod frame 3 and flourish frame 7 equal idle_play frame 0 (0 px difference).

Evidence `production/qa/evidence/art/lute_player/`: `raw.jpg` (L-2), `raw_alt_unused.jpg` (L-1), the four strips and `sprite.json`, `preview_4x.png` (idle_play frame 0 on the tavern near background crop with floor tiles, hearth side to the right), `preview_4x_n3.png` (on Umbra N3), `contact_all.png` (all 24 frames, 6x), `idle_play_4x.gif`, `nod_4x.gif`, `pause_4x.gif`, `flourish_4x.gif` (4x on the tavern crop at the frame_ms timings), `<anim>_on_tavern_3x.png` rows, `scene_1x.png` and `scene_scale_4x.png` (with the Newcomer for scale), `palette_check.md`.

## Notes for code

- Anchor = feet at bottom centre of every cell; art faces right. No cell, anchor or file name changed in round 3.
- `SpriteLibrary` reads only `fps` and ignores `frame_ms`; per-frame durations need `frame_ms` (SpriteFrames `add_frame(anim, tex, duration)` with duration = frame_ms / average).
- Every enemy's windup now flashes Candle on frames 1 and 2 (was frame 1 only); frame 4 is the F3 glint, hold it for the rest of the tell.
- Cellar Archer: the bow's grip sits 22 px above the feet; the arrow should spawn at about (anchor x + 21, anchor y - 22) on attack frame 1, where the streak starts. The body is wider (hood and cape, about 32 px) than round 2's 19 to 23 px.
- Barrel Brute attack frame 2 has a dust burst baked in at ground level in front; a runtime dust VFX would double it.
- Cellar Warden walk is 10 % smaller than round 2 (matches the idle); a hurtbox sized from the old walk frames is too tall.
- lute_player: cell 96 x 80, anchor [48, 79], faces right (towards the hearth). Play `nod` once (non-looping) when the player enters range, then `idle_play`; use `pause` (looping) while his dialogue is open. `idle` is an alias of `idle_play`. Every frame stays inside x 31 to 65 of the cell.

## Acts 2 and 3 enemies (wave 2, Acts 2 and 3 art lane, 2026-12-06)

Eight enemies that pointed at the procedural fallback now have sprite folders under `assets/art/sprites/<id>/` and `data/enemies.json` `sprite` points at their `sprite.json` (`SpriteLibrary` picks a folder up by `art_id` on its own). Rat King, Lantern-Keeper and the Croupier have since been given state-aware sheets (polish B lane 6C, sections below); for Card Knight and Dice Imp see their own rows and the notes for code below.

**No image generations for these sprites.** They are drawn in code, a rig per enemy: `assets/art/_wip/acts23/enemies/<id>.py` (parts as masks, each with a material ramp; top-key shading per column, occlusion shadows under front parts, selective lines between parts, 1 px Ink outline, act or elite rim, Candle flash on windup frames 1 and 2 with the F3 eye kept, F3 glint on frame 4, smears). Shared code: `pix.py` (palette, canvas, renderer), `enemies/rig.py` (IK, tubes, smears, glints). Build: `cd assets/art/_wip/acts23 && python3 common.py <id>`; it writes the strips, `sprite.json` and the evidence. Palette: the 32-colour master plus the act's accent ramp only (Act 2 Drowned Teal T, Act 3 Velvet V); 0 pixels outside that set and 0 semi-alpha pixels in every strip (`production/qa/evidence/art/acts23/palette_census.md` and each `<id>/check.md`). Timings: the round 3 baseline (normal and elite: idle 4 x 150, move 6 x 100, windup [60, 100, 100, 300], attack [70, 70, 80, 80], hurt 2 x 80, death 6 x 80 + 400; bosses: idle 8 x 120, windup [60, 120, 140, 300], attack [70, 70, 80, 120], death 7 x 80 + 500). Faces right; anchor = feet, bottom centre. No scores here: the critics score.

Evidence per enemy in `production/qa/evidence/art/acts23/<id>/`: `contact_1x.png` and `contact_4x.png` (every strip), a 4x GIF per animation at the frame_ms timings, `check.md` (height, bottom row, off-palette, semi-alpha and 1 px cluster counts per frame). Line-ups over the new layers: `lineup_act2_{1x,3x}.png`, `lineup_act3_{1x,3x}.png`. In game at 1x and 3x: `ingame/`.

### drowned_thrall (Drowned Thrall (Act 2, 46 px))

Cell 96 x 80, anchor [48, 79]. Rig `assets/art/_wip/acts23/enemies/drowned_thrall.py`. Hunched drowned deckhand: Ash/Pewter skin (legs N3 to N6, arms a step lighter, N4 to N7), Drowned Teal rag wrap, cold iron manacle (N2 to N6 with a T3 verdigris bloom; no warm pixels in Act 2), three-tone moss and barnacles on the hump; arms long enough to drag the knuckles (bible dominant trait), the fist 6 to 8 px ahead of the front foot with a drag scuff and the second hand dragging behind it. Tell: both arms swing up over the hump, 3 x 3 glint on the claw. One smear frame (attack frame 1). Rim T6 1 px. Round 3 redraw.

| Animation | File | Frames | fps | frame_ms | Loop |
|:-|:-|:-|:-|:-|:-|
| idle | `enemy_drowned-thrall_idle_strip04.png` | 4 | 6.67 | [150, 150, 150, 150] | True |
| move | `enemy_drowned-thrall_move_strip06.png` | 6 | 10.0 | [100, 100, 100, 100, 100, 100] | True |
| windup | `enemy_drowned-thrall_windup_strip04.png` | 4 | 7.14 | [60, 100, 100, 300] | False |
| attack | `enemy_drowned-thrall_attack_strip04.png` | 4 | 13.33 | [70, 70, 80, 80] | False |
| hurt | `enemy_drowned-thrall_hurt_strip02.png` | 2 | 12.5 | [80, 80] | False |
| death | `enemy_drowned-thrall_death_strip07.png` | 7 | 7.95 | [80, 80, 80, 80, 80, 80, 400] | False |

### eel_lurker (Eel Lurker (Act 2, head 24 px above water))

Cell 96 x 176, anchor [48, 175]. Rig `assets/art/_wip/acts23/enemies/eel_lurker.py`. S-curved eel rising from the water: Drowned Teal back, Frost belly, fin crest, lure bulb; ripples at the waterline. **Cell 96 x 176, not the bible's 128 x 48**, so the 150 px lunge fits; idle exposure about 62 px above the waterline (bible 5.1 says 24; amendment proposed, the S-curve collapses below about 40 px). The brain hides it in move and windup; the held windup frames carry one-pixel ripple rings, six distinct move frames, 3 x 3 glint on the lure. Rim T6 1 px. Round 3 redraw.

| Animation | File | Frames | fps | frame_ms | Loop |
|:-|:-|:-|:-|:-|:-|
| idle | `enemy_eel-lurker_idle_strip04.png` | 4 | 6.67 | [150, 150, 150, 150] | True |
| move | `enemy_eel-lurker_move_strip06.png` | 6 | 10.0 | [100, 100, 100, 100, 100, 100] | True |
| windup | `enemy_eel-lurker_windup_strip04.png` | 4 | 7.14 | [60, 100, 100, 300] | False |
| attack | `enemy_eel-lurker_attack_strip04.png` | 4 | 13.33 | [70, 70, 80, 80] | False |
| hurt | `enemy_eel-lurker_hurt_strip02.png` | 2 | 12.5 | [80, 80] | False |
| death | `enemy_eel-lurker_death_strip07.png` | 7 | 7.95 | [80, 80, 80, 80, 80, 80, 400] | False |

### choir_wisp (Choir Wisp (Act 2, 20 px))

Cell 48 x 48, anchor [24, 47]. Rig `assets/art/_wip/acts23/enemies/choir_wisp.py`. Floating teardrop of pale aqua light with hollow eyes, Ember pupils and an open singing mouth, short upward tail; attack frames grow a light orb at the mouth (muzzle about [0, -12]). Rim T6 1 px.

| Animation | File | Frames | fps | frame_ms | Loop |
|:-|:-|:-|:-|:-|:-|
| idle | `enemy_choir-wisp_idle_strip04.png` | 4 | 6.67 | [150, 150, 150, 150] | True |
| move | `enemy_choir-wisp_move_strip06.png` | 6 | 10.0 | [100, 100, 100, 100, 100, 100] | True |
| windup | `enemy_choir-wisp_windup_strip04.png` | 4 | 7.14 | [60, 100, 100, 300] | False |
| attack | `enemy_choir-wisp_attack_strip04.png` | 4 | 13.33 | [70, 70, 80, 80] | False |
| hurt | `enemy_choir-wisp_hurt_strip02.png` | 2 | 12.5 | [80, 80] | False |
| death | `enemy_choir-wisp_death_strip07.png` | 7 | 7.95 | [80, 80, 80, 80, 80, 80, 400] | False |

### siren_matron (Siren Matron (Act 2 elite, 80 px))

Cell 160 x 112, anchor [80, 111]. Rig `assets/art/_wip/acts23/enemies/siren_matron.py`. Siren queen on a scaled tail with a fan fin, Frost skin, shell crown (Bone) above the hairline, Drowned Teal hair in five tapering locks (two forked) trailing the body in a travelling wave, wider than her body (bible dominant trait); real hands, singing mouth, Ember eye. Tell: slapping arm drawn back, mouth open, 5 x 5 glint. One smear frame (attack frame 1). Death sinks and ends lying on her side (about 44% height). Rim Gold F5 1 px, carried along the locks. Round 3 redraw.

| Animation | File | Frames | fps | frame_ms | Loop |
|:-|:-|:-|:-|:-|:-|
| idle | `enemy_siren-matron_idle_strip04.png` | 4 | 6.67 | [150, 150, 150, 150] | True |
| move | `enemy_siren-matron_move_strip06.png` | 6 | 10.0 | [100, 100, 100, 100, 100, 100] | True |
| windup | `enemy_siren-matron_windup_strip04.png` | 4 | 7.14 | [60, 100, 100, 300] | False |
| attack | `enemy_siren-matron_attack_strip04.png` | 4 | 13.33 | [70, 70, 80, 80] | False |
| hurt | `enemy_siren-matron_hurt_strip02.png` | 2 | 12.5 | [80, 80] | False |
| death | `enemy_siren-matron_death_strip07.png` | 7 | 7.95 | [80, 80, 80, 80, 80, 80, 400] | False |

### hollow_cantor (Hollow Cantor (Act 2 elite, 80 px))

Cell 160 x 112, anchor [80, 111]. Rig `assets/art/_wip/acts23/enemies/hollow_cantor.py`. Drowned chorister, 80 px hood tip to hem (the elite ceiling): Drowned Teal cassock (lifted a step) with a ragged dripping hem, torn linen surplice, pointed hood over a hollow face (void, two Ember eyes, open mouth), bone ruff, sodden teal hymn book in the rear hand, pewter hand-bell (N4 to N7, Ice glint) in the front hand; no warm pixels. Tell: bell overhead, mouth wide, 5 x 5 glint. Attack: bell tolls down and forward (one smear frame); Hollow Note rings drawn on frames 3 and 4. Death sags and settles as a cloth heap with the hood on top and the bell rolled clear (about 36% height). Rim Gold F5 1 px. Round 3 redraw. Note: no authored room spawns it (see notes for code).

| Animation | File | Frames | fps | frame_ms | Loop |
|:-|:-|:-|:-|:-|:-|
| idle | `enemy_hollow-cantor_idle_strip04.png` | 4 | 6.67 | [150, 150, 150, 150] | True |
| move | `enemy_hollow-cantor_move_strip06.png` | 6 | 10.0 | [100, 100, 100, 100, 100, 100] | True |
| windup | `enemy_hollow-cantor_windup_strip04.png` | 4 | 7.14 | [60, 100, 100, 300] | False |
| attack | `enemy_hollow-cantor_attack_strip04.png` | 4 | 13.33 | [70, 70, 80, 80] | False |
| hurt | `enemy_hollow-cantor_hurt_strip02.png` | 2 | 12.5 | [80, 80] | False |
| death | `enemy_hollow-cantor_death_strip07.png` | 7 | 7.95 | [80, 80, 80, 80, 80, 80, 400] | False |

### drowned_choirmaster (The Drowned Choirmaster (Act 2 boss, 176 px))

Cell 320 x 224, anchor [160, 223]. Rig `assets/art/_wip/acts23/enemies/drowned_choirmaster.py`. Tall drowned choirmaster, 176 px: Drowned Teal cope (lifted a step) with tarnished verdigris orphrey bands, grey alb, a tall collar rising behind the head like a chapel arch, pale drowned Frost face, a beard of four hanging Moss weed strands, bone baton; weed tatters, barnacles, drips from the hem; no warm pixels. Tell: both arms up, baton high, body leaning back, 7 px glint. Attack: baton cuts down and forward with the body leaning in (one smear frame). Death kneels, slumps and pools (about 44% height). Rim T6 2 px, carried down the cope. Round 3 redraw. Drawn standing on the floor in every phase (see notes for code: the procedural pulpit of phase 1 is not in the sprite).

| Animation | File | Frames | fps | frame_ms | Loop |
|:-|:-|:-|:-|:-|:-|
| idle | `boss_drowned-choirmaster_idle_strip08.png` | 8 | 8.33 | [120, 120, 120, 120, 120, 120, 120, 120] | True |
| move | `boss_drowned-choirmaster_move_strip06.png` | 6 | 10.0 | [100, 100, 100, 100, 100, 100] | True |
| windup | `boss_drowned-choirmaster_windup_strip04.png` | 4 | 6.45 | [60, 120, 140, 300] | False |
| attack | `boss_drowned-choirmaster_attack_strip04.png` | 4 | 11.76 | [70, 70, 80, 120] | False |
| hurt | `boss_drowned-choirmaster_hurt_strip02.png` | 2 | 12.5 | [80, 80] | False |
| death | `boss_drowned-choirmaster_death_strip08.png` | 8 | 7.55 | [80, 80, 80, 80, 80, 80, 80, 500] | False |

### debt_collector (Debt Collector (Act 3 elite, 76 px))

Cell 160 x 112, anchor [80, 111]. Rig `assets/art/_wip/acts23/enemies/debt_collector.py`. Gaunt collector in a long Velvet frock coat (V3 body, V4 lit planes, V5 shoulders) with pointed tails and silk lapels, brass diamond buttons, bone collar points, tall stovepipe hat with a velvet band, long-nosed pale face, Ember eye, leather ledger on a chain of 2 x 2 links wound to the rear hand (bible dominant traits: tall coat, tall hat, chained ledger). Boots on the anchor row. Tell: ledger overhead, 5 x 5 glint. Attack: ledger slams down in front with dust (one smear frame). Death: buckles, falls back (hat flies off), ends on his back with his knees up, hat rolled clear and ledger open (about 31% height). Rim Gold F5 1 px, carried down the coat. Round 3 redraw.

| Animation | File | Frames | fps | frame_ms | Loop |
|:-|:-|:-|:-|:-|:-|
| idle | `enemy_debt-collector_idle_strip04.png` | 4 | 6.67 | [150, 150, 150, 150] | True |
| move | `enemy_debt-collector_move_strip06.png` | 6 | 10.0 | [100, 100, 100, 100, 100, 100] | True |
| windup | `enemy_debt-collector_windup_strip04.png` | 4 | 7.14 | [60, 100, 100, 300] | False |
| attack | `enemy_debt-collector_attack_strip04.png` | 4 | 13.33 | [70, 70, 80, 80] | False |
| hurt | `enemy_debt-collector_hurt_strip02.png` | 2 | 12.5 | [80, 80] | False |
| death | `enemy_debt-collector_death_strip07.png` | 7 | 7.95 | [80, 80, 80, 80, 80, 80, 400] | False |

### croupiers_champion (The Croupier's Champion (Act 3 boss, 160 px))

Cell 320 x 224, anchor [160, 223]. Rig `assets/art/_wip/acts23/enemies/croupiers_champion.py`. The House's duellist: Velvet tailcoat (V3 body, V4 lit planes) with silk lapels, gold diamond epaulettes, brass waistcoat with diamond pattern, Bone domino mask on a grey face, velvet eyeshade, trousers N2/N3 with an N4 lit edge down each leg, a croupier's rake forged into a polearm with four hanging tines, a fan of three cards in the rear hand. Tell (Cut): drops low, rake drawn back, boss-sized glint. Attack: long forward cut with one V5/V6 smear frame. Death: one knee, leans on the planted rake, folds forward and settles curled on the floor (about 39% height). Rim V6 2 px, carried down the sleeves and the coat's leading edge. Round 3 redraw.

| Animation | File | Frames | fps | frame_ms | Loop |
|:-|:-|:-|:-|:-|:-|
| idle | `boss_croupiers-champion_idle_strip08.png` | 8 | 8.33 | [120, 120, 120, 120, 120, 120, 120, 120] | True |
| move | `boss_croupiers-champion_move_strip06.png` | 6 | 10.0 | [100, 100, 100, 100, 100, 100] | True |
| windup | `boss_croupiers-champion_windup_strip04.png` | 4 | 6.45 | [60, 120, 140, 300] | False |
| attack | `boss_croupiers-champion_attack_strip04.png` | 4 | 11.76 | [70, 70, 80, 120] | False |
| hurt | `boss_croupiers-champion_hurt_strip02.png` | 2 | 12.5 | [80, 80] | False |
| death | `boss_croupiers-champion_death_strip08.png` | 8 | 7.55 | [80, 80, 80, 80, 80, 80, 80, 500] | False |

### Notes for code (Acts 2 and 3 enemies)

- `EnemyVisual` draws a sprite whenever the folder exists and then ignores `ProceduralEnemyArt.extra`. That is why five enemies stay procedural: the **Lantern-Keeper**'s lantern is the moving hurtbox (high [40, -150], low [48, -40]) and its chains show which one takes damage; the **Card Knight**'s card shield moves above its head when `guard_up` (blocks from above); the **Dice Imp** shows the rolled `die_face` during its windup; **the Croupier** holds the current hand's prop (`hand`: dice, cards, wheel); the **Rat King** sits on his court mound until `dismounted`. A sprite for any of them would hide a tell. To give them sprites, `EnemyVisual` needs either state-named animations (for example play `idle_guard` when `guard_up` and the sprite has it) or the procedural state props (lantern and chains, card shield, die face, hand prop, throne) drawn over or under the sprite.
- Update (polish B, lane 6C): the Rat King, the Lantern-Keeper and the Croupier are no longer procedural. `BossSheetView` (`src/gameplay/enemies/visuals/boss_sheet_view.gd`) plays their state strips and draws the state props the note above lists (lantern and chain at the data points, hand emblem, the litter until `dismounted`), and leaves the empty litter and the Croupier's remains in the room. The procedural drawings remain only as the fallback for a missing sheet.
- The Drowned Choirmaster sprite stands on the floor in every phase; the procedural art raised him 60 px on a pulpit in phase 1 (visual only, his hurtbox did not move). If the pulpit matters, draw it as a room prop in `a2_boss_choir_basin` or as an underlay in phase 1.
- Eel Lurker cell is 96 x 176 (bible 5.1 says 128 x 48) so the 150 px lunge stays inside the cell.
- The Hollow Cantor is never spawned by an authored room: `a2_elite_cantor_gallery` authors `siren_matron`, and the Tale `drowned_choir`'s `elite_overrides` (act2_first: hollow_cantor) is read by `TaleRules.elite_override`, which has no caller. Round 3's in-room evidence used a harness outside the repo that swaps the elite in memory.
- Glint and muzzle points are drawn where the existing offsets expect them (Choir Wisp orb at about [0, -12]; boss baton and rake tips at the end of the swing).

## Tavern cast, lane B: brenna, ysolde, ghost (wave 3, 2026-12-06)

Three patron sprites that replace the PixelFigures placeholders, built like Old Tobin round 4: hand-placed palette-letter layers in cell coordinates, frames as rigid offsets and pose swaps, a 1 px Ink outline outside the silhouette only, enclosed holes filled, 1 px Ink pockets given the darkest neighbouring fill, single-pixel colour clusters merged. Cell 96 x 80 (bible 5.1), anchor [48, 79], faces right, solid Ink sole on row 79. Not scored here. Sources `assets/art/_wip/tavern_cast/lane_b/` (`cast_common.py`, `brenna.py`, `ysolde.py`, `ghost.py`); `python3 build_all.py` writes the three folders (strips plus `sprite.json` with a `body` box, the union of the idle frames), `python3 evidence.py` and `python3 census.py` the evidence. Checks (`production/qa/evidence/art/tavern_cast/lane_b/palette_check.md`): alpha 0 or 255 only, every canvas equals cell x frames, 0 single-pixel colour clusters in all 50 frames, bottom row 79 in every Brenna and Ysolde frame.

Generations: flow `sMiRN36RoKFbnS09qoAh` (portrait flow P3), reference node `6jekct6MOIqMOdEksKkP` (portrait sheet `LxaL3d6YPAv8OeWlBI4n`), gpt-image-2.5-sunburst, three calls with `generations_count` 2: B-1 Brenna node `WDQKqQkW5KFBmFXHaRui` (`RTfT94UZGPy8g6QQDohG`, `8rgbZ3CwTpgKyfwCA7f0`), Y-1 Ysolde node `Fn2KH37qjBjB4O60trP8` (`dYmUHKXQkJ6dPZJBz1vn`, `ZkqNXDbgX52naMjUfkuU`), G-1 ghost node `PUtDlpuoMHNyfNVFFQgw` (`3Sg0GeSqntEBNCFgVldw`, `zADEWfZZnzi80ySR6XGL`). 433 credits per image with the reference wired, **2598 credits** in all. Only the 768 px previews were used, as costume and pose guides; no pixel was traced from them. Log `assets/art/_wip/tavern_cast/lane_b/gens.log`.

### brenna (Brenna Coalhand, the smith, standing 54 px)

Look from `assets/art/portraits/brenna.png` and bible 5.3: broad and sleeveless, cropped copper hair (H3 to H5), warm skin (W3 to W5), the hammer resting on her shoulder behind her head (iron N5 to N7 with an H5 rim, oak handle), leather apron (W1, W2) with straps and an N6 ring, a rag (N6, N7) in her near hand, soot on the near forearm, trousers N3/N4, boots W2/W3. 17 colours: master plus Hearthlight H1 to H5. Figure inside x 30 to 64.

| Animation | File | Frames | fps | frame_ms | Loop | What moves |
|:-|:-|:-|:-|:-|:-|:-|
| idle | `patron_brenna_idle_strip08.png` | 8 | 6.25 | [160 x 8] | True | the rag hand wipes low and high at the hip; breath lifts the shoulders, head, hammer and arms 1 px on frames 2 to 5; one blink (frame 6) |
| talk | `patron_brenna_talk_strip04.png` | 4 | 8.33 | [120 x 4] | True | near palm turned up; head bobs 1 px; mouth open (0) and wide (2); breath on 2 and 3 |
| strike | `patron_brenna_strike_strip06.png` | 6 | 8.57 | [110, 90, 90, 110, 140, 160] | False | her idle gesture: the hammer bounced down on her shoulder (frame 0, the head ducking), recoil up 3 px, settle, a blink; frame 0 is the impact because the clang and sparks fire as the gesture starts |

### ysolde (Sister Ysolde, the dice-reader, standing 54 px on a 4 px dais)

Look from `assets/art/portraits/ysolde.png` and bible 5.3: tall pointed charcoal hood (N2 to N5) with an H5 rim on its top and front edge, the opening lined with Velvet V3 (brim, near edge) and V4 (far edge), the face half in shadow (brow and eye W2/W3, cheek and nose W4/W5, hair W1), two Bone dice (N6, N7) on a cord at her throat, a long robe with folds (N2 crease, N4 ridge, N5 on the lit side) and an H4/H3 warm edge down the front, a corded waist (W3, W5), a bell sleeve, and the Fortune die on her palm: Velvet V4 and V3 with a kept Ink border and a 2 px Gold F5 mark (bible 7). 18 colours: master plus Hearthlight H3 to H5 plus Velvet V3 and V4 only; Velvet is on the hood lining and the die and nowhere else. **Palette note:** that is two accent sources, as on her portrait; bible 5.3 gives patrons a Hearthlight rim and Ysolde alone V3 and V4, so this reads as the documented exception to the one-ramp lock. `pixelize.py check --ramp H` counts the 336 V3/V4 pixels of the idle strip as off-palette; the census confirms they are the only ones. Figure inside x 35 to 65.

| Animation | File | Frames | fps | frame_ms | Loop | What moves |
|:-|:-|:-|:-|:-|:-|:-|
| idle | `patron_ysolde_idle_strip08.png` | 8 | 5.88 | [170 x 8] | True | the die tips over on her open palm through four turns, twice, with a 1 px hop as it passes an edge; breath on frames 2 to 5; one blink (6) |
| talk | `patron_ysolde_talk_strip04.png` | 4 | 8.33 | [120 x 4] | True | palm and die lifted 2 px to the listener; head up 1 px and mouth open on 0 and 2; the hand bobs 1 px on 1 and 3 |
| throw | `patron_ysolde_throw_strip08.png` | 8 | 9.41 | [90, 80, 90, 120, 90, 80, 120, 180] | False | her idle gesture (the dice rattle): dip, toss, the die turning at the top of a 12 px arc beside the hood, the catch, settle |

### ghost (the ghost regulars, seated in the air at their table)

An old drinker who never left: flat cap, hollow eyes (N2), long beard, hunched in a long coat with a ragged hem, his lower body a wisp that curls back under the table and stops at row 76 (never on the floor); hands round his tankard at the table top. Look from the G-1 guide sheets. **Drawn for PatronView's GHOST_TINT (1.5, 1.8, 1.9, 0.55), so no code change is needed:** N1 outline and N2 to N6 only (6 colours, master palette, no accent ramp), because the tint clips N7 and N8 to the same white while N2 to N6 stay five distinct cold steps. Placement matches tavern_view.gd and tavern_props.gd: anchor at floor - 2, the table top across cell rows 59 to 63, his hands at x 49 to 55 on rows 53 to 58, beside the left tankard. Both ghosts share the art (PatronView caches one box per id). Figure inside x 35 to 67.

| Animation | File | Frames | fps | frame_ms | Loop | What moves |
|:-|:-|:-|:-|:-|:-|:-|
| idle | `patron_ghost_idle_strip08.png` | 8 | 5.56 | [180 x 8] | True | drifting: a wave travels down the wisp (2 px at the tip), the hem flutters, a slow breath (2 to 5) and a 1 px nod (3, 4) |
| talk | `patron_ghost_talk_strip04.png` | 4 | 5.41 | [140, 180, 260, 160] | True | the toast: a ghostly pewter tankard lifted to his chest, raised high clear of his face with the mouth open, the clink (held 260 ms), down again. PatronView's "react" role falls back to it, so a pulse() on the bell plays the toast |

### Notes for code (tavern cast, lane B)

- `SpriteLibrary.make_sprite("brenna" | "ysolde" | "ghost")` picks the folders up with no code change; PatronView maps idle, talk (held in conversation) and the gestures (`strike`, `throw`, both in its "gesture" list, played on the idle timer). The ghost has no gesture; its `talk` doubles as `react`.
- Brenna's spark origin `(station_x - 14, floor - 50)` in tavern_view.gd is her hammer head while she faces right; when she turns to face the Newcomer (flip_h) the hammer is at + 14, so the origin should mirror with her facing.
- The ghost at x 712 faces away from the ghost table: flip it once after adding it (`face_x(694.0)`) so the two face each other; the right one's hands then sit at the right tankard. GDD tavern-hub.md says the ghosts lift their tankards when the bell rings: calling `pulse()` on each ghost as the bell tolls plays the toast.
- Ysolde's table is to her left (table x 1004, Ysolde 1026); she faces right, away from it, unless the Newcomer is near. Flipping her by default (face_x towards the table) would put the die over her table.


## Tavern cast, lane A: mara, hal, pip (wave 3, 2026-12-06)

Three patron sprites that replace the PixelFigures placeholders, to Old Tobin's standard: cell 96 x 80 (bible 5.1), anchor [48, 79], faces right, solid Ink sole on row 79, a 1 px Ink outline outside the silhouette only, the H5 hearthlight rim on the upper figure's top edges (lone rim pixels on steep steps dropped), enclosed holes filled, 1 px Ink pockets given the darkest neighbouring fill, single-pixel colour clusters merged until none is left. Not scored here. Sources `assets/art/_wip/tavern_cast/lane_a/`: `castlib.py` (Tobin's layer kit and passes), `mass.py` (material maps lit as soft top-lit volumes, quantised to each ramp), `mara.py`, `hal.py`, `pip.py`; `python3 <id>.py assets/art/sprites/<id>` writes a folder (strips plus `sprite.json` with a `body` box, the union of the idle frames, which PatronView uses as the tap target), `python3 evidence.py OUT PLACEHOLDERS SHOTS` the evidence. Mara is all hand-placed letter layers; Hal and Pip have their large masses (hood, cloak, tunic, trousers; cap, face, shirt, apron) lit by `mass.shade()` from a material map and every feature that has to read (faces, beard, chain, folds, hands, cask, boots, lantern, tray, tankards, braces, apron folds) hand-placed over it. Frames are rigid offsets and pose swaps only. Checks (`production/qa/evidence/art/tavern_cast/lane_a/palette_check.md`): 0 off-palette pixels with the H ramp, alpha 0 or 255 only, every canvas equals cell x frames, bottom row 79 in every frame, 0 single-pixel colour clusters (8-connected, Ink counted) in all 66 frames; the only interior Ink is each face's 2 px eye.

Generations: flow `sMiRN36RoKFbnS09qoAh` (portrait flow P3), reference node `SkyKTGqKdfWsRZEJpFsO` (the portrait sheet `hIRPvQ1VQOfuXNHiot2I`, pinned), gpt-image-2.5-sunburst, three calls with `generations_count` 1 on nodes `wr6wUEXLe6tMc32Ko97a`, `d94tEtlMGrPr5LV4hfBW` and `ajqhGeRuXQ9bBtXwCguw`: Mara `pzmntqn55c1E4RUUFy1f`, Hal `HysF1VoalBZ1dCphdjga`, Pip `9DcqJJODHCjXLGvx7kg5` (each a row of three poses on white). About 433 credits per image with the reference wired, **about 1,299 credits** in all. Only the locally saved previews were used (`_wip/tavern_cast/lane_a/raw/`), as pose, costume and layout guides; Mara was traced at 50 px as a guide (`trace.py`) and redrawn by hand, Hal and Pip were drawn from scratch over the guides.

### mara (Mara Vell, the barkeep, standing 50 px)

Look from `assets/art/portraits/mara.png`: dark hair pulled back into a plait with a W5 tie, warm skin W3/W4/W5 with a 2 px Ink eye, puffed blouse W5/W6, wine bodice F1/F2 laced up the front, long skirt W1/W2/W3 under an off-white apron N6/N7 with folds, iron keys N5/N6 at the hip, boots W1/W2/W3; a pewter tankard N4/N5/N6 with an N7 lip in one hand and a cloth N6/N7 in the other. 15 colours (master plus H5). Figure inside x 36 to 62 (to 65 at the top of the gesture); 50 px with the outline and sole row (51 on breath frames, 52 at the top of the gesture).

| Animation | File | Frames | fps | frame_ms | Loop | What moves |
|:-|:-|:-|:-|:-|:-|:-|
| idle | `patron_mara_idle_strip08.png` | 8 | 6.25 | [160 x 8] | True | polishing the tankard: the cloth hand circles it and the handle turns with it; breath lifts the torso, head and arms 1 px on frames 2 to 5; the plait lags a frame; one blink (7) |
| talk | `patron_mara_talk_strip04.png` | 4 | 8.33 | [120 x 4] | True | the cloth hand opens towards the listener and moves 1 px; mouth open on 0 and 2; the tankard held still in front |
| gesture | `patron_mara_gesture_strip08.png` | 8 | 5.19 | [120, 140, 160, 480, 220, 160, 140, 120] | False | signature: lifts the tankard to the light and squints into it, head up (held 480 ms), brings it down to polish again; frame 7 equals idle frame 0 |

### hal (Hal Coalhand, Brenna's brother, seated 40 px on a cask)

Look from `assets/art/portraits/hal.png`: hood up (C2 to C5, its own lit volume, the brim and front edge C4/C5), the cloak darker (C1 to C4) with creases and the hood's hem shadow, a rusted chain (W1 gaps, W4/W5 links) over the shoulder and down the back, the face half in the hood's shadow (W4/W5 skin, W2 brow, a 2 px Ink squint), a long beard W1/W2/W3 with N5/N6 grey strands, leather sleeves W1/W2/W3 with a W4 cuff, trousers N3/N4/N5 (far leg N2/N3/N4), boots W1/W2/W3, an upturned cask W2/W3/W4 with N4/N5/N6 hoops, and his lantern on the floor (frame N2 to N5, panes H4/H5/H6, no cluster under 2 px). 18 colours (master plus H4 to H6). Figure inside x 28 to 66; 42 px with the outline and sole row (43 on breath frames). About 52 px if he stood: a big man next to Mara and the Newcomer.

| Animation | File | Frames | fps | frame_ms | Loop | What moves |
|:-|:-|:-|:-|:-|:-|:-|
| idle | `patron_hal_idle_strip08.png` | 8 | 5.88 | [170 x 8] | True | warming his hands: held out to the fire (0, 1), fingers flexed (2, 3), rubbed together (4 to 6); two slow breaths lift the hood, face and shoulders 1 px (1, 2 and 5, 6); the lantern flame flickers through three shapes |
| talk | `patron_hal_talk_strip04.png` | 4 | 8.33 | [120 x 4] | True | the near hand raised, palm up and open (1 px higher on 2); the head nods 1 px (1, 3); the moustache parts (0, 2) |
| gesture | `patron_hal_gesture_strip08.png` | 8 | 7.27 | [110 x 6, 200, 240] | False | signature: rubs his hands hard against the cold with a breath held, then holds them out to the fire again; frame 7 equals idle frame 0's pose |

### pip (Pip, the pot-boy, standing 36 px)

Look from `assets/art/portraits/pip.png`: brown flat cap W1 to W4 with the peak forward, sandy hair W2/W3/W4, face W4/W5 with a W6 cheek, 2 px Ink eye and a W3 smile, cream shirt W4/W5/W6 with rolled sleeves, braces W1/W2, an oversized off-white apron N6/N7/N8 tied at the waist with folds, trousers and boots W1/W2/W3 (far leg darker), a tray W1/W2/W4 with two pewter tankards N3 to N7 on his near hand at chest height. 15 colours (master plus H5). Figure inside x 39 to 68 (the tray reaches x 68 to 70; the gesture lifts it up and forward); 38 px with the outline and sole row (39 on breath and toe frames).

| Animation | File | Frames | fps | frame_ms | Loop | What moves |
|:-|:-|:-|:-|:-|:-|:-|
| idle | `patron_pip_idle_strip08.png` | 8 | 6.25 | [160 x 8] | True | a breath (head and shoulders up 1 px on 2 to 4), a bounce up on his toes (5, 6: body up 1 px, boots stay on the floor), a blink (7) |
| talk | `patron_pip_talk_strip04.png` | 4 | 8.33 | [120 x 4] | True | mouth open on 0 and 2, a nod on 1 and 3, a blink on 3; the tray stays level |
| walk | `patron_pip_walk_strip06.png` | 6 | 9.09 | [110 x 6] | True | contact, down, passing for each leg (the swing foot lifts 2 px on passing); the free arm swings against the legs; the body dips 1 px on the down frames and rises 1 px on passing; the tray rides level with the body. Stride about 26 px per 0.66 s, matched to the patrol's 40 px/s |
| gesture | `patron_pip_gesture_strip08.png` | 8 | 6.25 | [120, 120, 160, 320, 160, 120, 120, 160] | False | signature: hoists the tray up and forward with a grin (eyes shut happy), up on his toes at the top (held 320 ms), lets it down; ends with a blink |

### Notes for code (tavern cast, lane A)

- PatronView (`src/meta/tavern/patron_view.gd`) now builds `SpriteLibrary.make_sprite(patron_id)` when the folder exists and keeps the PixelFigures placeholder (hidden) otherwise; roles are read from the animation names: idle, talk (while held in conversation), react (a tap's pulse(): falls back to talk), gesture (the idle timer; never while held), walk (while patrolling). A sidecar may override with `"roles": {"talk": "pause", ...}`. `body_rect()` is the sidecar's `body` box (else the opaque bounds of the idle frames) mirrored with the facing; the ghost tint reaches both.
- Pip's patrol plays `walk` while he moves and `idle` while he pauses; a held conversation stops the patrol and plays `talk`.
- Hal's lantern and cask are part of the sprite; his station needs no prop under him. He faces right (towards the forge and Brenna) and turns to the Newcomer like the others.
- The dialogue box covers the bottom third of the screen, so the talk loops play under it; the evidence has `ingame_talk_<id>_nobox_3x.png` shots with the box hidden to show them.

## Polish B enemy sheets: cinder_guest, card_knight, dice_imp (lane 6B, 2026-12-07; revised after critic round 1)

These three now have sprite folders and `sprite.json`. This replaces, for the Card Knight and the Dice Imp only, the two notes above that say they stay procedural: their live state is carried by state strips that `EnemyAnimVariants` picks (plain strip when a sheet lacks one), and `ProceduralEnemyArt` is kept as the fallback. The Cinder Guest no longer borrows the Cellar Grunt sheet under the `ember` tint. Rigs `assets/art/_wip/polish_b/enemies/<id>.py` (on the Acts 2 and 3 `pix.py` and `rig.py`), last pass `fix.py` (merges lone pixels; the spark inside an eye or a glint is kept). Build: `python3 assets/art/_wip/polish_b/enemies/build.py <id>`. Evidence: `production/qa/evidence/polish-b/p6-art/enemies/` (`<id>/contact_{1x,4x}.png`, a 4x GIF per strip, `check.md`; `ingame/`; `notes.md`; `critic-r1.md`). 0 off-palette and 0 semi-alpha pixels in every strip.

### cinder_guest (Cinder Guest (Act 1, The Ember Wedding, 46 px with the hat))

Cell 96 x 80, anchor [48, 79]. Master palette plus Hearthlight H. A charred, pear-shaped wedding guest in a scorched Wine tailcoat (F1, F2, H3) with three ember cracks on one diagonal (2 px clusters, H4 and H5, breathing), an Ash face (N3, N4) with an H5 rim on the brow and cheek, one Ink socket with an Ember eye and an N2 shadow line under the brim, a tall narrow Pewter top hat (9 px crown on a 17 px brim, lit top edge, glowing band at the foot of the crown), a burning table leg for a club. Idle: the body sinks 1 px and the shoulders rise 1 px. Tell: the brand hauled up and back, glint on the coal at `params.glint` (-14, -46). One fire-edged smear frame (attack frame 0). Death: crumbles to an ash heap and the hat lands on it. Rim N7.

| Animation | File | Frames | fps | frame_ms | Loop |
|:-|:-|:-|:-|:-|:-|
| idle | `enemy_cinder-guest_idle_strip04.png` | 4 | 6.67 | [150, 150, 150, 150] | True |
| move | `enemy_cinder-guest_move_strip06.png` | 6 | 10.0 | [100, 100, 100, 100, 100, 100] | True |
| windup | `enemy_cinder-guest_windup_strip04.png` | 4 | 7.14 | [60, 100, 100, 300] | False |
| attack | `enemy_cinder-guest_attack_strip04.png` | 4 | 13.33 | [70, 70, 80, 80] | False |
| hurt | `enemy_cinder-guest_hurt_strip02.png` | 2 | 12.5 | [80, 80] | False |
| death | `enemy_cinder-guest_death_strip07.png` | 7 | 7.95 | [80, 80, 80, 80, 80, 80, 400] | False |

### card_knight (Card Knight (Act 3, 52 px))

Cell 128 x 80, anchor [64, 79] (wider than the bible's 96 x 80 grunt cell: the lance reaches +60 px; noted in art bible 5.1). Master palette plus Velvet V. Pewter great helm with a Velvet plume, a Velvet V4 tabard to the knee with two large V2 harlequin lozenges and a V6 rim on its shoulder and back edge, dark greaves (N3 to N5, 5 px wide), a Bone tower-card shield with a Velvet diamond, a 2 px lance (N5 with a V6 top line) with a spade head and a 2 px Candle point on the thrust frames. State strips: `idle_up`, `move_up`, `windup_up`, `attack_up` (card held flat overhead) and `hurt_broken` (guard broken). Tell: lance drawn back level, glint on the card's suit at `params.glint` (20, -34). One smear frame (attack frame 0). Death: turns edge-on into a fan of cards. Rim V6.

| Animation | File | Frames | fps | frame_ms | Loop |
|:-|:-|:-|:-|:-|:-|
| idle | `enemy_card-knight_idle_strip04.png` | 4 | 6.67 | [150, 150, 150, 150] | True |
| move | `enemy_card-knight_move_strip06.png` | 6 | 10.0 | [100, 100, 100, 100, 100, 100] | True |
| windup | `enemy_card-knight_windup_strip04.png` | 4 | 8.0 | [60, 100, 100, 240] | False |
| attack | `enemy_card-knight_attack_strip04.png` | 4 | 13.33 | [70, 70, 80, 80] | False |
| hurt | `enemy_card-knight_hurt_strip02.png` | 2 | 12.5 | [80, 80] | False |
| death | `enemy_card-knight_death_strip07.png` | 7 | 7.95 | [80, 80, 80, 80, 80, 80, 400] | False |
| idle_up | `enemy_card-knight_idle-up_strip04.png` | 4 | 6.67 | [150, 150, 150, 150] | True |
| move_up | `enemy_card-knight_move-up_strip06.png` | 6 | 10.0 | [100, 100, 100, 100, 100, 100] | True |
| windup_up | `enemy_card-knight_windup-up_strip04.png` | 4 | 8.0 | [60, 100, 100, 240] | False |
| attack_up | `enemy_card-knight_attack-up_strip04.png` | 4 | 13.33 | [70, 70, 80, 80] | False |
| hurt_broken | `enemy_card-knight_hurt-broken_strip02.png` | 2 | 12.5 | [80, 80] | False |

### dice_imp (Dice Imp (Act 3 small foe, 24 px))

Cell 64 x 48, anchor [32, 47]. Master palette plus Velvet V. A Bone die with a carved face (Ember eyes in Velvet sockets, two-tooth grin), Velvet horns, a two-membrane bat wing with a V6 top edge kept 1 px clear of the spade-tipped tail, thin Velvet limbs, a small die juggled in the front hand. Idle: the cube sinks 1 px and rises 1 px. Tell: a big die hauled overhead showing the rolled face, one strip per face `windup_f1` to `windup_f6` (`windup` equals `windup_f6`); the blink is `windup_blink` then `attack_blink`. Attack frame 0 carries a Velvet V5 and V6 crescent smear. Death: tumbles, cracks and falls open as two halves.

| Animation | File | Frames | fps | frame_ms | Loop |
|:-|:-|:-|:-|:-|:-|
| idle | `enemy_dice-imp_idle_strip04.png` | 4 | 6.67 | [150, 150, 150, 150] | True |
| move | `enemy_dice-imp_move_strip06.png` | 6 | 12.5 | [80, 80, 80, 80, 80, 80] | True |
| windup | `enemy_dice-imp_windup_strip04.png` | 4 | 6.67 | [60, 100, 140, 300] | False |
| attack | `enemy_dice-imp_attack_strip03.png` | 3 | 13.64 | [60, 80, 80] | False |
| hurt | `enemy_dice-imp_hurt_strip02.png` | 2 | 12.5 | [80, 80] | False |
| death | `enemy_dice-imp_death_strip07.png` | 7 | 7.95 | [80, 80, 80, 80, 80, 80, 400] | False |
| windup_f1 | `enemy_dice-imp_windup-f1_strip04.png` | 4 | 6.67 | [60, 100, 140, 300] | False |
| windup_f2 | `enemy_dice-imp_windup-f2_strip04.png` | 4 | 6.67 | [60, 100, 140, 300] | False |
| windup_f3 | `enemy_dice-imp_windup-f3_strip04.png` | 4 | 6.67 | [60, 100, 140, 300] | False |
| windup_f4 | `enemy_dice-imp_windup-f4_strip04.png` | 4 | 6.67 | [60, 100, 140, 300] | False |
| windup_f5 | `enemy_dice-imp_windup-f5_strip04.png` | 4 | 6.67 | [60, 100, 140, 300] | False |
| windup_f6 | `enemy_dice-imp_windup-f6_strip04.png` | 4 | 6.67 | [60, 100, 140, 300] | False |
| windup_blink | `enemy_dice-imp_windup-blink_strip04.png` | 4 | 10.0 | [60, 100, 100, 140] | False |
| attack_blink | `enemy_dice-imp_attack-blink_strip03.png` | 3 | 14.29 | [60, 70, 80] | False |

## Polish B lane 6C: state-aware boss sheets (active)

Rigs `assets/art/_wip/polish_b/bosses/` (`python3 build.py lantern_keeper croupier rat_throne`); view `BossSheetView`; evidence `production/qa/evidence/polish-b/p6-art/bosses/`. All three `sprite.json` files are active (no pending file).

### lantern_keeper (The Lantern-Keeper (Act 2 Tale boss))

Cell 320 x 224, anchor [160, 223], accent ramp T (2 px T6 rim on hood and shoulders). Hal Coalhand bound: blue hood and mantle, shadowed face with Ember eyes, forked brown beard with grey strands, leather apron, crossed rusted chains, broken manacles, forge sledge, iron crook over the head. Every strip carries a crook tip `points` entry per frame; the tip is pinned over the lantern's data point (`lantern_high`), so the lantern prop always hangs from the hook. Hammer Fall winds up as a backswing over the rear shoulder (nothing crosses the lantern). Death is a kneel (never killed; the body stays).

| anim | file | frames | fps | frame_ms | loop |
|:-|:-|-:|-:|:-|:-|
| idle | `boss_lantern-keeper_idle_strip08.png` | 8 | 8.33 | [120, 120, 120, 120, 120, 120, 120, 120] | True |
| move | `boss_lantern-keeper_move_strip06.png` | 6 | 9.09 | [110, 110, 110, 110, 110, 110] | True |
| windup_hammer_fall | `boss_lantern-keeper_windup-hammer-fall_strip04.png` | 4 | 6.45 | [60, 120, 140, 300] | False |
| attack_hammer_fall | `boss_lantern-keeper_attack-hammer-fall_strip04.png` | 4 | 12.5 | [60, 60, 80, 120] | False |
| windup_chain_lash | `boss_lantern-keeper_windup-chain-lash_strip04.png` | 4 | 6.45 | [60, 120, 140, 300] | False |
| attack_chain_lash | `boss_lantern-keeper_attack-chain-lash_strip04.png` | 4 | 12.5 | [60, 60, 80, 120] | False |
| windup_banked_fire | `boss_lantern-keeper_windup-banked-fire_strip04.png` | 4 | 4.44 | [60, 140, 200, 500] | False |
| attack_banked_fire | `boss_lantern-keeper_attack-banked-fire_strip04.png` | 4 | 10.53 | [70, 90, 100, 120] | False |
| phase | `boss_lantern-keeper_phase_strip06.png` | 6 | 4.62 | [90, 130, 180, 300, 300, 300] | False |
| hurt | `boss_lantern-keeper_hurt_strip02.png` | 2 | 12.5 | [80, 80] | False |
| dazed | `boss_lantern-keeper_dazed_strip04.png` | 4 | 4.55 | [220, 220, 220, 220] | True |
| death | `boss_lantern-keeper_death_strip08.png` | 8 | 4.6 | [90, 110, 140, 160, 200, 200, 240, 600] | False |
| windup | `boss_lantern-keeper_windup-hammer-fall_strip04.png` | 4 | 6.45 | [60, 120, 140, 300] | False |
| attack | `boss_lantern-keeper_attack-hammer-fall_strip04.png` | 4 | 12.5 | [60, 60, 80, 120] | False |

| prop | file | frames | cell | anchor |
|:-|:-|-:|:-|:-|
| lantern | `prop_lantern-keeper_lantern_strip08.png` | 8 | [40, 48] | [20, 28] |
| chain_link | `prop_lantern-keeper_chain-link_strip01.png` | 1 | [6, 8] | [3, 0] |

### croupier (The Croupier (Act 3 final boss))

Cell 384 x 256, anchor [192, 255], accent ramp V (2 px V6 rim on hat, shoulders and the top and outer edge of each sleeve). Tall top hat with gold band and tucked card, Bone mask with one Ember eye, pointed collar, gold epaulettes, coat V3 to V5 (lifted a step so it separates from the V2/V3 curtains), tapered sleeves with a gold cuff band and white cuff, floor-length bell with gold diamonds. Props: hand emblems (Ink outline, dice pips on the pixel grid, one centre pip on the front card of a fan and corner indices on the others) and `remains` (the last death frame: empty coat, split mask, hat), which the view leaves in the room.

| anim | file | frames | fps | frame_ms | loop |
|:-|:-|-:|-:|:-|:-|
| idle | `boss_croupier_idle_strip08.png` | 8 | 8.33 | [120, 120, 120, 120, 120, 120, 120, 120] | True |
| move | `boss_croupier_move_strip06.png` | 6 | 10.0 | [100, 100, 100, 100, 100, 100] | True |
| windup_die_burst | `boss_croupier_windup-die-burst_strip04.png` | 4 | 6.45 | [60, 120, 140, 300] | False |
| attack_die_burst | `boss_croupier_attack-die-burst_strip04.png` | 4 | 12.5 | [60, 60, 80, 120] | False |
| windup_card_deal | `boss_croupier_windup-card-deal_strip04.png` | 4 | 6.67 | [60, 120, 120, 300] | False |
| attack_card_deal | `boss_croupier_attack-card-deal_strip04.png` | 4 | 12.5 | [60, 60, 80, 120] | False |
| windup_wheel_sweep | `boss_croupier_windup-wheel-sweep_strip04.png` | 4 | 5.0 | [60, 140, 200, 400] | False |
| attack_wheel_sweep | `boss_croupier_attack-wheel-sweep_strip04.png` | 4 | 8.33 | [80, 140, 140, 120] | False |
| windup_roulette | `boss_croupier_windup-roulette_strip04.png` | 4 | 3.57 | [60, 160, 300, 600] | False |
| attack_roulette | `boss_croupier_attack-roulette_strip04.png` | 4 | 10.26 | [70, 90, 110, 120] | False |
| windup_last_wager | `boss_croupier_windup-last-wager_strip04.png` | 4 | 3.57 | [60, 160, 300, 600] | False |
| attack_last_wager | `boss_croupier_attack-last-wager_strip04.png` | 4 | 11.11 | [70, 80, 90, 120] | False |
| phase | `boss_croupier_phase_strip06.png` | 6 | 4.55 | [90, 130, 200, 300, 300, 300] | False |
| hurt | `boss_croupier_hurt_strip02.png` | 2 | 12.5 | [80, 80] | False |
| dazed | `boss_croupier_dazed_strip04.png` | 4 | 4.55 | [220, 220, 220, 220] | True |
| death | `boss_croupier_death_strip08.png` | 8 | 5.37 | [90, 110, 130, 130, 130, 140, 160, 600] | False |
| windup | `boss_croupier_windup-die-burst_strip04.png` | 4 | 6.45 | [60, 120, 140, 300] | False |
| attack | `boss_croupier_attack-die-burst_strip04.png` | 4 | 12.5 | [60, 60, 80, 120] | False |

| prop | file | frames | cell | anchor |
|:-|:-|-:|:-|:-|
| hand_dice | `prop_croupier_hand-dice_strip04.png` | 4 | [48, 48] | [24, 24] |
| hand_cards | `prop_croupier_hand-cards_strip04.png` | 4 | [48, 48] | [24, 24] |
| hand_wheel | `prop_croupier_hand-wheel_strip04.png` | 4 | [48, 48] | [24, 24] |
| remains | `prop_croupier_remains_strip01.png` | 1 | [384, 256] | [192, 255] |

### rat_king: throne strips and litter (Act 1 Tale boss, phase 1)

Cell 320 x 224, anchor [160, 223], accent ramp M. Added to the existing sheet by `rat_throne.py` (same king rig, composited on the litter): `throne_*` strips, `windup_plague_cough`, `attack_crown_toss` and the `throne_empty` prop. Litter: seven barrel staves with lit sawn caps and two dark iron hoops, wine cushion, cask-lid platform 29 px up, eight bearer rats (Bone-rimmed backs, Ember eyes, a walking leg cycle in `throne_move`). He sits: sunk 8 px into the cushion, cape pooled over it and off the back, near haunch bent with the foot on the lid; `throne_phase` rises out of the seat. The empty litter stays in the room after he gets down and after he dies. Veteran forms (plague_king, gilded_king) reuse the sheet with their tint.

| anim | file | frames | fps | frame_ms | loop |
|:-|:-|-:|-:|:-|:-|
| idle | `boss_rat-king_idle_strip08.png` | 8 | 8.33 | [120, 120, 120, 120, 120, 120, 120, 120] | True |
| move | `boss_rat-king_move_strip06.png` | 6 | 10.0 | [100, 100, 100, 100, 100, 100] | True |
| windup | `boss_rat-king_windup_strip04.png` | 4 | 6.45 | [60, 120, 140, 300] | False |
| attack | `boss_rat-king_attack_strip04.png` | 4 | 11.76 | [70, 70, 80, 120] | False |
| hurt | `boss_rat-king_hurt_strip02.png` | 2 | 12.5 | [80, 80] | False |
| death | `boss_rat-king_death_strip08.png` | 8 | 7.55 | [80, 80, 80, 80, 80, 80, 80, 500] | False |
| throne_idle | `boss_rat-king_throne-idle_strip08.png` | 8 | 8.33 | [120, 120, 120, 120, 120, 120, 120, 120] | True |
| throne_move | `boss_rat-king_throne-move_strip06.png` | 6 | 11.11 | [90, 90, 90, 90, 90, 90] | True |
| throne_windup | `boss_rat-king_throne-windup_strip04.png` | 4 | 6.45 | [60, 120, 140, 300] | False |
| throne_attack | `boss_rat-king_throne-attack_strip04.png` | 4 | 11.76 | [70, 70, 80, 120] | False |
| throne_attack_crown_toss | `boss_rat-king_throne-attack-crown-toss_strip04.png` | 4 | 11.76 | [70, 70, 80, 120] | False |
| throne_windup_plague_cough | `boss_rat-king_throne-windup-plague-cough_strip04.png` | 4 | 4.0 | [60, 160, 280, 500] | False |
| throne_hurt | `boss_rat-king_throne-hurt_strip02.png` | 2 | 12.5 | [80, 80] | False |
| throne_phase | `boss_rat-king_throne-phase_strip08.png` | 8 | 6.15 | [120, 160, 260, 140, 90, 90, 140, 300] | False |
| attack_crown_toss | `boss_rat-king_attack-crown-toss_strip04.png` | 4 | 11.76 | [70, 70, 80, 120] | False |
| windup_plague_cough | `boss_rat-king_windup-plague-cough_strip04.png` | 4 | 4.0 | [60, 160, 280, 500] | False |

| prop | file | frames | cell | anchor |
|:-|:-|-:|:-|:-|
| throne_empty | `prop_rat-king_throne-empty_strip04.png` | 4 | [320, 224] | [160, 223] |

## Boss splash cards (polish B, lane 6D, plan item 6.4; revised 2026-12-07)

Generator: `assets/art/_wip/polish_b/splash/build.py` (rig `kit.py`, one module per boss family). Each card is two
files in `assets/art/ui/splash/`: `ui_splash-<slug>_backdrop_384x96.png` and `ui_splash-<slug>_figure_128x120.png`
(the figure stands on the card's near end and breaks 24 px out of its top). Loaded by `MomentSplash` from
`balance.rooms.moments.splash.cards`. Master palette plus one accent ramp per file; alpha 0 or 255. A Veteran form
keeps its boss's costume (it fights as the same sprite under a tint) and changes colour treatment and one emblem.

| Card id | Slug | Accent | Likeness (matches the in-game sheet) | Form treatment |
|:-|:-|:-|:-|:-|
| cellar_warden | cellar-warden | M | stone hump with mould, pale brute head, harness and padlock, key fist | n/a |
| iron_warden | iron-warden | M | as the Warden | iron greys, riveted harness, no mould |
| ratcatcher_warden | ratcatcher-warden | M | as the Warden | tan hump, knotted net, a rat on the hump |
| rat_king | rat-king | M | grey rat in profile, gold crown, ermine collar, wine cape, sceptre | n/a |
| plague_king | plague-king | M | as the Rat King | moss cape, verdigris crown, swollen cheek, cough |
| gilded_king | gilded-king | M | as the Rat King | gold cape, gold tooth |
| drowned_choirmaster | drowned-choirmaster | T | pale face in a tall teal cowl with a bobble tail, weed beard, stole, baton | n/a |
| tidal_choirmaster | tidal-choirmaster | T | as the Choirmaster | slate-blue robes, the tide rising up the robe |
| bellwether | bellwether | T | as the Choirmaster | bone-pale robes, a hand bell for the baton |
| lantern_keeper | lantern-keeper | T | blue peaked hood, shadowed face, forked beard with two grey strands, crossed chains, crook and banded lantern, sledge | n/a |
| croupiers_champion | croupiers-champion | V | grey face under a dealer's cap, velvet coat, gold epaulettes, rake, card fan | n/a |
| high_roller | high-roller | V | as the Champion | brighter coat, gold piping, dice in the air |
| loan_champion | loan-champion | V | as the Champion | honey cap band and piping, a sealed note on the rake |
| croupier | croupier | V | tilted top hat with gold band and card, porcelain mask with a red grin, collar wings, bow tie, gloved hand under the d20 | n/a |

Evidence: `production/qa/evidence/polish-b/p6-art/splash/` (sheets, `bench/`, `ingame/`, `notes.md`).
