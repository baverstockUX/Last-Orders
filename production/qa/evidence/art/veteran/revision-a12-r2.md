# Revision a12 round 2: keg_hound, tallow_moth, bilge_crab, bell_ringer

Answers `critic-a12-r1-A.md` and `critic-a12-r1-B.md`. Sources:
`assets/art/_wip/veteran_a12/{keg_hound,tallow_moth,bilge_crab,bell_ringer}.py`, a new helper
`a12util.py` (scaled frame, interior Ink pass, jaw and pinch smear) and an observation script
`measure.py` in the same folder. The shared rig (`../acts23/pix.py`, `enemies/rig.py`) is unchanged.
Rebuilt with `python3 build_a12.py <id>`; every strip, sprite.json, 4x strip, GIF, contact sheet,
glint check and `context_act*_1x/3x.png` in this folder is regenerated, and each `check.md` is new.

Runtime timing confirmed in `src/gameplay/enemies/visuals/enemy_visual.gd` `play()`: a non-looping
animation longer than its data window is sped up to fit it (attack uses `active_s`, windup uses the
tell), a shorter one plays at its authored `frame_ms` and holds the last frame. So every attack is now
authored at the bible baseline and the runtime compresses it.

Checks on all four (measured on the shipped strips): every pixel on master 32 plus one act ramp
(M for Act 1, T for Act 2), alpha 0 or 255 only, strip width = cell x frames, windup glint centre
(Candle N8 with F3 arms) exactly on anchor + `params.glint`, no enclosed Ink in any frame, no figure
pixel on the canvas edge except the anchor row the walkers stand on.

## Measured result

| Enemy | Cell, anchor | Idle box (w x h, px) | Other heights | Attack ms |
|:-|:-|:-|:-|:-|
| keg_hound | 96 x 48, (48, 47) (was 112 x 56) | 52 x 27 (tail tip to muzzle) | move 26 to 28, windup 26 to 34 (glint on top), death 15 to 16 | 60/80/80/80 (was 4 x 30) |
| tallow_moth | 64 x 48, (32, 47) (was 80 x 64) | 31 to 33 wide, 22 to 32 high | move 22 to 31, windup 31 to 35 (wings held up), death puddle 10 | 60/80/80 (was 30/40/30) |
| bilge_crab | 96 x 80, (48, 79) (was 112 x 56) | 63 x 29 to 30 | move span 63 to 67, windup 37 to 39 (claw up), death 21 | 60/80/80/80 (was 30/40/40/30) |
| bell_ringer | 96 x 80, (48, 79) (unchanged) | 35 x 48 to 49 | move 49 to 50, windup 49 to 68 (bell overhead), kneel 31, heap 13 to 16 | 70/70/80/80/80 (was 5 x 120) |

## keg_hound

| Critic point | Fix applied |
|:-|:-|
| A1, B1: the keg collar is missing, iron band, spigot reads as a paw | Iron hoop replaced by a brass cask hoop about 5 px wide (W4/W5/F5 with an F6 crown pixel, a W4 seam) that pokes 1 px above and below the neck line, drawn over the neck and under the head. A brass spigot (W3/W5/F5/F6) hangs off the hoop's lower front: a spout running forward past the chest and throat line with a downturned nozzle and a T handle, dripping ale (2 px W5 run) in idle. It is the brightest, warmest mass on the dog at 1x in `context_act1_3x.png`. |
| B1: keep it in death, spigot rolls free | The hoop stays on the neck in every death frame; from death frame 3 the tap lies loose on the floor and rolls 5 px clear, then stops; a 2 to 6 px ale puddle spreads. |
| B2: shrink to about 50 x 27 | Whole figure redrawn at S = 0.8 about the anchor: 63 x 34 to 52 x 27 (tail included; the body behind the collar is about 44). Cell 96 x 48 (inside the bible's small-foe range, 128 x 48 maximum). |
| A2, B3: muddy W1/W2 body, legs merge | Fur ramp lifted one step: W2 shadow, W3 mid, W4 lit (idle 0: W3 175 px, W4 95, W2 147, W1 106 mostly lines). Far legs on their own darker plane (N2/W1/W2, W1 mid), near legs W3/W4, so near and far pairs separate. W3 on the N3 wall is about 2.2:1. N7 rim runs the spine, head top and tail. |
| A2: moss crosses jump | Single-pixel M3/M4 crosses removed; two fixed mould patches (haunch and shoulder, M3 with an M4 top row) locked to the body. |
| A3: idle boils | Idle holds body, head and collar; only the ribcage rises (1 px), the stub tail wags and the ale drips. Changed pixels per step: 16 to 29 (was 356 to 507). |
| A3: run is redrawn | One body silhouette through the gallop: body bob 0 or 1 px and lean at most 2 degrees, the legs carry the gather and extension. (Whole-frame changes are still 237 to 708 px because the legs swap; see "not fixed".) |
| A3, B5, both shared: attack 4 x 30 ms, sword crescent smear | Attack 60/80/80/80. The smear (frame 1) is now two tapered arcs swept round the jaw hinge, the upper jaw's long arc and the lower jaw's short one, converging on the bite line in front of the muzzle (N8 outer edge, N7 body). |
| B4: glint sits on the eye | Glint stays exactly on (66, 17) = anchor + [18, -30]; the windup now rears the head higher so that point is the tip of the upper jaw, about 5 px forward and 4 px up from the eye. |
| A3, B5: dead-bug death, stick legs | New death: stagger, buckle, sink, then a side-on slump with legs folded under the body (W1 far paws under the belly, the near haunch over a tucked hind paw, the foreleg bent along the floor), head down on the floor, eye closed to W1. No legs in the air; volume stays a body, not a plank. |
| A: canvas not a 5.1 canvas | 96 x 48 cell with a bottom-centre anchor, within the small-foe row. |

## tallow_moth

| Critic point | Fix applied |
|:-|:-|
| A1, B1: not wax | Body re-ramped to tallow: Bone N7 mid, Candle N8 top light, Honey W5 underside and segment lines, Tan W4 only as the selective line; thorax W5/W6/N8. Two wax runs hang under the abdomen (2 px wide, N8 with a W5 bead at the bottom), outlined with the figure. |
| A1: wings are leaf-green, the M ramp does every job | Wings dusty grey: Ash N5 mid, Pewter N6 lit, Cellar Mould M2 shadow and line (far wings M1/N4/N5); the M ramp is now only the shadow and one 2 x 2 M4 eye-spot. The pale wax body and the flame are the brightest things on it. |
| B4: the wing spot reads as a second face | The dark N2 spot and M6 band are gone; one 2 x 2 M4 spot sits in the outer third of the forewing. |
| A2, B3: 42 px tall, below-anchor drawing, non-5.1 canvas | Cell 64 x 48, anchor (32, 47) bottom centre like the Choir Wisp. Wings cut to about 16 px from the root. Idle 22 to 32 px high; nothing is drawn below row 47 in any frame; live frames end on row 46 or higher, only the landed death frames sit on the anchor row (intended). |
| A2: windup 2 and 3 touch row 0 | Windup top is now row 11; no frame touches any canvas edge. |
| B2: idle pops, three different wings-down drawings | Idle is one stable 4-step beat (up, mid, down, mid) on the same wing shape; the body holds and only rises 1 px on the down-stroke. Height moves 32, 27, 23, 27 (was 42 to 30 with the bottom jumping 8 rows). |
| A3: idle sluggish at 150 ms | Idle at 100 ms a frame (400 ms beat), as A asked; move stays 80 ms. |
| A3, B3, shared: attack 30/40/30 | Attack 60/80/80; the bead is visible on frames 0 and 1. |
| A3: Ink pixel in windup flash, detached smoke clusters | The flash frames are rendered whole (no stray Ink); the unoutlined N3/N4 smoke puffs are removed. |
| A3: death shrinks the wings | Death droops the wings down over four falling frames at full size and lays them flat either side of the melted heap (the same forewing, squashed into the floor plane), no scaling down. The dead heap has no glowing eye. |

## bilge_crab

| Critic point | Fix applied |
|:-|:-|
| A1: no F3 eyes | 1 x 2 F3 Ember eyes on both stalk tips in every live frame (written after the rim so it cannot cover them); in death they dim F3, F2, F1, then N3. |
| A2, B1: Steel C3 and Damp C4 shell, the hero's tunic | Shell and claw on the Drowned Teal ramp (T2 shadow, T3 mid, T4 lit, T5 crown, T1 lines, T6 rim). No C3 or C4 anywhere; C1 only on the far legs and the small far claw. |
| B2: domed armour, 2 px legs, barnacles, weed, span about 66 | Carapace raised into a dome (about 3 px taller) with a T2 rim-plate seam along its front and lower edge; legs at least 2 px to the tip with a knuckle at each knee; four barnacles each at least 2 x 2 (BARN N4 to N7); a two-strand L1/L2/L3 weed fringe off the back. Drawn at S = 0.88 with shorter leg reach and a smaller claw: idle span 63, move 63 to 67 (was 81 to 89). |
| A3: enclosed Ink between legs and at the claw joint | A post pass repaints any Ink pixel that does not touch the outside of the silhouette in T1 and fills enclosed see-through gaps with T1. Enclosed Ink is 0 in every frame. |
| A3: flash-frame outline gaps | The new flash frames measure 0 non-Ink pixels on the silhouette edge. |
| A3, B4: detached bubble | Removed. |
| A3: idle claw pops 6 px in one frame | Claw lift spread over the loop: 0, 2, 3, 2 px, opening 0.15 to 0.35 with it. |
| B3: legs swap instead of stepping | Move rebuilt as a planted sidestep: two sets of three legs (near 1 and 3 with far 2, and the rest), each foot planted and sliding back for half the cycle then lifted 2 to 3 px and swung forward; the body lifts 1 px on the two passing frames. |
| B3: hurt is a stagger | Hurt is a flinch: 1 px back, 1 px squash, the stalks duck, the claw tucks in; height 27 to 29 (was 32 to 43). |
| A3, B3, shared: attack timing, sword smear | Attack 60/80/80/80. The smear is a closed pinch: two tapered arcs round the claw's finger hinge (upper finger long, lower short) converging on the claw tips, N8 edge on a T6 body. |
| A3: belly-up death | Death collapses onto its belly: the shell sinks 2 to 5 px, the legs splay flat (knees drop, feet spread), the claw drops open to the floor, the stalks fold and the eyes go out. No legs in the air. |

## bell_ringer

| Critic point | Fix applied |
|:-|:-|
| A1, B1: robe is T1/T2, the Act 2 floor colour | Robe and hood re-ramped: T4 mid (3.5:1 on T1 `#08181C`), T5 lit on the hood top and shoulders, T3 shadow at the hem and back, T2 only in the two skirt folds and the selective lines, T1 only inside the hood opening. Idle 0: T4 323 px, T3 167, T2 105 (was about 17,700 px of T1/T2 over the strip). T6 rim on the hood, shoulder, the whole back edge (rim_side raised to 70% of the height) and the arm. |
| A1: sash | Weed sash 2 px L2 with an L3 top row, its end hanging at the front. |
| A2, B1: squat boulder, Act 2 shape | Redrawn tall and narrow: a pointed hood whose wet tip sags back, narrow shoulders, a long S-curved back flaring to a hem that hangs in three dripping points. 35 x 48 to 50 px (was 44 x 45). |
| A2, B2: face and bell fuse, no visible hand | The face sits sunk in a T1 hood opening, pallid (N5 brow shadow under the hood lip, N6/N7 face, F3 eyes); the bell hangs mouth down from a grey N4/N5/N6 forearm and hand by its N2/N3 handle, low and forward at hip height, about 12 px below the face with the sleeve between. Bell: N6 body, N5 shadow, a T4 verdigris band and an N8 highlight run on the lip. |
| A3, B4: floating T5 pixel on row 79 | Removed; the drips are the hem's own points, which now reach the anchor row (bottom row 79 in every frame). |
| A3: attack waves clipped at column 95, right side only | The peal now rings overhead: the bell swings right, left, right, left with ring arcs on both sides of it (radius 6 to 14, C6 with an N8 outermost arc), clamped at least 1 px inside the canvas, with a 1 px gap to the figure and never closing a pocket against it. |
| A3: idle head jumps 5 px in one frame | Head and hood nod 0, 1, 1, 1 px with the shoulders breathing 0, 0, 1, 0 (the head's total travel is 2 px at the middle frame), the bell sways 3 degrees each way. |
| A3, B3: walk slides, hem never sways | Six-frame shuffle: the hem swings up to 2 px side to side (the drip points most), the body drops 1 px on the two contact frames, the bell swings a frame behind the body and the hood tip lags. |
| A3: hurt is idle | Hurt leans back 3 px (6 degrees) with the bell swinging forward the other way. |
| B4: death drops from 34 to 14 px | Death now jolts back (48), sags (41), kneels (31), then the empty habit heaps (13 to 16) with the hood point fallen forward and the bell rolling clear and rocking to a stop. |
| shared timing | Attack 70/70/80/80/80 (was 5 x 120). The ring's `active_s` is 0.6 s, longer than the 380 ms strip, so the runtime plays it at these times and holds the last frame. |

## Not fixed, or only partly

- keg_hound and bilge_crab move strips still change 600 to 790 px between some frames: the legs
  are redrawn each frame by the rig. The body, head and collar hold, which is what A asked for, but a
  frame-diff count will still look high.
- bell_ringer: the rising arm crosses the lower face in the windup and on the left-swing attack
  frames; the eyes stay visible. The pointed hood was asked for by both critics; it differs from the
  Hollow Cantor (bell held upright before it) by the bell hanging at arm's length and the sagging tip,
  but a reviewer should confirm the two never share a room.
- tallow_moth windup holds the wings up at 35 px high (the rest pose is 22 to 32). Idle is at 100 ms
  (A's request) rather than the bible's 150; B did not ask for this.
- keg_hound windup glint: the data point [18, -30] sits at the top of the reared upper jaw; it is on
  the weapon, but only because the head rears 3 px higher than a 27 px dog's rest pose.
- The bilge_crab shell is on T2 to T4 as asked, so its mid (T3) is about 2:1 on the Act 2 floor; the
  T6 rim, T4 lit dome and N7 barnacles carry the 3:1 read. If a critic wants more, the next step is a
  T4 mid as on the Bellringer.

## Data changes

None required. Optional, for the hitboxes to follow the smaller art (not applied, `data/enemies.json`
untouched):

- `keg_hound.body`: [40, 30] could become [44, 26] (the body behind the collar is now about 44 x 26;
  the glint [18, -30] can stay).
- `bilge_crab`, `tallow_moth`, `bell_ringer`: body and glint offsets still match the art.

## Critic round 2

Not run: this session has no Agent tool, so the two fresh Opus critics (A art director, B
player-facing readability) still need to be run on this folder, writing to
`critic-a12-r2-A.md` and `critic-a12-r2-B.md`.
