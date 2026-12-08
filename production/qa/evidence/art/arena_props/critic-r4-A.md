# Boss-arena props: critic A, round 4

Lens: art director. Rubric: art bible Appendix A, read against sections 3, 4, 6 and 8.2. Context: `design/gdd/boss-arenas.md` (Detailed Rules). Ship rule: overall 8.0 or better, no criterion below 6, palette check passed (metrics.md: 0 off-palette, binary alpha on every strip, so the automated check passes for all five).

Method: I looked at every strip myself, re-cut at 3x to 5x nearest neighbour on a dark ground with PIL (`/tmp/crit/`), at 1x in the five `mock_*_1x.png` composites with the 48 px hero, and against the shipped `arena_cask` and `arena_die` and `prop_tavern-kegs_116x66.png` for calibration. Metrics are taken from metrics.md; earlier critiques were not used to set scores. The chip-rain floor ring is ignored as instructed. Criterion 9 applies to all five (all animated), so each overall is the mean of ten.

## Summary

| Prop | Overall | Lowest | Verdict |
|:-|-:|-:|:-|
| arena_cask_fall | 7.9 | 7 | Not ship (one clean-up pass away) |
| arena_shelf | 7.2 | 6 | Not ship |
| arena_bell | 7.7 | 7 | Not ship |
| arena_pulpit | 7.5 | 6 | Not ship |
| arena_chips | 7.6 | 7 | Not ship |

Calibration note: the shipped `arena_cask` and `arena_die` are the bar. The cask_fall in-flight frames match the shipped cask exactly; the gap for every prop in this round is in the animated break-up and end states, not in the rest poses.

## arena_cask_fall (M ramp, 80 x 56, anchor [40, 55])

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | M ramp only; F3 rim outside the Ink line as 4.3 asks; W5 and W6 ale; Pewter speed lines. |
| 2 | Silhouette and readability | 8 | Falling cask and the burst crown read at 1x in the mock; the shadow telegraph is the clearest hazard read of the set. |
| 3 | Scale, grid and technical fit | 8 | Cell, anchor, binary alpha; burst and shadow bottom row 55 on every frame. |
| 4 | Outline and line quality | 7 | In burst frames 1 and 2 the flying staves have kinked diagonals where the dark hoop fragments break the run; they read as twigs, not curved staves. |
| 5 | Pixel cleanliness | 8 | 4 orphans over the strip; the 1 px droplets are deliberate spray. |
| 6 | Light, form and material | 8 | Fall frames are the shipped cask's form; staves keep a lit top edge. |
| 7 | Value hierarchy in context | 8 | Shadow and burst pop over the Act 1 floor; the cask stays under the Warden in value. |
| 8 | Style and set consistency | 8 | Same hand as arena_cask and the tavern kegs. |
| 9 | Animation | 8 | Squashed contact frame, splayed staves, hoop bounce to the right, pooling; timings match the note. |
| 10 | Originality and world fit | 8 | Cellar cask and spilt ale; fits Act 1. |
| | **Overall** | **7.9** | **Not ship** |

Fixes:
1. Burst frames 1 and 2: redraw the airborne staves as curved slats (2, 2, 3 step runs, W2 underside, W4 top edge) and move the hoop fragments to the ends of the stave instead of the middle, so they read as barrel staves.
2. Burst frames 4 and 5 (the hold): give the spilt ale volume. Right now it is a 2 to 3 px line that reads as a strip of debris. A 3 to 4 px W5 pool with a W6 foam crest along its top and a W3 edge would make the hold read as ale, not wood.

## arena_shelf (M ramp, 160 x 64, anchor [0, 14])

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | Plank lip in M as on the Act 1 plank tiles; stock in W, L1 and F1 glass; brackets in neutrals. |
| 2 | Silhouette and readability | 6 | Idle and creak read well as a platform. The break end state does not show what the GDD describes (the shelf "falls ... anyone under it when it lands"; "gone for the rest of the fight"): the halves stay up as two lit-lipped diagonal planks that look like walkable ramps with no collision, against section 6 ("none of which may look solid if it is not"), and the stock leaves the cell, so the thing that hits the floor is never drawn. |
| 3 | Scale, grid and technical fit | 7 | Anchor, no Ink on the plank by rule, binary alpha. Break frames reach row 63, the cell edge, so falling stock is clipped at the bottom of the cell. |
| 4 | Outline and line quality | 7 | The rotated halves step cleanly; the brackets are 1 px lines that thin out to near nothing at 1x. |
| 5 | Pixel cleanliness | 8 | 0 orphans; the dust specks are deliberate. |
| 6 | Light, form and material | 7 | Plank has lip, mid and dark underside. Tumbling kegs lose their hoops and become flat two-tone blocks (break frames 3 to 6). |
| 7 | Value hierarchy in context | 8 | Plank 55% at 3:1; the walkable edge is the brightest line in the mock. |
| 8 | Style and set consistency | 7 | Rest-state stock matches the tavern kegs and bottles; tumbling stock goes off model (kegs read as sacks). |
| 9 | Animation | 7 | Creak bow, centre crack and dust are good and the 1.5 s timing matches. Break hinge reads, but the stock slides as rigid clumps and changes shape between frames. |
| 10 | Originality and world fit | 7 | A cellar shelf with its stock; the end state undersells the GDD beat (a shelf that falls on someone). |
| | **Overall** | **7.2** | **Not ship** |

Fixes:
1. Make the end state read as not solid: either drop the halves fully (hang near vertical from the brackets, or splinter them at the hinge) or take the lit M lip off the broken halves and darken them to N3 or N4, so no lit plank surface remains without collision.
2. Draw the impact: add a separate debris or landing strip (or let the stock land on a floor row inside a taller cell) so a player sees what hits the floor and where; keep everything 2 px clear of the cell edge.
3. Keep the tumbling kegs on model: hoops (N5 or N6 bands) and a three-tone stave read in every rotated frame, matching the rest pose.

## arena_bell (T ramp, 84 x 70, anchor [42, 0])

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | T bronze with a hue-shifted ramp, moss sprig, neutral plaque; Candle strike flash as 4.3. |
| 2 | Silhouette and readability | 8 | Bell shape is obvious at 1x and 50%. |
| 3 | Scale, grid and technical fit | 8 | New cell gives the rings 2 px clearance; anchor on the hook. |
| 4 | Outline and line quality | 7 | Toll frame 2 (the flash): the Candle silhouette does not match the bell; its left flank steps unevenly and the crown peaks, so the flash frame reads as a blob. |
| 5 | Pixel cleanliness | 8 | 7 orphans across toll, all in ring and spark pixels. |
| 6 | Light, form and material | 8 | Top key, vertical specular streaks, dark lip; reads as cast metal. |
| 7 | Value hierarchy in context | 7 | Teal bell on a teal wall: in the 1x mock the unlit bells sit in the same hue family as the stonework and compete with it; it is the tool the player must find and hit. |
| 8 | Style and set consistency | 8 | Matches the Act 2 room and the die's level of detail. |
| 9 | Animation | 7 | Idle swing and toll are good. Recharge frame 1 shows a full-size T ring, the same shape as the toll's ring, so a 4 s recharge frame looks like an active toll; the lit bands in frames 1 and 2 are barely visible at 1x. |
| 10 | Originality and world fit | 8 | Drowned bell with plaque and moss; fits the Cistern. |
| | **Overall** | **7.7** | **Not ship** |

Fixes:
1. Make recharge unmistakably different from toll: draw the recharge ring as a broken or ticked arc in T3 or T4 (not the toll's solid T5 or T6), or hold the ring back until frame 3, and make the lit band edge (the T6 charge line) 2 px so the fill level reads at 1x.
2. Redraw the toll flash frame as the bell's exact silhouette filled with Candle (same steps as frame 1, no peaked crown).
3. Lift the bell off the wall: a 2 px T6 rim on the shoulders per 4.6 and a full Ink outer line on the lip, so the unlit bell clears 3:1 against the Act 2 wall.

## arena_pulpit (T ramp, 144 x 96, anchor [72, 95])

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | Stone neutrals, T base and splash, moss, Candle book pages. |
| 2 | Silhouette and readability | 7 | The bowl-on-stem form reads as a font or birdbath more than a pulpit; only the book says pulpit. Wide and squat against the Act 2 shape family of tall arches and verticals. |
| 3 | Scale, grid and technical fit | 8 | Anchor, bottom row 95 on every frame, binary alpha. |
| 4 | Outline and line quality | 7 | Rotated frames 2 to 5 step cleanly; the snapped stem in frame 4 is a jagged shape with no clean break line. |
| 5 | Pixel cleanliness | 7 | The splash spikes in topple frame 6 are a regular saw-tooth with a white fragment in the middle that reads as noise. |
| 6 | Light, form and material | 8 | Lit cornice, dark arched panels, fluted stem, cold underside. |
| 7 | Value hierarchy in context | 8 | Sits under the Choirmaster as intended (26 to 30% at 3:1); the boss reads first in the mock. |
| 8 | Style and set consistency | 8 | Same stone treatment as the Act 2 room. |
| 9 | Animation | 6 | Idle drips are good and the topple rotation is clean, but the contact frame 5 is a 2 px teal strip, too weak for the "splash and shake" beat; between frames 5 and 6 the whole pulpit jumps from 45 degrees to sunk wreck in one 80 ms step with no break-up frame; the frame 6 splash is stiff teal spikes that read as crystals (and echo the boss's crystal crown) rather than water. |
| 10 | Originality and world fit | 8 | Drowned choir, sodden book and moss tell the story. |
| | **Overall** | **7.5** | **Not ship** |

Fixes:
1. Topple frames 5 and 6: make the contact a real splash (a sheet 6 to 10 px tall rising from both sides of the cornice, T5 body with T6 lip, a few 2 x 2 droplets) and add or redraw a break-up frame so the cornice visibly splits before it sinks.
2. Replace the saw-tooth spikes with rounded water crowns (curved lips, varied heights, gaps between) and remove the white fragment, so the splash reads as water and not crystal.
3. Make it a pulpit: raise the reading desk on a taller, narrower drum or add a stair or rail on one side, so the silhouette is vertical and not a font.

## arena_chips (V ramp, 64 x 56, anchor [32, 55])

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8 | V chips, N7 bone chips, an F5 gold band, F3 hazard rim. |
| 2 | Silhouette and readability | 8 | A stack of chips falling is clear at 1x over the wheel; the pile reads as chips. |
| 3 | Scale, grid and technical fit | 8 | Anchor, binary alpha, burst bottom row 55. |
| 4 | Outline and line quality | 7 | Burst frame 2 (the squash): the stack shears right and the top becomes a lumpy pale cap with uneven steps. |
| 5 | Pixel cleanliness | 7 | Each chip carries one pale edge square at the same x, so the stack shows a regular vertical column of squares down its side: a mechanical, banding-like pattern. |
| 6 | Light, form and material | 7 | The stack reads as stripes more than a lit cylinder; there is little top-down key on the chip edges and no clear dark side. |
| 7 | Value hierarchy in context | 8 | 56 to 57% at 3:1; the strongest contrast of the set and it pops against Velvet. |
| 8 | Style and set consistency | 8 | Shares the die's bone and Velvet. |
| 9 | Animation | 7 | Contact flash and scatter are good and the chips lie flat or edge-on well; the squash frame melts rather than squashes. |
| 10 | Originality and world fit | 8 | Casino chips for the Vault's All In phase. |
| | **Overall** | **7.6** | **Not ship** |

Fixes:
1. Shade the stack as a cylinder: light the left third of each chip edge, darken the right third (V2 or N3), and stagger the edge stripe or notch per chip so the vertical column of squares goes.
2. Redraw burst frame 2 as a true squash: the stack shorter and wider, chips staying level and stacked, top chip a clean ellipse, not a sheared lump.
