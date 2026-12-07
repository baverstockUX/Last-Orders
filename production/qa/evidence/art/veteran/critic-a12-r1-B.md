# Critic B, round 1: Act 1 and Act 2 veteran enemies

Reviewer: Critic B (player-facing read, pixel-art background). Judged at 1x and 3x in the act
context composites beside the Newcomer and the shipped siblings, plus the 4x strips, contact
sheets and GIFs. Measurements below were taken from the source strips in
`assets/art/sprites/<id>/` (bounding boxes, palette lookup, frame-to-frame change).

Standard: art bible 2, 3, 4.1 to 4.6, 5.1, 5.3 to 5.5, 8.2, Appendix A. Ship bar 8.0 overall, no
criterion below 6.

## Scores

| # | Criterion | keg_hound | tallow_moth | bilge_crab | bell_ringer |
|:-|:-|:-:|:-:|:-:|:-:|
| 1 | Palette discipline | 7 | 7 | 6 | 7 |
| 2 | Silhouette and readability | 7 | 7 | 8 | 6 |
| 3 | Scale, grid and technical fit | 6 | 6 | 6 | 8 |
| 4 | Outline and line quality | 7 | 7 | 7 | 7 |
| 5 | Pixel cleanliness | 7 | 7 | 7 | 7 |
| 6 | Light, form and material | 6 | 6 | 7 | 6 |
| 7 | Value hierarchy in context | 6 | 8 | 8 | 6 |
| 8 | Style and set consistency | 7 | 7 | 7 | 7 |
| 9 | Animation | 6 | 6 | 6 | 6 |
| 10 | Originality and world fit | 6 | 7 | 7 | 8 |
| | **Overall (mean)** | **6.5** | **6.8** | **6.9** | **6.8** |
| | **Verdict** | Return | Return | Return | Return |

Technical baseline passed by all four: every pixel is on the master 32 plus one act ramp (M for
Act 1, T for Act 2), alpha is binary, strips are equal-width with correct `enemy_<name>_<anim>_stripNN`
naming, a 2-frame Candle flash opens every windup and an F3 glint closes it, and windup totals
meet the 300 ms floor (hound 400, moth 800, crab 500, bellringer 800 ms).

Shared animation problem: the attack strips were timed to `active_s` and come out at 30 to 40 ms
a frame (hound 4 x 30, moth 30/40/30, crab 30/40/40/30). The bible baseline is 60 to 80 ms and
the shipped siblings run 70/70/80/80. At 30 ms the smear frame is on screen for under two
display refreshes: the player never sees it, so the hit lands with no visible arc. Either drop to
2 drawn frames at 60 ms that cover the active window plus recovery, or hold the smear at 60 ms
and let the remaining frames run into `recover_s`. This alone costs each of the three a point on
criterion 9.

---

## keg_hound (Act 1, fast melee rusher, "cellar mastiff with a brass spigot collar")

**How it plays.** At 1x it reads as "big brown dog" instantly, which is good. It does not read as
a *keg* hound: the collar is a Pewter/Ash band (N5, N6) with a small Tan lump on the chest, and
nothing in the sprite says brass or spigot. At 63 x 34 px it carries more screen mass than the
Cellar Grunt (30 x 40) and almost as much as the Newcomer, which over-sells a 2-cost, 34 HP
rusher. The windup is clear (head lifts, F3 glint on the jaw), but the glint sits on top of the
F3 eye, so at 1x eye and glint merge into one red dot and the tell is weaker than it should be.

**Fixes to reach 8, by pixel:**

1. **Make the spigot collar the dominant trait (crit 2, 10, 1).** Replace the grey collar band
   with a 3 px brass band in W4/W5 with a 2 px W6 top lit run, and hang a spigot off the front:
   a 3 x 2 px tap body in W5 with a 2 x 3 px handle pointing up in W4, Ink outlined, under the
   jaw. It must break the neck silhouette by at least 2 px so the Ink silhouette test shows it.
   Keep it through every frame including death (it should roll free in death frames 4 to 7).
2. **Shrink the body to the role (crit 3).** Target 48 to 52 px long, 26 to 28 px to the top of
   the head, so it sits under the grunt's height and near the 40 x 30 hitbox. Today the art
   overhangs the hitbox by 23 px in width, so tail hits whiff. Reduce the torso, not the head and
   collar.
3. **Lift the fur out of the background (crit 6, 7).** The idle frame is 2,367 px of W1 and W2
   against 417 px of W3 and 258 of W4: one dark slab that sits on the Cellars' purple-brown
   bricks at about the same value. Re-ramp: W2 shadow on belly and far legs only, W3 as the body
   mid, W4 on the back and haunch, N7 rim a full 1 px along spine, head top, ears and the near
   foreleg (the rim currently breaks on the haunch and tail). Push the far legs down to W1 so
   near and far pairs separate.
4. **Separate tell from eye (crit 2, 9).** On windup frame 4 move the F3 glint 3 px forward onto
   the open jaw (the weapon) and keep the eye as 1 px F3; or close the eye to Ink on that frame.
5. **Retime the bite (crit 9).** Attack 60/60/80/80, smear on frame 2. Death frames 4 to 7: the
   legs-up pose uses 1 px stick legs that read as twigs at 1x; thicken to 2 px and drop the
   stiffness so it slumps on its side like the grunt rather than cartoon-flips.

---

## tallow_moth (Act 1, flying ranged, "a moth of candle wax", `wax_drip` lob)

**How it plays.** Best in context of the Act 1 pair: the moss-green wings pop off the bricks and
the lit wick on its back is the first thing the eye finds, which is exactly right for a fire
lobber. But the body is Oak and Tan (W3, W4) with M-ramp wings, so it reads as a leaf-winged
grasshopper, not a creature of tallow. The windup (body tips down, wick flares, glint) is the
clearest tell of the four.

**Fixes to reach 8, by pixel:**

1. **Make it wax (crit 1, 6, 10).** Re-ramp the abdomen and thorax to tallow: N7 mid, W6 light,
   W5 shadow, N8 1 px highlight on the top of each segment, W4 only as the deepest underside.
   Add two or three 2 x 3 px wax drips hanging from the abdomen underside in N7 with a W5
   bottom pixel. Keep the wings on the M ramp but drop their mid one step (M3 to M2 base, M4 light)
   so the pale body becomes the focal mass and the wings frame it.
2. **Fix the idle flap (crit 9).** Idle frames change 91 to 112% of their pixels frame to frame:
   frame 1 has wings up and frames 2 to 4 are three separate wings-down drawings, so the loop
   pops rather than beats, and the bounding box jumps from 42 to 30 px tall and its bottom from
   row 44 to 52. Build idle as up, mid, down, mid with the body fixed and moving no more than
   1 to 2 px vertically; move can keep the bigger flap.
3. **Retime and size (crit 3, 9).** Attack 60/80/80. The figure is 30 to 45 px tall, above the
   bible's small-foe band (10 to 24 px) and nearly the grunt's height; bring the resting pose to
   about 28 to 32 px and the wingspan with it, so it does not out-mass the grunt in the air.
4. **Clean the wing interiors (crit 5, 6).** The dark wing spot reads as an eye at 1x, giving the
   moth two faces. Turn it into a 2 x 2 M1 spot with an M5 ring pixel, or move it to the outer
   third of the wing. Replace the straight banded wing edge with a 1, 2, 3 step curve.

---

## bilge_crab (Act 2, armoured melee, high poise, `pinch` and `shell_rush`)

**How it plays.** The best tell of the set: the raised claw silhouette is unmistakable at 1x and
the Candle flash frames show a completely new shape. It pops well against the teal Cistern.
Two things undercut it. First, it is painted mostly in Steel C3 and Damp C4 (1,782 px of 3,600
in idle) with the T ramp used only as rim: those are the Newcomer's tunic colours, and in a
mixed fight the crab's body and the player's torso sit in the same hue. Second, thin spindly
legs and an 81 to 89 px span make it read as a long-legged spider crab, not an armoured
low-knockback tank.

**Fixes to reach 8, by pixel:**

1. **Move the body onto the Drowned Teal ramp (crit 1, 8).** Shell: T2 shadow, T3 mid, T4 light,
   T6 rim (as now). Keep C2/C1 only for the underside and far legs, and remove C3 from the
   carapace entirely. Claw: T3/T4 with N7 tips. This gives the Act 2 hue the bible asks for and
   frees C3 for the player.
2. **Sell the armour (crit 2, 6, 10).** Raise the carapace 3 to 4 px into a domed shell with a
   2 px Ink-adjacent rim plate along the front edge; thicken legs to 2 px with a 2 x 2 knuckle
   at each joint; add a cluster of 2 to 3 barnacles (N7 with N5 shadow, each at least 2 x 2) and
   a 3 px L2/L3 weed strand on the back for "bilge". Bring the span to about 64 to 70 px, so the
   legs no longer overhang the 44 px hitbox by 37 px.
3. **Fix the cycle and the hurt jump (crit 9).** Move frames change 38 to 80% but the legs swap
   positions rather than step: give it a proper alternating 4-and-4 sidestep with a 1 px body
   bob on the passing frames. Hurt frame 1 jumps from 32 to 43 px tall (claw flung up); for a
   poise-24 tank the hurt should be a 1 to 2 px flinch and squash, not a stagger. Attack
   60/60/80/80.
4. **Orphan (crit 5).** The idle bubble is a lone 1 px T5 pixel drifting up the frame. Make it
   2 x 2 with a C6 highlight, or delete it.

---

## bell_ringer "Drowned Bellringer" (Act 2, ranged controller, `peal` ring)

**How it plays.** The concept is the strongest of the four and fits the Choirmaster's Tale well,
and the windup is excellent: the bell raised overhead on a straight arm is a unique silhouette
that any player will learn in one encounter. The problems are the rest pose and the walk. At rest
the figure is a near-rectangular block of T1/T2 (3,025 px of 4,200) that sits at about the value
of the Cistern floor and walls: at 1x it reads as a dark box with a grey cone beside it. The face
is N5 and the bell is N5/N6, and they touch, so head and bell fuse into one grey shape.

**Fixes to reach 8, by pixel:**

1. **Lift the robe and give it Act 2 shape (crit 6, 7, 2).** Raise the robe one step (T2 shadow,
   T3 mid, T4 on the shoulders and hood top) and run the T6 rim the full outer edge: hood,
   shoulder, back, and the bell arm. Taper the robe: narrow the shoulders by 2 px each side and
   let the hem flare and drip (2 to 3 ragged 2 px drips in T3/T5 at the hem), so it reads as a
   tall wet S-curve rather than a box. Keep it 45 to 46 px tall.
2. **Separate face from bell (crit 1, 2).** Make the face Bone N7 with N5 shadow under the
   hood lip (drowned, pallid) and the bell Pewter N6 body, N5 shadow, N8 1 px lip highlight, with
   a 1 px Ink gap or a T2 sleeve between them. Hold the bell 2 px lower and forward so the hand
   and handle read.
3. **Make it walk (crit 9).** Move frames 2 and 5 change only 8% from the previous frame: the
   feet barely move and the figure glides. Give it a 6-frame shuffle with the hem swinging 1 to
   2 px, a 1 px body bob on contact frames, and the bell lagging 1 frame behind the body
   (follow-through, and it rings visually as it walks).
4. **Death drop and orphans (crit 5, 9).** Death goes from 34 px tall on frame 3 to 14 px on
   frame 4: add a kneel frame at about 24 px. The teal drip pixel left of the feet is a detached
   1 px island in every strip (24 occurrences): make it a 2 px drip attached to the hem, or
   remove it.

---

## Top three per asset

- **keg_hound:** brass spigot collar as the dominant trait; shrink to about 50 x 27 px; re-ramp
  the fur up one step with a full N7 rim so it lifts off the Cellar bricks.
- **tallow_moth:** re-ramp the body to tallow (N7/W6/N8 with wax drips); rebuild idle as a
  4-step flap with a fixed body; attack at 60/80/80 and bring the body to about 30 px.
- **bilge_crab:** carapace onto the T ramp and off the Newcomer's C3; domed shell, 2 px legs,
  barnacles, span about 66 px; real sidestep cycle and a flinch, not a stagger, on hurt.
- **bell_ringer:** robe up one value step with a tapered, dripping hem and full T6 rim; Bone face
  separated from a Pewter bell; a real shuffle walk with bell follow-through.
