# Controller lane evidence (2026-12-06)

Owner request: "make this work well with a controller if someone plugs one in via bluetooth". Design record: `design/gdd/input-and-controls.md` rules 5 and 8 to 12, Edge Cases, Tuning Knobs, criteria 13 to 17. How to run the pad bot: `pad-bot.md` in this folder.

All desktop shots are 1x at 1920x1080 from the pad bot (`--shots`), taken under xvfb with the opengl3 driver. Web shots are 1280x720 (desktop) and 844x390 (phone) from headless Chromium on the Web export.

## Pad-only run

`padbot_full_run.log`: one whole run with only synthetic gamepad events. Title, the tavern (every patron, Background, Tale, Forge, Pip and Fortune panels opened and closed with East, pause menu, Settings tabs with the bumpers, the rebind screen, a held-stick repeat check), the map (8 visits), 4 fights, 2 events with a roll panel, the merchant, the Hearth, two level-ups (perk and training), the Act 1 boss and the results screen, then back to the tavern.

Result line: `fails=0 rescues=0 recovers=0 warnings=0`, exit code 0. No keyboard or mouse event was sent.

`padbot_merchant.log`: `--padbot-start=merchant`. The buy confirmation opens with South, East closes it with focus back on the card, then the purchase goes through (gold 140 to 59). The one WARN is expected (a demo run has no map).

`padbot_playstation_tavern.log`: the tavern with `--pad-family=playstation`, no failures.

## Desktop shots (`desktop/`)

| File | Shows |
|-|-|
| 01_title_keyboard_strip | Title on the keyboard: the key strip unchanged |
| 02_title_pad_connected | A pad turns up: "Controller connected", the strip swaps to the d-pad and A |
| 03_tavern_prompt_xbox | Tavern prompt (d-pad up glyph) and the strip in Xbox glyphs: left stick Move, A Jump, B Dash, d-pad up Talk, Menu |
| 04_tavern_prompt_playstation | The same with PlayStation glyphs: Cross, Circle, Options |
| 05_tavern_panel_focus_ring | Background panel: FocusPulse ring on Brawler, panel footer and strip in pad glyphs (B Back) |
| 06_fortune_panel_focus | Fortune panel, Throw the die focused |
| 07_pause_menu_pad | Pause menu opened with Start, Resume focused |
| 08_settings_rumble_switch | Settings, Controls tab: Controller rumble switch and Button prompts, LB/RB tab prompt |
| 09_map_pad | Run map: chamber selected with the d-pad, strip "Choose path, A Go, Menu Pause" |
| 10_levelup_cards_pad | Level-up perk cards, ring on the focused card |
| 11_fight_strip_pad_glyphs | A fight: the strip in pad glyphs (L, A, X, Y, B, RT, LB, d-pad up, View, Menu) |
| 12_pad_disconnected_pause | Pad unplugged mid-fight: pause menu with "Controller disconnected", toast, strip back to keycaps |
| 13_merchant_confirm_pad | Merchant buy confirmation reached with the pad |
| 14_event_pad | Event choice with the pad |
| 15_results_pad | Results screen reached with the pad |
| 16_title_web_pad_hint_forced | The web-only "Controller? Press any button on it." line, forced on desktop with the debug flag `--web-pad-hint` |

## Web (`web/`)

`scripts/check.js` fakes a Bluetooth DualSense the way Chromium reports one (`navigator.getGamepads`, id "DualSense Wireless Controller (STANDARD GAMEPAD Vendor: 054c Product: 0ce6)", a `gamepadconnected` event on its first press) and then uses only pad buttons.

| File | Shows |
|-|-|
| 01_web_title_press_any_button | Before any press: "Controller? Press any button on it." beside the menu |
| 02_web_title_dualsense_seen | After a d-pad press: the line is gone, focus moved to Settings, the strip shows the d-pad and Cross (PlayStation found from the browser id) |
| 03_web_settings_controls_playstation | Cross opened Settings, R1 three times to Controls; L1/R1 prompts |
| 04_web_rumble_toggled | Controller rumble turned off and on with Cross: the Gamepad API `vibrationActuator.playEffect` was called once (`rumbles_after_toggle=1`) |
| 05_web_title_after_circle | Circle closed Settings, focus back on Settings |
| 06_phone_touch_title, 07_phone_touch_first_tap | Phone-sized touch emulation: title and hint, no key strip on touch |

Console: `chromium_pad_console.log` matches `chromium_baseline_console.log` (an earlier build, before this lane's last changes): the same four engine lines and the browser's usual "AudioContext was not allowed to start" warning before a gesture. No errors, no new warnings.

## Found and fixed while checking

- Godot's web build names every standard-mapped pad "Standard Gamepad Mapping", so the browser build always showed Xbox glyphs. `InputService.joy_name` now reads the browser's own `gamepad.id` through JavaScriptBridge.
- Settings > Controls chained "Rebind keys and buttons" first while it sits last on screen, so d-pad up and down went the wrong way there. It now chains in screen order (it still takes first focus). The pad bot now warns about any up or down step that moves against the screen order.
- The title's "(A) Choose" bar was dropped: the bottom strip now says the same on a pad.

## Not checked here

- Real Bluetooth hardware on iOS Safari and Android Chrome (only Chromium with a faked pad).
- Rumble on real motors (only that the desktop and browser calls are made).
