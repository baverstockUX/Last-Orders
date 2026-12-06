# Kit and type, round 3: evidence notes

All shots are 1920 x 1080 window captures (the 640 x 360 game at 3x), Godot
4.7.2, OpenGL 3 under xvfb. Default font style is `pixel` (`ui.fonts.style` in
data/balance/ui.json); the other styles were captured with the debug-only
`--font-style=mixed|smooth` argument. Route shots ran in a throwaway user data
folder (XDG_DATA_HOME) so the shared profile was never touched; Text size was
set in that profile.

## Sheets

- `sheet_before_after.png`: before (left) and after (right) for each must-fix:
  header ribbon, focus ring, key hint strip, burnt parchment lone pixels, oak
  studs and brackets, primary button, d20 sprites; plus the 150% two-row strip.
  Before images are round 2 art (kept in /tmp/kit_backup during the round) and
  round 2 gallery shots taken in the smooth font.
- `sheet_font_styles.png`: event page, level up, settings and combat HUD in
  pixel, mixed and smooth, with a 1:1 crop of the event page text. Also copied
  to /mnt/project-files/fonts/font-styles.png. The event text is caught
  mid-reveal (the typewriter runs slowly under xvfb).

## Gallery (src/ui/dev/ui_gallery.gd)

- `gallery_kit.png`: buttons in every state (primary now Hearthlight H4),
  toggles, sliders, ribbons with LabelRibbon in Title Case, parchment, bars.
- `gallery_kit_cards.png`: rarity cards, felt tables, d20 sprites at 64, 32
  and 16 px, luck pips, squash and flash.
- `gallery_kit_focus.png`: the focus ring (Candle outer line) on oak,
  parchment and bare scene art.
- `gallery_kit_pages.png`, `gallery_kit_pages_text150.png`: parchment and burnt
  pages with ribbons pinned to them (labels stay Straw on a page).
- `gallery_kit_type.png` (+ `_text125`, `_text150`): every label variation set
  in itself and named with its live font size, keycaps at 1x and 2x with the
  arrows, d20 sprites with numerals, PixelNumerals at 1x, 2x and 3x.

## Real screens (pixel style)

- `screen_title.png`, `screen_tavern.png`, `screen_event.png`,
  `screen_combat_room.png`, `screen_run_map.png`: routes at Text size 100%.
- `screen_tavern_text125.png`, `screen_tavern_text150.png`: the strip at 2x
  stays on one row in the tavern.
- `screen_combat_room_text150.png`: ten hints do not fit one row at 150%, so
  the strip tightens its gaps and wraps onto two rows; Use, Map and Pause stay.
- `screen_pause.png`, `screen_settings.png`, `screen_settings_text150.png`,
  `screen_levelup_perk.png`, `screen_roll_fail.png`: the Screens lane's gallery.
- `style-mixed_*.png`, `style-smooth_*.png`: the same screens in the other two
  styles.

## Font sizes per style (px at 640 x 360)

| Role | Pixel 100 | Pixel 125 | Pixel 150 | Mixed | Smooth 100 |
|:-|:-|:-|:-|:-|:-|
| micro | 11 | 11 | 22 | smooth | 11 |
| body | 11 | 22 | 22 | smooth | 13 |
| hud | 11 | 22 | 22 | pixel | 12 |
| number | 22 | 22 | 33 | pixel | 18 |
| subheading | 22 | 22 | 33 | smooth | 18 |
| heading (Jacquard 12) | 21 | 21 | 42 | Jacquard 12 | 18 |
| title (Jacquard 12) | 42 | 42 | 42 | Jacquard 12 | 28 |

Pixel sizes are whole multiples of the native size (11 for Pixelify Sans
Grid, cap 7 px; 21 for Jacquard 12, cap 12 px). Smooth sizes scale with Text
size as before.

## Things seen in these shots that belong to other lanes

- Combat at 150%: the second strip row sits on the floor line, so the player
  standing at the left edge is partly behind "Move".
- Level up, pause and settings already use Title Case ribbons; the map's
  "ACT I" is in pixel capitals, not Jacquard, which is fine.

## Pad bot run (real run, gamepad scheme, pixel style)

`padbot_*.png` come from the closing pad bot run (`--padbot --runs=1`):
dialogue with pad glyphs on the strip, pause, level up, roll panel, merchant
and the results page. That run reached the results screen with fails=0. An
earlier run the same evening failed once with "Up at the cellar door did not
go down" while several lanes ran pad bots at once (load average about 10); the
same message shows in other lanes' logs from that window.
