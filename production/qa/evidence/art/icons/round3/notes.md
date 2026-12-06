# Icons, round 3: notes

Lane: Icons. Scope: the must-fix list from the round 2 verdicts
(`production/qa/evidence/art/critic-icons-r2-A.md` and `-B.md`), the
Silver Tongue redraw (decision 9), and the colour economy (at most 10
colours on a 24 px icon, at most 8 on a 16 px icon, Ink counted).

## Method

Every pixel is hand-placed. Round 3 adds hand-drawn grids next to the
round 2 material maps: a spec with `art=[rows]` is drawn cell by cell in
the legend of `assets/art/icons/_wip/scripts/grid.py` ('1' to '8' N1 to
N8, 'a' to 'f' W1 to W6, 'A' to 'F' F1 to F6, 'g' to 'l' C1 to C6, 'm' to
'o' L1 to L3, 'p' to 'r' A1 to A3, 'G' to 'L' H1 to H6, 'M' to 'R' V1 to
V6, 'S' to 'X' T1 to T6; '.' is clear and outlined, ',' is a hole that is
never outlined). The renderer adds the 1 px Ink outline. No image model
was used. Image credits used: 0.

The round 3 specs live in `assets/art/icons/_wip/specs/round3/` and load
after the round 2 files, replacing entries with the same key:

- `perks_r3.py`: Silver Tongue, Fate's Favour, Graceful Recovery, Old Hand,
  Light Feet, Keen Edge, Arcane Echo, Quick Study (gutter), Shrug It Off,
  Eagle Eye (crown highlight), Brutal Critical (ray tips, core).
- `relics_r3.py` (24 px) and `hud16_r3.py` (16 px): Bent Copper Penny,
  Wine-Stained Kerchief, Steady Grip, Collector's Ledger, Cellar Lantern,
  The Loaded Die, Weighted Die, Ysolde's Shaved Die, Hal's Lantern,
  Dicer's Glove, Twin-Faced Coin, Choir Tuning Fork, Debtor's Golden Chain,
  Iron Knuckles, Drowned Hymnal, Bottomless Flask, Chipped Whetstone, and
  the 16 px Rattling Cup.
- `items_r3.py`: Blink, Firebolt, Flagon Ale, Firepot, Cask of Healing Ale,
  Ward, Warhammer, Twin Daggers, Spear.
- `z_economy_r3.py` (named to load last): icons whose rarest tones were
  folded into a neighbour to reach 10 colours, and rims lifted one step on
  the top and left (Healing Draught, Mana Tonic, Chipped Whetstone, Last
  Stand, Dicer's Glove).

Tooling added: `grid.py` (legend, dump, edit), `ring.py` (the ring
metric), `pix.render_art`, `export.load_all` (round 3 override order),
`round3_sheets.py` (this folder). Round 2 PNGs for the before and after
sheet are kept in `assets/art/icons/_wip/r2_before/` (gdignored).

Rebuild: `python3 assets/art/icons/_wip/scripts/export.py`, then a Godot
import. Rebuild this folder's sheets:
`python3 assets/art/icons/_wip/scripts/round3_sheets.py production/qa/evidence/art/icons/round3 assets/art/icons/_wip/r2_before`.

## Files in this folder

- `contact_24_1x_soot.png`, `contact_24_4x_soot.png`: all 64 icons at
  24 px on Soot, in data-file order (relics, perks, consumables, spells,
  weapons).
- `contact_16_1x_soot.png`, `contact_16_4x_soot.png`: the 32 HUD relic
  icons at 16 px on Soot.
- `contact_24_1x_cards.png`, `contact_24_4x_cards.png`: every 24 px icon in
  the real 32 px inset slot (`ui_panel-inset_normal_32x32.png`) on a
  nine-sliced kit card frame (relics by rarity, everything else common).
- `index_labelled.png`: every icon at 3x and 1x with its name; relics show
  the 16 px drawing beside the 24 px one.
- `before_after_redrawn.png`: round 2 against round 3 at 4x and 1x for all
  47 icons whose pixels changed (63 files), relics at both sizes.
- `census.md`: colours and ring for all 96 files, round 2 beside round 3.
- `ingame/`: real screens at 1920 x 1080 and a `_1x` copy at 640 x 360
  (one sample per 3 x 3 block).
  - `hud_relic_strip_a`, `_b`, `_c`, `_d_overflow`: the HUD relic strip in
    a real combat room, all 32 relics across the four shots (d has 12 and
    shows the `+3` overflow). `hud_relic_strips_crop_2x.png` crops the four
    strips.
  - `levelup_perk_cards_*`: the level-up perk cards, all 18 perks across
    seven shots (`_default` is the gallery's own set; `_1_silver_tongue`
    shows Silver Tongue, Fate's Favour and Graceful Recovery).
  - `spoils_boss_relic_cards_*`: boss relic Spoils cards (Silver Tongue
    Lozenge and The Loaded Die; Ysolde's Shaved Die and the Weighted Die;
    Hal's Lantern and the Drowned Hymnal).
  - `merchant_seed1`, `3`, `4`, `5`, `6`: shop tiles (demo runs with
    different seeds) showing Flagon Ale, Firepot, Healing Draught, Mana
    Tonic, the Ward, Blink and Frost Nova scrolls, the whetstone service
    and many relics at 24 px.
  - `treasure_seed2_relic_and_scroll`, `treasure_seed24_twin_daggers`,
    `treasure_seed26_spear_and_ward`, `treasure_seed15_oak_staff`: opened
    chests with relic, scroll and weapon offers.
- `patches/`: scratch-only changes used for some shots, applied in a copy
  of the project under /tmp and never in the repo:
  `hud_bench_relics_preview.diff` (the round 2 patch: the HUD bench takes a
  relic list), `screens_gallery_options.diff` (the screens gallery takes
  `--options=` for its level-up cards), `treasure_all_weapons.diff` (a
  treasure chest may offer weapons the demo profile has not unlocked).
  The merchant shots use the repo's own `--route=merchant --demo --seed=N`.
- `tests/icons_folder.log`, `tests/full_suite_summary.log`.

## Not shown in a real screen

Firebolt (the demo run's own spell, so it is never offered), the Cask of
Healing Ale (excluded from the merchant; it comes from a tale) and the
Warhammer (no chest in 28 seeds offered it) appear only in the contact
sheets, the card-frame sheet and the before and after sheet.

## Census (summary, full table in census.md)

- 96 files: 0 pixels off the master palette, 0 pixels with partial alpha,
  at most one accent ramp per icon (only Ysolde's Shaved Die uses one:
  Velvet V2 to V5).
- 24 px icons over 10 colours: none (round 2: 15, the highest 13). 16 px
  icons over 8 colours: none.
- Gold, Spark and Candle together: only Brutal Critical (a crit item).
- Ember red F3: only Iron Constitution (53 px, the heart), as object
  colour on a perk, in line with the Ember red HP bar (decision 3).
  Silver Tongue no longer uses it.
- Opaque non-Ink pixels on the canvas edge: none.
- Ring (first ring inside the outline at 3:1 or more against Soot):
  lowest 46% (round 2: 0%), median 64% (round 2: 61.5%). Under 50%:
  Arcane Echo 46%, Ysolde's Shaved Die 48% and 46% (16 px), Gamblers'
  Thumb Ring 49%, Tavern Tankard 16 px 46%, The Loaded Die 16 px 47%,
  Chipped Whetstone 16 px 47%.

## Tests

`tests/unit/icons/icon_art_rules_test.gd`:

- `test_loaded_die_is_not_a_gold_d20` is replaced by
  `test_loaded_die_is_gold_and_weighted_die_is_not`: the Loaded Die has a
  Gold face at both sizes and the Weighted Die has no Gold or Spark, so the
  two dice tell apart in the HUD strip (critic A, fix 3).
- New `test_card_icons_have_at_most_ten_colours`: every 24 px icon uses at
  most 10 colours, Ink included.

Icons folder: 30 test cases, 0 failures. Full suite (`-a res://tests`, run
once at the end): 1381 test cases, 143 suites, 2 failures, 0 errors, both
outside this lane: `tests/unit/ui/ui_format_test.gd`
`test_auto_ui_scale_uses_the_body_role` (expected 100, was 125) and
`tests/unit/rooms/room_overlay_layout_test.gd`
`test_overlay_text_is_outlined_world_text_at_role_sizes` (expected 3, was
0). Summary in `tests/full_suite_summary.log`.

## Must-fix list

1. Silver Tongue: a closed smirk in Blood and Wine with a Flame highlight,
   no teeth, no tongue, no Ember red; a silver four-point twinkle (Bone and
   Pewter with a Candle centre) above the raised corner, a Candle and Bone
   glint on that corner and a Honey (Charm) twinkle.
2. Misread icons:
   - Bent Copper Penny: a coin bent down a Char crease. The near half
     faces the viewer in Flame with a Gold glint on the upper-left rim, a
     Dark oak inner rim, Oak shading on the lower right and a stamped crown
     (24 px only); the far half turns away in Tan, Oak and Dark oak.
   - Wine-Stained Kerchief: a Bone linen triangle with a Candle hem and
     Pewter stitches along the top, the back layer in Pewter down the right
     side, and a round Blood blot edged in Wine with one drip; no tails at
     the canvas edge.
   - Steady Grip: a sword hilt at the weapons' 45 degree angle: a grip
     wrapped in Tan, Oak and Dark oak, a Bone and Pewter crossguard and
     blade stub, a Pewter and Ash pommel and, at 24 px, a Honey strap loop
     below the pommel.
   - Collector's Ledger: a clean Honey page block with Tan lines on
     alternate rows, no ragged edge.
   - Fate's Favour: one heater shield with a small Gold and Spark d20
     emblem.
   - Graceful Recovery: the fumble d20 (Pewter and Ash facets) with a
     Soot "1" on the Bone face, an Umbra crack across the face (not Ink)
     and a short plaster across the crack in Bone and Candle with Honey
     wrap marks; a lit Pewter rim on the top and left.
   - Old Hand: a weathered open palm, cupped, holding a Bone d20; thumb
     raised on the left, fingers up with Oak knuckle creases, a grey wool
     cuff; no single-pixel flecks.
   - Light Feet: the Finesse feather as the subject, a long diagonal plume
     (Candle and Bone lit vane, Pewter shaft, Frost shadow vane) with three
     Candle motion dashes behind it; no shoe (the Soft-soled Boots are the
     boot).
   - Keen Edge: steel blade in N6 and N5 with a Candle cutting edge, a short
     hilt and crossguard, one 2 x 2 glint.
   - Blink: the key is gone. A 10 x 10 four-point star (A3 body, 2 x 2
     Candle core) and three shrinking A2 afterimage blobs lit A3 on the top
     left, A1 only inside.
   - Firebolt: round head, Spark hot point centred on (15, 5) to (16, 6) in
     a Gold body, the rear split into three Flame tongues with transparent
     notches, two embers, no Oak. The hot point is Spark, not Candle:
     Candle with Gold and Spark is the d20 trio, which Principle 2 keeps for
     crit items and the trio test enforces.
   - Ward: a symmetric shell with a regular honeycomb (Tan walls on Straw),
     a Honey rim and one Candle glint.
   - Arcane Echo: arcs in A2 and A3 with one shared line between them, one
     2 x 2 Candle highlight on the orb.
   - Flagon Ale: a pewter flagon lifted to N6 and N7 with N8 highlights, an
     open lid, a Gold and Honey ale surface and a Candle foam cap spilling
     over the lip with one drip.
   - Firepot: a clay pot with a neck and lip, a Bone rag stuffed in it, and
     a 7 x 7 flame (Spark core, Gold body, Flame tips).
   - Cask of Healing Ale: hoops from Dusk N4 to N6 and N5; a crisp 5 x 5 L3
     cross centred on (8, 12) with L2 on its lower and right edges.
   - Warhammer: no Umbra streak; a block head (N7 top edge, N6 body, N5
     underside), a flared Candle and Bone striking face, a short back spike,
     an Oak haft with a leather wrap and an N6 and N5 pommel.
   - Rattling Cup 16 px: an upright Tan and Oak cup whose mouth is wider
     than its base, one Dark oak lip line, a cube die above it (N8 top, N7
     front, N6 side, N2 pips) and two Bone rattle strokes. The 24 px
     cup keeps its round 2 shape (four N6 pixels folded into N5).
   - Cellar Lantern: frame and cap lifted to N6 and N7, handle ring N6.
3. Dice: The Loaded Die has a Gold central face (F5 with an F6 apex) at
   both sizes, no Soot dirt; the Weighted Die's lead weight is N6 and N5
   with an N7 highlight and N4 only underneath, one pixel larger;
   Ysolde's die is Velvet V2 to V4 with V5 only as a 1 px rim on the top
   edges and a continuous Gold triangle (24 px) or 45 degree triangle
   (16 px).
4. Interior lines in the local dark tone, holes transparent: Hal's Lantern
   mullions, Dicer's Glove finger lines (W1), Quick Study gutter (W2),
   Twin-Faced Coin seam (W1, stitches kept), Choir Tuning Fork tine gap,
   Debtor's Golden Chain link holes, Iron Knuckles finger holes.
5. Light first ring for the Soot slot: Cellar Lantern, Shrug It Off (rim N5
   and N6 with an N7 arc, 2 x 2 boss highlight), Cask hoops, Warhammer head
   and pommel, Bottomless Flask (shoulder N7, fill N5), Eagle Eye (W5 crown
   run). Speckle removed on Chipped Whetstone, Collector's Ledger, Old
   Hand, Light Feet and Shrug It Off (planks merged into two lines).
6. Drowned Hymnal repainted from the Drowned Teal ramp to the master cool
   ramp (C2 to C6), both sizes.

Nice to have, done: Twin Daggers with blades shorter than the Shortsword's
and wider brass guards; Spear with a 3 px leaf head and a Candle edge;
Brutal Critical with Spark ray tips and a Candle core.
