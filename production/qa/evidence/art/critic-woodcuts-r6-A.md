# Critic A: hand-drawn Tale woodcuts, round 6

Date: 2026-12-07. Critic: A (strict art director). Scope: the three hand-drawn plates only
(`rat-court`, `coalhand-lantern`, `missing-brewer`); the five processed plates were viewed for set
consistency and are not scored.

Sources judged: the three PNGs in `assets/art/ui/tale_book/`, and the round 6 evidence sheets
(`sheet_<tale>_1x_4x.png`, `book_rat-court.png`, `book_missing-brewer.png` at 3x in game,
`sheet_all_vignettes_2x.png`). Art bible sections read: 2, 3, 4, 7, 8.2, Appendix A. The bible
has no woodcut or vignette row, so the brief (224 x 124, three oak inks on bare paper, transparent
paper, ruled frame) stands in for the Section 8 spec. Coalhand is judged from its sheets only.

Rule applied: overall is the mean of criteria 1 to 8 and 10; ship at 8.0 or better with no
criterion below 6.

## Automated measurements (Python + PIL, scratch in /tmp/criticA6/)

| Check | Rat Court | Coalhand Lantern | Missing Brewer | Processed five (range) |
|:-|:-|:-|:-|:-|
| Canvas | 224 x 124 RGBA | 224 x 124 RGBA | 224 x 124 RGBA | same |
| Alpha values | 0, 255 only | 0, 255 only | 0, 255 only | n/a |
| Colours | W1, W2, W3 only | W1, W2, W3 only | W1, W2, W3 only | W1, W2, W3 |
| Ink share W1 / W2 / W3 | 77 / 10 / 13 % | 67 / 24 / 9 % | 68 / 15 / 17 % | W1 77 to 86 % |
| Paper (transparent) share | 38.8 % | 35.1 % | 42.3 % | 32.9 to 40.4 % |
| Same-colour orphans (no 8-neighbour of its colour) | 0 | 0 | 0 | n/a |
| Ink islands of 1 or 2 px | 0 | 0 | 0 | n/a |
| Same-colour 4-connected clusters of 1 / 2 px | 60 / 37 | 70 / 20 | 22 / 29 | 104 to 283 / 26 to 81 |
| Paper specks of 1 / 2 px inside ink | 24 / 3 | 27 / 2 | 13 / 6 | 7 to 20 / 0 to 6 |
| Ruled frame (rows 0 to 2, cols 0 to 2, mirrored) | W1, paper, W1; corner pixels clipped | identical | identical | identical |

Palette check passes on all three. The 4-connected singletons are diagonal steps in rays, staves and
hatching, not noise; all three are cleaner than every processed sibling.

## Scores

| # | Criterion | Rat Court | Coalhand Lantern | Missing Brewer |
|:-|:-|:-:|:-:|:-:|
| 1 | Palette discipline | 8.0 | 8.0 | 8.5 |
| 2 | Silhouette and readability | 7.0 | 8.0 | 8.5 |
| 3 | Scale, grid and technical fit | 9.0 | 9.0 | 9.0 |
| 4 | Outline and line quality | 7.0 | 7.5 | 7.5 |
| 5 | Pixel cleanliness | 8.0 | 8.5 | 8.0 |
| 6 | Light, form and material | 7.5 | 6.5 | 8.0 |
| 7 | Value hierarchy in context | 8.5 | 8.5 | 7.5 |
| 8 | Style and set consistency | 6.5 | 6.5 | 7.5 |
| 10 | Originality and world fit | 8.0 | 7.5 | 9.0 |
| | **Overall (mean of 9)** | **7.72** | **7.78** | **8.17** |
| | **Verdict** | **Return** | **Return** | **Ship** |

No criterion is below 6 on any plate; Rat Court and Coalhand fail on the mean.

## Rat Court (7.72, return)

What works: the sunburst puts the eye on the throne at once; the die beside the king carries the
wager; two candles and the crate dais say "court" in the cellar's own materials; the four low rat
blobs below are exactly the Rat Swarm's dominant trait from Section 3. W3 lit tops on the crates
follow the top key. Technically spotless.

1. Palette (8.0). Correct three inks, used in order. W3 does both lit tops and ray hatching, so the
   rays and the crates sit at one value.
2. Silhouette (7.0). The crown reads; the rat does not. At 1x and in the book at 3x the king is a
   bell or a hooded dome with a crown on it. The snout is a short bump, there are no ears and no
   tail, and the tall paper column at his side (sceptre? candle? bottle?) is ambiguous and merges
   with his outline.
4. Line (7.0). Rays on the left fan correctly; on the right they flatten into near-horizontal bars
   with uneven run lengths, so the burst looks lopsided. The rat silhouettes have lumpy, unstepped
   edges unlike the crisp crates.
6. Light (7.5). Back-lit king is right for a sunburst, but the W3 hatch on his belly sits centre
   right with no source; the candles throw no light on the dais.
8. Set (6.5). See the set note below: oval cloud mask and graphic burst against five full-bleed,
   textured plates.
10. World fit (8.0). Clearly this Tale. The heraldic triumph is a step away from Act 1's "uneasy
    curiosity", but a crowned rat court earns some swagger.

Fixes:
- Redraw the king's head as a rat: a pointed snout 3 to 4 px past the face line, one or two
  rounded ears breaking the crown's base, and a tail curling off the dais edge in W1 against the
  paper of the burst. Test as a solid W1 silhouette at 1x.
- Make the sceptre unmistakable: a thin W1 staff in his paw with a knob or a gnawed bone on top,
  separated from his body by at least 1 px of paper.
- Re-angle the right half of the burst to radiate from the same centre as the left, with run
  lengths stepping 1, 2, 3 consistently.
- Give each swarm rat a nose point and a 1 px tail so the pack reads as rats, not loaves; keep them
  low and horizontal.
- Light the dais from the candles: a 2 to 3 px W3 band on the crate fronts nearest each flame.

## Coalhand Lantern (7.78, return)

What works: strongest figure of the three. Arm out, lantern held away from the body, apron straps
reading as a smith, standing in the pool between two tall cistern columns (Act 2 verticals). The
lantern's reflection as paper dashes in the water is a good woodcut device. Cleanest linework.

2. Silhouette (8.0). Figure and lantern read at 1x. The hammer on his shoulder does not: the square
   head reads as a framed sign hung on the wall, and its handle is lost in the W1 mass.
4. Line (7.5). Figure and lantern clean; rays consistent. The water pattern is mechanical (see 6).
6. Light, form and material (6.5). Two faults. The burst is centred on his head, not on the lantern
   that the Tale says burns, so it reads as a halo and the lantern looks unlit (its interior is
   plain paper with no flame). And the water is drawn as staggered W2 dashes on W1 in running bond:
   it reads as a brick wall or a tiled floor, not a pool. The material is wrong.
8. Set (6.5). Same mask and burst as Rat Court; two of eight plates now share one graphic motif.
10. World fit (7.5). Cistern columns and smith fit. Act 2's mood is melancholy; the radiant halo
    reads as glory or sainthood rather than a man who lost and was bound. Nothing hints at Brenna.

Fixes:
- Move the burst's centre to the lantern, or replace the burst with a smaller stepped light pool
  around the lantern, and leave the figure's head in shadow. Put a 2 to 3 px W1 flame shape
  inside the lantern so it burns.
- Redraw the water as horizontal ripple lines of varying length with gaps that widen towards the
  bottom, broken by the lantern's reflection column; no brick-bond stagger. Add a 1 px paper
  waterline ring where his body meets the surface.
- Make the hammer a hammer: a longer handle reaching the shoulder with 1 px of paper either side,
  and a head wider than it is tall, or move it to hang from his belt.
- Optional story beat for 10: a second, smaller hammer or a ribbon tied to the lantern ring, as a
  nod to his sister.

## Missing Brewer (8.17, ship)

What works: the best storytelling in the set. The empty stool sits in the light pool, a lantern is
set down beside it, casks are stacked end-on at the left and the arch opens on stairs going down
into the dark: absence and descent in one image. W3 marks the lit tops (stool seat, arch rim)
consistently under the wall lamp. Cleanest cluster count of the three.

4. Line (7.5). Barrel hoops step well. The brick wall's mortar is fragmented: W2 and W3 dashes sit
   over the W1 joints without a regular course, so the wall reads as noise at 1x.
7. Value (7.5). The bright wall is the largest light area and competes with the stool for first
   look; the dark arch pulls the eye right. The stool still wins, but only just.
8. Set (7.5). Same oval mask as its two hand siblings, but its hatched brick and staves sit closer
   to the processed five than they do.

Fixes (not blocking ship):
- Calm the wall: one value of mortar (W1) in regular courses, drop most W2 and W3 dashes outside
  the lamp's pool so the wall falls off towards the edges and the stool is the brightest frame.
- Tie the image to "tap a new cask": a spigot or a mallet on the floor by the stool, 3 to 5 px.

## Set note (criterion 8, all three)

On `sheet_all_vignettes_2x.png` the five processed plates fill their frames edge to edge with dense,
irregular stone and figure texture. The three hand plates float inside a cloud-shaped W1 mask with
paper corners, and two of them (Rat Court and Coalhand) share the same radiating sunburst. Paper
share is within the siblings' range, so the drift is composition, not ink weight. To close the gap,
either extend the hand plates' masonry and floor to the frame on at least two sides, or vary the
mask shape per plate, and give Rat Court and Coalhand different light devices (a burst for the
court, a pool for the lantern) so they stop reading as a pair.

## Top fixes in priority order

1. Coalhand: redraw the water as ripples, not brick bond.
2. Coalhand: centre the light on a burning lantern, not on his head.
3. Rat Court: make the king a rat (snout, ears, tail) and the sceptre unambiguous.
4. Both: break the shared sunburst and cloud-mask look so the hand plates sit with the other five.
5. Rat Court: true up the right half of the burst; nose and tail on the swarm rats.
6. Missing Brewer (optional): quieten the wall, add a spigot or mallet.
