# Critic B, combat HUD and combat text, round 2 (wave 2)

Critic B: a player seeing the game fresh. Judged only what is on disk in
`production/qa/evidence/ui/hud/wave2/` (all 33 shots and the contact sheet), the HUD source PNGs in
`assets/art/ui/frames/`, against `design/art/art-bible.md` sections 3, 4, 7, 8 and Appendix A.
Scratch crops and measurements: `/tmp/critic_hud_B/`.

## 1. Verdict

**Overall 7.1. Does not ship at 8.0.** Criteria below 6 in the combat text group (palette meaning,
readability, style) and in the whole-HUD group (value hierarchy). Palette check **passed**: 0
off-palette pixels in `ui_bar-*.png`, `ui_ribbon_normal_96x32.png` and every art row of
`20_hud_art_contact_sheet.png`; all sources have binary alpha (0 or 255).

The top corners are close to shippable and read well. What holds the lane back is the combat text
(damage numbers, roll callouts, LEVEL UP sharing the d20 treatment), the boss block sitting in the
play space, and the weak low-health bar read.

## 2. Scores

Lane overall is the mean of the six group overalls. Criterion 9 is n/a throughout: I judged stills
only (see the starburst note in section 5).

| Group | 1 Palette | 2 Read | 3 Tech | 4 Line | 5 Clean | 6 Light | 7 Value | 8 Style | 9 Anim | 10 World | Overall |
|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| A. Bars: HP, mana, boss (chip, low-health beat, colour-blind) | 8 | 6 | 8 | 7 | 8 | 7 | 6 | 8 | n/a | 6 | **7.1** |
| B. XP ring badge | 7 | 8 | 8 | 8 | 8 | 7 | 7 | 8 | n/a | 7 | **7.6** |
| C. Luck horseshoes and boss phase studs | 8 | 7 | 8 | 8 | 8 | 7 | 6 | 8 | n/a | 8 | **7.6** |
| D. Banner ribbon (wave, room cleared, boss title) | 8 | 8 | 8 | 8 | 6 | 8 | 6 | 8 | n/a | 8 | **7.6** |
| E. Combat text: save card, NAT 20 and LEVEL UP feed with starburst, damage numbers | 5 | 5 | 6 | 6 | 7 | 6 | 6 | 5 | n/a | 7 | **5.9** |
| F. Whole HUD in a fight: layout, UI and text scale, settings | 8 | 7 | 6 | 7 | 8 | 7 | 5 | 6 | n/a | 6 | **6.7** |
| **Lane** | | | | | | | | | | | **7.1** |

Key measurements behind the numbers:

- HP fill against its empty track: Blood F2 on Wine F1 = **1.46:1** (sampled at x 100 and x 300,
  `02_low_health_1.png`). The low-health beat lifts the fill to Ember red F3: 2.42:1. Mana: Damp C4
  on Deep C1 = 3.72:1. Colour-blind HP: Flame F4 on Char W1 = 4.23:1.
- World damage number fill in `31_ingame_boss_fight.png` is (108, 97, 120), the **same RGB as the
  flashed boss body** behind it (1:1); only the Ink outline separates them. The act's ambient tint
  is darkening the numbers, so they are no longer Candle.
- LEVEL UP text is Spark F6 (255, 226, 122) with the same Gold, Spark and Candle starburst as NAT 20
  (`03_crit_and_save_1.png`), which breaks bible Principle 2 and section 4.3.
- Luck horseshoes: filled Bone N7 on Soot 9.8:1, empty Dusk N4 1.7:1. That reads as "2 of 3" at a
  glance.
- UI scale snaps to whole pixels: one art pixel is 3, 4 and 5 screen pixels at 100, 125 and 150%
  (measured on the HP bar and horseshoes). Good.

## 3. First read at 1x, as a player

I land in the cellar. My eye goes to the crimson "Wave 1 / 3" ribbon in the middle, then the two
grunts, then the top left. **Health** is instant: red heart, a long red bar, "110/110" in big pale
numbers. **Mana** is a thin blue bar with "11". I can tell it is low, but I don't know what the
little white tick a quarter of the way along means, and HP shows a maximum while mana doesn't.
**XP** reads well: a gold medallion with "3" in it filling clockwise, then "Lv 3 61/104".
**Luck** is three horseshoes top right, two bright and one dark. I can count them, but I'd have to
be told they are Luck. Embers and coins are clear.

Then the busy moment: a save fails, I roll a natural 20 and level up. Three lines stack above my
head. I can read the save card ("SAVE 6 + Wits 2 = 8 vs 12: FAILED" with a red cross) in about a
second, but it doesn't say what I was saving against. "NAT 20! CRIT" pops nicely. "LEVEL UP"
underneath has the same sparkle and the same yellow, so for a beat I think I crit twice. The
middle-of-screen Wave ribbon is still louder than my natural 20.

At low health the cracked heart and "20/110" warn me. Right after the hit, though, the bar is mostly
a pale golden chip trail, so it looks almost full. Once that drains, my remaining health is a
dark-red sliver on a slightly darker red track, and I lose it at a glance.

In the boss fight the boss's name plate and its two orange pips sit on the floor right where I'm
fighting. In `31_ingame_boss_fight.png` they cover my character. My hits show as a grey, doubled
"12" smudge on the flashing boss. The boss bar lies along the floor edge, with the key hints
directly under it.

Overall it is tidy, warm and legible in the corners. The text, though, is a clean modern sans that
looks like it came from a different game than the chunky pixel art under it.

## 4. What works

- **Palette discipline is exemplary.** Master palette plus the Hearthlight ramp only. Text colours
  are on palette too: Candle numbers, Straw labels, Spark crit, Flame and Lichen roll results, all
  with an Ink outline.
- **Bars are well built**: a 1 px Ink outline, Tan top line, Gold end caps, and a fill with a 1 px
  highlight and a Char base, so it reads as a tube. Mana is the slim 6 px cut from the bible.
- **Shape backups exist for the important states**: a cracked heart at low HP, a cross and the word
  for a failed save, a tick for a pass. Reduce motion swaps the low-health beat for a static Ember
  red 1 px frame around the bar (`10_reduced_low_*`), which is a good cue.
- **Colour-blind HP** (Flame on Char, 4.23:1) reads better than the default bar. That is the hint
  for fix 4.
- **Horseshoes** are charming: nail holes, upright "lucky" orientation, a clear filled or empty
  state. The **XP ring** fills clockwise from twelve and reads at 72 screen px.
- The **banner ribbon** is the best-crafted piece in the lane, with notched tails, Gold stitching,
  brass posts and an Ink outline. It feels like a tavern sign.
- The **save card shows the full roll**: die, roll, modifier, total, DC and result. This is "the
  dice tell the story" working on the HUD.
- At 100% the popups stack cleanly with no overlap, and the feed anchors above the player in real
  runs (`30`, `33`).

## 5. Fixes, ranked by how much each raises the score

### Must fix to reach 8

1. **Move the boss block out of the play space** (F7, C7, A7). In `04_boss_*` and
   `31_ingame_boss_fight.png` the name plate sits at screen (775 to 1145, 918 to 975), the phase
   studs at (1160 to 1205, 940 to 958), and the bar at y 988 to 1010 on the floor lip. In `31` they
   cover the player. Move the whole block to top centre: name plate at game y 4 to 20, bar at game y
   24 to 33, spanning game x 172 to 468. During boss fights it replaces the "Act 1, row 8" label.
   Studs go at the bar's right end cap.

2. **Fix the damage numbers** (E1, E2, E7). Draw them above the act's ambient tint so they come out
   in their true colours. Normal hits are Candle N8 with an Ink outline, crits Spark F6 at 2x, and
   damage to the player Ember red F3 (bible 7, Feedback VFX table). Today their fill matches the
   flashed boss body exactly (1:1). When numbers on one target overlap in time, start each new one 8
   game px above the previous live one, or merge them into "12 x2". In `31` two "12"s overlap with
   about a 6 px offset and become unreadable.

3. **Give the d20 its moment back** (E1, E7, B1). LEVEL UP must not use Spark text or the Gold,
   Spark and Candle starburst. Make it Straw W6 text with a Honey W5 up-chevron glyph (no Candle, no
   Spark). Also change the XP ring's lit level-up frame (last ring on the contact sheet) from a
   Candle N8 inner ring to Straw W6. For NAT 20, replace the 24 px generic sparkle with the bible's
   gilded d20: 32 x 32, Gold F5 and Spark F6 facets, a Candle N8 glint. If that is too big for the
   feed, at least draw the burst at 2x (48 px) so the NAT 20 line outranks the Wave ribbon.

4. **Make low HP readable** (A2, A7). Keep the bible's Blood over Wine. Add a 1 px Candle N8 column
   at the leading edge of the HP fill (12.8:1 against Wine), so where the health ends is always
   visible. Use the static Ember red 1 px frame from Reduce motion as the low-health cue in every
   mode below 25%, with the beat on top. Recolour the chip trail from Honey W5 and Straw W6 to an Oak
   W3 body with a Tan W4 top row. Today the trail is brighter than the health itself and reads as a
   full golden bar (`02_low_health_0`, `10_reduced_low_0`).

5. **Fix the save card's wording, duplicate and frame** (E2, E4). `33_ingame_save_card_with_world_duplicate.png`
   shows two versions of one roll: the card "SAVE 18 vs 8: SAVED" and, behind it, the world text
   "d20 18 + 0 vs DC 8 SAV...". Show only one. Name what is being saved against and show the
   modifier as a tag with its stat icon and sign (bible 7), for example
   "[d20] Poison save 6 [eye +2] = 8 vs DC 12  FAILED [X]". On the frame, chamfer the four corners
   (clear the corner pixel) and add 3 x 3 Gold F5 studs with a Spark F6 pixel at the outer ends, to
   match the oak panel spec. Today it is a plain square-cornered 1 px Oak rectangle.

6. **Fix large text and UI scale collisions** (F3). In `09_text150_crit_save_1.png` the save card
   (y 465 to 545) overlaps the Wave ribbon (y 385 to 510) and clips "Wave". Keep the popup stack
   below the ribbon's bottom edge, or hold popups until the ribbon has gone. In `06`, `07` and `08`
   (150% UI) the save card and feed stay at 100% size while everything else scales; scale them with
   the UI setting.

7. **Give the bars an oak frame** (A4, A6, A10). Bible 7 asks for "HP bar Blood F2 over Wine F1 in
   an oak frame". In `ui_bar-frame_hp_24x10.png` and `ui_bar-frame_mana_24x10.png`, replace the
   single Tan W4 top line with a 2 px wood frame (Dark oak W2 outer, Oak W3 face, Tan W4 lit top
   edge), and keep the Gold end caps as brass studs with one Spark pixel. Use the same frame on the
   boss bar.

8. **Typeface** (E8, F8; kit-wide, so coordinate with the UI kit lane). Every HUD and combat string
   is a smooth anti-aliased sans. Bible 7 calls for:
   - monogram at whole-number multiples for numbers and body text
   - Jacquard 12 for boss names and banners
   - the custom 5 x 7 bitmap numerals for damage

   At 640 x 360 (`15_native640_*`) the sans goes soft and grey. Rendering monogram at 3x is still
   full resolution, so it fits the "text on top" approach. If the studio has deliberately replaced
   the bible's fonts, amend section 7 and this item drops out. Criterion 8 would then rise to 7 in
   groups E and F.

### Nice to have

- **Ribbon weave flecks**: in `ui_ribbon_normal_96x32.png`, the 2 to 3 px Wine F1 dashes in the
  centre slice (rows 9 to 17, x 21 to 75) repeat behind the text and touch the letters in game
  ("cleared" in `05_banner_0`). Remove them from the text band and keep the weave only on rows 7 and
  19.
- **XP ring light**: the highlight sits on the upper-left arc and the H3 shade on the lower right.
  Move the highlight to the top arc (bible 4.6, rule 1: key light from the top, never the side).
- **Mana**: show "11/100" to match HP. The 1 px Candle tick about a quarter of the way along the
  bar (screen x 154, `01_normal_0`) is unexplained. If it marks the Cast cost, make it a 3 px Straw
  notch in the frame that lights when the spell is affordable.
- **Phase studs**: lit currently means "phase reached" (`31`: one lit in phase 1; `04_boss_1`: two
  lit after the change). Most players read lit pips as "remaining". Invert them, or add a small
  phase numeral.
- **Duplicate boss title**: `04_boss_0` shows "The Cellar Warden" on the title ribbon and the name
  plate at once. Hold the plate back until the ribbon has gone.
- **150% UI**: the "Act 1, row 4 / Wave 1/3" label moves from top centre into the left side of the
  play area (y 315 to 440). Keep it at top centre at every scale. Also, "row" is map jargon on a
  first read; "Room 4" or "Floor 4" would be clearer.
- **Relic frames**: rarity is shown by colour only (Pewter, Frost, Gold), and colour-blind mode
  turns Frost white. Add notched corners for Uncommon, and ornate corners with a gem for Rare
  (bible 7).
- **Key hint strip** (the owner's playtest addition; its subtle level is right). The keycaps are
  rounded, anti-aliased boxes: use the kit's chamfered 1 px cap instead. Leave a 2 game px gap
  between cap and label: in `01_normal_0`, "Space" touches "Jump" and "J" touches "Attack". At 150%
  text the strip loses Use, Map and Pause (`09_text150_*`): switch to glyphs only, or wrap to two
  rows.
- **Controller toasts** in `35_padbot_fight.png` stack in the middle of the play space. Move them to
  top centre, under the wave label.
- **FAILED colour**: FAILED in Flame F4 rather than Ember red F3 is a fair trade for contrast (4.96
  vs 2.88 on Soot). Keep the cross in F3, as now.
- **Starburst animation**: the HUD starburst is 4 frames at 24 px. Bible 7's crit is a 48 x 48,
  7-frame burst on the target after a full Candle silhouette flash. The flash is present on the
  target (`13`, `14_ui125_crit_save_0`), but I saw no on-target burst in any shot. Add it, so the
  feed text is not the only place a crit is celebrated.
