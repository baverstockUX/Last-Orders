# Critic B, round 2: tavern props and tale book

Reviewer: Critic B (senior pixel artist, player-experience lens). Date: 2026-12-07.
Judged only from the PNGs on disk and the round 2 evidence screenshots. Rubric: art bible Appendix A,
criteria 1 to 8 and 10 (still assets, so 9 is not scored). Overall per asset is the mean of the nine.
Ship rule: overall 8.0 or better and no criterion under 6.

## Measurements (Python + PIL, scratch in /tmp/criticB2/)

| Check | Result |
|:-|:-|
| Alpha | Binary (0 or 255) on every file; portrait and spread are fully opaque rectangles, which is fine for them |
| Off-palette colours | None in any file |
| Accent ramps | **Ysolde's table uses Velvet (V2 to V5) and Hearthlight (H3, H5) together; the croupier card uses Velvet (V2, V3) and H3.** Both break the palette lock in 4.2 (one accent ramp per asset) |
| Isolated pixels (no same-colour 4-neighbour) | Dresser 0.0%, kegs 0.4%, portrait 0.9%, Ysolde table 4.6% (mostly the tassel row), croupier card 5.3%, vignettes 0.7% to 1.9% (130 to 350 specks each) |
| Spread fill | 83% of the spread is one flat Straw value |
| Vignettes | All eight are exactly three tones: Char W1, Dark oak W2, Oak W3, on the Straw page |
| Text contrast on Straw | Body Soot 11.9:1; labels Oak W3 4.4:1; "Tonight's Tale" Blood 6.8:1. All comfortable |
| Portrait frame | Stray lit pixel at (1, 52): the left bevel runs one pixel past the bottom rail |

## Score table

Criteria: 1 Palette, 2 Silhouette, 3 Scale and technical fit, 4 Outline and line, 5 Cleanliness,
6 Light, form and material, 7 Value in context, 8 Style and set consistency, 10 Originality and world fit.

### Lane 1: tavern props

| Asset | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 10 | Overall | Verdict |
|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-|
| Tavern dresser (84x132) | 8 | 8 | 8 | 7 | 6.5 | 7 | 8 | 8 | 8 | **7.61** | Return |
| Keg stack (116x66) | 8 | 8 | 8 | 7 | 7 | 7 | 8 | 8 | 7.5 | **7.61** | Return |
| Ysolde's fortune table (55x40) | 6 | 8 | 8 | 7 | 7 | 6.5 | 7 | 6.5 | 8 | **7.11** | Return |
| Founder's portrait (39x54) | 7.5 | 8 | 7 | 7 | 7 | 7 | 7.5 | 7 | 8.5 | **7.39** | Return |
| Ghost table (53x30) | 8 | 8 | 8 | 7.5 | 8 | 6.5 | 7.5 | 6.5 | 7 | **7.44** | Return |
| Cellar bell (14x18) | 8 | 8.5 | 8 | 8 | 8 | 7 | 7.5 | 7 | 7.5 | **7.72** | Return |
| Croupier card (12x16) | 6 | 8 | 8 | 7.5 | 7.5 | 6.5 | 7.5 | 7 | 8.5 | **7.39** | Return |
| Tale notes 0..2 and -lit (15x20), group | 8 | 8 | 8 | 7.5 | 7.5 | 6 | 7 | 6.5 | 7 | **7.28** | Return |
| **Lane 1 mean** | | | | | | | | | | **7.44** | |

### Lane 2: tale book

| Asset | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 10 | Overall | Verdict |
|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-|
| Spread (584x330) | 8 | 8 | 8.5 | 7.5 | 8 | 6.5 | 8 | 7.5 | 7.5 | **7.72** | Return |
| Seal (30x30) | 8 | 8.5 | 8 | 7.5 | 7.5 | 7.5 | 8 | 8 | 8.5 | **7.94** | Return (close) |
| Ribbon (9x40) | 8 | 8 | 8 | 8 | 8.5 | 6.5 | 7.5 | 7.5 | 7 | **7.67** | Return |
| Corners, left/right and -lit (24x24), group | 8 | 8 | 8 | 7.5 | 7.5 | 7 | 8 | 7.5 | 7 | **7.61** | Return |
| Rule (120x5) | 8 | 7 | 8 | 8 | 8 | 6.5 | 7.5 | 8 | 6.5 | **7.50** | Return |
| Vignette: coalhand-lantern | 8 | 6.5 | 8 | 6 | **5.5** | 7 | 7 | 7 | 7.5 | **6.94** | Return (criterion under 6) |
| Vignette: dealers-shadow | 8 | 8.5 | 8 | 6.5 | 7 | 7.5 | 8 | 7.5 | 8.5 | **7.72** | Return |
| Vignette: debt-called-in | 8 | 8.5 | 8 | 6.5 | 7 | 8 | 8 | 7.5 | 8.5 | **7.78** | Return |
| Vignette: drowned-choir | 8 | 7 | 8 | 6 | 6 | 7 | 7 | 7 | 8 | **7.11** | Return |
| Vignette: ember-wedding | 8 | 7.5 | 8 | 6 | 6 | 7.5 | 7.5 | 7 | 8.5 | **7.33** | Return |
| Vignette: founders-stake | 8 | 8.5 | 8 | 6.5 | 7 | 7.5 | 8 | 7.5 | 8 | **7.67** | Return |
| Vignette: missing-brewer | 8 | **5.5** | 8 | **5.5** | **5** | 6.5 | 6.5 | 6.5 | 6.5 | **6.44** | Return (criteria under 6) |
| Vignette: rat-court | 8 | 6 | 8 | 6 | **5.5** | 6.5 | 6.5 | 7 | 7.5 | **6.78** | Return (criterion under 6) |
| **Lane 2 mean** | | | | | | | | | | **7.40** | |

**Both lanes overall: 7.42. Ship verdict: nothing ships this round.** No asset reaches 8.0; the seal
(7.94) is one small fix away. This is a real improvement on "roughly drawn", and nothing here would
make a player wince, but the set is not yet by one hand.

## Lane 1 judgement: do the props sit in the painted tavern?

The answer splits in two. **The dresser and the keg stack** are drawn at the same density as the
painted back wall: broken clusters, warm shadows in W1, W2 and H1, pewter plates in N5 and N6. In
x880, x1180 and x450 they melt into the room exactly as near-background props should. **Everything
else** (Ysolde's table, ghost table, portrait, bell, card, notes) is drawn in a cleaner, flatter
"icon" hand: single-tone planes, ruler-straight edges, one highlight line. On their own they are
tidy; beside the dresser they read as a second artist. At 3x in game the dark tint hides most of
it, which is why none falls below 7, but the player who complained will still see two styles.

Per asset:

- **Dresser.** Best fit in the set. Shelf contents are blobby: the blue-and-white plate top right is a
  muddle of Steel and Bone with no clear rim, the plates on every shelf are the same grey ovals, and
  the wood carries scattered 1 px Tan flecks that read as noise rather than grain.
- **Keg stack.** Reads well and sits on the floor convincingly. The taps are blob "b" shapes, all five
  identical; the plank behind the top tier (with two ears) is unreadable at 1x and vanishes in game.
  Barrel faces are one flat Oak with a lone Tan fleck.
- **Ysolde's table.** The most saturated object in the room, by design, but the cloth is a flat V3
  slab with evenly spaced vertical stripes that read as a barcode, not folds. The tassel row is a
  perfectly regular alternating dot pattern. Her hood and the cloth's dark merge into one mass in
  x1050 and x1180. Two accent ramps (fix below).
- **Founder's portrait.** Good storytelling: an old founder holding a sealed letter, and in game a black
  sash across the top-left corner. The sitter's backdrop is three flat horizontal bands, the frame
  is saturated H3/H4 with no Ink outer edge and is the brightest object on that wall, and there is
  a stray lit pixel at the bottom-left of the frame. In game the sash reads at first glance as a
  missing corner, because it is one solid triangle with no fold or knot.
- **Ghost table.** Clean and solid; the frosted tankard (Frost and Ice) is a nice quiet hint, but a
  player will not notice it. The table top is two flat tones and the legs one tone: no oak texture,
  unlike the dresser two metres away.
- **Cellar bell.** Small, clean, readable even in the dark corner of x880. Flattest shading in the set
  but it is 14 px, so that is forgivable.
- **Croupier card.** Strong idea (diamond star, Velvet, Vault shape language). Two accent ramps; the
  back is a flat V2 field with no wear, so it looks printed rather than handled.
- **Tale notes.** The lit variant uses the Candle interactable outline correctly (4.3). The three notes
  are near-identical rectangles of centred dashes with a drop shadow on two sides only, so they
  read as UI glyphs stuck on a painted board, and the three variants are hard to tell apart.

## Lane 2 judgement: does it feel like a polished, tactile book?

It is a clear win over a text-heavy screen. The layout is calm, the body text (Soot on Straw,
11.9:1) is comfortable at 1x, the blackletter title is short enough to read, the labels are
legible, and nothing is clipped in book_open, book_page2 or book_told. The seal, ribbon and
dog-ear corners are the right props for the idea. What stops it feeling tactile:

- **The paper is flat.** 83% of the spread is one Straw value. There is no gutter shadow on the page
  surfaces themselves, no page curvature, no foxing or edge wear on the page fields. It reads as a
  parchment panel in a book frame, not as paper.
- **The vignettes are posterised pictures, not woodcuts.** They are three-tone threshold images with
  1 to 2% speckle and no line work or hatching. The architectural ones (dealer's shadow, debt called
  in, founder's stake) work well. Where there is a figure in the middle, form melts: the missing
  brewer is an unreadable smear, the rat king and his throne are illegible noise, the choir faces
  and the bride's veil dissolve into specks, and Brenna's legs fall apart in the reflection.
- **The page turn is cheap.** book_turning shows a flat untextured leaf with placeholder dashes, no
  shading as it lifts, and the ribbon cut down to a stub. The left page already shows the new tale
  ("A Debt Called In") while the footer still says "Tale 1 of 3".
- **Balance.** On the right page the bottom third is empty above the button in book_open; in
  book_told the seal fills it nicely, which shows the space wants an object.
- **Crowding after telling.** In book_told the ribbon jumps to the right page's top corner and sits
  about 13 px (1x) from the close button, touching the header rule. It looks misplaced.
- The round dark close button is the one element not in the oak, brass and parchment language
  (Section 7 asks for chamfered rectangles); not one of the files under review, but it is on screen.

## Fixes for everything under 8.0

### Lane 1

1. **Ysolde's table:** replace the Hearthlight pixels (H3 A84A18, H5 FFB54D) with master equivalents
   (Oak W3 or Flame F4 for the candle dish, Gold F5 for the tassels) so only Velvet is used. Redraw
   the cloth with 3 or 4 irregular folds of differing length that swing outward at the hem, a V4
   light band along the table edge and a V2 underside, and break the tassel rhythm (vary spacing by a
   pixel, let two or three hang longer). Lift Ysolde's hood off the cloth with a V5 or H5 rim, or drop
   the cloth's top band one step so her silhouette separates.
2. **Croupier card:** swap H3 for Gold F5 shadow (or Flame F4); add one worn corner and a 2 px V4 lit
   edge on top so it looks handled.
3. **Unify the hand.** Give the ghost table, Ysolde's table pedestal, portrait frame and notes the
   dresser's treatment: broken 2 px clusters of W1/W2 grain on wood, a dark W1 underside to every
   plank, and 2 or 3 deliberate nicks. Aim for the dresser's density, not more.
4. **Dresser:** redraw the top-right plate as one clean Bone plate with a Steel rim pattern; vary plate
   sizes and add a 1 px N7 rim highlight on each; remove isolated Tan flecks on the uprights.
5. **Kegs:** draw the taps as a 3x2 spigot with a 1 px N6 glint and vary their position; either make the
   top plank a legible object (a chalked price board) or remove it; give each barrel face one or two
   stave lines and a W4 top highlight.
6. **Portrait:** fix the stray pixel at (1, 52); add an Ink or W1 outer edge to the frame and drop the
   frame one step (H2/H3 with H4 highlight only on the top rail) so it stops out-shining the wall;
   replace the three backdrop bands with a two-tone curtain or vignette. If the black sash is part of
   the scene, give it a knot and a fold so it reads as cloth, not a missing corner.
7. **Tale notes:** give each note a different silhouette (one torn, one folded corner, one curled), a
   pin, and an Ink edge on all four sides; vary the line pattern (a heading line, a signature
   squiggle) so the three are distinguishable at 1x.
8. **Cellar bell:** add a second shade band on the bell (H2 inner mouth, H4 shoulder) and a 1 px Spark
   glint; draw the bracket with a W2 wall plate so it does not float.

### Lane 2

1. **Vignettes (missing-brewer, rat-court, coalhand-lantern first):** redraw the central figure by hand
   as a clean Char silhouette with Oak hatching for form, in the manner of the debt-called-in figure.
   Missing brewer: one readable figure with a clear head and a tankard or mash paddle. Rat court: a
   single rat on a clearly shaped throne with a crown spike silhouette against Straw. Coalhand:
   finish the legs, keep the reflection as a few horizontal bars. Across all eight, delete specks
   under 2 px and replace soft three-tone transitions with parallel 1 px hatching lines in W2, which
   is what will make them read as woodcuts.
2. **Drowned choir and ember wedding:** clean the faces into simple shapes (an open-mouth oval each) and
   turn the veil and the water into deliberate hatched strokes rather than dissolve noise.
3. **Spread:** add a 6 to 10 px Honey W5 gutter shadow on both page surfaces, stepped in 2 bands, a
   faint W5 edge wear along the outer page edges, and a few 2 px Honey foxing marks in the corners.
   No dithering (Section 6 forbids it in UI).
4. **Page turn:** shade the lifting leaf with a Honey band along its bending edge, show the back of the
   leaf (blank, but with a gutter shadow) instead of placeholder dashes, keep the ribbon whole, and
   update the left page and footer together at the end of the turn.
5. **Ribbon:** give it a 1 px F3 highlight down one side and a forked tail; in the told state, park it
   in the gutter or on the left page so it does not crowd the close button.
6. **Corners:** draw the dog-ear as a folded paper corner with a W5 underside and put the arrow on the
   fold, smaller, so it reads as a page corner first and a button second.
7. **Rule:** add a small flourish (a diamond or a tankard pip) at the centre tick so it belongs to the
   Flagon rather than to any book.
8. **Seal:** add one F4 rim highlight on the top edge and tidy the five isolated specks on the drip;
   that alone should take it over 8.
9. **Layout (not an asset, but on screen):** fill the empty lower right page in the untold state with
   a faint ghost of the seal or a small woodcut tailpiece; replace the round close button with an oak
   chamfered one.

## What is working

The dresser and kegs prove the target is reachable. The seal, the debt-called-in and dealer's shadow
woodcuts, and the founder's portrait carry real story. The tale book's text is comfortable and the
told state with its wax seal is a genuinely satisfying moment.
