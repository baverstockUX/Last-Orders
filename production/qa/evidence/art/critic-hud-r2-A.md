# Critic A (art director): combat HUD and combat text, round 2 (wave 2)

Standard: art bible sections 3, 4, 7, 8 and Appendix A; GDD `design/gdd/hud-and-menus.md` (rules 1 to 4, Edge Cases, Acceptance Criteria 3, 7, 14).
Evidence judged: every PNG in `production/qa/evidence/ui/hud/wave2/` (harness states 01 to 15, contact sheet 20, real runs 30 to 35). Kit pieces `assets/art/ui/frames/ui_bar-*` were censused directly; the code-drawn sprites were censused at 1x from the 640 x 360 window shots and from the x5 contact sheet. Scratch work in `/tmp/critic_hud_A/`.

## 1. Overall

**7.4 / 10. Does not ship at 8.0.**

Two criteria fall below 6, which fails the ship rule on its own: animation of the crit starburst (5.0) and value hierarchy of the boss HUD (5.5). Palette check: **passed** (every HUD art pixel is on the master 32 plus the Hearthlight ramp, which section 4.2 allows for UI; alpha is 0 or 255 throughout).

The lane is close. The bars, horseshoes, studs and save card are well made and on palette. What holds it back is the combat text (the crit burst, LEVEL UP borrowing the crit symbol, text colliding with other text) and where the boss HUD sits. The first five fixes below should bring it to about 8.0.

## 2. Scores

Criterion 9 is scored only where frames are visible (the crit starburst and popups). Overall = mean of the scored criteria.

| Asset group | 1 Palette | 2 Read | 3 Grid | 4 Line | 5 Clean | 6 Light | 7 Value | 8 Style | 9 Anim | 10 World | Overall |
|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|
| A. Player bars: HP, mana, chip, low-health states (`ui_bar-*`, `hud_art.gd`, `stat_bar.gd`) | 7.0 | 6.0 | 8.5 | 7.5 | 8.5 | 7.0 | 6.5 | 8.0 | n/a | 7.5 | **7.4** |
| B. XP ring badge (`xp_ring.gd`) | 8.0 | 7.0 | 8.0 | 7.0 | 8.0 | 7.5 | 8.0 | 7.0 | n/a | 7.5 | **7.6** |
| C. Luck horseshoes and boss phase studs (`luck_token.gd`, `HudArt.stud`) | 8.5 | 7.5 | 8.5 | 8.0 | 8.0 | 7.5 | 7.0 | 8.0 | n/a | 8.0 | **7.9** |
| D. Boss bar, name plate and phase pips in place | 7.0 | 6.5 | 7.5 | 8.0 | 8.0 | 7.5 | **5.5** | 8.0 | n/a | 7.5 | **7.3** |
| E. Combat text: crit popup and starburst, LEVEL UP, save card, damage numbers (`roll_popup.gd`, `popup_stack.gd`, on-screen numbers) | 6.5 | 6.0 | 7.0 | 6.5 | 6.5 | 7.0 | 6.5 | 6.5 | **5.0** | 8.0 | **6.6** |
| F. Room and boss banner (kit ribbon as used by the HUD) | 8.0 | 6.5 | 8.0 | 8.0 | 7.0 | 8.0 | 7.5 | 6.5 | n/a | 8.0 | **7.5** |
| G. Settings variants: 125% and 150% UI, 150% text, Reduce motion, Reduce flashing, colour-blind, 640 x 360 window | 7.5 | 6.5 | 8.5 | 7.0 | 8.0 | 7.5 | 7.0 | 7.5 | n/a | 7.5 | **7.4** |
| **Lane** | | | | | | | | | | | **7.4** |

Measurements behind the scores (WCAG relative luminance):

| Pair | Ratio | Rule |
|:-|:-|:-|
| HP fill Blood F2 against its backing Wine F1 | **1.46:1** | GDD rule 1: bar fills at least 3:1 against their backing |
| HP top line Ember red F3 against Wine F1 | 2.42:1 | same |
| Boss fill F3 against Wine F1 | **2.42:1** | same |
| Mana C4 against Deep C1 | 3.72:1 | passes |
| Colour-blind HP Flame F4 against Char W1 | 4.23:1 | passes |
| FAILED text (nudged to Flame F4) on Soot N2 | 4.96:1 | passes 4.5:1 |
| SAVED text Lichen L3 on Soot N2 | 7.22:1 | passes |
| XP fill W5 against its track N3 | 6.39:1 | passes |
| Unlit phase stud / empty horseshoe (Dusk N4) against the Act 1 wall | about 1.5:1 | reads as "empty", but only just visible |

## 3. First read at 1x as a player

At 1080p the HUD looks crafted and belongs to the tavern: brass-capped oak bars top left, a brass level medallion, silver horseshoes, an ember and a coin top right, framed relics underneath. The corners stay quiet, as the GDD asks.

When something happens, the eye goes in this order: the large Spark yellow "NAT 20! CRIT" and "LEVEL UP" stacked on the left, then the red ribbon in the middle, and only then the HP bar. Combat text is the loudest thing on screen, louder than the room banner. It is also hard to tell a crit from a level-up at a glance, because both use the same yellow starburst. The starburst itself reads as a bullet point beside the word, not as a burst on the enemy.

At 20/110 HP I had to look twice to see how much red was left. The Blood fill and the Wine backing are almost the same value, so I read the Honey chip and the cracked heart before the fill.

In the boss fight (31) the oak name plate and the phase studs sit at the hero's waist height on the arena floor. The hero runs into and behind them. The bar runs along the floor line under the hero's feet, with the key hints directly below, so the bottom 50 px of the screen is crowded.

In the real-run save shot (33), a second grey line "d20 18 + 0 vs DC 8 SAV..." slides under the save card and is cut off by it.

## 4. What works

- **Kit bars cut, not stretched.** `HudArt.compose` keeps the brass caps and tiles the middle, so the wood and fill rows keep 1x pixels at 120 px wide. UI scale snaps to whole pixel sizes: I measured 4 screen px per art pixel at 125% and 5 at 150%, with no mixels anywhere.
- **Palette and alpha.** The four bar pieces use N1, F1 to F3, F5, F6, W1, W4, C1, C3 to C5, H2 to H4 and nothing else. Their corners are chamfered (clear corner pixels), with Ink outside, a Tan lip and a Char base, which is section 7's panel recipe at bar scale. Every generated sprite (ring, shoes, studs, burst, cross) is on palette with binary alpha.
- **Horseshoes and studs are good pixel art.** The 13 x 12 shoe has its open end up, Ink nail holes, a Candle glint and Ash shading on the far arm, and the empty slot is a Dusk ghost of the same shape. The 7 x 7 stud is exactly section 7's "Gold F5 with a Spark pixel" and has an H3 shadow.
- **The XP ring reworks the bible's "2 px Honey line"** into a brass medallion. The Honey and Straw fill against the dark track is 6.4:1, and the rim moves from Spark through Gold to Hearth-3, which is a good hue shift.
- **Save card.** It is a chamfered oak tag with a Tan top and Oak left highlight, a Dark oak right edge and a Char base, plus a 16 px Bone d20 glyph. It writes the full GDD formula ("SAVE 6 + Wits 2 = 8 vs 12: FAILED") and backs each verdict with a glyph (2 px Ember red cross, Lichen tick).
- **Stacking works at 100%, 125% and 150% UI.** Crit, save and LEVEL UP never overlap one another. Reduce motion, Instant rolls and colour-blind states all keep the words and glyphs.
- **The low-health cues** (cracked heart, hotter fill step and Honey chip) read without relying on colour. The colour-blind HP swap to Flame over Char passes 3:1.
- **The 640 x 360 window fits everything** with no clipping.

## 5. Fixes, ranked by how much each raises the score

### Must fix to reach 8.0

1. **Crit starburst: draw real frames (E9 5.0 to 7.5, E5 to 7.5, E3 to 8; this clears the sub-6 criterion).**
   `src/ui/hud/roll_popup.gd` `burst_image()` (about lines 222 to 258) rasterises a polygon into a 24 px canvas over `BURST_FRAMES = 4` at 40 ms, then holds the last frame as a static icon.
   - The final frame is only 16 x 16. Frames 2 and 3 differ by four pixels, so there are really three frames.
   - The diagonal rays are 1 px wide, 2 px stubs joined to the body only at a corner, with an Ink halo (frame 3, rows 2 to 4, columns 2 to 4 and the mirrored corners). At 1x they read as specks.
   - Bible section 7 asks for "48 x 48, 1 full-silhouette Candle flash on the target, then 7 at 40 ms". The target flash is already there (13: the grunt goes pale).

   Change: hand-draw `assets/art/vfx/vfx_hit-spark_crit_strip07.png` (7 frames of 48 x 48, master palette, at most 4 colours plus Candle) and play it once on the target.
   - Frames 0 to 1: a Candle core with 4 orthogonal rays.
   - Frames 2 to 3: all 8 rays, the diagonals 2 px wide in 1, 2, 1 steps.
   - Frames 4 to 6: the rays break away from the core and shrink to Gold F5 dots, then nothing.

   Keep a separate hand-drawn still `icon_crit-star_16x16.png` (2 px diagonals) as the glyph beside "NAT 20! CRIT", and stop holding an animation frame as the icon.

2. **Boss HUD out of the floor band (D7 5.5 to 8.0; this clears the sub-6 criterion).**
   `src/ui/hud/hud.gd` (boss box layout, about lines 477 to 490) and `HudLayout.boss_box()` put the plate at about y 306 to 325 and the bar at about y 328 to 337 (640 px grid). That is the band where the hero and the boss fight, and in 31 the hero overlaps the studs and stands beside the plate. The GDD puts the name at y 330 and the bar at y 344, below the floor line.

   Change: keep the whole boss box below the floor line (y 331 and down).
   - Put the 300 px bar at y 344 to 352.
   - Put the name plate on the same row, left of the bar, or set the name in Micro inside a 12 px oak tag that overlaps the bar's top edge.
   - Hang the phase studs on the bar's right brass cap, where they read as part of the bar.

   In boss rooms, move the key-hint strip to the two bottom corners or hide it after the first 10 s. If the floor tiles cannot spare the room, move the boss box to the top centre under "Act 1, row 8" (the Wave label is hidden in boss rooms anyway).

3. **HP and boss fill contrast to 3:1 (A2 6.0 to 7.5, A7 6.5 to 7.5, D2 6.5 to 7.5).**
   The fill and backing measure 1.46:1 for HP and 2.42:1 for the boss bar, against the GDD's 3:1. At low HP the remaining health is the hardest thing on the HUD to read.

   Change in `ui_bar-frame_hp_24x10.png`: replace the F1 backing in rows 3 to 7, columns 3 to 20 with Ink N1, and keep a 1 px Wine F1 row at row 3 as the shadow lip.

   Change in `ui_bar-fill_hp_24x10.png`: make the body Ember red F3, the top row Flame F4 and the bottom row Blood F2. F3 against N1 is 3.19:1. Remove the boss look's extra `+1` ramp step in `HudArt.bar_fill` so the boss bar uses the same fill.

   This moves away from section 7's "Blood F2 over Wine F1". Please update that line to "Ember red F3 over Ink N1 with a Wine lip" so the bible and the GDD agree.

4. **Combat text that collides (E2 6.0 to 8.0, G2 6.5 to 7.5).**
   - **Save card over the banner.** In `09_text150_crit_save_1.png` the save card covers the bottom left of the "Wave 1 / 3" ribbon and cuts off "Wave". In `src/ui/hud/popup_stack.gd` `place()`, pass the live banner rect as an obstacle: if the column would enter it, shift the column to the side of the banner nearest the player, or hold new popups until the banner has gone. This also covers GDD Acceptance Criterion 3.
   - **Duplicate world save line.** `src/gameplay/rooms/hazards/room_hazard.gd:105` writes its own "d20 %d ... vs DC %d" label, which runs under the HUD save card (33) in a second wording. Remove it, since the save card is the single readout the GDD specifies.
   - **Damage numbers.** In 31 two "12"s sit about 4 px apart and read as one smeared number. In `src/gameplay/combat/combat_fx.gd` `_draw_text()` (lines 236 to 257), stagger numbers that land on the same target within 0.3 s (alternate x by 8 px, lift each by 10 px). Also fade the number as one layer: the fill is currently faded at alpha over its own opaque-ish Ink outline, so it goes grey (about #6A6070 over the pale boss) before it vanishes.

5. **LEVEL UP needs its own symbol and colour (E1 6.5 to 8.0, E7 6.5 to 7.0).**
   Section 4.3 gives the 8-ray starburst, Spark and Gold to the critical hit only. `roll_popup.gd` line 99 gives `&"level"` the same burst, and the text is also Spark, so in 03 and 06 "NAT 20! CRIT" and "LEVEL UP" look like two crits.

   Change: give level up a 16 x 16 up-chevron, or a small copy of the XP ring's lit frame, in Honey W5 and Straw W6 (the XP colours), with Straw text. Drop its size from Heading + 2 to Heading 18.

   While here, bring the crit down from Heading + 6 (24 px) to the GDD's Heading 18 for crit numbers. The two-line stack currently covers the fight above the player for up to 1.2 s.

### Smaller must fixes (each about +0.1 to +0.2 in its group)

6. **The ribbon's lower stitch runs through the banner text (F2 6.5 to 8.0).**
   In `05_banner_0.png` and `15_native640_crit_save_0.png`, the H3 dash row at y 153 (18 px below the ribbon top at y 135) crosses "Room cleared" and "Wave 1 / 3" at their x-height. Either set banner text at Heading 18 so it fits between the stitch rows at y 138 and 153, or add 6 px to the ribbon body so both stitch rows clear the caps and descenders. Also remove the F1 three-pixel weave dashes (for example at x 274 to 276 on y 142 and 156) from the band behind the text, where they read as specks.

7. **Use a Candle flash, not a Flame and Gold ramp shift (A1 7.0 to 7.5, D1 7.0 to 7.5).**
   Bible 4.1 makes Candle N8 the hit flash. `HudArt.bar_fill(..., bright)` instead steps the Ember ramp, so a hit or a phase change turns the bar Flame with a Gold top (04_boss_0, contact sheet row 4). Those are the crit and Embers colours, and in colour-blind mode the step clamps to Spark. Use a 1-frame Candle fill (or a Candle 1 px inner line) for the hit flash and the phase flash, and keep the ramp step only for the low-health beat. The phase flash is set in `hud.gd` `_on_boss_phase()`.

8. **Make the Reduce-flashing outline follow the chamfer (A4 7.5 to 8.0, G4 7.0 to 8.0).**
   `stat_bar.gd` lines 139 to 142 draw a square Ember red box 1 px outside the bar (10_reduced_low_0), so it looks like a debug rectangle around a chamfered frame. Leave out the four corner pixels and step it with the frame, or draw the outline one pixel further out with cut corners to match the kit's chamfer.

9. **Make the tick the same weight as the cross (E4 6.5 to 7.0).**
   The SAVED tick is a 1 px Lichen line (33), but the FAILED cross is 2 px with an Ink outline. Draw the tick 2 px wide with the same Ink outline so success and failure carry equal weight, as 4.3 expects.

### Nice to have

- **Typography (E8 and F8 +1 each, project wide).** HUD numbers, popups, banners and damage numbers all use the engine fallback sans (`combat_fx.gd` `bold_font()` uses `ThemeDB.fallback_font`). Section 7 specifies monogram for numbers in UI, Jacquard 12 for titles of 4 words or fewer (room banners, boss names), and custom 5 x 7 bitmap numerals for damage numbers. A 5 x 7 face already exists in `src/gameplay/combat/pixel_font.gd` but the numbers do not use it. This is beyond the HUD lane, but it is the single largest gap between the HUD and the bible.
- **XP ring curve.** The outer outline steps 6, 3, 1, 1, 1, 1, 3, 6 (rows 32 to 38 of the ring in `15_native640_crit_save_0.png`, ring at x 2 to 25). The missing 2-run makes the 45 degree shoulders look octagonal. Hand-place the outline rows as 6, 3, 2, 1, 1, 2, 3, 6 rather than thresholding by distance in `xp_ring.gd`.
- **Light direction.** The ring, studs and shoes are lit from the top left (Spark or Candle upper left, shadow lower right). The d20 on the save card is lit from the top right (Candle on its right). Pick one direction for the whole HUD; section 4.6 says top.
- **Bar caps.** In `ui_bar-frame_*_24x10.png`, columns 21 to 22 copy the left cap (F6 H4, F5 H4, H3 H2) rather than mirror it, so both ends are lit from the left. Mirror the right cap to H4 F6, H4 F5, H2 H3.
- **Slim mana bar.** `HudArt.bar_rows()` keeps rows 0, 3, 4, 6, 7 and 9, which drops the Tan lip (row 1) and the Char base (row 8). Mana then looks like a flat strip next to the framed HP bar. Keep rows 0, 1, 3, 5, 8 and 9 instead (a 4-row fill is enough).
- **d20 glyph orphan.** There is a lone Pewter N6 pixel outside the die's Ink outline at (20, 214) in `15_native640_crit_save_0.png` (the save card die's top right, second row). Clear it.
- **Boss name shown twice.** On the boss intro (04_boss_0) the ribbon and the plate both say "The Cellar Warden". Hide the plate's name until the ribbon has left.
- **Chip colour.** The chip uses the XP fill (Honey). Bone N7 with a Candle top row would keep it pale while freeing Honey to mean XP alone.
- **Unlit phase stud.** The Dusk and Umbra socket measures about 1.5:1 against the wall. Give it an Ash N5 top-left arc so a spent phase still reads.
- **Background under the left cluster.** In Act 1 rooms (01, 30) a background prop pokes out between the mana droplet and the bar at about (17 to 26, 24 to 33) on the 640 grid and reads as a stray stroke. A 1 px Soot backing behind the left cluster, or moving the prop, would fix it.
- **GDD conformance note (not scored).** Rule 3's weapon, spell and item slots (20 x 20 at y 44, with the hatched spell slot when mana is short) are not in the run HUD in any shot. Producer and ux-designer should decide whether they were cut or are still to come.

## Projection

With fixes 1 to 5:
- A rises to about 8.0.
- D to about 8.0.
- E to about 7.9 to 8.1.
- G to about 7.8.

The lane would land at about 8.0 with no criterion below 6. Fixes 6 to 9 give margin above the line.
