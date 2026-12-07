# Text readability (2026-12-07)

Christian found the 1x Pixelify Sans text hard to read but did not want the
old smooth text back. Options A (Pixelify, as it was), B (Jersey 10) and C
(mixed) were compared in `sheet_options.png` (also in project files,
fonts/text-options.png); he chose B.

## What shipped

- `ui.fonts.style: "jersey"` is the default. Wherever the pixel style set
  Pixelify Sans Grid at 1x, 2x or 3x, Jersey 10, 15 or 20 Grid is used (cap
  10, 15, 20 px). Titles stay in Jacquard 12. Fonts are rebuilt on whole-pixel
  grids by `assets/art/ui/_source/prep_jersey_font.py`.
- The key hint strip falls back to Pixelify (keys and words together) only
  when its hints would not fit one row in Jersey (the combat strip).
- Event page: the odds caption stays under the plate; the outcome line moved
  to the text column under the stats line, numbers kept with their units.
- Level-up cards widen, then grow, to hold their text at large Text sizes; the
  rarity line never wraps and stays at the 100% size.
- Tavern: Tobin's caption note never covers the (wider) checklist.
- Key hint band alpha 0.45 to 0.7.

## Shots

1920 x 1080 under xvfb, tips switched off while capturing. Captured with
`tools/ui/font_style_shots.sh <godot> <dir> jersey` plus the screens gallery
with `--text=125|150`. `before-pixel-*` are the same screens in the old style.

## Critic rounds (Opus, fresh critic each round, not shown earlier verdicts)

| Round | Score | Main asks acted on |
|:-|:-|:-|
| 1 | 6.5 | Larger Text sizes still Pixelify; leftover small text; overflow |
| 2 | 7 | Level-up cards at 150%; orphaned "HP."; strip contrast |
| 3 | 7 | Rarity line at 150%; left-align the outcome line |
| 4 | 7 | Keycaps and words in different faces on menu strips |

Left open (critics' lower-ranked notes, not typography face issues): Text size
steps follow whole pixel multiples so 125% and 150% can look alike; card
titles that wrap misalign the card dividers; "Old Tobin" attribution and the
act subtitle could be lighter; boss nameplate in Jersey where the bible's
title row says Jacquard; settings at 150% puts the strip close to the panel.
