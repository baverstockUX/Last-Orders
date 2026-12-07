# Critic A, round 2: Act 1 and Act 2 veteran enemies

Critic A (pixel-art art director). I judged on my own and did not read check.md, revision, selfreview, metrics or any other critic file.
Inputs: `design/art/art-bible.md` (sections 4, 5.1, 5.3 to 5.5, 8.2, Appendix A), `design/gdd/veterans-and-classes.md` rule 1,
`data/enemies.json`, `src/gameplay/enemies/visuals/enemy_visual.gd` `play()`, the source strips in `assets/art/sprites/<id>/`,
the evidence in `production/qa/evidence/art/veteran/<id>/`, and the shipped siblings (cellar_grunt, rat_swarm, cellar_archer,
mould_caster, drowned_thrall, choir_wisp, eel_lurker). My own scripts and zooms are in `/tmp/critic_a1r2/`.

## Automated observations (my scripts)

| Asset | Palette | Alpha | Canvas / anchor | Idle bbox (h x w) | Accent ramp | Colours |
|:-|:-|:-|:-|:-|:-|:-|
| keg_hound | 0 off-palette | binary | 96x48, feet on row 47 in every frame | 27 x 52 | M | 19 |
| tallow_moth | 0 off-palette | binary | 64x48 flyer | 23 to 32 x 31 to 34 | M | 18 |
| bilge_crab | 0 off-palette | binary | 96x80, feet on row 79 in every frame | 29-30 x 63 | T | 21 |
| bell_ringer | 0 off-palette | binary | 96x80, **feet on row 78 in idle f0/f1/f3, all windup, all attack, hurt, death f0; row 79 in move** | 48-49 x 35-36 | T | 19 |

Timing: every windup fits its shortest telegraph without speed-up (hound 400 ms vs bite 0.4 s, moth 800 vs 0.8, crab 500 vs 0.5,
bellringer 800 vs 0.8). The hound, moth and crab attacks run about 2.1 to 2.5x faster at runtime (active_s 0.10 to 0.14 s).
The shipped grunt and thrall get the same speed-up, so I score this as matching the set. One effect: a 2 to 3 px smear on those
attacks stays on screen for about 2 rendered frames, so the smear has to be large to register.

Idle motion (pixels changed per frame step): keg_hound **16 to 29**, cellar_grunt 101 to 347, drowned_thrall 378 to 818,
bilge_crab 195 to 314, bell_ringer 173 to 469. The hound's idle is effectively a still.

## Scores

| # | Criterion | keg_hound | tallow_moth | bilge_crab | bell_ringer |
|:-|:-|:-:|:-:|:-:|:-:|
| 1 | Palette discipline | 7 | 8 | 8 | 8 |
| 2 | Silhouette and readability | 7 | 6 | 7 | 8 |
| 3 | Scale, grid and technical fit | 8 | 8 | 8 | 7 |
| 4 | Outline and line quality | 8 | 7 | 8 | 8 |
| 5 | Pixel cleanliness | 7 | 7 | 8 | 7 |
| 6 | Light, form and material | 7 | 7 | 8 | 7 |
| 7 | Value hierarchy in context | 8 | 8 | 7 | 8 |
| 8 | Style and set consistency | 7 | 7 | 8 | 7 |
| 9 | Animation | 6 | 7 | 7 | 7 |
| 10 | Originality and world fit | 7 | 8 | 7 | 8 |
| | **Overall** | **7.2** | **7.3** | **7.6** | **7.5** |
| | **Verdict** | Return | Return | Return | Return |

No criterion is below 6, but none of the four reaches the 8.0 ship bar. The bellringer and the crab are close; each needs one
focused pass. The hound and the moth each have one identity problem (the collar, the wings) that holds back several criteria.

## keg_hound (7.2): fixes for criteria under 8

- **C1 / C10: the brass collar is Gold F5/F6 (35 F5 px in idle f0, x 55 to 70, y 26 to 37).** In 4.3, F5 means elite rim and crit.
  A large block of it on a normal enemy competes with the elite language. At 1x it also reads as a **yellow bone held in the
  mouth**, not a spigot collar. Repaint the collar with W5 Honey as the lit face, W4 as the mid tone and W2 for the underside. Keep
  F5 for at most a 2 px specular on the spigot tap. Turn the slab into a ring around the neck: a 2 px band that follows the neck
  curve from the nape (about x 58, y 24) down to the throat. Hang a 3x4 px spigot (tap body plus a 2 px handle) off the throat,
  pointing forward-down so it shows in silhouette. That is the only "keg" in a Keg Hound, so it must read.
- **C2: head.** The muzzle is a Soot/Wine block, and the only F3 eye (2 px at 68-69, 25) sits on its top edge, so the head has no
  readable features at 1x. Give the skull a W3/W4 lit top plane and a 1 px W1 brow shelf. Move the eye down 1 px into a dark
  socket. Add a 2x3 px ear flap (W2 with an N7 rim pixel) behind the skull so the head separates from the collar mass.
- **C6: haunch and shoulder.** These break into many small W2/W3/W4 patches with no consistent top-light plan. Use one rule: W4 on
  the top plane of each mass, W3 for the sides, W2/W1 for undersides and the far legs. Merge the 1 to 2 px W4 specks in the haunch
  into 2 px or larger clusters, or delete them.
- **C5:** clear the single-pixel W4/W5 specks inside the haunch and foreleg in idle and move.
- **C9: animation.**
  - (a) The idle is near-static (16 to 29 px changed per step). Add a 1 px chest/back rise on frames 2-3, a 1 px head bob and a tail
    tick. The tail should change by 2 px of silhouette.
  - (b) The bite smear in attack f1 is a 2 px white bracket at the mouth. At 2.5x runtime speed it is invisible. Draw a proper
    crescent of at least 10 px from the nose down to the jaw, 2 px thick at its widest, N8 with N7 tail pixels, as the grunt and
    thrall smears do.
  - (c) The open-jaw frame should show a gap of at least 3 px between the jaws, with an F1 mouth interior.
  - (d) In move f2 and f5 the foreleg overlaps the collar block and the legs merge. Keep a gap of at least 1 px of background
    between the near and far forelegs at full extension.

## tallow_moth (7.3): fixes for criteria under 8

- **C2 (the main issue): the wings read as a grey sack or rock on the back.** In the act-1 context at 1x it reads as a
  hamster or pig carrying a pack. A moth must show wing span. In idle, move and windup, draw the forewing as a broad triangle
  that projects up and back, at least 18 px from root to tip, with a scalloped trailing edge (1-2-1 step notches). Show the
  hindwing as a smaller rounded lobe below it. Add one wing marking, such as a 2x2 W5 "wax drip" eye-spot or an N7 vein line, so
  the shape reads as a wing and not a slab. In the down-stroke frame (idle f2, 23 px tall), the wing should drop below the body
  line at least once so the flap cycle reads in silhouette.
- **C4:** the wing edges are long straight runs with uneven 1-3-1 jogs. Re-step the leading edge as an even 3-2-1 curve.
- **C5 / C6:** the body has scattered single N7/N8 pixels on the W5 belly, which read as noise rather than wax sheen. Group them
  into one 2x2 specular on the top of the thorax and one wax-run highlight (a vertical 1x3) on the abdomen. The wing uses only
  N4/N5/N6 grey with an M1/M2 underside and has no internal form. Give it a lit top-facing plane (N6), a mid plane (N5) and an
  M2 underside, and keep the N7 rim on the leading edge only.
- **C8:** the wing problem makes it the one figure in the Act 1 lineup whose type you cannot name at 1x. The grunt, rat, archer
  and caster all can be named.
- **C9:** the wax drop in attack f0-f1 is a hollow 4x5 px F3 rectangle (x 21-24, y 40-44). It reads as a box. Make it a teardrop:
  a 2 px round W6/N8 core, a 1 px point on top and an F3 rim, per 4.3 "projectile = F3 rim around a core". Add 1 px of body dip
  on the release frame.

## bilge_crab (7.6): fixes for criteria under 8

- **C2: in idle and move the claw reads as a head or fish mouth** (a long horizontal lozenge with teeth-like N7 tips). Readers
  take it for a snout, and the real eyestalks (dark block with F3) look like a second creature riding on the back. Give the claw a
  clear pincer gap: a 2 px background notch between the dactyl and the propodus, with the upper finger 1 px thicker. Add a visible
  2 px wrist joint where the claw meets the arm. Raise the eyestalks onto two 1 px wide stalks with an N1 outline, and stop them
  sitting in a dark box.
- **C2 / C9: the legs are four thick stumps that move like a quadruped's.** The walk changes very little silhouette (move f2 and
  f5 change only about 240 to 270 px). Draw 3 visible walking legs per side as thin jointed lines (2 px thick, a knee bend above
  the carapace line at about y 66), and alternate them in the walk so the tips lift by 2 px. Even if it walks forward, the legs
  should scuttle.
- **C7:** the lower body and legs are T1/T2 against the near-black Act 2 floor, so the underside sinks and the crab floats as a
  carapace. Lift the near-side legs to T3 with a T4 top pixel, and keep T1 only for the far legs.
- **C9:** the pinch smear (attack f1) is a 1 px bracket. Make a 2 px crescent of at least 8 px. The shell_rush charge reuses the
  move cycle. A 2-frame tuck (claws folded over the face, body 2 px lower) would sell the 1.0 s charge, but that is optional.
- **C10:** the barnacles and moss work. To push it, add one cistern detail, such as a 3 px rusted bolt or a chain link wedged in
  the shell.

## bell_ringer (7.5): fixes for criteria under 8

- **C3: the feet float 1 px.** Idle f0/f1/f3, all 4 windup frames, all 5 attack frames, both hurt frames and death f0 end on row
  78. Move ends on row 79 (the anchor). Every idle-to-move switch pops the figure by 1 px. Shift those frames down 1 px.
- **C8 / C9 / C5: the head vanishes in windup f2-f3 and attack f0-f3.** When the bell arm rises, the hood loses its peak, the
  face and grey skin disappear, and the 2 px F3 eye (at 54-55, 41) is painted onto the raised sleeve. It reads as a red mark on
  the arm, and the figure looks headless for the whole 0.8 s tell and the 0.6 s peal. Keep the hood silhouette (its peak about 3
  px above the shoulder line) and the face opening on every frame. Route the raised arm from the far shoulder, or in front of the
  chest below the chin, so it does not cross the face. Then move the eye pixels back into the hood opening.
- **C6:** the robe is one large flat T4 field (7,793 T4 px across the sheet). Its only form comes from 4 straight vertical
  darkest-tone fold lines that read as rails. Shade it from the top key: T5 on the shoulder and hood top plane, T4 as the mid
  tone, T3 below the rope belt, and T2 in the hem pockets between folds. Break the fold lines into tapering 2-to-1 px folds that
  start under the belt and widen toward the hem, not full-length rails. Give the hood a T3 shadow under its brim over the face.
- **C8:** 5.3 asks for a hunched, forward lean. This figure stands bolt upright, unlike the thrall beside it. Tilt the hood and
  upper body forward by 2 to 3 px at the head. Drowned acolytes should stoop.
- **C9:** the move cycle (move f1 and f4 change only about 95 px) glides with no hem lift. Add a 1 px hem lift and a 1 px bell
  swing that lags the body by one frame, which gives follow-through. The attack's sound arcs are good and should stay.

## Calibration note

I compared each sprite with the shipped sibling that shares its frame. The shipped cast (grunt, thrall, wisp, eel) passes
because each shows its identity in silhouette at 1x: club, hunch with a dragging arm, wisp flame, rearing eel. The new sprites
meet the technical and palette bar of that set. Where they fall short is identity: the collar reads as a bone, the wings as a
sack, the claw as a snout, and the bellringer loses its head. Each of those is one targeted repaint, not a redraw.
