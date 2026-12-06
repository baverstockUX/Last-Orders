# Run map polish: cellar cutaway (Map lane)

All art here is hand-drawn in Python/PIL by the generator in
`assets/art/map/_src/` (`python3 gen_map_art.py`, then a Godot import). No AI
images were used (0 of the 20 budget).

## What changed on screen

- **Chambers.** Every node type has a little cutaway room prop (44 x 36; the
  boss lair 128 x 76; the Final Hand vault 64 x 60) in three looks per act:
  lit, spent and ghost (Ash ramp). Per-act tint comes from the act's accent
  ramp (M, T, V) and stone ramp, matching `cutaway_theme.gd`.
- **States** (see `map_chamber_states_ingame_3x.png`):

  | State | What the chamber shows |
  |---|---|
  | Current | Spent prop, the hero, lantern light |
  | Reachable | Lit prop, lit wall lantern with its own light, 1 px pulsing gold outline; the selected one gets ink and gold outline, four corner marks and a bobbing arrow |
  | Unvisited (ahead) | Lit prop, dark wall lantern |
  | Visited | Spent prop and a chalk tally on the wall |
  | Unreachable | Ghost prop in the Ash ramp (passed rows, and chambers no longer below the hero) |
  | Unknown | Chalk "?" only (beyond the lantern; boss and Final Hand are always known) |

- **Animated fire.** Hearth campfire (8 frames), boss braziers (6), gauge candle (6),
  stepped at `map.flame_fps` from `data/balance/ui.json`.
- **Legend.** 16 px icons matching the chamber art, two columns; the seed
  now shares the CHAMBERS heading row.
- **Act sign.** A carved, chained oak board between two lanterns, recessed
  dark-oak lettering panel, act emblem roundels (key, drowned bell, cut
  diamond), accent ribbons; the act intro drops a larger version of it.
- **Side card.** Parchment notice (`PanelParchment`) with a framed 148 x 76
  vignette per chamber type, title (`LabelInkHeading`), flavour line and
  reward pips (`LabelInkMicro`), and a Go button naming the way down
  ("Down the ladder", "Down the rope", "Down the stairs", "Through the tunnel").
  Reward numbers come from balance data (room XP via `Progression.source_xp`,
  Hearth rest from `economy.hearth.rest_pct`).
- **Terrain.** Strata are drawn as 4 px columns (fixes "Invalid polygon data,
  triangulation failed" from `_draw_strata`); sloped passages are carved
  pixel column by pixel column; stairs are whole-pixel stone steps; tunnels
  have upright timber props under cap beams; rope drops are twisted hemp
  with knots and a coil, all on whole game pixels.

## Files in this folder

- `map_act1.png`, `map_act2.png`, `map_act3.png`: map at the hero's row.
- `map_act{1,2,3}_top_sign.png`: top of the map with the act sign.
- `map_act1_intro_card.png`, `map_act3_intro_card.png`: act title card.
- `map_side_card_<type>.png`: the side card for each of the 8 types (fight
  to treasure in Act I, boss in Act II, Final Hand in Act III).
- `map_chamber_states_ingame_3x.png`: in-game crops of the six states.
- `map_chambers_all_states_4x.png`: every chamber type, lit, spent and ghost,
  per act, plus the lair and the Final Hand (generator contact sheet).
- `map_legend_icons_and_reward_pips_4x.png`, `map_card_vignettes_acts1-3_2x.png`,
  `map_act_signs_and_cards_2x.png`, `map_flames_and_marks_4x.png`.

Screenshots are the in-game capture at 1920 x 1080 (the 640 x 360 game at an
integer 3x). The window will not open below 1280 x 720, so a true 1x capture
is not possible here; game art is on whole 640 x 360 pixels, text renders at
full resolution by design.

## How the shots were taken

```
XDG_DATA_HOME=/tmp/map_xdg xvfb-run -a godot --path . --rendering-driver opengl3 \
  --resolution 1920x1080 -- --route=run_map --shot=OUT --shot-delay=6.5 --seconds=6.5 \
  --demo_act=N [--demo=top] [--demo_card=<type>]
```

`--demo_card=<type>` is new and debug-only (`OS.is_debug_build()`): it shows
that type on the side card. A separate user data folder is needed because a
saved run blocks the debug demo. The top-of-map shots need about 8.5 s.

## Generator checks (all files)

`gen_map_art.py` checks every PNG: off-palette 0, soft alpha 0, the gilded
trio (Gold F5 + Spark F6 + Candle N8) never together, isolated pixels 0.

## Open points

- The hero on the map is the gameplay sprite at 2/3 scale, so its pixels do
  not match the 1x props (unchanged; needs a map-sized hero sprite).
- The Go button is not focusable (`FOCUS_NONE`): on a pad the map confirms
  with `ui_accept` or `attack`, left and right cycle reachable chambers, up
  and down scroll. Inspecting a non-reachable chamber's card is mouse or
  touch only.
- Elite and Event legend icons follow the chamber art (horned skull, arcane
  lantern), not the art bible section 7 floor-map list (horned helm, die
  with "?").
