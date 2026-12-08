# Boss-arena props: critic round 1, critic A (art-director lens)

Date: 2026-12-07. Rubric: art bible Appendix A, read with sections 3, 4, 6 and 8.2. Behaviour from `design/gdd/boss-arenas.md` §3. Inputs examined: `contact_sheet_2x.png`, all six `mock_<prop>_1x.png`, all eight 3x crops, `metrics.md`, the strips themselves (edge-pixel and per-row palette counts taken with PIL against the bible's hex table), and the house standard `prop_tavern-kegs_116x66.png` and `prop_cellar-bell_14x18.png`.

Ship rule: 8.0 overall from every critic, no criterion below 6, palette check passed. All seven sets pass the automated palette check (0 off-palette, binary alpha, one accent ramp at most). **None reaches 8.0. Verdict for every set: return to clean-up.**

## Summary

| Set | Overall | Lowest criterion | Ships? |
|:-|-:|:-|:-|
| arena_cask | 7.3 | 9 Animation (6) | No |
| arena_cask_fall | 6.9 | 5, 7 (6) | No |
| arena_shelf | 7.0 | 3, 6, 7, 9 (6) | No |
| arena_bell | 7.4 | 7 Value (6) | No |
| arena_pulpit | 7.3 | 7 Value (5), below the floor | No |
| arena_die | 7.7 | 3, 7, 8, 9 (7) | No |
| arena_chips | 6.8 | 2, 5, 7 (6) | No |

What works across the set: every sprite has a clean Ink N1 outer edge (edge pixels are N1 in every set, with only a few N6 hoop or stud pixels breaking it), ramps are used in material order, timings are sensible for a 60 to 80 ms impact family, and the dressing (shelf bottles, the pulpit's lyre and hymnal, the die's club pip) carries story. The weaknesses are gameplay readability at 1x and missing states the GDD asks for.

## arena_cask (hanging cask, Act 1 tool)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | Oak on W1 to W5, iron hoops N6, Ink outline. Matches the tavern kegs. M ramp declared but not used. |
| 2 | Silhouette | 7 | Barrel on a rope reads at 1x, but the body is only about 22 x 32 px under a 1 to 2 px rope and hook; nothing beyond the W5 inner rim says "hit me". |
| 3 | Technical fit | 8 | Anchor [16, 0] at the hook, cell and naming correct, binary alpha. |
| 4 | Line quality | 7 | Clean outline; rope and hook read as broken single pixels at 1x. |
| 5 | Cleanliness | 7 | 24 single-pixel clusters in every idle frame (rivets, stave flecks) and 26 to 34 in creak. |
| 6 | Light and form | 7 | Top key and W1 belly shadow correct; hoops are flat N6 bands with no highlight step. |
| 7 | Value in context | 8 | Warm oak against cool mauve brick: the strongest pop of the set. |
| 8 | Set consistency | 8 | Same hand as `prop_tavern-kegs`. |
| 9 | Animation | 6 | Idle "sway" translates the whole barrel 1 px left and right (bbox x 3, 4, 3, 2) instead of pivoting from the hook. Creak 4 x 150 ms = 600 ms matches `warning_s` 0.6. No re-arm animation: GDD R2 requires "a cask lowering on its rope"; only a static `spent` stub exists. |
| 10 | World fit | 7 | Fits the cellar; generic barrel, no Warden or Tale detail. |
| | **Overall** | **7.3** | |

Top fixes:
1. Add a `rearm` strip (6 to 8 frames) of the cask lowering on its rope from out of frame to the hang point, per GDD R2.
2. Redraw idle as a pendulum: hook pixel fixed, rope angle and barrel offset change together (1 px at the base, 0 at the hook), so the barrel swings rather than slides.
3. Give the strike target an affordance at 1x: a 2 px brass cradle band (W5/W6 top, F5 glint) where the rope meets the cask, the spot the GDD says is hit, and confirm the runtime Candle N8 interactable outline (4.3) is applied when in range.
4. Clean the idle singles: merge rivets into 2 px clusters, give the N6 hoops a 1 px N7 top highlight.

## arena_cask_fall (falling and bursting cask)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 7 | W and N only. The burst hurts the player (18 damage) but carries no Ember red F3 at all, against 4.3 "hazard: F3 rim around any core colour". |
| 2 | Silhouette | 7 | Fall frame reads as the same barrel; burst frame 2 reads as a splash. The damage footprint is not shown. |
| 3 | Technical fit | 8 | Anchor [32, 47] bottom centre, correct naming. |
| 4 | Line quality | 7 | Stave shards are clean; splash crown edges stair-step unevenly. |
| 5 | Cleanliness | 6 | 30 singles on burst frame 0; frames 4 and 5 are 6 to 10 px of floor specks that vanish at 1x. |
| 6 | Light and form | 7 | Shards keep the oak ramp; splash is flat W4/W5. |
| 7 | Value in context | 6 | Honey and tan splash beside the Warden's brown and tan coat: the impact blends into the boss it is meant to hit. |
| 8 | Set consistency | 7 | Matches the hanging cask. |
| 9 | Animation | 7 | 6 x 70 ms is right for an impact, but there is no Candle N8 impact frame; frame 0 is already squashed on the floor with no contact beat. GDD's "floor shadow grows" during the creak is not delivered anywhere. |
| 10 | World fit | 7 | Ale splash is a nice touch; nothing more specific. |
| | **Overall** | **6.9** | |

Top fixes:
1. Insert a contact frame (1 frame, 50 to 60 ms) with a Candle N8 core and F3 jagged rim at floor level, then the splash; the rim tells the player the burst hurts them.
2. Make the splash a jagged crown with an F3 outer rim and a W5/W6 core, and widen it to the actual hit width so the danger zone is visible.
3. Supply the creak-phase floor shadow (a separate `shadow` strip, 4 frames widening from 8 to 24 px, N1/N2 checker-free ellipse) so the 0.6 s warning reads on the floor where the player stands.
4. Collapse the frame 3 to 5 floor specks into three or four 2 px stave pieces that settle, instead of 1 px dust.

## arena_shelf (Act 1 phase change, the Shelf Gives Way)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | Oak W ramp, M5 lip, bottles on L1 and F1. |
| 2 | Silhouette | 8 | Long plank with brackets and dressing; the V-break reads clearly. |
| 3 | Technical fit | 6 | This is a standable platform (Lockdown and Rat Tide perch). Section 6 asks for a 2 px lit top lip; the plank has **one** M5 row (row 14) under an **Ink top edge** (row 13), and 8.2 says gameplay surfaces take no Ink outer outline. Thickness 6 px is correct. Anchor [0, 0] top-left differs from every sibling (bottom or top centre). |
| 4 | Line quality | 7 | Clean; brackets are 1 px diagonals that jag at 1x. |
| 5 | Cleanliness | 7 | 18 to 38 singles per frame, mostly bottle necks and dust. |
| 6 | Light and form | 6 | Plank face is flat W3 with one W2 row: two tones plus lip, no grain or end-grain, no form. |
| 7 | Value in context | 6 | The plank reads on brick, but the creak tell (1 px dust, 2 to 7 px sag) is near invisible at 1x in the mock; a 1.5 s phase-change warning that the player must run from needs to be seen. |
| 8 | Set consistency | 8 | Bottles, mini casks and tankards match the tavern dressing. |
| 9 | Animation | 6 | Creak loop sags to row 38 on frame 3 and snaps back to 31 on frame 0, so over 1.5 s the shelf bounces instead of failing progressively. Break 8 x 80 ms is good. |
| 10 | World fit | 8 | Cellar storeroom dressing tells the place. |
| | **Overall** | **7.0** | |

Top fixes:
1. Redraw the walk surface as a gameplay platform: drop the Ink top edge, make the lip 2 px (M5 over M6, or M6 over M5 for the lit edge), darkest-tone W1 edges elsewhere.
2. Replace the looping creak with a one-shot `creak` of 1.5 s (for example 6 frames x 250 ms) that sags monotonically, with a visible crack opening at the centre bracket and 2 x 2 px dust clusters falling in N6/N7, so the danger grows instead of looping.
3. Give the plank form: W4 top face, W3 front, W2 underside, plus two or three 2 px grain marks per 16 px.
4. Move the anchor to top centre [80, 0] (or bottom centre) to match the siblings, or document the exception in `sprite.json`.

## arena_bell (Act 2 tool, the Drowned Bells)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 7 | Verdigris bronze on T plus C ramps, T6 rim. Correct but the bell is the same ramp as the Act 2 walls, so colour does no gameplay work. |
| 2 | Silhouette | 8 | Bell shape is unmistakable at 1x and 50%. |
| 3 | Technical fit | 8 | Anchor [36, 0] at the yoke, cell sized for the swing. |
| 4 | Line quality | 8 | Clean, even curve steps on the shoulder and lip. |
| 5 | Cleanliness | 8 | Few singles (0 to 13), mostly deliberate glints. |
| 6 | Light and form | 7 | Top key consistent; the stacked horizontal rings read close to banding on the waist. |
| 7 | Value in context | 6 | Mid teal on dark teal: armed bells hold perhaps 2:1 against the arches and sit level with the green-teal pillars. The only "strike me" cue is a sparse T6 glint (idle change 1 to 6%). Spent bell is close to background value, which is right for spent but leaves little gap between the states. |
| 8 | Set consistency | 8 | Sits well with the Act 2 backgrounds. |
| 9 | Animation | 7 | Toll 8 x 60 ms with a Candle silhouette flash on frame 2 and a swing: good. No transition from spent back to armed: GDD R2 asks for "the bell's verdigris glow refills". |
| 10 | World fit | 7 | A drowned bell; no weed, barnacles or choir mark to make it this cistern's bell. |
| | **Overall** | **7.4** | |

Top fixes:
1. Make the armed state pop: a 2 px T5/T6 rim on the shoulder and lip plus an emissive C6 or T6 band on the sound bow (4.6.6 allows emissives), and confirm the Candle N8 interactable outline at runtime. Target 3:1 against the arch behind it.
2. Add a `rearm` strip (6 frames, about 200 ms each) in which the emissive band fills bottom to top, from the spent palette to the armed one.
3. Break the waist rings into two rings with an uneven verdigris patch (T2 cluster) so the shading reads as cast metal, not stripes.
4. Add one Cistern detail: a hank of L1/L2 weed on the yoke or a drip off the lip.

## arena_pulpit (Act 2, cosmetic, Choirmaster P1)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 7 | Stone on C and N, hymnal W2, weed L. 321 Candle N8 pixels on a non-interactable prop: Candle is the hit-flash and interactable colour (4.3). |
| 2 | Silhouette | 8 | Bowl, column and lectern read as a pulpit. |
| 3 | Technical fit | 8 | Anchor [72, 95] bottom centre; cell allows the topple. |
| 4 | Line quality | 8 | Clean outlines, good rail and bowl curves. |
| 5 | Cleanliness | 7 | 29 to 43 singles per frame (rivets, drips). |
| 6 | Light and form | 8 | Stone, wood and paper are distinguishable; top key holds. |
| 7 | Value in context | **5** | The Candle and Bone rail is the brightest band in the Act 2 composite and runs straight across the Choirmaster's body, so the eye goes to the prop, not the boss (Section 3: props sit lower in value). It is also a large, solid-looking stone mass that blocks nothing, against Section 6 "none of which may look solid if it is not". Below the 6 floor on its own. |
| 8 | Set consistency | 7 | Detail density is higher than the other props; reads like a hero asset. |
| 9 | Animation | 7 | Topple 10 x 80 ms with a T-ramp splash is good weight. Idle is 1% change (drips only), fine. The last two frames leave a 56 px wreck standing on the floor, which again looks like cover; the GDD says it topples into the water. |
| 10 | World fit | 8 | Lyre emblem and open hymnal tell the Choirmaster. |
| | **Overall** | **7.3** | |

Top fixes:
1. Drop the rail from N8/N7 to N6/N5 with a single N7 highlight row; keep Candle only on the hymnal page edge, if anywhere. Nothing on the pulpit should be lighter than the boss's rim.
2. Push the whole pulpit back in value (body to C2/C3/N3, Ink outline kept) so it reads as set dressing behind the play, and give it no lit top lip, so it does not read as a platform.
3. End the topple with the wreck sinking: frames 8 and 9 should drop below the water line to 16 px or less, or end at a final 1 frame of splash only, so nothing solid-looking remains.
4. Reduce rivet singles to 2 px clusters.

## arena_die (Act 3 tool, Loaded Dice, solid cover)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | Bone N7 body (the bible's die-body colour), Candle top, Velvet pips. |
| 2 | Silhouette | 9 | An unmistakable cube; reads as solid cover at 1x in the mock, the best gameplay read of the set. |
| 3 | Technical fit | 7 | GDD: "waist-high". The die is 36 px tall beside a 48 px hero: chest-high. 36 px is also off the 16 px grid, so the sprite and a tile-sized collision box will disagree by 4 px. |
| 4 | Line quality | 8 | Clean edges; the club pip on top is crisp. |
| 5 | Cleanliness | 8 | 8 singles at idle. |
| 6 | Light and form | 8 | Three faces, top lightest, side darkest: correct. |
| 7 | Value in context | 7 | Bone and Candle on dark velvet is the brightest object in the Vault composite, louder than both the hero and the Croupier. Cover should read, not lead. |
| 8 | Set consistency | 7 | The three-quarter top view is steeper than the side-on tavern props; the F4/F5 corner studs are single pixels that look like noise. |
| 9 | Animation | 7 | Hit 3 x 60 ms with a Candle flash, break 6 x 70, form 6 x 80: good. But a die takes 3 hits and there is only one damaged state (`cracked`); hit 2 is not distinguishable from hit 1. |
| 10 | World fit | 8 | Club pip ties the die to the Croupier's cards. |
| | **Overall** | **7.7** | |

Top fixes:
1. Resize to 32 px tall (two tiles) so it is nearer waist height on the 48 px hero and sits on the grid, and match the collision box to it.
2. Add a second damaged state (`cracked2`, one wider crack plus a chipped corner) so each of the 3 hits shows progress.
3. Bring the top face down from N8 to N7 with an N8 edge highlight only, and the front face to N7/N6, so the die sits below the hero and boss in value.
4. Replace the single-pixel F4/F5 corner studs with 2 px gold corner caps or remove them.

## arena_chips (Act 3 phase change, Chip Rain hazard)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 7 | Uses F3 in the chip bands, which helps, but the stack has no F3 outer rim around its core (4.3 hazard rule); 17 to 18 colours on a 24 px wide object. |
| 2 | Silhouette | 6 | The falling stack at 1x reads as a striped column or lantern hanging over the wheel, not as something falling at you; only two 1 px speed lines. |
| 3 | Technical fit | 8 | Anchor [32, 39] bottom centre; fine. |
| 4 | Line quality | 7 | Stack edges clean; chip ellipses step unevenly. |
| 5 | Cleanliness | 6 | Burst frames 3 to 5 are scattered 1 to 2 px chips (9 to 21 singles) that disappear at 1x. |
| 6 | Light and form | 7 | Chips have a top face and edge; form is thin. |
| 7 | Value in context | 6 | Magenta and red chips over the Velvet wheel and curtains: same hue family as the backdrop. Debris on the pink floor lip is nearly invisible. |
| 8 | Set consistency | 7 | Matches the Vault's casino props. |
| 9 | Animation | 7 | 6 x 70 ms burst with a squash on frame 1; no impact flash frame. |
| 10 | World fit | 7 | Casino chips fit All In. |
| | **Overall** | **6.8** | |

Top fixes:
1. Give the falling stack a 1 px F3 rim outside the Ink line on its lower half and 2 to 3 px Candle speed streaks above it, so it reads as a hostile falling object at 1x.
2. Shift the chip colours off the background: make most chips Bone/Candle and Gold F5 with F3 edge bands, and reserve Velvet for one chip in five.
3. Add an impact frame: Candle N8 core with a jagged F3 burst at floor level, then chips scattering as 2 px or larger pieces that settle and fade by frame 6.
4. Cut to 12 or fewer colours.

## Notes for design and production (outside this set's score)

- GDD §3 specifies the Chip Rain tell as "a gold ring on the floor". Bible 4.3 says hazard telegraphs are rings or bars with tick marks and an F3 rim; gold F5 is the crit and elite colour. Raise with the game-designer before the ring VFX is drawn.
- No re-arm states exist for the cask or the bell, although GDD R2 requires them; these are asset gaps, not polish.
- Bible 5.5 has no prop timing row; I scored animation against the enemy baseline (impacts 60 to 80 ms) and the GDD's warning times.
