# Critic B, round 1: Hedge Witch and three weapon icons

Reviewer stance: player-facing, pixel-art background. I judge what reads at 1x in a fight first, then what holds up at 4x.

Standard used: `design/art/art-bible.md` (4.1 to 4.6, 3, 5.1 to 5.5, 7, 8.2, Appendix A), the shipped Newcomer (`assets/art/sprites/newcomer/`), the five shipped weapon icons, and the Mould Caster (`assets/art/sprites/mould_caster/`) as the nearest Act 1 neighbour.

What I looked at: all 15 source strips at 1x and at 4x to 10x (rendered myself from the PNGs, not only the supplied evidence), the supplied contact sheet, Act 1 and tavern lineups, the 1x Act 1 scene and the silhouette sheet; the three new icon PNGs dumped pixel by pixel with palette IDs; all eight weapon icons side by side at 1x, 3x and 12x.

Coordinates below are `(x, y)` inside one 128 x 80 frame (sprites) or the 24 x 24 icon, origin top left. Frames are counted from 0.

## Verdict in one line

Neither asset ships yet. The Witch is close (7.7): she is a different person at a glance, she belongs to the world and the lantern is a lovely idea, but the light combo lacks weight and one smear points the wrong way. The flail fails on silhouette (it reads as a mace); the rapier and cleaver are fixable in an hour each.

## Measured facts

| Check | Result |
|:-|:-|
| Canvas, anchor, frame counts | 128 x 80, anchor (64, 79), same 15 animations and frame counts as the Newcomer; `sprite.json` timings identical to the Newcomer's and to 5.5 |
| Standing height | Hood top at y 32, soles at y 79: 48 px. Correct. Staff and lantern rise to y 24 in idle (fine, it is a prop) |
| Alpha | Binary (0 / 255) in every strip and icon |
| Palette | Every pixel in the master 32; no accent ramp; 18 to 20 colours per strip. Icons 9 colours each (set siblings use 8 to 10) |
| Reserved d20 trio (Principle 2) | Gold F5, Spark F6 and Candle N8 appear together in attack1 f1, heavy f2 and f3, and cast f1 (lantern flame plus Candle smear or sparkle) |
| Red | No F3 anywhere. Good |
| Cleanliness | 2 fully isolated pixels across all strips (attack1, attack2); 40 single-pixel colour clusters per 1000 px against the Newcomer's 48, so she is at least as clean as the shipped hero |
| Run cycle | Frames 0 to 3 and 4 to 7 are near copies (diff 123 to 142 px per pair). Lantern centroid moves at most 2 px over the whole cycle |
| Attack 2 smear | Candle arc spans x 35 to 78 in a figure centred on x 64 that faces right: the arc sits mostly behind her |

## Hedge Witch: overall scores

| # | Criterion | Score | Why |
|:-|:-|:-:|:-|
| 1 | Palette discipline | 8.0 | Moss L1 to L3 cloak, Arcane A1 to A3 robe (a nice nod to Wits), Oak staff, Straw rim. Docked for the F5 + F6 + N8 trio in four frames |
| 2 | Silhouette and readability | 7.5 | Crook staff with hanging lantern is a strong, unique dominant trait at 1x and 50%. But a green hooded triangle in Act 1 shares part of the Mould Caster's dominant trait (Section 3 forbids shared traits in one room); purple and lantern are what separate them |
| 3 | Scale, grid and technical | 8.5 | Exact height, canvas, anchor, naming, binary alpha. Staff is baked into locomotion (5.5 says locomotion is drawn without the weapon and carries a hand anchor); acceptable only if she is staff-locked by design |
| 4 | Outline and line quality | 8.0 | Clean Ink outline, steady curve steps on hood and cloak. A few Ink interior separators between arm, satchel and robe |
| 5 | Pixel cleanliness | 8.0 | Measured cleaner than the Newcomer. Heavy f4 sparks and cast f2 ring use 1 px specks |
| 6 | Light, form and material | 7.0 | Top key consistent. Robe skirt is two flat A1 / A2 slabs with no fold, so the lower half reads as a purple block. Rim stops at hood and front shoulder; the back of the cloak gets L3, not Straw. Five materials (cloak, robe, skin, wood and leather, lantern metal) against the limit of four |
| 7 | Value in context | 7.5 | At 1x in Act 1 the lantern and purple pop; the L2 cloak mass is only about 2.4:1 against N3 wall, so the back half of her sinks and the Straw rim does all the work |
| 8 | Style and set consistency | 8.0 | Same head-to-body ratio, rendering and smear language as the Newcomer. Colour blocks are larger and less anatomical, which suits a robed figure |
| 9 | Animation | 6.5 | Timings exact. Weight is uneven: heavy, cast and death are good; light combo and run are stiff (detail below) |
| 10 | Originality and world fit | 8.0 | The lantern literalises "the hero carries the warm light"; the lantern going out in death is real story. The green pointed hood that droops back at the tip is the generic part and leans towards a familiar green-capped hero look |
| | **Overall (mean)** | **7.7** | Below 8.0. No criterion below 6 |

## Hedge Witch: per animation group

Columns are criteria 1 to 10. Criterion 3 and 8 barely vary between groups, so read the "Why" column for what moves the score.

| Group (anims) | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | Overall | Why |
|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-|
| Idle | 8.5 | 8 | 8.5 | 8 | 8.5 | 7 | 7.5 | 8 | 6.5 | 8 | **7.85** | Appealing key pose. Frames 1, 3, 4 change only 45 to 60 px; the lantern moves 1 px. Breathing barely reads and nothing hangs or sways |
| Locomotion (run, jump, fall, land, double jump, air dash, roll) | 8.5 | 7.5 | 8.5 | 7.5 | 8 | 7 | 7.5 | 8 | 6 | 8 | **7.65** | Run is a 4-pose cycle played twice with a frozen upper body and a lantern locked to the staff. Roll keeps the staff rigidly horizontal through the ball (reads as a skewered ball). Air dash f1 cloak is a flat 30 px slab with a ruler-straight top edge. Jump and double jump (with its Straw ring) are good |
| Light combo (attack 1, 2, 3) | 7.5 | 7 | 8.5 | 8 | 8 | 7 | 7.5 | 8 | 5.5 | 7.5 | **7.45** | Attack 2 smear is behind her. Attack 3 has no anticipation and f1 to f2 differ by 477 px, so the thrust does not snap. Feet stay planted with no weight shift in attacks 1 and 2: arms-only swings |
| Heavy | 7.5 | 7.5 | 8.5 | 8 | 7.5 | 7.5 | 8 | 8 | 7.5 | 8 | **7.80** | Best attack: crouch, raise, Candle flash on frame index 2 as 5.5 asks, smear, ground slam with impact sparks and a hold. F1 shows the back of the hood, so for 90 ms she seems to turn away from the enemy |
| Cast | 7 | 8 | 8.5 | 8 | 8 | 7.5 | 8.5 | 8 | 8 | 8.5 | **8.00** | Clear raise of the lantern, round player-owned ring, Arcane sparkles for Wits. Uses the reserved trio |
| Hurt | 8.5 | 7.5 | 8.5 | 8 | 8.5 | 7 | 8 | 8 | 7 | 8 | **7.90** | Full Candle flash on f0 as specified. Knock-back on f1 is about 2 px of lean; it should be a clear recoil |
| Death | 8.5 | 8 | 8.5 | 8 | 8 | 7 | 7.5 | 8 | 8 | 9 | **8.05** | Kneel, slump, lantern goes out to Ash. The best storytelling beat in the set. Final pose reads as a green log at 1x but that is acceptable for a corpse |

Mean of groups is 7.81, consistent with the 7.7 whole-asset score once the light combo's weight in actual play is taken into account (it is what the player sees most).

## Hedge Witch: fixes to reach 8

In priority order. Items 1 to 4 are what I need to see to move above 8.

1. **Attack 2 smear on the wrong side (f1).** The arc spans x 35 to 78; move it in front. Redraw it as a rising crescent from about (52, 72) under her front foot sweeping up through (88, 52) to the lantern at about (92, 30), 3 px thick at the middle tapering to 1 px at both ends, N8 core with a W6 inner edge as in the Newcomer's smears. Nothing Candle behind x 60.
2. **Attack 3 needs an anticipation and a snap.** f0: pull the staff back so the lantern end sits at about x 80 (not x 95) and lean the torso back 2 px; drop the front heel 1 px. f2: do not keep the full-extension pose from f1; pull the staff back 3 to 4 px and let the lantern swing 2 px downward and back. That 4 px out-and-back is what sells a jab.
3. **Weight in attacks 1 and 2.** Feet are identical in all four frames. On each smear frame push the front boot 2 px forward and drop the hip 1 px (move everything above y 60 down 1 px), then recover on f3. Let the cloak hem flare 2 to 3 px behind on the smear frame and settle 1 frame later.
4. **Run cycle.** Make frames 4 to 7 the other stride (swap which boot leads and which cloak fold is forward), not a near-copy of 0 to 3. Give the lantern a 2-frame lag: it should hang 2 px behind the crook on contact frames (0, 4) and 1 px ahead on passing frames (2, 6), so it reads as a lantern rather than a fixed knob. Bob the hood 1 px on passing frames.
5. **Reserved trio.** On attack1 f1, heavy f2 and f3 and cast f1, drop the lantern's F6 core to F5 for that frame (F5 over F4 still reads as flame), or make the cast sparkles A3 and W6 instead of N8. Principle 2 keeps Gold, Spark and Candle together for d20 moments only.
6. **Heavy f1.** Keep her face in profile: show the 4 px Tan face block and the eye at around (72, 30) while the staff rises, instead of the back of the hood. The rest of the heavy is good.
7. **Skirt form.** Add one diagonal fold in A1 from roughly (66, 60) to (70, 74) and a 2 px A3 highlight on the forward thigh at the top of the skirt, so the skirt stops reading as two flat slabs. Same edit in every frame where the skirt shows (it is the largest purple area on screen).
8. **Rim.** Continue the Straw W6 rim along the top of the cloak's back edge and the top of the staff crook in idle, run and the attack rest frames (4.6.3). Today it stops at the shoulder, and that back half is exactly what sinks into the Act 1 wall.
9. **Idle.** Let the lantern sway 1 px left and right over the 6 frames (on frames 1 and 4) and rise the shoulders 1 px on frames 2 and 5. Today it is almost a still.
10. **Roll.** On frames 1 to 4 tilt the staff 1 step per frame (horizontal, then about 30 degrees, then vertical behind the ball, then back) or tuck it under the ball so it stops reading as a rod through her.
11. **Air dash f1.** Break the cloak's flat top edge into a 3-step wave (runs of 6, 4, 6 px dropping 1 px each) with one L3 highlight cluster; it currently reads as a plank.
12. **Hurt f1.** Push the head and hood back 3 px and the staff 2 px back so the recoil reads at 1x.
13. **Mould Caster separation (optional but cheap).** Keep the purple robe front visible in every frame (it is the separator), and consider a 1 to 2 px Honey or Straw herb bundle hanging from the satchel at about (56, 50) to make the satchel read at 1x; at present the satchel is a brown smudge and the brief names it.

## Weapon icons: scores

| # | Criterion | Chain flail | Rapier | Cleaver |
|:-|:-|:-:|:-:|:-:|
| 1 | Palette discipline | 8.0 | 7.0 | 8.5 |
| 2 | Silhouette and readability | **5.0** | 7.0 | 7.0 |
| 3 | Scale, grid and technical | 8.0 | 8.0 | 8.0 |
| 4 | Outline and line quality | 7.0 | 8.0 | 8.0 |
| 5 | Pixel cleanliness | 6.0 | 6.5 | 7.0 |
| 6 | Light, form and material | 7.0 | 7.0 | 8.0 |
| 7 | Value in context | 7.0 | 7.5 | 8.5 |
| 8 | Style and set consistency | 8.0 | 8.0 | 7.5 |
| 10 | Originality and world fit | 6.0 | 6.5 | 7.0 |
| | **Overall (mean of 9)** | **6.9** | **7.3** | **7.7** |
| | Ship? | No (criterion 2 below 6) | No | No |

All three share the set's bottom-left to top-right diagonal, 1 px Ink outline, binary alpha and master palette. Good.

### Chain flail (6.9): reads as a mace or morning star at 1x

- The "chain" from (9, 11) to (6, 16) is a continuous 2 px N6 / N5 shaft. With no gaps it is a haft, so the icon says mace. This is the dominant trait and it is missing.
- Pinhole: (17, 10) is transparent inside the ball, surrounded by N4.
- Stray Ink nubs that are not spikes: (12, 2), (14, 2), (8, 12), (10, 12), (9, 11).
- Only 3 to 4 irregular spikes; at 1x the head reads as a lumpy rock.

Fixes:
1. Rebuild the chain as 3 links with a slight sag between the handle top at (7, 16) and the head at (11, 11): alternate a 2 x 2 ring (N6 with an N1 centre pixel) and a 1 x 2 side-on link (N5), leaving 1 px of transparency between the handle cap and the first link. Let the chain bow 1 px downward and to the right so it visibly hangs.
2. Fill (17, 10) with N4.
3. Delete the Ink nubs at (12, 2), (14, 2), (8, 12), (10, 12). Re-outline where needed.
4. Give the ball 6 evenly spaced spikes (up, up right, right, down right, down, left), each a 1 x 2 N7 or N6 tip with Ink around it, so the head reads as spiked rather than lumpy. Keep the ball 9 to 10 px across.

### Rapier (7.3): the hilt looks wooden

- Knuckle bow and swept guard, (12, 14) to (16, 19) and the bar on row 21, are W3 / W4 oak. A rapier's hilt is steel or brass. In brown at 1x the guard reads like a bow or a slingshot frame rather than a swept hilt.
- Grip rows 15 to 19 alternate W2 / W3 / W2 per pixel: checkerboard noise (8.2 banding and noise).
- Only one quillon, at (8, 11), as single W5 pixels at (8, 11) and (9, 12).

Fixes:
1. Recolour the knuckle bow and the row 21 bar to steel N5 (shadow) and N6 (body) with N7 on the top-facing pixels, or to brass W5 with W6 highlights. Steel matches the blade and the set; brass gives it character. Either reads as metal.
2. Grip: replace the checker with two solid diagonal bands, W3 on the upper-left edge, W2 on the lower-right, and one W4 wrap pixel every third step.
3. Add the opposite quillon: a 2 px N6 stub at (13, 13) to (14, 14) so the cross reads, and make the existing one a 2 px N6 / N7 cluster rather than W5 singles.
4. Thin the outer third of the blade (rows 1 to 6) from 3 px to 2 px (drop the N5 column) so the blade visibly tapers. That taper is what separates it from the shortsword at 1x.

### Butcher's cleaver (7.7): strongest of the three, but reads as a spade

- The handle axis (x + y about 21) runs through the centre of the blade, so the blade sits symmetrically on the handle: a shovel or spade, not a cleaver. A cleaver's spine continues the line of the handle's top edge and the blade hangs off one side.
- The far end tapers to a point at (15, 0) via rows 0 to 3 (runs of 1, 2, 3). A cleaver's far end is square.
- 1 px hole at (16, 3): reads as noise, not a hanging hole.

Fixes:
1. Shift the whole blade 2 to 3 px towards the lower right (perpendicular to the handle) so the spine (N7 line, currently (15, 1) to (6, 9)) continues straight on from the handle's upper edge at about (7, 12). The cutting edge with its N8 line then sits well below the handle line, which is the cleaver read.
2. Square off the far end: replace the 1, 2, 3 taper on rows 0 to 3 with a straight edge one pixel step from the corner (one chamfer pixel only).
3. Make the hanging hole 2 x 2 (N1 rim, transparent or N3 centre) near the spine at the far end, about (15, 4) to (16, 5).
4. Optional world fit: one 2 px F1 Wine stain on the edge near (17, 9). It hints at the butcher without using Blood F2 (sparse) or hostile Ember red.

## What I need to see next round

- Witch: attack 2 smear moved in front, attack 3 anticipation and snap, a stride step in attacks 1 and 2, a true 8-frame run with a lagging lantern, trio removed. GIFs at 4x of those five, plus the Act 1 1x scene again with the Mould Caster in the same frame.
- Icons: all eight at 1x on the actual HUD slot background, plus the three new ones at 12x.
