# Lane 6A: Act 2 and Act 3 tile sets, self-review notes

Source: `assets/art/_wip/polish_b/tiles/build_tiles.py` (atlases), `evidence.py` (sheets and
mock-ups), `capture.sh` (in-game shots: same room, seed 7, 6 s, fresh profile).
Output: `assets/art/tiles/act2|act3/tiles.png` (128 x 160) and `blob47.json`.

Files here: `actN_sheet_4x.png` (whole atlas at 4x on the act's background),
`actN_mockup_1x.png`, `actN_mockup_4x.png`, `actN_mockup_4x_b.png` (a real room grid laid with
the blob set over the far and mid layers, no runtime tint), `before/` and `after/` (six rooms in
game), `r1/`, `r2/` (in-game shots of the earlier rounds).

## Round 1 (first draft)
- Act 2: C-ramp ashlar in a running bond, capstone tops, teal weed lip, bronze grating catwalk.
- Act 3: a 16 px grid of oak frames round bright velvet panels, brass inlay in half the tiles.
- Faults: Act 3 was loud and gridded and fought the backdrop; walls one tile wide repeated one
  decorated variant down the whole column (the blob cells were cut from decorated variants);
  the cobweb read as a scribble.

## Round 2
- Blob and edge-row cells are now cut from plain variants only.
- Act 3 redrawn: a continuous oak dado rail over an unbroken velvet field, stiles in two
  variants only so panels come out at irregular widths; the key plate and studs dropped.
- First field tone (V2) sank into the back wall under the room tint (see `r2/`); raised one step
  (V2 shadow, V3 field, V4 bevel) after comparing both in game.
- Cobweb redrawn with three spokes and two sagging arcs.

## Round 3
- Orphan-pixel sweep by script: lone pixels on the capstone lit row, weed tips, the weep hole
  sill, the algae, the grating and shelf end caps, the nosing joints and the cask seal merged
  into clusters of two or more. What is left is deliberate: flame tip, wick, spike glints, web
  threads, and lip glints that pair up across a tile edge.
- Diamond inlay redrawn as a clean 7 px lozenge (lit upper half, shadowed lower half) to match
  the back wall's wainscot; one buttoned variant added for the Vault.
- Lip and nosing glints moved off the tile corners so rounded caps do not strand a pixel.

## Known limits
- The room's lit edge (RoomLighting) draws over rows 0 and 1 of every top in game, so the
  source lip only shows on the sheets; the weed drips and the gilt nosing under it do show.
- Three of eight fill variants per act carry a mark and the builder picks variants evenly, so a
  wide floor shows a mark about every third tile. Thinning that needs weighted variants in code.
- The key hint bar covers the bottom floor row in the in-game shots; the mock-ups show it.

## Revision round (after critic-r1.md)
Reference studied at 5x: `assets/art/tiles/act1/tiles.png` (darker blocks about 1 in 6, highlight
dashes of mixed length and offset, marks spread thin). All sheets, mock-ups and `after/` shots
were regenerated under the same names.

### Look 1 (every critic fix applied)
- Act 3 panels: field dropped V3 to V2, V3 bevel on the top and left, V1 shadow on the bottom
  and right (stiles carry the side bevels, so panels still come out at irregular widths). The
  diamond inlay is gone: a brass keyhole plate replaces it. Rail nail dots removed, one grain cut
  in every other variant instead.
- Act 2 grate: whole top row T6, T5 rail, T4 web with slots at a 4 px pitch across the seam, T3
  flange, T1 underside row; brackets one step brighter with a dark inner line.
- Act 2 bricks: five damp blocks across the eight fills (about 1 in 6), highlights of 2, 3 and 4
  px at three heights, some blocks with two and some with none, shallow C2 pits low and right.
- Act 3 shelf: continuous W6 highlight with three F6 glints, F5 brass, W3, W1 underside row;
  bracket with a W1 inner line.
- Marks rationed in code: `BlobTerrain.variant_at` reads a `marks` block from blob47.json
  (variants 3 and 6, window 10, span 3), so the drain, the wave carving and the inlays are laid
  at most once per 10 cells and never two in an 8-tile run. Act 1 has no block and is unchanged.

### Look 2 (in game, against the Card Knight)
- The V4 nap flecks sparkled like confetti at 1x: now two short V3 strokes per tile, with a V4
  pixel on the lit end of one stroke in every other variant only (never a lone pixel).
- The two-button variant read as a pair of eyes: replaced by a flat brass lozenge, wider than
  tall and lit from the top left, so it cannot read as an arrow.
- Two keyholes stacked three rows apart in a tower: added `row_step` to the marks rule.

### Look 3
- `row_step` raised to 4; nap cut to two strokes in every variant.
- Checked all six rooms: the Card Knight's suit (V3 to V5) is now the brightest magenta mass on
  screen and the panels sit a clear step under it; the grates away from any candle (choir loft
  lower pair, cistern steps right) read as a bright unbroken line.

### What is still weak
- Act 3 panels are one tile tall, so a wall three or more tiles deep reads as stacked courses.
  Taller panels need rail-less variants chosen by row, which is a builder change, not art.
- The one-way middle is a single atlas cell, so shelf glints and grate slots repeat every 16 px.
- The room's lit edge still draws over the top row of every platform in game.

## Revision round 2 (after critic-r2.md)
References studied: `assets/art/tiles/act1/tiles.png` at 5x and the Act 3 far and mid layers at 4x
(the back wainscot is a V1 field with W1 and W2 rails and 56 px panels). Both critics scored the
Act 3 solids 5, so that family was redesigned, not adjusted. All sheets, mock-ups and `after/`
shots were regenerated under the same names; `actN_compare_1x_2x.png` is new (bare backdrop
beside the in-game capture, whole room at 1x over a corner at 2x).

### Look 1 (redesign and every critic fix)
- Act 3 solids: velvet panels dropped. The wall is now a dark oak raised-panel wainscot: W1
  field, W2 frame, W3 lit arris, V1 groove, a W2 bevel on the top and left of each field and a
  V1 one on the bottom and right, vertical woodgrain instead of speckle. No velvet above V1
  anywhere but the 2 px runner lip, so the wall is brown where the back wall and the Card Knight
  are purple and magenta.
- First cut had panels one tile wide and two tall (odd rows read a second set). In game it read
  as stacked crates or a fence: a lit stile every 16 px.
- Act 2 bricks: damp blocks are now T3 over T2 over T1; fills 0 and 6 take a T2 seep stain from
  a joint instead; the wave glyph is gone and variant 6 is plain (marks are variant 3 only); a
  third of blocks have no highlight and three have a 2 px dash on the right.
- Act 2 grate: the slot that wraps the tile seam was being dropped in the middle piece, which
  was the uneven gap; fixed. Brace 2 px thick where it meets the deck.
- Act 3 shelf: gilt laid in boards with a dark joint (13, 16, 16, 12 px apart along a run), the
  highlight dims towards each joint, the lip is V5 with V6 for part of its length and stops a
  pixel short at each end, bracket hangs a dark row below the deck.
- The pink ruled line in game was not the art but the lit edge RoomLighting draws over planks:
  `lighting.plane.oneway_edge_px_by_act` {"3": 0} (new, data/balance/rooms.json) turns it off for
  Act 3 so the shelf's own lip shows.

### Look 2 (in game, 1x and 2x beside the backdrop)
- Panels widened to two tiles by two: stiles and rails on a 32 px grid. blob47.json gains a
  `phases` block (cols 2, rows 2, four sets of tops, fills and blob cells; the atlas is now 128
  x 544) and `BlobTerrain.lookup_at` picks the set from the cell's position. A panel closes
  inside any cell whose neighbour is air, so no panel is cut by an edge, and a cell open to the
  side is a corner post.
- Act 2 blob cells were stamping one damp block down a whole wall (one blob cell repeats per
  course): they are now cut from clean fills; damp blocks got a 2 px T4 wet glint.
- Grate rows restacked T6, T5, T4 with slots, T3, T2, T1: the two-row slot over a T2 flange read
  as battlements.

### Look 3
- Grain was a rain of short dashes. Now three long runs per half cross the middle seam at the
  same columns in every variant (so halves always join), one takes a sidestep before it ends,
  and each cell adds one or two short light runs.
- Coin redrawn as a round brass piece with a W3 rim, W6 highlight and a shadow under its lower
  right; keyhole given a round head. Both sit at lock height on the stile side of a panel, and
  only on a lower half, so they are never cut. Mark `row_step` 2 for Act 3 for that reason.

### What is still weak
- The coin and keyhole are rare in the six evidence rooms (they need a full interior cell on an
  odd row; the floor's second row is mostly under the key hint bar). They show on the sheet and
  the 1x mock-up.
- The oak is lighter than the darkest V1 of the back dado; it is darker and duller than the
  curtains, the upper wall and every enemy, and a different hue from all of them.
- One-tile-wide walls show 16 px wide panels (each cell closes its own).
- The one-way middle is still a single cell, so the shelf's board joint repeats every 16 px.

## Revision round 3 (after critic-r3; targeted fixes only)
- Act 2 platform: both lip rows bright (T6 over T5), body T4 two rows deep over a T3 flange, T1 only as the 1 px
  underside; the T1 slots are now 2 px T5 rivet domes at an 8 px pitch.
- Act 3 solids: lip is V6 over V5 over the gilt F5 (no V4 band); grain is short 2 px wide clusters, one or two
  per cell and none across the panel seam, variants 2, 4 and 5 plain; the inner frame line is W1, not V1 (no V inside wood).
- Act 3 platform: lip V6 over V5, an F5 edge row, body W4 over W3; Spark F6 only on the two end caps.
- Sheets, mock-ups, compare sheets and the six `after/` room captures rebuilt.
- Tests: `act_tileset_art_test` lip rule now accepts ramp step 4 or 5 for the second lip row (it pinned step 4,
  the dark band the critic asked to remove); the seam-join test is unchanged and passes.
