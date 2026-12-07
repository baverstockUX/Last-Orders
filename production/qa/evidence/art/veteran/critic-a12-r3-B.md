# Critic B, round 3: Act 1 and Act 2 veteran enemies

Reviewer: Critic B (player-facing read, pixel art). Date: 2026-12-07.
Inputs: `assets/art/sprites/<id>/` strips and `sprite.json`; `production/qa/evidence/art/veteran/<id>/`
(contact_4x, context 1x and 3x, strips). Calibrated against the shipped cast (cellar_grunt,
cellar_archer, mould_caster, rat_swarm, drowned_thrall, choir_wisp, eel_lurker) and art bible
5.1 to 5.5, 8.2 and Appendix A. Ship bar: overall 8.0 or better, no criterion below 6.

Technical pass for all four: binary alpha (0/255), canvases and anchors at bottom centre, frame
counts and timings inside the 5.5 enemy baseline, tell totals of 300 ms or more, and the house
white-flash tell opening that the shipped cast uses.

## Scores

| # | Criterion | keg_hound | tallow_moth | bilge_crab | bell_ringer |
|:-|:-|:-:|:-:|:-:|:-:|
| 1 | Palette | 8 | 7 | 8 | 8 |
| 2 | Silhouette | 8 | 6 | 6 | 9 |
| 3 | Scale and technical | 8 | 8 | 8 | 8 |
| 4 | Outline | 7 | 7 | 7 | 8 |
| 5 | Cleanliness | 7 | 7 | 7 | 8 |
| 6 | Light and form | 7 | 6 | 7 | 7 |
| 7 | Value in context | 8 | 8 | 7 | 8 |
| 8 | Set consistency | 8 | 7 | 7 | 8 |
| 9 | Animation | 8 | 7 | 6 | 7 |
| 10 | Originality and world fit | 7 | 7 | 6 | 8 |
| | **Overall** | **7.6** | **7.0** | **6.9** | **7.9** |
| | **Verdict** | Not yet | Not yet | Not yet | Not yet (close) |

## Remaining fixes

### keg_hound (7.6)
- At 1x it reads at once as a heavy dog, and the gallop and head-up tell are lively. What holds it
  back is that it reads as a plain dog. The **brass spigot collar** in the role brief is a thin
  1 px gold diagonal that disappears at 1x. Make the collar 2 px thick and add a visible spigot or
  tap (3 to 4 px, Honey or brass with a highlight) hanging at the throat, so "keg" is visible.
  Alternatively, give it a stave or hoop barrel-band look on the chest.
- The fur shading is pillowy on the haunch and shoulder. Push the top key so the back carries the
  light and the belly and legs fall into the darkest tone.
- The moss flecks on the back include 1 px specks. Merge them into clusters of 2 px or more.
- Interior lines on the legs sometimes double against the Ink outline. Clean up the selective
  outline on the near foreleg and hindleg.

### tallow_moth (7.0)
- The silhouette is the main problem. The forward antenna reads as a **horn on a mammal head**, so
  at 1x it looks like a winged rhino or pig more than a moth. Move the antennae to the top of the
  head, make them feathered and swept back, and shorten the snout to a rounded moth head.
- The material is off. "Tallow and candle wax" should read as cream or ivory wax with brown wing
  markings. At the moment the whole body is a warm tan-brown ramp that matches the keg hound, and
  the wax drips are 1 px white streaks. Give the body a wax ramp (cream, ivory, with a warm
  shadow), make 2 or 3 drips of 2 px or more, and keep the brown on the wing pattern only.
- The wing is one flat leaf shape with pillow shading. Split it into fore and hind wings with an
  eyespot or banding, and shade it from the top key.
- Death goes from a tilted body (frame 4) to a flat puddle (frame 5) in one step. Add a melt frame
  between them, with the wax slumping and the flame guttering.

### bilge_crab (6.9, criteria 2, 9 and 10 at the floor)
- At 1x the shape reads as a **spider or tick**, not a crab. The long, thin, splayed grey legs
  dominate, the carapace is a small teal lozenge, and there is one hammer-like claw. For an
  "armoured, high poise" foe, the shell has to carry the silhouette. Widen and heighten the
  carapace (a broad dome or oval, about 60% of the width), shorten and thicken the walking legs
  to 2 to 3 px, and add a second, smaller claw so the read is a pair of pincers.
- The grey legs and claw sit close to the Act 2 floor value at 1x and lose their edges. Use a
  darker leg ramp, or carry the teal carapace colour into the claws.
- The animation is the weakest in the batch. The idle is effectively static apart from a 1 px
  claw tick. In the move, the legs shuffle without a readable alternating gait and the body has
  no bob. Death only lowers the body by a few pixels and keeps its full pose, where the shipped
  cast all collapse. Add a body bob and a scuttle gait, and a death that flips the crab or folds
  its legs under it.
- The world fit is generic. Add one bilge detail that tells its story (barnacles, a rusted nail
  or rope on the shell, a bottle cap) beyond the moss patch.

### bell_ringer (7.9)
- This is the strongest of the four. The hooded drowned acolyte with an oversized bell reads at
  1x. The bell raised overhead with the red glint is an unmissable tell, and the attack's ring
  arcs plus the collapse to robe and bell are good.
- The move is a near-static glide. Across the 6 frames, only the bell swing changes by a pixel
  or two. Add a hem sway or a 1 px body bob alternating across the cycle, and a drip off the hem,
  so it feels drowned and alive. This alone should clear the bar.
- The robe is a flat teal block under a bright cyan rim. Add one fold shadow down the front and
  a darker wet-cloth tone at the hem to separate it from the hood.
