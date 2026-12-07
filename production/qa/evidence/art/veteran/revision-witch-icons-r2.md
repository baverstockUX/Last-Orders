# Revision round 2: Hedge Witch and three weapon icons

Answers `critic-witch-icons-r1-A.md` (art director) and `critic-witch-icons-r1-B.md`
(player-facing). Shared files (`acts23/pix.py`, `enemies/rig.py`, the icon lane's
`pix.py`) are unchanged; every change is in `assets/art/_wip/hedge_witch/` and
`assets/art/_wip/veteran_icons/`. Frame counts, frame_ms, loop flags, cell 128 x 80
and anchor (64, 79) still match `assets/art/sprites/newcomer/sprite.json` (asserted
by `build.py`). Master palette only, binary alpha, no Ember red, no frame with
Gold + Spark + Candle (measured in `hedge_witch/check.md`).

Evidence regenerated: `hedge_witch/` (strips, GIFs, contact sheets, scenes, lineups,
silhouettes, `check.md` with new motion, reserved-colour and value tables) and
`icons/` (lineups, 4x, new `weapons_cards_1x.png` and `weapons_cards_3x.png` on the
shipped card frames, `weapons_new_12x.png`, `check.md` with an art-rules table).

## Hedge Witch

| Critic point | Fix | Where |
|:-|:-|:-|
| A 1, A 7, B 7 (value): body sits on L1 and A1 | Cloak lit planes now L2 with an L3 top band (light 0.45, shadow 0.10); dress and sleeve mid A2 with A1 kept to lines and the new fold; cast shadows under front parts cut from 2 px to 1 px. The cloak folds and the skirt fold were parts, which drew a selective line on both sides (a 3 px dark band); they are now laid on as 1 px overlays on the visible cloth. Idle f0: L1 + A1 share of non-Ink px 0.19 (A's target at most 0.35); mean linear luminance 0.160 (was 0.131; Newcomer 0.165). Run 0.184, cast 0.180. | `witch.py` materials, `draw` |
| A 2, B 8 (rim) | New `rim_pass`: 1 px Straw on every up-facing cloak or sleeve edge above the hip, down the cloak's back edge to the satchel, and on the outer edge of shoulder and sleeve (including where the sleeve meets the staff); lone rim pixels dropped | `witch.py` `rim_pass` |
| A 3, B 9 (idle pops, no breath) | Idle is one key pose drawn once. The breath moves shoulders and hood 1 px down as a block (frames 1 and 2), nothing redrawn, so the hood tip never boils; the lantern sways 1 px out a frame later (2 and 3), back, and 1 px past on 5. Changed px per frame: 139, 39, 139, 39, 37, 37 (was 59, 301, 58, 45, 289, 49); every frame moves | `anims.py` `idle`, `witch.py` `shift_upper` |
| A 4, B 4 (lantern locked to the staff) | `lag_lantern()` runs on every animation but idle (which has its own): each frame's swing blends the previous frame's authored swing with its own and trails opposite the staff tip's motion since that frame, so the lantern lags the tip by one to two frames and swings past on recoveries | `anims.py` `lag_lantern` |
| A 5, B 4 (run: one stride, legs hidden, staff frozen) | The far leg is a step darker (stocking and boot), so frames 0 to 3 and 4 to 7 are the two different strides; the skirt is cut 3 px higher on the run so boots and shins read; the staff is carried at about 35 degrees and its grip moves 1.6 px fore and aft and 0.8 px up and down with the stride, with a 4 degree tilt; torso counter-sways 1.5 degrees; the staff tip no longer sits at one x | `anims.py` `run`, `witch.py` legs and skirt |
| A 6, B 10 (roll skewer) | The staff turns with the ball, 45 degrees a frame (crook at 180, 225, 270, 315 degrees, always in the upper half), held short in both hands; the old crook cluster above the ball is gone; the lantern hangs clear of the staff in every roll frame | `witch.py` `draw_ball`, `anims.py` `roll` |
| A 7, B 12 (hurt knock-back 2 px) | f1 throws the body 4 px back (hip 62 to 56), leans back 20 degrees and tips the head 2 px back and 1 px up, staff 4 px back; f2 crouches 5 px lower | `anims.py` `hurt` |
| A 8, B 2 (attack 3: no wind-up, no snap) | f0 draws the staff 8 px back behind the hip (lantern end near x 80), torso leans back, front heel down; f2 pulls the staff 4 px back from full extension and the lantern swings down and back | `anims.py` `attack_3` |
| B 1 (attack 2 smear behind her) | The smear is now a rising crescent in front of her, from below the front foot up to the lantern (centre (64, 50), 330 to 62 degrees); no Candle behind x 60 | `anims.py` `attack_2` |
| B 3 (arms-only swings) | Smear frames of attacks 1 and 2 step the front boot 2 px forward and drop the hip 1 px, with the cloak hem flaring (wind 6) and settling a frame later | `anims.py` `attack_1`, `attack_2` |
| A 1, A 9, B 1, B 5 (reserved trio) | Any frame that carries Candle (smears, the heavy staff flash, impact, double-jump burst) drops the lantern's Spark core to Straw (`no_trio`). Cast sparkles are a Straw core with light Arcane arms; the cast lantern core is Spark, never Candle. Measured: no frame in any strip holds Gold, Spark and Candle together | `witch.py` `no_trio`, `draw` |
| A 9 (cast anticipation) | f0 bends the knees 2 px and dips the staff 3 px; f2 lifts both heels 1 px as the light peaks | `anims.py` `cast` |
| B 6 (heavy f1 back of hood) | The grip moves down and forward so the arm and staff pass below and in front of the face; the face and eye show while the staff rises | `anims.py` `heavy` |
| A 10 (overlaps, herb sprigs) | Double jump f0 and f1: the back hand moves up and behind the chest, clear of the satchel, so hand, staff and satchel are separate clusters; the three 1 px herb sprigs are one 3 x 4 tuft | `anims.py` `double_jump`, `witch.py` satchel |
| A 11, B 2, B 13 (Mould Caster separation) | The hood tip ends in a 2 px curl that turns down, kept in every frame and not redrawn in idle; the staff is 6 px longer so the lantern hangs above the hood line in idle; purple dress front shown in every standing frame. The Act 1 scenes now include the Mould Caster facing her (`scene_act1_1x.png`, `lineup_act1_3x.png`) | `witch.py` hood and `STAFF_LEN`, `evidence.py` |
| B 7 (skirt two flat slabs) | One A1 diagonal fold from the thigh to the hem and a 2 px A3 highlight on the forward thigh, in every frame where the skirt shows | `witch.py` skirt |
| B 11 (air dash cloak plank) | When the cloak streams (wind above 7) its back edge ripples in three steps instead of a ruler line | `witch.py` cloak |
| A 13 (death beat) | The lantern on the floor goes Spark to Gold (frame 8) to Ash N5 (frame 9) | `witch.py` `draw_lying`, `anims.py` `death` |
| A 12 (decisions) | Not pixel fixes; left open for the art director and gameplay: staff baked into locomotion versus 5.5, Arcane as costume, and an Oak Staff icon that matches her crook and lantern | |

Airborne frames draw the staff at its round 1 length (50 px) so the butt does not
become the lowest pixel and lift the body off the anchor row.

## Weapon icons

All three pass the rules of `tests/unit/icons/icon_art_rules_test.gd` as mirrored in
Python (Godot was not run): every opaque pixel sits inside x 1 to 22 and y 1 to 22 so
the Ink outline closes inside the canvas, at most 10 colours with Ink (rapier 10,
flail 8, cleaver 8), no Gold + Spark + Candle, no Ember red, binary alpha. The other
five weapon icons were checked with the same script and also pass.

### Chain flail (A 6.3, B 6.9)

| Critic point | Fix |
|:-|:-|
| A 1, B 1: the chain is a rigid bar, reads as a mace | Redrawn: oak haft, iron collar and ring cap, then three Ink-outlined links (side-on, a face-on ring with an Ink eye, side-on) that sag 2 to 3 px below the line from haft to head, an Ink gap between each, then the head |
| A 2, B 2: pinhole at (17, 10) | Head rebuilt as a solid disc; no enclosed transparent pixels |
| A 3, B 3: orphan Ink nubs | Removed; Ink now comes only from the renderer's outline |
| A 4, B 4: spikes only on top, lumpy underside | A 9 px ball with seven spikes all round (up, up-right, right, down-right, down, left, up-left), 2 px where room allows, each Ink-outlined |
| A 5: N4 shadow too heavy | Lit top left: N7 crest, N6 and N5 body, N4 only as a small core at the lower right |
| A 6: single steel pixels in the handle | Replaced by a full 2 px iron collar |

### Rapier (A 7.2, B 7.3)

| Critic point | Fix |
|:-|:-|
| A 1, B 1: guard and knuckle bow read as wood | Brass: W5 body, W6 lit quillon tip, W4 only on the shadowed descent of the bow |
| A 2, B 2: checker grip | Two solid leather bands (W3 upper left, W2 lower right) with two W4 wire wraps |
| A 3 and the unit test: pommel cut by the canvas edge | Pommel is a 2 x 3 steel knob ending on row 21; the outline closes on row 22 |
| B 3: one quillon | Upper quillon is a 2 px W6 / W5 cluster; the lower one runs into the knuckle bow |
| B 4: blade does not taper | Outer third is 2 px (N7, N6), the base 3 px (N7, N6, N5), N8 Candle point |

### Butcher's cleaver (A 7.6, B 7.7)

| Critic point | Fix |
|:-|:-|
| B 1: reads as a spade, blade centred on the handle | The blade is a 45 degree rectangle whose spine continues the handle's top edge, so the blade hangs off one side |
| B 2: pointed far end | Square far end (a straight edge across the blade) |
| A 1, B 3: 1 px hanging hole | 2 x 2 open hole near the spine at the far end with an Ink inner shadow on its lower right |
| A 2, A 3: broken highlight, lit from two sides | One light: N6 body and spine (no N7), N5 shading, an N4 line and a continuous N8 Candle bevel along the whole cutting edge only |
| A 4: not centred | Moved so the silhouette spans rows 3 to 20 with its outline |
| A 5 (optional): bolster | W5 brass bolster at the heel |
| B 4 (optional): Wine stain | Tried and dropped: at 1x it read as dirt, not as use |

## Not fixed or open

- Idle mean luminance is 0.160 against the Newcomer's 0.165 (A asked for at least
  0.165); the long oak staff and leather are the dark mass left. Run and cast exceed it.
- A 12 (a) to (c) are decisions for the art director and gameplay, not pixel fixes.
- The double jump burst touches row 79 with 3 non-Ink px on frame 1 (as in round 1;
  airborne frames rest their lowest pixel on the anchor row).
- No second critic round: this session had no agent tool to run fresh Opus critics.
