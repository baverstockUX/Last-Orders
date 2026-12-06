# Art critic B, round 2: run map (the cellar cutaway)

Critic B: a player seeing the game fresh. Judged against the art bible (sections 3, 4, 5.1, 5.5, 7, 8, Appendix A), the shipped bar (tavern, title far, Act 1 backgrounds, Newcomer, Cellar Grunt) and `design/gdd/run-map.md` "Presentation: the cellar cutaway". Evidence: `production/qa/evidence/art/map/round2/` (in-game shots at 1x and 3x, sheets), all 25 PNGs in `assets/art/map/` (not `_src`), plus four extra in-game shots I took myself (unlit "?" rows, the dark lair, the Act 2 lair, two reachable chambers in Act 2), kept in `/tmp/critic_map_B/`. I read no maker notes, report or other critic file.

## 1. Overall

**Lane overall: 8.0 (mean of the eight rows below). Not ready to ship.** The ship rule applies to each asset, and three rows fall short of 8.0: the hero map figure (7.2), the legend and pips (7.8) and the map as a whole screen (7.7). No criterion is below 6, but three sit exactly at 6 on the hero.

Palette check: **passed.** Every file uses the master 32 plus at most one accent ramp (M for Act 1, T for Act 2, V for Act 3; the campfire uses H, which is allowed on Hearth nodes). Alpha is binary (0 or 255) in all 25 files. Names follow 8.4. Flame and run timings match 5.5 and section 6 (flames 10 fps = 100 ms, run 12.5 fps = 80 ms).

## 2. Scores

Criteria from Appendix A: 1 palette, 2 silhouette and readability, 3 scale, grid and technical fit, 4 outline and line, 5 pixel cleanliness, 6 light, form and material, 7 value hierarchy in context, 8 style and set consistency, 9 animation (animated assets only), 10 originality and world fit.

| Group (files) | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | Overall |
|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|
| Chambers (`prop_map-chambers_act1/2/3_264x108`) | 8.5 | 8 | 9 | 8.5 | 8.5 | 8 | 8 | 8.5 | n/a | 8.5 | **8.4** |
| Lair and vault (`prop_map-lair_act1/2/3_384x76`, `prop_map-final-hand_act3_192x60`) | 8 | 7.5 | 9 | 8.5 | 8.5 | 8 | 7.5 | 7.5 | n/a | 8.5 | **8.1** |
| Flames (`vfx_map-campfire_strip08`, `-brazier_strip06`, `-candle_strip06`) | 8.5 | 8 | 9 | 8 | 8.5 | 8 | 8.5 | 8 | 7.5 | 7.5 | **8.2** |
| Legend and pips (`icon_map-chambers_160x16`, `icon_map-rewards_96x12`, `prop_map-marks_84x12`) | 8 | 7 | 8.5 | 8 | 8 | 7.5 | 7.5 | 8 | n/a | 8 | **7.8** |
| Act sign and card (`ui_map-act-sign_act1/2/3_232x54`, `ui_map-act-card_act1/2/3_328x78`) | 8.5 | 8 | 9 | 8.5 | 9 | 7.5 | 8.5 | 8.5 | n/a | 8.5 | **8.4** |
| Side card vignettes (`ui_map-vignettes_act1/2/3_1332x76`) | 7.5 | 8 | 9 | 8.5 | 8.5 | 8 | 8 | 8.5 | n/a | 8.5 | **8.3** |
| Hero map figure (`char_newcomer-map_idle/run/fall`) | 8.5 | 7 | 8 | 6 | 6 | 7 | 6 | 7.5 | 7.5 | 8 | **7.2** |
| The map as a whole screen (in game, Acts 1 to 3) | 8 | 8 | 7.5 | 7.5 | 8 | 6.5 | 7 | 8 | n/a | 8.5 | **7.7** |

Measurements behind the scores:

- Isolated single pixels (no same-colour 8-neighbour): chambers 1.5 to 1.7%, lairs 1.3 to 1.6%, vignettes 0.6 to 0.7%, signs and cards 0.3 to 0.6%. The shipped Newcomer run strip is 1.9% and the Cellar Grunt idle 1.1%, so these sit on the bar. The hero map figure is **7.8%** (226 of 2916 opaque pixels in the run strip; idle 4.8%, fall 6.4%).
- Outer outline: the shipped Newcomer run strip has 0 non-Ink pixels on its outer edge (of 1516). The map figure has 8 (idle), 13 to 19 per run frame and 11 to 20 per fall frame, nearly all Straw W6 rim or Tan W4 sitting on the edge with nothing outside them.
- Hero in context: in `map_act1_lair_lit_braziers_1x.png` the hero's Ink outline renders as `#55522F` against the lit wall `#665D38`, a luminance contrast of **1.2:1** (4.5 asks for 3:1). The darkest pixel in the hero's box in all four 1x map shots is `#3F3122` to `#534429`: Ink never reaches the screen inside the lantern pool.
- Legend icons: all 10 have 3 to 8 colours and a full Ink outline (52 of 54 edge pixels or better).

## 3. First read at 1x, as a player

The cutaway works. In the first second I see a slice of earth with little rooms, a lit figure with a lantern, and a gold-framed room with a bobbing arrow: "I am here, that is where I am going." The gold footprints down the stairs confirm the route, the left gauge says row 3 with a candle stub, the strip says "Act I, row 3", and the parchment card on the right names the room and tells me "Down the stairs". The bottom hint strip ("Choose path", "Enter Go", "Esc Pause") is quiet and readable. It no longer reads as a node chart from another game; it reads as the cellar under the Flagon.

Every lit chamber type reads at 1x without the legend: crossed swords on a shield, a skull door in a gold rim, a glowing "?" lantern with a die beside it, a striped stall with a hooded keeper, a campfire, a banded chest. Greyed rooms read as "out of reach", and spent rooms tell a small story (a shield dropped on the floor, an open door, a shuttered stall, an empty chest, a chalk tally on the wall). The lair is unmistakable: a jagged cave, braziers, banners, a padlocked door and the boss's name in red. The Final Hand vault, a round velvet door sealed with three dice, is the best single image in the set.

What trips me up:

1. **The lantern pool looks hazy, not lit.** The area round the hero is washed olive; the hero and the room he stands in lose their dark edges. My eye still finds the hero (the light is centred on him), but he looks out of focus next to the crisp chambers further away.
2. **The hero stands inside the ladder** in three of the four map shots: oak rails run through a figure whose scarf and skin are the same honey hue, and the lantern floats beside him with no hand holding it.
3. **Two ghost silhouettes do not read**: a greyed Hearth is a low grey lump (Act 2 row 5 left, Act 1 row 7 left and right), and a greyed Event turns into a rounded tombstone with a "?", which reads as a grave.
4. **Act 3 gets busy**: four rooms a row, long shallow crawl tunnels drawn as railed planks, and two shafts off the landing whose ladders start halfway down.
5. **Two reward pips** on the card are puzzles: the Hearth "Heal 30%" heart reads as a chilli, and the "Relic" amulet reads as a potion.

## 4. What works

- **Meaning never rests on colour.** Six chamber silhouettes that differ in width, height and outline (X, tall arch, slim post, wide stall, low fire, box), all identifiable as Ink silhouettes at 1x. Semantic colour is right: Ember red F3 only for hostile eyes (Elite skull, boss slot, the watching eyes in the Fight card), Gold F5 for the Elite rim and the reachable outline, Lichen L3 for the heal plus.
- **Three readable states per chamber** (lit, spent, ghost) that are story, not just tint: the Fight shield on the floor with peg marks where the swords hung, the Elite door left open, the Hearth smoking, the chest open and empty.
- **Per-act identity with one shared kit**: Cellar Mould on Act 1 chests and walls, teal awning and seepage in Act 2, velvet swags, a diamond shield and gold studs in Act 3. Act emblems on signs and lairs (cellar key, drowned bell, cut gem) are a lovely touch and the bell over water ripples hints at the Choirmaster.
- **Clean, hand-made pixel work** in the props, signs and vignettes: clusters of 2 px or more, top light, no pillow shading, cleanliness on the shipped bar.
- **The hanging act sign** (oak plank on an iron rod between two lanterns, chamfered corners with gold studs) matches the tavern's language and swings in without an alpha fade.
- **The Final Hand vault**: perfect symmetry, dice, velvet and gold, exactly the Act 3 shape language; the opened black ring after the Champion is a strong payoff.
- **Lighting concept**: the lantern pool, the next row lit and the row after dimmer, the unlit "?" rooms and the boss name glowing out of the dark all serve the GDD's lantern fantasy.
- **The hero is at 1x** on the same pixel grid as every prop, with the Newcomer's palette and amber scarf, and an 8-frame run with a trailing scarf at the bible's 80 ms.

## 5. Fixes, ranked by how much each raises the score

### Must fix to reach 8

1. **Stop the lantern light lifting Ink (whole screen and hero; about +0.35 on the screen, +0.3 on the hero).** In `src/run/map/canvas_map_cutaway_light.gdshader` the warm tint is alpha-mixed over fully lit pixels at up to 50% (`float wa = clamp(warm_a, 0.0, MAX_WARMTH) * (1.0 - dark);`), which turns Ink N1 into `#55522F` inside the pool. Tint the darkness only: change the factor to `* dark` (or cap `MAX_WARMTH` near 0.15) so lit pixels keep their source colours and the warm colour lives in the shadow bands. Then, in `src/run/map/map_view.gd` `_build_layers()`, add `_hero` after `_shade` (between `_shade` and `_marks`) so the figure is never under the overlay or its 4 x 4 dither (section 6: no dither on characters). He carries the light; he should be the cleanest thing on screen. Check: the hero's outline should measure 3:1 or better against the wall behind in `map_act1_lair_lit_braziers_1x.png` at about x 262 to 290, y 110 to 146.
2. **Close the hero's outline and clean the downscale noise (hero; +0.4).** `char_newcomer-map_idle_strip01.png`: rim or skin pixels sit on the outer edge at (14,6), (20,6), (13,7), (19,14), (11,15), (10,16), (10,20), (19,20); put Ink outside each one, or make them Ink and move the Straw rim one pixel inwards. `char_newcomer-map_run_strip08.png`: 13 to 19 such pixels per frame (frame 0: (15,9), (20,9), (14,10), (21,10), (21,12) and the scarf top run (3,13) to (6,13); frame 3: (7,14) to (10,14)). `char_newcomer-map_fall_strip02.png` frame 0: the head-top run (13,1) to (18,1) has no Ink above it. Then remove singles until the strip is under 3% isolated: the hollow Ink ring at the hip of run frame 0, (9,21) to (12,24), should be a filled W2 pouch or belt; the lone N8 at (6,27) of frame 0; the C5 and N8 specks on the torso of frame 3; speckled W6 in the hair of frames 0, 3 and 7.
3. **Give the idle a front arm and the lantern a hand (hero; +0.2).** The idle frame has no front arm, and the code-drawn lantern hangs 3 px clear of the body (lair shot, hero at about x 268 to 286), so it reads as a wall lamp floating in the air. Draw the leading arm down the front edge (about x 18 to 19, y 15 to 22) to a hand at about (19,22) and hang the lantern bail from it, or bake the lantern into the figure and make the idle 4 frames at 150 ms with a 1 px lantern swing (GDD: "a swinging lantern at the belt"; bible 5.5 idle breathing). Split the honey clump behind the shoulders, (7,16) to (10,20), into two scarf tails trailing back, so the idle no longer looks hunched.
4. **Do not park the hero inside the ladder (screen and hero; +0.15).** In `map_act1_1x.png` (x 336 to 348, y 60 to 97), `map_act2_1x.png` (x 340 to 352, y 60 to 95) and `map_act3_1x.png` (x 214 to 226, y 62 to 97) the W3 and W4 rails run through a figure of the same hue. After arriving through the hatch, step the hero 10 to 12 px off the ladder towards the vignette (the GDD's stand spot is left of the vignette), or draw the rails one step darker (W2 and W1) where they pass behind him.
5. **Fix three legend and pip glyphs (legend; +0.25).** `icon_map-rewards_96x12.png` rest pip (x 48 to 59): the plus cuts away the heart's right lobe, leaving a lopsided red shape that reads as a chilli; restore a symmetric heart (lobes at x 49 to 52 and x 54 to 57, rows 2 to 4) and put the L3 plus in its own 3 x 3 at the top-right corner, outside the heart. Relic pip (x 36 to 47): the chain loop is too small and the round red body reads as a potion; make the chain a visible V cord from the top corners and facet the gem (add an N8 glint at about (41,6)). `icon_map-chambers_160x16.png` Boss (x 96 to 111): a grey box with an orange door reads as an oven; draw the GDD's horned skull over a portcullis (1 px N5 and N6 bars with gaps) so the legend, the lair and the gauge share one sign. In the panel, give the legend rows an 18 px pitch: Hearth sits on Boss, and Elite, Merchant and Treasure touch.
6. **Finish the Act 3 landing shafts (screen; +0.1).** In `map_act3_top_sign_1x.png`, at x 142 to 167 and x 317 to 342, y 157 to 205, each shaft from the landing drops through bare dark rock with a lone orange wedge, and the ladder only starts halfway down. Run the ladder up to the landing floor, or draw these offset passages as stairs like the centre one.

### Nice to have

7. **Ghost silhouettes** (`prop_map-chambers_act1/2/3_264x108.png`, ghost row y 72 to 107). Ghost Hearth (x 176 to 219): add a grey flame shape (N5 with an N6 core, 5 x 7) or a tripod with the kettle hanging, so it keeps a vertical; at 1x it is a featureless lump. Ghost Event (x 88 to 131): keep the lantern's cap ring, handle and cage in greys instead of a rounded stele; as drawn it reads as a gravestone and changes silhouette between states.
8. **Lair to the GDD and per act** (`prop_map-lair_act*_384x76.png`). The GDD asks for a portcullis under a horned skull; the art has a padlocked plank door under a horned emblem plate. Add a small skull under the horns (or replace the plate in the gauge colours) and portcullis bars in front of the door at least in Acts 2 and 3. The Act 3 lair reuses the Act 1 oak door: make it gilded and symmetric (Gold F5 bands, diamond studs, V3 and V4 panels), as Act 3's shape language and the bible's "gilded doors" ask. The ember eyes in the door slot at (61,35) to (66,35) vanish under the darkness (my dark-lair shot); draw those four pixels on the marks layer when the lair is unlit, so the GDD's "two ember eyes in the dark" holds.
9. **Tobin's quill is missing.** The GDD says Tale-pinned chambers carry Tobin's quill; there is no quill in `prop_map-marks_84x12.png` and nothing in the map view draws one. Add a 7 x 9 quill mark (W6 and N7 vane, W3 shaft, Ink outline) at the top-right of a pinned chamber's wall.
10. **Crawl tunnels read as railings.** The long shallow passages (Act 3 rows 3 to 4 and 4 to 5; Act 1 row 4 right to row 5 left) show a plank line with posts every 20 px, which reads as a balustrade. Darken the bore (a 6 to 8 px N1 or N2 band above the walkway) and space the posts to 24 px or more.
11. **Act 3 temperature in the vignettes** (`ui_map-vignettes_act3_1332x76.png`). Section 4.4 asks for a gold key from chandeliers and cold velvet shadows; the cards are lit by a pink V5 pool. Add a small chandelier (N5 frame, F5 and F6 candles) at the top centre in place of the "II" studs and band the light pool in F5 over V3 instead of V4 and V5.
12. **Act 2 warmth.** Section 4.4: in Act 2 the only warm pixels are the player, loot and Hearth nodes, but every ladder and stair is warm oak. Use C4 and C5 iron rungs or T3 and T4 weathered wood for Act 2 passages.
13. **Event per the GDD**: add the candle the Act 3 Event has to the Act 1 and Act 2 Event post (GDD: "a question-marked notice on a post with a candle").
14. **Brazier life** (`vfx_map-brazier_strip06.png`): frames change only 5 to 17 pixels; split the tongue on frames 2 and 5 and add a 1 px Spark leaving the tip on one frame, as the campfire does.
15. **Act card font** (outside the art files): section 7 reserves Jacquard 12 for act cards; "The Cellars" is set in the UI sans. If the sans is now the game-wide choice, record that in the bible.
16. **Evidence gap**: no retained shot shows the unlit "?" rows or the lair in darkness, the states a new player sees most. Add one of each to `round2/`.

After fixes 1 to 6 I would expect the hero near 8.0, the legend near 8.0 and the whole screen near 8.1, for a lane overall of about 8.2.
