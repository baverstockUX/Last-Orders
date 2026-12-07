# Critic B, round 2: Act 1 and Act 2 veteran enemies

**Critic:** B. Player-facing read: 1x and 3x in the room, next to the hero and the shipped cast.
**Date:** 2026-12-07
**Assets:** keg_hound, tallow_moth (Act 1); bilge_crab, bell_ringer "Drowned Bellringer" (Act 2)
**Inputs:** art bible 4.1 to 4.6, 5.1, 5.3 to 5.5, 8.2 and Appendix A; GDD veterans-and-classes rule 1; `data/enemies.json`;
evidence in `production/qa/evidence/art/veteran/<id>/` (contact sheets, strips, context_1x and 3x); source strips in `assets/art/sprites/<id>/`;
shipped siblings cellar_grunt, rat_swarm, cellar_archer, mould_caster, drowned_thrall, choir_wisp and eel_lurker.

## My own measurements (on the source PNGs)

| Check | keg_hound | tallow_moth | bilge_crab | bell_ringer |
|:-|:-|:-|:-|:-|
| Palette (master 32 + 1 ramp) | pass (master + M) | pass (master + M) | pass (master + T) | pass (master + T) |
| Alpha | binary | binary | binary | binary |
| Visible size (h x w) | 27 x 52 | 22 to 32 x 31 to 34 | 30 x 63 | 49 x 35 |
| Windup total vs telegraph_s | 400 ms = 0.4 s | 800 ms = 0.8 s | 500 ms = 0.5 s | 800 ms = 0.8 s |
| Idle: pixels changed per frame step / pixels in the figure | **16 to 29 / 895 (about 2%)** | 307 to 465 / 550 | 195 to 314 / 1059 | 173 to 469 / 1120 |
| Most-used colour | W3 Oak | N1 Ink, then N8 Candle | T1 (5169 px), with T2 to T4 close behind | **T4, 7793 px (about 30% of the opaque pixels)** |

For comparison, shipped idles change about 15% to 60% of their pixels from frame to frame: grunt 101 to 347 of 652, rat 527 to 739 of 872, thrall 378 to 818 of 1427.
Every new asset passes the technical checks. What holds them back is how they read in play, not hygiene.

## Score table

| # | Criterion | keg_hound | tallow_moth | bilge_crab | bell_ringer |
|:-|:-|:-:|:-:|:-:|:-:|
| 1 | Palette discipline | 8 | 7 | 7 | 8 |
| 2 | Silhouette and readability | 7 | 6 | 8 | 9 |
| 3 | Scale, grid and technical fit | 8 | 8 | 8 | 8 |
| 4 | Outline and line quality | 8 | 7 | 8 | 8 |
| 5 | Pixel cleanliness | 7 | 7 | 8 | 8 |
| 6 | Light, form and material | 7 | 7 | 7 | 7 |
| 7 | Value hierarchy in context | 8 | 7 | 7 | 7 |
| 8 | Style and set consistency | 8 | 7 | 7 | 8 |
| 9 | Animation | 6 | 7 | 7 | 7 |
| 10 | Originality and world fit | 7 | 8 | 7 | 7 |
| | **Overall** | **7.4** | **7.1** | **7.4** | **7.7** |
| | **Verdict** | Return | Return | Return | Return |

No criterion is below 6, so none of the four fails outright. All four are below the 8.0 bar.
These are close calls, and the gap to the shipped cast is specific. The tells are good on all four: a 2-frame Candle flash, an F3 glint on the weapon, and windups whose timing matches the data exactly. What is weaker than the shipped cast is identity at 1x and life in the loops.

## keg_hound: 7.4, returned

The mastiff body reads at 1x: warm browns on the mauve Act 1 stone, a red eye and a Bone rim on the head. The windup rears the head up with a glint on the jaw, and that is a clear tell.

- **9 Animation (6), the main blocker.** The idle is effectively a still image: only 16 to 29 pixels change per frame, about 2% of the figure, against 15% to 60% on every shipped idle. Give it a breathing cycle with a 1 px chest and shoulder rise on frames 2 and 3, a jowl drop and a tail flick. The move cycle bobs the whole body but the legs barely reach. This is a "fast melee rusher" at 210 px/s and it should gallop. Extend the forelegs fully forward on one contact frame and the hind legs fully back on the other, and add a 1 to 2 px body stretch in the extended frames. The bite (attack) is mostly the whole sprite sliding forward. Open the jaw visibly on frame 2, at least a 3 px gap showing the F3 mouth interior, and make the smear frame follow the jaw arc.
- **2 Silhouette and 10 world fit (7).** The "brass spigot collar" reads as a gold bone or a bib hanging from the mouth, not as a collar. Pull the brass up so it rings the neck behind the jaw. Make the spigot a distinct 3 to 4 px tap shape that sticks up or out from the collar, in F5 with a W1 or N1 outlet hole. Nothing about it says "keg" yet. Hoop bands on the barrel chest, or a small cask strapped to the back, would sell the name.
- **5 Cleanliness and 6 Light (7).** The collar block is one large flat Gold cluster that outshines the face. Use 3 tones of brass (W4, W5, F5) with an N8 spec, and put a W2 underside on the shoulders and haunch so the top-down key reads. The rim on the back line breaks up behind the shoulders. Continue the N7 rim along the spine to the tail.

## tallow_moth: 7.1, returned

A good idea: a wax candle on the back, a live flame as the emissive core, and the glint placed on the flame. It is the most original of the four. It does not yet read as a moth.

- **2 Silhouette (6).** At 1x it reads as a fat flying grub or pig wearing a grey slab, because the wing is a single narrow, upright, blunt plate. Moth wings are broad and triangular and spread wider than the body. Make the wing span at least about 1.5 times the body length on the open frames, with a scalloped trailing edge. Show both forewing and hindwing on the up-stroke. Add 2 px feathered antennae (Bone N7) in place of the 1 px dark whips, which vanish on the background.
- **1 Palette and 10 (7).** The wings are Ash and Pewter (N5 and N6), the bible's stone and iron colours, plus dark mould spots, so they read as stone. For a wax moth, shift the wings to the wax family (N7 Bone, W5 Honey shadow, W4) with soot-dark tips (N3) or drip marks. The grey slab is the single biggest reason the creature reads oddly.
- **7 Value (7).** The body is the brightest mass on screen at 1x: about 1,444 pixels of Candle N8 plus Straw W6. Up in the air it draws the eye before the hero does, and it borrows the player's Straw. Drop the body base one step to N7 or W5, keep N8 for the flame core and the wax highlight only, and remove W6 so the Newcomer stays the only Straw figure (5.3).
- **9 Animation (7).** The flap has only two wing poses, up-plate and folded-flat, so it pops instead of beating. Add a mid-stroke wing frame. In the attack, the wax drip comes off the body as a small red-rimmed rectangle. Draw it as a teardrop of wax: a round Candle or Honey core with the F3 rim, pointed at the top.
- **4 Outline (7).** The upper wing edge has doubled-corner steps. Clean them to consistent runs.

## bilge_crab: 7.4, returned

The best tell of the set: the claw goes straight up in the windup and the silhouette changes completely. The stalk eyes with F3 pupils read as enemy at a glance, and the barnacles and moss on the shell add a little story.

- **1 Palette and 6 Material (7).** Teal does every job. Shell, legs, claw and joints all sit on the T ramp, with 4 tones covering roughly 17,000 pixels. The bible's 6 is "one ramp doing every job", and this is close to it. Shell, chitin legs and the claw should read as different materials: keep T for the shell, and push the legs and claw underside toward C2 and C3 (cold steel-blue) or toward a Pewter barnacle crust. Give the claw tips a bone N7 to N8 hard spec.
- **7 Value (7).** It is a teal creature on the most teal background in the game. At 1x the body holds up only because of its T6 rim. Compare the shipped drowned_thrall, which carries a neutral grey body so it separates from the cistern. Raise the shell's lit plane by one step (T4 to T5 across the top third) and keep the darkest tone for the underside only, so the 3:1 contrast comes from mass and not from the rim alone.
- **8 Set and 2 (7 and 8).** The legs are straight stilts that read like a table at 1x. Crab legs bend up and then down. Give each leg a knee that rises above the body line. At "armoured, high poise" the crab should also look heavier: widen the shell 2 to 4 px and lower it.
- **9 Animation (7).** The idle is fine. In the move cycle, frames 3 and 6 barely change (237 and 268 pixels), so the scuttle hitches. Offset the leg pairs so each frame moves some leg. Add a separate shell_rush pose (claws tucked, shell forward) if the charge reuses move.
- **10 (7).** "Bilge" is not shown yet. A rusted nail, a rope scrap or a bottle shard in the barnacle crust would tie it to the inn's flooded cellars.

## bell_ringer: 7.7, returned (closest to shipping)

The strongest read: hood, a red eye in a grey face and a big pewter bell. The windup that lifts the bell overhead is the clearest tell in the set, with the glint on the bell lip, and the attack's ring arcs say "area ring" exactly. It sits well with choir_wisp and the Choirmaster theme.

- **6 Light and material (7).** The robe is one big T4 field, about 30% of the figure in a single colour, so it reads as a flat cut-out in the room. Add 2 to 3 long vertical folds in T3 with T5 lit edges, a T2 underside at the hem, and a darker band where the rope belt pinches the cloth.
- **7 Value (7).** Teal robe on teal walls. At 1x the figure blends into the cistern brickwork except for the bell. Same fix as the crab: lighten the hood and shoulders one step, and keep the darkest robe tone low. Or make the cloth a sodden grey-teal (N5 with T accents), as the thrall does, so the act colour becomes trim and not the whole body.
- **10 Originality (7).** "Drowned" is not on the sprite. Nothing is wet: no drips from the hem or sleeve, no kelp, no waterlogged sag. Add 2 to 3 T6 drip pixels that fall from the hem in the idle and move loops (that also fixes the next point), a weed strand on the bell rope, and a pallid face (N6 and C5) rather than plain Ash.
- **9 Animation (7).** The idle sway is small. In the move cycle, frames 2 to 3 and 5 to 6 are near-duplicates (92 and 97 pixels change), so the glide reads as 4 frames. Make one of each pair a hem flare, or give the bell a swing on its handle. Hanging drips with 1 to 2 frames of follow-through would add the lively secondary motion this figure lacks.

## Top fixes, ranked by how much they move the in-play read

1. **keg_hound:** animate the idle (it is a still today) and give the run real leg reach and a jaw-open bite.
2. **tallow_moth:** broad, spread moth wings in wax colours instead of the grey stone slab, and tone down the Candle body so it stops outshining the hero.
3. **bilge_crab:** separate the materials (shell T, legs and claw in C or Pewter) and lighten the top plane so it does not sink into the teal room. Bend the legs.
4. **bell_ringer:** robe folds and value lift, and make it *drowned* with dripping hem pixels that also animate.
5. **keg_hound:** make the spigot collar legible (brass ring at the neck plus a tap shape) and add one keg cue.
