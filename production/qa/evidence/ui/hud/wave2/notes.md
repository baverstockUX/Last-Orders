# Combat HUD, wave 2: evidence notes

All stills are 1920x1080 captures of the real combat or boss room (the game's 640x360 grid at 3x, the "1x" look the player sees on a 1080p screen) unless the name says native640 (the window at 640x360, every art pixel one screen pixel). Bench shots come from the debug-only bench `src/ui/hud/dev/hud_bench.tscn`, which routes to the real room through SceneRouter (real player, enemies, HUD and key hint strip) and stages one moment. In-game shots (30 to 35) come from the autoplay bot and the pad bot playing a real run.

Reproduce a bench shot:

```
G=/tmp/godot-bin/Godot_v4.7.2-stable_linux.x86_64
xvfb-run -a -s "-screen 0 1920x1080x24" $G --path . --rendering-driver opengl3 --resolution 1920x1080 res://src/ui/hud/dev/hud_bench.tscn -- --moment=crit_save --shots=/tmp/hud --name=crit --at=0.12,0.35
```

Options: `--moment=normal|low|crit_save|boss|banner`, `--hud-scale=125|150`, `--text=125|150`, `--on=reduce_motion,reduce_flashing,colourblind_palette`, `--off=<setting>`, `--roll-speed=normal|fast|instant`. Each shot prints `popups=N overlap=true|false` from `PopupStack.any_overlap` on the live popups; every shot here printed `overlap=false`.

## Shots

| File | What it shows |
|-|-|
| 01_normal_0 | Fight at full health: kit HP bar (tall cut) and slim mana bar with the spell cost tick, 24 px XP ring badge, Luck horseshoes (one gained, hopping), ember and gold counters, relic strip (Icons lane art), wave label, room banner on the kit ribbon. |
| 02_low_health_0, _1 | HP at 18%: cracked heart, chip trail draining in the pale oak fill, the 1 Hz beat brightening the fill. |
| 03_crit_and_save_0, _1 | A failed save and a natural 20 in the same frame, then a level up while both are still up: save card (oak tag, die, sum, cross), "NAT 20! CRIT" with its starburst in its own slot, "LEVEL UP"; stacked, newest nearest the head, never touching. The XP badge shows the new level. |
| 04_boss_0, _1 | Boss room: name on the kit tag, phase studs beside it, boss bar (hotter fill, phase notch) sitting above the key hint strip. Shot 1 is after a hit past the half-way line: chip trail draining, both studs lit, the bar's phase flash. |
| 05_banner_0 | "Room cleared" on the kit ribbon, centred in the upper middle band. |
| 06_ui150_crit_save | UI scale 150%: the HUD snaps to whole screen pixels per art pixel (5 screen px at 1080p), so no mixed pixel sizes; the act and wave labels drop under the badge when the top row is crowded. |
| 07_ui150_boss, 08_ui150_low | Boss bar and low health at 150%: the boss bar still clears the key strip. |
| 09_text150_crit_save | Text size 150%: popups, save card and counters grow; the stack still never overlaps. |
| 10_reduced_low | Reduce motion and Reduce flashing: no beat, no hop; low health shows as a 1 px failure-colour outline round the HP frame instead. |
| 11_reduced_crit_save | Same settings: popups do not rise or drop, the starburst shows its still last frame without the Candle heart. |
| 12_colourblind_crit_save | Colour-blind palette: save card failure text and cross use the safe ramp; HP and mana use the safe fills. |
| 13_instant_crit_save | Roll speed Instant: popups appear at once (no fade-in, starburst at its last frame) 20 ms after the roll. |
| 14_ui125_crit_save | UI scale 125% (snapped to 4 screen px per art pixel at 1080p). |
| 15_native640_* | The window at 640x360: crit and save stack, boss bar, low health, all readable at one screen pixel per art pixel. |
| 20_hud_art_contact_sheet | Every HUD pixel piece at x5: bars (plain, chip, beat, hit flash, slim mana, boss, colour-blind), XP ring in eighths plus the lit frame, horseshoes filled and empty, phase studs, starburst frames, Reduce flashing and colour-blind starbursts. |
| 30_ingame_act1_crit_fading | Autoplay: a crit popup in its fade-out, above the player. |
| 31_ingame_boss_fight | Autoplay: the Cellar Warden fight with its bar and studs over the key strip. |
| 32_ingame_act2_low_health | Autoplay, Act 2: 7/130 HP, cracked heart, beat. |
| 33_ingame_save_card_with_world_duplicate | Autoplay: the HUD save card over the player; the faint "d20: 18 + 0 vs DC 8 SAVED" under it is the world save popup from `EnemyContext.show_save_popups` (outside this lane, see the report). |
| 34_ingame_act1_fight, 35_padbot_fight | Ordinary fights from the autoplay and pad bots. |

## Settings honoured

- Roll speed: entrance time is `popup_pop_s` x the factor from `ui.roll_speed_factors` (Normal 1, Fast 0.5, Instant 0); the starburst frame time follows.
- Reduce motion: no popup rise or die drop, no counter hops, no boss box settle, the starburst holds its last frame.
- Reduce flashing: no Candle frame on the starburst, no hit flash or low-health beat on the HP bar (an outline instead), no XP ring level-up flash, no boss phase flash.
- Screen shake: HUD shakes (hit, boss phase) are whole pixels scaled by the shake setting; 0 means none.
- Show every attack roll: plain roll numbers join the stack only when it is on.
- Damage numbers: drawn in the world by `CombatFx.number` at the hit point (combat lane); the HUD stack sits above the player's head (`popup_anchor_px` 54 above the feet), clear of numbers that rise from chest height.
- Text size and UI scale: popup and label sizes follow the text size; the HUD scale snaps to whole screen pixels per art pixel.

## Stacking

`PopupStack.place` (pure, unit-tested) builds the column from the newest popup upwards: each popup sits at its rise height unless that would put it into the one below, in which case it sits `popup_gap_px` above it. The column is kept on screen at the edges, at most `popup_max` popups show (the oldest fades within 0.12 s), and a room banner under the column fades out at once so combat text never sits over it. Breaking the limit line in `place` makes `test_crit_and_save_in_the_same_moment_do_not_overlap` fail (checked, then restored).

## Results

- HUD and UI tests (`tests/unit/ui`): 239 cases, 0 failures.
- Full suite (`-a res://tests`), final run after the last HUD change: 1221 cases, 0 errors, 0 failures.
- Pad bot (run three times, the last after the last HUD change): reached the results screen every time with `fails=0 rescues=0 warnings=0`. The first log had MapView script errors from the Map lane's work in progress; the later two had none; none ever came from `src/ui/hud/`.
