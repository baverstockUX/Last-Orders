# Critic B verdict: tavern props and tale book, round 1

Date: 2026-12-07. Critic B (senior pixel artist, player-experience lens).
Judged on what is on disk and on screen only: the PNGs in `assets/art/props/tavern/` and
`assets/art/ui/tale_book/`, and the evidence in `production/qa/evidence/art/tavern-props/round1/`
and `production/qa/evidence/art/tale-book/round1/`. Measured with PIL (scratch in `/tmp/criticB/`).
Rubric: art bible Appendix A, criteria 1 to 8 and 10 (still assets), overall = mean of the nine.
Ship rule: 8.0 or better with no criterion under 6.

**Verdict: nothing in either lane ships this round.** Props lane mean 6.57; tale book lane mean 6.67.
The dresser and keg stack are close and genuinely sit in the room. The rest either still reads as
rough (Ysolde's table, the portrait, several vignettes) or as clean flat icons pasted on a painted
wall (notes, bell, croupier card). The book is readable and on-brand but not yet tactile.

## Automated measurements

| Check | Result |
|:-|:-|
| Palette lock (master 32 plus one accent ramp) | Pass on every file. Props use H or V only; book uses H or none. |
| Binary alpha | Pass on every file. |
| Canvas versus filename | **Fail: all four corner files are named `_26x26` but are 24 x 24.** The art also occupies only the bottom 17 rows; rows 0 to 6 are empty padding. |
| Stray off-material pixels | Dresser: 2 Blood F2 pixels at (1,127) and (1,128) on the left foot. Keg stack: 2 Moss dark L1 pixels at (27,50) and (27,51) on the left barrel. |
| Single-colour clusters of 2 px or less | Dresser 208 of 756; kegs 122 of 399; Ysolde table 48 of 139; portrait 49 of 144; vignettes 334 to 515 each (Ember Wedding worst at 515); spread 99 isolated paper flecks. |
| Text size in book | Body cap height 10 game px (Jersey 10 native). Meets the bible minimum. |
| Composed book screen | Only off-palette colours are runtime (turning-leaf shadow `#C9AC76`, button modulation). Acceptable per 4.2. |

## Score table

C1 Palette, C2 Silhouette, C3 Scale/grid/tech, C4 Line, C5 Cleanliness, C6 Light/form/material,
C7 Value in context, C8 Style/set consistency, C10 Originality/world fit.

| Asset | C1 | C2 | C3 | C4 | C5 | C6 | C7 | C8 | C10 | Overall | Ship |
|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|
| Tavern dresser | 7 | 8 | 7 | 7 | 6 | 7 | 8 | 7 | 7 | **7.11** | No |
| Keg stack | 7 | 8 | 7 | 7 | 7 | 6 | 7 | 7 | 7 | **7.00** | No |
| Ysolde's fortune table | 6 | 6 | 7 | 5 | 5 | 6 | 7 | 6 | 6 | **6.00** | No (C4, C5 under 6) |
| Founder's portrait | 7 | 6 | 7 | 5 | 5 | 6 | 6 | 6 | 7 | **6.11** | No (C4, C5 under 6) |
| Ghost table | 7 | 7 | 7 | 7 | 7 | 6 | 7 | 6 | 6 | **6.67** | No |
| Cellar bell | 7 | 8 | 8 | 7 | 7 | 6 | 7 | 6 | 7 | **7.00** | No |
| Croupier card | 7 | 5 | 8 | 6 | 6 | 5 | 6 | 6 | 6 | **6.11** | No (C2, C6 under 6) |
| Tale notes (0, 1, 2 and lit) | 7 | 7 | 8 | 7 | 6 | 5 | 7 | 6 | 6 | **6.56** | No (C6 under 6) |
| Book spread | 8 | 8 | 7 | 7 | 6 | 6 | 8 | 7 | 7 | **7.11** | No |
| Wax seal | 7 | 7 | 7 | 6 | 6 | 7 | 8 | 7 | 8 | **7.00** | No |
| Ribbon | 7 | 7 | 7 | 7 | 8 | 6 | 6 | 7 | 6 | **6.78** | No |
| Corners (left, right, lit) | 7 | 7 | 5 | 5 | 6 | 6 | 7 | 7 | 6 | **6.22** | No (C3, C4 under 6) |
| Rule | 8 | 7 | 8 | 8 | 8 | 6 | 7 | 8 | 6 | **7.33** | No |
| Vignette: Missing Brewer | 8 | 7 | 7 | 5 | 5 | 7 | 7 | 6 | 8 | **6.67** | No |
| Vignette: Debt Called In | 8 | 8 | 7 | 6 | 6 | 8 | 8 | 7 | 8 | **7.33** | No |
| Vignette: Coalhand Lantern | 8 | 6 | 7 | 5 | 5 | 7 | 7 | 6 | 6 | **6.33** | No |
| Vignette: Dealer's Shadow | 8 | 4 | 7 | 5 | 5 | 6 | 6 | 6 | 5 | **5.78** | No |
| Vignette: Drowned Choir | 8 | 6 | 7 | 5 | 5 | 7 | 7 | 6 | 7 | **6.44** | No |
| Vignette: Ember Wedding | 8 | 8 | 7 | 6 | 5 | 7 | 7 | 6 | 7 | **6.78** | No |
| Vignette: Founder's Stake | 8 | 7 | 7 | 6 | 6 | 7 | 7 | 6 | 7 | **6.78** | No |
| Vignette: Rat Court | 8 | 5 | 7 | 5 | 5 | 6 | 6 | 6 | 7 | **6.11** | No |
| *Composed book screen (context row, not an asset)* | 8 | 8 | 6 | 7 | 6 | 6 | 7 | 7 | 7 | *6.89* | n/a |

Lane means: tavern props **6.57**; tale book assets **6.67**.

## Lane 1: tavern props. Do they look painted by the same hand?

**Partly.** In `ingame_x450` and `ingame_x1050` the dresser and the keg stack sit in the room
convincingly: warm, low-contrast, the same broken-cluster texture as the painted wall. A player
would not call those "roughly drawn". The tale notes, cellar bell and (on the sheet) the croupier
card go the other way: clean, flat, single-fill graphics with perfect bar "text" that read as UI
icons stuck on a painterly wall. Ysolde's table and the portrait still look rough, the very thing
the player complained about. The founder's portrait and croupier card do not appear in any of the
five in-game screenshots, so C7 for them is judged from the sheets only and is capped at 6.

- **Dresser (7.11).** Strong silhouette and good shelf rhythm. Wood grain is streaky noise rather
  than deliberate grain clusters; plates are flat Pewter discs without a rim highlight; the tilted
  tankard on the lower right shelf floats and reads as a smudge; two stray Blood pixels on the left
  foot.
- **Keg stack (7.00).** Reads well and suits the tavern's rounds. Barrel heads are flat Oak fills;
  only the bottom middle barrel gets a Straw glint, so the key light is inconsistent across the
  stack; no stave sides are visible, so the barrels look like discs; the plank on top is
  ambiguous (crate, sign, or lid?); two stray Moss pixels on the left barrel.
- **Ysolde's fortune table (6.00).** The cloth is vertical streak noise in Velvet mixed with Wine
  and Blood, which turns muddy in the tavern tint. Ink pixels drip below the hem like loose
  outline. The stem is a wobbly 1 to 2 px line. The objects on top are unreadable, and the one
  object the bible gives her, the Velvet Fortune die, is absent.
- **Founder's portrait (6.11).** Reads as a downscaled painting: the face is a mush of
  2 to 3 px blocks with no clean features; the frame edge is notched randomly and does not read as
  gilt (brown, not Gold); two Flame glints sit on the bottom frame with no light source.
- **Ghost table (6.67).** Clean, but simpler and flatter than the dresser (two tones on most
  surfaces, thin legs). The grey triangle under the left tankard reads as an error, not a spill.
  Nothing says "ghost" apart from one Ice glint on a tankard.
- **Cellar bell (7.00).** Clear silhouette and correct size. Shaded in vertical columns with the
  brightest column on the left, so it is side-lit against the bible's top key; no highlight on the
  crown. Reads as a crisp icon next to the soft room.
- **Croupier card (6.11).** A flat Velvet rectangle with a Gold inner border; the centre glyph is
  a squiggle that is neither a suit nor a diamond (Act 3 shape language); no sense of a card
  pinned or propped (no thickness, no shadow).
- **Tale notes (6.56).** One flat Straw fill, a right-edge shade (side light), identical text bars,
  and a torn bottom edge of single Ink nubs. The three variants differ only in bar lengths. The lit
  variant (Candle body) is a good, clear state change. They work as interactables but look like
  stickers.

## Lane 2: the tale book

**Readable, on-brand, not yet tactile.** Text is comfortable: Jersey 10 at native size, Soot on
Straw, high contrast, sensible line length. The blackletter title is short and legible. The Ledger
red margin rule is a nice touch. What lets it down:

- **It is a flat framed rectangle, not a book.** The cover shows as a thin band; there is no page
  stack on the fore-edges, almost no gutter shadow, and no curvature near the spine. The turning
  leaf (`book_turning.png`) is a flat Straw trapezoid with Honey ruled lines and a straight shadow
  band: it reads as a door swinging, not paper, and it pokes above the cover's top edge.
- **Paper flecks are orphan pixels.** 99 isolated Honey and Tan specks on the spread. Next to text
  they read as stray punctuation ("empty ever since. ." on the right page of `book_open.png`).
- **Dead space and widows.** Left page: "HP" alone on its own line, then a large empty block
  above "Tale 1 of 3". Right page: a large empty block between the bullets and the button. The
  bullet dots are about 1 game px in Blood and nearly invisible.
- **State and content bugs a player will notice.** `book_page2.png` says "Tale 2 of 3" but shows
  exactly the Missing Brewer spread from page 1. `book_told.png` shows "A Debt Called In" as
  "Tale 1 of 3", while `book_open.png` gives that number to the Missing Brewer. After the seal is
  stamped, the NEW badge and the "Tell this tale" button are still shown, so the told state is
  ambiguous.
- **Ribbon not in the composition.** The ribbon asset exists but appears in none of the four
  composed screens.
- **Corners collide.** The left dog-ear sits on top of the red margin rule (`book_page2.png`,
  bottom left). The corners' diagonal edge is an alternating Tan and Ink dash, a doubled outline.
- **Close button.** A round brass disc; the bible's UI language is chamfered rectangles with studs
  (only dice are allowed non-rectangular shapes). Minor, but it is the one shape that looks
  borrowed.
- **Seal (7.00).** A good idea (tankard emblem for the Flagon) and well top-lit, but the outline
  steps are irregular, the drip at the bottom is a stray teardrop, and single Gold and Spark pixels
  sit on the rim as orphans. At 1x the tankard reads as a small box.
- **Vignettes.** Disciplined four-tone sepia (W1 to W4) with strong dark masses: they do read as
  prints. But they are clearly filtered rather than cut: hatching has no consistent direction,
  faces and hands are melted (Missing Brewer, Drowned Choir, Rat Court), each has 330 to 515
  clusters of 2 px or less, and the ragged blob mask leaves floating flecks outside the edge,
  which looks like a cut-out rather than a woodcut border. Best is **Debt Called In** (clear
  figure, lantern, stairs, strong light). Worst is **Dealer's Shadow**: a dark slab, a tilted plank
  and a faint figure; I cannot tell what is happening. **Coalhand Lantern** does not show Brenna's
  dominant trait (broad build, hammer). **Rat Court**'s central throne figure is unreadable and
  the crowns do not read.

## Fixes for everything under 8.0

### Tavern props

1. **Ysolde's table:** redraw the cloth as 3 to 4 large fold clusters, top-lit (V5 on the top
   plane, V4 and V3 down the folds, V2 at the hem), Velvet only; drop the Wine and Blood mix. Close
   the hem outline: no Ink pixels below it. Thicken the stem to a 3 px turned post with a lit left
   edge. Put the Velvet Fortune die (V2 to V4, Gold pip) and one candle on the top; remove the
   unreadable objects.
2. **Founder's portrait:** repaint the face by hand at 1x: brow, eye sockets, nose and beard as
   4 to 6 deliberate clusters, Honey key from the top. Give the frame a clean continuous Ink outer
   line, a Gold F5 or H5 inner lip with Spark corner glints, and remove the random notches and the
   two Flame specks. Place it in a screenshot and retain it.
3. **Tale notes:** add a pin or nail (the in-game red pin could live in the sprite), a 1 px top
   highlight and a darker bottom-left curl so the light is from the top; vary the three notes by
   something meaningful per tale (a tiny wax blot, a doodle crown, a coin ring) instead of only bar
   lengths; replace the single-pixel torn nubs with 2 px tears; break the perfect text bars into
   2 or 3 word-length dashes.
4. **Cellar bell:** move the brightest column to a top-crown highlight and shade down to the rim;
   add a lip shadow under the rim and a clapper hint. Tone saturation down one step (H4 body
   rather than H5) so it sits in the tint.
5. **Croupier card:** replace the squiggle with a clear diamond or the Croupier's mark in Gold;
   add a 1 px V2 bottom and right edge for thickness and a corner pin, so it reads as a card stuck
   to something. Retain an in-game screenshot.
6. **Ghost table:** delete the grey triangle under the left tankard (or redraw as a clear spill
   on the top). Add a third tone to the tabletop edge and legs. Make "ghost" readable: a dusty
   untouched tankard, a chair pushed in, a Frost rim on one tankard used consistently.
7. **Keg stack:** add visible stave sides with a top-lit Honey lip on each barrel; give every
   barrel head the same highlight logic (not one sparkle); clarify the top plank (make it a lid or
   a chalk slate); remove the Moss pixels at (27,50) and (27,51).
8. **Dresser:** replace the grain noise with longer, directional grain runs of 3 px or more; give
   each plate a Bone rim highlight on top; fix or remove the tilted tankard; remove the Blood
   pixels at (1,127) and (1,128).

### Tale book

9. **Make it a book:** add 3 to 4 px of page stack on the fore-edges (alternating Straw and Honey
   lines), a 4 to 6 px gutter shadow stepped in Honey and Tan, and 1 to 2 px of page lift at the
   outer corners. Thicken the visible cover to 6 px with a lit top edge.
10. **Turning leaf:** draw it in 3 to 4 stepped frames with a curl (a Honey underside band at the
    lifting edge), keep it inside the cover's top edge, and show the back of the outgoing page
    (blank or faint mirrored text) rather than ruled ledger lines that appear nowhere else.
11. **Remove every single-pixel paper fleck** from the spread, or merge them into 2 x 1 fibres
    kept clear of the text block.
12. **Layout:** stop "HP" widowing (keep "20 HP" together); pull the pager up or move the vignette
    caption into the dead space; enlarge the bullets to a 3 x 3 Blood lozenge. On the right page,
    either anchor the seal and button lower or close the gap under the bullets.
13. **Fix the state and content bugs:** page 2 must show tale 2; tale numbering must be stable per
    tale; when told, hide NEW and swap the button to a disabled "Told" state.
14. **Show the ribbon** hanging from the top of the gutter in every composed screen, or cut the
    asset.
15. **Corners:** rename to `_24x24` or re-canvas to 26 x 26, trim the 7 empty rows, replace the
    dashed diagonal with a single clean Ink stepped edge plus a 1 px Honey fold highlight, and move
    the left corner clear of the margin rule.
16. **Close button:** make it a chamfered oak square with a brass stud, matching Section 7.
17. **Seal:** smooth the outline into consistent 1, 2, 3 steps; replace the teardrop drip with a
    second small lobe; remove the orphan Gold and Spark pixels; enlarge the tankard emblem by 2 px
    so it reads at 1x.
18. **Rule:** add small end finials or a central diamond so it reads as a printer's ornament
    rather than a plain line.
19. **Vignettes, all eight:** hand-clean each one: pick one hatching direction per plane, redraw
    faces and hands as deliberate clusters, delete clusters under 3 px in the background, and
    replace the ragged blob mask with a clean border (a ruled rectangle with clipped corners, or an
    oval with a clean stepped edge) with no floating flecks.
    - **Dealer's Shadow:** recompose around a readable subject: the Croupier's shadow cast across a
      card table, the table edge and cards clearly lit.
    - **Coalhand Lantern:** show Brenna's broad build and hammer on the shoulder.
    - **Rat Court:** make the throne and crowns legible (a rat king on an upturned tankard with a
      clear crown silhouette).
    - **Drowned Choir:** give the choir figures readable open mouths (the Choir Wisp trait) instead
      of blank melted heads.
    - **Missing Brewer and Ember Wedding:** reduce noise in the left third and the veil hem.
    - **Debt Called In:** closest to ship; clean the hatching and the mask edge.
