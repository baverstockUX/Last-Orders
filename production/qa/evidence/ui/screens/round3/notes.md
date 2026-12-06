# Screens lane, polish round 3: evidence

Retained shots for the Screens lane's round 3 changes, worked from the verdicts
in `production/qa/evidence/art/critic-ui-r2-A.md` and `critic-ui-r2-B.md`.

## Contents

- `before/`: 1x (640x360) shots of every screen this lane changed, taken at the
  start of round 3 with the same debug routes as `after/`.
- `after/`: the same screens after the round 3 changes, 1x. Taken with the Kit
  lane's pixel fonts (Pixelify Sans Grid body, Jacquard 12 titles) and its new
  96x40 ribbon art live. `settings_display_end` is new this round (Display tab
  with focus on the last row) and has no before shot.
- `compare_1.png` to `compare_3.png`: each before shot (left) beside its after
  shot (right), one screen per band, named at the top left.
- `oak_card_sheet.png`, `oak_card_sheet_6x.png`: the neutral oak card (normal
  and lit) on a contact sheet beside the rarity frames, 1x and 6x.
- `paint_oak_card.py`: the painter for `assets/art/ui/frames/ui_card-oak_*`.
- `padbot/`: the pad bot's in-game shots of the changed screens from run 2,
  1x (nearest from the 1920x1080 window), with both bot logs. The before shots
  for these are the round 2 pad bot shots in `../wave2/padbot/`.
  `run1_031_merchant_menu_plate_overflow.png` is the run 1 merchant shot that
  showed the info plate's second line under the status strip, fixed before
  run 2. `run1_028_treasure_menu.png` is from run 1 too (run 2 found no
  treasure node); the treasure screen did not change between the runs.

## Pad bot

- Run 1 (`padbot/padbot_screens_run1_cellar_flake.log`): reached results,
  fails=1, the same cellar door timing as round 2: the bot's 3.5 s real-time
  wait after Up at the cellar door ran out at load 10 to 12 on 4 cores, and the
  descent went ahead straight after.
- Run 2 (`padbot/padbot_screens_run2_pass.log`): reached results and went back
  to the tavern, fails=0, rescues=0, recovers=0, warnings=0.

## How the shots were taken

Debug routes, one process per shot, xvfb at a 640x360 window (1x) with the
opengl3 driver:

- Gallery screens: `res://src/ui/menus/dev/screens_gallery.tscn -- --screen=<id>`
  with `--focus`, `--tab`, `--row` and `--settle` as needed (roll panels use
  `--settle=6` so the verdict has landed).
- Node screens: `-- --route=merchant|hearth|treasure|run_results --demo`
  (treasure adds `--act=1 --unlocked --auto=open`), `--shot` with a delay of
  7 to 9 seconds so the route has finished loading on a busy machine.
- Tavern: `-- --route=tavern --tavern-runs=2 --tavern-demo=<panel>`.
- Ending: `-- --route=ending --ending-demo=full --ending-shot-at=5`.

## What to look at

- Oak card: Hearth, Training and the Ledger of Tales use the neutral oak card;
  merchant wares keep their rarity frames; tales sit on parchment.
- Forge: locked rows (text 4.5:1 on the row), prices on Soot tags clear of the
  studs, Embers in F4, the price repeated in the detail well.
- Roll panel: moss felt for checks, plain oak "Spend Luck", the "+2" tag with
  the stat icon in Frost, SUCCESS and FAILURE on plaques (Soot on Lichen,
  Candle on Ember red). Fortune Roll keeps the velvet felt, and the die sits on
  the pixel grid, centred.
- Layout: abandon dialog with the pause panel hidden behind it, focus ring clear
  of the dialog frame, Settings tabs all visible with Q and E glyphs, Display
  rows never cut (whole-row scrolling), rebind slots on one tag size.
- Titles: one ribbon style on every screen (title case, theme variations only).
- Results: the payout follows the ledger lines; the spare height sits above
  the seal.
- Merchant: shorter tiles so the info plate holds the name and two lines of
  description clear of the status strip (the pad bot caught the second line
  of Flagon Ale under the strip).
