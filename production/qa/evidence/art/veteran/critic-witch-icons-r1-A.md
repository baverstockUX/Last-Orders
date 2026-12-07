# Critic A, round 1: Hedge Witch and three weapon icons

Critic: A (pixel-art art director). Standard: `design/art/art-bible.md` (4.1 to 4.6, 5.1 to 5.5,
7 icon rules, 8.2, Appendix A), the shipped Newcomer and the five existing weapon icons.
Measured with scripts in `/tmp/critic_w/` (palette lock, alpha, canvas, body height, frame
diffs, lone-pixel counts, luminance). Ship bar: 8.0 overall, no criterion below 6.

**Verdict: nothing ships this round.** The Witch is a good-looking character with a strong
idea (the hero who literally carries the warm light), and the technical scaffolding is exact.
She fails on animation, value in context and a few rule conflicts. The cleaver is close; the
rapier needs a clean-up pass; the chain flail needs a redraw of the chain and the head's
underside.

## What was measured

| Check | Hedge Witch | Newcomer (reference) |
|:-|:-|:-|
| Palette | Master 32 only, 0 off-palette pixels, no accent ramp | Master only |
| Alpha | 0 and 255 only, all 15 strips | Same |
| Canvas, anchor | 128 x 80, anchor (64, 79), 15 strips, names correct | Same |
| Standing height (hood top to sole, staff excluded) | 47 to 48 px | 47 to 48 px |
| Frame counts and ms | Identical to the Newcomer's sprite.json and to 5.5 | |
| Opaque area, idle f0 | 1055 px | 613 px (Witch is 72% more mass) |
| Mean luminance of non-Ink pixels | 0.131 | 0.165 |
| Two most-used colours (idle) | L1 Moss dark 841, A1 Arcane deep 657 | N4 Dusk 439, W4 Tan 303 |
| Edge pixels that are not Ink | 0 in every frame | 0 |
| Lone single-colour pixels per frame, double jump | 83 | 28 |
| Idle frame-to-frame change (px) | 59, **301**, 58, 45, **289**, 49 | 320, 395, 434, 342, 287, 296 |

| Icon | Colours incl. Ink | Non-Ink edge pixels | Notes |
|:-|:-|:-|:-|
| Chain flail (new) | 9 | 6 | Open hole, orphan Ink |
| Rapier (new) | 9 | 1 | Pommel touches canvas bottom, unoutlined |
| Cleaver (new) | 9 | 4 | 1 px unoutlined hole |
| Shortsword, warhammer, staff (existing) | 8 | 0 | |
| Twin daggers, spear (existing) | 9, 10 | 0 | Set already breaks the 8-colour rule in 7 |

## Hedge Witch: scores

### Per criterion (whole sheet)

| # | Criterion | Score | Why |
|:-|:-|:-|:-|
| 1 | Palette discipline | 7 | Master palette only, correct ramp per material (L cloak, A dress, W skin and wood). But Arcane A1 to A3 as costume dilutes its semantic job (Wits stat, Blink, mana sparkles): Blink in A2 will vanish against her dress. Cast frames 1 and 2 put Gold F5, Spark F6 and Candle N8 together around the lantern with star-shaped sparkles, which is the d20 trio (Principle 2). |
| 2 | Silhouette and readability | 7 | Clearly not the Newcomer at 1x: crook staff with hanging lantern is the dominant trait and survives. At 50% the curled hood peak is lost and she becomes a bell-shaped hooded mass, which is the Mould Caster's dominant trait (hooded triangle), and the Caster is also green, hooded and a caster in the same act. |
| 3 | Scale, grid, technical | 7 | Height, canvas, anchor, naming, alpha, timings all exact. Deduction: the staff is baked into every locomotion sheet, against 5.5 ("locomotion sheets are drawn without the weapon"). If she can equip any other weapon she will carry two. Needs a decision (staff as body prop, or redraw locomotion without it plus hand anchors). |
| 4 | Outline and line quality | 8 | Ink outline closed on every frame, selective interior lines, staff a clean 1:1 and 1:2 diagonal. |
| 5 | Pixel cleanliness | 7 | Clutter where hands, staff, belt and satchel overlap (double jump f0 to f1 around x53 to 64, y53 to 66; run torso). Herb sprigs are 1 px L3 strokes. Whole-body redraw pops in idle read as boiling. |
| 6 | Light, form, material | 7 | Top key consistent; Straw rim on hood top and hood back. Rim missing on the outer arm and shoulder (A3 used instead of W6) and on the cloak's back edge below the shoulder. Cloak back is a flat L1 field with vertical L2 stripes, little form. |
| 7 | Value in context | 6 | Her two biggest masses are L1 and A1, about 1.2:1 against the tavern's oak back wall and under 1.7:1 in Act 1. She reads by Ink and rim alone; the body sits darker than the Newcomer while being 72% bigger. The lantern is correctly the brightest point. |
| 8 | Set consistency | 7 | Same hand, rim, outline and head size as the Newcomer. Drift: far more mass, darker overall, staff in locomotion, and the existing Oak Staff icon (fire orb) does not match her lantern crook. |
| 9 | Animation | 6 | Exact counts and timings; one smear per swing; Candle flash on heavy frame 3; hurt flash correct. But: idle body does not breathe, it pops twice (301 and 289 px changes) with the hood tip redrawn; run legs are hidden and the staff tip sits at x99 in all 8 frames (no lag); lantern bobs in phase with the body everywhere, so it gives none of the follow-through the scarf gives the Newcomer; roll carries a rigid horizontal staff through the ball; hurt knock-back is about 2 px (Newcomer crumples 10 px); attack 3 has no wind-up. |
| 10 | Originality and world fit | 8 | Lantern-bearer is a lovely fit for "the player carries the warm light"; herb satchel and moss belong to the world. Pointed hood plus purple robe drifts towards stock fantasy witch. |
| | **Overall** | **7.0** | Below bar; criteria 7 and 9 at 6. |

### Per animation group

| Group | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | Overall |
|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|
| Locomotion (idle, run, jump, fall, land, double jump, air dash, roll) | 7 | 7 | 7 | 8 | 7 | 7 | 6 | 7 | 5.5 | 8 | **6.95** |
| Attacks (attack 1 to 3, heavy) | 7 | 7 | 7 | 8 | 7 | 7 | 6.5 | 7 | 7 | 8 | **7.15** |
| Cast | 6 | 7 | 7 | 8 | 6.5 | 7 | 6.5 | 7 | 6 | 8 | **6.9** |
| Hurt and death | 7 | 6.5 | 7 | 8 | 7 | 7 | 6 | 7 | 6.5 | 8 | **7.0** |

Notes by animation: air dash and jump are the best locomotion (cloak trails well); roll is the
weakest (staff does not rotate). Attacks 1 and 2 have good anticipation and clean Candle arcs;
heavy is the strongest strip. Death reads well (kneel, collapse, staff falls) but the lantern stays
lit to the last frame.

## Hedge Witch: fixes to reach 8

Coordinates are cell-local (x, y) in the 128 x 80 frame, frames counted from 0.

1. **Lift the body values (criterion 7).** Swap the cloak's lit planes from L1 to L2 and put
   L3 on the upper planes (hood crown, shoulder, top of the cloak's back fold), keeping L1 only
   for the undersides and inner hem. Lift the dress mid from A1 to A2 and use A1 only below the
   satchel and in the skirt folds. Target: no more than 35% of non-Ink pixels at L1 or A1 (now
   about 50%), mean luminance at least the Newcomer's 0.165.
2. **Complete the rim (criterion 6).** 1 px W6 along the outer edge of the sleeve and shoulder
   (idle approx. x61 to 66, y42 to 50) and down the cloak's back edge to the satchel (approx.
   x50 to 52, y40 to 62), in every frame; replace the A3 arm highlight with W6 where it touches
   the silhouette edge.
3. **Idle that breathes (criterion 9).** Rebuild idle from frame 0: keep the hood shape fixed
   and move only the shoulders and hood 1 px down on frames 2 and 3, back on 4 and 5; swing the
   lantern 1 px out and back over the 6 frames, half a cycle behind the body. No frame-to-frame
   change should exceed about 120 px, and the hood tip must not be redrawn.
4. **Lantern as the secondary motion (criterion 9).** In run, jump, fall, land and all attacks,
   lag the lantern 1 to 2 frames behind the staff tip (it is on a hinge): in run, offset it
   1 px back on the up-beat frames 2 and 6, forward on 0 and 4; let it swing past the stop on
   attack recovery frames. This is her equivalent of the Newcomer's scarf.
5. **Run stride (criterion 9).** Show legs: cut the skirt hem 2 to 3 px higher on the
   leading leg on contact frames (0 and 4) so a boot and shin read, and let the staff tip move
   with the body (currently fixed at x99 in all 8 frames). Raise the staff to a 30 degree carry
   so it reads as carried, not levelled like a lance.
6. **Roll (criterion 9).** Frames 1 to 4: rotate the staff with the ball (horizontal, 45, vertical,
   135 degrees) or tuck it tight along the back so it does not read as a skewer; drop the stray
   crook pixel cluster above the ball on frame 2.
7. **Hurt (criterion 9).** Frame 1: push the whole figure 4 px back and tip the head 2 px back;
   frame 2: crouch 4 to 6 px lower, as the Newcomer does.
8. **Attack 3 wind-up.** Frame 0: draw the staff pulled back 4 px behind the hip, lantern
   trailing, so the lunge has anticipation per 5.4.
9. **Cast (criteria 1 and 9).** Remove N8 from the sparkles (use W6 core with A3 crosses) so the
   Gold/Spark/Candle trio stays the d20's. Add 2 px of body anticipation on frame 0 (knees
   bend, staff dips) and lift the heels on frame 2.
10. **Cleanliness at overlaps (criterion 5).** Double jump f0 and f1, x53 to 64, y53 to 66:
    redraw the hand-on-staff and satchel as two clean clusters of at least 2 px, Ink gap
    between staff and satchel. Herb sprigs: make each sprig 2 px wide or merge into one
    L3/L2 tuft.
11. **Mould Caster separation (criterion 2).** Keep her hood tip curled and flopped forward
    in every frame (it is lost in idle frames 2 to 4 and at 50%), and keep the lantern above the
    head line in idle so the staff and light, not the hood, are what the eye gets first.
12. **Decisions needed, not pixel fixes.** (a) Staff baked into locomotion versus 5.5: art
    director and gameplay decide. (b) Arcane ramp as costume: either accept it as her Wits
    coding and make sure Blink VFX gets a Candle core when she casts it, or move the dress to
    a W2/W3 brown and keep purple to trim. (c) The Oak Staff icon should become a crook with a
    hanging lantern so icon and hero agree.
13. **Death story beat (criterion 10, optional for 8, needed for 9+).** Last two frames: the
    lantern flame goes F6 to F5 to Ash N5 (out).

## Weapon icons: scores

Still assets: overall is the mean of criteria 1 to 8 and 10.

| # | Criterion | Chain flail | Rapier | Cleaver |
|:-|:-|:-|:-|:-|
| 1 | Palette | 7 | 7 | 8 |
| 2 | Silhouette | 6 | 8 | 8.5 |
| 3 | Scale and technical | 7 | 7 | 7 |
| 4 | Outline | 5 | 7 | 7 |
| 5 | Cleanliness | 5 | 7 | 7 |
| 6 | Light and form | 7 | 7 | 7 |
| 7 | Value in context | 6 | 7 | 7.5 |
| 8 | Set consistency | 7 | 8 | 8 |
| 10 | Originality and world fit | 7 | 7 | 8 |
| | **Overall** | **6.3** | **7.2** | **7.6** |

**Chain flail.** At 1x it reads as a morning star on a rod: the "chain" (x7 to 10, y10 to 16)
is a rigid straight 2 px steel bar. The head's underside is ragged with an unoutlined hole.
**Rapier.** Swept hilt reads, and the bow separates it from the spear. The knuckle bow in W3/W4
reads as wood, not brass; the grip's alternating b/c pattern reads as dither.
**Cleaver.** Strongest of the three: unmistakable shape, and the hanging hole is a good
butcher's detail. Let down by a 1 px hole and a broken edge highlight.

## Weapon icons: fixes to reach 8

Coordinates (x, y) in the 24 x 24 icon.

**Chain flail**
1. Redraw the chain from (11, 11) to (7, 15) as 3 alternating links with a slight downward sag:
   a 3 x 2 ring (N6 with an Ink centre), then a 2 x 2 side-on link (N5), repeated, each link
   Ink-outlined. Leave a visible 1 px gap between the last link and the head so it reads as
   hinged.
2. Close the hole at (17, 10): fill with N4 or make it a deliberate 2 x 2 with Ink rim.
3. Delete the orphan Ink pixels at (8, 12), (10, 12), (16, 12), and at (12, 2), (14, 2); redraw
   the top spikes as 2 px tall triangles (Ink tip, N7 base) instead of lone Ink pixels.
4. Rebuild the head's underside (rows 10 and 11) as a closed curve with Ink on the outside and
   2 to 3 short spikes on the lower-right so the ball is spiked all round, not only on top.
5. Shadow half: replace most N4 (19 px) with N5, keep N4 for a 2 to 3 px core in the lower
   right, so the head holds on Soot panels.
6. Remove the single steel pixels in the handle at (6, 18) and (5, 19); if they are a ferrule,
   make it a full 2 px band across the handle at rows 17 to 18.

**Rapier**
1. Knuckle bow and quillons: recolour to brass (W5 lit, W4 mid, W3 only on the underside) or
   steel (N7, N6); the current W3 line at (12, 17) to (12, 20) and along row 21 reads as wood.
2. Grip (rows 15 to 19): replace the b/c alternation with a 2-tone diagonal wrap in clusters of
   2 (cc then bb), or a plain W2 grip with W3 top edge.
3. Pommel: add an Ink pixel under (4, 23), or move the whole icon 1 px up so the outline closes
   inside the canvas.

**Cleaver**
1. Hanging hole at (16, 3): widen to 2 x 2 at (16, 3) to (17, 4) with Ink on its lower-right
   edge, or remove it; a 1 px hole is noise at 1x.
2. Edge highlight: the N8 run down the right edge stops at (15, 13) and restarts as a detached
   2 px nub at (12, 14) to (13, 14). Join them along the bottom edge with N8 (one continuous
   lit edge) or delete the nub.
3. Choose one light: keep N8 for the cutting edge only and change the upper-left N7 border
   (rows 3 to 9) to N6, so the blade is not lit from two sides.
4. Shift the icon 1 px down (bbox currently rows 0 to 21) to sit centred like the siblings.
5. Optional for 9: add a W5 bolster (2 x 2) where the handle meets the blade at (8, 12).

## Set-level note

Section 7 says icons are 16 x 16 with at most 8 colours. Weapon icons are 24 x 24 and two
existing icons already use 9 and 10 colours, so I have not failed the new icons on colour
count alone, but the bible and the set disagree and the art director should amend one or
the other.
