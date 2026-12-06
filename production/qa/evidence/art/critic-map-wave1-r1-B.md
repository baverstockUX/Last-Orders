# Critic B verdict: run map art (cellar cutaway), polish wave 1, round 1

Judged against `design/art/art-bible.md` (sections 3, 4, 7, 8 and Appendix A), the cutaway section of `design/gdd/run-map.md`, and the approved bar (`assets/art/backgrounds/tavern/`, `backgrounds/title/far.png`, `backgrounds/act1/`, `sprites/newcomer/`, `sprites/cellar_grunt/`). Weighting for this critic: can a fresh player tell every chamber type, where they are and where they can go at 1x, and does it match the art that already shipped.

## 1. Overall

**7.3 / 10. Does not ship at 8.0.**

- Automated palette check: **passed**. All 26 source PNGs are on the master 32 plus at most one accent ramp (Cellar Mould, Drowned Teal or Velvet per act), 0 off-palette pixels, alpha strictly 0 or 255, no isolated pixels. The d20 trio (F5 + F6 + N8 together) appears in no file.
- One criterion is below 6: the Final Hand vault, criterion 2 (silhouette and readability) at 5. That alone blocks the ship rule.
- Evidence gap: no in-game shot shows the new lair or the Final Hand vault inside the cutaway (the only lair-in-context shot, `production/qa/evidence/run/cutaway/act3_lair.png`, predates this art). Criterion 7 for that group is provisional.

## 2. Scores

Criterion 9 is scored for the flames only; every other row is the mean of nine.

| Group (files) | 1 Pal | 2 Sil | 3 Tech | 4 Line | 5 Clean | 6 Light | 7 Value | 8 Style | 9 Anim | 10 World | Overall |
|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| Chambers, 6 types x lit/spent/ghost x 3 acts (`prop_map-chambers_act1..3_264x108`) | 8 | 7 | 8 | 8 | 7 | 7 | 7 | 7 | n/a | 8 | **7.4** |
| Boss lair (`prop_map-lair_act1..3_384x76`) | 8 | 7 | 8 | 8 | 8 | 7 | 7* | 7 | n/a | 7 | 7.4 |
| Final Hand vault (`prop_map-final-hand_act3_192x60`) | 8 | **5** | 8 | 7 | 7 | 6 | 6* | 7 | n/a | 6 | 6.7 |
| **Lair and vault (group)** | | | | | | | | | | | **7.1** |
| Flames (`vfx_map-campfire_strip08`, `brazier_strip06`, `candle_strip06`) | 7 | 6 | 8 | 8 | 8 | 6 | 8 | 7 | 7 | 6 | **7.1** |
| Legend icons and reward pips (`icon_map-chambers_160x16`, `icon_map-rewards_96x12`, `prop_map-marks_84x12`) | 7 | 7 | 7 | 8 | 8 | 7 | 8 | 7 | n/a | 7 | **7.3** |
| Act sign and act intro card (`ui_map-act-sign_act1..3_232x54`, `ui_map-act-card_act1..3_328x78`) | 9 | 8 | 9 | 8 | 8 | 7 | 6 | 8 | n/a | 8 | **7.9** |
| Side card vignettes (`ui_map-vignettes_act1..3_1332x76`) | 6 | 7 | 7 | 8 | 8 | 8 | 8 | 6 | n/a | 8 | **7.3** |
| **The map as a whole screen** (`map_act1/2/3.png`, top sign and intro card shots, side card shots) | 8 | 7 | 6 | 7 | 7 | 8 | 6 | 7 | n/a | 9 | **7.2** |
| **Lane overall** (mean of the seven rows in bold) | | | | | | | | | | | **7.3** |

\* provisional: not seen in the cutaway with the new art.

## 3. First read at 1x as a player

The cutaway is a genuinely good idea and it is the opposite of a node chart: I am in a warm lantern pool with the Newcomer, the cellar goes down beneath me, and the rows I cannot see yet are dark arches with a "?". Where I am is obvious at once. Where I can go is obvious too: the reachable chamber has a thick gold outline, corner brackets, a bobbing arrow and a line of gold footprints down the ladder. In Act 1 and Act 2 I can name every lit chamber without the legend: crossed swords, a skull door, a glowing jar with a "?", a striped market stall, a campfire, a chest. The legend icons on the oak board match most of what I see. The act sign hanging in the room above, with its key, bell or gem roundels, is charming and ties the screen to the tavern.

What snags on a first look:

- My eye goes to the big Straw parchment card first, the hero second. The cutaway itself sits mostly below Dusk and feels murky next to the card.
- Ladders, ropes and the footprint trail run straight through the props. In Act 2 (`map_act2.png`, `map_side_card_boss.png`) the Merchant stall at row 4 is cut in half by a rope and a column of gold dots; the Treasure chest beside it has a rope down its left side. In Act 3 the selected Elite door has ladder rails on both sides and dots over its edge.
- The stairs read as a diagonal row of T-shaped fence posts, not steps (`map_act1.png` around x 780 to 1000, y 290 to 420).
- Act 3 is very dark. The chambers two rows ahead are barely there and passed chambers vanish (measured below).
- The hero is drawn with smaller pixels than everything around him (2 screen px per pixel against 3 elsewhere) and the ladder rails are drawn over his body.
- The intro card for Act 1 and Act 3 hangs over the right panel: its rod and right lantern sit on the parchment.
- The side card in Act 3 shows a grey stone niche while the cutaway behind it is velvet and magenta; it looks like it came from Act 1.
- Every chamber wall carries small pairs of yellow-green pixels near the ceiling (Act 1) that read as eyes in the dark. The Fight vignette uses red eye pairs on purpose, so the wall specks muddy that signal.
- The Final Hand legend shows three dice; the vault itself shows a round purple door whose "dice" are three 4 px squares that read as rivets.

## 4. What works

- **Palette discipline is exemplary.** 0 off-palette pixels in 26 files, one accent ramp per file, binary alpha, the d20 trio respected. Semantic colours are mostly right: Gold F5 rim on the Elite door (elite = gold), Ember red F3 for the Elite icon's eyes (enemy eyes), Arcane for the Event's strange light, warm loot gold on the chest.
- **Every lit chamber type has its own silhouette**, so meaning never rests on colour (GDD requirement met for the lit state): X, arched door, tall jar, wide awning, low fire, boxy chest. Measured contrast of lit props against their chamber wall in `map_act1.png`: reachable Treasure 7.9:1, Hearth ahead 6.3:1, Fight ahead 4.3:1.
- **The three states tell a story.** Spent props are not just dimmed: the Elite door stands open, the chest lid is up, the stall is shuttered, the fire is a wisp of smoke, the lair gate is open with portcullis teeth showing. Chalk tallies on visited walls. This is criterion 10 thinking.
- **The ghost (Ash) state is well judged.** Unreachable row-4 chambers sit at about 4:1 in grey, clearly "there but not for you"; passed chambers at 1.5 to 2:1, clearly behind you.
- **Act sign construction follows Section 7 to the pixel**: 1 px Ink outer, Honey W5 top highlight, chamfered corners, 3 x 3 Gold studs with a Spark pixel, act ramp only in the roundel and ribbon tails. The emblems carry the act shape language (Act 3 is a diamond).
- **Vignette storytelling**: the red eye pairs in the dark of the Fight niche ("Something growls in the dark"), the hooded keeper with glowing eyes, the kettle and bedroll at the Hearth.
- **Flame timings match the bible**: campfire 8 frames, brazier and candle 6 frames, all at 10 fps (100 ms, `src/run/map/map_art.gd` `draw_flame`), no duplicate frames in the campfire or brazier.
- **Act temperature in the cutaway is right**: Act 1 mauve and mould with a warm pool, Act 2 cold teal, Act 3 velvet with pink swags.

## 5. Fixes, ranked by how much each raises the score

### Must fix to reach 8

1. **Final Hand: make the three dice read as dice** (vault criterion 2 from 5 to 7, also 6 and 10). File `assets/art/map/prop_map-final-hand_act3_192x60.png`, lit state x 0 to 63. The seals centred at about (30,20), (22,33) and (38,33) in each 64 x 60 cell are 3 x 3 Bone squares (4 x 4 with the Ink ring) with one dark centre pixel: at 1x they are rivets. Redraw each as a 7 x 7 die in Bone (N6 shadow side, N7 face, Ink N1 outline) with clear pips (three sixes, the Croupier's "three of a kind"), set across the door's seam in a triangle with a 1 px Ink drop shadow below each. Give the disc form: V4 on the upper third, V3 middle, V2 lower third (top key light, 4.6.1), and a Pewter N6 arc on the top of the iron ring with Umbra N3 on its bottom. Replace the even ring of 1 px gold dots with four 3 x 3 diamond studs at north, east, south and west (Act 3 shape language: diamonds). Then match the side card vignette (`ui_map-vignettes_act3_1332x76.png`, panel 8, x 1036 to 1183) and make sure the legend icon (`icon_map-chambers_160x16.png`, cell 7) shows the same dice.

2. **Act 3 side card walls must be Velvet** (vignettes criteria 1 and 8 from 6 to 8). `ui_map-vignettes_act3_1332x76.png` is 89.6% neutrals and only 1.9% Velvet, pixel for pixel the same wall as Act 1 (89.7% neutrals); in `map_act3.png` the card is grey stone over a magenta cutaway. Repaint the Act 3 niche: V1 for the deep arch and outer dark, V2 for mortar and shadowed bricks, V3 for brick faces, V4 for the lit niche ellipse, with a few 1 x 2 Gold F5 vein pixels in the stone and a velvet swag across the arch as in the cutaway chambers. Optional for Act 1: add 3 to 5 Cellar Mould clusters (M2 and M3, 2 to 4 px) to the brick so it matches `backgrounds/act1/mid.png`. Delete or re-colour to Velvet the Act 1 (olive) and Act 2 (teal) Final Hand panels: the Final Hand only exists in Act 3 and belongs to the Croupier.

3. **Boss vignette crops its own identity off** (vignettes criterion 3, lair criterion 2). In all three `ui_map-vignettes_act*` files, panel 7 (x 888 to 1035), the horned act-emblem plaque is cut by the top of the panel: only the bottom of the key, bell or gem shows and the horns are gone (`map_side_card_boss.png`). Compose the boss panel so the whole plaque and both horns sit inside the 2 px frame: lower the gate by shortening the door to about 44 px and drop the banners to start at y 4.

4. **Keep passages and the footprint trail off the props** (chambers criterion 7, screen criteria 2 and 7). Seen in `map_act2.png` row 4 (rope and dots through the Merchant awning and counter, x 930 to 960; rope beside the Treasure, x 505 to 520), `map_act3.png` row 4 (rails both sides of the Elite door, dots over its right edge) and `map_act1.png` row 3 (ladder over the Fight sword tip). Reserve the prop's 44 px footprint when assigning floor and ceiling mouth slots (mouths in the outer thirds of the cavity), draw in-chamber ladder and rope segments behind the prop, and run footprints along the floor line to the mouth. This is layout code for the technical-artist, but it is the single biggest hit to "can I tell what this chamber is".

5. **The hero breaks the pixel grid** (screen criterion 3 from 6 to 8). `map_act1.png` x 975 to 1050, y 185 to 295: the Newcomer is drawn at 2/3 scale (GDD), so his pixels are 2 screen px against 3 everywhere else. Section 8.1 bans non-integer scaling and mixed pixel sizes. Either draw the 48 px sprite at 1x (chambers are 50 px tall, so this needs the stand spot moved to the floor line) or author a 1x map figure, for example `char_newcomer_map-idle_strip04.png` and `char_newcomer_map-walk_strip06.png` at about 32 px tall with Ink outline and Straw rim. Draw the ladder behind him.

6. **Act 3 is too dark to plan in** (screen criterion 7). Measured prop against wall in `map_act3.png`: Fight two rows ahead (x 850 to 980, y 690 to 810) 1.5 to 1.8:1, Elite two rows ahead (x 1200 to 1300) 1.4 to 1.7:1, passed Fight in row 3 1.2:1; Act 1 at the same depth is 3.3 to 6.5:1. The GDD promises the row after next is readable. Lift the second lantern band for Act 3 until a lit prop reaches at least 3:1 against its wall (about 25% less darkness in that band), or step the Act 3 chamber wall down less: walls on V1 and V2 swallow N4 and N5 prop tones.

7. **Act intro card overruns the side panel, and fades through the map** (act card criterion 7 from 6 to 8). In `map_act1_intro_card.png` and `map_act3.png` the card spans game x 170 to 470 while the cutaway ends at about 467; the rod and right lantern (screen x 1400 to 1445, y 345 to 380) sit on the parchment. Centre the card on the cutaway (centre x about 233 game px; 336 px with its rod leaves about 65 px each side). In `map_act2.png` it is caught at partial alpha with chambers showing through "The Drowned Cistern"; use the Section 7 swing-in (120 to 160 ms, 1 px overshoot) or a hard cut instead of an alpha fade.

8. **Fight needs mass; spent Fight needs its debris on the ground** (chambers criteria 2 and 5). Fight is the commonest chamber and the thinnest silhouette: two 1 px diagonal blades that nearly vanish when ghosted (`map_act1.png` row 3 middle, 2.0:1). Add the GDD's shield behind the crossing: a 14 x 16 heater shield, W2 and W3 wood with an N5 iron rim and Ink outline, centred on the crossing in cell 0 (about x 14 to 28, y 8 to 26) in all three states and all three acts, and the same in legend cell 0. In the spent row, cell 0, the three Ink-ringed blobs at (11 to 14, 44 to 47), (31 to 34, 44 to 47) and (19 to 24, 54 to 59) float 17 to 27 px above the floor; in game they read as floating stones (`map_chamber_states_ingame_3x.png`, VISITED; `map_act1_top_sign.png` row 1 right). If they are the pegs the blades hung on, make them pegs: 3 x 1 Ash N5 with a 1 px Umbra N3 shadow under each and two faint N4 diagonal scars where the blades were. Otherwise move them to the floor line.

9. **Campfire: lose the hazard rim and the flat core** (flames criteria 1, 2, 6, 10). `vfx_map-campfire_strip08.png` is 41% Spark F6 in one flat blob and 6% Ember red F3 on the lower edges. F3 around a bright core is the bible's enemy-hazard signature (4.3), the wrong message on the one safe chamber. Use F4 as the outer edge, F5 as the body and F6 for a core of about 20 to 25% of the area; give each frame two or three tongues (a main tongue plus side licks that alternate frame to frame) so the campfire is no longer the brazier flame scaled up. Keep F3 on the brazier at the lair, where menace is wanted.

10. **Stairs must read as stairs** (screen criteria 2 and 4). The stair passages are a 1 px stringer with T-shaped posts (`map_act1.png` x 780 to 1000, y 290 to 420): fence or railing, not steps. Draw a solid sawtooth: per step a 5 to 6 px tread with a W4 lip and a 3 to 4 px W2 riser on a W1 stringer, cut into the rock with an Ink underside, so "Down the stairs" matches what I see.

11. **Legend and pip details** (legend criteria 1, 3, 8). Merchant icon (`icon_map-chambers_160x16.png`, cell 3, x 48 to 63) uses 11 colours; Section 7 allows 8: merge the bottle green and the second awning red. The heal pip (`icon_map-rewards_96x12.png`, cell 4, x 48 to 59) is an F3 red heart; Section 4.3 gives heals Lichen L3 with a "+": add a 3 x 3 Lichen "+" badge on the heart's lower right. Elite: the legend shows a bare horned skull, the chamber shows a skull on a door; put the door arch behind the legend skull (or enlarge the skull on the chamber door) so legend and chamber match. Same for the Final Hand (fix 1).

Doing 1 to 11 should lift the groups to about: chambers 8.1, lair and vault 8.0, flames 8.0, legend 8.0, sign and card 8.2, vignettes 8.1, screen 8.1.

### Nice to have

- **Wall specks that read as eyes.** The paired 1 x 2 yellow-green pixels near each chamber ceiling in Act 1 (`map_act1.png`, for example above the row-4 Treasure, x 395 to 490, y 455) read as watching eyes. Break them into irregular 2 to 4 px mould clusters with an M3 underside, and never in horizontal pairs, so eye pairs stay reserved for the Fight vignette and the boss lair.
- **Lair: add the GDD's two ember eyes** in the dark of the gate (2 F3 pixels with an F4 glint) in the lit and ghost states, so the lair is identifiable from far away even in darkness. Widen the brazier bowls from about 4 to 7 px: the thin posts read as candlesticks.
- **Use the approved art for the room above.** The Act 1 taproom in `map_act1_top_sign.png` (fireplace, a shelf of plates) is a sketch beside `backgrounds/tavern/near.png`. A darkened crop of the approved tavern near layer above the floorboards, and of `backgrounds/act1/mid.png` above Act 2, would bind the map to the shipped look.
- **Act sign centre panel.** The 150 x 30 px centre is flat W2; for a "carved" sign, add sparse 1 px W1 grain runs (3 to 5 per panel, 8 to 20 px long) and a 1 px W1 inset line along the top inside edge, keeping the text area calm.
- **Act 2 bell roundel** (`ui_map-act-sign_act2_232x54.png`, roundels at about x 28 and x 204) reads as a face with a moustache because of the dark clapper bar and the teal wave below; drop the clapper bar to a single Ink pixel and lower the wave by 1 px.
- **Relic pip** (`icon_map-rewards_96x12.png`, cell 3) reads as a horned or rabbit head at 3x on the card; use a single chain loop and a larger gem. **Checks pip** (cell 5): fill the central triangle with Candle N8 so it reads as the d20 face from Section 7.
- **Naming.** `icon_map-chambers_160x16.png`, `icon_map-rewards_96x12.png`, `prop_map-marks_84x12.png` and the three `vfx_map-*_stripNN.png` lack the variant field of Section 8.4 (`[category]_[name]_[variant]_[size]`); add one (for example `_all_`, `_lit_`).
- **Bible housekeeping for the art-director.** Section 2's "Floor map (Ledger page)" row and Section 7's "Floor map icons (Soot ink with one colour accent)" describe the old Ledger map, not the cutaway the GDD adopted on 2026-12-06. Update them so future critics score against the current direction. I scored the icons against the GDD's cutaway direction, not the stale Ledger rule.
- **Event vignette** is a glowing "?" jar, not the GDD's "question-marked notice on a post with a candle". It reads well; either keep it and update the GDD, or follow the GDD. Just make them agree.
