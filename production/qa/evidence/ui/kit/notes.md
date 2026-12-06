# UI kit lane: evidence notes

Date: 2026-12-06. Godot 4.7.2, Compatibility renderer, captured at 1920x1080
(the game's own 3x of the 640x360 grid; nothing rescaled after capture).

## What changed

Every shared control is now pixel art on the 640x360 grid, wired as
StyleBoxTexture 9-slices (tiled edges and centre) into the code-built theme
(`UiThemeBuilder`, baked to `assets/ui/theme.tres`). Content margins match
the old flat boxes, so no layout moved.

- Oak panel with L-shaped brass corner brackets and a thin inner bevel;
  nested inset; parchment page (deckled edge, ink stains in the corners only)
  with a dark ink sub-theme; tag; ribbon; felt (velvet and moss).
- Card frames for common, uncommon, rare, boss, boon and curse, each with a
  shape cue as well as a colour (square iron, notched steel, gilded with a
  gem, horned, leafy with a plus, thorned with a cross), lit and disabled.
- Buttons as nailed planks: plain, primary (brass) and danger (red lacquer),
  normal, hover, pressed and disabled. 48x24 so the tiled 36 px centre has
  irregular grain and no visible rhythm on long buttons.
- Focus ring: Ink, Spark, Gold, Ink, drawn 2 px outside the control so it
  reads on dark wood, parchment, gold faces and scene art. It breathes at
  1.5 Hz down to 78% (`data/balance/ui.json` ui.ui_kit) and holds still
  under Reduce motion.
- Tabs, divider (h and v), tooltip, scroll bars, slider, check box, radio,
  switch, option button arrow, popup menu hover, progress bar frames for
  health, mana and XP.
- Close disc (`ModalCloseButton`) and the d20 body (`D20Glyph`) are now
  pixel art images, cached per size and state; their APIs are unchanged.

## Files in this folder

- `gallery_kit.png`: every control in every state (plain, primary, danger
  by normal, hover, pressed, disabled; focused; small; option button; inset
  with check boxes, radios, switches, sliders; ribbon; tabs with a disabled
  tab; parchment with ink text; scroll list; bars; tooltip; close discs in
  four states; tag).
- `gallery_kit_cards.png`: six rarity frames, lit, disabled and focused;
  velvet and moss felt with dice in every look and size; luck pips,
  landing squash and reveal flash.
- `gallery_kit_focus.png`: the focus ring on oak, parchment, a card, gold
  and red buttons and over tavern scene art, plus a live breathing focus.
- `gallery_*.png` (settings, settings_audio, settings_display, pause, roll,
  roll_offer, rebind, abandon, toasts, errors): existing screens restyled by
  the theme with no code change.
- `node_merchant.png`, `node_event.png`, `node_hearth.png`,
  `node_treasure.png`: node scenes run on their own.
- `autoplay_*.png`: a 120 s autoplay run with the final theme (title,
  tavern, dialogue, Ledger of Tales, Fortune Roll, run map side card,
  level-up perk, training and boss relic cards, two events, elite fight HUD,
  run results).
- `sheet_kit_pieces_3x.png`: every 9-slice piece drawn at a working size.
- `sheet_nine_slice_stress_2x.png`: every 9-slice at its minimum size, wide
  and tall, to catch features split by tiling.
- `sheet_widgets_4x.png`: knobs, check boxes, radios, switches, arrow.

## Checks run

- Lint of all 71 kit PNGs: palette colours only (master 32, Hearthlight for
  UI, Velvet only on the felt), alpha 0 or 255, no orphan pixels. Clean.
- `tests/unit/ui/ui_kit_test.gd`, 19 cases: slices load and keep a centre,
  pixel rules on every piece, the close disc and every d20 look; button,
  card and parchment text pass AA (4.5:1) on the faces sampled from the art;
  theme variations exist with the right base types; focus pulse maths,
  Reduce motion and tuning clamps. Two of them were watched failing first:
  the empty-centre scroll slice and the button nails split by tiling.
- Full suite: 1090 cases, 0 failures.

## Seen and not caused by the theme (reported to the lead)

- Boss relic card with a two-line name ("Silver Tongue Lozenge") overlaps
  its description: `ChoiceCard` lays labels out in fixed rects at 12 px.
- Hearth: the disabled tiles' "Weapon at its best" and "Luck full" lines
  sit below the tile; the tiles use `NodeUiKit` flat boxes, not the theme.
- Settings: "[Q] [E] change tabs" runs under the close disc.

## Regenerating

    python3 -I assets/art/ui/_source/paint_ui_kit.py --preview /tmp/kit_preview
    godot --headless --path . --import
    godot --headless --path . -s res://src/ui/common/theme_baker.gd
    godot --path . res://src/ui/dev/ui_gallery.tscn -- --screen=kit --gallery-shot=out.png

No AI images were used; every piece is drawn by the script above.
