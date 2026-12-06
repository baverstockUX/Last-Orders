# Critic A verdict: item icons, polish wave 1, round 1

Critic A, judging as the art director against the art bible (sections 3, 4, 7, 8 and Appendix A) and technical fit. Date: 2026-12-06.

Scope: 64 icons at 24 x 24 (32 relics, 18 perks, 5 consumables, 4 spells, 5 weapons) and the 32 relic HUD icons at 16 x 16, so 96 files. Judged from the in-game `after_*` shots at 1x and 1080p, the contact sheets, and the source PNGs zoomed with nearest neighbour. The maker's notes and patches were not read. Pixel coordinates below are (x, y) from the top-left, counted from 0.

## 1. Overall

**7.3 overall (mean of the six kinds, weighted by file count). Does not ship at 8.0.**

No criterion falls below 6, but no kind reaches 8. The automated palette check passes: all 96 files use only the master 32 and the 4.2 ramps, with at most one accent ramp per file, and alpha is strictly 0 or 255. Two palette rules still fail. Section 7 caps HUD icons at 8 colours, and 9 of the 32 HUD files go over it. Principle 2 and 4.3 reserve the gilded trio (Gold F5, Spark F6 and Candle N8 together) for d20 moments, and 18 of the 24 px icons use it, 13 of them with no crit connection.

Most of the fixes are cheap: recolouring single pixels, putting Ink on the canvas border, and merging colours. Five icons need a redraw. If all of the "must fix" items below are done, I expect every kind to reach 8.0 or better.

## 2. Scores

Criterion 9 (animation) does not apply: these are still images. Each overall is the mean of the other nine.

| Kind (files) | 1 Palette | 2 Silhouette | 3 Tech fit | 4 Outline | 5 Clean | 6 Light/form | 7 Value | 8 Set | 10 World | Overall |
|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| Relics 24 px (32) | 7 | 7 | 8 | 8 | 7 | 7 | 7 | 8 | 8 | **7.4** |
| Perks 24 px (18) | 8 | 7 | 8 | 7 | 7 | 7 | 7 | 8 | 8 | **7.4** |
| Consumables 24 px (5) | 7 | 7 | 8 | 8 | 8 | 8 | 7 | 8 | 8 | **7.7** |
| Spells 24 px (4) | 7 | 7 | 7 | 7 | 7 | 7 | 7 | 7 | 7 | **7.0** |
| Weapons 24 px (5) | 7 | 8 | 8 | 8 | 8 | 8 | 7 | 7 | 7 | **7.6** |
| HUD relics 16 px (32) | 6 | 6 | 8 | 8 | 6 | 7 | 7 | 8 | 8 | **7.1** |
| **Lane (96)** | | | | | | | | | | **7.3** |

### Weakest individual icons

| Rank | Icon | Approx. overall | Why |
|:-|:-|:-:|:-|
| 1 | `relic-bent-copper-penny` (24 and 16) | 6.3 | Scattered F4 specks over the face are noise, not a design. The silhouette is a plain circle, so "bent" is never shown. At 1x it reads as a wooden buckler or a biscuit, and at 16 px it is almost the same icon as the twin-faced coin (both are brown discs with a vertical seam). |
| 2 | `relic-hals-lantern` (24 and 16) | 6.4 | Reads as a golden beehive, bell or pagoda, not a lantern, even though `cellar-lantern` beside it shows the right grammar. It is also the brightest icon in the set and uses the gilded trio at (8,9), (9,9) and (8,10). |
| 3 | `relic-drowned-hymnal` (24 and 16) | 6.6 | Drawn as a teal cube with a sandy top, so it reads as a crate or a box of sponge, not a book. The idea (teal, a gold note, drips) is good; the silhouette is wrong. 9 colours at 16 px. |
| 4 | `relic-the-loaded-die` (16 especially) | 6.6 | In the HUD it is practically the same glyph as the gold d20 Luck tokens directly above the relic strip (see `after_hud_relics_strip_crop_1080.png`). The central face carries a column of Ink dots in place of a numeral. It uses the H ramp on a die. |
| 5 | `perk-fates-favour` | 6.7 | A gold scroll on rollers with a dangling cord. Nothing about it says "advantage on saving throws". |
| 6 | `perk-graceful-recovery` | 6.8 | A bandaged, cracked white cube that reads as a sugar cube or a slice of cake at 1x. The cracked-die idea matches the fumble semantic in 4.3, but the colours are wrong for it (fumble is Pewter and Ash). |
| 7 | `perk-arcane-echo` and `spell-blink` | 6.8 | Two purple vortex rings that look alike. Blink also has 3 floating A3 pixels with no outline and is cropped on column 0. |
| 8 | `spell-firebolt` | 6.9 | Ember red F3 appears on the head's leading edge at (13,4), (14,5) and (13,6) and is sprinkled through the tail, and the core is Candle N8. The section 7 VFX row says "Spark core, Flame body, round head (no red rim: it is the player's)", and 4.3 says player-owned effects carry no red. |
| 9 | `relic-ember-vow` (24 and 16) | 7.0 | Reads as a lit cigar or a firecracker. 11 colours at 16 px. The flame tip is cropped at (17,0). |
| 10 | `perk-last-stand` | 7.0 | A strong idea, but the art is cropped at both ends: the pommel (10..13, 0) is F6 and the stone base (7..16, 23) is N4, with no Ink outline on either. |
| 11 | `weapon-shortsword` | 7.1 | Gold F5/F6 guard and pommel. Section 5.2 describes the borrowed Shortsword as "plain steel with a cloth-wrapped grip", and the approved Newcomer attack strips contain no gold, so the shop icon and the sword in hand do not match. |
| 12 | `relic-silver-tongue-lozenge` | 7.1 | Reads as a cut diamond with a generic sparkle. Nothing says "sweet", "tongue" or "Charm". |
| 13 | `relic-weighted-die` (16) | 7.1 | Collapses to a grey blob at 16 px: the "1" and the lead weight merge. 10 colours. |

## 3. First read at 1x, as a player

**Merchant** (`after_merchant_patched_preview_1x.png`). The icons are a clear step up from the text-only "before" cards. The boot, mana tonic, firepot and whetstone read straight away. The Blink scroll is a murky purple smudge on the Dark oak W2 card. The Silver Tongue Lozenge reads as "a gem", and the Wine-Stained Kerchief as "a bloodied envelope", which is close enough.

**Treasure** (`after_treasure_offers_patched_preview_1x.png`). The lozenge and Frost Nova both read cleanly on the dark card. Frost Nova is one of the best icons in the set.

**Level-up** (`after_levelup_perk_patched_preview_1x.png`). The Soot roundel is a good stage for the icons. Deflection (sword plus returning arrow) is busy but readable. Silver Tongue reads as a mouth, and Shrug It Off as a buckler.

**HUD** (`after_hud_relics_1x.png`). At game size the strip of nine relics is legible. The eye goes first to the three orange icons in gold frames (Heart of the Hearth, the Loaded Die, Hal's Lantern), which form one saturated cluster. The Loaded Die repeats the gold d20 Luck tokens a few pixels above it, and on first read I took it for a fourth Luck token. The bent penny reads as a small shield.

## 4. What works

- **Technical hygiene is excellent.** All 96 files are on palette, with binary alpha. Every file is exactly 24 x 24 or 16 x 16 and RGBA 8-bit. Imports are lossless (compress mode 0) with no mipmaps, and the project's default texture filter is nearest. Names follow 8.4's `icon_relic-name_WxH` pattern.
- **One hand, one set.** The Ink outline weight, the amount of the canvas each icon fills, the hue-shifted ramps and the chunky 2 px clusters are consistent across all five kinds. The set sits comfortably beside the approved Newcomer and Cellar Grunt.
- **Strong reads:**
  - Relics: `tavern-tankard`, `cellar-lantern`, `scholars-spectacles`, `choir-tuning-fork` (the C6 vibration lines are a lovely touch), `gnawed-crown` (the bite reads), `debtors-golden-chain`, `leaky-coin-purse` (coins dribbling out), `snake-eyes-charm`, `dicers-glove`, `rattling-cup`, `receipt-in-full`.
  - Perks: `eagle-eye`, `lucky-charm`, `iron-constitution`, `hearty-meal`, `light-feet`, `quick-study`, `light-fingers`, `brutal-critical`.
  - Weapons: all five have distinct silhouettes and a shared south-west to north-east orientation.
  - Consumables and spells: `healing-draught`, `mana-tonic`, `frost-nova`.
- **Semantics done right:**
  - `perk-deflection` gives the arrow an Ember red rim, which is exactly the 4.3 enemy-projectile code.
  - `cask-of-healing-ale` uses a Lichen "+" and `receipt-in-full` a Lichen tick.
  - `deep-reserves` and `mana-tonic` sit in the Damp/Frost mana family, and Blink and Arcane Echo in the Arcane ramp.
  - `ward` uses the Honey and Straw hexagon from the section 7 VFX row, and Frost Nova the Ice, Frost and Damp crystals.
  - `lucky-charm` is the horseshoe that section 7 assigns to Luck.
- **World fit and Tales.** The Gnawed Crown (Rat King), the Debtor's Chain and Collector's Ledger (Debt Collector), the Choir Fork and Drowned Hymnal (Act 2), Ysolde's die in Velvet with Gold marks (as section 7 specifies for her Fortune die), the Croupier's card and Wendel's cask all hint at characters and places. Nothing resembles existing IP, and there is no text or watermark.

## 5. Fixes, ranked by how much each raises the score

### Must fix to reach 8

1. **Remove the gilded trio from non-crit icons** (raises criterion 1 by about 1 point for relics, weapons, consumables and HUD). Principle 2 and 4.3 reserve F5, F6 and N8 together for d20 moments. In most icons the trio comes from a single Candle glint on gold, so recolour that glint to Straw W6, or to Spark F6 where the object is a flame:
   - `relic-chipped-whetstone`: the gold sparkle at (17..21, 3..5) is a miniature crit starburst. Delete it and show the chip instead: a 2 x 2 Ink notch in the top edge at about (9..10, 4..5).
   - `relic-drowned-hymnal` (12,20); `relic-edrics-signet` (8,4) and (8,13), 16 px (5,8); `relic-gnawed-crown` (10,11); `relic-hals-lantern` (8,9), (9,9) and (8,10), 16 px (5,7); `relic-twin-faced-coin` (5,5), 16 px (3,3): N8 to W6 in each case.
   - `relic-steady-grip` (19,2) and (18,3) N8 to N7 on the blade; (2,18) N8 to W6 on the pommel.
   - `relic-scholars-spectacles` (5,11), (16,11), (4,12) and (15,12), 16 px (2,9): lens glints N8 to Ice C6. Glass, not gold, is what catches the light here.
   - `perk-deflection` (6,11) N8 to W6; `consumable-firepot` (15,2) N8 to F6; `weapon-oak-staff` (16,5) N8 to F6.
   - Crit items may keep the trio: `perk-brutal-critical`, `perk-eagle-eye`, `relic-gamblers-thumb-ring`, `relic-ember-vow` and `relic-the-loaded-die`. Ask the bible owner to record that exception in 4.3 ("icons of crit-range or crit-damage items"), so the next critic does not fail them.
2. **Repair cropped outlines** (raises criterion 4 for perks and spells, and criterion 3 for spells). Wherever fill touches the canvas border, the 1 px Ink outline from 8.2 is missing:
   - `perk-last-stand`: shorten the grip by 1 px and lift the stone base by 1 px, then put Ink on row 0 above the pommel (10..13) and on row 23 under the stone (7..16).
   - `spell-blink`: shift all of the art right by 1 px (the bounding box ends at x 21, so there is room) to close the outline on column 0, rows 9..12. Delete the floating A3 motes at (2,3), (20,4) and (21,20).
   - `spell-ward`: the N8 at (10..12, 0) has no outline. Trim the top point by 1 px and put Ink on row 0.
   - Single pixels to recolour to Ink N1, or to move inside by 1 px: `relic-bottomless-flask` (10,0) and (11,0); `relic-the-loaded-die` (11,0); `relic-ysoldes-shaved-die` (11,0); `relic-ember-vow` (17,0); `consumable-firepot` (17,0); `weapon-oak-staff` (1,23); `weapon-spear` (1,23).
3. **Make the Loaded Die stop reading as a Luck token** (criteria 2 and 7, relics and HUD). The preferred fix is outside this lane: section 7 says Luck tokens are "up to 3 small horseshoes", but the HUD draws gold d20s (see the out-of-lane notes). Within this lane, make the icon unmistakably a tampered die:
   - Change the face material to Bone (N6, N7, N8, the swing-die material in section 7).
   - Replace the dotted column at about (10..12, 7..17) with "20" in Soot, using 3 x 5 digits.
   - Add a 2 x 2 Ash and Ink lead plug on the lower-right facet.
   - At 16 px, keep the Bone hex and the plug, and drop the numeral.

   This also removes the H ramp from a die. The palette lock in 4.2 puts the d20 on the master palette.
4. **Redraw the bent copper penny, 24 and 16** (criteria 2, 5 and 6, relics and HUD).
   - Use a clean copper coin with ramps in order: W2 shadow, W3 body, W4 light, and F4 only as a single rim highlight.
   - Remove all scattered F4 specks.
   - Show the bend in the silhouette, not with a stripe: draw two halves meeting at a crease, the left half lit (W4) facing up and the right half turned away (W2/W3), with a 1 px Ink notch at the top and bottom of the crease. That breaks the circle and stops the collision with `twin-faced-coin`.
5. **Redraw Hal's Lantern, 24 and 16.**
   - Reuse the grammar of `cellar-lantern`: a top ring, a cap, a glass box with a flame, and a base.
   - Draw the frame in brass (W4, W5, F5) with an H4/H5 flame. Keep it narrower than 14 px so it is a lantern, not a dome.
   - Set it apart from the cellar lantern with one trait, such as a hanging tag or a candle stub in the glass, and drop N8 (fix 1).
6. **Redraw the Drowned Hymnal, 24 and 16.**
   - Draw an upright closed book in 3/4 view: spine on the left, cover facing the viewer.
   - Teal cover in T3 and T4 with a T5 top edge, and the page block in W5/W6 on the right edge.
   - Keep the Gold note on the cover and the two C6 drips under the bottom edge.
   - Remove the tan top face. Cut the 16 px version to 8 colours.
7. **Bring the HUD icons under the 8-colour cap** (raises HUD criterion 1 from 6 to 8). Section 7 allows at most 8 colours per 16 px icon:
   - `tavern-tankard` 12 (merge N2 into N3 and N4 into N5, and drop W1; this also removes most of its 18 single-pixel specks in the foam and staves).
   - `ember-vow` 11; `steady-grip` 10; `weighted-die` 10.
   - At 9 colours, one merge each: `dicers-glove`, `drowned-hymnal`, `hals-lantern`, `rattling-cup` and `receipt-in-full`.
8. **Fix the Firebolt semantics** (raises spells criterion 1).
   - Replace every F3 with F4, roughly 20 pixels in the head rim and the tail.
   - Turn the N8 core (13..16, 5..8) into F6, and the F6 ring round it into F5. Keep the F5 outer rim.

   The result has a Spark core, a Flame body and no red, as the VFX row requires.
9. **Make the shortsword match the borrowed sword in the Newcomer sprite.**
   - Recolour the guard and pommel from F5/F6 to N5, N6 and N7 steel.
   - Give the grip a cloth wrap: W2 and W3 with two W5 wrap stripes.

   This also removes its gilded trio.
10. **Give Fate's Favour and Graceful Recovery a readable idea** (perks criterion 2).
    - **Fate's Favour** shows advantage on saves: two overlapping Bone d20s (advantage means rolling twice) in front of a small round buckler (the save).
    - **Graceful Recovery**: keep the bandaged-die idea, but draw the die as the 4.3 fumble die: a hex in Pewter N6 and Ash N5 with an Ink crack across it and a Honey W5 bandage running diagonally across the crack. As a white cube with a tan band it reads as cake.
11. **Separate Arcane Echo from Blink.** Keep Blink as the portal. Redraw Arcane Echo as one A3 rune with a second copy offset 2 px down and to the right in A1/A2 behind it: the echo, as a picture.

### Nice to have

1. **Dark icons on Dark oak cards** (criterion 7). On the W2 merchant and treasure cards, much of the fill is within 1.5:1 luminance of the card: `ysoldes-shaved-die` 72%, `arcane-echo` 71%, `deep-reserves` 59%, `collectors-ledger` 53%, `warhammer` 49%, `iron-knuckles` 46%, `blink` 43%.
   - The better fix is a Soot N2 inset well behind each item icon on those cards, like the perk roundel (out of lane, see below).
   - The in-lane fix is to raise each top plane by one ramp step: the Ysolde facets to V4/V5, the ledger cover to W3/W4, the warhammer head top to N6/N7.
2. **Remove the generic unoutlined sparkles.** They add no meaning and break the Ink rule: `silver-tongue-lozenge` (17..21, 2..6), `shrug-it-off` (19..21, 1..3), `deep-reserves` (18..20, 1..3), and the strays in `heart-of-the-hearth` at (3,2) H6 and (20,3) H5. Keep the edge glint on `keen-edge`, where it means "sharp".
3. **Silver Tongue Lozenge as a sweet.** Keep the diamond tablet in Pewter and Bone, and add twisted W5/W6 wax-paper ends on both sides, as on a wrapped sweet. The W5 also gives it the Charm stat colour.
4. **Stat colour cues on the four "+2 on X checks" relics**, as 4.3 maps them: an F4 accent on `iron-knuckles` (Might), a C5 accent on `soft-soled-boots` (Finesse), A2 on the frame of `scholars-spectacles` (Wits), and W5 on the lozenge (Charm). This moves criterion 1 from "correct" towards "colour strengthens meaning".
5. **Croupier's Marked Card.** Redraw the centre suit as a clean 7 x 9 diamond, the Act 3 shape from section 3, in place of the irregular blob. Make the mark a 1 px Gold nick on the card edge in place of a red "+": in 4.3, a red cross means failure.
6. **Edric's Signet.** The bezel engraving at about (6..10, 3..8) reads as an "H". Make it an "E" or a simple crest.
7. **Pairs that look alike in the same shop or HUD:**
   - `merchants-ledger-page` and `receipt-in-full`: give the ledger page ruled columns and a coin stack.
   - `flagon-ale` and `tavern-tankard`: draw the flagon as a lidded pewter jug with a spout.
   - `gamblers-thumb-ring` and `edrics-signet`: fix 6 helps here.
8. **Ember Vow.** Give the scroll visible spiral end caps (an Ink curl at each end) so it reads as paper, not a cigar.
9. **Weighted Die at 16 px.** Redraw it rather than downsampling: a hex with an Ink outline, Bone faces in 3 tones, a 1 px Soot "1" in the centre, and a 2 x 2 Ash weight attached at the lower right.
10. **Healing Draught.** Add a small L3 "+" label on the flask so all three heal items share the 4.3 heal code with the cask. Keep the red liquid, which ties to the Blood HP bar.
11. **Frost Nova core.** The 4 x 4 N8 square at (10..13, 10..13) is the one hard-edged square in the set. Make it a C6 diamond with an N8 centre pixel, which matches "Ice core" in the VFX row.
12. **Key light.** The whole set is lit from the top left. 4.6 says top, slightly towards the camera, never from the side. Icons never flip, so I have not penalised this beyond criterion 6. Either relight to straight top or have the bible owner note that UI icons may use a top-left key.

### Out-of-lane notes for the lead

- **HUD Luck tokens.** The HUD draws Luck tokens as gold d20s, but section 7 specifies horseshoes. Switching to horseshoes would fix the Loaded Die collision at its root, would match `perk-lucky-charm`, and would protect Principle 2.
- **Icon wells on Dark oak cards.** A Soot inset behind each icon on the merchant and treasure cards would lift every dark icon (Nice to have 1).
- **Bible amendments.**
  - Section 7 defines only 16 x 16 icons. Add a row for the 24 x 24 offer and shop icons, for example: at most 12 colours, art within 22 x 22, so the 1 px Ink outline never touches the border.
  - Section 8.4's pattern has a variant field (the bible's example is `icon_relic-lucky-horseshoe_rare_16x16.png`), but these files omit it. I recommend amending 8.4 to make the variant optional for icons rather than renaming 96 files, because a rarity in a file name couples the art to balance data.
- **Text bug, not art.** On the treasure screen, the Frost Nova scroll reads "Replaces ." because the name of the spell being replaced is missing.

## Measurements used

- **Palette census.** Exact hex match against all 32 master colours and the 24 colours of the 4 accent ramps in 4.1 and 4.2, run on every file. Result: 0 off-palette pixels, at most 1 accent ramp per file. H appears in `cellar-lantern`, `hals-lantern`, `heart-of-the-hearth` and `the-loaded-die`; T in `drowned-hymnal`; V in `ysoldes-shaved-die`.
- **Gilded trio.** Files containing F5, F6 and N8 together: 18 at 24 px, 6 at 16 px.
- **Alpha.** 0 pixels with alpha other than 0 or 255.
- **Outline.** The share of edge pixels (opaque pixels next to transparency or the border) that are Ink N1. Every 16 px file scored 100%. The non-Ink edge pixels at 24 px are listed in fixes 2 and Nice to have 2.
- **Colour count at 16 px.** 9 of 32 files over 8.
- **Contrast.** The share of each icon's non-Ink fill within 1.5:1 relative luminance of the panel behind it. Dark oak W2 `#5C3324` was sampled from the merchant card, and Soot N2 `#1C1622` from the perk roundel.
- **Approved bar.** The Newcomer and Cellar Grunt idle frames, and the Newcomer shortsword attack strips (no F5 or F6 used).
