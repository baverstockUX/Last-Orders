# Critic A: Hedge Witch and weapon icons, round 2

Reviewer: Critic A (art direction, Appendix A rubric). Date: 2026-12-07.
Standard: `design/art/art-bible.md` sections 3, 4, 5, 7 (icons), 8 and Appendix A; calibrated against the shipped
Newcomer (`assets/art/sprites/newcomer/`) and the shipped weapon icons (shortsword, warhammer, twin daggers,
spear, oak staff). I did not read the check, revision or self-review files, or any other critic's file.
I ran my own measurements with scripts in `/tmp/critic_wr2/`. They check the palette, alpha, bounding boxes,
non-Ink edge pixels, singletons, frame differences and foot contact columns.

Ship bar: overall 8.0 or better, no criterion below 6.

## Verdict

| Asset | Overall | Lowest criterion | Ships? |
|:-|:-|:-|:-|
| Hedge Witch (15 animations) | **7.85** | 7.0 (silhouette) | **No.** Close. Fix run, hurt and the hem outline, then re-score |
| Chain flail icon | **7.50** | 6.5 (outline, cleanliness) | **No** |
| Rapier icon | **7.33** | 7.0 (palette, silhouette, cleanliness, light, value) | **No** |
| Butcher's cleaver icon | **7.72** | 6.5 (light and form) | **No.** One shading pass from shipping |

No criterion is below 6, so every asset can be fixed in clean-up and needs no redraw.

## Measured facts (scripts, not opinion)

- **Witch palette.** Master 32 only, no accent ramp, and 17 to 20 colours per strip. Alpha is binary.
  The canvas is 128 x 80 and the anchor is (64, 79), the same as the Newcomer.
- **Witch frame data.** All 15 animations have exactly the Newcomer's frame counts, frame_ms and loop flags.
  The 8.4 naming is correct.
- **Witch body height.** The hood top sits at y = 32 to 33 and the feet at y = 79, so the body is 47 to 48 px
  (spec 48). The staff and lantern rise to y = 16 to 18.
- **Witch outer edge.** Every silhouette-edge pixel is Ink N1 except the effects (smear arcs, cast ring,
  double-jump ring) and **31 Moss dark L1 pixels on the bottom row y = 79**. The Newcomer has 0 such
  pixels across all 15 strips (list in fix W1).
- **Witch singletons.** 0 to 3 per frame, which is cleaner than the Newcomer (6 to 29). Good.
- **Run foot contact.** The planted front foot moves back only about 6 px per 80 ms frame (x 70 to 68,
  then 62, then 56). The Newcomer moves about 9 px per frame. At 150 px/s the target is 12 px per frame.
  The Witch's feet slide at about 50% and the Newcomer's at about 25%. Her stride span is 22 px against
  the Newcomer's 29 px.
- **Idle frame differences.** 37 to 139 changed pixels per frame, against 287 to 434 for the Newcomer.
  The idle is very static.
- **Icons.** All three are 24 x 24, use the master palette only, have binary alpha and a 1 px Ink outline.
  Colour counts: flail 8, cleaver 8, rapier **10** (W6 and N8 are each used for a single pixel).
  The flail touches the canvas edge (row 0 and column 23), and so does the cleaver (column 23 at (23, 9)).

## 1. Hedge Witch: criterion scores

| # | Criterion | Score | Notes |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8.0 | Ramps run in order: cloak L1 to L3, dress A1 to A3, wood and skin W1 to W6, lantern F5 and F6. The Straw W6 rim correctly marks her as a player. A2 Arcane is the Wits and Blink semantic colour, and using it as the largest cloth mass dilutes Blink VFX. It is acceptable for a Wits caster, but watch it in Act 3 against Velvet. |
| 2 | Silhouette and readability | 7.0 | Staff plus lantern is the dominant trait and survives at 1x. At 50% the lantern blobs into a knob and the hood's curled tip is lost (`silhouette_1x_50pct.png`: the hood reads as a rounded cowl). She is a hooded green figure in the same room as the Mould Caster, whose trait is "hooded triangle". Section 3 forbids two room-mates sharing a dominant trait. The purple dress and lantern separate them in colour, but in silhouette the hood is shared. |
| 3 | Scale, grid and technical fit | 8.5 | Exact 48 px, canvas, anchor, naming, binary alpha and timings. |
| 4 | Outline and line quality | 7.5 | Clean, consistent steps overall, but 31 L1 hem pixels break the Ink outline on the floor row (W1). The hood curl encloses an Ink pocket around idle f0 (56 to 58, 39 to 42) that reads as a hole or ear. Hurt f1 and f2 are off-model (W3). |
| 5 | Pixel cleanliness | 8.0 | Very few singletons. One stray 1 px Lichen L3 pixel at the staff hook (idle f0 about (71, 25), and on the matching frames). |
| 6 | Light, form and material | 8.0 | Consistent top key. The W6 rim runs on the hood top, back of the shoulder, outer sleeve and staff hook. Cloth, skin, leather and wood read as distinct. The staff is a flat 2-tone W4/W2 stick, and the satchel is a flat W1/W2 block with no top lip. |
| 7 | Value in context | 8.0 | Pops at 3:1 or better in both the tavern and Act 1 composites. The purple and green pair is complementary and the lantern draws the eye first. Act 2 and Act 3 composites were not supplied, so Velvet-on-purple is unverified. |
| 8 | Style and set consistency | 8.0 | Same head size, outline weight and finish as the Newcomer, and cleaner pixel-wise. She sits one value step darker overall because there is no Honey/Straw mass like his scarf. That is acceptable. |
| 9 | Animation | 7.5 | Mean of the groups below. Run and hurt pull it down. |
| 10 | Originality and world fit | 8.0 | The lantern justifies the hero's warm light (4.6.4), and the lantern snuffing to Ash N5 on the last death frame is good storytelling. Against that, a green pointed hood over a purple dress is the stock "fantasy witch" read. The brief's **herb satchel is just a brown pouch**, with no herbs visible. |
| | **Overall** | **7.85** | |

### Per animation group

| Group | Score | Notes |
|:-|:-|:-|
| Idle (6) | 7.5 | No boiling, but almost no life: the lantern and cloak hem never move. |
| Run (8) | 7.0 | The staff is locked at the same diagonal in all 8 frames. The legs are mostly hidden by the robe, so the stride reads as a shuffle. The feet slide at about 50% (see the measured facts). The cloak trail is good. |
| Jump, fall, land (4 + 2 + 2) | 8.0 | Clear rise and apex poses. Land f0 squash and f1 recovery are fine. |
| Double jump (4) | 7.5 | The ring VFX reads, but the tuck in 5.5 is weak: the knees barely rise in f1 and f2. |
| Air dash (3) | 7.5 | Strong cloak stretch in f1. The lantern hangs straight down in f1 when it should trail back from the forward burst. |
| Roll (6) | 8.0 | Frames 2 to 5 read as a tight ball with the staff carried. Good. |
| Light attacks 1 to 3 (4 + 4 + 5) | 8.0 | Clear anticipation, exactly one smear frame each, opposite arcs on 1 and 2, and a lunge thrust on 3. |
| Heavy (8) | 8.5 | Candle flash on frame 3 as specified, a big arc on f4 and a ground-impact spark. Best sheet. |
| Cast (3) | 8.0 | The lantern flare and ring with A3 sparks read as magic. Player-owned and round, as 4.3 requires. |
| Hurt (3) | 6.5 | f0 flash is correct. f1 and f2 are **off-model**: the hanging lantern collapses into the staff head, the hood loses its curled tip and becomes a round cap, and the face becomes a round disc with a 2 px eye. |
| Death (10) | 8.5 | Kneel, then slump, and the lantern goes dark. Reads well. |

### Witch fixes (pixel level, in priority order)

- **W1. Hem outline (all sheets).** On y = 79, change these L1 pixels to N1 and move the L1 hem tone up to
  y = 78. Positions are (frame, x):
  - cast (0, 53)
  - death (0, 57), (1, 53), (1, 57), (2, 52), (2, 56), (3, 48), (3, 49), (3, 53), (4, 47), (4, 52), (5, 47), (5, 52)
  - double-jump (1, 53 to 55)
  - hurt (2, 49), (2, 53)
  - jump (0, 50), (0, 55)
  - land (0, 51), (0, 55)
  - roll (5, 52)
  - staff-attack1 (0, 55)
  - staff-attack3 (0, 53)
  - staff-heavy (0, 48), (0, 53), (2, 55), (4, 52), (5, 53), (6, 54)
- **W2. Run.**
  - Widen the stride to about 28 to 30 px. Front contact foot at x 76 to 78 in f0 and f4, back foot at
    x 48 to 50.
  - Make the planted foot travel back 10 to 12 px per frame (f0 to f1 to f2 to f3). Right now it moves
    about 6 px.
  - Split the robe hem at the front so the leading boot and shin show 3 to 4 px below the hem on the passing
    frames (f1, f5). That will make the legs read.
  - Move the staff tip 1 px up and down with the bob: up on contact, down on passing.
  - Let the lantern lag one frame, swinging 1 to 2 px behind on the contact frames.
- **W3. Hurt f1 and f2 back on model.**
  - Re-hang the 5 x 6 lantern from the hook exactly as in idle. Swing it 2 px forward for the knock-back.
  - Restore the hood's curled tip from land f1, offset to the recoil pose.
  - Rebuild the face as in idle: W4 face, W3 shade column, a single N1 eye pixel. Remove the round W3 disc
    outline.
- **W4. Silhouette against the Mould Caster.** Make the lantern the trait that survives 50%:
  - Grow the lantern to 6 x 7.
  - Give it an N6/N5 metal cap row on top and a 1 px open hook gap between the staff hook and the lantern,
    so that transparent air separates them in the silhouette.
  - Open the hood curl: make the tip a 2 px wide hook that points back and down, and fill the enclosed Ink
    pocket at about (56 to 58, 39 to 42) in idle f0 with L2. Apply the same change on all frames.
- **W5. Herb satchel (brief).** Add a 2 x 3 sprig cluster coming out of the satchel's top edge, about x 51
  to 53, y 50 to 52 in idle. Use L2 for the body and L3 for the top 2 px, and keep N1 only where it
  touches the outline. Carry it through every frame. Also give the satchel a W3 top lip so it is not a flat
  W1/W2 block.
- **W6. Staff hook stray.** The 1 px L3 at about (71, 25) in idle f0 (and in the matching frames) should
  either become a 2 x 2 herb tie (L2 + L3) or be removed.
- **W7. Idle life.** On f2 and f3 (the breath-in frames), move the lantern 1 px down and back, and move
  the back cloak hem 1 px out. Target 200 to 300 changed pixels per frame, like the Newcomer.
- **W8. Air dash f1.** Rotate the lantern's hang about 30 degrees back towards the body (2 to 3 px towards
  her) so it trails the burst.
- **W9. Double jump f1 and f2.** Raise the knees 3 to 4 px and lift the robe hem with them to make the tuck
  in 5.5.
- **W10. Staff material (optional, pushes criterion 6 towards 9).** Add a W5 highlight run on the upper
  side of the staff, 1 px wide and every other 3 to 4 px segment, never along the full length.

## 2. Weapon icons: criterion scores

These are still images, so criterion 9 does not apply and the overall is the mean of nine criteria.
The bible's HUD icon rule (16 x 16, at most 8 colours) predates the 24 x 24 weapon set. I judge size by the
set's precedent, but I hold the colour count to 8 because the shortsword, warhammer and staff meet it.

| # | Criterion | Chain flail | Rapier | Cleaver |
|:-|:-|:-|:-|:-|
| 1 | Palette discipline | 8.0 | 7.0 | 8.0 |
| 2 | Silhouette and readability | 8.0 | 7.0 | 9.0 |
| 3 | Scale, grid and technical fit | 7.5 | 8.0 | 7.5 |
| 4 | Outline and line quality | 6.5 | 7.5 | 7.0 |
| 5 | Pixel cleanliness | 6.5 | 7.0 | 8.0 |
| 6 | Light, form and material | 8.0 | 7.0 | 6.5 |
| 7 | Value in context | 8.0 | 7.0 | 8.0 |
| 8 | Style and set consistency | 7.5 | 7.5 | 7.5 |
| 10 | Originality and world fit | 7.5 | 8.0 | 8.0 |
| | **Overall** | **7.50** | **7.33** | **7.72** |

Coordinates below are (x, y) in the 24 x 24 source.

### Chain flail

- The ball is good: N7 top-left, N6 mid, N5 and N4 bottom-right, matching the set's light.
- **The chain fails.** Rows 10 to 17 are alternating 1 px N7/N6/N5 dots, each boxed in Ink, with transparent
  holes inside the chain run at (15, 11), (16, 13) and (8, 15). At 1x it reads as a dotted scribble, not as
  links.
- **F1.** Redraw the chain as 3 or 4 oval links on the diagonal from (17, 10) to (7, 16). Each link is a
  2 x 3 ring:
  - N6 on its upper-left pixels and N5 on its lower-right pixels.
  - Ink outline only on the outside of the chain run.
  - Every second link turned edge-on, as a 1 x 3 N6 bar.
  - No transparent holes except the eye of a face-on link.
- **F2.** Pull the top spike (17, 0 to 1) and the right spike (23, 6) in by 1 px so there is a 1 px
  transparent margin. Move the whole ball down-left 1 px if needed.
- **F3.** The handle (rows 17 to 22) is a 2-tone W4/W2 stub about 5 px long.
  - Make it 7 px.
  - Add a W3 grip wrap: 2 x 1 bands at (3, 20) and (5, 18).
  - Turn the butt (1, 22) into a 2 x 2 N5/N6 pommel so it doesn't end in a lone W3 pixel.
- **F4.** At (11, 16) to (12, 17) the chain-to-handle cap is a mix of "7 5 #" that looks noisy. Make it a
  2 x 2 N6/N5 ferrule.

### Rapier

- The blade is good: a 2 px wide 7/6/5 diagonal with clean 1:1 steps.
- The problem is the **hilt**. Grip, knuckle bow and pommel together make a 10 x 9 "D" that takes up half
  the icon and reads like a bow-saw or a stirrup at 1x.
- **R1.** Tighten the knuckle bow so it runs 2 to 3 px from the grip, not 5 to 6:
  - Its current path is (14, 14), (15, 15), (15, 16), (14, 17), (13, 18), (12, 19), then along row 20 to (4, 20).
  - Move it to run (12, 14) to (9, 18) to (5, 20).
  - Keep the swept curve and shorten the bottom run to 3 px.
- **R2.** The cross-guard is a single W6 pixel at (9, 10).
  - Make the quillons 2 px each side of the blade root, (9, 10) to (10, 11) and (13, 12) to (14, 13), in W5
    with a W6 top.
  - That also gives W6 a 2 px cluster instead of an orphan colour.
- **R3.** Colour count is 10. Drop the single N8 at the tip (21, 1) to N7 (the shortsword tip uses N7) and
  merge W6 into R2's quillons. That brings it to 9; then replace W2 in the grip with W1 or W3 to reach 8.
- **R4.** The grip, rows 13 to 18, is a 2-tone 1 px diagonal. Add W5 wire-wrap pips every 2 px, at (5, 16)
  and (7, 14).
- **R5.** The pommel (2 to 4, 19 to 21) merges into the bow on row 20, so add Ink at (5, 20) to separate
  them. Make the pommel a 3 x 3 N7/N6/N5 ball.
- **R6.** Value: the icon is about 50% Ink and recedes on the parchment card (`weapons_cards_3x.png`).
  R1, R2 and R4 add mass. Nothing else is needed.

### Butcher's cleaver

- The silhouette is the strongest of the three, and the hanging hole at (16 to 17, 6 to 7) is a lovely
  butcher-shop touch.
- **The shading is lit from the wrong side.** The brightest values run along the lower-right cutting edge,
  where N8 sits directly against N4. The upper-left spine, which is the lit side in every shipped icon, is
  flat N6.
- **C1.** Re-shade the blade:
  - Spine row (13, 6) to (8, 11), the upper-left edge: N7, with N8 on the spine corner (18, 4) to (19, 5).
  - Body: N6.
  - Bevel band (the "5 5" columns): N5, 1 px wide.
  - Edge: a continuous **N7** line, not N8.
  - Remove the N4 column next to the edge, or set it to N5.
- **C2.** The edge N8 pixels at (22, 9) to (15, 17) alternate with Ink on every step and read as a
  serrated saw at 12x. Make the edge a continuous 1 px N7 run inside the Ink outline.
- **C3.** The blade tip reaches column 23 at (23, 9). Shift the whole icon 1 px left, or trim the corner,
  to keep a 1 px margin.
- **C4.** The handle is a 2 px W4/W2 diagonal, as thin as the staff's. A butcher's cleaver has a heavier
  slab handle:
  - Widen it to 3 px, with W2 shadow, W3 body and W4 top.
  - Add two N6 rivet pixels at (5, 16) and (3, 18), each with a W2 ring.
  - The ferrule "e e" at (8 to 9, 13 to 14) stays.

## Top fixes, in order

1. Witch W2: run stride and planted feet. The foot slide is visible at 1x.
2. Witch W3: hurt f1 and f2 off-model (lantern, hood tip, face).
3. Witch W1: 31 L1 hem pixels on the floor row. This is a mechanical fix.
4. Cleaver C1 and C2: re-shade for the set's top-left light, and make the cutting edge a continuous N7
   line with no N8 next to N4.
5. Flail F1: redraw the chain as readable 2 x 3 links with no holes.
6. Rapier R1 and R2: tighten the knuckle bow, give it real quillons, and bring it to 8 colours.
7. Witch W4 and W5: make the lantern the 50% trait so she separates from the Mould Caster, and put herbs
   in the satchel.
