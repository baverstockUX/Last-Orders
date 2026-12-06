# UI kit and screens on the kit, round 2: critic A (art director)

Judged against the art bible sections 3, 4, 7 and 8 and the Appendix A rubric, with the shipped tavern, title and Act 1 art as the bar. Evidence used: `assets/art/ui/frames/` and `assets/art/ui/widgets/` (76 PNGs, `_source` skipped), `production/qa/evidence/ui/kit/round2/*.png`, `production/qa/evidence/ui/screens/wave2/*.png`, `wave2/native640/*.png`, `wave2/padbot/*.png` and the phone shots. My own measurements and crops are in `/tmp/critic_ui_A/`. Criterion 9 is not scored: these are still assets (runtime motion is not judged here).

## 1. Verdict

**Overall for the lane: 7.7. Does not ship at 8.0.**

- **Kit pieces (source art): 8.4. Ships on its own.** Palette check passed: 76 of 76 files, 103,084 opaque pixels, 0 off-palette, alpha strictly 0 or 255, at most one accent ramp per file, no file combines the gilded trio (Gold F5, Spark F6, Candle N8), every name matches 8.4 and every size field matches the canvas.
- **The kit as the player sees it on real screens: 7.0. Does not ship.** No criterion is below 6, but two sit exactly on the floor (technical fit and set consistency). The kit art is sound; what drags the screens down is typography, semantic colour drift, mixed pixel sizes from non-kit elements drawn at screen resolution, and a handful of layout glitches.

## 2. Scores

| Group | 1 Palette | 2 Readability | 3 Scale, grid, tech | 4 Line | 5 Cleanliness | 6 Light, material | 7 Value in context | 8 Set consistency | 10 World fit | Overall |
|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| Kit pieces (frames + widgets) | 9 | 8.5 | 8.5 | 8.5 | 8 | 8.5 | 8 | 8.5 | 8.5 | **8.4** |
| Kit on real screens (wave2, native640, phone, round2 screens) | 6.5 | 7.5 | 6 | 7 | 7.5 | 8 | 7 | 6 | 7.5 | **7.0** |
| **Whole lane** (mean of the two) | | | | | | | | | | **7.7** |

Kit pieces by family (overall only, same rubric):

| Family | Overall | Note |
|:-|:-:|:-|
| Buttons (plain, primary, danger, disabled; 4 states) | 8.7 | Bible states exactly: Candle hover outline, pressed shifts down 1 px and loses a bevel row, 2-step chamfer, brass rivets |
| Rarity and choice cards (7 types, normal and lit) | 8.6 | Common square Pewter, Uncommon notched Frost, Rare gilded with gem: exactly section 7, double-coded by shape |
| Oak, inset and tag panels | 8.5 | Ink, oak, Honey top-left highlight, Soot fill, brass corner brackets, chamfers |
| Parchment (normal, burnt, small) | 8.4 | Torn 2 px edge, Honey and Tan flecks, tankard-ring stain; burnt variant has 43 single-pixel Tan specks |
| Felt (moss, velvet) | 8.3 | Clean 2 px nap flecks, oak and brass frame |
| Widgets (check, radio, switch, knob, slider, scroll, tabs, arrow) | 8.3 | Clear on/off/disabled at 1x; switch glyphs "I" and "o" give a non-colour cue |
| Ribbons, dividers, knot | 8.0 | Fine art, but the ribbon's stitch spacing does not fit the title text it carries (fix 6) |
| Bars (HP, mana, XP) | 8.2 | Blood over Wine, Damp, Honey; brass end caps |
| Focus ring | 7.6 | Clean, but Hearthlight orange vanishes against Gold rare frames and orange primaries (fix 7) |

## 3. First read at 1x as a player

At 640 x 360 (native640 contact sheet) and at 3x, the screens read as one tavern-made set: dark oak boards with brass corners for "doing", parchment for "reading", Gold for "the thing to press". On every screen my eye lands on the primary Gold button or the focused card first, which is correct. The level-up and spoils cards are the best moment: three rarity frames side by side are distinguishable by shape alone. The results ledger with dotted leaders and the Pip's Counter parchment feel like the game.

What breaks the spell, in order of how soon I notice it: the text. Every label, title and number is set in what appears to be the engine's built-in fallback sans (there is no project body font anywhere under `assets/`), so the crisp, chunky 3x pixel frames carry smooth, thin, generic type; it reads like an unthemed tool UI dropped into a pixel game. Next, the LEVEL and SPOILS ribbons run their stitch lines through the title letters. Then the d20 in the dice well, drawn with 1-screen-pixel facet lines beside 3-pixel kit art, and the rounded, anti-aliased keycaps in the hint strip. On the phone shots everything still reads, but the body text at near-native size is a soft grey smudge where a pixel font would be sharp.

## 4. What works

- **Discipline in the source art is the best in the project.** Census above: zero off-palette pixels, binary alpha, exact canvases, names all to 8.4. Ramps are in order and hue-shift correctly (Char and Hearthlight shadows, Straw and Spark highlights).
- **Section 7 rarity language is implemented exactly** in `ui_card-common_*`, `ui_card-uncommon_*` (notched inner corners, Ice top edge, Candle glints) and `ui_card-rare_*` (ornate Gold bosses with an Arcane gem), and Boon (Lichen leaves), Curse (Ember thorns) and Boss (Pewter with Gold claws and an Ember inner line) extend it in the same grammar.
- **Button states are by the book.** `ui_btn_hover_96x24.png` adds a full Candle inner outline (Interactable, 4.3); `ui_btn_pressed_96x24.png` moves the rivets from row 3 to row 4, puts Ink on the top lip and drops the base from 3 rows to 2. Primary Gold with Ink text measures 8.5:1; plain Candle on Dark oak 9.2:1; Candle on Blood 8.8:1.
- **Consistent top key light and a single construction rule**: Ink outer line, 2-step chamfer, lit top-left rail, dark bottom base, brass at the corners. Oak, brass, parchment, pewter, frost-steel and felt are clearly different materials in 3 or 4 tones each.
- **Story in the details**: the tankard ring on the parchment, the swallow-tail ribbons with brass rods, the felt dice well, the Velvet Fortune die with Gold numerals (as 7 specifies for Ysolde), leader dots on the night's results.
- **Text colours on screens are on palette and well contrasted**: Soot or Char on Straw for parchment, Candle on oak, Ink on Gold. Success and failure carry pixel-drawn tick and cross glyphs with Ink outlines, as 4.3 asks.

## 5. Fixes, ranked by how much each raises the score

### Must fix to reach 8 (screens group from 7.0 to about 8.2; lane to about 8.3)

1. **Typography (screens criteria 3, 8, 10; about +0.4).** Section 7 names monogram (body, numbers) and Jacquard 12 (titles of 4 words or fewer, 12 or 24 px), stored with licences in `assets/art/ui/fonts/`, which does not exist; the UI falls back to the engine sans, and the title uses New Rocker. Exact change: add `assets/art/ui/fonts/` with monogram and Jacquard 12 plus their licence files; set monogram as the theme default font at an integer multiple of its native size that matches the 3x art grid (3x at 1920 x 1080, so its pixels are the same size as the frames' pixels); set ribbon labels, panel titles ("The Ledger of Tales", "Brenna's Forge", "Ysolde's Fortune Roll", "Settings", "Paused", "The night ends") in Jacquard 12 at 24 px art size. If monogram fails the phone legibility test, use the bible's named fallback Pixelify Sans and record the decision in section 7. A smooth font may only stay if section 7 is amended first; the engine fallback is not a choice, it is an absence of one.
2. **Semantic colour pass (screens criterion 1; about +0.25).**
   - Roll panel modifier tag "+2 Finesse" (`wave2/roll_pass.png`, `roll_fail_luck_offer.png`, tag at about 850,510 to 1065,565) is Lichen L3 and has no icon. Section 7: "small oak tags beside the die, each with its stat icon and a signed value". Change to the 16 px feather icon plus "+2" in Frost C5 (Finesse, 4.3); Might Flame F4 with fist, Wits Arcane A2 with eye (A2 on Soot is too dark: use A3 text with the A2 icon), Charm Honey W5 with tankard. Lichen stays reserved for heal and success.
   - "FAILURE" (about 835,740 to 1170,810) is Flame F4 (sampled 224,96,47). 4.3 says Failure is Ember red F3, but F3 on Soot is only 2.9:1, so set the word in Candle on a small F3 plaque (Candle on F3 is 5.3:1) or on `ui_ribbon_normal_96x32.png`, keeping the F3 cross glyph beside it. Mirror it for SUCCESS on a Lichen plaque with Soot text, so both outcomes are shaped alike.
   - Embers are Flame F4 in the Forge header ("185 Embers") but Hearthlight H5 in every Forge list price (`tavern_forge.png`, "15 Embers" at about 735,330). Make all Embers prices F4 with the ember icon, as the HUD does.
   - "Spend Luck (2 left)" uses the danger button in the roll panel but the plain oak button in Ysolde's Fortune Roll. Spending Luck is not destructive: use plain (or primary) in both; keep danger for Abandon only.
3. **Rarity frames are being used as generic cards (screens criteria 1 and 8; about +0.2).** Hearth choices (`hearth.png`), Training stats (`levelup_training.png`) and the Ledger of Tales (`tavern_tales.png`) all sit in the Common Pewter frame, so the player is told "common" where nothing is common. Add a neutral kit card, `ui_card-oak_normal_56x56.png` and `ui_card-oak_lit_56x56.png` (Dark oak W2 frame with W4 top rail, brass corner studs as on `ui_panel-oak_normal_64x64.png`, Straw fill, Candle outline for lit), and use it for every non-loot choice; give the Tales a parchment look per section 7 ("the floor map is a page of Tobin's Ledger"). The reverse problem is on the Merchant: item tiles are all the same oak tile and rarity is carried only by the name's text colour (Frost "Dicer's Glove"), which is colour-only meaning. Frame each merchant tile, or at least its icon slot, in its rarity frame.
4. **Mixed pixel sizes on screens (screens criteria 3 and 4; about +0.2).**
   - The d20 in the roll panel and Fortune Roll is drawn at screen resolution: facet lines and the outline step in 1-screen-pixel runs beside 3-pixel kit art (crop `/tmp/critic_ui_A/die.png`), and the numeral is the sans font. Section 8.1 forbids mixed pixel sizes and section 7 asks for a 64 x 64 die with custom 5 x 7 bitmap numerals. Author the 64 x 64 Bone and Velvet dice as sprites shown at 3x, numerals from the bitmap set at 2x.
   - The key hint strip's keycaps (all screens, bottom centre) are rounded, anti-aliased, semi-transparent boxes. Draw a kit keycap, `ui_keycap_normal_12x12.png` (Ink outline, 2-step chamfer, Dusk N4 fill, Ash N5 top rail, 9-slice 4 px margins), and use it in the strip. Keep it subtle by modulate, not by a different shape language. The same keycap should replace the bracket text in "[E] Talk to Mara" (`tavern_prompt.png`) and the in-panel "[Enter] ... [Esc] ..." lines.
5. **Layout glitches on real screens (screens criteria 3, 5, 8; about +0.15).**
   - Settings, Display tab (`kit/round2/screen_settings_display_focus.png`): the Fullscreen option button is clipped through its top edge at about y 230 (no top outline, text against the cut). Scroll by whole rows or add a top inset so clipped rows hide under the frame rail.
   - Abandon dialog (`wave2/abandon.png`): the focus ring on "Keep playing" touches the dialog's bottom rail (about y 650 to 655, 0 px gap). Add at least 4 art px (12 screen px) of bottom padding.
   - Icon slots of two sizes in one row: on the Hearth, the Rest heart sits in a 20 art px slot (Ink from x 312 to 371) while Upgrade and Luck sit in 32 art px slots (x 774 to 869); on Spoils the Skip coin is in the small slot beside two large ones. Use one slot size per row.
6. **Ribbon title clashes with its own stitching (screens criterion 7, kit criterion 3; about +0.1).** In `ui_ribbon_normal_96x32.png` and `ui_ribbon_hearth_96x32.png` the stitch rows are y 6 and y 21, leaving 14 art px (42 screen px) clear; "LEVEL 3", "LEVEL 9" and "SPOILS" are about 48 screen px tall and sit low, so the lower stitch row runs through the letters (`levelup_training.png`, about 860,100 to 1060,150). Either move the stitches to rows 5 and 22 and make the band 2 px taller (canvas 96 x 34), or size and vertically centre the label inside rows 7 to 20. Jacquard 12 at 12 px art size fits that band exactly.
7. **Focus ring loses on Gold (kit criteria 2 and 7; small but it is the gamepad's only cue).** `ui_focus-ring_normal_24x24.png` is Ink, H6/H5, H3, Ink. On the focused Rare card (`levelup_perk.png`, 255,243 to 705,837) and on primary buttons it reads as a thicker gold frame. Change the outer orange row to Candle N8 (the Interactable colour in 4.3), keeping H3 inside, so the ring is a light line on every background including Gold.

### Nice to have

- Abandon over Pause: the dimmed pause parchment still shows a readable second "Abandon night" under the dialog. Dim to about 70% or hide the pause buttons while the confirm is open.
- Remove the in-panel bracket hints where the bottom keycap strip already says the same thing (Tales, Background, Forge, Fortune, Pip's Counter, Settings "[Q] [E] change tab").
- "> Brawler" (`tavern_background.png`): drop the text cursor; the focus ring already marks it, or use `ui_menu-hover_normal_12x12.png`.
- Forge locked rows ("Weapon Rack", "Hearth Kettle") use the normal oak button with dim text; use `ui_btn_disabled_96x24.png` as the Background panel does.
- "NEW" on the Tales is Blood F2, which reads as a warning; use a small Gold-on-oak tag.
- Run-screen status strip "HP 84/120 Gold 140 Luck 1 of 3" is words only; reuse the HUD heart, coin and horseshoe icons for consistency with section 7's HUD visuals.
- `ui_panel-parchment_burnt_96x96.png`: merge its 43 single-pixel Tan specks near the burnt edge into 2 px clusters. The tankard ring repeats at the top right of every parchment; keep it for Ledger pages only, or add a variant without it.
- Oak panel corner studs use Hearthlight H5 as the body; section 7 specifies Gold F5 with a Spark pixel. Trivial, but easy.
- Housekeeping against section 8: `assets/art/ui/widgets/` is not in the 8.5 folder list, and `ui_panel-oak_normal_64x64.png` differs from section 7's "24 x 24 source with 8 px margins". Update the bible to the kit as built, or move the files.
- Ending screen (`ending.png`): the "Enter Continue" hint sits on busy brick at low contrast; give it a Soot backing tag.
- Outside the kit, but on these screens and well below the bar: the Merchant shelf scene (flat single-colour bottles, a red trapezoid merchant), the Treasure chest (flat fills, no Ink outline or rim light) and the Hearth vignette (flat bedroll and fire ring). They sit inside kit frames next to the approved tavern art and make the frames look better than the pictures they hold. Route them to the environment art lane; they were not scored here.

## Notes

- Measured contrast (WCAG): F3 on Soot 2.9:1 (why fix 2 uses a plaque), F4 on Soot 5.0:1, L3 on Soot 7.2:1, C5 on Dark oak 4.6:1, Candle on Dark oak 9.2:1, Ink on Gold 8.5:1, Soot on Straw 11.9:1.
- Orphan scan: the single pixels in the kit are deliberate rivet glints, chamfer corners and gem highlights; only the burnt parchment specks are noise.
