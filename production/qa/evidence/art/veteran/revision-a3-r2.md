# Act 3 veteran normals, revision round 2: Chip Stack and Loan Shark

Answers `critic-a3-r1-A.md` and `critic-a3-r1-B.md` (their rat_king sections are out of scope; the Rat King's files were not touched). Sources: `assets/art/_wip/acts23/enemies/chip_golem.py` and `loan_shark.py` (round 1 copies in `assets/art/_wip/veteran/_r1_backup/`), built with `cd assets/art/_wip/veteran && python3 build.py chip_golem loan_shark`. Measurements: `metrics-a3-r2.md` (from `assets/art/_wip/veteran/metrics_a3.py`). Evidence per enemy in `chip_golem/` and `loan_shark/`: contact sheets, 4x strips, GIFs, `check.md`, Act 3 composites.

Unchanged and re-checked: master palette plus Velvet only, alpha 0 and 255 only, 128 x 80 cell, anchor (64, 79), frame counts and `frame_ms` (idle 4 x 150, move 6 x 100, windup 60/100/100/300, attack 70/70/80/80, hurt 2 x 80, death 6 x 80 + 400), 2 Candle flash frames opening the windup, Ink outline.

## Cross-asset decisions

| Point | Decision |
|:-|:-|
| One smear colour (A cross note, A chip 6) | The shipped Act 3 cast is split: `debt_collector` uses Bone N7 with a Candle N8 leading edge, `croupiers_champion` (a boss) uses V5 with a V6 edge. Both normals now use the Debt Collector's N7 body and N8 edge, the non-boss Act 3 sibling and the nearest match to critic A's "Candle with a light edge". |
| Tell glint | Both use the rig's size-2 F3 glint (Candle centre, Ink ring) on a further Candle ring and outer Ink ring, so the F3 star reads on light Pewter and on the dark room alike. Centres measured on windup frame 4: Chip Stack (64, 15), Loan Shark (80, 21), each exactly anchor + `params.glint`. |
| Rim | Rendered as before, then a post pass strips V6 from any underside (figure above, nothing below) and from rear (left) facing edges that are not top-facing, and joins lone diagonal rim steps into 2 px runs. Underside V6 count is 0 on every frame of both sprites (round 1: 13 to 26 per frame). |
| 5.1 scale row (A note, B fit) | Not mine to write (art bible). Heights unchanged: Chip Stack 56 to 58 px idle, Loan Shark 56 to 57 px. A "heavy normal, 56 to 60 px, 128 x 80" row in 5.1 and the smear colour in 5.5 are still owed by the art director. |

## Chip Stack (`chip_golem`)

| Critic point | Fix |
|:-|:-|
| A1, B2: Spark F6 and Gold F5 on the fists and feet read as crit or elite | Fists are now Pewter chips (N5 to N7, lower ones N4 to N6) with Velvet V5 spots; foot chips are dark Pewter. F6 is gone from the sheet; F5 survives only as the highlight of the one gilt chip, the dealer's button on the head (129 px across 23 frames, 0.3%). |
| A2, B2: body on the Ember ramp | The red chips are Velvet V2 to V4 with Bone N7 notches. Ember is left only on the eyes and the glint (F3, 0.2%). Velvet carries 43% of the non-Ink pixels, Pewter 40%. |
| A3: banding, 1 px fist stripes, isolated pixels | Each torso stack is one part made of two merged chips with one top light, one mid and a shadow foot: four stacks instead of five striped chips. Fists are two broad chip faces each (6 px), not seven thin lines. Edge-on chips are rectangles with 1 px cut corners rather than capsules, which removes most stair-step outline. Notches are 2 px wide and spaced 8 to 10 px. Isolated pixels over the sheet: 3.1% (round 1: 5.7%); idle 3.2 to 3.5%. |
| A4: no form shadow; underside rim | The two lower stacks use darker, shadow-heavy variants (V2 to V4 with a wider V2 band, and N4 to N6); the rear arm and rear leg use a two-tone V2/V3 material; the head's occlusion darkens the top stack under the chin. Underside rim removed (see cross-asset). |
| A5, B4: generic slab, logs not a stack | Stacks step 1 px left and right on alternate rows and keep the forward hunch, so the edges wobble like a pile; the head leans 2 px towards the player. B's diamond inlay: the gilt button carries a V4 diamond with a V5 centre. |
| B1: glint camouflaged, face hidden in the windup | The head is drawn in front of the raised arms in all four windup frames, pushed 3 px further forward, so the visor and both F3 eyes stay visible (also through the Candle flash frames). The fists overhead are Pewter, and the glint sits on their top chip with its Candle and Ink rings. |
| B3: rim wraps the figure | V6 now only on top-facing edges and the upper front (camera-side) edges; V6 share 5.1% (round 1 8.3%, plus V5 5.1% now 1.3%). |
| A6, B6: idle is a two-pose toggle | The chips settle in sequence: frame 1 the head drops 1 px and the top chip slides 1 px, frame 2 the torso and fists follow, frame 3 the head lifts while the body stays down and the top chip slides back. Changed pixels per step 224, 1151, 224. |
| A6: pink smear | N7 smear with an N8 leading edge. |
| A7, B5: debris specks; rotated jaggy stacks; notches change material | Flying chips are 8 x 3 chips with an Ink outline (none smaller). In the death, stacks tip only at 0, 26.6 and 45 degrees (2:1 and 1:1 steps), there is no random spin, and every chip keeps its Bone or V5 notches from standing to heap. The heap is a stepped pile with the gilt button bouncing (frame 5) and landing on top (frame 6), so the last two frames differ (352 px). |
| B fit: attack reaches x 125 | The fists land at about x 110; dust and a landed debris chip reach x 114 to 120 (round 1: 125), leaving 7 px or more to the cell edge. |

Not changed: the 128 x 80 cell and 56 to 58 px height (needs the 5.1 row, see above).

## Loan Shark (`loan_shark`)

| Critic point | Fix |
|:-|:-|
| A1, B1: Moss suit, Lichen L3 a third of the figure | Suit moved to Velvet: jacket V2 to V4 with V5 on the shoulder tops and lapel, V6 rim. The only green left is a 2 x 3 banknote in the breast pocket (L3 42 px and L2 84 px across 23 frames, 0.4%). |
| A2: seven materials; mottled suit; lit patch on the back hip | Four materials: Velvet suit, Steel shark skin, Bone (shirt, collar, underjaw, teeth), iron (hook, chain, shoes, cash box). Gilt buttons and bone spats removed; the tie is 2 px of F2 with an F1 tip. The suit is one top-keyed material with no side shading; the rear arm and rear leg are a two-tone V2/V3 material and the front trousers sit a step darker than the jacket, so the back hip is no longer lit. Selective lines use the darkest tone of each material (V2, C2), which also cut isolated pixels. |
| B2, A4: ledger shares the Debt Collector's dominant trait | The ledger is gone. A small 9 x 6 iron cash box with an Ink coin slot is tucked under the rear arm behind the body; the silhouette is fin, snout and hook. In the death it drops (frame 2) and springs open on the floor (frames 4 to 6). |
| A3, B3: stiff walk and idle | Walk: contacts (frames 0 and 3) 1 px down with the head dipped, passing frames (1 and 4) 1 px up, the fin trails the bob by one frame and 1 px back, the hook arm and hook swing 3 to 4 px against the front leg. Changed pixels per walk frame 1000 to 1312. Idle: four distinct poses (breath, hook swings out, jaw works, fin lag); changed pixels 833, 223, 876 (round 1: 162, 912, 152). |
| B4: no lean into the 220 px lunge | Attack frames 1 and 2 lean the torso 18 to 20 degrees about the hips with a 6 px body shift, so head and shoulders sit 4 px or more ahead of the hips, and the back foot is up on its toe. |
| A3, A6: death f5 and f6 identical, f3 to f4 near-identical | Seven distinct frames: stiffen, knees, fall (cash box drops), impact (body 1 px high, fin upright, hook in hand), settle flat (box springs open), fin tips over onto his back, hook drops out of the hand and the jaw falls slack. Changes 1737, 1922, 2114, 410, 132, 267. |
| A5: single-pixel teeth; 2 px eye | Teeth are 2 x 2 Candle blocks with 1 px Ink gaps (lower teeth 2 x 1 Bone when the jaw opens); the eye is a 1 x 2 F3 under a C1 brow. |
| B5: L3 flecks on the trouser fronts, clusters under 2 px | Gone with the recolour; isolated pixels over the sheet 3.6% (round 1 5.0%). |
| B6: idle hook reads as a cane | The hook curl now opens outward, away from the body, under a 2 px link chain. |
| A6 technical | Duplicate death frame removed (see above). |
| A4: `ledger_jab` never uses the ledger | Not answered in the art: both moves share one attack strip, and the hook slash serves it. See "Data" below. |

## Unfixed or owed elsewhere

- Art bible 5.1 row for 56 to 60 px normals on a 128 x 80 cell, and the Act 3 smear colour in 5.5 (art director). The shipped cast itself is split between N7/N8 (Debt Collector) and V5/V6 (Croupier's Champion).
- Loan Shark: the cash box is iron grey and small; at 1x it reads as a dark block behind the hip rather than a recognisable box. It is set dressing by design (B asked for the trait to be demoted).
- No re-critique: this session had no Agent tool, so the round 2 Opus critics were not run.

## Data

- `data/enemies.json` loan_shark `ledger_jab`: the art no longer carries a ledger. Renaming the move (for example `hook_jab`) or leaving the id as an internal name is a design call; no change was made.
- No other data change needed: `params.glint` is matched exactly on both sprites, and `body` boxes ([44, 60], [34, 56]) still fit the art.
