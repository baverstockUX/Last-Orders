# Critic A verdict: tavern props and tale book, round 2

Critic: A (strict art director). Date: 2026-12-07.
Basis: the art bible (sections 1, 2, 3, 4, 6, 7, 8 and Appendix A), the files on disk and the round 2 evidence screenshots only. I did not read notes, prompts, generator scripts or any earlier verdict.

Criteria are Appendix A 1 to 8 and 10 (still assets, so 9 is not scored). Overall is the mean of those nine. **Ship rule:** overall 8.0 or better, with no criterion below 6 and the palette check passed.

Key: 1 palette, 2 silhouette and readability, 3 scale, grid and technical fit, 4 outline and line quality, 5 pixel cleanliness, 6 light, form and material, 7 value hierarchy in context, 8 style and set consistency, 10 originality and world fit.

## Automated measurements (Python + PIL, scratch in /tmp/criticA2/)

| Check | Result |
|:-|:-|
| Size against file name | All 31 PNGs match their `WxH` field exactly. |
| Alpha | All binary (0 or 255). |
| Off-palette pixels | None in any file: every pixel is in the master 32 or an accent ramp. |
| Accent ramp lock (one ramp at most) | **Fails on two files:** `prop_ysolde-table_55x40` uses Velvet (V2 to V5) plus Hearthlight (H3 24 px, H5 7 px); `prop_croupier-card_12x16` uses Velvet (V2, V3) plus Hearthlight (H3 19 px, the whole border). All other files use one ramp or none. |
| Orphans (pixel unlike all 8 neighbours) | Ysolde's table 40 (tassels and fold ends, mostly deliberate), portrait 12 (eyes and buttons deliberate; one stray H4 pixel at (1,52) below the bottom moulding), spread 9, croupier card 2 (top tab), notes 0 or 1, dresser and kegs 0. |
| Noise in vignettes (colour clusters of 2 px or fewer, per 1000 px) | ember-wedding 16.6, dealers-shadow 13.5, coalhand-lantern 13.3, drowned-choir 12.6, rat-court 11.8, missing-brewer 8.5, founders-stake 8.2, debt-called-in 6.1. Each also has 4 to 25 isolated opaque specks on the paper and 7 to 28 one or two pixel holes. Bible 6 forbids dithering on UI; this speckle reads as the same thing. |
| Pixel grid in composed screens (3x3 block test) | The vignette, spread and parts sit exactly on the 3x grid (0 broken blocks in the vignette). **The turning page in book_turning.png does not:** its top outline measures 2 px at screen x 1000 and 1200 and 4 px at x 1400, its right edge 3 px, and its slope steps by 2 screen px. That is a skewed polygon drawn at screen resolution, i.e. mixels (bible 8.1 and 7, "no easing or scaling that produces non-integer pixel sizes"). |
| Folder | Props live in `assets/art/props/tavern/`; bible 8.5 lists `environments/tavern/props/`. Observation only, not scored. |

## Lane 1: tavern props

| Asset | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 10 | Overall | Verdict |
|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|
| Tavern dresser `prop_tavern-dresser_84x132` | 8 | 8 | 7 | 6 | 5 | 6 | 7 | 6 | 7 | 6.67 | RETURN |
| Keg stack `prop_tavern-kegs_116x66` | 7 | 8 | 8 | 7 | 6 | 5 | 7 | 7 | 7 | 6.89 | RETURN |
| Ysolde's fortune table `prop_ysolde-table_55x40` | 5 | 8 | 8 | 7 | 7 | 6 | 8 | 7 | 8 | 7.11 | RETURN |
| Founder's portrait `prop_founder-portrait_39x54` | 7 | 8 | 7 | 6 | 7 | 6 | 7 | 7 | 8 | 7.00 | RETURN |
| Ghost table `prop_ghost-table_53x30` | 7 | 8 | 8 | 8 | 8 | 7 | 7 | 7 | 6 | 7.33 | RETURN |
| Cellar bell `prop_cellar-bell_14x18` | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8.00 | SHIP |
| Croupier card `prop_croupier-card_12x16` | 5 | 8 | 8 | 8 | 7 | 7 | 8 | 8 | 8 | 7.44 | RETURN |
| Tale notes 0..2 and lit (group) | 8 | 8 | 8 | 7 | 8 | 6 | 7 | 7 | 6 | 7.22 | RETURN |

**Lane 1 mean: 7.21. One of eight ships (cellar bell).**

The lane is split in two hands. The dresser and keg stack are noisy, quantised paintings with streaked grain and melted details; Ysolde's table, the ghost table, the portrait, the bell, the card and the notes are clean, flat, hand-placed pixel art with Ink outlines. Each half matches something on screen (the noisy pair matches the painted backdrop, the clean group matches the patrons), but side by side on the same floor they do not read as one hand.

### Notes per asset

- **Dresser.** Reads at once as a Welsh dresser with pewter plates; good tavern dressing. But: streaky AI grain across the door panels and sides, melted door handles, the top right plate has a blue and white smear, plate rims are mushy. No consistent outer outline (part Ink, part Char). In game its feet sit about 43 game px above the walk line, on the backdrop's baseline, so it reads as back wall; if so, Pewter N6 plates and Honey W5 highlights exceed the near background cap of Ash N5 (4.5).
- **Keg stack.** Strong round shape language, Ink outline, sits on the floor. Barrel heads are flat Oak discs; the hoops are the same Ash all round with a darker inner ring, which is pillow shading, with no lit top and shadowed underside (4.6.1, 4.6.2). Taps are melted blobs; one stray Tan highlight on the front middle head. The crate on top reads as a dark box.
- **Ysolde's table.** The best idea in the lane: Velvet cloth pops in front of the hearth and ties her to the Croupier. Fails the ramp lock (H3, H5 alongside Velvet). Fold lines are evenly spaced, perfectly straight one pixel stripes, which reads as banding rather than drape; the candle has no lit tip.
- **Founder's portrait.** Clear, characterful, holding a sealed letter (good story). The face is lit from the left with the right half in shadow, and the frame bevel is lit top left: side key, against 4.6.1. Outer edge is Hearthlight H2, not Ink, unlike its clean siblings; the frame is asymmetric (two dark columns right, one left) and has a stray H4 pixel jutting below the bottom moulding at (1,52). In game the orange frame is the brightest object on the upper wall.
- **Ghost table.** Cleanest of the set: tidy outline, three tones plus a lit lip, sits on the floor. Nothing on it says "ghost": two tankards and a coin on a plain table. The Frost and Ice glint on one tankard is the only hint and is invisible at 1x.
- **Cellar bell.** Ships. Reads at 1x, top highlight, Ink outline, one ramp, and it is the bell of the death and return row in section 2.
- **Croupier card.** Reads as a card back with the gilded diamond; fits the Act 3 diamond language. Fails the ramp lock (H3 border with Velvet). Two stray Pewter and Ash pixels in the top tab. Judged from the sheet only.
- **Tale notes.** The lit variants do exactly what 4.3 asks (1 px Candle outside the Ink). The three notes are near identical (only dash lengths differ) and none hints at its tale; shading is a single Honey strip down the right edge (side light), and around the torn bottom edge the Candle outline breaks into a dotted pattern. In game they are dimmed hard by the tint and recede until lit.

## Lane 2: the tale book

| Asset | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 10 | Overall | Verdict |
|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|
| Spread `ui_tale-book_spread_584x330` | 8 | 9 | 8 | 8 | 8 | 7 | 8 | 8 | 8 | 8.00 | SHIP |
| Seal `ui_tale-book_seal_30x30` | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8.00 | SHIP |
| Ribbon `ui_tale-book_ribbon_9x40` | 8 | 8 | 8 | 8 | 8 | 7 | 8 | 8 | 8 | 7.89 | RETURN |
| Page corners, 4 files (group) | 8 | 8 | 8 | 8 | 8 | 7 | 8 | 8 | 8 | 7.89 | RETURN |
| Rule `ui_tale-book_rule_120x5` | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8.00 | SHIP |
| Vignette: coalhand-lantern | 8 | 6 | 8 | 5 | 5 | 7 | 6 | 7 | 7 | 6.56 | RETURN |
| Vignette: dealers-shadow | 8 | 8 | 8 | 7 | 6 | 8 | 8 | 7 | 9 | 7.67 | RETURN |
| Vignette: debt-called-in | 8 | 7 | 8 | 7 | 7 | 8 | 8 | 8 | 7 | 7.56 | RETURN |
| Vignette: drowned-choir | 8 | 7 | 8 | 6 | 5 | 7 | 7 | 7 | 8 | 7.00 | RETURN |
| Vignette: ember-wedding | 8 | 7 | 8 | 6 | 5 | 6 | 7 | 7 | 8 | 6.89 | RETURN |
| Vignette: founders-stake | 8 | 8 | 8 | 7 | 7 | 7 | 8 | 8 | 8 | 7.67 | RETURN |
| Vignette: missing-brewer | 8 | 6 | 8 | 6 | 6 | 6 | 6 | 7 | 7 | 6.67 | RETURN |
| Vignette: rat-court | 8 | 6 | 8 | 6 | 5 | 6 | 7 | 7 | 7 | 6.67 | RETURN |
| Composed tale book screen (incl. page turn) | 8 | 9 | 5 | 7 | 8 | 7 | 8 | 8 | 8 | 7.56 | RETURN |

**Lane 2 mean: 7.43. Three of fourteen ship (spread, seal, rule); no vignette ships.**

The book itself is the strongest work under review: it reads instantly as an open ledger, it fills the 640 x 360 frame with sensible margins, the palette is disciplined (W ramp parchment, H brass corners, F2 margin rules), and the told state (seal stamped, ribbon moved to the right page) is clear and satisfying. The vignettes are the weakness: the woodcut idea is right and all eight hold a disciplined three tone sepia, but most still carry AI artefacts (melted faces and hands, smeared horizontal streaks, scattered specks) that a woodcut would never have.

### Notes per asset

- **Spread.** Ships at 8.0. The page is a single flat Straw field with only a thin gutter band; a little page curvature toward the gutter (one Honey band, one Tan line) would lift it to a 9 without hurting legibility.
- **Seal.** Ships. Wax reads as wax, top lit, drip, tankard sigil of the Flagon.
- **Ribbon.** Three flat tones with no highlight and no fold where it crosses the page edge.
- **Page corners.** Clean 1:1 diagonal and a clear arrow; the lit state is correct. The dog-ear is a flat triangle with no shadow under the fold, so it does not quite lift off the page.
- **Rule.** Ships. Serviceable and quiet.
- **coalhand-lantern.** The figure is mush from the waist down, dissolving into horizontal smears; the face is a blur. Lantern and rays read. Weakest vignette.
- **dealers-shadow.** Best concept: a cloaked shadow on the wall with no body to cast it. Speckle in the brickwork and ragged edges keep it under 8.
- **debt-called-in.** Cleanest drawing. But the bible's Debt Collector is a tall coat, tall hat and chained ledger (section 3); this is a generic hooded figure with a lantern, so the dominant trait is missing.
- **drowned-choir.** Reads as singers in water under arches, open mouths echo the Choir Wisp. Faces and hands are melted, bodies pale blobs.
- **ember-wedding.** The noisiest file (16.6 small clusters per 1000 px). Bride and groom read; the ember or fire, the tale's whole point, does not: the veil just frays into specks.
- **founders-stake.** Chest, deed, key and quill all legible; good. Ragged edges on the chest lid and a few specks.
- **missing-brewer.** The empty stool is a lovely story beat, but a mushy figure crouches by the barrel at left, which muddles "missing". Scattered dash noise across the floor.
- **rat-court.** The rats read as a pack of low blobs (good, matches the Rat Swarm trait); the throne and crown, the reason for the court, are a noisy heap.
- **Composed screen.** Hierarchy is right (title, vignette, CTA), Jersey text is crisp. The page turn breaks the pixel grid (see measurements) and its turning sheet carries placeholder dash lines rather than the page's real content. The close button overlaps the top right brass corner. Lower right page is a large empty block on short tales (layout, ux-designer's call).

## Fixes, in priority order

1. **Ramp lock (blocks two props).** Ysolde's table: replace H3 with Flame F4 or Oak W3 and H5 with Gold F5, so the file is master plus Velvet only. Croupier card: redraw the border in Gold F5 over Wine F1, or in V4 and V5; drop H3 entirely. Rerun the palette check.
2. **Page turn off the grid (blocks the screen).** Draw the turn at 1x: render the book into a 640 x 360 SubViewport and integer upscale, or replace the skew with a 4 to 6 frame hand drawn strip of the lifting page at 1x. The turning sheet should show the outgoing page's real text and vignette, not placeholder dashes. Keep the outline 1 game px throughout.
3. **Vignette clean-up pass (all eight).** Remove every isolated speck and one or two pixel hole; merge streaks into clusters of 2 px or more; redraw faces and hands as simple woodcut shapes (a face is a lit plane and a shadow plane, not a blur). Then per vignette: coalhand-lantern, redraw the figure as a clear silhouette with Brenna's hammer on the shoulder; ember-wedding, add an unmistakable flame shape in the veil or behind the couple; rat-court, give the king a clear crown silhouette on a readable throne; missing-brewer, remove the crouching figure or make it obviously someone searching, so the empty stool carries the tale; debt-called-in, give the figure the tall hat and a chained ledger from section 3; drowned-choir, fix faces and hands.
4. **Dresser.** Clean the grain into deliberate plank clusters (one W2 crack line per board, not streaks), redraw the door handles as two 2 x 2 brass knobs, fix the smeared plate top right, and close a consistent outline (Ink outer, W1 selective interior). Decide its layer: if back wall, darken plates to Ash and drop Honey highlights to meet the N5 cap; if gameplay layer, stand its feet on the walk line.
5. **Keg stack.** Light from the top: Tan W4 on the upper rim of each head and the top hoop arc, Dark oak W2 on the lower third, hoops Pewter on top and Dusk below instead of a uniform ring. Redraw taps as a clean 2 x 3 spigot. Remove the stray highlight. Give the crate a lit top lip.
6. **Founder's portrait.** Relight the face from above: forehead and nose bridge W5, under brows and under beard W3 or H3, both cheeks symmetric. Make the frame symmetric with an Ink outer line, remove the pixel at (1,52), and pull the frame down a step (H3 face, H4 lit lip) so it stops outshining the room.
7. **Ghost table.** Add one clear ghost cue readable at 1x: a pulled out empty chair, a full untouched tankard with a Frost rim and a lit Candle froth, or a pale Frost outline on one tankard. Two or three pixels of story is enough.
8. **Tale notes.** Make each note distinct and tale hinting (a tiny crown, a ring, a coin stamp in Blood or Soot at 3 x 3); shade from the top (Honey under the pin and along the bottom, not down one side); tidy the Candle outline round the torn edge so it follows the 2 px tear in even steps.
9. **Ribbon and corners (each is one step from 8).** Ribbon: add an F3 highlight run on the top and a fold band of F1 where it passes the page edge. Corners: a 1 px Tan shadow under the dog-ear's fold so it lifts.
10. **Close button.** Move it inside the cover so it does not sit on the brass corner (ux and UI owner's call).

## Verdict

**Lane 1 (tavern props): RETURN.** Mean 7.21. Ships: cellar bell only. The two blocking issues are the ramp lock on Ysolde's table and the croupier card, and the cleanliness and lighting of the dresser and keg stack.

**Lane 2 (tale book): RETURN.** Mean 7.43. Ships: spread, seal, rule. The book frame is nearly there; the page turn must move onto the pixel grid, and the eight vignettes need a hand clean-up pass before any of them clears 8.
