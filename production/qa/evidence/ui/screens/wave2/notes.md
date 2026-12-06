# Screens lane, wave 2: evidence notes

Every screen this lane touched now builds on the shared UI kit (theme variations
and the UiKit API). No kit files were edited. Fonts are unchanged.

## Folder

- `*.png` (top level): 1920x1080 window captures (3x, what a desktop player sees).
- `phone_844x390_*.png`: phone landscape captures for level-up, merchant and the
  tavern (walk view, prompt, Ledger of Tales).
- `native640/*_1x.png`: the same screens rendered in a 640x360 window, saved at
  true 1x (640x360). `native640/contact_sheet_1x.png` shows all of them.
- `padbot/`: pad bot logs and in-run shots (level-up perk and Training, roll panel,
  hearth, pause, settings, rebind, tavern panels, results).

## What changed, per screen

| Screen | Shots | Change |
|---|---|---|
| Level-up perk, Training, Spoils, Seasoned | levelup_* | Kit card frames per rarity (iron, teal, gilded, boss), lit frame plus focus ring instead of a scale-up, 16 px pixel stat icons on an icon slot, hanging-sign reveal (fade only under Reduce motion), kit ribbon (hearth; blood for boss Spoils) below the HUD strip, Spoils subtitle reads by tier, long names wrap inside the card |
| Merchant | merchant, phone_844x390_merchant | Framed tiles with the item icon on a dark inset, price on the tile, two-line names no longer cut, detail strip on a kit inset |
| Treasure | treasure_locked, treasure_loot | Kit card for the offer, "Replaces X" names the real item (never "Replaces ."), taken state on the tag line, lower floor so the card clears the view |
| Hearth | hearth | Option tiles on kit cards, text kept inside the tile |
| Results | results_death, results_victory | Kit parchment (burnt edge) on a plank table, dotted leaders, Embers on a kit inset with a count-up, wax seal stamp, kit primary button "Back to the tavern" |
| Ending | ending | Caption on a kit note, anchored to the bottom and clear of the figures and key hints; key hint context is now "confirm" |
| Tavern walk view | tavern, tavern_prompt, phone_844x390_tavern* | Checklist and Embers on kit insets with kit check boxes, bark and prompt on kit tags, caption on a kit note |
| Ledger of Tales | tavern_tales | Tales as parchment cards (gilded when pinned) |
| Fortune Roll | tavern_fortune | Dice well on velvet felt, last action is the primary button |
| Forge, Pip, Background | tavern_forge, tavern_pip, tavern_background | Detail panes on kit insets, Pip's buy is the primary button |
| Pause, abandon | pause, abandon | Kit divider, Resume is the primary button, abandon text sits clear of the close button |
| Settings, rebind | settings, rebind | Bottom margin keeps the panel clear of the key hint strip |
| Roll panel | roll_fail_luck_offer, roll_pass | Dice row on velvet felt |

## How the shots were made

Godot 4.7.2 under xvfb, `--rendering-driver opengl3`.

- Level-up, menus and roll panel: `res://src/ui/menus/dev/screens_gallery.tscn -- --screen=<name> --gallery-shot=<png>` (debug builds only).
- Merchant, hearth, treasure: `-- --route=<node> --demo --shot=<png> --shot-delay=4` (treasure adds `--act=N --locked|--unlocked --auto=open`).
- Results: `-- --route=run_results --demo=death|victory --shot=<png>`.
- Ending: `-- --route=ending --ending-demo=full --ending-shot=<png> --ending-shot-at=5`.
- Tavern: `-- --route=tavern --tavern-runs=2 --tavern-shot=<png>` with `--tavern-demo=tales|fortune|forge|background|pip` or `--tavern-x=222` for the prompt.

## Tests

New unit tests, all passing:

- `tests/unit/progression/card_reveal_test.gd` (9)
- `tests/unit/progression/stat_icons_test.gd` (5)
- `tests/unit/progression/spoils_subtitle_test.gd` (3)
- `tests/unit/economy/treasure_replace_line_test.gd` (6)
- `tests/unit/results/run_results_ledger_test.gd` (6)

Full suite, final run: 1221 cases, 0 errors, 0 failures. (An earlier run had one
failure in `tests/unit/run/cutaway_layout_test.gd`, Map lane code that was still
being changed; it passes now.)

## Pad bot

- Run 1 (`padbot/padbot_screens_run1_cellar_flake.log`): reached results,
  fails=1. The bot's 3.5 s real-time wait after pressing Up at the cellar door ran
  out while the machine was at load 11 on 4 cores. The descent itself took the
  same 1.6 s of bot time as in passing runs and the run went on to the results.
- Run 2 (`padbot/padbot_screens_run2_pass.log`): reached results and returned to
  the tavern, fails=0, rescues=0, warnings=0.
