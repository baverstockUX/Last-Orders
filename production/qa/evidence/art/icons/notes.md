# Item icons: evidence notes (Icons lane, polish push 2026-12-06)

## What was made

64 item icons, one per id in the five content files, drawn at 1x for the
640 x 360 grid:

| Kind | Count | 24 x 24 | 16 x 16 (HUD) |
|---|---|---|---|
| Relics (`data/relics.json`) | 32 | yes | yes |
| Perks (`data/perks.json`) | 18 | yes | no |
| Consumables (`data/consumables.json`) | 5 | yes | no |
| Spells (`data/spells.json`) | 4 | yes | no |
| Weapons (`data/weapons.json`) | 5 | yes | no |

Only relics get 16 px files, because the HUD relic strip is the one place
that draws an item smaller than a card. Everything else shows the 24 px art.

Files: `assets/art/icons/<kind>s/icon_<kind>-<id with hyphens>_<size>x<size>.png`
(art bible 8.4 naming). 96 PNGs in total, imported lossless with no mipmaps.

## Method

1. Four ElevenLabs concept sheets (model gpt-image-2.5-sunburst, one
   generation each, 190 credits each, 760 credits in all) gave silhouettes
   and ideas. They are kept in `assets/art/icons/_wip/raw/` for provenance
   and are not shipped (`_wip` has a `.gdignore`).
2. Downscaling the sheets straight to 24 px was muddy (posterised paint,
   lost detail, blues drifting to arcane purple), so no AI pixel ships.
   Every icon is hand-authored as a 24 x 24 material map: one letter per
   pixel for the material, a shading mode per region (bevel, round,
   cylinder, flat), and hand-placed pixel overrides for detail.
3. A small renderer (`_wip/scripts/pix.py`) turns each map into pixels:
   each material is a five-step ramp from the master palette, light comes
   from the top left, and a 1 px Ink outline is added outside the
   silhouette (art bible 8.2). Interior lines use the darkest tone of the
   local material.
4. The 16 px HUD relics are made from the 24 px art: the outline is
   stripped, the art is reduced to 14 x 14 by an area-weighted vote per
   pixel, then outlined again (`_wip/scripts/small.py`).
5. `_wip/scripts/export.py` renders every spec into the repo and checks
   each icon: every pixel on the palette, binary alpha, at most one accent
   ramp. The last run reported all 64 clean. Output is deterministic: the
   line tie-break was made order-stable, and the build was checked
   byte-identical under three Python hash seeds.

To rebuild: `python3 assets/art/icons/_wip/scripts/export.py`, then the
Godot import. Contact sheets: `python3 assets/art/icons/_wip/scripts/contact.py <out dir>`.

## Palette and rules

- Master palette everywhere. Six relics add one accent ramp each:
  H (hearth) for cellar_lantern, heart_of_the_hearth, the_loaded_die and
  hals_lantern; T (drowned teal) for drowned_hymnal; V (velvet) for
  ysoldes_shaved_die. No icon uses two ramps.
- Alpha is 0 or 255 in every file (also asserted by a unit test).
- Rarity is never baked in. The HUD slot frame, the card frame and the shop
  stripe show it.
- d20 language from art bible 7: hexagon, point up, central triangle face
  (weighted_die, the_loaded_die, ysoldes_shaved_die). Luck is the
  horseshoe (lucky_charm). Healing items carry the red draught or the
  Lichen cross only where the item heals.
- No D&D-owned names or symbols. Tabletop flavour comes from dice, cups,
  cards, ledgers and tavern kit.

## Wiring

In the repo (files this lane owns):

- `src/ui/icons/icon_library.gd` (`IconLibrary`): kind and id to texture,
  alias kinds (merchant and treasure names), `entry_texture` for shop
  entries that are not content items (luck token borrows the horseshoe,
  whet borrows the whetstone, a debt shows its relic), `draw` for code-drawn
  cards, and the PixelIcon glyph as fallback when a file is missing.
  Loaded icons are held in a static table: see "Bug found" below.
- `src/ui/hud/relic_icon.gd`: the HUD relic strip shows the 16 px art in
  a 20 x 20 slot (art bible 7). Relics with no art keep the old 16 px slot
  and monogram. Public API unchanged.
- `src/ui/common/pixel_icon.gd`: `make_texture` and `make_image` also
  take item keys such as `&"relic:weighted_die"`. Signatures unchanged.

Not reachable (owned by other lanes), so delivered as patches in
`patches/` (unified diffs against the repo files as they stood at the end
of this lane's work; apply with `patch -p1`):

| Patch | Screen | Change |
|---|---|---|
| `choice_card.diff` | level-up and boss relic cards | `icon_kind` and `icon_id` vars; the medallion draws the art and falls back to the vector glyph |
| `level_up_panel.diff` | level-up panel | sets `icon_kind` and `icon_id` for perk and boss relic cards |
| `merchant_screen.diff` | merchant tiles | 24 px icon left of the price, under the name, so names keep their full width; dimmed when sold |
| `treasure_screen.diff` | treasure offers | 24 px icon beside the name and tag rows; the body keeps its full width; dimmed when taken |

The patches were applied in a scratch copy of the project (outside the
repo) and run there; the "after" shots of those screens come from that
copy and are labelled `patched_preview`. The HUD shots also come from that
copy, where a preview-only hook in the autoplay bot handed the run eight
relics on its first map (the shipped HUD code is the repo's own; only the
test data differs).

Other places checked: the run results and the map's top bar show a relic
count only, the pause menu lists no items, and the event screen shows
outcome text lines, so none of them needed icons. Map chamber icons belong
to the Map lane. The merchant info panel and Godot tooltips are text only.

## Bug found while wiring

A texture loaded inside a `_draw` call and not kept anywhere is freed when
the call returns, because the resource cache holds weak references. The
draw command still points at it and the icon shows as a white square
(seen on the first patched level-up cards). `IconLibrary.texture` now holds
every icon it loads, so `IconLibrary.draw` is safe in any `_draw`. A unit
test asserts that two calls return the same texture.

## Evidence in this folder

- `contact_1x.png`, `contact_4x.png`: all 64 icons in data-file order on
  Soot (relics, perks, consumables, spells, weapons).
- `contact_1x_parchment.png`: the same on Parchment, for the light cards.
- `contact_hud16_1x.png`, `contact_hud16_4x.png`: the 32 HUD relics.
- `ingame/`: each screen at 1920 x 1080 as captured, plus a `_1x` copy
  at 640 x 360 (nearest, one sample per 3 x 3 block, so pixel art is exact
  and HD text is coarser than on screen).
  - `before_*`: the unpatched repo (autoplay): level-up glyphs, merchant
    tiles with no art, HUD with no relics.
  - `after_hud_relics*`: HUD relic strip with art, rarity frames and the
    overflow counter.
  - `after_levelup_perk*`: perk cards with art (patched preview).
  - `after_merchant*`, `after_treasure_offers*`: shop tiles and treasure
    offers with art (patched preview).
- `patches/`: the four diffs above.

## Seen in passing (other lanes)

- Treasure offers: a spell scroll's body reads "Replaces ." when the run
  has no spell yet (`treasure_screen.gd` builds it from `_run.spell_id`).
  Visible in `after_treasure_offers_patched_preview_1080.png`; not caused
  by the icon patch.

## Open issues

- The coverage test reads the five content files under `res://data`, as
  the brief asks; this goes against control manifest rule 36 (unit tests
  do no file I/O). It is the lane's only test that does.
- The level-up card scales to 1.06 on focus, so its icon is drawn at a
  non-integer scale while focused (slight nearest-neighbour shimmer).
- The HUD slot grows from 16 to 20 px when art exists. The strip cap and
  the overflow counter still work (nine shown plus "+2" in the shots).
- Spectacle arms (scholars_spectacles) and the snake eyes cord are lost
  at 16 px; both still read by shape.
