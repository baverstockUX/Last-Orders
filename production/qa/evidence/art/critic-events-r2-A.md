# Critic A, round 2: event plates and the event page

Critic A (art director), strict on art bible sections 2, 4, 6 and 8 and Appendix A. Fresh review of what is on disk on 2026-12-06. I did not read any notes.md, palette_census.md, report or earlier critic verdict. Measurements were taken with Python and PIL from the source PNGs in `assets/art/events/` (26 plates, `_wip` skipped) and from the round 2 evidence in `production/qa/evidence/art/events/round2/`. Scratch files are in `/tmp/critic_events_A/`.

## 1. Overall

| Part | Score | Ship at 8.0? |
|-|-|-|
| Plate set (26 plates) | **7.2** | No. No plate reaches 8.0; four plates have a criterion below 6 |
| Event page | **7.9** | No, but two small fixes take it over the line |
| **Lane overall** (plates two thirds, page one third) | **7.4** | **No** |

The palette check passes outright (0 off-palette pixels in 26 plates, one accent ramp each). What holds the set back is section 6's texture rule and the line and cluster quality that follows from it: the plates still read as a pixelised painting rather than hand-placed pixel art, and six plates have a weak or misplaced focal point.

## 2. Scores

Appendix A criteria: 1 palette, 2 silhouette and readability, 3 scale, grid and technical fit, 4 outline and line, 5 pixel cleanliness, 6 light, form and material, 7 value hierarchy in context, 8 style and set consistency, 10 originality and world fit. Criterion 9 is not scored: the plates are stills, and the page's runtime ambience (breathing glow, motes) could not be judged from stills, so it is weighed under 7 and 10 instead. Overall is the mean of the nine.

### Groups

| Group | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 10 | Overall |
|-|-|-|-|-|-|-|-|-|-|-|
| Plate set (all 26) | 8.5 | 7.5 | 7.0 | 6.5 | 6.5 | 7.0 | 7.0 | 7.0 | 8.0 | **7.2** |
| Event page (layout, frame, rules, tacks, stains, caption, glow, motes, roll panel over the page) | 8.5 | 8.0 | 7.5 | 8.0 | 7.5 | 7.5 | 8.0 | 8.0 | 8.0 | **7.9** |

### Weakest plates, per criterion (bold marks a criterion below the ship floor of 6)

| Plate | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 10 | Overall |
|-|-|-|-|-|-|-|-|-|-|-|
| `smiths_mark.png` (Tale, Act 2 pillar) | 8.0 | **5.5** | 7.0 | 6.0 | 6.5 | **5.5** | **5.5** | 6.5 | 7.0 | **6.4** |
| `a1_leaking_cask.png` | 8.0 | 6.0 | 7.0 | 6.0 | 6.0 | **5.5** | 6.5 | 7.0 | 6.5 | **6.5** |
| `a3_smiths_mark.png` | 7.5 | 6.5 | 7.0 | 6.5 | 7.0 | 6.0 | 6.0 | 7.0 | 7.0 | **6.7** |
| `song_drowned_hymn.png` | 8.5 | 7.5 | 7.0 | **5.5** | **5.5** | 6.0 | 7.0 | 6.5 | 8.0 | **6.8** |
| `a2_bell_chamber.png` | 8.5 | 7.5 | 7.0 | 6.0 | **5.5** | 6.5 | 6.5 | 7.0 | 7.5 | **6.9** |
| `a1_rat_dice.png` | 8.5 | 7.5 | 7.0 | 6.0 | 6.0 | 6.5 | 6.0 | 7.0 | 8.0 | **6.9** |
| `a3_forged_chit.png` | 8.5 | 6.5 | 7.0 | 6.5 | 7.0 | 6.5 | 6.5 | 7.0 | 7.5 | **7.0** |

### All plates, overall

| Plate | Overall | One line |
|-|-|-|
| a3_faceless_dealer | 7.9 | Cleanest drawing in the set (clean ellipse rim, Bone hands, gilt oval face); the chandelier out-brights the hands |
| a3_ysolde_token | 7.8 | Token and sigil read at once; coins and chips mottled; the chandelier again |
| collectors_notice | 7.8 | The doubled underline and wax seal tell the story; good lantern |
| a2_ledger | 7.8 | Ledger columns and gilt edge read; water is busy but cold and correct |
| deed_room | 7.7 | Glass case, two signatures, ring; 6 stray Ember red F3 pixels |
| a2_drain_voice | 7.6 | Eyes behind the grate, a hand offering coins; good |
| brides_ring | 7.6 | Strongest Tale plate (smouldering veil, scorched garlands); soft painted contours; the table is wood, not felt |
| a1_strongbox | 7.5 | Iron, rivets, cobwebs, lantern all read; wall mottled |
| dealers_table | 7.5 | The shadow is a lovely idea; very low key (mean luminance 0.028), the cards and candle carry it |
| a2_reliquary | 7.4 | Chest chained to the statue's wrist is good storytelling; dark |
| a1_candle_shrine | 7.3 | Wax reads well; the altar shows a carved saint, the text promises carved wax script |
| edrics_cellar | 7.3 | Bottles now read; the most fragmented plate (31.6 same-colour regions per 1000 px) |
| rat_court_audience | 7.2 | Crown and court read; Blood F2 is 8% of the plate; flat Straw belly |
| quiet_corner | 7.2 | The right mood; the left third (x 0 to 70) is unreadable murk |
| grooms_toast | 7.2 | Much improved; coat mottled; proportions more realistic than the cast |
| a2_audition | 7.1 | Singers turning to you; soft generated faces |
| a1_ratcatcher | 7.0 | Reads at 1x; the face is a square mask with goggle eyes (x 120 to 134, y 106 to 122); Oak patches on the wall |
| brewer_barrels | 7.0 | Wendel reads and waves; most orphans in the set (168); a grey block with holes at x 0 to 28, y 112 to 135 |
| any_lost_verse | 7.0 | The candle is a tall pillar, not a stub; the coins do not read |
| a3_forged_chit | 7.0 | Ghost clerk reads as a pale mass; no quill, no blank passes |
| a1_rat_dice | 6.9 | Rats and hats read; the top-left wall blotches compete with the table |
| a2_bell_chamber | 6.9 | Banded scanline reflections and a ruler-like dashed waterline |
| song_drowned_hymn | 6.8 | The dark gap in the choir is the best idea in the set; the eight singers are clones |
| a3_smiths_mark | 6.7 | The gold door on the right steals the eye; the Coalhand stamps are unreadable slots |
| a1_leaking_cask | 6.5 | The leak, the event's subject, is not drawn; the barrel is blotchy |
| smiths_mark | 6.4 | The hammer marks are a 2 px dotted line; the pillar is flat |

## 3. First read at 1x, as a player

The page reads at once as a leaf of Tobin's ledger: a centred title and act line over a printer's rule, a dark framed picture on the left, the story on the right and three oak buttons with the focused one gilded. My eye goes title, plate, text, focused option, which is right. The act is readable from the plate alone in a single glance: amber pools on mauve stone for Act 1, cold teal for Act 2, velvet and gold for Act 3. Most subjects land in the first second (the hanging rat-catcher, the bells, the chain, the kneeling bride, the faceless dealer).

Then the texture. At 1x the plates are busier and softer than the tavern and Act 1 backgrounds they sit beside in the game: the approved layers use 5 to 21 colours in large deliberate clusters, the plates 13 to 24 colours in amorphous mottling, so stone, wood and cloth all share one camouflage pattern. The two tan ovals in the bottom corners of the page read as bread rolls, not stains. In the roll panel shot the top edge of the modal slices the act line under the title in half.

## 4. What works

- **Palette lock is perfect.** 26 of 26 plates use only the master 32 plus one accent ramp; 0 off-palette pixels; alpha is 255 everywhere; no 2 x 2 checker dithering anywhere; PNGs carry only IHDR, IDAT and IEND (no colour profile chunk). The ramp choice per act is right: Cellar Mould for Act 1 (about 1 to 2% of pixels, matching the approved Act 1 mid layer's share), Drowned Teal for Act 2, Velvet for Act 3 (24 to 48%), Hearthlight only for the Ember Wedding's `brides_ring`.
- **Warm home, cold night is honoured exactly.** Act 2 plates hold 0.0% warm pixels except loot (`a2_drain_voice` coins 0.3%, `a2_ledger` gilt 2.2%) and the Ember Wedding's deliberate intrusion (`grooms_toast` 3.5%), as section 1 principle 3 and section 4.4 ask.
- **The d20 trio is protected.** No plate combines Gold F5, Spark F6 and Candle N8.
- **1x and the grid.** The plate sits at (24, 73) on the 640 x 360 page at 1:1; the in-game pixels differ from the source by a mean of 2 levels, the only change being the runtime corner fall-off (6 to 12 levels darker in the corners). No mixels, no scaling.
- **Story in the pictures** (criterion 10): the deed signed twice, the notice underlined twice, the gap the shape of a person in the choir, the chest chained to a drowned statue's wrist, the smouldering veil and scorched garlands, the rat in a bottle-cap crown, the dealer's gilded blank face. No text, watermark or IP likeness found.
- **The reworked plates are better**: `grooms_toast` (the raised glass and face now read), `a2_ledger` (real ledger columns), `edrics_cellar` (bottles in the bays), `dealers_table` (the shadow), `a3_smiths_mark` (less noise on the links).
- **The page**: Soot N2 text on Straw W6 is about 12:1; the book-plate frame (ink rule, 2 px of page, ink rule) is crisp on whole pixels; the 1 px rules with the dice diamond and the brass tacks are tidy; the candle glow is now ringless and centred on the flame; the Act 2 drips are suitably quiet; the roll panel dims the page and uses a Bone die on Velvet felt, exactly section 2's event row.

## 5. Fixes, ranked by how much each would raise the score

### Must fix to reach 8 (plates)

1. **A surface clean-up pass on every plate (criteria 4, 5 and 8; about +0.4 on the set).** Section 6: "Hand-cleaned pixel art, not painted ... surfaces read through clusters of 2 px or more and a few deliberate cracks or highlights per tile." Replace the amorphous mottling on walls, floors, wood and cloth with deliberate structure: stone and brick courses with 1 px mortar lines in the local darkest tone, 2 or 3 tones per block plus a few highlights, wood as staves or planks with seams, cloth as a few long folds. Use `assets/art/backgrounds/act1/mid.png` as the model. Aim for at most 16 colours per plate. Worst areas, in order:
   - `a1_rat_dice.png` wall at x 0 to 95, y 0 to 70 (Oak and Honey blotches on mauve stone read as spills and compete with the table).
   - `a1_leaking_cask.png` barrel at x 95 to 200, y 10 to 130 (see fix 4).
   - `a1_ratcatcher.png` wall at x 0 to 256, y 0 to 130 (Oak patches) and the face at x 120 to 134, y 106 to 122 (redraw as an upside-down face: Tan skin, two 1 px Soot eyes, a W2 brow, no square frame).
   - `brewer_barrels.png` floor at y 140 to 192, and the grey block with holes at x 0 to 28, y 112 to 135 (remove it or make it a clear crate).
   - `any_lost_verse.png` back wall at y 0 to 100, `edrics_cellar.png` arch at x 0 to 60, `grooms_toast.png` coat at x 95 to 175, y 70 to 192.
2. **Repaint `smiths_mark.png` (Tale pillar), the weakest plate (lifts three criteria off the floor).** The subject, the hammer marks, is a 2 px dotted row at x 100 to 166, y 74 to 77, and the brightest pixels in the plate are the caustic net on the pillar's right half (x 128 to 192), not the marks. Make the marks the focal point: 2 or 3 rows of notches in the rhythm "two beats and a rest", each notch 3 x 6 px, cut as a Deep C1 groove with a 1 px T6 lit lower lip (top key light), across x 90 to 170, y 60 to 95. Shade the pillar as a cylinder (C2 on the left, C3, C4, a T5 highlight band around x 150 to 160, back to C3 at the right edge) instead of two flat halves. Cut the caustic X pattern to a few thin T5 and T6 ripple lines in the top third. Keep the reflected row of marks at y 168 but one step darker.
3. **Fix the banding and the dashed line in `a2_bell_chamber.png`.** Section 8.2 forbids banding; the reflections under the three bells (x 40 to 80, x 78 to 140 and x 160 to 190, y 110 to 170) are regular horizontal T2 and T3 stripes that read as scanlines. Replace each with 3 to 5 broken ripple dashes of varied length (2 to 7 px) in T4 and T5 on flat C1 and N1 water, widening downwards. The waterline glints at y 99 to 103 run the full width like a ruled line; keep 4 to 6 glints only, next to the bell mouths. The arch columns (x 0 to 20, x 230 to 256) are as bright as the bells: drop them one step so the bells lead.
4. **Draw the leak in `a1_leaking_cask.png`.** The text is about a cask that "weeps something dark through its staves"; nothing in the plate weeps. Add a dark W1 and F1 trickle from a stave seam at about x 150, y 110 down to a glossy pool on the floor with a 2 to 3 px Straw W6 specular. Rebuild the barrel as 6 to 8 vertical staves with 1 px W1 seams, 3-tone cylinder shading (W2, W3, W4 plus a W5 highlight on the top-lit side), hoops as 2 px N3 and N5 bands. The dark upright at x 120 to 130, y 130 to 170 reads as a candlestick: make it the tap or remove it.
5. **Make the Coalhand mark legible in `a3_smiths_mark.png` and give the chain the lead.** The stamps are "=" slots. Sink a small hammer glyph (about 5 x 5, N1 groove with an F5 lower lip) into the three nearest links, near x 60 to 75, y 95 to 105; x 130 to 145, y 110 to 120; x 200 to 212, y 85 to 95. The gilded door at x 192 to 256, y 0 to 64 holds the largest share of the plate's brightest 3% of pixels (1191 of about 3000): take it down to W3 and W4 with F5 only on its edges. Recolour the 6 Ember red F3 pixels at x 69 to 71, y 79 to 80 to F4 (F3 is reserved for hostile tells, section 4.3).
6. **Break the clone row in `song_drowned_hymn.png` (criteria 4 and 5 off the floor).** The eight singers at x 10 to 250, y 40 to 160 are one pose repeated. Vary head tilt, hand height and hair silhouette for each; open two or three mouths wider; drop the outermost singer at x 235 to 256 so the row stops being a frieze; clean their ragged contours to consistent 1, 2, 3 steps. Keep the dark gap figure at x 116 to 136: it is the best story beat in the set.
7. **Act 3 focal hierarchy and the repeated chandelier (criteria 7 and 8).** Five of six Act 3 plates put the same gold chandelier top centre (`a3_faceless_dealer`, `a3_forged_chit`, `a3_smiths_mark`, `a3_ysolde_token`, `deed_room`); in `a3_faceless_dealer` the chandelier's cells hold more of the brightest pixels than the dealer's hands. Remove it from `a3_ysolde_token` and `a3_forged_chit` (keep its light as a V5 and F5 pool on the table), and in `a3_faceless_dealer` turn its F6 Spark pixels to F5 so the folded Bone hands and the three cards are the brightest things. In `a3_forged_chit` add the quill in the ghost's hand (a 1 px W6 line, 6 to 8 px long, around x 115 to 125, y 70 to 78) and a small stack of blank Bone passes.
8. **Name the files per section 8.4 (criterion 3 on every plate; about +0.1).** `a1_leaking_cask.png` should be, for example, `ui_event-a1-leaking-cask_256x192.png` (category, hyphenated name, size). Give the two Smith's Mark plates distinct names (`smiths_mark.png` and `a3_smiths_mark.png` are easily swapped): for example `ui_event-tale-smiths-mark-pillar_256x192.png` and `ui_event-a3-smiths-mark-chain_256x192.png`. The loader path in `src/run/events/event_plate.gd` changes with it. I note the approved backgrounds break 8.4 as well; it is still the cheapest lift in this list.

Fixes 1 to 3 together are the minimum; with all eight the set should land at about 8.0 to 8.1 and no criterion below 6.

### Nice to have (plates)

- `rat_court_audience.png`: Blood F2 covers 8% of the plate (carpet near x 95 to 175, y 125 to 165, banners, sash). Section 4.1 says Blood is sparse and it is the player's HP bar colour. Move the carpet and banners to Wine F1 with F2 only on the lit edges; give the Straw belly two tones so it is not a flat blob.
- `deed_room.png`: 6 Ember red F3 pixels on row y 34 between x 108 and 147; recolour to F4.
- `a1_candle_shrine.png`: the text promises wax "carved into lines of tiny, crowded script"; the altar face (x 110 to 150, y 80 to 130) shows a saint. Replace with 3 or 4 rows of 1 px Oak tick marks cut into the wax (illegible marks, not letters, so criterion 10 stays clean).
- `any_lost_verse.png`: cut the candle to about half its height so it reads as a stub, and fold the scrap round two visible coins.
- `brides_ring.png`: the text says felt; a Wine F1 cloth on the table top would make it a card table and frame the ring.
- `quiet_corner.png`: lift the left third (x 0 to 70) one step so its shapes read, or crop them out.

### Must fix to reach 8 (event page)

1. **The ale stains** (`src/run/events/event_page_dressing.gd`, the STAIN mark). They are solid Honey lozenges with a Tan lower edge, mirrored in the two bottom corners (about x 30 to 53, y 302 to 314 and x 585 to 610, y 296 to 306 on the 640 x 360 page); at 1x they read as two bread rolls. Use one stain, not two, and draw it as a ring: an irregular open ellipse about 18 x 10 px in a 1 px Tan tide line, with a 1 px Honey inner edge on its lower half and the centre left as page Straw (or a C-shaped part ring where a tankard stood). Place it off-axis, for example bottom right only, partly under the ruled margin.
2. **The roll panel crosses the act line.** In `ingame_3x_roll_panel_caption_hidden.png` the modal's top edge cuts "Act 1, The Cellars" in half, leaving the tops of its letters showing just above the panel (game y about 34 to 38). Either hide the act line while the panel is open, or move the panel down so its top edge sits below the title rule (about 6 game px). The panel is built in `src/ui/roll_panel/roll_panel.gd` (Screens lane); hiding the act line belongs to `src/run/events/event_screen.gd`.

### Nice to have (event page)

- **Plate frame to the UI rule.** Section 7 and 8.2: "UI: 1px Ink outer plus 1px inner highlight." Both rules are Soot N2 (#1C1622) and there is no highlight. Make the outer rule Ink N1 and add a 1 px Honey line inside it on the top and left, as the oak panels have.
- **Parchment grain behind the body text** (kit parchment, Kit lane): the Honey dashes run under the words. Halve their density inside the text column or clear them behind text.
- **Drip motes** are 1 x 2 px; section 6 allows 1 x 1 or 2 x 2. Either accept the falling drop as a deliberate exception, or draw it 1 x 1 with a one-frame 1 x 2 stretch as it falls.
- **FAILURE word** in the roll panel is Flame F4 (#E0602F); section 4.3 asks for Ember red F3 with the cross and the word. Use F3 with a 1 px Ink outline for contrast, or amend the bible to F4 (Screens lane).
