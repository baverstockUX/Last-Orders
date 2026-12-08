# Boss-arena props, round 2: critic B (technical-artist and animation lens)

**Verdict: none of the seven ships.** Every prop is under 8.0. The die is closest (7.9). No criterion is below 6. The automated palette check passes everywhere: 0 off-palette pixels, binary alpha in every strip, one accent ramp at most per sprite.

## Method and calibration

- Measured every strip with my own PIL script (`/tmp/crit2/an.py`): palette ID counts against the master 32 and the four ramps, semi-alpha count, orphans (interior opaque pixels with no same-colour 4-neighbour) per 100 opaque pixels over all frames, Ink share of outer edge pixels, share of opaque pixels reaching 3:1 against the median luminance of the act's `mid.png` and `far.png`, and per-frame change. My numbers match `metrics.md` except bell toll Ink edge (60% by my count, 76% in metrics; the Candle flash frame has no Ink at all).
- Viewed 3x to 6x nearest-neighbour crops composited over each act's far and mid layers, and the contact sheet.
- **Calibration:** Act 1 `tiles.png` 0.65 orphans per 100 px, tavern `tiles.png` 0.72 (both 0% Ink edge, correct for tiles). Round 1 critic B's tavern props: 0.0 to 0.9 per 100 px, 95 to 100% Ink edge.
- The chip-rain floor ring is a runtime effect and is not scored.

| Sprite | Orphans /100 px (worst anim) | Ink edge | 3:1 vs act mid | Colours | Ramp |
|:-|-:|:-|:-|-:|:-|
| arena_cask | 0.03 (rearm) | idle 94%, creak 81% | 41 to 43% | 13 | none (master) |
| arena_cask_fall | 0.10 (burst) | fall 74%, burst 57%, shadow 65% | 43 to 45%, **shadow 0%** | 13 | none |
| arena_shelf | 0.34 (idle) | 49 to 56% (plank has no Ink by rule) | 38 to 39% | 21 | M |
| arena_bell | 0.12 (toll) | idle 93%, **toll 60%** | idle 44%, toll 51%, recharge 23% | 19 | T |
| arena_pulpit | 0.00 | idle 83%, topple 77% | 14 to 19% | 22 | T (splash only) |
| arena_die | 0.00 | 100% still, break 63% | 50 to 61% | 12 | V |
| arena_chips | 0.00 | fall 0% (F3 rim outermost), burst 25% | 84 to 88% | 9 | none |

Round 2 has cleaned up well: orphans fell from 1.4 to 6.5 per 100 px in round 1 to 0.0 to 0.3, and the shelf plank now reaches 3:1. The remaining problems are form, lighting, animation and telegraph design, not noise.

## arena_cask (hanging cask: idle, creak, spent, rearm)

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | Oak W1 to W5 plus a W6 highlight, iron hoops N6, Honey rope. Correct material ramps. |
| 2 | Silhouette and readability | 8 | Barrel in a rope cradle on a ceiling hook reads at 1x. The creak tilt reads. |
| 3 | Scale, grid and technical fit | 7 | Cell, anchor and alpha are correct. Rearm frames 0 to 2 cut the cask off at the cell top, so it pops out of mid-air unless the vault tile hides that row. |
| 4 | Outline and line quality | 7 | Clean Ink outline, but in rearm frames 0 to 2 the iron hook is drawn *in front of* the cask body (6x crop): a layering error. |
| 5 | Pixel cleanliness | 8 | 0 orphans in idle and creak. Creak dust motes are permitted 1 px particles. |
| 6 | Light, form and material | 8 | Top-lit staves, darker underside, hoops distinct from wood. |
| 7 | Value hierarchy in context | 8 | 43% of pixels at 3:1. Warm oak pops on the cool Act 1 wall. |
| 8 | Style and set consistency | 8 | Sits with the tavern props in hand and detail level. |
| 9 | Animation | 7 | Creak is 4 x 150 = 600 ms, which matches the GDD's 0.6 s warning. But GDD R2 says a re-arming tool *shows its progress* over the 18 s. The rearm anim lasts 0.9 s, so the cask is a bare rope stub for about 17 s. The bell gets a 16 s recharge strip; the cask needs one too. |
| 10 | Originality and world fit | 8 | Fits the cellar vaults. |
| | **Overall** | **7.7** | Does not ship. |

**Fixes**
1. Rearm: put the hook behind the cask in frames 0 to 2, or crop the cask under the hook line so the iron is never painted over the staves.
2. Add a re-arm progress state for the 18 s: a few long-held frames (for example 4 x 4000 ms plus the 900 ms drop, like the bell), or a rope that lengthens frame by frame, so R2 is met in the art and not only in code.
3. Start rearm with the cask lowering from behind a vault edge or from the hook, not cut off flat by the canvas edge.

## arena_cask_fall (falling cask, burst, floor shadow)

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 7 | The burst has the correct F3 hazard rim around a Straw and Candle core. The falling cask, which is the thing that hurts the player (18 damage), has no F3 rim. |
| 2 | Silhouette and readability | 7 | Cask and starburst read. The landing-spot shadow cannot be seen at 1x. |
| 3 | Scale, grid and technical fit | 7 | Burst frames 2 to 4 run to x 0..63 and row 0 of a 64 x 48 cell, so the spray is cut off at the canvas. |
| 4 | Outline and line quality | 8 | F3 outside Ink is clean on the burst. Stave shards keep their outlines. |
| 5 | Pixel cleanliness | 7 | 5 orphans in burst. Frames 4 to 6 are 6 to 8 px of scattered specks and splinters with many sub-2 px clusters. |
| 6 | Light, form and material | 7 | The core is a flat Candle blob. The squashed cask in frame 0 keeps its shading, which is good. |
| 7 | Value hierarchy in context | 6 | The burst pops (43%). The shadow tell is N1 and N2 only and reaches 3:1 on **0%** of its pixels: Ink on a dark cellar floor. Runtime modulation can only make it fainter. The 4.3 hazard rule asks for ground telegraphs that are rings or bars with tick marks. |
| 8 | Style and set consistency | 8 | Matches the hanging cask. |
| 9 | Animation | 7 | Burst timing (60 then 6 x 70 ms) and squash anticipation are good. The last three frames barely change (8%, 1%) and linger for 210 ms. The shadow grows 8 to 24 px wide over 600 ms, which matches the creak, but you cannot see it. |
| 10 | Originality and world fit | 8 | Hoops and staves flying apart sell a cask. |
| | **Overall** | **7.2** | Does not ship. |

**Fixes**
1. Redraw the shadow as a telegraph that reads on Act 1's floor: an ellipse with an F3 rim or tick marks around an N2 fill, growing over the 4 frames. It must reach 3:1 against the floor.
2. Give the falling cask a 1 px F3 rim, or at least on its leading (bottom) edge, so the hazard semantic carries from fall to burst.
3. Widen the burst cell (for example 80 x 56) or pull the spray in so frames 2 to 4 do not touch the canvas edges.
4. Merge the last three debris frames into one or two, and clean the sub-2 px splinter specks into 2 px clusters.

## arena_shelf (high shelf: idle, creak, break)

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 7 | M ramp for the lit lip as 6 asks. But M5 and M6 make up nearly the whole top face, so the plank reads yellow-green, not oak. One ramp is doing the wood's job. |
| 2 | Silhouette and readability | 8 | A long plank on brackets with bottles, jars and tankards. The V sag reads at 1x. |
| 3 | Scale, grid and technical fit | 8 | 160 px = 10 tiles. The plank is 6 px thick (rows 14 to 19) as the one-way platform rule asks. Anchor is correct. |
| 4 | Outline and line quality | 7 | The plank correctly has no Ink. Item outlines are clean. The rotated plank halves in break have uneven stair runs. |
| 5 | Pixel cleanliness | 8 | 0.34 per 100 px on idle, inside tavern calibration. |
| 6 | Light, form and material | 6 | Under the lip the plank is a flat band with a few W3 streaks: no grain, no end-grain, no shadowed underside tone. The jars and tankards are 1 or 2 tones. |
| 7 | Value hierarchy in context | 7 | The plank now reads (61% at 3:1, up from 12%). The W2 jars disappear on the dark brick. |
| 8 | Style and set consistency | 7 | Reads more like a tile strip than a hand-drawn tavern prop. Items are simpler than the tavern set's. |
| 9 | Animation | 7 | Creak is 6 x 250 = 1.5 s, exactly the PHASE_SHIFT. The sag builds well, with dust. In break, items jump between rotations with no in-between frame, and the last frame (planks flat at row 51) has nothing to show that it lands on the floor; that is left to runtime. |
| 10 | Originality and world fit | 7 | Generic tavern shelf. Nothing ties it to the Warden or Rat King. |
| | **Overall** | **7.2** | Does not ship. |

**Fixes**
1. Keep M5 and M6 to a 1 to 2 px lit lip. Paint the plank body in W2 to W4 with 2 px grain clusters and a W1 underside row, so it reads as oak with a mouldy lip.
2. Give the jars and tankards a third tone and a top highlight. Lift the jars off W2 so they reach 3:1.
3. Add one storytelling item for the Rat Court or the Warden (a gnawed crown, the Warden's keys).
4. Add an in-between rotation for the items in break frames 3 to 5.

## arena_bell (drowned bell: idle, toll, recharge)

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | T ramp verdigris bronze, C6 glints, a moss strip. The recharge dims correctly. |
| 2 | Silhouette and readability | 8 | Unmistakable bell. The swing reads. |
| 3 | Scale, grid and technical fit | 8 | Cell and anchor are correct. Idle frame 4 has a lone speck at row 59 that changes the bottom row (56 to 59). |
| 4 | Outline and line quality | 7 | Idle and recharge are clean (93 to 95% Ink). The Candle flash frame (toll 2) drops the Ink outline entirely, and its right edge is notched and ragged at 6x. |
| 5 | Pixel cleanliness | 7 | Toll has 12 orphans. In the flash frame, two dark plaque marks are left on the Candle body and read as a pair of eyes. |
| 6 | Light, form and material | 6 | The brightest band (C6, T6) is the bottom lip flare. Under a top key light (4.6.1) the underside should be in shadow, and the crown and shoulder should be the brightest. As drawn it reads as lit from below. |
| 7 | Value hierarchy in context | 7 | 44% at 3:1 idle. Teal on the teal Act 2 wall reads but blends in hue. Spent (recharge frame 0) is right to sink. |
| 8 | Style and set consistency | 8 | Matches the pulpit's world. |
| 9 | Animation | 7 | Idle has two dead transitions (0% change on frames 1 to 2 and 4 to 5), so the 6-frame loop stutters. Toll's anticipation swing is good, but the toll runs 480 ms against a 350 ms ring. Recharge at 4 x 4000 ms matches the 16 s re-arm, which is good. |
| 10 | Originality and world fit | 7 | Drowned bell with moss and plaque fits the Tale. The flash frame looks like the game's ghost enemy: a white bell shape with two eyes. |
| | **Overall** | **7.3** | Does not ship. |

**Fixes**
1. Flash frame: keep the Ink outline, remove the two plaque marks (or flash the plaque Candle as well), and smooth the notched right edge.
2. Relight the bell from the top: T6 and C6 on the crown and shoulder, and the lip flare one step darker with a shadowed inner mouth.
3. Remove the duplicate idle frames, or turn them into a slow 1 px sway or a drip, so all 6 frames change.
4. Shorten the toll to about 6 frames so the ring sequence matches the 0.35 s expansion. Remove the stray idle speck at row 59.

## arena_pulpit (stone pulpit: idle, topple)

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | Stone in N, pedestal in C, T only in the splash. The red hymnal is a good focal accent. |
| 2 | Silhouette and readability | 8 | Lectern basin on a fluted pedestal. The topple arc reads. |
| 3 | Scale, grid and technical fit | 8 | 144 x 96, bottom anchor, binary alpha. |
| 4 | Outline and line quality | 6 | Topple frames 2 to 5 look like the idle sprite rotated in software. At 5x the tilted top edge has uneven stair runs (2, 1, 3, 1), doubled Ink at the corners, and broken interior lines on the slab. |
| 5 | Pixel cleanliness | 7 | 0 orphans, but the rotation leaves ragged one-pixel notches along the slab and pedestal. |
| 6 | Light, form and material | 7 | Top-lit ledge and dark underside on the idle. The splash blobs are pillow-shaded round lumps with dot highlights. |
| 7 | Value hierarchy in context | 7 | Kept low on purpose (14% at 3:1) so the Choirmaster stays on top. It reads, but it sinks into the act wall's stone values. |
| 8 | Style and set consistency | 7 | The rotated frames do not look hand-drawn next to the cask, die and bell. |
| 9 | Animation | 7 | Idle is drips only (1% change per frame). That is acceptable for a set piece, but the GDD gives it nothing to show it is conducting. Topple at 10 x 80 ms has good weight going into the splash. Frames 8 and 9 are nearly empty. |
| 10 | Originality and world fit | 8 | Hymnal with a red ribbon and a lyre crest hint at the Choirmaster. |
| | **Overall** | **7.3** | Does not ship. |

**Fixes**
1. Hand-clean topple frames 2 to 5: even stair runs on the slab edges (1, 2 or 2, 1), single Ink corners, and redrawn interior lines at each angle.
2. Redraw the splash as stepped water shapes in T2 to T5 with a T6 crest and jagged spray, not round blobs with dot highlights.
3. Lift the slab's top ledge and the hymnal one step so the pulpit stays below the boss but separates from the back wall.
4. Merge topple frames 8 and 9, or give the final frame a visible wreck under the waterline.

## arena_die (loaded die: idle, hit, cracked1, hit2, cracked2, break, form)

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | Bone and Ash body with V shadow side and pips: 8 colours, very economical. The F4 and F6 glow on re-form is a nice touch. |
| 2 | Silhouette and readability | 9 | A cube in three-quarter view reads at any size. The crack stages read as damage at 1x. |
| 3 | Scale, grid and technical fit | 7 | The GDD says "waist-high". At 32 px it is two thirds of the 48 px Newcomer, closer to chest height. It does sit cleanly on two tiles. |
| 4 | Outline and line quality | 8 | 100% Ink edge on the still frames, straight clean edges. Crack lines are selective. |
| 5 | Pixel cleanliness | 8 | 0 orphans. Solid clusters. |
| 6 | Light, form and material | 8 | Top face lightest, front mid, side in V shadow: correct key. The front face is a little flat. |
| 7 | Value hierarchy in context | 8 | 51 to 61% at 3:1. Pops on the velvet. |
| 8 | Style and set consistency | 8 | Matches the d20 and the Act 3 set. |
| 9 | Animation | 8 | Hit is a 60 ms Candle flash then settle. Break bursts into shards and form plays a reverse rebuild with sparks. Timings are in the 5.5 hurt and death ranges. |
| 10 | Originality and world fit | 7 | A plain die. Nothing says "loaded" (no lead weight, no shaved edge, no Croupier mark). |
| | **Overall** | **7.9** | Does not ship (0.1 short). |

**Fixes**
1. Add one "loaded" detail: a lead plug in one pip, a Croupier's seal on the side face, or one shaved edge. This lifts criterion 10 and is the cheapest route to 8.0.
2. Bring the height to about 24 to 28 px for waist-high, or get the game-designer to change the GDD to 32 px (the solid-block hitbox depends on it).
3. Break a few front-face pixels into a third tone (a worn edge highlight) so the front face is not flat.

## arena_chips (chip stack: fall, burst)

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | Gold F4 and F5 alternating with grey chips, with the F3 hazard rim as 4.3 asks. Master only. |
| 2 | Silhouette and readability | 8 | A falling stack with speed lines reads. The scatter reads. |
| 3 | Scale, grid and technical fit | 8 | 64 x 56, bottom anchor, binary alpha. |
| 4 | Outline and line quality | 7 | The rim is clean on the stack. The scattered chips in burst are 2 to 3 px slivers with no outline (25% Ink edge). |
| 5 | Pixel cleanliness | 8 | 0 orphans. |
| 6 | Light, form and material | 7 | The vertical highlight column shades the stack like polished metal coins, not clay or bone casino chips. There is no chip edge detail (stripes or inlay). |
| 7 | Value hierarchy in context | 7 | Very strong (84 to 88% at 3:1), but the scattered Gold and Spark pieces use the loot and crit colours, so the aftermath can read as a coin drop. |
| 8 | Style and set consistency | 8 | Fits the Vault. |
| 9 | Animation | 8 | The impact frame squashes the stack and flashes, then the chips scatter over 410 ms. Good weight for a hazard. |
| 10 | Originality and world fit | 8 | Chip rain from the gallery suits the Croupier's ring. |
| | **Overall** | **7.7** | Does not ship. |

**Fixes**
1. Give the chips edge inlays (2 px stripes on each chip's rim) and a flatter, less specular highlight, so they read as casino chips, not coins.
2. Outline the scattered chips in burst with Ink, or make them 3 px or larger, and shift them towards the grey and F4 chips so they do not look like loot.

## Summary

| Prop | Overall | Lowest criterion | Ships |
|:-|-:|:-|:-|
| arena_cask | 7.7 | 7 (3, 4, 9) | No |
| arena_cask_fall | 7.2 | 6 (7, shadow tell) | No |
| arena_shelf | 7.2 | 6 (6, flat plank) | No |
| arena_bell | 7.3 | 6 (6, lit from below) | No |
| arena_pulpit | 7.3 | 6 (4, rotation stair-steps) | No |
| arena_die | 7.9 | 7 (3, 10) | No |
| arena_chips | 7.7 | 7 (4, 6, 7) | No |
