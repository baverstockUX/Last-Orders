# Xbox controller mapping audit (2026-12-08)

Owner report: "Any issues on Xbox controller? Friend saying certain buttons don't map." Design record: `design/gdd/input-and-controls.md`. Earlier controller evidence: `notes.md` and `pad-bot.md` in this folder.

## How it was checked

1. **Browser probe** (`web/scripts/xbox_probe.js`). A debug web export with `"--", "--input-probe"` in `GODOT_CONFIG.args` loads `src/debug/input_probe.gd`, which prints every pad button and axis the engine sees after the browser and Godot's layout mapping, with every action held at that moment. The script fakes an Xbox pad the way each browser reports one, presses every button and pulls every axis in turn. Full output: `xbox/probe_all_profiles.log`.
2. **Pad bot** (`pad-bot.md`): one whole run, title to results, with only synthetic pad events. The bot now closes first-night tips with A and fails if A does not close one (it did not know about tips before, so every run since tips shipped stalled in the tavern).
3. Code read of every `_input`, `_unhandled_input` and `_gui_input` handler under `src/` for keyboard-only or mouse-only paths.

## What an Xbox pad does in each browser

Chrome and Edge (Windows, macOS, Bluetooth or wired), Safari, and Firefox on Windows all hand over Xbox pads with the W3C standard layout (`guid=standard`). With it every button reaches its action:

| Button | Gameplay | Menus |
|-|-|-|
| A | Jump | Accept |
| B | Dash | Back |
| X | Attack | |
| Y | Heavy attack | (clears a binding on the rebind screen) |
| LB | Use item | Previous tab |
| RB | Dash | Next tab |
| LT | Push your luck (does nothing while the dice tray is off, PR 47) | |
| RT | Cast | |
| View | Map (hold to skip a lesson) | |
| Menu | Pause | |
| D-pad / left stick | Move, up to talk or use | Navigate |
| Right stick, LS and RS clicks, Guide | Unbound (Godot's web build also drops Guide) | |

When the browser does not use the standard layout and Godot has no layout of its own for that pad (`firefox_mac_bt_raw`: an Xbox Series pad over Bluetooth in Firefox on macOS, GUID `MacOSX045e0b13`), buttons arrive in raw order: LB opens the map, RB and View do nothing, d-pad presses land elsewhere. Wired Xbox pads in Firefox on Linux and macOS are in Godot's own table and map correctly (`firefox_linux_raw`).

## Found and fixed

- **A held stick went dead after anything paused the game.** Tips, the pause menu, roll panels, the Gentle Nights card, tavern panels and scene changes release every action. A real stick held at full tilt sends no new events (its value stays at 1.0), so the hero stood still until the stick was let go and pushed again. `InputService.tick_resync` (run by `PadRouter` every frame) now presses `move_left`, `move_right` and `move_down` again on the first running frame for any key, d-pad or stick still held, and follows the stick until it is let go. Buttons are never pressed again, so the A that closed a tip does not also jump. Pad bot: "could not walk to mara with the stick" before, gone after.
- **Pads the browser cannot map now say so.** In the browser, a pad with no known layout gets a toast: "This browser doesn't know your controller's layout, so some buttons may be wrong. Chrome, Edge or Safari read it properly." (`xbox/xbox_firefox_mac_bt_raw_connected.png`; a standard pad shows only "Controller connected", `xbox/xbox_chrome_win_connected.png`.)

## Not changed

- LT has had no job since the dice tray was turned off (PR 47). It is left bound to push your luck so the tray can come back.
- Real hardware was not available; all browser results are from Chromium with a faked pad reported as each browser reports it.
