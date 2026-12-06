# Critic B, round 2: UI kit and the screens built on it

Critic B (a player seeing the game fresh: readability at 1x, appeal, consistency with the shipped tavern and title art), scored against the art bible's Appendix A. Judged only what is on disk on 2026-12-06. I read no maker notes, census reports or earlier verdicts. My own measurements are in /tmp/critic_ui_B/.

## 1. Overall

**Lane overall: 7.6. Does not ship at 8.0.**

| Group | Overall | Ships alone? |
|:-|:-|:-|
| Kit pieces (assets/art/ui/frames, assets/art/ui/widgets) | **8.1** | Yes: no criterion below 7.5, palette check passed |
| The kit as the player sees it on real screens | **7.1** | No |
| Whole lane (criterion by criterion mean of the two groups) | **7.6** | No |

The kit art is good enough to ship. The screens hold it back, mostly for reasons outside the kit PNGs: the code-drawn chest, campfire and shop-counter scenes, ribbon stitching that runs through header text, one unreadable locked-row style, and three different hint and title treatments.

## 2. Scores

Criterion 9 (animation) is not scored: these are still pieces. Each overall is the mean of the nine scores shown.

| Asset group | 1 Palette | 2 Read | 3 Tech fit | 4 Line | 5 Clean | 6 Light/material | 7 Value | 8 Consistency | 10 World fit | Overall |
|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|
| **Kit pieces** (77 PNGs) | 8.5 | 8.5 | 8.0 | 8.0 | 8.0 | 7.5 | 8.0 | 8.5 | 8.0 | **8.1** |
|   Panels (oak, inset, tag) | 8.5 | 8.5 | 8.0 | 8.5 | 8.0 | 8.0 | 8.0 | 8.5 | 8.0 | 8.2 |
|   Buttons (plain, primary, danger, disabled) | 8.0 | 9.0 | 8.5 | 8.5 | 8.5 | 7.5 | 8.0 | 8.5 | 7.5 | 8.2 |
|   Rarity cards (13) | 9.0 | 9.0 | 8.5 | 8.0 | 8.0 | 7.5 | 8.0 | 8.5 | 8.5 | 8.3 |
|   Parchment (normal, burnt, small) | 8.5 | 8.5 | 8.0 | 8.0 | 7.0 | 7.5 | 8.5 | 8.5 | 8.5 | 8.1 |
|   Ribbons (Blood, Hearthlight) | 7.5 | 7.0 | 6.5 | 8.0 | 8.0 | 7.5 | 8.0 | 8.0 | 8.0 | 7.6 |
|   Felts (velvet, moss) | 8.5 | 8.0 | 8.0 | 8.0 | 7.5 | 7.0 | 8.0 | 8.0 | 8.5 | 7.9 |
|   Widgets (check, radio, switch, knob, slider, scroll, tabs, bars, divider, focus ring) | 8.5 | 8.0 | 8.0 | 8.0 | 8.0 | 7.5 | 7.5 | 8.5 | 7.5 | 7.9 |
| **Kit on real screens** (wave2, native640, phone, kit/round2 screens) | 7.5 | 7.0 | 7.0 | 6.5 | 7.5 | 6.5 | 8.0 | 6.5 | 7.5 | **7.1** |
|   of which, screens with the code-drawn scenes left out | 7.5 | 7.0 | 7.0 | 8.0 | 7.5 | 7.5 | 8.0 | 7.5 | 8.0 | 7.6 |
|   of which, code-drawn scenes only (chest, campfire, shop counter, results backdrop) | 7.0 | 7.0 | 6.5 | 4.5 | 6.5 | 5.0 | 7.0 | 4.5 | 6.0 | 6.0 (fails: two criteria below 6) |
| **Whole lane** | 8.0 | 7.8 | 7.5 | 7.3 | 7.8 | 7.0 | 8.0 | 7.5 | 7.8 | **7.6** |

Automated checks I ran on all 77 kit PNGs (frames and widgets, _source and _wip skipped):

- Palette: 100% of opaque pixels are in the master 32 or a permitted ramp, and no file uses more than one accent ramp (H on wood and brass, V on the velvet felt only). **Passed.**
- Alpha: every file is binary (0 or 255). **Passed.**
- Format and naming: all RGBA PNGs with no embedded profiles, imported with mipmaps off and nearest filtering. Names follow 8.4. Only drift: a `widgets/` folder that section 8.5 does not list.
- Gold trio (principle 2): no kit file puts Gold F5, Spark F6 and Candle N8 together. The primary hover state gets close (F5, H6 and N8; see the nice-to-haves).
- Isolated pixels: the felts are 2 px nap marks (5 singles on velvet, 1 on moss, all acceptable). The burnt parchment has 43 single char pixels along its top rim. Buttons, cards and studs have the deliberate 2 x 2 four-tone studs and diagonal ornament pixels, which are fine.

Text contrast on screen (WCAG, measured from the 1920 shots):

- Locked forge rows: Ash `#6A5E6E` on oak `#5C3324` is **1.76:1**. This fails.
- Everything else I sampled is 4.4:1 or better. Examples: Pip's line 4.42, uncommon names in Frost on oak 4.63, "Locked" on the disabled button 4.54, header text on the Hearthlight ribbon 4.93.

## 3. First read at 1x, as a player

The tavern still looks like the game's best screen, and the overlays sit on it politely. The checklist, Tobin's quote on parchment and the Ember counter are small, warm and framed in the same oak and brass as the room. The keyboard strip along the bottom is quiet and readable, which is what the owner asked for.

Level-up is the moment the kit sells itself. A stitched banner, three cards whose frames tell you the rarity before you read a word (plain iron, notched frost, gilded with gems), and an orange focus ring that is obvious at 1x. Pause, results and Pip's counter on parchment feel like a ledger. The red Abandon plank and the gold Resume and "Back to the tavern" planks tell you what each button does before you read it.

Three things break the spell:

1. **The Treasure, Hearth and Merchant scenes look like a different, rougher game.** The chest is flat rectangles with no outline. The hearth's bedroll is three boxes. The merchant is a flat red trapezoid in front of rows of single-colour bottle rectangles. Straight after the tavern's dense, lit pixel art, these read as placeholders.
2. **The banner stitching runs through the words.** On "LEVEL 2", "SPOILS" and "THE NIGHT IS OVER", the dashed stitch line cuts the letters at 1x and at 3x.
3. **Small seams add up.** On the Forge, locked rows ("Weapon Rack", "Hearth Kettle") are nearly invisible. Some screens repeat the bottom hint strip in bracket text inside the panel ("[Enter] choose  [Esc] not yet"). Titles come in four styles. Spending Luck is a red danger plank on the check panel but plain oak at Ysolde's table.

On the phone shots (844 x 390, shown at 1280 x 720) everything stays legible. Card text and the merchant grid hold up, and the close medallion is a comfortable target.

## 4. What works

- **The rarity frames are the best pieces in the kit.** Each colour has a shape behind it, exactly as sections 7 and 4.3 ask: square studs on iron (common), notched corners on frost steel (uncommon), gem bosses on gold (rare), horned spikes with a red inner line (boss), leaf knots with a plus (boon), and thorn crosses on red (curse). They read in silhouette at 56 px and at the card sizes used on screen. The lit variants add a Candle outline without breaking the shape.
- **The buttons follow the bible.** Chamfered planks, a lit top row and shaded bottom rows, 2 x 2 brass studs, a Candle outline on hover, and a 1 px shift on press (in `ui_btn_pressed_96x24.png` row 1 turns Ink and the face moves down). The plain, primary and danger families are separated by value as well as hue, so they survive colour-blind viewing.
- **The oak panel matches the tavern's woodwork:** grain in W2 to W5, brass L-brackets with stud centres, a Soot fill and a 2 px Ink inner line. Over the tavern (gallery_kit_focus.png) it looks like furniture from the same room.
- **The parchment has story in it.** The tankard ring stain in the top-right corner of `ui_panel-parchment_normal_96x96.png` (around 85..90, 6..10) is the kind of detail that scores criterion 10. The burnt variant for the run results is a good mood choice.
- **The palette is disciplined:** 100% on-palette, at most one ramp per file, Hearthlight kept to UI wood and brass, Velvet kept to Ysolde's felt.
- **Value hierarchy on screens is right.** The eye lands on the focused card or the primary button first. Panels stay darker than the gameplay layer, and the parchment pages are the brightest element only when they are the whole point of the screen.
- **The check panel's d20 matches the bible's d20.** It is drawn on the game grid (3 x 3 blocks uniform at 1920), with Bone tones and a fixed-pitch Ink outline.

## 5. Fixes, ranked by how much each raises the score

### Must fix to reach 8.0

1. **Replace the code-drawn scene art on Treasure, Hearth and Merchant (and the results backdrop) with drawn pixel art that obeys sections 4.6 and 8.2.**
   - Files: `src/run/economy/chest_view.gd`, `campfire_view.gd`, `shop_counter_view.gd`, `node_backdrop.gd`. Evidence: treasure_locked.png, treasure_loot.png, hearth.png, merchant.png, and their native640 twins.
   - These need a 1 px Ink outer outline on every object (chest, lid, plinth, padlock, bedroll, stones, bottles, merchant figure, scales). They also need 3 tones plus a highlight per material from the top (lid top in W4, sides in W3 and W2, underside in W1), and a Candle or Spark glint on the padlock and coins.
   - Best route: generate each scene as a 1x sprite through the 8.6 pipeline, the way the tavern was made, and draw it as a texture.
   - Cheaper route: keep the code but add the outline pass and ramp shading, and replace the flat bottle rectangles with three or four reusable 5 x 9 bottle sprites that each have a 1 px Ink outline and a glint.
   - Also remove the large stepped disc behind the results parchment (results_death.png, about 330..1600 x 0..1080), or make it a proper candle-light pool.
   - This is the biggest single gain: on the screens group, criteria 4, 6 and 8 each rise by about 1.5.

2. **Stop the ribbon stitching from crossing header text.**
   - Files: `ui_ribbon_normal_96x32.png` and `ui_ribbon_hearth_96x32.png`, stitch rows at y = 6 and y = 21 (x 12 to 83). The slice margins are [20, 8, 20, 10].
   - At 1x (levelup_perk_1x.png, ribbon about x 245..395, y 27..52) the label runs from about 14 to 27 px down the ribbon, so the lower stitch at about 25 px cuts the bottom of every letter. At 1920 the upper stitch also clips the cap tops ("LEVEL 2", "THE NIGHT IS OVER" in gallery_kit_pages.png).
   - Fix: give the PanelRibbon and PanelRibbonHearth variations enough top and bottom content margin that the label's ink sits wholly between the stitch rows with 2 px of clearance, and size the header font to fit that band. Alternatively, move the stitch rows out to y = 4 and y = 23 and grow the ribbon by 4 px.
   - Raises criteria 2 and 3 on both groups.

3. **Make the locked forge rows legible.**
   - Evidence: tavern_forge.png, rows "Weapon Rack" and "Hearth Kettle". The text is Ash N5 on the normal oak plank, 1.76:1.
   - Fix: draw locked rows with the `btn_disabled` stylebox (N3 fill), as "Locked" already is on the Background picker (4.54:1). Use Pewter N6 text and keep the price column as "locked" in Pewter.
   - Raises criterion 2.

4. **Draw Ysolde's Fortune die on the game grid.**
   - Evidence: tavern_fortune.png, die at about 405..600 x 555..770. Its facet and outline edges step in 1-screen-pixel increments (only 78% of 3 x 3 blocks are uniform, against 100% for the felt behind it), so it shows a finer pixel than everything around it. The same velvet die in gallery_kit_cards.png is on the grid.
   - Fix: whatever scales the die in the Fortune panel (a Control scale, a tween, or a non-integer die_size) must leave it at 64 game px with an integer transform.
   - Also centre the die on the felt: it currently sits in the bottom third, with empty felt above.
   - Raises criterion 3.

5. **Use one hint language and one meaning per button colour.**
   - Remove the bracket hints inside panels, because the bottom keycap strip already says the same thing. Affected: "[Enter] choose  [Esc] not yet" (tavern_background.png), "[Enter] forge  [Esc] step back from the anvil" (tavern_forge.png), "[Esc] step away from the table" (tavern_fortune.png), "[Esc] leave the counter" (tavern_pip.png), "[Enter] tell this tale  [Esc] close the book" (tavern_tales.png), and "[Q] [E] change tab" (settings.png). If the flavour wording matters, put it in the strip using keycaps.
   - Make "Spend Luck" the same plank everywhere. It is `ButtonDanger` red in roll_fail_luck_offer.png but plain oak in tavern_fortune.png. Red should mean destruction (Abandon night) and failure, and here it sits right under a red "FAILURE". Use plain oak or primary for Spend Luck in both places.
   - Raises criteria 1 and 8.

6. **Hide or fully dim the pause menu behind the abandon confirm.**
   - Evidence: abandon.png. The half-covered "Abandon night" plank of the pause menu shows under the dialog's bottom edge (about y 660..710), so the player sees two "Abandon night" labels, one cut in half.
   - Fix: hide the pause list while the confirm is open, or modulate it to 40% and move the dialog so it covers the list.

7. **Clean the burnt parchment rim.**
   - File: `ui_panel-parchment_burnt_96x96.png`. It has 43 single H2 pixels along the char edge, for example (60,3), (65,3), (72,3), (89,3), (33,4), (36,4), (49,4), (80,5), (90,5).
   - Fix: merge each into a 2 px char notch joined to the rim, or delete it. The 9-slice repeats the top edge across the full results page width, so these singles repeat as a dotted fringe.

Fixes 1 to 5 together lift the screens group to about 7.9 and the lane to about 8.0. Fixes 6 and 7 add the margin.

### Nice to have

8. **One title treatment.** Today a screen gets one of four:
   - a ribbon (level-up, spoils)
   - orange text inside an oak panel (forge, fortune, tales, background)
   - Straw text floating above the panel (merchant, hearth, treasure, settings, controls)
   - ink text on parchment (pause, results, Pip)

   Pick ribbon or in-panel. Set titles of four words or fewer in the blackletter face the title logo already uses (assets/fonts/new_rocker). Section 7 asks for Jacquard 12 for titles and monogram for body text, and right now every label is the engine's default sans. The sans is consistent with the shipped title subtitle, so I have not marked it down hard, but it is the main pixel-against-vector seam on every screen.

9. **Keep gold for the dice.** The primary plank's body is Gold F5 (1,567 of its pixels), and the hover state pairs H5 and H6 with a Candle outline, which reads as the natural-20 trio from arm's length. A Hearthlight H4 body (pressed state H3) would keep the call to action warm and leave F5 and F6 special, as principle 2 intends.

10. **Use felt to say whose table it is.** Ordinary checks (roll_pass.png, roll_fail_luck_offer.png) sit on Velvet felt, which section 2 gives to Ysolde's table. Put checks on `felt_moss` and keep velvet for the Fortune Roll.

11. **Modifier tags.** "+2 Finesse" is Lichen green with no icon. Section 7 asks for the stat icon (feather) on each tag. Section 4.3 gives Finesse Frost C5, and Lichen means heal or success. Also, "FAILURE" is set in Flame F4 (`#E0602F`), whereas 4.3 gives failure Ember red F3.

12. **Ledger of Tales on parchment.** tavern_tales.png calls itself the Ledger but uses an oak panel with iron cards. Section 7 makes the Ledger a parchment page in ink. Use PanelParchment with the burnt rim and ink labels.

13. **Rebind grid.** rebind.png has 30 identical studded oak planks. Use `panel-tag` or `panel-inset` cells for the bindings, and keep oak planks for the three actions at the bottom.

14. **Studs lit from above.** On every button, the 2 x 2 brass stud puts Spark at its top-left pixel (for example `ui_btn_normal_96x24.png` (3,3)). Section 4.6 rules out side light. Put F6 on both top pixels and H3 on both bottom pixels. The oak panel's corner brackets have the same issue, and their bottom-right bracket is not a true mirror of the top-left one (compare rows 56 to 63 at x 53 to 62 with rows 0 to 10 at x 0 to 10).

15. **Settings and forge clipping.**
    - In screen_settings_display_focus.png the top "Fullscreen" plank is cut by the scroll area with no frame to explain it. Put the list in a PanelInset or snap scrolling to whole rows.
    - In tavern_forge.png, "100 Embers" and "110 Embers" run over the right-hand studs, and the "Honing Kit" plank is cut at the panel's lower edge.

16. **Felt nap.** The 2 px marks on both felts point both ways, so at 3x the table reads as static. Make all the marks horizontal (or all on one diagonal) and the felt reads as cloth.

17. **The close medallion is round** (modal_close_button.gd), while section 3 makes UI rectangles with chamfers and dice the only hexagons. It is well drawn and reads well, so this is low priority. A chamfered 16 x 16 brass plate with the Candle X would match the kit's shape family.

### Observation for the technical artist (not scored)

project.godot sets `window/stretch/scale_mode.web="fractional"`. In a browser window that is not an exact multiple of 640 x 360, every kit pixel will draw at uneven widths. This matters for the playtest build the owner is sending to friends. Integer scaling with letterboxing on web keeps the kit as crisp as the 1920 shots.
