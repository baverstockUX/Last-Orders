# Art critic verdict: Acts 2 and 3 (backgrounds and enemies), round 1, critic B

Critic B: a player meeting the game fresh. Judged against `design/art/art-bible.md` (Sections 3, 4, 5.1, 5.5, 6, 8, Appendix A) and the enemy looks and tells in `design/gdd/enemies.md`. Shipped bar: `assets/art/backgrounds/act1/`, `tavern/`, `title/far.png`, `sprites/cellar_grunt/`, `barrel_brute/`, `cellar_warden/` and the rest of Act 1. Evidence: `production/qa/evidence/art/acts23/` (in-game shots, contact sheets, seam crops, lineups). I did not read `palette_census.md`'s conclusions, any `check.md`, notes or other critics' files; every number below is my own measurement (scripts and crops in `/tmp/critic_acts_B/`).

## 1. Overall

**Lane overall: 7.2. Does not ship** (the bar is 8.0 per asset from every critic, no criterion below 6, palette check passed).

- No asset reaches 8.0. Closest: Choir Wisp 7.9, Drowned Thrall 7.8, Croupier's Champion 7.7.
- Criteria below 6: Siren Matron (palette 5, value in context 5, animation 5) and Drowned Choirmaster (value in context 5).
- Palette lock fails on `assets/art/backgrounds/act3/far.png`: it uses two accent ramps (Velvet plus 9 px of Hearthlight H4). That alone blocks the ship rule for that layer.

The lane is close. The sprites are clean, on palette, binary alpha and drawn in the same flat hand as the shipped Act 1 cast. Most of the gap is fixable: animation shortcuts (duplicated walk frames, one-frame death drops, tiny tell glints), velvet enemies on velvet backgrounds, one off-ramp elite, and a background clean-up pass.

## 2. Scores

Criteria: 1 palette, 2 silhouette, 3 scale and technical fit, 4 outline and line, 5 pixel cleanliness, 6 light and form, 7 value in context, 8 style and set consistency, 9 animation (animated assets only), 10 originality and world fit. Stills are the mean of 9 criteria; animated assets the mean of 10.

| Asset | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | Overall |
|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| Act 2 far (`backgrounds/act2/far.png`) | 8 | 7 | 8 | 6 | 6 | 6 | 8 | 6 | n/a | 8 | **7.0** |
| Act 2 mid (`backgrounds/act2/mid.png`) | 8 | 8 | 8 | 6 | 6 | 7 | 7 | 6 | n/a | 9 | **7.2** |
| Act 3 far (`backgrounds/act3/far.png`) | 6 | 6 | 6 | 6 | 6 | 6 | 8 | 6 | n/a | 8 | **6.4** |
| Act 3 mid (`backgrounds/act3/mid.png`) | 8 | 8 | 8 | 6 | 7 | 7 | 6 | 7 | n/a | 9 | **7.3** |
| Drowned Thrall | 8 | 7 | 8 | 8 | 8 | 8 | 8 | 8 | 7 | 8 | **7.8** |
| Eel Lurker | 8 | 9 | 6 | 8 | 8 | 7 | 8 | 8 | 6 | 8 | **7.6** |
| Choir Wisp | 9 | 8 | 7 | 8 | 8 | 7 | 9 | 8 | 8 | 7 | **7.9** |
| Siren Matron | 5 | 8 | 6 | 8 | 7 | 6 | 5 | 6 | 5 | 6 | **6.2** |
| Hollow Cantor | 8 | 7 | 7 | 8 | 8 | 7 | 6 | 8 | 6 | 9 | **7.4** |
| Drowned Choirmaster | 7 | 7 | 6 | 8 | 8 | 6 | 5 | 7 | 6 | 8 | **6.8** |
| Debt Collector | 7 | 9 | 7 | 8 | 8 | 7 | 6 | 8 | 6 | 9 | **7.5** |
| Croupier's Champion | 8 | 9 | 7 | 8 | 8 | 8 | 6 | 8 | 6 | 9 | **7.7** |

| Group | Overall |
|:-|:-:|
| Backgrounds (4 layers) | 7.0 |
| Act 2 enemies (6) | 7.3 |
| Act 3 enemies (2) | 7.6 |
| **Set (12 assets)** | **7.2** |

Set means per criterion: palette 7.5, silhouette 7.8, scale 7.0, outline 7.3, cleanliness 7.3, light and form 6.8, value in context 6.8, consistency 7.2, animation 6.3, world fit 8.2. Animation and value in context are where the lane loses most.

### Measurements behind the scores

**Palette and alpha (all 12 assets).** Zero off-palette pixels anywhere; every sprite and mid layer is binary alpha (0/255), far layers fully opaque. One accent ramp per sprite. Exceptions:
- `act3/far.png` uses V and H (H4 `#E07B23` at 9 px). These are the flame bases of the three chandeliers, at (4,45), (316,45), (320,45), (324,45), (635,45), (8,47), (312,47), (328,47), (631,47).
- Siren Matron's largest colour group is Arcane (A1 25.3%, A2 9.3%, A3 3.4%, about 38% of her pixels). Teal is a minor colour on her.

**Value cap (4.5, far and mid at or below Dusk N4).**
- Act 2 far: 1.2% of pixels are T3 (above the cap), plus wisp lights (allowed).
- Act 2 mid: 2.7% T3 (above the cap).
- Act 3 far: within the cap apart from flames.
- Act 3 mid: within the cap (its brightest step is V3).
- In game the Act 3 wheel's V3 wedges render at about `#67153A` (luminance 0.037). That is under the N4 cap (0.050), but the rest of the screen sits at 0.002 to 0.007, so the wheel is still the strongest shape in the room.

**Heights against Section 5.1** (idle, in px):

| Enemy | Measured | Spec | Notes |
|:-|:-:|:-:|:-|
| Thrall | 47 to 48 | 46 | |
| Eel | 63 (idle) | head 24 above water | canvas 96 x 176 against a 128 x 48 maximum; attack frames reach 173 |
| Wisp | 20 to 23 | 20 | |
| Siren | 90 | 80 | hover |
| Cantor | 88 | 64 to 80 elite band | |
| Choirmaster | 187 | 176 | bottom row empty in idle frames 2 and 4 |
| Collector | 78 | 76 | bottom row 111 empty in every non-death frame, so he stands 1 px above his anchor |
| Champion | 165 | 160 | |

**Rim on the top edge** (first non-Ink pixel inside the outline, idle frame 0):

| Enemy | Rim colours |
|:-|:-|
| Thrall | T6 75% |
| Eel | T6 90% |
| Wisp | T6/T5 100% |
| Cantor | F5 68% (elite, correct) |
| Choirmaster | T6 75%, 2 px on the hood (boss rule met) |
| Collector | F5 39% (partial) |
| Champion | V6 72% |
| **Siren** | **A3 52%, A2 26%, F5 19%** (elite rim should be F5) |

**Contrast against the area background** (source sprite over its source far and mid at floor level; share of silhouette-edge pixels at 3:1 or better against the pixel behind them):

| Enemy | Edge pixels at 3:1 or better | Other |
|:-|:-:|:-|
| Act 1 enemies (reference) | 41 to 60% | |
| Shipped Warden (reference) | 31 to 37% | |
| Wisp | 69 to 80% | |
| Thrall | 48 to 53% | |
| Eel | 48 to 55% | |
| Champion | 40 to 44% | body median luminance equals the background (ratio 1.00) |
| Cantor | 37 to 41% | |
| Collector | 38 to 39% | body ratio 1.00 to 1.19 |
| Choirmaster | 33% | even its 90th-percentile pixel is below 3:1 (2.97) |
| **Siren** | **22%** | |

**Animation** (percentage of pixels that change between consecutive frames; 0 to 5% means a duplicated frame):

| Enemy | Duplicated frames |
|:-|:-|
| Eel move | f1 = f2 and f4 = f5 (0%) |
| Champion move | f1 = f2 and f4 = f5 (1%) |
| Champion idle | only 3 to 4 distinct poses in 8 frames (diffs 2 to 4%) |
| Collector move | f1 = f2 and f4 = f5 (2 to 3%) |
| Collector idle | 2 poses |
| Cantor move | f1 = f2 and f4 = f5 (5 to 7%) |
| Cantor idle | 2 poses |
| Thrall idle | 2 poses |

The shipped Grunt, Brute and Warden have no duplicated walk frames.

Death drops in one 80 ms frame (height before and after, in px):

| Enemy | Drop |
|:-|:-|
| Siren | f3 74 to f4 17 |
| Collector | f2 52 to f3 13 |
| Champion | f3 111 to f4 21 |
| Choirmaster | f3 145 to f4 58 |
| Cantor | f2 72 to f3 28 |

The shipped Warden steps down 148, 134, 104, 93, 91, 60. Meanwhile the new death strips end with 3 to 4 near-identical held frames, so the slots for in-betweens already exist.

**Tell glint** (new F3 pixels added on the held windup frame): every new elite and boss has the same 4-pixel diamond. The shipped Warden adds 21 and the Brute 10. Tell pose change (idle silhouette against the held tell): Choirmaster 23%, the lowest in the game; the Warden is 49%.

Smear frames: every new melee attack has two smear frames (f0 and f1). Section 5.4 asks for exactly one, and the shipped Grunt and Brute use one.

## 3. First read at 1x as a player

**Act 2: The Drowned Cistern.** One look and I am somewhere new. It is cold, teal and wet: a colonnade with Corinthian capitals, weed hanging from the arches, and a sluice gate with a hand wheel and a thin waterfall at screen centre. It is clearly not the grey-mauve brick cellar of Act 1, and it obeys "warm home, cold night" (the only warm things are the Newcomer and the candles). It is very dark: in game the far layer's flooded colonnade almost disappears behind the mid layer's arches. That is moody and does not fight the play, but the "vast, echoing" depth promised in Section 2 barely comes through.

**Act 3: The Croupier's Vault.** Again an instant sense of place: velvet curtains, gilt-ish trim, diamond inlays and a giant wheel of chance. The trouble is that the wheel shouts. A 240 px magenta radial target sits dead centre behind every fight, and my eye goes to it before it goes to the enemies. Velvet enemies (the Collector, the Champion) stand in front of velvet curtains in the same values, so their bodies melt. What still reads is the top hat, the gold waistcoat, the grey faces and the runtime elite outline.

**Enemies in a fight.**

| Enemy | Read at 1x | Tell read at 1x |
|:-|:-|:-|
| Thrall | Pops: grey flesh on teal-black, hunched, a shackled arm dragging. | Arm-up tell reads. |
| Eel | Rising S-curve and a pale belly; the lantern lure on its head is a lovely touch. | It rises already out of the water and flashes. There are no ripples or bubbles, which is the tell `enemies.md` promises. |
| Wisp | Reads best of the set: a bright teal teardrop with red eyes. | The red ring growing at its mouth is an unmissable tell. |
| Siren | Reads as "a mermaid with a purple octopus on her head". The purple makes her look as if she walked in from Act 3 or from someone else's sea-witch. Her face reads as goggles. | |
| Cantor | Hooded robe with a brass bell and a hymn book. | The bell raised overhead is a great tell, and the bell-strike ring is a real ground marker. Story is there (Tobin's verse). |
| Choirmaster | Huge and theatrical from the hood up. The lower half of the robe dissolves into the dark cistern, and the grey face merges with the grey surplice. | Arms-up tell is clear from the silhouette but small for a boss. |
| Collector | Top hat, frock coat and ledger: reads as "he has come for your money". | Ledger overhead is a strong tell. |
| Champion | The best new character: a croupier's rake as a polearm, a fan of cards and an eyepatch. | The crouch with the rake levelled is a strong Cut tell. |

Across the set, the 2-frame Candle flash is doing most of the tell work, and the runtime "!" ring does the rest. The baked red glint is too small on the elites and bosses to register.

**Consistency with the shipped look.** The sprites match the Act 1 cast's hand: flat 2 to 3 tone blocks, Ink outline, act-coloured rim, the same Candle flash convention and identical frame timings. The backgrounds do not match Act 1's hand. Act 1's layers are crisp and built from brick courses, voussoirs and clean arcs. Acts 2 and 3 are quantised paintings with blotchy clusters, wobbly architecture and lumpy rims. Within Acts 2 and 3 the hand-made sprites on painterly backgrounds read as two different artists. In Act 1 they read as one.

## 4. What works

- **Act identity is excellent.** Cellar, Cistern and Vault cannot be confused in any single screenshot. The temperature progression (earthy, cold teal, cold velvet with gold) is exactly Section 2's design.
- **Technical discipline.** No off-palette pixel in 12 assets, binary alpha throughout, correct strips and naming (`enemy_` and `boss_` prefixes, `stripNN`), the shipped sprite.json timing template, and orphan rates at or below the shipped Act 1 enemies (0.09 to 1.0%).
- **Story in the silhouettes.** The Champion's rake and cards, the Collector's ledger and chain, the Cantor's hymn book and bell, the Eel's lure, and the Thrall's shackle and glowing death puddle all carry the GDD's fiction without words. Criterion 10 is the set's strongest score (8.2).
- **Section 3 dominant traits mostly land.** Debt Collector (tall coat, tall hat, ledger) and Eel Lurker (S-curve rising) are textbook. The Siren's arcs wider than her body are there, even if they read as tentacles rather than hair.
- **Several tells are a pleasure.** The Wisp's red mouth ring, the Cantor's bell overhead and ground rings, and the Champion's levelled rake are clear from the silhouette alone.
- **Act 2 mid's sluice gate and waterfall** and **Act 3 mid's wheel and curtains** are strong set pieces that clearly belong to their acts. The light cones under Act 3's chandeliers are a nice idea.

## 5. Fixes, ranked by how much each raises the score

### Must fix to reach 8

1. **Siren Matron: bring her into Act 2 and fix her rim, face and motion** (`assets/art/sprites/siren_matron/`, all strips). Lifts her from about 6.2 to about 8, and raises the Act 2 set's consistency.
   - **Recolour the hair:** A1 to T2, A2 to T3, A3 to T5. Keep at most a 2-colour Arcane accent (for example A2 on the sucker dots) if the Wits link is wanted.
   - **Replace the single-pixel A3 sucker dots with 2 x 1 clusters,** or remove them.
   - **Elite rim:** a continuous 1 px F5 line along the top of every hair arc, the crown and the shoulders (top-edge rim is now 19% F5).
   - **Face:** the N2, N6 and N7 band at idle cell (76 to 83, 32 to 35) reads as goggles. Recolour it to T5/T6 pearls in 2 x 2 clusters, or to hair. Keep the two F3 eyes at (86,40) and (87,40) on a T2 brow.
   - **Follow-through:** in idle and move, let each tentacle tip trail 1 to 2 px behind the body bob, a wave travelling from root to tip with a 1-frame lag per tentacle. The hair is her trait and is currently rigid.
   - **Death:** redraw f4 and f5 (now identical to f6) as 45 degree and 70 degree sinking poses, and hold f6.

2. **Death in-betweens across the set (no new frames needed).** Raises criterion 9 for 6 assets. Each new death strip ends with identical held frames, so repaint those slots as the fall:

   | Strip | Change |
   |:-|:-|
   | `enemy_debt-collector_death_strip07.png` | f3 and f4 become a 45 degree backwards fall and a half-down pose (now f2 52 px drops to f3 13 px). |
   | `boss_croupiers-champion_death_strip08.png` | f4 and f5 become tipping forward from the kneel (now 111 to 21). |
   | `boss_drowned-choirmaster_death_strip08.png` | f4 becomes a robe half-collapsed at about 100 px (now 145 to 58). |
   | `enemy_hollow-cantor_death_strip07.png` | f3 becomes a slump to about 50 px (now 72 to 28). |
   | `enemy_siren-matron_death_strip07.png` | Covered in fix 1. |

3. **Velvet on velvet: separate the Act 3 enemies from the Act 3 room** (`backgrounds/act3/mid.png`). Raises criterion 7 for Act 3 mid, the Collector and the Champion, and also takes the wheel out of the spotlight.
   - **Play band:** in the curtains and wainscot below y = 200, step V3 to V2 and V2 to V1.
   - **Wheel:** cut the wedge contrast by recolouring the V3 wedges to V2, so the wheel alternates V1/V2, not V2/V3.
   - **Champion coat:** take the coat up one step (V1/V2/V3 to V2/V3/V4) and run his V6 rim down the outer sleeve and the coat's leading edge. Today his body median luminance equals the curtain's (ratio 1.00).

4. **`act3/far.png`: palette lock, coin hoards and seam.** Raises it from about 6.4 to about 7.8.
   - **Palette:** replace H4 with F4 Flame at the 9 coordinates listed in Section 2 (one-minute fix; clears the palette-check failure).
   - **Coin hoards:** redraw the brown blobs (x 200 to 420 and the edges, y 250 to 360) as stacked coins. Use flat W2 elliptical tops, W1 edge bands every 2 px, and a single N4 or F5 glint on the tallest stacks. Today they read as melted stalagmites or burnt candles.
   - **Seam:** tiled at 640, the edge vault door gets two hubs (at x 627 and x 655 when tiled) and two chains with a chandelier missing its centre flame. Rebuild the edge door as one door centred on x = 0/640 with a single hub, one chain at x = 0, and a centre flame at x = 0.

5. **Drowned Choirmaster: value, face and tell** (`assets/art/sprites/drowned_choirmaster/`). Raises it from about 6.8 to about 7.9.
   - **Robe value:** lift the robe one step (T1 to T2, T2 to T3) with T4 fold lights, and carry the 2 px T6 rim from the hood down both shoulders and the outer robe edges. Today the 90th-percentile pixel only reaches 2.97:1 against the cistern and the lower half disappears in game.
   - **Face:** recolour from N5/N6 to drowned pale C5/C6 with C4 shadow, so the head separates from the N4/N5 surplice.
   - **Tell:** on the held windup frame, enlarge the baton-tip glint at (154,23) from the 4 px diamond to a 3 x 3 F3 plus with 2 px arms. Let the body lean 3 to 4 px into the attack (now only the arm moves; tell pose change 23% against the Warden's 49%).
   - **Height:** either trim 11 px from the robe (187 against 176) or have the art-director amend Section 5.1. Fix the hem lifting off the floor in idle f2 and f4.

6. **Duplicated walk and idle frames.** Raises criterion 9 for 4 assets. Redraw the duplicates as real passing poses (weight down, opposite leg forward); a pose held for 200 ms in a 600 ms walk reads as a hitch:

   | Strip | Frames to redraw |
   |:-|:-|
   | `enemy_eel-lurker_move_strip06.png` | f2 and f5 |
   | `boss_croupiers-champion_move_strip06.png` | f2 and f5 |
   | `boss_croupiers-champion_idle_strip08.png` | f1, f3, f6 and f7 as breath in-betweens |
   | `enemy_debt-collector_move_strip06.png` | f2 and f5 |
   | `enemy_hollow-cantor_move_strip06.png` | f2 and f5 |

7. **Tell glints sized to the body** (held windup frame f3 of each strip). Raises criterion 9 and the GDD's three-channel tell. Replace the 4 px diamond with a 5 x 5 "!" or plus in F3 (3 x 3 core for normal enemies):

   | Enemy | Current glint at |
   |:-|:-|
   | Siren | (68,25) |
   | Cantor | (79,6) |
   | Collector | (79,22) |
   | Champion | (81,152) |
   | Eel | (48,133) |

8. **Background clean-up pass for Acts 2 and 3** (all four layers). Raises criteria 4, 5 and 8 from 6 to about 7 or 8 per layer.
   - **Architecture:** redraw with consistent stepped curves: the Act 2 mid sluice wheel (about x 290 to 345, y 20 to 50) as a clean circle with 4 spokes, column shafts as straight 2-tone cylinders, and the Act 3 mid wheel rim as a clean circle with evenly spaced studs. Remove the dark triangle artefact in the wheel hub (about x 310 to 330, y 150 to 170).
   - **Textures:** replace the blotch texture on Act 2's vaults and walls with a deliberate ashlar rhythm (16 x 8 blocks in T1/T2 with C1 joints), the way Act 1 uses brick courses. Keep the caustic network on the far vaults as thin T2 lines only.
   - The aim is that Acts 2 and 3 look like the same hand as Act 1 and the tavern.

9. **Debt Collector 1 px float:** move every non-death frame down 1 px so the boots sit on row 111 (the anchor row); today the bottom row is empty. Trivial; removes a criterion 3 point.

10. **Hollow Cantor value:** lift the robe T1 to T2 and T2 to T3 below the apron, so the robe separates from the cistern (edge contrast 37 to 41% now).

### Nice to have

- **Eel Lurker spec and tell:** canvas 96 x 176 and a 63 px idle break Section 5.1 (128 x 48, head 24 above water). The rising pose suits the GDD's 160 px lunge, so ask the art-director to amend 5.1 rather than redraw. Add 2 to 3 one-px ripple rings in T6/C6 at the waterline on windup f2 and f3, so the tell matches `enemies.md` ("ripples and bubbles mark an emerge point").
- **One smear frame per swing** (Section 5.4): the new attack strips smear on f0 and f1. Keep the larger arc on f0 and draw f1 as the follow-through pose without the smear.
- **Choir Wisp:** set the sprite.json anchor to the body centre (24, about 32) per 5.1 ("wisps centre"). Brighten the body core T5 to T6 across windup f2 and f3, so "glow brightens" (GDD) is in the art as well as the mouth ring.
- **Drowned Thrall:** show the second arm dragging (now one long arm). The silhouette otherwise sits close to the Grunt and Brute family of hunched lumps.
- **Act 2 value cap:** 1.2% (far) and 2.7% (mid) of pixels are T3, above the Dusk N4 cap. Keep T3 only on the waterfall, water glints and wisp lights, and step the column edge lights to T2.
- **Boss tells per move:** both bosses share one windup for every move (as the shipped Warden does). A distinct pose for the save specials (Final Verse, Roulette Floor) would make the 500 ms per special in 5.5 meaningful.
- **Siren Matron likeness:** purple tentacles on a sea queen sit close to a well-known sea-witch archetype. The teal recolour in fix 1 also removes that risk. No direct resemblance found, so criterion 10 is not zeroed.

### Out of my scope, but it hurts the read

- Act 2 and Act 3 rooms use the warm Oak platforms with an orange lip. Section 4.4 says Act 2's only warm pixels are the player, loot and Hearth nodes. Worth a tiles pass.
- The in-game evidence HUD reads "Act 1" in every Act 2 and Act 3 room (debug routes). I judged the art only.
