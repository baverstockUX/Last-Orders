# Key hints evidence (2026-12-06)

Keyboard hint strip along the bottom of each screen, shipped for the first friends play test.

- `desktop_scene_bottoms.png`: bottom 45 px of title, tavern, run map, combat room, event, merchant, hearth, treasure and results (desktop build, `-- --route=<id> --shot=`). Taken at opacity 0.72; the shipped value is 0.6.
- `desktop_combat.png`: whole combat room frame at 1280x720.
- `web_tavern.png`, `web_pause_menu.png`: the browser export in headless Chromium after pressing Enter on the title, then Esc. The strip swaps from tavern controls to menu keys when the pause menu opens. Console: no errors.

Tests: `tests/unit/ui/key_hint_model_test.gd` (8). Full suite 975 passing.
