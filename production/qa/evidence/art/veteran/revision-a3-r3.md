# Act 3 veteran normals, revision round 3: Chip Stack and Loan Shark

Answers `critic-a3-r2-A.md` and `critic-a3-r2-B.md`. Sources: `assets/art/_wip/acts23/enemies/chip_golem.py` and `loan_shark.py` (round 2 copies in `assets/art/_wip/veteran/_r2_backup/`), built with `cd assets/art/_wip/veteran && python3 build.py chip_golem loan_shark`. Measurements: `metrics-a3-r3.md`. Evidence per enemy in `chip_golem/` and `loan_shark/` (contact sheets, 4x strips, GIFs, `check.md`, Act 3 composites at 1x, 3x and tight 3x), all regenerated. The shared rig (`pix.py`, `rig.py`, `common.py`), the other enemies and rat_king were not touched.

Unchanged and re-checked: master palette plus Velvet only (0 off-palette pixels on every frame), alpha 0 and 255 only, 128 x 80 cell, anchor (64, 79), frame counts and `frame_ms` (idle 4 x 150, move 6 x 100, windup 60/100/100/300, attack 70/70/80/80, hurt 2 x 80, death 6 x 80 + 400), 2 Candle flash frames opening the windup, Ink outline, underside V6 count 0 on every frame. Windup glint centres on frame 4: Chip Stack (64, 15), Loan Shark (80, 21), each exactly anchor + `params.glint`.

## Chip Stack (`chip_golem`)

The figure was redrawn from scratch. It is now built from flat horizontal chips placed on whole pixels (a small chip painter inside the module), not from rotated tone-mapped bands.

| Critic point | Fix |
|:-|:-|
| A1, B1 (agreed): reads as bricks; staggered bands; mortar-like spots | Every chip is a 3 px disc seen edge-on: lit top row, full-width mid row, dark underside. The top end corners are clipped, so the chip reads as a disc and the outline steps in 1 px at every seam. Edge spots are 2 x 1 inserts on the mid row at the same offsets on every chip of a column, so they line up up the stack (they follow the lean, 1 px per few chips). No staggered band widths. |
| A1, B1: stack of stacks, chip faces | The torso is three columns of different widths (11, 12, 12 px) whose bases sit 1 px apart, so their seams never line up across columns. A column touching a column in front takes its own dark line tone, so the columns read as separate stacks. The rear and middle columns end in a flat chip face (an ellipse two rows deep with an inner ring); the fists end in faces too; the head ends in the gilt button. |
| B2: notch the contour per chip | Done by the clipped corners above: the outline steps once per chip on every column, leg and fist. |
| A2, B2, B fit (agreed): upright symmetric rectangle; ape silhouette; too wide | Short rear column, tall middle column (the hump), front column with the head pushed forward of it: a hunched, stepped, asymmetric profile. The whole stack leans 3 px forward as a 1 px stair-step. Idle width 54 px (round 2: 67), under the Debt Collector in mass in the composite. |
| A2: front fist one chip taller | Front fist 3 chips, rear fist 2. |
| A3, B7 (agreed): the arm is a tube of another material; arms drag | Arms are chains of 5 x 4 chip segments, lit from the top with dark undersides, drawn bottom first so each segment sits on the one below. The fists hang at thigh height (bottom row about y 63 in idle; floor 78): no floor drag, nothing echoing the Thrall. |
| A3: darken the lower rows | Lower chips use the darker variants (V3/V2/V1 and N6/N5/N4); legs and hip are dark Pewter and dark Velvet; the top chips are the lightest. |
| A4, B1 (agreed): velvet on velvet; no gold | One Gold denomination chip (F5 top, W5, W4 underside, Candle spots) in the hump, one Steel chip (C4, C3, C2) in the rear stack, the gilt dealer's button on the head. Pewter chips carry about 40% of the figure, so the stack separates from the V2 to V4 curtains in the composites. F3 stays on the eyes and the glint only. |
| B3: Act 3 diamond, faceted cap | A Steel diamond facet (C6, C5, C4, C3 lozenge, 4 px wide) cut into the gilt button's edge. |
| A5: attack frame 1 goes flat | Attack frame 1 is now the apex: the hoisted fist stack 3 px forward of the windup pose and tipping forward (each chip 1 px ahead of the one below). Frame 2 is the down-smear and impact, frame 3 the chips jumping, frame 4 the recovery. The windup now lifts a 4-chip fist stack clear of the hump, with the arms visible under it and the head still in front. |
| B5: noisy tilted bands | There are no rotated bands left: leaning stacks, the slam and the toppling tower are all flat chips offset by whole pixels, so every diagonal is a clean 1 px stair-step and the edge spots stay 2 px clusters. |
| B6: hurt too close to idle | Hurt frame 1: stack leans back, head knocked back 4 px, the top chips of three columns jolted 1 to 3 px off-axis (the hump's top chip lifts 1 px), both fists lifted 5 to 6 px. Frame 2 half way back. |
| A (what works): the death | Kept in spirit: recoil, sway past balance, the tower shears forward and spills chip by chip, loose chips fly, the chips settle into a pile (rows overlapping by one pixel row), the gilt button bounces (frame 6) and lands on top (frame 7). |
| A6, B4: no 5.1 row | Not mine to write (art bible). The redraw also brings the idle height to 53 to 54 px (round 2: 56 to 58), 1 to 2 px over the grunt row's 52; see Unfixed. |

Observations: isolated pixels 4.8% of opaque pixels over the sheet (round 2: 3.1%). In idle frame 0, 35 of 104 isolated pixels are Ink corners of the per-chip outline steps the critics asked for; most of the rest are single selective-line pixels where a chip edge meets the column in front, and the inner-ring pixels of the chip faces. The shipped normals sit at 5.8% to 6.3% on the same measure.

## Loan Shark (`loan_shark`)

| Critic point | Fix |
|:-|:-|
| B1, A5: suit sinks into the curtains; flat suit | The jacket moved one value step up from the curtains: V4 body, V5 shoulder tops, V3 lower jacket, V6 rim along the top edge. Trousers stay a step darker (V2 to V4, V1 selective line under the hem), so they read as a separate cloth; rear arm and leg darker again. In the composites the suit now separates from both the V2/V3 curtains and the dark wainscot. |
| A2: no dapper | A V2 lapel line from the collar to the waist; a white N7 shirt-front wedge, 6 px at the collar narrowing to a point at the waist line, with a 1 px Velvet tie (the F2 tie is gone, B3); two 1 px Gold F5 buttons below the wedge; a 1 px F5 cufflink on the front cuff. |
| B2, A6 (agreed): the hook vanishes; not a chain; umbrella handle | The hook is now 2 px thick in light grey (N5 to N7) with an N8 highlight on the outside of the curve, a pointed barb turned up like a gaff, and an eye at the top. The chain is a bead chain like the Debt Collector's: 2 x 2 links every 3 px, alternating light and dark, with 1 px Ink breaks. The hook is carried 2 px further forward in the walk so it keeps its own gap from the front leg. |
| A1, B3 (agreed): green pocket | A white folded pocket square: an N7 row with one N8 peak. No Lichen on the sheet. |
| A2, A3: ledger; back-arm stub reads as a pipe | The grey cash box is replaced by a small ledger (8 x 6, W2 to W4 cover, N7 page edge, one F5 clasp pixel) tucked under the rear arm. It is smaller than the Debt Collector's chained ledger and sits behind the hip, so his read stays fin, snout and hook. In the death the ledger drops (frame 3) and falls open on the floor (frames 5 to 7). |
| A4: gill noise | Two deliberate 1 x 3 C2 gill slits behind the eye; the scattered collar ticks are gone (also on the lying frames). |
| A7: no follow-through | In the walk the hook follows where the hand was a frame earlier and tilts back while the hand moves forward, so the hook trails the stride by 1 to 2 px. Death frames 4 to 7 were already distinct in round 2 (fin tips over, hook drops); unchanged. |
| A8, B4: 5.1 row | Not mine (art bible); height unchanged at 56 to 57 px. |

Observations: isolated pixels 4.0% over the sheet (round 2: 3.6%); the new 1 px details (buttons, cufflink, gill slits, pocket peak) make up the difference.

## Unfixed or owed elsewhere

- Art bible 5.1: a "heavy normal" row for the 128 x 80 cell (Chip Stack now 53 to 54 px, Loan Shark 56 to 57 px) is still owed by the art director. The Chip Stack could reach the grunt row's 52 px by dropping one chip from the leg stacks, but that would move it further from its `body` box.
- `data/enemies.json` chip_golem `body` is [44, 60]; the redrawn art is 54 px wide and 53 to 54 px tall in idle. Shrinking the hitbox height is a design call; no data change made.
- Chip Stack: in the windup the hoisted stack and the hump are both grey and velvet chips, so at 1x the raised fists read as a taller stack rather than two separate fists. This is deliberate (the critics praised "a whole chip stack hoisted overhead"), but the hoisted stack is now 4 chips, not 5, to clear the hump.
- Chip Stack: the mid-spill death frame (frame 4) has overlapping chips in flight; it is an 80 ms motion frame.
- No re-critique was run in this session.
