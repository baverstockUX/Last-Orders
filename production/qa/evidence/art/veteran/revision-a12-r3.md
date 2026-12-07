# Revision a12 round 3: keg_hound, tallow_moth, bilge_crab, bell_ringer

Answers `critic-a12-r2-A.md` and `critic-a12-r2-B.md`. Sources:
`assets/art/_wip/veteran_a12/{keg_hound,tallow_moth,bilge_crab,bell_ringer}.py` and `a12util.py`
(new: `tpl()`, `rotate_tpl()`, `stamp()` for hand-placed pixel templates; `finish()` now fills
enclosed gaps with Candle on flash frames). The shared rig (`../acts23/pix.py`, `enemies/rig.py`)
is unchanged. Rebuilt with `python3 build_a12.py <id>`; every strip, sprite.json, 4x strip, GIF,
contact sheet, glint check, `context_act*_1x/3x.png` and `check.md` in each `<id>/` folder is
regenerated. `data/enemies.json` is untouched.

Approach change for this round: the parts both critics named as unreadable at 1x (the hound's head
and collar, the crab's claw and eyes) are now hand-placed pixel templates stamped onto the rig
render, so the Ink outline still wraps them but every pixel is chosen. Tilts are column shears or
lossless 90 degree turns, never resampled rotations.

## Checks (measured on the shipped strips)

| Check | keg_hound | tallow_moth | bilge_crab | bell_ringer |
|:-|:-|:-|:-|:-|
| Off-palette / semi-alpha px | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| Ramps used | master + M | master only (no M pixels now) | master + T | master + T |
| Windup glint centre | N8 on (66, 17) = anchor + [18, -30] | N8 on (32, 23) = anchor + [0, -24] | N8 on (68, 49) = anchor + [20, -30] | N8 on (60, 29) = anchor + [12, -50] |
| Canvas edge contact | none except feet on row 47 | none | none except feet on row 79 | none except row 79 |
| Bottom row | 47 every frame except move 2 and 3 (gallop flight, airborne by design) | live frames 41 to 46 | 79 every frame | **79 every frame** (was 78 in 13 frames) |
| Idle size (w x h) | 50 x 28 | 31 to 36 x 25 to 33 | 59 x 29 | 35 x 49 |
| Idle px changed per step | 320, 309, 309 (was 16 to 29) | 502, 584, 629 | 176, 159, 200 | 174, 143, 498 |
| Move px changed per step | 810, 908, 755, 862, 736 | 448, 558, 472, 528, 410 | 753, 745, 764, 768, 756 (was 237 to 789) | 557, 211, 618, 592, 192 (was 92 and 97 at the duplicates) |
| Gold F5 | 1 px a frame (tap specular) | flame only | none | none |
| Timings | unchanged (bible values from round 2) | unchanged | unchanged | unchanged |

## keg_hound

| Critic point | Fix applied |
|:-|:-|
| A C1/C10, B 2/10: collar reads as a gold bone in the mouth, Gold F5 block | The cask hoop and long spout are gone. The collar is a 2 px band hand-placed square to the neck from 1 px above the nape to 1 px below the throat: W5 lit face and W4 over the top three quarters, W2 underside, a W1 line either side so it separates from the fur. A 3 x 4 tap (3 x 2 barrel, 2 px nozzle turned down, 2 px handle up) hangs off the throat end, forward and down, with a W1 line round it; Gold F5 is 1 px (its specular). Ale drips from the nozzle in idle. The hoop stays on in death and the tap rolls clear. |
| A C2: head has no readable features | New hand-placed head: W4 skull top plane, W3 sides, W2 under the jaw line, a 4 px W1 brow shelf, the F3 eye 1 px lower in an N2 socket, a W2 drop ear with a W1 fold behind the skull, N7 rim on the skull top, black mask on the muzzle with an N5/N4 top plane and an Ink nose. |
| A C9(a), B 9: idle is a still | Breathing cycle: the chest and back rise 1 px over frames 1 and 2 while the paws stay planted, the head bobs a frame behind, the jowl drops as it pants (jaw template shut to pant), the stub tail ticks 2 px of silhouette, ale drips. 300 to 320 px change per step, in the shipped range. |
| B 9: gallop legs barely reach | Gather, push, full extension (forelegs right out in front, hind legs right out behind, the body stretched 2 px, 61 px wide), flight (legs tucked, body up 2 px), front landing, rear swing. |
| A C9(d): forelegs merge at extension | Near and far forepaws are 5 to 7 drawing units apart at every extension, so background shows between them. |
| A C9(c), B 9: jaw-open bite | Open-jaw template: a 3 px F1 gap with one N7 fang down and one up. Used in attack 0, hurt 0, death 0 and the windup (sheared up). |
| A C9(b), B 9: bite smear invisible | Attack 1 carries a crescent about 18 px tall swept from above the nose down past the lower jaw, 2 px thick at its widest, N8 with N7 on the trailing 30 percent. |
| A C6/C5, B 5/6: patchy haunch, broken rim | Body, neck and skull rimmed along every up-facing edge, so the N7 runs nape to tail. The rig's 1 px merge pass and the template head remove most specks. Not repainted plane by plane; see "not fixed". |
| B: hoop bands or a cask on the back | Not added: the collar and tap carry the keg cue; a strapped cask would add a second bright mass. |

## tallow_moth

| Critic point | Fix applied |
|:-|:-|
| A C2, B 2: reads as a pig with a grey slab | Forewing redrawn as a broad triangle about 22 px from root to apex, about 12 px across at the tornus, with a scalloped outer margin (4 notches). Hindwing is a smaller rounded lobe tucked behind and below. The wax runs that read as pig legs are gone (one 2 px drip at the tail point remains), and the abdomen tapers to a point instead of a barrel. |
| A C2: one wing marking | A 2 x 2 eye-spot (W2 with an N7 glint pixel) two thirds of the way out, a W3 vein from root toward the apex, and a W2 soot margin round the outer edge. |
| A C2, B 9: down-stroke below the body, mid-stroke frame | Idle beats up, mid (down-stroke), down (the wing drops below the body line, 45 px bottom), mid with the wing half folded on the up-stroke, so the four frames are four different wing shapes. Move uses six (up, two down-strokes, down, two up-strokes). |
| B 1/10, A C6: wings are grey stone | Wings on tallow browns: W5 lit top plane, W4 mid, W3 underside, N7 rim on the leading edge; the far pair W2/W3/W4. No N5/N6 on the wings. |
| B 7, A C5/C6: body too bright, steals Straw, noisy specks | Body base one step down: N7 lit, W5 mid and shadow, W4 lines. W6 Straw removed from the moth entirely. N8 only as a 2 x 2 specular on the thorax top, a 1 x 3 wax run on the abdomen, and the flame. |
| B 2: 1 px dark antennae vanish | Antennae are Bone (N6/N7), 2 px at the root tapering, outlined. |
| A C9, B 9: wax drop is a box | Teardrop template: 1 px F3 point on top, round N8 core shaded W5, F3 rim (art bible 4.3). It hangs from the tail in the held windup and falls in attack 0 and 1 with a 2 px W5 trail; the body dips 1 px on the release frame. |
| A C4, B 4: doubled steps on the wing edge | The leading edge is a new polygon with a gentle curve. Not hand-cleaned pixel by pixel. |

## bilge_crab

| Critic point | Fix applied |
|:-|:-|
| A C2: claw reads as a snout | Hand-placed claw: swollen palm, hinged upper finger 1 px thicker than the fixed lower one, a pincer gap that opens to the front (N1 lines on the fingers with background between them toward the tips), N7 tips, and a wrist joint (T4 knuckle, T2 band, N3 joint line) where it meets the arm. Open and shut versions; turned 90 degrees (lossless, relit) for the raised windup and guard poses. |
| A C2: eyes sit in a dark box | Two 1 px Pewter stalks 5 px apart (so no pocket fills between them), each topped with a 2 x 2 eyeball (N7 lit, F3 pupil forward), Ink-outlined against the room. |
| A C2/C9, B 8/2: four stump legs, a table | Six thin jointed legs (2 px), each knee rising above the carapace line, three per side. |
| A C7, B 1/6/7: teal does every job, sinks into the room | Legs and claw on cold Pewter (near legs N4/N5/N6, far legs N2/N3/N4, claw N4 to N7). Shell moved to T2/T4/T5 with T5 across the top and T6 rim; T1 only on the belly plate and lines. |
| B 9, A C9: walk hitches, near-duplicate frames | Each leg steps on its own phase (a wave front to back, the far side half a step behind), lifting 2 px, so every frame moves a different leg: 745 to 768 px per step, no step under 740. |
| A C9: pinch smear is a 1 px bracket | Attack 1 carries a crescent about 20 px tall, 2 px at its widest, N8 with T6 on the trailing end, in front of the claw tips. |
| A C10, B 10: bilge cue | A rusted iron nail (N6 head, N5 shank, W3/W2 rust) sticks up out of the shell beside the barnacles and weed. |
| B: widen and lower the shell 2 to 4 px | Not done: the shell is the same size; the thinner legs make the figure 59 px wide at rest. |
| A, B: shell rush tuck pose | Not added (optional in A). Attack 3 holds the claw up and shut as a guard. |

## bell_ringer

| Critic point | Fix applied |
|:-|:-|
| A C3: feet float 1 px in 13 frames | Every frame is settled onto row 79 after rendering (the glint is written after the settle, so it stays exactly on anchor + [12, -50]). Measured: bottom row 79 in all 27 frames. |
| A C8/C9/C5: head vanishes in windup 2-3 and attack 0-3 | The bell arm for the tell and the peal rises from the far shoulder behind the hood, and the head drops 2 to 3 px into a hunch so the arm shows between hood and bell. Hood point, face, F3 eyes and pallid skin are visible in every windup and attack frame; no eye pixel is on a sleeve. |
| A C6, B 6: flat T4 robe, rail folds | Top-lit robe: T5 band on the shoulders, T4 to the rope belt, T3 below it, a T2 pinch under the belt, three folds that start 1 px under the belt and widen to about 3 px at the hem (T2 with a T4 lit edge), T2 hem pockets between the drip points. A T3 brim shadow across the top of the face. |
| A C8: stands bolt upright | 3 px forward stoop at the hood, tapering to 0 at the knees. |
| B 10, B 9: nothing is wet | Idle and move run a 4-step drip off the front hem corner (bead, stretch, fall, splash of 2 T6 pixels on the floor row) and a second drip off the bell lip half a cycle behind. A weed strand hangs from the bell handle. The face is a drowned pallor (N5, N6, C5 lit). |
| A C9, B 9: move glides, duplicate frames | Hem sway on a phase that never repeats a value, the back drip point lifts 1 px on frame 1 and the front one on frame 4, body drop on the contacts, the bell swinging a frame behind. Smallest step now 192 px (was 92). |
| B 7: lighten hood and shoulders | T5 on the hood top and shoulders; the darkest robe tones sit at the hem. The cloth stays teal (not N5 grey) to keep it apart from the thrall. |
| Attack | Ring arcs kept; arc scraps under 4 px are now removed. |

## Not fixed, or only partly

- keg_hound: move frames still change 740 to 910 px a step (the legs are redrawn). Move 2 and 3 end
  on rows 45 and 43: the gallop's flight frames, airborne by design. The haunch is still shaded by
  the rig's per-part top light, not hand-painted plane by plane. The collar ring on the reared neck
  (windup) lies across the neck as a short horizontal band.
- tallow_moth: no M ramp pixels remain (master palette only, which is a subset of master + M). The
  held windup frame is 40 px tall with the drop hanging under the tail. The wing edge steps come from
  the polygon, not a hand pass.
- bilge_crab: shell not widened or lowered; no shell_rush tuck pose.
- bell_ringer: measure.py reports 3 or 4 "enclosed" Ink pixels on row 79 in some frames. These are
  the outline under the hem points on the floor row, which have no transparent neighbour inside the
  canvas. They are outline, not interior lines.
- All four: the round 2 notes on hitbox sizes still apply (`keg_hound.body` [40, 30] could become
  [44, 26]); `data/enemies.json` is unchanged.

## Critic round 3

Not run in this session. Two fresh critics should judge this folder and write
`critic-a12-r3-A.md` and `critic-a12-r3-B.md`.
