# Critic A verdict: UI kit, polish wave 1, round 1

Critic: A (art director lens: art bible sections 3, 4, 7, 8 and Appendix A; technical fit)
Date: 2026-12-06
Judged: 70 source PNGs in `assets/art/ui/frames/` (55) and `assets/art/ui/widgets/` (15); 32 screenshots in `production/qa/evidence/ui/kit/`; compared with the approved tavern layers and `assets/art/backgrounds/title/far.png`. Maker notes and other critics' files were not read.

## 1. Overall

**Lane overall: 7.4. Does not ship** (ship rule: 8.0 or better, no criterion below 6).

- Palette check: **passed**. Every one of the 70 source files is on the master 32 plus at most one accent ramp (Hearthlight for brass, Velvet only in `ui_felt_velvet_64x64.png`). Alpha is binary (0 or 255) in all 70. Naming follows 8.4 throughout.
- The kit art on its own (rows 1 to 9 below) averages **7.7**. Two groups ship as they stand: the oak panel family (8.0) and the focus ring (8.2).
- What sinks the lane is row 10: on the screens a player sees most (level-up, spoils, training, the combat HUD, the tavern HUD, the results page), the kit is not there. Those screens draw their own flat, off-palette, rounded or anti-aliased UI in code. That row scores 5.2, and four of its criteria are below 6.

## 2. Scores

Criterion 9 (animation) does not apply: none of these assets are animated. Overall = mean of the nine criteria that apply.

| Asset group | 1 Palette | 2 Silhouette | 3 Grid/tech | 4 Outline | 5 Clean | 6 Light/material | 7 Value in context | 8 Set consistency | 10 World fit | Overall |
|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| Oak panel, inset, tag (`ui_panel-oak_normal_64x64`, `ui_panel-inset_normal_32x32`, `ui_panel-tag_normal_16x16`) | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | **8.0** |
| Parchment page and tooltip (`ui_panel-parchment_normal_64x64`, `ui_panel-parchment_small_24x24`) | 8 | 7 | 8 | 6 | 7 | 6 | 8 | 7 | 8 | **7.2** |
| Buttons, tabs, menu hover (10 `ui_btn*`, 4 `ui_tab_*`, `ui_menu-hover`) | 8 | 8 | 8 | 8 | 8 | 7 | 7 | 8 | 8 | **7.8** |
| Card frames with rarity trim (13 `ui_card-*`) | 8 | 7 | 8 | 7 | 7 | 7 | 6 | 8 | 9 | **7.4** |
| Bars, slider, scroll (`ui_bar-*`, `ui_slider-*`, `ui_scroll-*`) | 9 | 8 | 7 | 8 | 8 | 8 | 7 | 8 | 7 | **7.8** |
| Header ribbon and dividers (`ui_ribbon_normal_96x32`, `ui_divider_h/v`) | 8 | 8 | 8 | 8 | 8 | 7 | 8 | 8 | 7 | **7.8** |
| Widgets: check, radio, switch, knob, arrow (15 files in `widgets/`) | 8 | 7 | 8 | 7 | 7 | 7 | 8 | 8 | 7 | **7.4** |
| Focus ring (`ui_focus-ring_normal_24x24`) | 9 | 9 | 8 | 8 | 8 | 8 | 9 | 8 | 7 | **8.2** |
| Felts (`ui_felt_velvet_64x64`, `ui_felt_moss_64x64`) | 8 | 7 | 7 | 8 | 6 | 7 | 7 | 7 | 8 | **7.2** |
| In-game adoption (the real screens in `autoplay_*` and `node_*`) | 5 | 7 | 4 | 5 | 6 | 4 | 6 | 4 | 6 | **5.2** |
| **Lane** | | | | | | | | | | **7.4** |

## 3. First read at 1x as a player

The title is the best first impression. The oak-and-brass menu sits in the corner of the rainy street, warm against cold as section 2 asks, and the gold focus ring on "New night" is the first thing the eye finds after the logo. Settings, pause, the controls list, the abandon dialogue and the event page all feel like one crafted object: oak frames with brass brackets, a parchment page with oak buttons pinned to it, and a ring that tells me where I am.

Then the run starts and the look splits in two. The combat HUD is thin flat bars with an Ink box, and a smooth anti-aliased XP ring that is visibly finer than the 3x pixel grid. Level-up, Spoils and Training cards are flat rectangles: off-palette mustard or maroon headers, sub-pixel circles round the icons, rarity told by border colour alone. The Spoils screen also has a title overlapping its body text ("Silver Tongue Lozenge" over "+2 on Charm checks"). The card frames I saw in the gallery, with their gem, horn, leaf and thorn corners, never appear. In the tavern, the quest list, the "[E]" prompt and the Embers counter are rounded translucent boxes with hairline borders. Ysolde's die sits in a flat rounded purple rectangle instead of the velvet felt, and the results page ends on a flat red rounded button under a soft, gradient-painted page. Each of these screens looks like a different, plainer game from the gallery.

## 4. What works

- **Palette discipline is exemplary in source.** 70 of 70 files on palette, ramps in order, hue-shifted: brass runs H3, F5, H5, F6; oak runs W1 to W5; HP fill is Blood over Wine exactly as section 7 specifies, mana Damp, XP Honey.
- **The oak panel is the kit's best piece.** A 4px grained oak rim (W5 top light, W1 underside), a 2px Ink inner line, a Soot field, and L-shaped brass brackets with 3x3 studs and a Spark pixel at each corner. It reads at 1x over the tavern, the cellar and the night street, and it matches the wood language of the shipped tavern layers. It goes past the bible's 24x24 brief, and the extra detail earns its place.
- **Button states are unambiguous.** Hover gets a Candle outline, pressed drops 1px (two Ink rows at the top, studs moved down a row), disabled goes to Umbra with Ash studs. Plain, Primary and Danger read as three families at a glance. Label contrast is 7:1 to 9:1 on every family.
- **The rarity trims are strong shape language.** Common has square iron plates, Uncommon notched steel, Rare gilded discs with an amethyst gem (exactly the bible's "ornate corners with a gem"), Boss horns, Boon leaf knobs with a white "+" (the heal glyph), and Curse thorns with "x" crosses (the failure glyph). Under simulated deuteranopia, protanopia and tritanopia, every tier except Boss stays distinguishable by shape and value. That is criterion 10 work.
- **The focus ring works on every surface.** Ink, Spark, Gold, Ink: the two Ink lines carry it even on Straw parchment, where the gold alone would be only 1.4:1. Gold on Soot is 8.5:1. The gallery shows it on oak, parchment, hearth light and card frames.
- **Technical fit is clean.** On every kit screen the game pixels land on exact 3-screen-pixel runs, so the 9-slices are drawn at integer scale. Margins (12 for panels, 16 for cards, 6 for buttons) hold every corner ornament, and edges tile instead of stretching.

## 5. Fixes, ranked by score gain

### Must fix to reach 8

1. **Put the kit on the real screens (row 10: 5.2 to about 7.8, lane about +0.26).** This is the single biggest gap. In each case the kit piece already exists.
   - Level-up, Spoils and Training cards (`src/run/progression/level_up_panel.gd`): replace the code-drawn card with `UiKit.card_style(rarity, lit)`, using rare, boss and common for relics and perks, and disabled for unaffordable. Remove the off-palette header fills (#885820 and #621B1A cover about 75% of each card) and the `draw_circle` icon discs. If a header band is wanted, make it a 1x texture in the card's trim colour. Replace the code ribbon behind "LEVEL 2" and "SPOILS" with `ui_ribbon_normal_96x32` (it currently has no gold rods or stitching, and it covers the HUD's "LV" text).
   - Combat and map HUD bars (`src/ui/hud/stat_bar.gd`): draw HP, mana and XP with `ui_bar-frame_*` and `ui_bar-fill_*` as 9-slices. Drop the `lightened(0.35)` and `darkened(0.3)` highlight lines: they are off palette, and the fill texture already carries F3 over F2 over F1.
   - XP ring (`src/ui/hud/xp_ring.gd`): it uses anti-aliased `draw_arc` and `draw_circle` at screen resolution, which is mixed pixel sizes (8.1). Bake it as a 1x ring strip (for example 8 fill steps at 20x20) or use the XP bar.
   - Tavern HUD quest panel (`src/meta/tavern/tavern_hud.gd:192`), the "[E]" prompt (`src/meta/tavern/interaction_prompt.gd:43`) and the Embers counter: use `ui_panel-tag_normal_16x16` or `ui_panel-inset_normal_32x32`. No rounded corners, no translucency.
   - Ledger of Tales card (`src/meta/tavern/panels/tale_panel.gd:94`): use `ui_panel-parchment_small_24x24` or `ui_card-common_*`. The current near-white border is off palette.
   - Fortune well (`src/meta/tavern/panels/fortune_panel.gd:48`): use `ui_felt_velvet_64x64`, the piece made for Ysolde's table, in place of the V1 StyleBoxFlat with radius 3.
   - Results page (`src/run/results/run_results.gd:68`): "Back to the tavern" should be `btn-primary` or `btn-danger`, not a flat F2 box with radius 2. The burnt page itself is gradient-painted (193 colours, soft shading in the corners), which breaks 4.6 rule 5. Build it from `ui_panel-parchment_normal_64x64` with a burnt-edge variant drawn at 1x.
   - Hearth options (`src/run/economy/node_ui_kit.gd`): Rest, Upgrade and Luck are flat tiles. Use `ui_card-*` or a wide `btn`.

2. **Boss card frame value (cards: 7.4 to about 8.0).** `ui_card-boss_normal_56x56.png` and `_lit`: the trim is N4 over N3 over N2, which is 1.2:1 to 1.7:1 against the Soot panel. The most important tier is the hardest to see, and it goes almost black in every colour-blind simulation. Re-ramp the bars to N6 Pewter for the top light (row 3 and the mirrored column 3), N4 Dusk for the body (rows 4 and 5), and N3 for the underside (row 6). Add a 1px F3 Ember red pinstripe inside the Ink line. N6 against Soot is 5.5:1.
   Also remove the 1px Ink hairline spikes at (0,0), (0,1), (1,1), (1,2), (1,3) and their mirrors at (55,0), (55,1), (54,1), (54,2), (54,3), (1,52), (1,53), (0,54), (1,54), (0,55), (54,52), (54,53), (54,54), (55,54), (55,55). At 1x they read as stray lines, not horns. If horns are wanted, make each a 2px-wide cluster.
   Curse card (`ui_card-curse_normal_56x56.png`): do the same for the thorn hairlines at (0,0), (1,1), (1,2), (7,0), (7,1), (0,7), (1,7) and the mirrors. The F4 "x" lattice at (8,8) to (10,10) reads as noise at 1x: make it a single 3x3 F3 cross per corner.

3. **Parchment texture and torn edge (parchment: 7.2 to about 8.0).** In `ui_panel-parchment_normal_64x64.png` the 40x40 centre tile (x 12 to 51, y 12 to 51) is 100% flat W6. On the event page and the pause page that becomes up to 600x320 game pixels of flat Straw, which reads as a vector fill next to the clustered tavern art.
   - Add 6 to 10 W5 fibre clusters (2 to 3px long, horizontal) and one faint 3x2 Honey stain to the centre tile, keeping coverage under 4%.
   - Replace the single H6 specks at (6,4), (4,5), (9,7) and (8,8) with 2px clusters or remove them.
   - The torn edge is a 1px jitter with lone Ink nubs above the line (row 0 at x 3, 8, 52, 55, 60; column 0 at y 3, 8, 11). It reads as stitching. Rebuild it as the bible's 2px tear: segments 3 to 6px long stepping between depth 0, 1 and 2, with a W4 Tan under-lip and no lone Ink pixels.
   - Apply the same edge to `ui_panel-parchment_small_24x24.png`.

4. **Hover outline keeps the Ink edge (buttons: 7.8 to about 8.1).** In all six hover files (`ui_btn_hover`, `ui_btn-primary_hover`, `ui_btn-danger_hover`) the Candle ring replaces the Ink outline. On Primary hover, Candle sits directly against H6 (about 1.05:1), and on any parchment page Candle against Straw is 1.25:1, so the button edge dissolves. Keep N1 on the outer ring and move Candle to the inner ring: row 1, column 1, and the matching right and bottom inner pixels, replacing the current W5, H6 or F4 highlight. This matches 8.2: Ink outer, then the highlight.
   While in these files, give Primary and Danger a material read. They are flat F5 and F2 slabs with no grain. Add 3 to 6px horizontal brushing dashes, H4 on Primary and F1 on Danger, as the plain button does with W1.

5. **Radio ring redraw (widgets: 7.4 to about 8.0).** `ui_radio_off_14x14.png`, `ui_radio_on_14x14.png` and both disabled variants: the gold band is 1px at the sides and 2px at the diagonals, the inner Ink circle steps unevenly, and the F6 highlight is scattered at (3,3), (5,2) and (2,5). At 1x the "Pick 1" and "Pick 2" radios read as cogs. Redraw as a 12px circle centred in 14x14, with outline runs of 4, 2, 1, 1 per octant, a uniform 1px F5 band with a 2px F6 arc at the top left only, and a clean 6px Soot well.

6. **Felt nap (felts: 7.2 to about 7.9).** `ui_felt_velvet_64x64.png` and `ui_felt_moss_64x64.png` carry a regular lattice of single-pixel V3 and V1 (or L2 and L1) dots every 8px: 149 isolated pixels per file, which reads as polka dots, not felt. Replace them with irregular 2px nap clusters at about 3% coverage, with no regular period inside the 40px centre. Then wire the velvet into the fortune screen (fix 1).

Together, fixes 1 to 6 bring the lane to about 8.0. The nice-to-haves below give the margin.

### Nice to have

- **Chamfer.** Section 3 calls for UI rectangles with chamfered corners. The oak panel, buttons and cards cut only one corner pixel, which is invisible at 1x. Cut 2px (an Ink diagonal of 2) on the outer corners of `ui_panel-oak`, `ui_panel-inset` and the 10 button files.
- **Uncommon is Frost in the bible.** `ui_card-uncommon_*` uses Damp C4 as the body. Move the body to C5 Frost with a C6 highlight and C4 underside.
- **Common is plain iron.** `ui_card-common_*` has F5 and F6 rivet pixels at (3,3), (47,3), (3,47) and (47,47). Make them N7 Bone over N5 so the tier carries no gold.
- **XP spec.** Section 7 asks for a 2px Honey line. The kit ships a 10px framed bar. Either add a `ui_bar-xp_line_24x2` variant or update the bible.
- **Bible drift to record** (no asset change needed): panel source size 64x64 with 12px margins (bible says 24x24 with 8px), the new `ui/widgets/` folder (missing from 8.5), and the Boon, Curse and Boss card tiers (missing from section 7's rarity list).
- **Divider consistency.** The event page uses a centre diamond, the pause page a plain line and the results page a centre dot. Use `ui_divider_h_48x7` everywhere, or add one centre-ornament variant to the kit.
- **Switch glyphs.** The thumb's "II" grip sits next to the track's "I" and "O" marks, so at 1x the on switch reads "I II". Make the grip two 1px H3 dots, or drop the track marks and let gold versus grey carry the state.

### Outside this lane (seen while judging, not scored)

- **Typography.** `assets/ui/theme.tres` sets no default font, so every screen renders Godot's default sans. Section 7 calls for monogram for body text and Jacquard 12 for short titles. That is a section 7 miss on every screen; route it to the UI lead.
- **Layout.** In `autoplay_007_levelup_boss_relic.png` the card title "Silver Tongue Lozenge" wraps over its body text. In `autoplay_011` and `autoplay_019` the header ribbon covers the HUD's "LV" readout.
