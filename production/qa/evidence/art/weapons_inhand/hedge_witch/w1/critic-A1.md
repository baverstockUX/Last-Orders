# Critic A1: Hedge Witch in-hand strips, round w1 (spear, warhammer)

Bar: 8.0 mean. Judged against her approved staff strips and the passed Newcomer n8 versions of the same weapons. Body pixels are from the approved rig and are not scored on their own; frame_ms values are not treated as a fault.

Evidence read: `spear_4x.png`, `warhammer_4x.png`, `check.md`, `closeup/spear_attack_1_6x.png`, `closeup/spear_heavy_6x_part1.png`, `closeup/warhammer_attack_1_6x.png`, `closeup/warhammer_heavy_6x_part1.png`, `spear_act1_held_2x.png`, `warhammer_act1_held_2x.png`, and n8 `spear_attack_1_6x.png`, `warhammer_heavy_6x_part1.png`. The raw strips were not pixel-sampled (no shell in this session), so the coordinates below are read off the 6x closeups. They are cell-local (128x80) and accurate to about +/-2 px. Confirm them against the raw PNGs before editing.

check.md: all strips have 0 off-palette pixels, binary alpha and 0 opaque cell-edge pixels (spear 19 colours, warhammer 20). There are no technical blockers.

---

## Spear

| Criterion | Score |
|---|---|
| Palette | 8.5 |
| Silhouette | 7.5 |
| Technical fit | 8.0 |
| Outline | 8.0 |
| Pixel cleanliness | 7.5 |
| Light and form | 8.0 |
| Value hierarchy | 7.5 |
| Set consistency | 8.0 |
| Animation | 7.0 |
| Originality | 7.0 |
| **Mean** | **7.70** |

**Verdict: does not ship (7.70 < 8.0).**

What works: the steel head has a clean light-to-shadow split and matches the Newcomer spear head. The cream speed lines on the hit frames follow the n8 thrust language and art bible 5.4. The rig's lunge pose sells the reach.

What holds it back: all four moves (attack_1, attack_2, attack_3 and heavy) end in nearly the same mid-height horizontal thrust at the same tip height, around y 48-52. Her staff set reads as a varied witch kit of sweep, low hook, overhead and lantern swing. With the spear she becomes a generic lancer. The Newcomer spear's attack_1 frame 0 pulls the spear back low (anticipation). Her frame 0 already points forward at waist height, so the hit frame has nothing to release from. The shaft is a thin warm brown line. In the held Act 1 frames it sinks into the brick, and only the speed lines and head carry the read.

### Top 3 fixes (spear)
1. **attack_1 frame 0: add anticipation.** The shaft currently runs from about x 37 to x 87 at y 48-56, already aimed forward. Pull the head back and down so it sits behind the lead hip, with the tip near x 70, y 60 and the butt trailing behind the back hip near x 34, y 50. Compare n8 frame 0. Do the same for the attack_3 frame 0 wind-up so the two openers differ in angle.
2. **Hit-frame tips against the right cell edge.** In attack_1 frame 1, attack_2 frame 1 and heavy frame 2, the tip reaches about x 124-126 at y 49-52. That is legal per check.md, but the arrowhead's point is visually blunted against the frame boundary and has no breathing room. Pull the whole weapon and speed lines back 3-4 px so the tip ends at x <= 122. Also vary the hit height in at least one move: drop attack_2 frame 1 about 6 px into a low gut thrust, or angle attack_3 frame 1 upward about 10 degrees, so the three combo hits are distinguishable.
3. **heavy frame 1: clean up the shaft below the hand.** Below the raised hand at about x 74-77, y 52-61, the butt reads as a broken brown squiggle rather than a straight continuation of the shaft. Make it a straight 2 px shaft with a 1 px highlight, or end it cleanly at the hand. While there, thicken the shaft's highlight row on the held hit frames (attack_1 f1, heavy f2: about x 60-120, y 50-52) to the lightest wood tone so the line holds against Act 1 brick.

---

## Warhammer

| Criterion | Score |
|---|---|
| Palette | 8.5 |
| Silhouette | 8.0 |
| Technical fit | 8.5 |
| Outline | 8.0 |
| Pixel cleanliness | 7.5 |
| Light and form | 8.0 |
| Value hierarchy | 8.5 |
| Set consistency | 8.0 |
| Animation | 8.0 |
| Originality | 7.5 |
| **Mean** | **8.05** |

**Verdict: ships (8.05 >= 8.0), narrowly. Fix 1 should go in before lock, because it sits on the held hit frame.**

What works: the chunky grey head and the cream arc smears read strongly on the Act 1 brick. Value hierarchy is the best of the two weapons. The smear shapes match the n8 warhammer and her own staff arcs, which keeps the set consistent. Her back hand resting at the satchel works for a one-hander. Hit frames hold well in the held Act 1 strip.

What holds it back: two wind-up frames lose the weapon into her hat silhouette. There is also an apparent stray grey cluster on the heavy hit frame, which the engine holds through the active window.

### Top 3 fixes (warhammer)
1. **heavy frame 2 (held hit frame): stray grey cluster left of the hat.** A small grey block sits at about x 52-55, y 37-42. It is detached from the hammer, whose head is at about x 84-94, y 35-49, and from the smear. It reads as debris. Remove it, or if it is meant to be the smear's tail, recolour it to the smear cream and connect it to the arc.
2. **attack_1 frame 0: the hammer is hidden.** Only a grey sliver shows, at about x 37-47, y 24-28, and it sits on the hat tip's outline, so the wind-up gives no read of what she is holding. Lift the head clear of the hat, at about x 28-38, y 12-22 (above and behind the hat point), or drop it behind the back hip as in heavy frame 0. A clear 1 px gap of background between the head and the hat outline is enough.
3. **heavy frame 1: the head merges with the hat point.** The raised head at about x 39-49, y 20-31 overlaps the hat's left point, so the two outlines fuse into one lump. Compare n8 heavy frame 1, where the head is held clear above the skull. Raise it about 4-6 px, to y about 14-25, or shift it back 3 px so the dark outline separates the two shapes. Also consider heavy frame 0, where the head at about x 44-53, y 54-68 floats on the cloak with almost no visible haft. Show 3-4 px of haft between hand and head so it reads as a hammer, not a block.

---

## Notes outside the scores
- Evidence labelling: in `spear_4x.png` and `warhammer_4x.png` the staff comparison rows are captioned "shortsword attack_1", "shortsword heavy" and so on. The pixels are clearly her staff strips, so this is a caption bug in the evidence generator, not an art fault. Worth fixing so later reviewers are not confused.
- Coordinates are approximate (read from 6x closeups, +/-2 px). Verify against the raw strips `assets/art/sprites/hedge_witch/char_hedge-witch_<weapon>-*.png`.
