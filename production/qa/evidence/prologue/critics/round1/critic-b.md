# Prologue art, round 1: Critic B (art direction and player experience)

Rubric: art bible Appendix A. Criterion 9 (animation) applies only to the traveller strip. Overall is the mean of the criteria scored. Ship rule: 8.0 or better overall, no criterion under 6, palette check passed.

Palette check (run by me against bible 4.1 and 4.2 on the source files in `assets/art/scenes/prologue/`): **every file is on-palette, and no file has an off-palette pixel.** The scores below flag where palette colours carry the wrong meaning, not where they are off-palette.

## Summary

| # | Item | 1 Pal | 2 Sil | 3 Tech | 4 Line | 5 Clean | 6 Light | 7 Value | 8 Style | 9 Anim | 10 World | Overall | Verdict | Beat lands? |
|:-|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-|
| 1 | Inn (Scene 1) | 7 | 7 | 7 | 5 | 5 | 6 | 7 | 5 | - | 8 | **6.33** | FIX | Mostly. The tinker and the traveller land. The empty purse does not. |
| 2 | Coin (Scene 2) | 6 | 5 | 5 | 5 | 5 | 6 | 7 | 5 | - | 6 | **5.56** | FIX | No. It shows two coins, not one coin with two faces. |
| 3 | Door, closed (Scene 5) | 7 | 8 | 7 | 6 | 6 | 7 | 8 | 7 | - | 8 | **7.11** | FIX (close) | Yes |
| 4 | Door, open (Scene 5) | 6 | 8 | 7 | 6 | 5 | 7 | 8 | 6 | - | 8 | **6.78** | FIX | Partly. The flood lands, but the clock named in caption 2 is not shown. |
| 5 | Road, dry (Scene 3) | 6 | 5 | 5 | 6 | 7 | 5 | 6 | 5 | - | 5 | **5.56** | FIX | Partly. The sky lands. The shrine, stones and road do not. |
| 6 | Road, wet (Scene 3) | 6 | 5 | 5 | 6 | 6 | 4 | 6 | 5 | - | 5 | **5.33** | FIX | No. The still image barely changes. The hard cut relies entirely on runtime rain. |
| 7 | Props | 7 | 5 | 5 | 5 | 6 | 5 | 6 | 6 | - | 6 | **5.67** | FIX | Two of three story props fail (shrine cup, notched stones) |
| 8 | Arrival traveller | 7 | 6 | 5 | 6 | 6 | 5 | 6 | 6 | 5 | 6 | **5.80** | FIX | No. The traveller runs, and runs away from the door. |

**Nothing ships this round.** The door pair is the nearest to the bar and needs editing only. The coin and the road need rework. The road's problem is structural: it shows three styles in one frame.

---

## 1. Inn (Scene 1): 6.33, FIX

**Beat check.** The script asks for a cold, crowded inn; ash light; a mean fire; steaming coats; a tinker holding court under a lantern; and the traveller's back with an empty purse.

What lands:
- The mood row ("shabby, steaming, grey, crowded, mean") is hit well. The image is low in contrast, uses Ash, Pewter and Dark oak, and has one small Flame at the right edge.
- The tinker is the first read. He sits under the lantern and gestures mid-tale, with his pack beside him. That kit is a good story detail.
- The traveller's back, cropped hair and scarf read as the Newcomer.

What does not land:
- **The empty purse.** On the traveller's table there is a dark lump at about (365, 268) at 1x. It reads as a hat or a cat, not a purse, and certainly not an empty one. This is the image's one "want" beat, and it is missing.
- **The steam.** The coats hang on the pegs, but none of them is steaming.
- **The floor.** The floor shows a puddle-style reflection under the tinker's table. It reads as standing water indoors.

Scores:
- **Criterion 4 (5).** There are no Ink outlines anywhere. Every edge is a painterly falloff.
- **Criterion 5 (5).** There is checker dither noise on the walls, there are orphan pixels, and the background drinkers have melted faces.
- **Criterion 8 (5).** The approved event cards (Edric's Cellar, Candle Shrine) are built from large, deliberate clusters with a clear ramp per material. This image is an AI paint-over quantised to the palette, and it does not look hand-placed beside them.

Fixes, ranked by impact:
1. **Make the empty purse readable (edit).** Paint a slack leather purse 10 to 14 px wide on the table in Dark oak W2 and Oak W3, with its drawstring open, turned out flat and catching one Pewter highlight from the window. Place it next to the traveller's hand. This is the beat.
2. **Clean the clusters and add selective Ink outlines (edit).** Merge single-pixel dither into clusters of 2 px or more on the walls and the crowd. Give the tinker, the traveller and the near table an N1 outline so the two story figures separate from the murk. Repair the melted faces in the background, or reduce them to clean silhouettes.
3. **Add steam and fix the floor (edit).** Add 2 or 3 thin Pewter steam wisps off the pegged coats; these could be an ambient animation layer instead. Replace the mirror reflection on the floor with dry boards that have a damp sheen near the door only.

---

## 2. Coin (Scene 2): 5.56, FIX

**Beat check.** The script calls for one coin pushed across a wet table, a flagon on one face, and a die with a single pip on the other, in tarnished silver.

The image shows **two coins side by side**:
- One coin has a tankard.
- The other has a raised 3D cube that reads as a die glued onto a coin, not struck into it.

A player will read this as "he paid two coins". The mystery is "one coin, two faces, minted nowhere", and that is lost.

The silver is bright and clean, not tarnished. The hand rests on the coin rather than pushing it. The hand also carries an Ember-red mark, which reads as a wound and has no meaning in the script.

The whole card is lit warm gold by a candle. That contradicts Scene 1's "fire that warms nobody" and the cold-inn palette. The insert should feel like the same cold room, with only the coin catching light.

Spec drift:
- The spec asks for 256 x 192 in the event-card frame style. This is a 640 x 360 full screen with no frame.
- Gold F5, Spark F6 and Candle N8 all appear in the frame: the candle flame and table glints use F5 and F6, and the coin highlights use N8. That is the d20 trio. The spec names this risk in so many words. There is no starburst, but it is still the wrong signal on a coin.

Fixes, ranked by impact:
1. **One coin, both faces (regenerate).** Show a single coin, mid-push under two fingertips, flagon face up, with a dark streak of wet behind it showing the push. Show the die face in one of two ways:
   - a second beat: the coin flips on a cut, or the card is redrawn with the coin face down;
   - or the coin's edge tilted up, with the die face visible in a reflection on the wet table.
   Strike the die in low relief, as a square with one pip, not as a cube.
2. **Make the light cold and the silver tarnished (regenerate or heavy edit).**
   - Remove the candle.
   - Light the scene from a flat Pewter and Ash window from above.
   - Give the coin Ash N5 and Pewter N6 with Bone N7 highlights, and blacken the recesses with Umbra N3. Drop N8, F5 and F6 entirely.
   - Keep the table Dark oak W2 and Oak W3 with Pewter wet glints.
3. **Match the event-card spec (regenerate).** Deliver it at 256 x 192 in the event-card frame, so it reads as an "insert" like the approved cards. Remove the red mark from the hand. Fix the finger anatomy: the thumbnail and knuckles are mushy.

---

## 3. Door, closed (Scene 5): 7.11, FIX (close to shipping)

**Beat check.** Yes. This is the best piece in the set and the clearest "arrival, invitation" image:
- dark oak, iron studs and strap hinges;
- a carved tankard sign;
- a lantern;
- warm light knifing out at the right edge and the sill;
- cobbles reflecting.

The horseshoe and the rain barrel add a lived-in feel. It sits in the same world as `title/far.png`.

Problems:
- **Painted rain is baked into the source.** It is a static streak pattern in Steel C3, and it will look frozen under the game's animated rain or double it.
- **The light knifes only on the right edge and the sill.** The spec asks for light "round the frame".
- **The plaster is mottled blue-grey blotches (criterion 5).** The title exterior has clean white plaster panels between the timbers, so the two do not match.
- **The image uses the Arcane ramp (A1 to A3) in plaster and shadow.** This is permitted, but it puts a meaning-bearing colour in plain wall.
- **The door does not fill the screen**, as the spec asks; it fills about a third of it. I accept the wider framing because it sells the street. Note the deviation for the designer.

Fixes, ranked by impact:
1. **Remove the painted rain streaks (edit).** Leave rain to the runtime layer, so the frame does not double or freeze.
2. **Extend the light round the frame (edit).** Add a 1 to 2 px Hearthlight or Flame sliver along the top arch and the left jamb, brightest at the latch side. Then the door reads "warm inside, pressing to get out" at a glance.
3. **Clean the plaster to match the title (edit).** Make the plaster flat Bone N7 and Pewter N6 panels with one cool shadow step, as in `title/far.png`. Remove A1 to A3 from the wall and clear the blotch noise.

---

## 4. Door, open (Scene 5): 6.78, FIX

**Beat check.** The flood works: the step and cobbles warm up, and the eye goes straight into the doorway. The crossfade will be clean, because everything outside the doorway is pixel-identical to the closed frame. The hinge side and the leaf position are consistent.

But caption 2 is about the clock above the bar at a minute to midnight, and **no clock is visible**. This is the prologue's last image of the Flagon and the plant for a later payoff.

The interior is a smeared, over-saturated orange blur:
- the hearth fire is a W-shaped blob;
- the chandelier is mush;
- Gold, Spark and Candle all sit in the fire.

Fixes, ranked by impact:
1. **Show the clock (edit or partial regeneration of the doorway).** Put a small clock face above the bar, centred in the doorway's sightline. Make it Bone, with two hands at 11:59 readable at 1x. That makes the caption land and plants the later payoff.
2. **Rebuild the interior in clean clusters (regenerate the doorway region).**
   - Hearth: flame clusters in a Flame, Gold, Spark core with no Candle, so the d20 trio stays out.
   - Lighting: a readable chandelier and stools.
   - Depth: one silhouetted patron or two at the bar, so it feels "crowded and alive", the opposite of Scene 1.
   - Detail: lower the detail density so the edge of the doorway remains the strongest contrast.
3. **Carry over the closed-door fixes (edit).** Remove the painted rain and clean the plaster to match, so the pair stays identical outside the doorway.

---

## 5. Road, dry (Scene 3): 5.56, FIX

**Beat check.**

What lands:
- The sky is strong: banded, clean stepped clusters, a red afterglow and crows. "Empty, windswept, darkening" lands in the top two-thirds.
- The 48 px Newcomer with the Honey scarf reads at once.

What does not land:
- **The road strip** is a flat brown band with two thin dashed orange lines. It reads as a painted tarmac lane or a railway, not an unmended medieval road.
- **Ground plane.** Nothing sits between the far hills and the road, so the road floats.
- **Foreground.** The black foreground grass band is a flat comb.

The road shows three unrelated styles in one frame:
- a painterly AI sky and far hills;
- a programmer-art strip;
- small, unlit props.

Story props:
- The shrine has no readable dice cup or dead candle.
- The waymarker has no tally notches, so the countdown (seven, five, three, one) cannot be read at all. The countdown is the scene's spine.
- The spec's warm light rising over the hill crest (beat 5) is not in any delivered layer.

Palette semantics:
- The afterglow is built mostly from Ember red F3 and Blood F2. F3 is the hostile-tell colour (bible 4.3), and the mood row asks for Wine F1 and Dusk.
- A Flame F4 pixel in the dead tree's trunk reads as an enemy eye.

Value:
- The afterglow band is brighter than the Dusk N4 far-layer cap (bible 4.5). This is defensible as a light source, but it pulls the eye up and away from the walker.
- The dashed road lines are brighter than any prop.

Fixes, ranked by impact:
1. **Rebuild the road strip by hand (redraw).**
   - Remove the dashed lines.
   - Add two cart ruts in Char W1 and Dark oak W2.
   - Give the top surface a lit edge (bible 4.6.8), with gravel clusters of 2 px or more and an uneven grass verge in Moss with a Lichen-free tip.
   - Add a field or verge band 16 to 24 px tall between the road and the far hills, so the road sits in a landscape.
   - Give the foreground grass varied blade clusters, not a comb.
2. **Make the story props readable (redraw the props; see item 7).** Without readable notches and a readable cup, captions 1 and 3 point at nothing.
3. **Re-grade the sky and add the far light (edit).**
   - Shift the afterglow from F3 and F2 to Wine F1, Dusk N4 and Ash N5, with a thin Flame F4 rim at most.
   - Keep the sky below the background cap except at the sun line.
   - Add the hill-crest light for beat 5 as its own layer: a Hearthlight glow, a tiny window cluster and a smoke wisp.
   - Remove the F4 eye-pixel from the tree.

---

## 6. Road, wet (Scene 3, after the rain cuts in): 5.33, FIX

**Beat check.** The script says it should feel "like walking into a room": a hard cut from dry to drenched. The still image changes only the road strip:
- it turns bluer;
- it gains flat Damp C4 rectangle puddles.

The spec says the puddles must "catch light after the rain starts", and they catch nothing. The verge stays dry-green. The props are unchanged: no wet sheen, no darker wood. The beat currently depends entirely on the runtime rain and sky darkening, and the art itself does not cut.

Fixes, ranked by impact:
1. **Make the puddles catch light (edit).** Use irregular puddles with a Slate C2 body and Damp C4 and Ice C6 broken reflections of the sky. Toward the end of the strip, add Hearthlight or Flame reflections of the far light. This is the threshold image, and the warm reflections lead the player on.
2. **Make everything wet, not just the road (edit or new variants).** Darken the road one ramp step, add 1 px Damp C4 wet highlights on the top edges of the props, and flatten the grass so it is beaten down. Provide wet variants of the props, or a runtime wet-sheen overlay.
3. **Specify how the sky and rain cut (spec note for the technical-artist).** The sky should cut to a darker variant in the same frame as the road swap, not fade. Darkening by tint alone leaves the F3 afterglow glowing in a downpour. Provide a `road-sky-wet` with the afterglow gone and the light only on the horizon.

---

## 7. Props: 5.67, FIX

| Prop | Verdict |
|:-|:-|
| Cart | Good. The lantern is on the trailing side and the cart is turned back. It needs a 1 px Ink outline and a top-lit canvas cover with highlight. |
| Shrine | **Fails the beat.** It has no dice cup and no dead candle. The niche is a dark hole with one brown cluster. |
| Signpost | Reads. It is a little soft. |
| Tree | Strong silhouette. Remove the F4 ember pixel, which reads as a hostile eye. |
| Waymarker stone | **Fails the beat.** It is 17 x 20 against the spec's 24 x 32, it is one variant instead of four, and it has **no notches at all**. |

Fixes, ranked by impact:
1. **Redraw the stones by hand (redraw).** Make four 24 x 32 waymarker stones with 7, 5, 3 and 1 vertical tally notches. Draw each notch as Umbra N3 with a Bone N7 lit lip, readable at 1x. These are the countdown.
2. **Redraw the shrine niche (redraw).** Put a tipped dice cup in Oak, with one Bone die spilling, next to a dead candle stub in Bone N7 with a Soot wick. Keep the niche shallow enough for the contents to read.
3. **Set outline and lighting for all props (edit).** Give every prop an Ink N1 outer outline, a top key with 3 tones plus a highlight per material (bible 4.6.2), and a 1 px cool top edge catching the dusk sky. Remove the tree's F4 pixel.

---

## 8. Arrival traveller (Scene 4): 5.80, FIX

**Beat check.** The script has the traveller walking up the lane to the door: a weary, drawn arrival. Instead:
- the strip is an **8-frame run**, where the spec asks for a 4-frame walk;
- in the composite the figure stands on the verge **to the right of the door, facing right**, which reads as running past or away from the Flagon;
- the figure is not cloaked, as the spec asks.

At 1x it reads as a dark figure with a warm head. The Straw rim across the crown reads as blond hair or a hat, not the Newcomer's dark crop. The scarf tail is kept and reads, which is good.

Scale is about right for the title exterior: 20 to 22 px against a door of about 48 px. The head bobs 1 to 2 px between frames (boiling). The canvas is 59 x 37, which matches no standard. Over the dark stone wall it has little contrast. On the reflective lane it would be backed by the window reflections.

Fixes, ranked by impact:
1. **Redraw as a 4-frame walk (redraw).**
   - Pace: a slow, heavy walk with the head slightly down.
   - Cloak: a hood or cloak mass as the dominant shape.
   - Scarf: the Honey tail trailing in the wind.
   - Keep the height at 20 px, with feet planted and no head boil.
2. **Fix the path and direction (layout).** Walk the figure along the lit, wet lane from the left edge toward the door, facing the door. Its silhouette will then cross the window reflections and pop at 3:1. Caption 2 fires as it passes the first lit window.
3. **Fix the identity colours (edit).** Put the rim on the hood and shoulders only. Make the head Soot or Umbra, not Straw. Add one or two Steel C3 pixels at the cloak opening, so it is still the Newcomer. Use a standard canvas, for example 32 x 32 with a bottom-centre anchor.

---

## Cross-cutting notes

- **Story props are the weakest link.** The script hangs captions on a purse, a coin, a dice cup, notched stones, a far light and a clock. Of those six, only the coin is drawn clearly, and it is drawn as two coins. Fix the story objects before the polish.
- **Generated scenes compared with the approved set.** The inn, the coin and the door interior carry AI paint-over texture: dither noise, mushy hands and faces, no Ink line. The approved cards and `title/far.png` use larger, deliberate clusters. A cluster-consolidation clean-up pass on every generated plate would lift criteria 4, 5 and 8 by 1 to 2 points each.
- **Keep the d20 trio out of incidental light.** Gold F5, Spark F6 and Candle N8 appear together in the coin and open-door images. Keep N8 off any frame where F5 and F6 flames appear.
