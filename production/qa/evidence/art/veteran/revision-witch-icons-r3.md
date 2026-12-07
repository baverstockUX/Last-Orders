# Revision round 3: Hedge Witch and three weapon icons

Answers `critic-witch-icons-r2-A.md` (art direction) and `critic-witch-icons-r2-B.md`
(player-facing read). Shared files (`acts23/pix.py`, `enemies/rig.py`, the icon lane's
`_wip/scripts/pix.py`) are unchanged. Every change is in `assets/art/_wip/hedge_witch/`
(`witch.py`, `anims.py`) and `assets/art/_wip/veteran_icons/weapons_veteran.py`.
Godot was not run and git was not used.

Regenerated: all 15 strips and `sprite.json` in `assets/art/sprites/hedge_witch/`, the three
icons in `assets/art/icons/weapons/`, and all evidence in `hedge_witch/` (strips, GIFs,
contact sheets, scenes, lineups, silhouettes, `check.md`) and `icons/` (lineups, 4x, cards
at 1x and 3x, `weapons_new_12x.png`, `check.md`).

## Invariants (measured after the build)

- Frame counts, frame_ms, loop flags, cell 128 x 80 and anchor (64, 79) are identical to
  `assets/art/sprites/newcomer/sprite.json` (asserted by `build.py` and re-checked).
- Master palette only, binary alpha, at most 20 colours per strip, at most 3 one-pixel
  clusters per frame.
- No frame holds Gold, Spark and Candle together.
- Silhouette edge: every edge pixel is Ink N1 in every frame except the effects (smears,
  the cast ring, the double-jump ring, the impact).
- Row 79: 0 non-Ink pixels in all 15 strips (was 31).

## Hedge Witch

| Critic point | Fix | Where |
|:-|:-|:-|
| A W1 (31 Moss dark L1 pixels on y = 79) | Cause: the cloak-fold overlay was the one layer written straight into the overlays, so it skipped the floor clip and its ends ran onto the floor row. It is now clipped to the floor too. Airborne frames are drawn 8 px higher before `to_floor` sets them down, so the canvas edge can no longer cut a hem before the outline closes (this was the double-jump case). Measured: 0 non-Ink px on row 79 in every frame. | `witch.py` `draw`; `anims.py` `shift_pose`, `render_all` |
| A W2 (run: stride, foot slide, legs, staff bob, lantern lag) | The run is now authored foot tracks (`RUN_X`, `RUN_LIFT`). The planted foot is down on frames 0 to 2 and travels back 12 px a frame, which is 150 px/s at 80 ms. Measured boot contact on the floor: x 72 to 78, then 60 to 64, then 48 to 52 (the second leg is the same 4 frames later). The stride from front toe to back heel is 30 px. The other leg toes off on frame 3 and swings forward with a lift of 8 to 9 px. On the passing frames (1 and 5) the hem splits in front of the near shin, so the shin and boot show below it. The hip bob is down on contact and up on passing. The staff grip moves against the bob, so the tip rises 1 px on contact and drops 1 px on passing. The lantern still lags by a frame through `lag_lantern`. | `anims.py` `run`; `witch.py` skirt `hem_split` |
| A W3 (hurt frames 2 and 3 off model) | The lantern hangs from the hook as in idle and swings forward with the knock-back. It is fixed at +16 and +10 degrees (`swing_fix`), so the lag can no longer swing it back into the staff head. The head now tips 8 degrees on the recoil instead of 20 (new `head_ang`), so the face stays the idle profile with its single Ink eye rather than a round disc. The hood tip never shortens below its rest length, so the curl is kept. | `anims.py` `hurt`, `lag_lantern`; `witch.py` head and hood |
| A W4 (lantern as the 50% trait, separate from the Mould Caster) | The lantern is now a 6 x 7 px stamp that snaps to the pixel grid when it hangs near vertical. From the top: an N6 metal cap row, an N5 row, 4 x 4 F5 glass with a 2 x 3 F6 core, and a dark base row. It hangs 9 px below the hook. The two are joined only by a 1 px Ink bail drawn after the outline, so open air shows between hook and lantern in silhouette (`silhouette_1x_50pct.png`). The same lantern is used in roll, death and heavy. | `witch.py` `lantern_parts`, `LANTERN_DROP` |
| A W4 (open the hood curl), B 6 | The tip now reaches 2 px further back and turns down at the end. The pinched gap that the outline used to fill with an Ink pocket is closed with cloth (L2). The point now stands clear of the cloak's back edge in solid silhouette. | `witch.py` hood |
| A W5, A criterion 10 (herb satchel) | Three 1 px sprig stalks stand out of the satchel's top edge, in front of the flap. Each is L2 with an L3 top 2 px, and their own L1 line separates them from the cloak. The flap has a W3 top lip. | `witch.py` satchel |
| A W6 (stray moss pixel at the hook) | The herb charm under the crook has been removed. It was the 1 px L3 at (71, 25). The herbs now live in the satchel, and the hook is clean in every frame. | `witch.py` `draw_staff` |
| B 5, A W10 (staff material) | The staff's lit side is no longer one W4 run. It alternates 4 px W4 segments with 4 px W3 mid-tone segments, and every second W4 segment starts with a 2 px W5 glint. The shadow side stays W2. | `witch.py` `draw_staff` |
| A W7, B 1 (idle life) | The pose and hood are still drawn once and never redrawn. On frames 1 to 3 the shoulders and hood rise 1 px as a block (`shift_upper` now lifts as well as drops). The cloak tail drifts back and returns (wind 0 to 3 px), and its hem ripple runs with a larger amplitude. The front fold of the hem lifts 1 px on frames 2 to 4, out of phase with the breath. The lantern settles 1 px down on frames 1 to 3 and sways back and then past. Changed px per frame: 264, 152, 117, 239, 135, 111 (round 2: 139, 39, 139, 39, 37, 37). | `anims.py` `idle`; `witch.py` `shift_upper`, `hood_*`, `flut_amp` |
| B 4 (fall loop static) | The loop now beats up and down. On the down beat the hood point sits low and the cloak is short. On the up beat the hood point flips up 5 px, the cloak tail streams 5 px further with a lifted hem, and the lantern lifts 1 px against the fall. Changed px per frame: 389 (round 2: 144). | `anims.py` `fall` |
| B 2 (attack 3 wind-back, lunge) | Frame 0 is a true wind-back. The staff is drawn in until the crook and lantern sit at her chest and hip, with the butt trailing behind. The hips are 6 px back over the back foot, the torso leans back 14 degrees and the hood drops 1 px. The lunge (frame 1) puts the hip 11 px further forward and the front foot 15 px further forward, and the crook travels about 36 px. The snap and recovery follow as before. | `anims.py` `attack_3` |
| B 3 (attack 1 body commit) | Frame 0 turns the shoulders and hood back (lean -14, head 2 px back). The smear frame drops the hips 2 px and leans the torso 22 degrees into the swing. On frame 2 the cloak swings forward (a forward wind with a larger ripple), and it settles back on frame 3. | `anims.py` `attack_1` |
| A W8 (air dash lantern hangs straight) | Frame 1 trails the lantern back towards her body at 70 degrees (fixed, not lagged). | `anims.py` `air_dash` |
| A W9 (double-jump tuck) | Frames 1 and 2 raise both feet 4 to 5 px and lift the hem with the knees (`hem_up` 4 and 3). | `anims.py` `double_jump` |

## Weapon icons

All three are redrawn on the grid and keep a 1 px clear margin. The art sits inside x 2 to 21
and y 2 to 21, so the Ink outline stays inside 1 to 22. Each icon uses 8 colours with Ink.

Python mirror of `tests/unit/icons/icon_art_rules_test.gd`, run on the written PNGs:

| Icon | Colours (cap 10) | Non-Ink px on the canvas edge | Opaque px on the canvas edge | Gold + Spark + Candle | Ember red | Non-Ink px touching air |
|:-|:-|:-|:-|:-|:-|:-|
| Chain flail | 8 | 0 | 0 | no | 0 | 0 |
| Rapier | 8 | 0 | 0 | no | 0 | 0 |
| Cleaver | 8 | 0 | 0 | no | 0 | 0 |

The last column checks that the outline is closed. Alpha is 0 or 255 only.

### Chain flail

| Critic point | Fix |
|:-|:-|
| A F1, B (chain as dotted scribble) | The chain is four links that arc from the haft over to the head. Face-on links are 2 x 3: N6 upper left, an N4 eye pixel and N5 underneath. They alternate with edge-on 1 x 3 bars (N7, N6, N5). Ink sits only on the outside of the run, and the run has no transparent holes. Because the chain arcs instead of running straight, it is long enough for four links, and the head hangs clear of the haft. |
| A F2 (canvas edge) | Everything sits inside the 1 px margin. The bounding box with the outline is x 1 to 22 and y 2 to 20. |
| A F3, B (handle) | A 2 px wide oak grip (W4 lit, W2 shade) about 7 px along with its fittings. It has a 2 px W5 wrap band and a 2 x 2 N7/N6/N5 steel pommel at the butt. |
| A F4, B (ferrule) | A 2 x 2 N7/N6/N5 ferrule where the chain meets the haft. |
| B (spike tips) | The head is a 7 px ball lit from the top left (N7 crest, N6, N5, N4 lower right) with seven spikes. The upper spikes are N7 and N6 and the lower ones N5, and six of them are 2 px (the right one is 1 px to keep the margin). |

### Rapier

| Critic point | Fix |
|:-|:-|
| A R1 (knuckle bow 5 to 6 px out) | The bow runs 2 to 3 px from the grip, with one clear pixel and Ink on each side, and sweeps down to the pommel. Its bottom run is 2 px. |
| A R2, B (cross-guard) | A round brass guard: a 2 x 2 cup at the blade root (W6 lit, W5, W4 shade) and quillons 2 px each side, W6 up and W5/W4 down. |
| A R3 (10 colours) | 8 colours: N1, N6, N7, N8, W2, W4, W5, W6. The lone N8 point is now N7. |
| B (N8 blade glint) | A 3 px N8 run along the lit upper edge at the ricasso. |
| B (rounder brass) | The bow shades from W5 on its upper curve to W4 on its lower run. The cup carries the W6 highlight. |
| A R4 (grip) | A W2 leather grip with W4 wire pips. |
| A R5 (pommel merges into the bow) | A 3 x 3 N7/N6 steel ball, set off from the end of the bow by an Ink pixel. |

### Butcher's cleaver

| Critic point | Fix |
|:-|:-|
| A C1 (lit from the wrong side) | Lit from the top left like the shipped icons: an N7 spine on the upper-left edge, an N6 face, a 1 px N5 bevel, then the cutting edge. No N8 or N4 anywhere on the blade. |
| A C2, task (serrated edge) | One continuous light-grey N7 cutting edge, 2 px per row, so it is 4-connected along the diagonal and never alternates with Ink. |
| B (uneven hole outline) | A 2 x 2 open hole with an even 1 px Ink ring on all four sides. The ring corners are left as blade colour, so the hole reads round. |
| A C3 (canvas edge) | The bounding box with the outline is x 1 to 22 and y 4 to 20. |
| A C4 (slab handle) | 3 px wide (W4 top, W3 body, W2 under), with two N6 rivets and the W5 bolster at the heel. |

## Not fixed, or done differently from the note

- **Idle motion.** Changed px per frame is 111 to 264, not 200 to 300 on every frame. The
  breath, drift and lantern beats are spread across all six frames, and no frame is static.
  Pushing every frame past 200 would mean redrawing the hood, which is what made it boil in
  round 1.
- **Value.** Idle mean luminance is 0.153 (round 2: 0.160, Newcomer 0.165). The W3 grain on
  the staff and the dark lantern frame cost a little value.
- **Lantern gap.** The hook and the lantern are joined by a 1 px Ink bail. In silhouette
  this is a 1 px thread with air on both sides, not a fully open gap, because a lantern
  that does not touch the hook reads as floating at 1x.
- **Flail face-on links.** These are 2 x 3 with an N4 eye pixel, not an open hole. An open
  eye needs a 3 px wide link, and it would read as the 1 px noise the critics flagged.
- **Cleaver hole ring.** The hole ring is Ink on all sides (the even outline asked for), not
  B's N4 upper and N7 lower lit lip.
- **Run legs.** On the passing frames the near shin shows below the hem in its N3 stocking
  tone, so it reads mostly by shape against dark floors.
- **Open decisions, not pixel fixes.** These are left for the art director: the Arcane
  dress against Velvet in Act 3 (no Act 2 or Act 3 composite was made), and B's note that
  the shipped Oak Staff icon (orb) does not match her crook and lantern.
- **No critic round 3.** These fixes have not been re-scored.
