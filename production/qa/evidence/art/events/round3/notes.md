# Event plates and page: round 3 evidence (events lane)

Answers `production/qa/evidence/art/critic-events-r2-A.md` and `-B.md`.
Observations only; the critics score.

## Files here

| File | What it shows |
|---|---|
| `contact_sheet_1x.png`, `contact_sheet_2x.png` | All 26 round 3 plates, events.json order |
| `contact_sheet_before_1x.png`, `contact_sheet_before_2x.png` | The same 26 as round 2 shipped them |
| `before_after/<event_id>_2x.png` | One pair per plate at 2x: round 2 left, round 3 right (every plate changed) |
| `palette_census.md` | Per plate: colours, ramps, accent, off-palette, orphans, checkers, N8, F3, F5, F6, H, mean luma, edge seam |
| `ingame_3x_*.png` | 1920 x 1080 window (3x) |
| `ingame_1x_*.png` | The 3x shots sampled back to 640 x 360 (each game pixel is a 3 x 3 block at 3x, so this is the game at 1x; text is sampled, not re-rendered) |
| `padbot_event_gamepad_3x.png` | `a1_candle_shrine` as the pad bot reached it in a real run (gamepad glyphs in the hint bar, the footer at the strip's left end) |

In-game shots: Act 1 `a1_leaking_cask`, Act 2 `a2_bell_chamber` (drip motes running), Act 3
`a3_forged_chit`, Tale `smiths_mark` (Coalhand Lantern), and `a1_rat_dice` with the Charm check's roll
panel open (the act line under the title is hidden). Command:
`--route=event --demo --event=<id> --act=<n> [--tale=<id>] [--auto=<option_id>] --shot=<png> --seconds=8 --shot-delay=6`
(4 s for the roll panel).

## Plates

- Source of truth: `assets/art/events/_wip/r3_plates.py` reads the round 2 plates (copied to
  `_wip/r3/before/`) and runs one recipe per plate, each naming the critic note it answers, then a shared
  finish: at most 16 colours per plate (same-ramp neighbours merge first, flames and accents protected),
  no cluster under 2 px, no orphan and no 2 x 2 checker anywhere. Rerunning it reproduces the shipped
  plates byte for byte.
- Surfaces: stone walls are laid as courses (11 x 5 bricks after `assets/art/backgrounds/act1/mid.png`,
  mortar one step darker, lit top row), floors as flagstones in perspective, barrels and posts as staves,
  cloth and velvet as long folds; warm lamp pools stay warm, everything outside them is cooled to the
  Neutrals. The worst four the brief named: the dice wall, the leaking cask (redrawn as a lying cask with
  13 staves, four hoops, a tap and a drawn leak running to a Wine pool), the ratcatcher's wall and his
  upside-down face, and the grey block left of the brewer's barrels.
- `smiths_mark` (Tale pillar): repainted on the grid. The whole pillar stands in the colonnade, shaded as
  a drum lit from above (T5 band in the upper third only, C1 at both sides), drum joints and the three
  rows of paired 3 x 6 notches bow 4 px round it, each notch a Deep groove with a T6 lower lip; a broken
  T6 waterline, a reflection that breaks up with depth, mist strands, and one warm Coalhand lantern glint
  (Gold over Flame, master ramp, no Hearthlight).
- `a2_bell_chamber`: water taken down to Ink, reflections as sparse 2 px clusters under each bell, two
  staggered glints per bell, columns one step darker, the dashed line removed.
- `rat_court_audience`: the king's head redrawn as a rat (15 px tall, up to 26 px across with the ears and whiskers) with a widened Gold
  bottle-cap crown and a Bone rim; stray Blood removed (Blood is 0.10% of the plate, Wine 5.3%); the
  3 Ember red pixels left are the king's eye, a hostile tell (bible 4.3).
- `a3_forged_chit`: rebuilt from one new image (190 credits; prompt in `_wip/prompts/r3/`, raw in
  `_wip/raw/a3_forged_chit_r3_i2Vv.jpg`): no chandelier, the desk lamp is the one light, the ghost's head
  rests on his folded arm (Steel ramp, Frost rim on the crown) and his hand holds a Bone quill in the
  inkwell beside a stack of blank passes.
- Chandelier: removed from `a3_ysolde_token` (only its own gilt and flame pixels; the halo and statues
  keep their shapes) and `a3_forged_chit`; Spark taken to Gold in `a3_faceless_dealer`'s chandelier.
- Others: reliquary (lid and lock lit, an arm gripping a 2 px Pewter chain, bubbles), `a3_smiths_mark`
  (a 7 x 6 hammer glyph sunk in three links, the door taken down to Oak with Gold on its edge, F3 to F4),
  `song_drowned_hymn` (the cloned row broken up, the dark gap kept), `grooms_toast` (Frost rim on the
  figure, two plain table silhouettes behind), `brewer_barrels` (Wendel pinned under a cask), the Act 3
  Bone and Pewter (cards, tokens, deeds, hands) held through the velvet pass.
- Flame points in `data/balance/ui.json` `ui.events.plate_lights` follow the art: `a3_forged_chit` now
  the desk lamp (41, 77), `a3_ysolde_token` none (its chandelier is gone), `any_lost_verse` (187, 78)
  for the shortened candle.
- Census (`palette_census.md`): every plate is master plus at most one accent, 16 colours or fewer, no
  orphans, no checkers, no Candle on Act 3 plates, edge seam 0.21 or less. Result: all plates pass.

## Names (bible 8.4)

Plates are now `assets/art/events/ui_event-<event id with hyphens>_256x192.png`; the two Smith's Mark
plates are `ui_event-tale-smiths-mark-pillar_256x192.png` and `ui_event-a3-smiths-mark-chain_256x192.png`.
`EventArt.file_name` builds the name (unit tested); `_wip/plate_names.py` mirrors it for the scripts.
Flame points stay keyed by event id.

## Page

- One dried ale ring, open at its upper right, off the page's axis at (584, 298) (`EventPageDressing`).
- The act line hides while the roll panel is open and returns when it closes (`EventPageLayout.act_line_visible`).
- The description column starts level with the plate's top edge in every layout (`EventPageLayout.text_column`).
- Footer: HP as text, the HUD's coin icon before the gold, and Luck as the HUD's horseshoes (filled, then
  empty sockets up to the cap), at the strip's left end so the key hint bar keeps the right half.
- Text uses theme type variations only (`LabelInk*`, `LabelMicro`, `LabelHeading`, `Label`); no font or
  font size is set in the events code.
