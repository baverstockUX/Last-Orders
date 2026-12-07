# Critic A, round 1: veteran enemies (keg_hound, tallow_moth, bilge_crab, bell_ringer)

Judged against art-bible 3, 4.1 to 4.6, 5.1, 5.3 to 5.5, 8.2 and Appendix A, the GDD rule 1 roles,
`data/enemies.json` timings, and the shipped siblings (cellar_grunt, rat_swarm, cellar_archer;
drowned_thrall, choir_wisp, eel_lurker). Sources: the shipped strips in `assets/art/sprites/<id>/`
(measured with my own scripts in `/tmp/critic_a1/`), the 4x strips, contact sheets and context
composites in this folder. I did not read check.md, self-reviews or other critics.

Automated facts I measured (all four): every pixel on the master 32 plus one accent ramp (Keg
Hound M, Tallow Moth M, Bilge Crab T, Bellringer T); alpha strictly 0 or 255; strip widths equal
cell x frames; rim colour on the top edge correct per act (N7 Act 1, T6 Act 2).

## Score table

| # | Criterion | Keg Hound | Tallow Moth | Bilge Crab | Drowned Bellringer |
|:-|:-|:-:|:-:|:-:|:-:|
| 1 | Palette discipline | 7 | 6 | 6 | 7 |
| 2 | Silhouette and readability | 6 | 7 | 8 | 6 |
| 3 | Scale, grid and technical | 7 | 6 | 7 | 6 |
| 4 | Outline and line quality | 7 | 7 | 7 | 7 |
| 5 | Pixel cleanliness | 6 | 6 | 7 | 6 |
| 6 | Light, form and material | 6 | 6 | 7 | 6 |
| 7 | Value in context | 6 | 8 | 7 | 5 |
| 8 | Set consistency | 6 | 7 | 7 | 6 |
| 9 | Animation | 5 | 6 | 6 | 6 |
| 10 | Originality and world fit | 6 | 7 | 7 | 7 |
| | **Overall** | **6.2** | **6.6** | **6.9** | **6.2** |
| | **Verdict** | Return | Return | Return | Return |

None reaches 8.0. Keg Hound (animation 5) and Bellringer (value 5) also breach the "no criterion
below 6" rule.

---

## Keg Hound (Act 1, fast melee rusher, "cellar mastiff with a brass spigot collar")

What works: unmistakably a dog at 1x; the Bone N7 rim runs the full back; F3 2 px eye; the
windup (head rears, jaw opens, glint on the muzzle) reads as a bite coming; total tell 400 ms
matches `bite.telegraph_s`.

What holds it down:
- **The named trait is missing.** The collar is an iron band (N3 Umbra to N5 Ash) and the spigot
  a small W5/W6 blob under the throat that reads at 1x as a raised paw. Nothing says "keg".
  Section 3 needs one oversized feature; this dog has none.
- **Muddy body and legs.** W1 Char and W2 Dark oak make up about 13,700 of the hound's non-flash
  pixels; against the Act 1 wall (N2 Soot / N3 Umbra) W2 is 1.36:1 and W1 1.03:1. Only the rim
  separates it. Fore and hind legs merge into one dark mass in idle and move frames 0, 4, 5.
- **Boiling.** Idle steps repaint 356 to 507 of 1,259 pixels per frame (the grunt repaints 101 to
  347 of 652 with a bigger pose change); the moss crosses (M3/M4) jump position every idle frame.
  Move frame 0 to 1 repaints 1,232 of 1,246 pixels: the run is redrawn, not animated.
- **Attack is 4 x 30 ms.** 120 ms total is under the 60 to 80 ms per-frame baseline and the
  siblings' 70/70/80/80; frames 0 and 2 will barely be seen. The frame 1 smear is a detached
  N7/N8 crescent like a sword slash, not a bite.
- **Death** ends on its back with four stick legs straight up and the body flattened to a 10 px
  plank: cartoon "dead bug", off-tone beside the grunt's slump, and the volume drops by half.
- Canvas 112 x 56 is not a 5.1 canvas (grunt 96 x 80; small foes up to 128 x 48). Acceptable if
  tech-art signs it off, but say so.

Fixes to reach 8:
1. **Make the keg collar the silhouette trait.** Replace the iron band with a 4 to 5 px tall
   brass hoop in W4 Tan / W5 Honey / F5 Gold highlight (brass, not iron), with a 3 x 3 spigot
   (W5 body, F5 top pixel, W2 underside) that sticks 2 to 3 px *outside* the throat line so it
   breaks the Ink outline in every frame. Optionally give the barrel chest two W2 stave lines and
   an N5 Ash hoop to sell "keg".
2. **Lift the body value and separate the legs.** Move the body mid from W2 to W3 Oak, keep W2
   for the shadow side and W1 only under the belly and on the far legs; give the far fore and hind
   legs a W1 fill and the near legs W3/W4 so near and far read as two planes. Target body mid at
   2:1 or better on N3. Remove the single-pixel moss crosses; keep two fixed 2 x 2 or 3 x 2 M3
   patches with an M4 top pixel, locked to the same anatomy each frame.
3. **Re-animate idle, run and attack.** Idle: hold the body and move only the ribcage 1 px and the
   tail 1 to 2 px (target under 150 changed pixels per step). Run: rebuild from one keyframe with
   a proper gallop (gather, extension), body silhouette constant. Attack: retime to 60/80/80/80
   (or 50/70 if the 0.12 s active window must hold, and push the extra into recovery) and
   replace the crescent with a jaw-shaped smear: two N7 arcs tracing the upper and lower jaw in
   frame 1. Death: end in a side-on slump with legs folded under (W1 legs tucked), no stick legs.

## Tallow Moth (Act 1, flying ranged, "a moth of candle wax")

What works: a strong idea (wick burning on the back, wax drip released from the abdomen, death
that melts to a puddle); pops in context (brightest enemy on screen after the flame); projectile
uses an F3 rim round a pale core per 4.3; windup grows the flame and adds the glint over 800 ms,
a clear tell.

What holds it down:
- **It is not wax.** The body is W3 Oak / W4 Tan / W5 Honey (a wooden grub) and the wings are
  M3/M4 Cellar Mould green (a leaf). Tallow is cream: Bone, Candle, Straw. Nothing on the body
  says candle except the wick.
- **Scale.** Wings-up frames are 42 px tall on an 80 x 64 canvas: near the hero's 48 px, well
  over the small-foe band (10 to 24 px) and a non-5.1 canvas. Frames regularly draw 6 px below
  the anchor row (idle 2 to row 53; death 3 to row 61).
- **Clipped.** Windup frames 2 and 3 touch row 0: the wing tip is cut by the canvas.
- **Dirt.** Windup flash frame 1 has an isolated Ink pixel at (36, 29) inside the Candle fill.
  Death frame 2 has two detached 2 x 2 N4 Dusk clusters at (41, 14) and (37, 18), frame 3 a
  detached N3 cluster at (39, 11): unoutlined, and invisible on the N3/N4 wall.
- Wings are faceted polygons with flat M3/M4 planes (no M2 underside, M5 used as a hard band);
  they read as folded paper. Idle is a 600 ms wing beat at 150 ms per frame, sluggish for a moth.
  Attack is 30/40/30 ms; the drip is visible for two frames. Death wings shrink frame by frame
  (volume drift) rather than drooping.

Fixes to reach 8:
1. **Repaint the material as tallow.** Body: N7 Bone mid, N8 Candle top highlight, W5 Honey for
   the warm underside, W4 Tan as the darkest body tone (no W3); drips of N8 running down the
   abdomen in 2 px runs. Wings: switch from M3/M4 to a dusty mould-grey (N5 Ash body, N6 Pewter
   light, M2 shadow edge, M4 eye spot) so the wax body is the brightest material and the M ramp is
   an accent, not the whole wing.
2. **Fix scale and canvas.** Bring wings-up height to 28 to 32 px, keep every frame inside the
   canvas with 1 px clearance (redraw windup 2 and 3 wing tips at row 1 or lower), and either
   move to a 64 x 48 cell with the anchor at the body centre (as wisps are centred, 5.1) or keep
   the body inside the anchor row in every frame.
3. **Clean and retime.** Delete the Ink pixel at (36, 29) in windup frame 1; replace the death
   smoke with 2 x 3 outlined N6 Pewter puffs or remove them. Idle beat at 100 ms per frame;
   attack 60/80/80; in death, droop the wings down and flatten them into the puddle instead of
   scaling them down.

## Bilge Crab (Act 2, armoured melee, high poise)

What works: the best of the four. The oversized claw is the dominant trait at 1x and 50%, the
raised open claw is an excellent windup silhouette, the T6 rim and N7 barnacle caps read well on
the Cistern floor, and the shell is clean.

What holds it down:
- **No enemy eyes.** F3 Ember red appears only in the windup glint (12 px, windup frame 3); every
  other frame has zero F3. 5.3 requires 1 to 2 px emissive F3 eyes or core on every enemy.
- **Hero colours.** Shell mid and light are C3 Steel and C4 Damp, the Newcomer's tunic pair; T
  is used only for the rim (T4/T5 under 15 px total). In the composite the crab and the hero's
  tunic are the same blue.
- **Interior Ink.** 22 to 41 fully enclosed Ink pixels per frame, mostly between overlapping legs
  and at the claw joint (8.2: interior lines use the local darkest tone, never Ink). Flash frames
  have 12 Candle pixels on the outer edge (outline gaps), windup 2 and 3 have 6 C1 and 6 N2 edge
  pixels.
- A detached unoutlined 2 x 2 T5/T4 "bubble" at (78, 26), (79, 22), (79, 18) in idle 0 to 2.
- Idle frame 2 lifts the claw 6 px and widens by 3 px in a single 150 ms frame: a pop, not a
  breath. Attack is 30/40/40/30 ms and the frame 1 smear is a sword-like crescent, not a pinch.
  Death flips to legs-up, the same comic pose as the Keg Hound.

Fixes to reach 8:
1. **Add F3 eyes on the stalks in every frame:** 1 x 2 F3 Ember red on each stalk tip with an
   N1 base, emissive per 4.6 rule 6. This alone moves palette and set consistency.
2. **Move the shell onto the Drowned Teal ramp.** Shell T3 mid, T4 light, T2 shadow, C1/T1 deep
   under-shell, T6 rim; keep C4 Damp only as the wet specular on the claw. This separates it
   from the hero and from the hero's C3 tunic and ties it to the eel and wisp.
3. **Clean lines and animation.** Replace enclosed Ink between legs and at the claw joint with
   C1 Deep / T1; close the flash-frame outline gaps with N1. Outline the bubble or delete it.
   Spread the idle claw lift over frames 1 to 3 (2 px, 3 px, 2 px). Retime attack to 60/80/80/80
   and make the smear a closed pinch shape (two converging T6 arcs at the claw tips). Death:
   collapse onto its belly with legs splayed flat and claw dropped, not belly-up.

## Drowned Bellringer (Act 2, ranged controller, `peal` ring)

What works: correct T ramp and T6 rim, F3 2 px eyes in every live frame, grey drowned flesh that
matches the Drowned Thrall, and a strong tell: bell lifted overhead with the glint, 800 ms, the
clearest windup of the four. Fits the Cistern's choir and mourning theme.

What holds it down:
- **Value.** The robe is T1 `#08181C` and T2 `#0F3036` (about 17,700 pixels), which are the exact
  colours of the Act 2 floor and wall in the composite. The body vanishes; only the T6 rim and
  the bell survive. Fails 4.5 (3:1 against the background directly behind).
- **Shape language.** A squat 44 x 45 boulder of stacked robe blocks. Act 2 is tall arches, long
  verticals, S-curves, and the thrall beside it is all long lines. The bell at rest sits beside
  the robe like a separate prop with no visible hand; at 1x it reads as a cone or weight.
- **Technical.** A single T5 pixel floats on row 79 at x 36 or 52 in almost every frame (a 1 px
  cluster below the 2 px minimum and detached from the body). The sound-wave arcs in attack
  frames 1 and 3 touch column 95, the canvas edge, so they are clipped.
- **Animation.** Head jumps 5 px up and 4 px back in idle frame 2 (eye from (61, 47) to
  (57, 42)) for one 150 ms frame. Move steps 1 to 2 and 4 to 5 change only 119 and 128 pixels:
  the robe hem never sways, so it slides. The attack draws waves to the right only, which
  contradicts an all-round `ring` attack. Hurt is almost identical to idle.

Fixes to reach 8:
1. **Lift the robe off the background.** Re-ramp the robe to T3 `#175058` mid, T4 `#23787A`
   light on the shoulders and hood top, T2 only in fold shadows and under the arm, T1 only at the
   hem; keep N5/N6 flesh. Target body mid at 3:1 on `#08181C`. Make the L2 moss sash 2 px with an
   L3 top pixel so it stays a deliberate band.
2. **Redraw the silhouette tall and drowned.** Stretch to 48 to 50 px with a pointed hood (a
   tall arch, 6 to 8 px above the head), a narrow, sagging robe that drips in 2 to 3 px points at
   the hem, and a visible N5 forearm and hand holding the bell by its handle in every frame.
   Remove the floating T5 pixel or make it a 2 px drip attached to the hem.
3. **Fix the motion.** Spread the idle head bob across all four frames (0, 1, 2, 1 px). Add a 2
   px hem sway alternating left and right through the 6 move frames. Pull the attack waves at
   least 1 px inside the canvas, and draw them symmetrically (arcs on both sides of the bell) so
   the sprite agrees with a ring attack; give hurt a 2 to 3 px lean back with the bell swinging
   the other way.
