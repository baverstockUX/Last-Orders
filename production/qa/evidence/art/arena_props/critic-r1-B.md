# Boss-arena props: critic round 1, critic B (technical-artist and animation lens)

Date: 2026-12-07. Rubric: `design/art/art-bible.md` Appendix A, read with sections 4, 5.5 (enemy and boss timing baselines), 6 and 8.2. Context: `design/gdd/boss-arenas.md` section 3.

**Verdict: none of the seven ships.** All seven are under the 8.0 ship line. The shelf also has one criterion under 6 (value, 5). All of them pass the automated palette check: 0 off-palette pixels and binary alpha in every strip.

## Method and calibration

- I measured every strip with PIL (`/tmp/crit/an.py`). For each one I took the palette ID counts against the 32 master colours and the four ramps, the share of outer edge pixels that are Ink N1, and the interior pixels with no same-colour 4-neighbour (orphans). I also took the share of the sprite's pixels at 3:1 or better against the median luminance of its act's `mid.png`. Per-frame change comes from `metrics.md`.
- I looked at 4x to 5x crops composited over each act's far and mid layers, and at the contact sheet and `mock_die_crop1_3x.png`.
- **Calibration, orphans per 100 opaque pixels:** tavern props score 0.0 to 0.9 (cellar bell 0.0, ghost table 0.1, founder portrait 0.9). Act 1 `tiles.png` scores 0.6 and the cellar grunt attack scores 2.8. The croupier card at 5.3 is the one outlier.
- **Calibration, Ink share of the outer edge:** tavern props 95 to 100%. Act 1 tiles 0%, which is correct per 8.2 because gameplay tiles carry no Ink outline.

| Sprite | Orphans /100 px (frame 0) | Ink share of outer edge | Pixels at 3:1 vs act bg |
|:-|-:|:-|:-|
| arena_cask | 5.3 | idle 94%, creak 85% | 29% (Act 1) |
| arena_cask_fall | 6.5 | fall 81%, burst 65% | 28 to 30% |
| arena_shelf | 3.5 | 95 to 98% | 12% |
| arena_bell | 1.4 | idle 92%, toll 80% | idle 30%, toll 38%, **spent 2%** |
| arena_pulpit | 1.6 (topple frames average 116 orphans each) | idle 86%, topple 69% | 23% |
| arena_die | 2.2 | 64 to 79% | 61 to 75% (Act 3) |
| arena_chips | 2.2 | fall 74%, burst 43% | 45 to 55% |

## arena_cask (hanging cask: idle, creak, spent)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 7 | Oak W1/W3/W4/W5 with Pewter hoops is right. The folder is tagged ramp M but uses no M steps. The wood skips W2, so the jump from shadow to mid is hard. |
| 2 | Silhouette | 8 | A cask in a rope cradle reads at 1x. Creak shows only through dust specks; the silhouette itself does not tilt. |
| 3 | Technical fit | 7 | Binary alpha and naming are correct. Idle sways by translating the whole figure (x 3..27, 4..28, 3..27, 2..26), so the hook at anchor [16, 0] slides 1 px off its ceiling mount. |
| 4 | Outline | 7 | 94% Ink in idle. Creak drops to 85% because the dust specks are unoutlined. |
| 5 | Cleanliness | 6 | 5.3 orphans per 100 px, about 8x the tavern-prop baseline. The single pixels sit along the stave lines and hoops. |
| 6 | Light and form | 6 | The staves are shaded dark at both sides with a light centre: symmetric cylinder banding, not a top key. The barrel's top is not lighter than its bottom, and it has no rim. |
| 7 | Value in context | 6 | Only 29% of pixels reach 3:1 against the Act 1 mid layer; W3 wood is about 2.5:1. It reads through its outline, not its mass. |
| 8 | Set consistency | 7 | Same hand as the tavern barrels, but noisier. |
| 9 | Animation | 6 | 4 frames at 160 ms and 150 ms is within 20% of the 150 ms baseline. The sway is a translation, not a rotation about the hook (see 3). Creak has no stronger key pose than idle, so the 0.6 s creak in GDD R1 is told by dust alone. |
| 10 | World fit | 7 | Fits the cellar; nothing story-specific. |
| | **Overall** | **6.7** | |

**Top fixes**
1. Pivot the sway about the hook. Keep the hook and the top rope pixels fixed at x 15..16 in every frame and rotate the cradle and cask through 1 px steps below it. Creak gets a wider 2 to 3 px swing with the rope visibly fraying, so it differs from idle in silhouette, not just in specks.
2. Re-shade the cask for a top key: the top third one step lighter (W4 to W5 highlight on the top hoop and the lid edge), the lower third into W1 and W2. Add W2 so the ramp runs W1, W2, W3, W4 plus a W5 highlight with no skipped step. Remove the symmetric light centre stripe.
3. Clean the single pixels on the staves and hoops down to the tavern baseline (under 1 per 100 px). Give the creak dust an Ink outline, or make the specks 2 x 2 clusters.

## arena_cask_fall (falling cask: fall, burst)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 7 | Same oak ramp. The splash in W4/W5 reads as ale, which is good. |
| 2 | Silhouette | 8 | The squash on impact (frame 0) and the flying hoop ellipse read instantly. |
| 3 | Technical fit | 7 | The bottom row drifts 47, 46, 47 across frames 0 to 2, so the impact frame lifts off the floor by 1 px. |
| 4 | Outline | 6 | 65% Ink edge in burst; the splash lobes and staves are partly unoutlined. |
| 5 | Cleanliness | 6 | 6.5 orphans per 100 px on the fall frame, the worst in the set. |
| 6 | Light and form | 6 | Same banded staves as the hanging cask. The splash is flat. |
| 7 | Value in context | 6 | 28 to 30% at 3:1. |
| 8 | Set consistency | 7 | Matches arena_cask, so it carries the same faults. |
| 9 | Animation | 7 | 6 frames at 70 ms is within the 60 to 80 ms attack baseline. Change per frame is 34, 51, 53, 27 and 12%: a strong hit and a clean decay. The single fall frame has nothing to show speed (no stretch or smear). |
| 10 | World fit | 7 | Ale splash and a flying hoop: clearly the cellar. |
| | **Overall** | **6.7** | |

**Top fixes**
1. Fall frame: stretch the cask 2 to 3 px vertically and add 1 to 2 Ink smear lines above it, so the drop reads as fast in its single frame. Apply the same top-key re-shade as the hanging cask so the two sprites match at the handover.
2. Lock the bottom row at 47 in every burst frame (frame 1 sits at 46).
3. Outline the splash lobes and the stave fragments in Ink, or shade their edges in the darkest local tone. Clear the 51 orphans on the fall frame.

## arena_shelf (centre high shelf: idle, creak, break)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 7 | The M5 lit lip follows section 6. Bottles use L, F and C6 glints. 20 colours, inside the lock. |
| 2 | Silhouette | 7 | A long plank with stock on top. The V-sag in the break reads well. The bottles are 3 px wide and mush together at 1x. |
| 3 | Technical fit | 6 | Anchor [0, 0] is top-left, while the six sibling folders use top-centre or bottom-centre. The centre bracket detaches and floats free below the shelf in break frame 2. The bottom row wanders 33 to 51. |
| 4 | Outline | 6 | The plank has a full Ink outline (95 to 98%). This is a perch, a gameplay platform, and 8.2 and the Act 1 tiles (0% Ink) use the darkest ramp tone plus the lip instead. Break frames carry 15% interior Ink. |
| 5 | Cleanliness | 6 | 3.5 orphans per 100 px, about 6x the Act 1 tiles, mostly on bottle labels and tankard glints. |
| 6 | Light and form | 6 | The plank is two flat tones under the lip, with no third tone or underside shadow. |
| 7 | Value in context | **5** | Only 12% of pixels reach 3:1 against the Act 1 mid layer. The W3 plank is about 2.5:1, so the perch players stand on does not pop; it reads as background dressing. |
| 8 | Set consistency | 6 | The outline treatment drifts from the Act 1 platforms it sits among. |
| 9 | Animation | 7 | Creak at 4 x 120 ms with a 13 to 15% gentle sag, and break at 8 x 80 ms with a 24 to 39% fall: clear anticipation. The floating bracket breaks continuity. |
| 10 | World fit | 8 | Bottles, small kegs and tankards: the cellar's stock, and it tells the story of what falls. |
| | **Overall** | **6.4** | **Fails on criterion 7 under 6.** |

**Top fixes**
1. Treat the plank as a platform. Drop the outer Ink outline, use the darkest oak tone (W1) for its edges, keep the 2 px M5 lip and lift the plank face to W4, so the collision surface reaches 3:1 against the Act 1 mid layer.
2. Fix the anchor convention. Either top-centre [80, 0], or document why the top-left is needed in the sprite.json note. Keep the centre bracket attached to the wall (or falling on a continuous arc) through break frames 1 to 3.
3. Simplify the stock. Merge the bottles into 2 px-wide clusters, cut the label glints, and shade the plank in three tones with an underside shadow.

## arena_bell (drowned bell: idle, toll, spent)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | Teal T verdigris with Steel C, a T6 rim as section 4.6 asks for Act 2, and a Candle N8 flash on the hit. |
| 2 | Silhouette | 8 | A flared bell on a hook; the swing in toll is visible in the silhouette. |
| 3 | Technical fit | 8 | The hook stays at row 0, alpha is binary, and the cell and anchor are consistent. |
| 4 | Outline | 8 | 92% Ink in idle. |
| 5 | Cleanliness | 8 | 1.4 orphans per 100 px, the cleanest in the set. |
| 6 | Light and form | 7 | The horizontal bands are decorative but sit close to banding. The top key holds. |
| 7 | Value in context | 6 | Idle is fine (30%). **Spent: 2% of pixels at 3:1.** The re-arming bell disappears into the Act 2 wall. |
| 8 | Set consistency | 8 | |
| 9 | Animation | 7 | Toll: 8 x 60 ms, with a full Candle flash on frame 2 and then a swing out and back. Good weight. The ring arcs are thin, dashed 1 px lines that break up at 1x. Spent: 4 x 200 ms with 5% change, a loop with no progress. |
| 10 | World fit | 7 | Verdigris and drowned: it fits, but it is a generic bell. |
| | **Overall** | **7.5** | |

**Top fixes**
1. GDD R2 asks for re-arm progress shown in the bell's verdigris glow. Replace the 4-frame spent loop with a staged re-arm set: 3 to 4 states, each lighting another band of T5/T6 from the lip upwards. This also lifts the spent bell above 3:1.
2. Draw the toll ring arcs as solid 2 px arcs in T5 with a C6 core, not 1 px dashes, so they survive 1x.
3. Add one story detail, for example a choir mark or a weed tangle on the crown, to move it off a generic bell.

## arena_pulpit (Choirmaster's pulpit: idle, topple)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 7 | The stone is Steel C3 and Slate C2 rather than the Teal T ramp, which is allowed. 7% of idle pixels are Candle N8, a full-width rail highlight, which spends the brightest tone on dressing. |
| 2 | Silhouette | 7 | The pulpit and basin read. The bone-white object on top (baton? quill? bone?) is ambiguous at 1x. |
| 3 | Technical fit | 7 | The anchor at bottom centre is correct. At 94 x 93 px it is very large for a prop that blocks nothing. |
| 4 | Outline | 7 | 86% Ink in idle and 69% in topple; the splash spikes are unoutlined. |
| 5 | Cleanliness | 7 | Idle is clean (1.6 per 100 px). Topple frames average 116 orphans each, mostly from the splash and debris. |
| 6 | Light and form | 7 | The stone panels, moss and lyre emblem are distinct materials. |
| 7 | Value in context | 6 | The Candle rail is the longest bright line in the arena and sits at the boss's spawn, so it competes with the Choirmaster. 23% of pixels at 3:1. |
| 8 | Set consistency | 7 | |
| 9 | Animation | 7 | Topple at 10 x 80 ms with a crack, lean, fall and splash. The weight is good. Idle is 4 frames with 1% change, effectively a still; frames 8 and 9 of topple are near-identical. The splash is a spiky teal starburst, which is the hazard shape language from 4.3 used on a cosmetic event. |
| 10 | World fit | 8 | The lyre emblem and the choir pulpit sell the Choirmaster. |
| | **Overall** | **7.0** | |

**Top fixes**
1. Bring the rail highlight down from N8 to N7 or C5, and keep N8 to a few specular pixels, so the boss stays the brightest figure in the arena.
2. Redraw the splash as rounded water lobes and droplets (T4 to T6, C6 tips) instead of spikes, and outline it. Use topple frame 9 for a settling ripple, or cut it.
3. Make the object on top unambiguous. A conductor's baton or an open hymnal, held by a clear silhouette.

## arena_die (loaded die: idle, hit, cracked, break, form)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 8 | The Bone N7 body is "die body" in the palette table. Velvet pips, and F4 seams with an F5 spark when it re-forms: meaningful colour. |
| 2 | Silhouette | 8 | The cube reads instantly. Cracked is distinct from idle. |
| 3 | Technical fit | 6 | GDD R3 says "waist-high". The die is 36 px against the 48 px Newcomer, which is chest-high in `mock_die_crop1_3x.png`. Either the art or the GDD is wrong. |
| 4 | Outline | 7 | 77% Ink outer edge. The top face is so thin that its back edge doubles against the outline. |
| 5 | Cleanliness | 7 | The pips are irregular blobs (some cross- or club-shaped) rather than one consistent pip stamp. |
| 6 | Light and form | 7 | Top light, darker right face, three tones. |
| 7 | Value in context | 6 | It is the brightest and largest mass in the mock and pulls the eye before the hero. Section 3 asks props to sit lower in value. |
| 8 | Set consistency | 7 | |
| 9 | Animation | 8 | Hit 3 x 60 ms with a Candle flash, break 6 x 70 ms, form 6 x 80 ms: all inside the baselines, with clear reads. |
| 10 | World fit | 8 | A loaded die that heals along glowing seams is a good story beat for the Croupier. |
| | **Overall** | **7.2** | |

**Top fixes**
1. Settle the height with the level-designer. Redraw at about 26 to 28 px for waist-high, or amend the GDD. The collision box should follow whichever wins.
2. Drop the front face from N7 to N6 with N7 only on the top face, so the die reads as solid and the hero still wins the value contrast.
3. Make one 3 x 3 pip stamp and reuse it on every face. Open the top face to 3 to 4 px deep so its edge does not double the outline.

## arena_chips (chip rain: fall, burst)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette | 6 | 17 to 18 colours spread across F1 to F6 and V2 to V5. Ember red F3 is a fill colour here, where 4.3 reserves it for hostile rims. Ramps are doing many jobs. |
| 2 | Silhouette | 7 | It reads as a chip stack. The two grey prongs on top are unexplained. |
| 3 | Technical fit | 7 | Binary alpha; the bottom row is locked at 39. |
| 4 | Outline | 6 | 43% Ink edge in burst; most of the scattered chips have no outline. |
| 5 | Cleanliness | 6 | Alternating 1 px edge stripes down the stack read as banding. |
| 6 | Light and form | 6 | The stack is a flat stripe pattern with no cylinder shading or top key. |
| 7 | Value in context | 6 | The Velvet V4 chips sit on a Velvet-heavy Act 3 layer; 45 to 55% of pixels reach 3:1. |
| 8 | Set consistency | 7 | |
| 9 | Animation | 7 | Burst at 6 x 70 ms with a squash on frame 1 and a scatter. The single fall frame has no speed read. |
| 10 | World fit | 7 | Casino chips fit the Vault. |
| | **Overall** | **6.5** | |

**Top fixes**
1. Cut the palette to one chip colour pair (for example V3/V5 with an N7 edge) and keep F3 for a thin hostile rim only, per 4.3. That drops the count to about 10 colours and reads better against the Velvet background.
2. Replace the alternating stripes with 2 px edge notches and shade the stack as a cylinder: lighter top chip and a darker lower side. Remove the prongs, or make them clear smear lines.
3. Outline the burst chips in Ink, or give each a darkest-tone edge, so the scatter does not dissolve into the background.

## Cross-set notes

- Four of seven sprites sit at 30% or less of pixels at 3:1 against their act's mid layer. The set relies on Ink outlines for readability rather than on value. "Boss arenas push their act's temperature to its extreme" (4.4) does not license the gameplay props sitting this close to the background.
- Two of the GDD tells are not in this set: the cask's growing floor shadow (R1) and the chip rain's gold floor ring (0.9 s tell). Confirm that they are runtime VFX with their own specs.
- The anchor conventions differ: three are hung from top-centre, the shelf uses top-left, and the rest use bottom-centre. Document this in each sprite.json note.
