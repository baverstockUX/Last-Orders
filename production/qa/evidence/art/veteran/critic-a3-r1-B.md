# Critic B, round 1: Chip Stack, Loan Shark, Rat King (dismounted)

Reviewer stance: player-facing. How each sprite reads in play at 1x and 3x, against its room, beside the 48 px Newcomer and the shipped cast (Debt Collector and Croupier's Champion for Act 3, Cellar Warden for the Act 1 boss slot).

Inputs used: `design/art/art-bible.md` (3, 4.1 to 4.6, 5.1, 5.3 to 5.5, 8.2, Appendix A), `design/gdd/veterans-and-classes.md` rule 1, `design/gdd/enemies.md` (Rat King), `data/enemies.json`, the strips in `assets/art/sprites/<id>/`, and the contact sheets, strips and Act composites in `production/qa/evidence/art/veteran/<id>/`. My own measurements (palette, bounding boxes, outline colours, frame deltas) were taken from the source PNGs. No check, self-review or other critic files were read.

Ship bar: 8.0 overall from every critic, no criterion below 6.

## Scores

| # | Criterion | Chip Stack (`chip_golem`) | Loan Shark (`loan_shark`) | Rat King (`rat_king`, dismounted) |
|:-|:-|:-:|:-:|:-:|
| 1 | Palette discipline | 6 | 5.5 | 7.5 |
| 2 | Silhouette and readability | 7 | 8 | 8.5 |
| 3 | Scale, grid and technical fit | 7 | 7.5 | 8 |
| 4 | Outline and line quality | 7 | 7.5 | 8 |
| 5 | Pixel cleanliness | 6.5 | 6.5 | 7.5 |
| 6 | Light, form and material | 6 | 6 | 7.5 |
| 7 | Value hierarchy in context | 7 | 7.5 | 7 |
| 8 | Style and set consistency | 6 | 5.5 | 7.5 |
| 9 | Animation | 7 | 6 | 7 |
| 10 | Originality and world fit | 7.5 | 7 | 8 |
| | **Overall (mean)** | **6.7** | **6.7** | **7.65** |
| | **Verdict** | Return to clean-up | Return to clean-up | Return to clean-up (closest) |

No criterion is below the 6 floor except Loan Shark 1 and 8 (5.5), which block it on their own.

What passes everywhere: binary alpha, all pixels on the master palette plus at most one accent ramp (Chip Stack and Loan Shark: Velvet; Rat King: Cellar Mould), naming per 8.4, frame counts and `frame_ms` matching the 5.5 enemy and boss baselines, a 2-frame Candle flash opening every windup, and an Ink N1 outer outline (100% of edge pixels on the two normals, 96% on the Rat King, the rest being his whiskers).

---

## Chip Stack (`chip_golem`), 6.7

**How it plays.** At 1x in the Act 3 composite it is the loudest thing on screen, louder than the Debt Collector elite beside it. The eye goes straight to the two orange and gold fist stacks, not to the head or the eyes. At 3x the casino chip idea lands (grey and red chips with edge spots, gold fist stacks). At 1x the torso reads as stacked logs or bricks rather than a stack of chips, because every stack is laid horizontally as a long sausage. The windup (fists hauled overhead, silhouette narrows from 71 to 45 px and grows from 59 to 71 px tall) is the best thing about it: a player will see that coming.

**Problems, by evidence.**
- Glint camouflage (criterion 9, 7). The windup frame 3 glint (F3 with a Candle centre) is painted onto the raised fist, which is itself F1, F2 and F4 red chips. The tell colour sits on its own colour family and almost vanishes at 1x. The head and both eyes are also hidden behind the raised fist on windup frames 2 and 3, so the face, the other place a player looks for intent, is gone at the exact moment it matters.
- Semantic colour clash (criterion 1, 6). The body is mostly the Ember ramp (F1 10.8%, F2 12.5%, F4 8.6%), the family the bible reserves for hostile tells and hazards. The fists use Gold F5 and Spark F6 in volume; F5 is the elite semantic (4.3). On a normal enemy, gold blocks at the extremities look like an elite rim pulse.
- Rim wraps the whole figure (criterion 6, 6). The V6 rim runs along undersides too: below the arms, under each torso stack, around the bottom of the fists. That is a pink halo, close to pillow shading, not a top and outer-edge rim per 4.6.3. Chips are flat bands with no top-key change between the upper and lower stacks.
- Set drift (criterion 8, 6). The shipped Act 3 cast is muted Velvet with Ink (Debt Collector: V3 and V4 make up 31% of its pixels). Chip Stack is candy red, orange and pink. It also has no Act 3 shape language (sharp triangles, diamonds, symmetry): it is all rounded rectangles.
- Death frames (criteria 4 and 5). Frames 2 to 4 rotate whole stacks about 30 degrees and the edges step irregularly (2,1,3,1 runs), which reads as jaggies. The airborne chips are 2 px wide sticks with a single yellow core pixel. In the final heap (frames 5 and 6) the chip edge spots switch from F2 to Bone N7, so the chips change material as they land. 9.2% of death-strip pixels are isolated single colours, against 3.2% for the Debt Collector.
- Fit (criterion 3, 7). There is no 5.1 row; at 59 px tall and up to 79 px wide on a 128 x 80 canvas it is above the grunt band (52 px maximum) and a normal enemy that is bulkier than the elite. Attack frame 3 reaches x = 125, 3 px from the canvas edge.

**Fixes to reach 8.**
1. **Make the tell readable.** On windup frames 2 and 3, keep the head and its two F3 eye pixels visible below the raised fist: drop the fist 4 px and push the head 2 px forward. Move the glint to the top outer corner of the fist and put it on a 3 x 3 Candle N8 and Ink N1 backing, so the F3 star sits on light, not on red. Recolour the top chip of the raised fist from F2 to Pewter N6 so the glint has neutral ground.
2. **Take the body off the Ember ramp.** Recolour the red chips to Velvet V3 and V4 with V2 shadow, and keep F2 only for the edge spots on grey chips. Recolour the fist stacks from F4, F5 and F6 to grey N6 and N7 chips with V5 spots, so no gold reads as an elite. The result sits with the Debt Collector and keeps red for the eyes and glint.
3. **Rebuild the rim.** Keep V6 only on the top edge of each stack, the top of the head, the outer (camera-side) shoulder and the top of each fist. Replace the V6 on undersides and the lower-left edges with the stack's own darkest tone (V2 or N4). Give the top three stacks a lighter top row (N7 on the grey, V5 on the coloured) and the bottom two a darker one, so the top key reads.
4. **Make it a stack, not logs.** Break the two longest torso stacks into two shorter, slightly offset columns each (a 1 to 2 px step at the join), and stagger one stack 2 px out of line, like a pile about to topple. Add one Act 3 accent: a diamond-cut V5 and V6 inlay (4 x 4 diamond) on the head chip, centred above the visor.
5. **Clean the death.** Do not rotate full stacks with a transform; redraw frames 2 to 4 with stacks at 0, 22.5 or 45 degrees using clean 2:1 and 1:1 steps. Airborne chips should be 4 x 2 ellipses (outline, one mid, one light), not sticks. Keep F2 edge spots in the final heap.
6. **Idle life.** The idle is a two-pose 1 px bob (frames 1 and 3 almost identical to 0 and 2). Give the top chip on the head a 1 px wobble on frames 1 and 3 and let the fists settle 1 px lower than the body on the down beat.

---

## Loan Shark (`loan_shark`), 6.7

**How it plays.** The best instant read of the two Act 3 normals: dorsal fin, shark head, a book and a hook, all legible at 1x in the Act 3 composite. The windup is good: the hook swings up overhead, silhouette grows from 57 to 68 px, and the F3 glint with a Candle centre sits on the hook tip against dark background, exactly where the player looks. The problem is colour and family: it does not look like it lives in the Vault.

**Problems, by evidence.**
- Off-act palette (criteria 1 and 8, 5.5 each). The suit is the Moss ramp (L1 17.1%, L2 15.6%, L3 3.8%): a third of the sprite is the colour the bible reserves for healing, success and poison (4.3). The Velvet ramp is used only as V6 rim; no V1 to V5 anywhere. Beside the Debt Collector and the Champion it reads as an Act 1 or 2 enemy that wandered upstairs. The money-green suit is a fair idea, but it cannot be the master moss ramp at a third of the figure.
- Dominant trait clash (criterion 8). The Debt Collector's dominant trait (Section 3) is the chained ledger. Loan Shark carries a large ledger at the same height on its back, and both spawn in Act 3 rooms. Section 3 says two characters who may share a room must never share a dominant trait. The shark head carries the Loan Shark, so the ledger should be demoted.
- Stiff walk (criterion 9, 6). Across the 6 move frames only the legs change; head, fin, torso, ledger and hook arm are pixel-identical apart from a 1 px shift on 4 of 6 frames. At 140 px/s this slides like a paper doll. The idle is a two-pose bob. The attack swings the hook with a Bone smear, but the data has `ledger_jab` with a 220 px lunge, and the body never leans into it.
- Suit rendering (criteria 5 and 6, 6.5 and 6). The suit shading is blotchy L1 and L2 islands with no clear top key: the shoulders are not lighter than the trousers, and there are 1 px L3 flecks on the trouser fronts. The hook hanging in idle reads as a walking-cane handle at 1x.
- Fit (criterion 3, 7.5). 57 px tall, above the 52 px grunt band, with no 5.1 row. Clean otherwise.

**Fixes to reach 8.**
1. **Put the suit in the Vault.** Recolour the suit to Velvet: jacket and trousers V2 (shadow), V3 (mid), V4 (light), V5 (highlight on lapel and shoulder tops), keeping V6 as the rim. If a money colour is wanted, limit it to a 2 x 3 px banknote poking from the breast pocket in L2 and L3, no more than 1% of pixels. Shark head stays Steel C3 and C4; that blue against Velvet keeps the instant read.
2. **Stop sharing the Debt Collector's trait.** Shrink the ledger to about 8 x 6 px and tuck it under the far arm (behind the body), or swap it for a 6 x 6 cash box. The silhouette should then be fin, head and hook only.
3. **Make the walk move the whole body.** Add a 1 to 2 px vertical bob on the contact frames (frames 0 and 3 down, 1 and 4 up), tilt the head 1 px forward on the down beat, swing the hook arm 2 to 3 px opposite the front leg, and let the fin lag the body by 1 frame. Keep feet planted on row 79.
4. **Lean into the lunge.** On attack frames 1 and 2, push the torso and head 3 to 4 px forward of the hips and bring the back foot up onto its toe, so the 220 px lunge reads in the pose.
5. **Shade the suit from the top.** Shoulders and lapels one tone lighter than the chest, trousers one tone darker than the jacket, and remove the single L3 (or, after recolour, V5) flecks on the trouser fronts. Minimum cluster 2 px.
6. **Clarify the idle hook.** Turn the hook point outward and add a 2 px Pewter N6 chain link above it, so it reads as a hook on a chain rather than a cane.

---

## The Rat King, dismounted (`rat_king`), 7.65

**How it plays.** A proper boss read at 1x: crown, ermine collar, wine cape, long tail, snout and sceptre, 129 px tall against a 128 px spec, about 2.7 times the Newcomer. In the Act 1 composite he sits well beside the Cellar Warden in rendering and in Mould rim colour. The death, with the crown popping off and rolling clear, is a lovely story beat. He is the closest of the three to shipping; the gaps are tell clarity, his mid-grey body against the cellar brick, and one artefact a player will notice.

**Problems, by evidence.**
- Glint competes with the crown jewel (criteria 1 and 9). The `glint` sits at the crown (`[20, -120]`), and the crown already carries a permanent F3 jewel (with F2) at that spot in every frame. The windup glint is an F3 star on top of an F3 jewel, so the change between "idle" and "about to strike" is small at 1x.
- One windup for five attacks (criterion 9, 7). Tail Lash, Crown Toss, Rat Tide, Plague Cough and Summon all start from the same sceptre-raise. `enemies.md` names the Plague Cough tell as "cheeks swell, green glow" and Section 5.5 asks for every boss special to have its own tell of at least 500 ms. There is no cheek-swell pose in the set. If that tell is meant to come from runtime VFX, it needs to be said in the spec; as delivered, the sprite does not carry it.
- Walk with no weight (criterion 9). In phase 2 he moves at 220 px/s, the fastest thing in Act 1, but the move strip is a shuffle: legs are hidden under the cape, the front edge (snout) stays on column 243 in all 6 frames and the body does not rise and fall. Only the tail and cape hem change.
- Body value in the room (criterion 7, 7). The grey fur is N4 to N6, the same band as the Act 1 brick and arches behind him. At 1x the belly and arms melt into the wall; he reads mainly through the cape, the crown and the rim.
- Tail tip artefact (criterion 5, 7.5). The tail ends in a splayed three-prong tip (about 10 x 8 px at the left of every frame) that reads as a small hand. On a rat it looks like an AI artefact. The ear is W2 and W3 behind a W-and-F5 crown and merges with it into one brown and gold blob.
- Rim (criterion 6, 7.5). The M6 rim is 1 px; 4.6.3 asks bosses for 2 px on head and shoulders. The Cellar Warden is also 1 px, so this is consistent with the shipped boss, but both are under the bible. The belly has a soft stepped gradient (N7 to N6 to N5 in long, even bands) that drifts towards banding.
- Feet (criterion 3, 8). Feet stand on row 222, with only 8 pixels on row 223 (the anchor row). That is a 1 px float, matching the Warden. The brown plank feet with Pewter toe tips read as shoes or skis at 1x.

**Fixes to reach 8.**
1. **Separate glint from jewel.** Recolour the crown's permanent jewel from F3 to Arcane A2 with A3 light (or to F5 gold), so F3 appears at the crown only when the windup glint fires. Back the glint with a 1 px Candle N8 cross, as on the Loan Shark.
2. **Add a Plague Cough tell pose.** A 4-frame windup variant (at least 500 ms in total): cheeks swell 3 to 4 px either side of the muzzle, the head tips back 2 px, and a 2 x 2 L3 glow appears at the mouth (shape-backed by the swollen cheeks, so it is not colour alone). If one-pose-for-all is intentional, give at least Crown Toss its own frame with the crown lifted off the head into the raised hand.
3. **Lift the body off the wall.** Raise the lit side of the fur by one step (N5 to N6, N6 to N7 on the chest, belly and front arm) and make the rim 2 px M6 and M5 on head, ear and shoulders per 4.6.3. That gives the grey fur its 3:1 against N3 and N4 brick.
4. **Give the walk weight.** Add a 2 px body drop on the two contact frames, push the snout 2 to 3 px forward on the passing frames, and show a foot tip or toe under the cape hem on alternate frames.
5. **Fix the tail tip and ear.** Taper the last 10 px of the tail to a 1 px point (no fork), keeping the W3 to W4 segment rings. Recolour the ear to N5 with a W4 inner (pink-ish skin) so it separates from the crown, and outline the crown base 1 px in Ink.
6. **Plant the feet.** Drop both feet 1 px so their soles sit on row 223, and change the toe tips from Pewter N6 to W4 so they read as rat toes, not shoe caps. Break the belly bands into 2 to 3 px clusters of irregular length.

---

## Summary for the art lead

- **Rat King** is nearest to the bar; fixes 1, 3 and 5 alone should lift criteria 5, 7 and 9 and take him to about 8.
- **Loan Shark** has the best read but must move into the Velvet palette and drop the ledger trait it shares with the Debt Collector before anything else matters. It is blocked by two criteria below 6.
- **Chip Stack** needs its tell rescued (glint and face hidden in the windup) and its body moved off the Ember and Gold semantics; it is currently brighter and more elite-looking than the elite.
