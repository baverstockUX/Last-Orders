# Critic A (art director): Acts 2 and 3 art, round 1

Scope: `assets/art/backgrounds/act2/` and `act3/` (far, mid) against `act1/`; enemy sprites `drowned_thrall`, `eel_lurker`, `choir_wisp`, `siren_matron`, `hollow_cantor`, `drowned_choirmaster`, `debt_collector`, `croupiers_champion` against the shipped Act 1 enemies. Standard: art bible sections 2, 3, 4, 5, 6, 8 and Appendix A; `design/gdd/enemies.md`; `assets/art/manifest-characters.md`. Evidence used: `production/qa/evidence/art/acts23/` (in-game 1x and 3x, contact sheets, line-ups, seam crops) plus one extra in-game capture of my own (`/tmp/critic_acts_A/cantor_gallery_t5.png`). I did not read `palette_census.md` conclusions, any `check.md`, or any other critic file; every number below is my own measurement (scripts in `/tmp/critic_acts_A/`).

## 1. Overall

**7.3, does not ship at 8.0.** No asset in the lane reaches 8.0 (closest: Act 3 mid 7.9, Choir Wisp 7.9). One hard fail: `act3/far.png` uses a second accent ramp (9 Hearthlight pixels), so it fails the palette check outright. The rest is solid, coherent work that is held back by a small number of systematic problems: Act 2 and Act 3 elite and boss bodies sit at the background's value, deaths pop from standing to a flattened strip in one frame, two smear frames per swing, held near-duplicate idle and walk frames, warm brass in the cold act, and a few misreads (tentacle hair, a beard that reads as a parrot).

## 2. Scores

Criteria: 1 palette, 2 silhouette, 3 scale and technical, 4 outline, 5 cleanliness, 6 light and form, 7 value in context, 8 set consistency, 9 animation (sprites only), 10 originality and world fit.

| Asset | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | Overall |
|:-|-:|-:|-:|-:|-:|-:|-:|-:|-:|-:|-:|
| Act 2 far | 7 | 7.5 | 8.5 | 7 | 7 | 7.5 | 7 | 7.5 | n/a | 8 | **7.4** |
| Act 2 mid | 7 | 8 | 7.5 | 7.5 | 7 | 7.5 | 6.5 | 7.5 | n/a | 8.5 | **7.4** |
| Act 3 far | **5** | 6.5 | 8.5 | 6.5 | 6 | 7 | 8 | 7 | n/a | 7.5 | **6.9 (fail)** |
| Act 3 mid | 8 | 8.5 | 7.5 | 8 | 8.5 | 7.5 | 6.5 | 8 | n/a | 8.5 | **7.9** |
| Drowned Thrall | 7.5 | 6.5 | 8 | 7.5 | 7 | 7 | 7.5 | 7.5 | 7 | 7.5 | **7.3** |
| Eel Lurker | 8 | 8 | 6 | 7.5 | 6.5 | 7 | 7 | 7.5 | 7 | 7.5 | **7.2** |
| Choir Wisp | 8.5 | 7.5 | 7.5 | 8 | 8 | 7.5 | 8.5 | 8 | 7.5 | 7.5 | **7.9** |
| Siren Matron (elite) | 7.5 | 6.5 | 8 | 7 | 6.5 | 6.5 | 6.5 | 7 | 6 | 6.5 | **6.8** |
| Hollow Cantor (elite) | 6.5 | 7 | 6 | 7.5 | 7 | 6.5 | 6 | 7 | 6.5 | 7 | **6.7** |
| Drowned Choirmaster (boss) | 7 | 7 | 7 | 7 | 7.5 | 6.5 | 7 | 7 | 6.5 | 7.5 | **7.0** |
| Debt Collector (elite) | 8 | 8 | 8 | 7.5 | 7.5 | 7 | 6 | 7.5 | 6.5 | 8 | **7.4** |
| Croupier's Champion (boss) | 8 | 7.5 | 7.5 | 8 | 7.5 | 7 | 6.5 | 7.5 | 6.5 | 8 | **7.4** |
| **Set (mean of 12)** | | | | | | | | | | | **7.3** |

### Measurements behind the scores

- **Palette.** Every sprite strip and background is 0 off-palette pixels against master 32 plus its act ramp, and alpha is strictly 0 or 255 everywhere. Sprites: one accent ramp each (T for Act 2, V for Act 3). Backgrounds: `act2/far` T only, `act2/mid` T only, `act3/mid` V only, **`act3/far` V and H**: 9 pixels of H4 `#E07B23` at (4,45) (316,45) (320,45) (324,45) (635,45) (8,47) (312,47) (328,47) (631,47), the chandelier flames. That breaks the 4.2 palette lock.
- **Value cap (4.5, Dusk N4, relative luminance 0.050).** `act2/far`: 2,642 px of T3 `#175058` (0.066) above the cap, on column edges at x 0 to 40, 200 to 240, 400 to 440, 600 to 640 and on the vault caustics; light sources (T4 to T6, C6 wisps) are allowed. `act2/mid`: 4,936 px of T3 above the cap, 1,138 of them in rows 280 to 299, the ledge band directly behind enemy legs. `act3/far` and `act3/mid` stay under the cap except light sources.
- **Tiling.** All four new layers are seamless (the outer 2 columns mirror each other). Mid layers are 640 px wide where section 6 asks for 1,280 (Act 1's mid is also 640, so this is consistent with the shipped set).
- **Heights.** Thrall 47 to 48 (spec 46). Eel idle exposure 63 px above the waterline (spec: head 24 above water), cell 96 x 176 (spec 128 x 48, documented). Wisp 20 to 23 (20). Siren 81 crown to tail tip (80), 90 including the hair arcs. **Cantor 88 to 89** (manifest 76, elite band 64 to 80). Choirmaster 164 to the crown, 187 to the top of the arch collar (176). Collector 77 to 78 (76). Champion 165 to the cap (160). Every canvas equals cell times frames; names follow 8.4.
- **Body against background** (median non-Ink body luminance against the act's far plus mid directly behind, averaged over three stage positions): Grunt 2.8:1, Brute 2.5:1, Warden 1.65:1 (shipped); Thrall 2.6, Eel 2.0, Wisp 5.8, **Siren 1.27, Cantor 1.15, Choirmaster 1.22, Collector 1.04, Champion 1.07**. All rims clear 3:1 (6.6 to 11.5:1), so the 4.5 rule is met on paper, but the elites and bosses of both acts read by outline and rim alone.
- **Smears.** Shipped siblings carry one smear frame per swing (Grunt, Brute, Warden: attack frame 0 only). Thrall, Siren, Cantor and Collector have Candle smears on attack frames 0 and 1; Choirmaster and Champion carry act-colour smears on two frames.
- **Deaths** (bounding height per frame). Shipped: Grunt 43, 30, 26, 20, 15; Warden 148, 134, 104, 93, 91, 60, 54. New: Siren 74 to 17, Cantor 72 to 28, Choirmaster 145 to 58, Collector 52 to 13, Champion 111 to 21, each in one frame. End poses are 13 to 22% of standing height against 35 to 47% for the shipped set. Siren and Collector frames 4, 5 and 6 are identical; Champion 6 and 7, Choirmaster 6 and 7 identical.
- **Held frames.** Debt Collector idle frames 1 and 3 identical and frame 0 to 1 changes 3% of pixels. Champion idle: four consecutive pairs differ by 2 to 4%. Cantor and Thrall idles alternate 30% and 5 to 7% changes (two effective poses). Walks: Cantor, Collector and Champion frames 1 and 2 and frames 4 and 5 differ by 1 to 7%, so six frames play as four poses with a hitch. Eel move frames 0 = 3, 1 = 2, 4 = 5 exactly.
- **Act 2 warm pixels (4.4).** Cantor bell and book: about 4,300 px of W2 to W6; Choirmaster orphrey bands, buttons and baton: about 29,000 px of W1 to W5; Thrall manacle 840 px of W1 to W4.

## 3. First read at 1x, as a player

**Act 2.** The Cistern lands at once: flooded colonnade, sluice gate with its wheel, water falling through broken arches, wisp lights in the dark. It is moody and clearly a different place from the Cellars. The whole frame is one mid-teal value, though, and the Act 2 enemies are made of the same teal, so they read by their Ink outline and rim. The Eel is the best read in the act: an S-curve out of the water, unmistakable. The Wisp pops. The Thrall reads as a grey hunched lump beside the hero; its dragging arm looks like a third leg. The Siren reads first as an octopus: five even, round-ended purple tubes. The Cantor's teal cassock vanishes into the teal stone, leaving a gold-rimmed hood and a bell. The Choirmaster is monumental, but the green weed beard reads as a parrot on his shoulder.

**Act 3.** The best-looking screen in the game so far: a symmetrical wheel of chance between velvet drapes, diamonds on the pilasters, chandeliers behind. Very "gaming hall". The wheel's V3 spokes are the brightest mass behind centre stage, and the Debt Collector's velvet coat disappears against it; he reads as a gold outline with a hat. The Champion reads well from the waistcoat and pink rim, but his black legs melt into the floor, and the rake reads as a pickaxe.

## 4. What works

- Palette discipline across twelve assets is excellent: zero off-palette, binary alpha, one ramp per sprite, correct rim colours by group (T6 normals, F5 elites, act colour 2 px on bosses), 1 to 2 px F3 eyes everywhere, Candle flash on windup frames 1 and 2 and the F3 glint on frame 4, exactly like the shipped siblings.
- Frame counts and per-frame timings match 5.5 exactly for every enemy and boss.
- Outlines are clean: 93 to 100% of silhouette edge pixels are Ink in rest poses, with no rim pixels on the outside edge.
- `act3/mid.png` is the cleanest background in the lane (0.04 isolated pixels per 1,000) and nails section 6's brief and section 3's Act 3 shape language (symmetry, diamonds, polished curves).
- `act2/mid.png` is section 6's Act 2 mid row exactly: columns, sluice gates, falling water.
- Tells that read: the Champion's low crouch with the rake drawn back, the Collector's ledger overhead, the Cantor's bell overhead with Hollow Note rings on the attack, the Thrall's arms over the hump, the Wisp's F3-rimmed orb (correct 4.3 projectile semantics).
- Story details: the Collector's hat flying off in death, the Thrall's mouth drip and glowing puddle death (matches the GDD's downed state), the eel's lure bulb tying to Act 2's bioluminescence, the Choirmaster's chapel-arch collar.
- The new backgrounds match the tavern's hand (posterised clusters, warm or cold ramps used in order) better than Act 1 does.

## 5. Fixes, ranked by score gain

### Must fix to reach 8

1. **`assets/art/backgrounds/act3/far.png`, palette lock (criterion 1, hard fail).** Replace the 9 H4 `#E07B23` pixels at (4,45) (316,45) (320,45) (324,45) (635,45) (8,47) (312,47) (328,47) (631,47) with F4 Flame `#E0602F`. Raises Act 3 far palette from 5 to 8 and clears the palette check.

2. **Value separation of elites and bosses from their act backgrounds (criterion 7, all five elite and boss sprites plus both mid layers).** Work on both sides.
   - Sprites: give each a lit plane at least one ramp step above the background's brightest pixel. `debt_collector`: coat lit planes V2/V3 to V3/V4, a V5 band on shoulders and lapels, V1 only on the hem; chain as 2 x 2 N6/N7 links with Ink gaps. `hollow_cantor`: cassock T1/T2 to T2/T3, T4 on the hood crown and shoulders, T1 only in the hem shadow. `drowned_choirmaster`: T3/T4 on the upper cope and the raised arms. `siren_matron`: tail T1 to T3 to T2 to T4 on the lit top of each curve. `croupiers_champion`: trousers N1/N2 to N2/N3 with a 1 px N4 lit edge down the front of each leg.
   - Backgrounds: in `act2/mid.png` and `act2/far.png`, drop every T3 that is not a light source to T2 (the column edges and the ledge band in mid rows 280 to 299). In `act3/mid.png`, step the wheel down one value (V3 spokes to V2, V2 spokes to V1, ring stays W2) so the largest V3 mass (31,217 px) stops sitting directly behind centre stage.
   - Target: median body 2:1 or better against the layer behind (the shipped Brute's 2.5:1 is the bar). Raises criterion 7 by 1 to 1.5 on seven assets.

3. **Death strips: real falls and real lying poses (criterion 9; Siren, Cantor, Choirmaster, Collector, Champion).** The single-frame pops are Siren frame 3 to 4, Cantor 2 to 3, Choirmaster 3 to 4, Collector 2 to 3, Champion 3 to 4. Use the duplicated tail frames (Siren and Collector 4 to 6, Champion and Choirmaster 6 to 7) for a buckle and fall. Redraw the end pose as a body lying on its side at 30 to 45% of standing height: Champion about 50 px, Collector about 25 px. Do not squash the standing silhouette vertically. While there, redraw the Cantor's end frames 3 to 6 so the bell does not stick out of the hood like a bill (it reads as a duck decoy at 1x).

4. **`siren_matron`: hair, face and hand (criteria 2, 5, 6, 10).**
   - Redraw the five locks as hair: 6 to 8 px at the scalp tapering to 2 px points, unequal lengths, two of them splitting into a pair of strands, a continuous 1 px A3 highlight on the top edge of each lock.
   - Delete the 37 single-pixel A3 specks per frame.
   - The N2/N6/N7 block at x 76 to 83, y 32 to 35 (idle frame 0) reads as goggles: move the Bone shell crown above the hairline and show brow and eye on C4 skin.
   - The front hand at x 91 to 98, y 58 to 71 is a 6 px rectangle with a C6 band: draw a 4 to 5 px hand with a thumb notch and a 1 px wrist.
   - Add an open-mouth frame to the windup so the Lure Song reads.

5. **`drowned_choirmaster`: beard and Ink interior lines (criteria 2, 4).** Remove the Ink block at x 173 to 176, y 72 to 75 inside the beard (it reads as a bird's eye) and the Ink at (178,67), (178,68), (179,70) between beard and cope; bible 8.2 forbids Ink as an interior line. Reshape the beard as three or four hanging S-curve strands, 2 to 3 px wide, dripping from the jaw past the collar, with L1 under and L3 on the lit top, not a single blob. Same fix in every frame.

6. **One smear frame per swing (criterion 9, bible 5.4).** Keep the smear only on the active frame, attack frame 1, and remove it from frame 0 for Thrall, Siren, Cantor, Collector, Choirmaster and Champion, to match the shipped Grunt, Brute and Warden.

7. **Act 2 temperature (criterion 1, bible 4.4: no warm pixels in Act 2 except player, loot and Hearth).** Recolour the Cantor's bell to a cold metal: Pewter N5/N6 with an N7 lip and a C6 glint, or verdigris T3 to T5. Recolour the Choirmaster's orphrey bands, buttons and baton tip to tarnished verdigris (T3/T4, buttons T5). Recolour the Thrall's manacle to iron (N4 to N6 with a T3 rust-bloom). The F5 elite rims stay, since they are semantic.

8. **Held idle and walk frames (criterion 9).**
   - `debt_collector` idle: frames 1 and 3 are identical and frame 0 differs from 1 by 3%; give the four frames a real breath (shoulders and hat 1 px, ledger swing 1 to 2 px).
   - `croupiers_champion` idle: four near-identical pairs. Either draw eight distinct frames or cut to four at 240 ms, but do not ship pairs.
   - `hollow_cantor` and `drowned_thrall` idles: add a third pose so they do not just toggle.
   - Walks for Cantor, Collector and Champion: redraw frames 2 and 5 as true passing poses (feet crossing, body 1 px up).
   - Cantor walk: let the hem swing 1 to 2 px per step so it does not slide.

9. **Scale (criterion 3).** Scale `hollow_cantor` to 80 px (hood tip to hem) or record 88 px for it in bible 5.1; it is 8 px over the elite band and the tallest elite in the game. Resolve the Eel's exposure height: either lower the idle and hurt poses to about 24 to 32 px above the waterline as 5.1 says, or update 5.1 to 64 px. Both raise criterion 3 to 7.5 or better.

### Nice to have

- **`act3/far.png`, coin hoards** (x 0 to 60, 220 to 420, 560 to 640; y 255 to 360). They read as brown flames or rock. Redraw as stacked coin columns and spills: W2 ellipse tops over W1 sides, 2 px coin edges, a few W2 discs on the floor. Clean the 300 isolated pixels in this layer (the highest rate in the lane, 1.3 per 1,000).
- **`drowned_thrall`.** Push the dragging fist and manacle 6 to 8 px ahead of the front foot with a 2 px drag scuff, and make the arm one step lighter than the legs (arm N5/N6, legs N4/N5) so the dominant trait stops reading as a third leg. Shade the hump moss in three tones (L1 under, L2, L3 lit top) instead of flat L2.
- **`croupiers_champion` rake.** Add 3 to 4 hanging tines under the T-blade so it reads as a rake, not a pickaxe. Make the domino mask Bone N7 (it currently reads as an Ink eyepatch and hair blob). Clean the 24 lone V6 rim pixels per idle frame.
- **`drowned_choirmaster`.** 27 lone T6 rim pixels per idle frame: join them into continuous runs. A phase 1 pulpit prop or underlay (GDD: "P1 conducts from a pulpit").
- **Distinct tell poses for multi-attack elites and bosses** (Siren Lure Song, Cantor Echo, Collector Collect, Choirmaster Final Verse, Champion Roulette Floor). Every attack currently shares one windup; bible 5.5 asks every boss special for its own tell.
- **`choir_wisp`.** Turn the tail upward so the silhouette is a teardrop (5.3 trait) rather than a tadpole. Anchor at centre for wisps (5.1).
- **`eel_lurker` move.** Frames 0 = 3, 1 = 2, 4 = 5. Hidden in game today; draw six distinct frames if the move strip is ever shown.
- **Mid layers at 1,280 px** (section 6) for Acts 2 and 3, to break the 640 px repeat of arch, gate, arch.

## Evidence note

`ingame/a2_elite_cantor_gallery_*.png` does not show the Hollow Cantor (it is off screen); the only Cantor shots in context are the line-up and the Act 1 arena shots. My own capture of that room spawned the Siren instead. A shot of the Cantor in its own gallery would help round 2.
