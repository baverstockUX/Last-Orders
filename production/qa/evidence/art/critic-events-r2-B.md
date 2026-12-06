# Critic B, events round 2: event plates and event page

Critic B (fresh player's eye, scored against Appendix A of `design/art/art-bible.md`).
Judged only what is on disk on 2026-12-06: `assets/art/events/*.png` (26 plates, `_wip` skipped),
`data/events.json` text, and the shots in `production/qa/evidence/art/events/round2/`.
No maker notes, census reports or other critic files were read. My own measurements and zoom crops
are in `/tmp/critic_events_B/`.

## 1. Overall

| Lane | Overall | Ship at 8.0? |
|:-|:-|:-|
| Event plates (26) | **7.8** | **No.** Mean is below 8.0, and `smiths_mark.png` (Act 2 Tale) has three criteria at 5, which breaks the "no criterion below 6" rule on its own. |
| Event page (parchment layout, options, caption, footer) | **8.2** | **Yes.** No criterion below 7.5. |

The plate set is close. Nineteen of the 26 plates are at or above 8 and four of them (Ysolde's token,
the faceless dealer, the candle shrine, the lost verse) are the best illustration work in the game so
far. Seven plates hold the set down, and one of them (the Act 2 Smith's Mark) is clearly the weakest
thing in the lane. Fixing the top four items in section 5 should lift the set past 8.0.

Automated checks I ran, all passed:

- **Palette lock:** every pixel of every plate is in the master 32 plus at most one accent ramp. Act 1
  plates use M (moss streaks only, 1 to 2%), Act 2 plates use T, Act 3 plates use V, the Ember
  Wedding bride uses H (permitted for that Tale). No off-palette pixels anywhere.
- **Canvas and alpha:** all 256 x 192, RGBA, fully opaque (alpha 255 only). Imports are lossless,
  mipmaps off. In the 1x shot the plate sits 1:1 on the grid; 59% of plate pixels match the source
  exactly, the rest differ only by the runtime corner vignette (centre untouched, corners about 15 to
  20% darker), which section 4.6 rule 5 allows.
- **Orphans:** zero 8-connected orphan pixels in any plate; tiny clusters (2 px or fewer) run 0.3 to
  6.2 per 1000 px, the same range as the approved backgrounds (title far 1.1, Act 1 mid 3.8).
- **Banding:** one-pixel horizontal stripe patterns cover under 0.3% of every plate except
  `a2_bell_chamber.png` (1.9%, the reflections) and `a2_ledger.png` (1.9%, the ruled pages, which is
  fine for a ledger).
- **No signatures or watermarks** in any corner; the faux writing on the ledger, notice, deed and
  music sheet is illegible squiggle, so criterion 10 is not zeroed.

## 2. Scores

### Plate set (criterion 9 not applicable: stills)

| Group | 1 Palette | 2 Read | 3 Tech | 4 Line | 5 Clean | 6 Light | 7 Value | 8 Set | 10 World | Overall |
|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|
| **All 26 plates** | 8.5 | 7.5 | 8.5 | 7.5 | 7.0 | 8.0 | 7.5 | 7.5 | 8.5 | **7.8** |
| Act 1 (5) | 8.5 | 8.0 | 8.5 | 7.5 | 7.5 | 8.5 | 8.0 | 7.5 | 8.5 | 8.1 |
| Act 2 (5) | 9.0 | 7.5 | 8.5 | 7.0 | 6.5 | 7.5 | 7.0 | 7.5 | 8.0 | 7.6 |
| Act 3 (4) | 9.0 | 8.5 | 8.5 | 8.0 | 7.5 | 8.5 | 8.5 | 8.0 | 8.5 | 8.3 |
| Any-act (2) | 8.5 | 9.0 | 8.5 | 8.0 | 8.0 | 8.5 | 8.5 | 8.0 | 8.5 | 8.4 |
| Tale plates (10) | 8.0 | 7.5 | 8.5 | 7.0 | 7.0 | 7.5 | 7.5 | 7.5 | 8.5 | 7.7 |

### Weakest plates, full rows

| Plate | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 10 | Overall |
|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|
| `smiths_mark.png` (Act 2, Coalhand Lantern) | 8 | **5** | 8 | 6 | 6 | **5** | **5** | 6 | 7 | **6.2** |
| `rat_court_audience.png` (Act 1, Rat Court) | 6.5 | 6 | 8 | 6 | 6 | 7 | 6 | 7 | 8 | **6.8** |
| `a2_reliquary.png` | 8.5 | 6 | 8 | 6.5 | 6.5 | 7.5 | 6 | 7.5 | 8 | **7.2** |
| `a2_bell_chamber.png` | 8.5 | 8 | 8 | 7 | 5.5 | 7 | 7.5 | 7 | 8 | **7.4** |
| `a3_forged_chit.png` | 8.5 | 6.5 | 8 | 6.5 | 6.5 | 7.5 | 8 | 7.5 | 8 | **7.4** |
| `grooms_toast.png` (Act 2, Ember Wedding) | 8.5 | 8 | 8 | 6.5 | 6.5 | 7 | 7.5 | 6.5 | 8 | **7.4** |
| `brewer_barrels.png` (Act 1, Missing Brewer) | 8.5 | 7 | 8 | 6.5 | 6.5 | 7.5 | 7 | 7.5 | 8 | **7.4** |

### Every plate, overall only (does it tell its event at a glance?)

| Plate | Overall | Plate | Overall |
|:-|:-|:-|:-|
| a3_ysolde_token | 8.8 | a2_ledger | 8.3 |
| a3_faceless_dealer | 8.7 | quiet_corner | 8.3 |
| a1_candle_shrine | 8.6 | a3_smiths_mark | 8.2 |
| any_lost_verse | 8.6 | brides_ring | 8.2 |
| song_drowned_hymn | 8.4 | a1_leaking_cask | 8.1 |
| collectors_notice | 8.4 | a1_ratcatcher | 8.1 |
| deed_room | 8.4 | dealers_table | 8.1 |
| a1_strongbox | 8.0 | edrics_cellar | 8.0 |
| a2_audition | 8.0 | a1_rat_dice | 7.9 |
| a2_drain_voice | 7.8 | a2_bell_chamber | 7.4 |
| a3_forged_chit | 7.4 | grooms_toast | 7.4 |
| brewer_barrels | 7.4 | a2_reliquary | 7.2 |
| rat_court_audience | 6.8 | smiths_mark | 6.2 |

### Event page

| Item | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 10 | Overall |
|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|
| Event page | 8.5 | 8.5 | 8.5 | 8 | 8 | 7.5 | 8.5 | 7.5 | 8.5 | **8.2** |

## 3. First read at 1x, as a player

The page lands well. A warm parchment sheet with a torn edge and brass corner studs fills the screen,
the act shows in the cold or velvet colour leaking round its border, and the eye goes title, then
picture, then the gold-outlined first option. The picture is a dark window in a crisp Ink frame on a
light page, which is the right contrast: it feels like an illustration in Tobin's Ledger, not a
screenshot of the dungeon.

Plate by plate at 1x: the rat-catcher hanging upside down, the candle altar buried in wax, the three
cards in front of a hood with a gold ring where a face should be, the warm token on velvet, the
choir with a person-shaped hole in it, the drowned ledger, the bride with her veil smouldering, the
notice with its red seal: all of these I understood before I read a word. The chain in the Act 3
Smith's Mark reads as "huge chain across a gilded hall" instantly.

Where I hesitated: the Act 2 Smith's Mark is a teal wall with a bright stripe and I could not find the
hammer marks until I read the text. The Rat Court's king is a pale-bellied lump on a barrel; I saw the
crowd of rat backs before I saw that the lump was a rat or that it wore a crown. In the reliquary the
first thing I see is a bright stack of three teal blobs (the statue's forearm), and only then the dark
chest at its foot. The bells read at once, but the horizontal stripes under them looked like a
rendering glitch and the dashed line across the water looked like a UI guide. The forged chit's ghost
clerk is a pale mass whose head and arm I could not separate. The rats in "Bones and Bets" are round
tan mice in little cowboy hats; charming, but not the grey rats of the Rat Court or the Brewer plate.

## 4. What works

- **Act identity is exact.** Act 1 is warm torch pools on Umbra and Dusk; Act 2 is Deep, Slate, Steel
  and Drowned Teal with warm pixels only on loot (drain coins, ledger gilt) and the Ember Wedding's
  fire glass; Act 3 is Velvet with chandelier Gold. This is section 4.4 to the letter, and in the
  contact sheet you can sort the 26 plates into acts by colour alone.
- **Tale intrusions are done right.** The bride is the only plate on the H ramp, and the groom's
  glass is the only warm thing in his cold cistern, so the Ember Wedding reads as fire breaking into
  the dungeon (Principle 3 design test).
- **Story details.** The rat-catcher's own cage of rats under him, the wax-script carving on the
  altar, the pairs of marks ("two beats and a rest") on Brenna's pillar, the gap in the choir, the
  Coalhand stamps on the Act 3 chain, the gold signet beside Edric's deed. Criterion 10 is the set's
  strongest score.
- **Lighting is motivated in every plate.** Each scene has a source (candle, lantern, chandelier,
  water caustics) and materials separate cleanly: wax, oak staves, iron bands, velvet nap, wet stone.
- **Cleanliness numbers are good** for generated work: zero isolated orphans and cluster sizes in line
  with the approved backgrounds.
- **The page** follows section 7's parchment panel closely (Straw fill, Honey and Tan flecks, torn
  2 px edge, studs), the option rows are proper oak buttons with stat icons coloured per 4.3 (Might
  Flame, Charm Honey, Finesse Frost, Wits Arcane), the caption under the plate states the odds plainly,
  and the key hints sit quietly at the bottom right in a muted tone. The roll panel dims the page
  behind it to roughly 55%, matching the "surroundings dim by 40%" row in section 2, and its d20 is a
  proper 1x pixel die on a velvet tray.

## 5. Fixes, ranked by how much each raises the score

### Must fix to reach 8.0

1. **`smiths_mark.png` (Act 2 Tale): restage the plate.** Currently a cropped slab: the pillar's lit
   side ends in a ruler-straight cut at x = 187 to 188 for the full 192 px height (the brightest column
   meets C1 with no roll-off), so it reads as a flat panel, not a drowned column, and the hammer marks
   at y = 73 are 1 px Ink ticks in a mid-value area. Change: pull the camera back so the whole pillar
   stands in the colonnade with water across its base (a 1 px T6 waterline that breaks the pillar
   silhouette and a broken reflection below); shade it as a cylinder lit from the top (T5 and C4 on the
   upper third, falling to C2 and C1 at both sides, not brightest at the edge); enlarge the marks to
   2 x 4 px notches grouped in pairs with a 4 px rest, cut in C1 with a 1 px T6 lower lip so they catch
   light; and give the scene one warm pixel cluster (an ember-orange F4 hammer mark or a lantern glint,
   which also ties it to the Coalhand Lantern Tale). Raises this plate from 6.2 to about 8 and removes
   the set's three sub-6 criteria.
2. **`rat_court_audience.png`: make the king a rat with a crown.** The head (about x 118 to 140,
   y 26 to 42) is a grey profile smudge with one green eye pixel and the crown is 2 to 3 px. Change:
   redraw the head as a clear rat profile at least 16 px long (pointed snout, one round ear, N7 Bone
   rim along the top of the head per 4.6 rule 3, F3 eye), and make the bottle-cap crown a 6 x 4 px
   crimped disc in F5 with an F6 glint so it is the brightest small shape on screen. Remove the loose
   F2 blobs pasted on his shoulders (about x 106 to 114, y 28 to 36 and x 138 to 142, y 44 to 50) and on
   the left wall (about x 84 to 92, y 10 to 30). Cut F2 Blood from 8% of the plate to under 3% by
   shading banners and carpet in F1 Wine with F2 only on lit folds: Blood is "sparse" in 4.1 and
   red carries hostile meaning in 4.3. Raises it to about 7.8.
3. **`a2_reliquary.png`: put the light on the chest, not the arm.** The statue's forearm
   (about x 136 to 158, y 48 to 124) is three stacked T5 and T6 ovals that read as bubbles or beads, and
   it is the brightest thing in the plate; the chest (about x 52 to 120, y 117 to 160) is C1 and C2.
   Change: redraw the forearm as one tapered stone limb in C3 and C4 with a hand closed round the chain;
   brighten the chest lid with a T5 caustic rim and the F5 lock glint enlarged to 2 x 2; thicken the
   chain to 2 px N6 Pewter links so it reads at 1x; and make the bubbles a short column of 2 x 2 C6 dots
   rising from the lid (that is the event text). Raises it to about 8.
4. **`a2_bell_chamber.png`: replace the banded reflections and the dashed line.** The reflections
   (about y 110 to 160 under each bell) are stacks of 1 px horizontal stripes, which is the banding
   section 8.2 forbids and unlike any sibling's water; the waterline at y = 100 is a row of evenly
   spaced 4 px dashes that reads as a UI guide. Change: build each reflection from 2 to 3 px clusters
   that break up with depth, as in `song_drowned_hymn.png`, and replace the dashes with an irregular
   1 px T6 glint line that only appears where a bell's light hits the water. Raises it to about 8.

Doing 1 to 4 lifts the plate-by-plate mean from 7.95 to about 8.1 and clears the criterion floor.

### Should fix (each adds about 0.02 to the set mean, and lifts one more plate to 8)

5. **`a3_forged_chit.png`: separate the ghost's anatomy.** The clerk (about x 86 to 154, y 50 to 100)
   is a C5 and C6 mass whose head, shoulder and forearm merge. Give the head a clear C6 top rim and a
   C3 shadow under the jaw resting on a folded arm, and put a 1 px Bone quill in the hand with an Ink
   nib touching the inkwell, so "dozing over the ink, quill still in hand" reads.
6. **`grooms_toast.png`: edge separation.** Rook's coat dissolves into the background along his left
   side (about x 60 to 100, y 60 to 192) and the blobs right of him (tables under cloths?) are
   unreadable. Add a 1 px C5 Frost cold rim down his raised arm, shoulder and back, and simplify the
   background shapes to two or three clear table silhouettes in C1 and C2. His face is softer and more
   painterly than the rest of the cast; one pass to flatten it to three skin tones (W2, W4, W5) would
   bring him closer to the bride beside him in the same Tale.
7. **`brewer_barrels.png`: tell "wedged", not "lounging".** Wendel lies back waving on top of the
   barrels. Overlap one toppled barrel across his belly and lower his body 8 to 10 px behind it, so he
   is pinned. Remove or explain the grey dotted block at the left edge (about x 7 to 27, y 106 to 129),
   which reads as a stray die.

### Nice to have

8. **`a1_rat_dice.png`:** the rats are tan, round-eared mice and their hats are brims with crowns
   (cowboy hats). Shift the bodies to N5 Ash and N6 Pewter with pointed snouts to match the grey rats
   in the Rat Court and Brewer plates, and make the hats small Pewter cylinders with a dotted top
   (thimbles).
9. **`edrics_cellar.png`:** the lintel medallion (about x 122 to 150, y 15 to 37) is a soft brown disc.
   Make it a clearly burnt brand (W1 Char scorch ring with a crisp two-stroke monogram mark that hints
   at "E.V." without being legible lettering), so the plate echoes the text.
10. **`brides_ring.png`:** the ring on the table is 2 px and the table does not read as a card table.
    Add a small fanned hand of 3 Bone cards and give the ring a 1 px F6 glint.
11. **Event page footer:** HP, Gold and Luck are plain words. Section 7 asks for a coin icon and up to
    three horseshoes; the HUD lane already has them. Using them here would tie the page to the HUD.
12. **Event page stains:** the two Honey stains at the bottom corners are mirror images at the same
    height, which reads as a pattern. Move one up by 20 to 30 px and vary its shape.
13. **Event page vertical rhythm:** the description starts about 25 px (1x) lower than the plate top
    with three options, and higher with four. Top-align the description with the plate frame in every
    case.
14. **Roll panel (seen over the page, not this lane's art):** "Spend Luck" uses a Blood red button,
    which clashes with red meaning failure in 4.3; use the oak button with a Gold horseshoe. The die
    numeral is a smooth font rather than the 5 x 7 bitmap numerals section 7 specifies.
15. **Game-wide, not scored against this lane:** the page uses a sans serif for title and body, not
    Jacquard 12 and monogram from section 7. If that is a deliberate kit decision, the bible should be
    updated so critics stop flagging it.
