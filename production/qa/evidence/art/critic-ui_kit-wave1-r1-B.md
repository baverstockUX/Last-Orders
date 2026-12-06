# Critic B verdict: UI kit, polish wave 1, round 1

Critic B: weighted towards readability at 1x, appeal, and consistency with the shipped tavern and title art. Scored with Appendix A of `design/art/art-bible.md`; criterion 9 not scored (all kit pieces are stills; the "breathing" focus is runtime modulation).

Reviewed: 71 PNGs in `assets/art/ui/frames/` and `assets/art/ui/widgets/` (not `_source` or `_wip`), 32 screenshots and sheets in `production/qa/evidence/ui/kit/` (not notes.md), compared with `assets/art/backgrounds/tavern/` (far, mid, near composited) and `assets/art/backgrounds/title/far.png`. I read no maker notes and no other critic's file.

## 1. Overall

**Lane overall: 7.1. Does not ship at 8.0.**

- The kit's own source art (groups A to D) averages **7.6**. It is clean, fully on palette and already close; four small groups of fixes would take it to 8.
- What pulls the lane down is **how the kit appears on real screens (group E, 5.2)**. The level-up, spoils and training cards, the results page, the tavern hub overlays, toasts and the combat HUD don't use the kit. Instead they show flat code-drawn shapes, off-palette fills, anti-aliased circles and a painted, blurry parchment. Five criteria in E are below 6, so the lane fails the "no criterion below 6" rule on its own.
- Automated palette check: **passed** for every kit file (see section 2 notes).

## 2. Scores

| Group | Assets | 1 Palette | 2 Read | 3 Tech | 4 Line | 5 Clean | 6 Light | 7 Value | 8 Set | 10 World | Overall |
|:-|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| A. Panels, page, headers | `ui_panel-oak`, `ui_panel-inset`, `ui_panel-parchment` (64 and 24), `ui_panel-tag`, `ui_ribbon`, `ui_divider_h/v`, `ui_felt_moss/velvet`, `ui_menu-hover` | 8 | 8 | 8 | 8 | 7 | 7 | 8 | 8 | 8 | **7.8** |
| B. Buttons and widgets | `ui_btn` (plain, primary, danger; normal, hover, pressed, disabled), `ui_tab_*`, check, radio, switch, knob, slider, scroll, arrow | 7 | 8 | 8 | 7 | 7 | 6 | 8 | 7 | 7 | **7.2** |
| C. Card frames | `ui_card-{common,uncommon,rare,boss,boon,curse}_{normal,lit}`, `ui_card-disabled` | 8 | 8 | 8 | 7 | 7 | 8 | 8 | 8 | 8 | **7.8** |
| D. Bars and focus ring | `ui_bar-frame/fill_{hp,mana,xp}`, `ui_focus-ring`, slider fill and track | 6 | 7 | 8 | 8 | 8 | 8 | 7 | 8 | 7 | **7.4** |
| *Kit source art, mean of A to D* | | | | | | | | | | | *7.6* |
| E. Kit in game (as the player sees it) | autoplay_*, node_*, gallery_toasts, gallery_abandon | 4 | 6 | 4 | 5 | 5 | 6 | 7 | 4 | 6 | **5.2** |
| **Lane, mean of A to E** | | | | | | | | | | | **7.1** |

Measured facts behind the scores:

- **Palette.** All 71 files are 100% on the master 32 plus ramps, and no file uses more than one accent ramp (H, or V for the velvet felt). Alpha is binary everywhere (0 semi-transparent pixels). Every size field matches its canvas. Imports have mipmaps off, the project filter is nearest, and snapping is on.
- **Gilded trio (Principle 2).** Gold F5, Spark F6 and Candle N8 appear together in `ui_focus-ring_normal_24x24.png` (80 F6, 76 F5 and 4 N8 corner glints), `ui_card-rare_normal`, `ui_card-common_lit`, `ui_card-boss_lit`, `ui_felt_velvet` and `ui_knob_hover`. The focus ring matters most because it is on screen all the time. On the Fortune Roll (autoplay_005), the focused "Spend Luck" button is as bright as the die's numerals.
- **Contrast on parchment.** The focus ring's Spark band against Straw W6 is 1.17:1, and its Gold band is 1.39:1, so on parchment only the Ink lines carry the ring. A hover Candle outline against Straw is 1.28:1. Against a Primary button, the ring's Spark band is 1.62:1.
- **HP bar.** The HP fill F2 against its F1 track is 1.46:1, and the fill's bottom row is F1, the same as the track.
- **In game.** The reward card headers are #885820 (rare) and #621B1A (boss), with roundel rims #F9B462 and #C25B58. All four are off palette: only 17 to 20% of header pixels are on palette. The roundels and stat icons are drawn at screen resolution (one-third game pixel steps, anti-aliased), and the focused card is scaled by about 1.07 (396 px wide against 369 px). The results parchment has 8,106 colours, with 5% of pixels on palette. Both run-map legend labels are near-illegible: "CHAMBERS" is 1.75:1 and "Seed" is 1.41:1.

## 3. First read at 1x as a player

- **Title.** Inviting. The oak menu with brass corner brackets sits naturally under the lit windows, and it is the best match to the shipped art in the whole lane. The tagline and button labels use a plain modern sans that sits oddly beside the blackletter logo.
- **Tavern hub.** The room is gorgeous, but the objectives list, the "[E] Try the front door" prompt and the Embers counter are translucent black boxes with a thin tan line. They look like debug overlays laid on a painting.
- **Dialogue.** The big oak frame works well. Mara's nameplate is a flat brown rectangle butted against the frame with no edge, so it looks unfinished.
- **Ledger of Tales.** A bright cream card with a white border on the oak panel. It reads as a sticky note, not a ledger page, and it doesn't match the event page's parchment.
- **Run map.** The hanging act sign is charming, but two copies show at once. The "CHAMBERS" and "Seed" labels disappear into the wood.
- **Spoils, Level up, Training.** Bold and instantly readable, but these are flat vector cards with smooth circles: a mobile-game look, not this game. The focused card swells, and "Silver Tongue Lozenge" wraps over its own rules text.
- **Event page.** The best screen. Parchment page, oak choice buttons and the vignette read as one object, and the stat colours on the odds (Finesse in Frost) are a nice touch. This is the bar the rest should meet.
- **Combat HUD.** Thin flat bars with no frame. Fine, but plain next to the kit's brass-capped bars, which never appear in play.
- **Pause, Settings, Controls, Abandon.** Tidy and consistent. In the abandon dialog, "You" runs under the close button.
- **Hearth, Merchant, Treasure.** The kit buttons sit on flat programmer geometry with soft radial glows. On the Hearth, "Weapon at its best" and "Luck full" spill out below their cards.
- **Results.** The end of every run, and the least finished screen: a soft painted parchment with blurry burnt edges and a flat red button with a yellow border. Neither is from the kit.

Overall, a player meets three or four UI languages in one session: the oak-and-brass kit, flat code-drawn cards, translucent debug boxes and a painted parchment. All body text is set in a generic sans.

## 4. What works

- **Discipline.** Every kit pixel is on palette, alpha is binary, names and canvases agree, and the import settings are right. This is ship-quality hygiene.
- **The oak panel** (`ui_panel-oak_normal_64x64.png`) is the hero piece. It has Ink outer lines, W2 to W4 grain and brass L-brackets lit from the top left with an F6 glint. It reads as tavern carpentry and sits on the title and tavern backgrounds as if it belonged to them.
- **The button state language** follows section 7 exactly: hover gets a Candle outline, pressed drops 1 px with a dark top row, and disabled is flat slate. Each state reads at 1x, and plain, primary and danger are told apart by hue and by stud material (brass, oak, pewter).
- **Rarity trim** follows section 7 and is colourblind-safe: Common is Pewter with square blocks, Uncommon is Frost with notched corners, and Rare is Gold with ring corners and an amethyst gem. Boss has gold claws and a red gem. Boon has Lichen leaves with sparkles, and Curse has Ember red with crossed nails. The lit variants add the Candle outline outside the Ink, which is correct per 8.2.
- **The parchment** has a 2 px torn Ink edge, Honey and Tan inner shading on the lower right, and a coffee-ring stain in one corner, a small story detail.
- **The widgets** (check, radio, switch, knob, tabs, scroll) form a coherent family in the same brass, oak and slate vocabulary.
- **The ribbon** has a stitched Gold seam, swallowtail ends in Wine, and brass rods. It gives LEVEL and SPOILS a proper header.

## 5. Fixes, ranked by score gain

### Must fix to reach 8

1. **Put the kit card frames on the reward screens** (raises E1, E3, E4, E8; the largest single gain). Seen in autoplay_007, 011 and 019, which are drawn by `src/run/progression/level_up_panel.gd`.
   - Build every Spoils, Perk and Training card on `ui_card-<rarity>_normal_56x56` 9-slices, using the `_lit` variant for the focused card.
   - Remove the off-palette header bands (#885820, #621B1A) and rims (#F9B462, #C25B58).
   - Replace the anti-aliased roundels and stat icons with 1x pixel sprites on a 20 x 20 slot (section 7: 16 x 16 icon, 1 px Ink outline), drawn at integer scale. For Training, use the Common frame and carry the stat colour on the icon only (Might F4, Finesse C5, Wits A2, Charm W5).
   - Remove the roughly 1.07 focus scale-up (section 7 forbids non-integer scaling) and use the lit frame plus the focus ring instead.
   - Let a wrapped title push the rules text down, so "Silver Tongue Lozenge" no longer overprints "+2 on Charm checks."

2. **Rebuild the results page from kit pieces** (E1, E3, E5, E8). Seen in autoplay_023.
   - Replace the painted parchment (8,106 colours, soft edges) with `ui_panel-parchment_normal_64x64`. If a burnt edge is wanted, author a 1x variant quantised to W4, W5, W6, N1 and H2, keeping the 2 px torn edge.
   - Replace the flat F3 button with a Spark border by `ui_btn-primary_*`.
   - Draw the "Embers earned" box with `ui_panel-inset_normal_32x32` or a 1 px W4 rule. At the moment it is a flat outline.

3. **Recolour the focus ring** (D1 6 to 8, D2, D7; also clears the Principle 2 conflict). In `ui_focus-ring_normal_24x24.png`:
   - Keep both N1 lines.
   - Change the outer 1 px band (row 1, row 22, column 1, column 22) from F6 to H5 `#FFB54D`.
   - Change the inner band (row 2, row 21, column 2, column 21) from F5 to H3 `#A84A18`.
   - Change the corner glints at (1,1), (22,1), (1,22) and (22,22) from N8 to H6 `#FFE8B0`.
   - Result: H5 is 6.1:1 on oak and H3 is 3.85:1 on parchment (now 1.17 and 1.39), H3 is 2.8:1 on Primary (now 1.6), and the ring stops borrowing the d20's gilding.

4. **Move the hub, HUD and toast surfaces onto the kit** (E7, E8).
   - Tavern objectives panel and Embers counter (autoplay_002): `ui_panel-inset_normal_32x32`.
   - "[E] Try the front door" prompt and the toasts (gallery_toasts): `ui_panel-tag_normal_16x16` or `ui_panel-parchment_small_24x24`.
   - Ledger tale card (autoplay_004): `ui_panel-parchment_normal_64x64`, which is Straw W6, not H6 `#FFE8B0` with a Candle border.
   - Mara's nameplate (autoplay_003): `ui_panel-tag_normal_16x16`.
   - Combat HUD HP and mana (autoplay_022): `ui_bar-frame_hp/mana_24x10` with their fills. About 50% of the HUD bar pixels are currently off palette.

5. **Give the Primary and Danger buttons a material** (B1, B6 6 to 8, B8, B10). `ui_btn-primary_{normal,hover,pressed}` and `ui_btn-danger_{normal,hover,pressed}` are flat slabs that read as plastic beside the oak.
   - Copy the plank grain from `ui_btn_normal_48x24.png`:
     - row 3: x 6 to 15, 25 to 28 and 36 to 41
     - row 4: x 18 to 22
     - row 18: x 6 to 7, 22 to 25 and 39 to 41
     - row 19: x 14 to 19 and 32 to 34
   - Use H3 for the grain on Primary and F1 on Danger. Apply the same pattern, shifted down 1 row, to the pressed states.
   - Primary then reads as amber-stained oak with oak studs rather than a gold bar, which also keeps Gold from competing with the dice.

6. **Fix the layout faults the player sees** (E2).
   - Abandon dialog (gallery_abandon): inset the text right margin by the close button's width.
   - Hearth (node_hearth): grow each card to fit its status line.
   - Run map (autoplay_006): set "CHAMBERS" and "Seed" in W5 or N7 on that wood (at least 4.5:1; now 1.75:1 and 1.41:1), and show one act sign, not two.

7. **Keep hover visible on parchment** (B4 7 to 8). In `ui_btn_hover`, `ui_btn-primary_hover` and `ui_btn-danger_hover`:
   - Restore the outer ring (row 0, row 23, column 0, column 47) to N1 Ink.
   - Move the Candle N8 to the inner ring (row 1 and column 1, and the matching right and bottom inner edges).
   - The Candle outline currently replaces the Ink line and is 1.28:1 against Straw, so on the event page and pause menu a hovered button loses its edge.

8. **Clean the card corners** (C4, C5 7 to 8).
   - `ui_card-curse_{normal,lit}`: delete the straight nail strokes that poke past the outline to the canvas edge: (7,0), (7,1), (0,7), (1,7) and their mirrors (48,0), (48,1), (55,7), (54,7), (7,55), (7,54), (0,48), (1,48), (48,55), (48,54), (55,48), (54,48).
   - `ui_card-boss_{normal,lit}`: the 8 x 8 corner jewel (x 2 to 9, y 2 to 9) uses seven colours in single-pixel features and reads as noise at 1x. Simplify it to a 2 px Gold claw (F5 with an H3 shadow) holding a 2 x 2 F3 gem with one F6 glint.

9. **Pixel clean-up on panels** (A5, A6 7 to 8).
   - `ui_panel-parchment_normal_64x64.png`: set the two H6 specks at (6,4) and (4,5) to W6. Paper should not glint, and the specks repeat on every parchment panel.
   - `ui_felt_moss` and `ui_felt_velvet`: replace the regular 8 px grid of single-pixel dots (149 singletons each, for example (9,9), (17,9), (25,9)) with irregular 1 x 2 nap strokes in L2 and V3 at varied offsets, so the felt reads as cloth, not polka dots.

10. **Typography** (E8, E10; owned with whoever sets fonts). All UI text uses the engine's default sans. `assets/art/ui/fonts/` does not exist; only `assets/fonts/new_rocker/` (the logo face) ships. Section 7 asks for monogram for body text and Jacquard 12 for short titles, ribbons and act cards. Full-resolution text is accepted, but the face is what makes the kit look generic. Either adopt the bible faces or amend section 7 to name the chosen face.

Estimated effect: fixes 3, 5, 7, 8 and 9 take groups A to D to about 8.0 each. Fixes 1, 2, 4 and 6 take E to about 7.5. Fix 10 is needed to close the rest of the gap to 8.

### Nice to have

- **HP bar read** (D2). The fill's row 7 in `ui_bar-fill_hp_24x10.png` is F1, the same as the track. Make it F2. Also consider an N2 track (rows 3 to 7 in `ui_bar-frame_hp_24x10.png`), which puts the F3 top line at 2.88:1 against the track rather than 2.42:1.
- **Ribbon colour.** `ui_ribbon_normal_96x32.png` is Blood F2, which 4.1 reserves for the player HP bar and blood, and red reads as damage on a level-up. Add a Hearthlight variant (H2 field, H3 shadow, H4 seam) for LEVEL and keep the red one for SPOILS or boss rewards.
- **Common card studs.** The gold studs at (5,5) and (6,6) and their mirrors in `ui_card-common_*` dilute "gold means rare". Use N7 and N5 pewter rivets.
- **Rare gem glint.** In `ui_card-rare_normal`, change the gem glint at (4,4), (50,4), (4,50) and (50,50) from N8 to A3. This removes the trio from that file.
- **Parchment body.** The parchment centre is one flat W6 field. At full-page size (event page, pause) it reads as a sheet of card. Add 3 or 4 W5 fibre flecks (2 x 1) and one 3 x 2 W5 foxing spot, and tile rather than stretch the centre.
- **Naming.** Tabs say `hovered` and `unselected` where buttons say `hover` and `normal`; pick one vocabulary per 8.4. `widgets/` is not one of the 8.5 folders; add it to the bible or move the files under `ui/frames/`.
- **Empty space.** Roll panels (gallery_roll, gallery_roll_offer) and Settings leave large empty Soot areas. A felt inset (`ui_felt_*`) or divider under the die would give those panels something to sit on.
