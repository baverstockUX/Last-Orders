# Event plates and page: round 2 evidence (events lane)

Answers `production/qa/evidence/art/critic-events-wave1-r1-A.md` and `-B.md`.
Observations only; the critics score.

## Files here

| File | What it shows |
|---|---|
| `contact_sheet_1x.png`, `contact_sheet_2x.png` | All 26 rebuilt plates, events.json order |
| `before_after_reworked_2x.png` | The eight reworked plates, round 1 left, round 2 right |
| `palette_census.md` | Per plate: ramps, accent, off-palette, orphans, checkers, Candle N8, F3, F5, F6, H, mean luma, edge seam |
| `ingame_3x_*.png` | 1920 x 1080 window (3x): Act 1 `a1_ratcatcher`, Act 2 `a2_bell_chamber`, Act 3 `a3_smiths_mark`, Tale `brides_ring` (Ember Wedding) |
| `ingame_2x_*.png` | The same four in the 1280 x 720 window the project opens at |
| `ingame_1x_*.png` | The 2x shots sampled back to 640 x 360 (every game pixel is a 2 x 2 block at 2x, so this is the game at 1x; text is sampled, not re-rendered) |
| `ingame_3x_act2_tale_smiths_mark_drips.png`, `act2_drip_motes_marked.png` | Act 2 page with the drip motes; the marked copy boxes the 5 motes found by diffing the shot against the plate |
| `ingame_3x_roll_panel_caption_hidden.png` | `a1_candle_shrine`, Wits check open: the caption under the plate is hidden while the roll panel speaks |
| `ingame_3x_act1_a1_rat_dice_glow.png`, `candle_glow_before_after.png` | The candle glow, round 1 (hard rim) left, round 2 (falls to nothing at 85% of its radius) right |
| `padbot_event_gamepad.png` | An event page reached by the pad bot (gamepad glyphs): the key hint strip in the bottom bar is clear |

Shots: `--route=event --demo --event=<id> --act=<n> [--tale=<id>] [--auto=read] --shot=<png> --seconds=6 --shot-delay=6`.

## Plates

- Rebuilt from their sources with no edge ring (`assets/art/events/_wip/build_events.py`,
  `vigpix.build(..., edges=False)`). Edge seam score is 0.23 or less on every plate (round 1: 0.14 to
  0.88). The only edge fall-off is a soft Ink gradient over the plate at run time
  (`ui.events.edge_falloff_alpha` 0.3 at the corners, from `edge_falloff_start` 0.6).
- Palette: every plate is master plus at most one accent. `grooms_toast` and `smiths_mark` carry
  no Hearthlight. Act 3 plates carry no Candle N8. `rat_court_audience` carries no F3. No orphans,
  no 2 x 2 checkers, alpha 255 (census result: all plates pass).
- Act 1 plates carry Cellar Mould drips and cool N3, N4 and M1 shadows away from the flames.
- Nine new source images (four new, five edits of round 1 sources); prompts in `_wip/prompts/r2/`,
  ids in `_wip/generations_r2.log`. Hand fixes per plate in `_wip/plate_fixes.py`, each with the
  critic note it answers.

## Page

- Caption: one short line ("+2 Charm · DC 12 Medium · 55%, 80% with Luck") with the stat icon,
  split into check and odds lines when it does not fit, so no word wraps alone; hidden while the
  roll panel is up and on the outcome.
- Choice odds carry the stat icon (fist, feather, eye, tankard; `StatIcons`); the number text
  drops the stat name the icon now gives.
- Layout: plate and caption centred between the title rule and a new footer rule; the text
  column centred in the same band; a 1 px Honey ruled margin between the columns; two dried
  ale stains; four brass tacks on clean Straw patches pin the corners (covering the parchment's
  corner ring and star).
- Fibre: the UI kit's new parchment already carries sparse Honey fibre, so the page adds none.
- Heals print "+N HP".
- The key hint strip in the bottom bar is untouched and clear.
