# Combat HUD, round 3: evidence notes

Lane: Combat HUD. Verdicts worked from: `production/qa/evidence/art/critic-hud-r2-A.md` and `critic-hud-r2-B.md`. Fonts: every shot was taken with the Kit lane's default `ui.fonts.style` "pixel" as it stood at the end of the round. HUD text uses theme type variations only, so the "mixed" and "smooth" styles need no reshoot.

## How the shots were made

In-game bench (debug only, `src/ui/hud/dev/hud_bench.tscn`): it starts a run, routes to a real combat or boss room through SceneRouter (real room, player, enemies, HUD, key hint strip), stages one moment and saves the frame. Default shot times are 0.12 s and 0.5 s after the moment; boss shots add a third at 2.2 s, once the room banner has gone and the name plate shows.

```
xvfb-run -a -s "-screen 0 1920x1080x24" $G --path . --rendering-driver opengl3 --resolution 1920x1080 res://src/ui/hud/dev/hud_bench.tscn -- --moment=crit_save --shots=<dir> --name=03_crit_save
```

Options used: `--hud-scale=125|150`, `--text=150`, `--on=reduce_motion,reduce_flashing`, `--on=colourblind_palette`, `--player-x=320`, `--banner="Wave 2 / 3"`, `--at=<s,...>`. The `native640` shots use `--resolution 640x360`. The `hits` shots run with `--fixed-fps 60` so each frame of the 40 ms crit strip lands where it should (time spent saving a PNG otherwise counts as frame time).

Real fights (`after/fight/`, `before/fight/`): the autoplay bot, `-- --autoplay --seconds=300 --shots=<dir>` (one run before, two runs after; both reached the Cellar Warden). Shot numbers differ between before and after because the runs differ.

## Before and after, by critic fix

| Fix | Before | After |
|-|-|-|
| 1. Hand-drawn crit strip (7 frames of 48 x 48 at 40 ms) and a separate 16 px crit star | `before/03_crit_save_0`, `before/11_reduced_crit_0` | `after/21_hits_0..6` and `21_hits_sheet`, `after/24_reduced_hits_sheet` (Spark replaces Candle under Reduce flashing), `art/starburst_strip_1x`, `art/starburst_strip_4x`, the star beside "NAT 20" in `after/03_crit_save_0` |
| 2. Boss HUD at the top centre (decision 4) | `before/04_boss_*`, `before/07_ui150_boss_*`, `before/15_native640_boss_*`, `before/fight/029_boss_fight` | `after/04_boss_0..2`, `07_ui150_boss_*`, `14_text150_boss_*`, `15_native640_boss_*`, `16_ui125_boss_*`, `19_reduced_boss_*`, `20_ui150_text150_boss_*`, `after/fight/028_boss_room`, `029_boss_fight` |
| 3. Bars in the decision 3 colours, Candle end line, Oak chip trail, low-health frame in every mode, slim mana with a Tan lip | `before/02_low_*`, `before/10_reduced_low_*`, `before/13_ui150_low_0` | `after/02_low_*`, `10_reduced_low_*`, `13_ui150_low_*`, `15_native640_low_*`, `18_cb_low_*`, `art/hud_bar_pieces_8x` |
| 4. Damage numbers in PixelNumerals above the ambient tint, staggered, faded as one piece | `before/fight/008` (a dim "15" drawn under the ambient tint), `before/fight/016` (an "11" lost on the flashed enemy) | `after/21_hits_*` to `24_reduced_hits_*`, `after/fight/008` (two "11"s side by side, and a "Save vs Spikes" card), `after/fight/014` (a natural 20 with a 2x Spark "21") |
| 5. Combat text: LEVEL UP chevron, sizes, one save readout, save card with source and stat tags | `before/03_crit_save_1`, `before/09_text150_crit_*`, `before/06_ui150_crit_*` | `after/03_crit_save_*`, `06_ui150_crit_*`, `08_ui125_crit_*`, `09_text150_crit_*`, `12_cb_crit_*`, `17_text150_banner_save_*` |
| Nice to have: XP ring on even steps, level-up flash in Straw and Honey | (ring in `before/01_normal_0`) | `art/xp_ring_1x`, `art/xp_ring_8x` (fill at 0, 25, 50, 75 and 100%, then the level-up flash), ring in every `after/` shot |

## What each after shot shows

- `01_normal`: the HUD at rest, a Luck token gained and gold picked up.
- `02_low`: HP under the low-health line: the Ember red cut-corner frame, the Candle end line on the fill, the Oak chip trail.
- `03_crit_save`: a natural 20 (crit star, Spark numerals) and a failed save in the same frame, then LEVEL UP with the Honey and Straw chevron. The save card names what it was against, shows each modifier as a tag with a stat icon, and has chamfered corners and studs.
- `04_boss`: the boss name plate, bar and phase studs at the top centre, clear of the player bars and the Wave line. `_2` shows the plate after the room banner has gone (the plate hides while the banner shows the same name).
- `05_banner`: the room banner (Ribbon role).
- `06`, `07`, `08`, `13`, `16`, `20`: UI scale 125% and 150%; every HUD piece, the pop-ups and the boss box scale together.
- `09`, `14`, `17`, `20`: text size 150%. `17` stands the player under the banner: the banner lifts above the save card instead of overlapping it.
- `10`, `11`, `19`, `24`: Reduce motion and Reduce flashing. The low-health frame still shows (static); the crit strip swaps Candle for Spark.
- `12`, `18`: colourblind palette.
- `15_native640_*`: 640 x 360 output, 1x pixels, to check that nothing is half a pixel off.
- `after/fight/`: real autoplay fights. `022` is the HUD mid-fight at 32/120 HP; `037` is the Wave 2 / 2 ribbon; `028` is the boss room before the Warden wakes (Act line still up); `029` is the fight, with the boss box at the top centre, a "Wits save" card and a red "-15" on the player (the faint duplicate world save line under the card is the outside issue below).
- `21` to `24` `_hits`: the crit strip played on the nearest enemy, a 2x Spark "34", three quick Candle hits that step aside and up so no two overlap, the save card, and a red "-9" on the player. All numbers fade as one piece in the last 40% of their life. `22` is UI scale 150%, `23` is native 640 x 360.

## Tests

- HUD tests, after the last change: `hd_widgets_test` 9/9, `hud_art_test` 18/18, `hud_layout_test` 12/12, `popup_stack_test` 9/9, `roll_text_test` 12/12; `tests/unit/combat` 60/60 (including `combat_fx_text_test` 14/14).
- Full suite (`-a res://tests`, run again after the last change): 1383 cases, 2 failures, both outside this lane's files and both from the pixel font switch: `ui_format_test` `test_auto_ui_scale_uses_the_body_role` (expected 100, got 125) and `room_overlay_layout_test` `test_overlay_text_is_outlined_world_text_at_role_sizes` (`UiThemeBuilder.style_world_label` now gives outline 0 in pixel style; the test expects 3).

## Pad bot

Two runs, both reach the results screen. Neither failure is in the HUD:

- `screen=tavern Up at the cellar door did not go down (missing ["tobin", "ysolde"])`: both runs. The scene did go down about 1.5 s later; tavern gating or bot timing.
- `screen=combat_room disconnecting the pad in play did not pause`: second run only.

## Known issues outside this lane

- In a real boss fight (`after/fight/029_boss_fight`) the enemy's own world save pop-up ("SAVE 12 vs 12: HALF") still shows under the HUD save card. `combat_room.gd` needs `_enemy_ctx.show_save_popups = false` for one readout only (the bench does this, so `21` to `24` show the intended result).
- Enemy saves reach the HUD card without the source name: `enemy_context.roll_save` should set `r.set_meta(&"against", <name>)` before it emits.
- `player_body.gd` line 684, `int(mods.get("save_bonus"))`, fails because the value is a map ("Nonexistent 'int' constructor"). The HitInfo save path is dormant today; it will crash once used.
- A stray light pixel near the d20 glyph at about (20, 214) in `15_native640_crit_0` (Kit lane).

## Tools

`tools/` holds the Python scripts that drew the HUD art on the pixel grid (`pal.py` is the master palette; `crit_strip.py`, `crit_icon.py`, `level_icon.py`, `stat_icons.py`, `icons.py`, `bars.py`; `preview_bars.py` builds the 8x sheet). No image generation was used.
