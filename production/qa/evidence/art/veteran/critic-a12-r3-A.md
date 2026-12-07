# Critic A, round 3: Act 1 and Act 2 veteran enemies

Judged on my own from the art bible (§3, §4, §5.1, §5.5, §8.2, Appendix A), the GDD's
veterans-and-classes rule 1, `data/enemies.json`, the shipped strips in `assets/art/sprites/`
and the evidence contact sheets and context composites. I did not read check.md, revision,
selfreview, metrics or other critic files. My scripts are in `/tmp/critic_a1r3/`: `metrics.py`
measures palette, canvas, alpha, height, outline-edge and isolated pixels, and `zoom.py`
renders frames with nearest-neighbour scaling.

Automated facts for all four: every pixel is in the palette, with the master 32 plus one
accent ramp at most (keg_hound M, bilge_crab T, bell_ringer T, tallow_moth master only).
Alpha is binary (0 and 255). The strip sizes match `cell × frames`. Bottoms sit on the anchor
row, except where the moth flies. Every windup adds up to its data telegraph (400, 800, 500
and 800 ms), and each opens with 2 Candle flash frames and ends on an F3 glint.

## Scores

| # | Criterion | keg_hound | tallow_moth | bilge_crab | bell_ringer |
|:-|:-|:-:|:-:|:-:|:-:|
| 1 | Palette discipline | 8 | 7 | 8 | 8 |
| 2 | Silhouette and readability | 8 | 6 | 8 | 7 |
| 3 | Scale, grid, technical | 8 | 8 | 8 | 8 |
| 4 | Outline and line quality | 7 | 7 | 8 | 8 |
| 5 | Pixel cleanliness | 7 | 6 | 7 | 8 |
| 6 | Light, form, material | 7 | 7 | 7 | 7 |
| 7 | Value in context | 8 | 7 | 8 | 8 |
| 8 | Style and set consistency | 7 | 7 | 8 | 7 |
| 9 | Animation | 8 | 7 | 7 | 8 |
| 10 | Originality and world fit | 7 | 8 | 7 | 7 |
| | **Overall (mean)** | **7.5** | **7.0** | **7.6** | **7.6** |
| | **Verdict** | Return | Return | Return | Return |

None of the four reaches the 8.0 ship bar. No criterion is below 6, but tallow_moth sits
exactly at 6 on two (silhouette and cleanliness).

## Remaining fixes

### keg_hound (7.5)
- **The keg and spigot don't read.** The GDD's hook is "a cellar mastiff with a brass spigot
  collar". At 1x the collar is a 2 to 3 px gold fleck and there is no keg at all, so this reads
  as a generic brown mastiff. Make the spigot a clear brass cluster of at least 3×4 px with an
  F5/W5 highlight that sticks out past the neck outline. Consider barrel hoops or staves on the
  chest or back so the name earns its place (criteria 2 and 10).
- **The body is broken into plates.** W1 interior lines cut the torso and legs into
  plank-like segments, so it reads as carved wood, not muscle. Merge them into 2 or 3 big
  masses (shoulder, ribcage, haunch) with one shadow band underneath each, to match the
  simpler shapes of cellar_grunt (criteria 4, 6 and 8).
- **Noise.** The idle has 68 isolated pixels against cellar_grunt's 30. Clean the speckle on
  the flanks and legs (criterion 5).
- **The muzzle is a flat N3/N4 block that reads as a muzzle cage.** Give it a top-lit plane
  and a nose cluster (criterion 6).
- **Keep:** the windup rear-up with the open F1 maw and the gallop stretch frame. The
  spigot popping off in the death is a good story beat.

### tallow_moth (7.0)
- **The material is wrong for the name.** "A moth of candle wax" is painted mostly in
  W3/W4 oak and leather browns, plus a lot of Honey W5, the hero's scarf colour. Shift the
  wings and body to wax tones (N7 Bone and N8 for highlights, W5/W6 only in the warm drips,
  a W3/W4 shadow). Then it reads as tallow, not wood, and stops crowding the hero's warm
  identity (criteria 1 and 10).
- **The silhouette is weak.** At 1x it is a brown triangle with two horn-like antennae, and
  it reads as a bird or goat as much as a moth. Give it one clear wing shape, a broad
  forewing with a scalloped edge held up and back, kept the same across frames. Make the
  antennae feathery or curved, not straight spikes. Make the candle flame bigger (it is
  2 to 3 px now) so it becomes the dominant trait (criterion 2).
- **The flap cycle morphs instead of beating.** Across the idle and move frames the wing
  changes shape, not just angle (h 33→25→27→27, w 31→36). Draw the wing once and rotate or
  fold it through up, mid and down (criterion 9).
- **Cleanliness.** There are single N8 specks on the wing faces and ragged wing-edge
  interiors (53 isolated pixels in the idle against choir_wisp's 12) (criterion 5).
- **Death.** The final frames are a straight-edged flat slab, which reads as a plank, not a
  melted puddle. Round the ends, let it pool, and keep the wick stub (criterion 9). The
  melt idea itself is good (criterion 10 kept at 8).

### bilge_crab (7.6)
- **"Armoured" is undersold.** The carapace is two flat teal bands with almost no
  curvature, and the legs are thin 1 to 2 px pewter sticks that read as a spider. Thicken
  the legs to 2 to 3 px with jointed segments. Give the shell a domed top light (T6 crown,
  T4 mid, T2 underside band) and a heavier lip over the legs (criteria 2 and 6).
- **The idle is nearly static.** The height is locked at 29 in all 4 frames and only the
  claw tip changes. Add a 1 px body bob and a claw open and close (criterion 9). The walk's
  leg shuffle is small for 6 frames; get alternating leg pairs to lift clearly.
- **Cleanliness.** There is a stray 1 px W3 brown speck on the carapace, and the leg
  clusters are thin and broken where they overlap (criterion 5).
- **World fit.** Only the moss patch says "bilge". Add a barnacle cluster, a rope scrap or a
  rust stain to tell its story (criterion 10).
- **Keep:** the windup claw raise with its glint, the attack smear, and the value pop
  against the Cistern.

### bell_ringer (7.6)
- **"Drowned" doesn't read.** It is a dry, saturated monochrome teal monk. Drowned_thrall
  sells drowning with grey waterlogged skin and drips. Bring grey-blue N5/N6 or C-ramp skin
  into the face and hands, add 1 to 2 water drips off the hem and the bell, and dull the
  robe so it is not one plastic T3/T4 mass (criteria 6, 8 and 10).
- **The pose breaks the enemy shape rule.** It stands upright, while §3 asks enemies for a
  hunched, forward-leaning, asymmetric shape. The tall hood also echoes the Mould Caster
  hood and Sister Ysolde's "tall hood" trait. Stoop the shoulders forward and let the bell
  hang lower, so the bell, not the hood, is the dominant trait (criterion 2).
- **Robe banding.** The parallel vertical pleat lines on the hem read as banding. Break
  them into 2 or 3 uneven folds (criterion 6).
- **Attack VFX colour.** The ring arcs baked into attack frames 3 and 4 are Candle
  only, but §4.3 wants enemy hazards rimmed in F3. Either add an F3 edge or leave the
  arcs to the runtime ring VFX (criterion 1).
- **Walk.** There is only a hem shuffle. Add a 1 px bob and a bell sway that lags behind
  the body (criterion 9).
- **Keep:** the windup bell lift with its glint, the swing with the bell overhead, and the
  collapse to robe and bell.
