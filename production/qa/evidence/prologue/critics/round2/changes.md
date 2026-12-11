# Prologue art, round 2: what changed

Against the round 1 notes in `../round1/critic-a.md` and `../round1/critic-b.md`, and the eight decisions made after round 1. Sources, scripts and the full rebuild are in `assets/art/_wip/prologue/` (`build_prologue.py` runs everything; the rebuild is byte-identical). Deliverables are in `assets/art/scenes/prologue/`.

Evidence in this folder: `inn`, `coin-a`, `coin-b`, `door`, `door-open`, `road`, `road-wet` (each `_1x` and `_2x`), `props_1x`, `props_4x`, `arrival_1x`, `arrival_2x`, `arrival_crop4x`, `traveller-small_strip_6x`.

Road composites: the sky, the near strip with its top at y 296, the props along the road with the Newcomer (idle frame 0) standing with feet at y 304, and the grass with its bottom at y 360. The wet composite uses the wet sky and the wet strip and shows the far light on the far ridge at the right.

Superseded files deleted: `bg_prologue-coin_640x360`, `bg_prologue-road-far_640x360`, `bg_prologue-road-near_640x72`, `bg_prologue-road-near-wet_640x72`, `fg_prologue-grass_640x40`, `prop_prologue-stone`, `char_prologue-traveller-small_run_strip08`.

## Cross-cutting

| Round 1 note | Round 2 |
|:-|:-|
| d20 trio (F5, F6 and N8 together) in coin, door and door-open | No file has the trio. The door pair has no Ember F and no N8: all its warm light is on the Hearthlight H ramp. The coins have no F and no N8. The inn has F4 and F5 in the lantern and the hearth only, with no F6 and no N8. |
| Hearthlight missing from the door pair | The door pair is lit on H1 to H6 throughout: door edge, grille, lantern, lit window, cobble reflections and interior. |
| Runtime tint | Decision 5: no tint is applied to the stills, so each one is valued to read as delivered. |
| AI paint-over texture, speckle | Each still is quantised material by material (`tools/bandq.py`), so each material uses its own ramp. A majority filter, a minimum-cluster pass and an orphan sweep follow. Every file has 0 isolated single pixels. |

## 1. Inn

| Round 1 fix | Done |
|:-|:-|
| Value lift: N5 and N6 at 15% or more, N1 under 15% | The source is now an image edit of the round 1 pick with flat grey window daylight. The neutrals are rank-mapped. Result: N5 14.9%, N6 8.7% (23.6% together), N7 2.9%, N1 6.2%. |
| Newcomer coat C2, C3, C4; scarf W3, W4, W5 with a W6 rim | The coat uses Slate C2, Steel C3 and Damp C4, with C4 top light on the shoulders. The scarf uses W2 to W5, with a Straw W6 rim on the upper edge round the knot. The hair is a dark crop in Ink, Soot and Umbra. |
| A readable empty purse | The generated lump is removed. A slack leather pouch is drawn by hand on the table, about 24 x 10: a round body, a cinched neck, an open mouth that is dark and empty, and a loose Honey drawstring. It has an Ink outline. |
| Ink outlines on the key figures | An Ink outline runs round the Newcomer where the figure meets the room. A partial Ink outline runs round the tinker. |
| Clean hands, clusters, faces | The edit regenerated the tinker's hands (one open and raised) and the crowd's faces. Clusters are cleaned as above. |
| Steam on the coats | The edit adds one wisp, and three 2 px Bone and Pewter wisps are drawn off the pegged coats. |
| No indoor puddle reflection | The floor is dry boards. |
| One small Flame | The hearth's opening is darkened one step, and a small mean fire is drawn under the pot: three short Flame tongues with Gold cores, Char logs, Ink coals and a two-band Dark oak pool. |

## 2. Coin (now two stills, decision 1)

| Round 1 fix | Done |
|:-|:-|
| One coin, not two | coin-a: a new generation with one coin and the hand pushing it with two fingertips. A dark wet streak behind the coin shows the push. coin-b: the same frame with only the hand region replaced from an image edit (the hand removed), so the two frames match outside the hand. The same coin lies die face up, and the ale cup is untouched. |
| Hand anatomy, no red mark | The hand is clean, with separate fingers and nails. Skin is W1 to W5 on its own material ramp. There is no red anywhere in either still. |
| Tarnished silver: N5, N6, N7, W1 and W2 tarnish; no F5 and no N8 | The coin is drawn by hand. The face is Pewter N6, with an Ash N5 lower crescent and a Bone N7 rim highlight at the top under the window light. A broken Dark oak tarnish ring runs inside the rim, with Dark oak flecks. The milled edge is Ash with Dusk reeding, and the coin has an Ink outline. Neither still has F5, F6 or N8. |
| Reliefs by hand: a solid tankard; a flat die face with one pip, not a cube | coin-a: a tankard in low relief, about 23 x 18 (body, lid, foot and handle), set in a Char recess. coin-b: a flat raised square about 28 x 15 with rounded corners, a Bone top edge, an Ash lower edge and one sunk Ink pip. |
| Cold light, not candlelit | The candle is gone. Cold window light comes from behind. The table is Dark oak with Pewter wet glints. |
| Size versus spec | Two full-screen 640 x 360 stills, per decision 1. |

## 3. Door (closed)

| Round 1 fix | Done |
|:-|:-|
| Hearthlight remap | The image is quantised with H, then F4 goes to H4, F5 to H5, F6 to H6, N8 to H6 and W6 to H5. The Arcane colours go to the neutrals. |
| Light round the whole frame | A 1 px H5 line runs in the gap round the whole leaf (arch top, hinge side and latch side), with an H4 outer step. An H6 core sits at the latch gap, and an H6 and H5 line runs along the sill. |
| Tame the lantern | Outside the lantern itself, the wall pool steps down one band: H5 to W5, W5 to W4, W4 to W3. H6 stays only in a small core of the glass. |
| Strip the baked rain | Decision 3: the image is edited with every rain streak removed. The cobbles stay wet. |
| Clean plaster; solid sign tankard | Same edit: flat plaster panels, and the sign's tankard is one solid shape with no interior marks. |

## 4. Door (open)

| Round 1 fix | Done |
|:-|:-|
| Lock the surround to the closed frame | door-open is the closed frame plus a masked patch: the leaf opening, the step and a trapezoid of flood on the cobbles in front. `door.py` verifies this on every build: 38,183 px differ, all inside the patch. Every other pixel is copied from `door`. |
| Hearthlight interior | Same remap as the closed door: the interior, the flood and the reflections are all on H. |
| Make it the Flagon: bar, clock at a minute to midnight | The image is an edit of the closed door, opened on a bar with patrons, bottles, a hearth and a ring chandelier with four lights. A clock is drawn by hand above the bar: a Bone face about 11 px across, an Ink rim, Ash quarter ticks and no numerals. The hands are at a minute to midnight, with the hour hand just short of twelve and the minute hand a minute before the hour. |
| Spill on the inner jamb faces | A 1 px H4 edge runs just inside the doorway. Not done: the lit edges on the potted plant. |

## 5 and 6. Road, dry and wet

| Round 1 fix | Done |
|:-|:-|
| Redraw the strip by hand: no dashed lines | `road_ground.py`, 640 x 64, tileable. Two ruts wander, holding for 30 to 60 px and then moving 1 px. Each rut is Char W1 with a Soot far inner wall, a Char near wall and a broken 1 px Oak W3 lit lip on the far edge only (random runs of 5 to 27 px with gaps of 2 to 11 px, never a fixed interval). Between the ruts is a patchy grassy crown in L1 and L2 with gaps of bare earth. Embedded stones are Dusk N4 with a 2 px Ash N5 top. Gravel clusters are 2 to 3 px. The far verge is ragged, with grass tongues and bites, and the near verge is grass. The top sits at y 296 in game, and feet land on row 8. |
| Wet twin: water in the ruts; puddles catching the far light; everything wet | The geometry is identical, one value step darker. The ruts hold standing water (Deep C1 body, Slate C2 inner wall). Twelve irregular puddles have a C2 body, a C3 sky-reflection band and a C1 rim. Each puddle catches the far warm light with an H3 and H4 glint on its far edge and has a C4 ring glint on its near side. Short H3 and C3 runs light the rut water. Stones have a C4 top. The verge is beaten down to L1 with C3 sheen on the tallest blades. A 1 px Dusk N4 lip sits at the bottom. |
| Recolour the afterglow off F3 and F2 to Wine and Dusk or Dark oak | F3 goes to W2, F2 to F1 and W4 to W3. W3 stays only as the thin rim at the sun line (0.22% of the frame). There is no F2, F3 or F4 in either sky. |
| Ground band about 30%; a darker hill between sky and road | The sky is lifted 30 px. The generated hills are replaced by three hand-drawn ridges: a far Slate ridge with a Dusk lip and a ruined wall, a mid Umbra ridge with four gallows-thin trees, and a near Soot hill with thorn-bush humps. A field runs below it with Ink hedgerows, their tops catching Moss dark. Ground from the near crest down is about 30% of the frame. |
| Wet sky with the same layout | Decision 6: the same frame with no warm pixel. Clouds drop one step to Umbra and Slate, and the ridges drop one step. The cut is one frame. |
| Comb-like foreground grass | 640 x 48, tileable, bottom at y 360. Clumps of 4 to 9 curved blades lean with the wind at varied heights (5 to 34 px) and spacings (8 to 30 px). Soot inner clumps sit on an undulating Ink base. |
| Light on the ground from the horizon | Not done: the strips tile and scroll, so light that depends on screen position cannot be baked into them. The runtime light layer could add it. |

## 7. Props

Every prop is drawn shape by shape in code (`props.py`). Each has a 1 px Ink outline, a top key with 3 tones and a highlight per material, ground contact on the bottom row, and binary alpha.

| Round 1 fix | Done |
|:-|:-|
| Four waymarkers at 24 x 32, notched 7, 5, 3, 1 | Rough standing stones, not headstones: they taper, the top is slanted and broken differently on each stone, and a chip is missing from one shoulder. The top edge is Pewter, the lit face Ash, the body Dusk and the far side and foot Umbra. There are weathering pits, lichen at the foot and a lichen patch on a shoulder. The tally notches are 2 px wedges, 6 px deep, each with an Ink core, an Umbra far wall and a Pewter lit lower lip. Five is four cuts with a 2 px gouge rising across them. Seven is a five-gate with two cuts below it. There are no numerals or letters. |
| Shrine: a readable tipped dice cup and a dead candle | 32 x 53. A roofed niche on a post. Inside is one touching group: a tipped dice cup with its Honey rim seen at an angle round a dark mouth, a die rolled out of it (Bone top face, Pewter front, one Ink pip), and a dead candle stub with a pooled drip and a bent wick. There is no flame. |
| Signpost leaning, blank arms | 36 x 55. The post leans 3 px off vertical over its height. Two blank arms point opposite ways, with nail heads and grain streaks. |
| Tree: no ember pixel | 60 x 101. A bare tree leaning hard with the wind, in Soot, Umbra and Dusk with a lit top. The hollow is Ink, and the tree has no Ember or Flame pixel. |
| Cart turned back, lantern | 72 x 51. The shafts rest on the ground to the left, the way it came. It has a spoked wheel, plank seams, and a canvas cover in three tones plus a highlight (N3, N4, N5, N6) with rope ties. A tail pole carries a hanging lantern (iron frame, H4 and H5 glass, H6 core). |
| Far light (new) | `prop_prologue-farlight.png`, 40 x 20. A long low farmhouse on a far crest, in Ink against a flattened, stepped Hearthlight glow (H1, H2 and H3; no soft glow). Three lit panes in a row (H5, H6, H4), never a pair that could read as eyes. A chimney wisp leans into the wind. |

## 8. Arrival traveller

| Round 1 fix | Done |
|:-|:-|
| Rescale to the plate | 35 px from hood to boot, in a 48 x 48 cell with the feet at (24, 47), for the title painting's door of about 52 px. Per decision 8, the spec will be amended. |
| 4-frame walk, not a run; no head bob over 1 px | `char_prologue-traveller-small_walk_strip04.png`: contact, down, passing, up. The body drops 1 px on the down frame only. The planted foot moves back 2 to 4 px a frame. |
| Cloaked; rim on the hood and shoulders only; Steel tunic; amber scarf | A hooded Soot cloak with an Umbra fold and an Ink hood hollow. A Straw W6 rim runs along the hood's crown and back edge down to the shoulder. Steel C3 shows at the cloak's opening. The Honey scarf is knotted at the neck, and its tail flutters behind on a different path in each frame. Master palette only. |
| Facing | Faces right; the game flips it. `arrival_*` shows it flipped, walking left along the lane towards the door, with the idle standing at the door. |
| Idle | `char_prologue-traveller-small_idle.png`, 48 x 48, with the scarf tail hanging. |
| Checked over `title/far.png` | Placed at x 226 to 360 on the lane, with the feet at y 304 to 306 (`arrival_crop4x`). |

## Palette check (my own run)

`python3 assets/art/_wip/prologue/tools/check.py`: the master 32 plus H. It reports the accent ramps used, the d20 trio and isolated single pixels.

| File | Size | Alpha | Off-palette | Accent | Trio | Orphans | Colours |
|:-|:-|:-|:-|:-|:-|:-|:-|
| bg_prologue-inn | 640x360 | binary | 0 | none | no | 0 | 18 |
| bg_prologue-coin-a | 640x360 | binary | 0 | none | no | 0 | 12 |
| bg_prologue-coin-b | 640x360 | binary | 0 | none | no | 0 | 10 |
| bg_prologue-door | 640x360 | binary | 0 | H | no | 0 | 24 |
| bg_prologue-door-open | 640x360 | binary | 0 | H | no | 0 | 24 |
| bg_prologue-road-sky | 640x360 | binary | 0 | none | no | 0 | 10 |
| bg_prologue-road-sky-wet | 640x360 | binary | 0 | none | no | 0 | 5 |
| bg_prologue-road-near | 640x64 | binary | 0 | none | no | 0 | 8 |
| bg_prologue-road-near-wet | 640x64 | binary | 0 | H | no | 0 | 13 |
| fg_prologue-grass | 640x48 | binary | 0 | none | no | 0 | 2 |
| prop_prologue-cart | 72x51 | binary | 0 | H | no | 0 | 11 |
| prop_prologue-shrine | 32x53 | binary | 0 | none | no | 0 | 14 |
| prop_prologue-signpost | 36x55 | binary | 0 | none | no | 0 | 8 |
| prop_prologue-tree | 60x101 | binary | 0 | none | no | 0 | 4 |
| prop_prologue-waymark-7, -5, -3, -1 | 24x32 each | binary | 0 | none | no | 0 | 7 each |
| prop_prologue-farlight | 40x20 | binary | 0 | H | no | 0 | 8 |
| char_prologue-traveller-small_walk_strip04 | 192x48 | binary | 0 | none | no | 0 | 9 |
| char_prologue-traveller-small_idle | 48x48 | binary | 0 | none | no | 0 | 9 |

Value caps (`scenepix.report`):

- **road-sky:** cap N4; 499 px above it, all Oak W3, the sun-line rim.
- **road-sky-wet:** 0 px above N4.
- **road-near:** 0 px above N5.
- **road-near-wet:** 159 px above N5. Of these, 18 are H light colours and 141 are Damp C4 wet glints, all reflected light.

Tiling: in each tileable strip, the change across the wrap seam (3, 5 and 7 rows) is within the range between neighbouring columns (2.6 to 3.7 on average). The strips are built from periodic noise, and their features wrap.

Colour use in the stills (% of frame):

- **inn:** N4 17.3, N5 14.9, N3 13.9, N2 11.0, N6 8.7, W2 8.1, N1 6.2, W3 5.5, W1 5.2, N7 2.9, W4 1.9, C3 1.9, C2 1.1, W5 0.7, C4 0.7, F5 0.08, W6 0.07, F4 0.02.
- **coin-a:** no F, no N8.
- **coin-b:** no F, no N8.
- **door:** no F, no N8, no A.
- **door-open:** no F, no N8, no A.

## Known gaps I could not close

- **Inn.** The tinker's outline is partial: it is drawn where his silhouette meets the lighter room, not where it meets his darker neighbours. The tinker's group keeps a warm, lantern-lit skin. The generator's crowd is cleaner than in round 1, but it is still a quantised paint-over rather than hand-placed clusters.
- **Coin.** The reliefs are hand-drawn. The hand, the table and the cup are quantised from the generation. There is a small seam at the top-left corner of the cup's mask.
- **Door-open.** The interior through the doorway is busy. The plant's lit edges are not drawn.
- **Traveller.** At 35 px the cloak is a dark mass against the title's dark stone wall. It separates by its Ink outline, the Straw rim and the scarf, not by its body value.
- **Road strip.** It is still a side-on band of horizontal features (verge, rut, crown, rut, verge). It reads as a track, but it is the least painterly layer in the set.
