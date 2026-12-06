# Icons, round 2: notes

Lane: Icons. Scope: the 64 item icons at 24 px and the 32 HUD relic icons
at 16 px, against both round 1 verdicts
(`production/qa/evidence/art/critic-icons-wave1-r1-A.md` and `-B.md`).

## Method

Every pixel is hand-authored. Each icon is a character map in
`assets/art/icons/_wip/specs/*.py`, rendered by the material-map renderer
`assets/art/icons/_wip/scripts/pix.py` (letters name materials, each
material is a 5-tone ramp on the master palette, the renderer adds the
1 px Ink outline). No image model was used this round and no AI pixels
ship. Image credits used: 0.

New this round:

- The 16 px HUD icons are drawn at 16 px, one map per relic, in
  `_wip/specs/hud16.py`. Nothing is downsampled. `export.py` refuses to
  export if a relic has no 16 px drawing.
- `pix.py` renders any square size (`size` in the spec, default 24).
- The gold ramp's highlight is now Straw W6, not Candle N8, so gold on a
  non-crit item can no longer carry Gold, Spark and Candle together.
- Tooling: `census.py` and `census_dir.py` (colours, palette entries,
  the trio, Ember red, edge pixels, single-pixel specks), `prev.py`
  (work previews at 8x, 3x and 1x on Soot, Dark oak and Parchment),
  `swap.py` (replace one numbered spec block), `round2_sheets.py` (this
  folder's sheets and census).

Rebuild: `python3 assets/art/icons/_wip/scripts/export.py`, then a Godot
import. Rebuild this folder:
`python3 assets/art/icons/_wip/scripts/round2_sheets.py production/qa/evidence/art/icons/round2 <round 1 icons> <round 1 census json>`.

## Files in this folder

- `contact_24_1x_*.png`, `contact_24_4x_*.png`: all 64 icons at 24 px, in
  data-file order (relics, perks, consumables, spells, weapons), on
  Soot, Dark oak and Parchment.
- `contact_16_1x_*.png`, `contact_16_4x_*.png`: the 32 HUD relic icons
  at 16 px, same backgrounds.
- `index_labelled.png`: every icon at 3x and 1x with its name; relics
  show the 16 px drawing beside the 24 px one.
- `before_after_redrawn.png`: round 1 (left) against round 2 (right) at
  4x and 1x, for every icon the critics named, the look-alike pairs, the
  palette fixes and the other icons redrawn this round.
- `census.md`: palette and colour-count census for all 96 files, with
  the round 1 figures beside the round 2 figures.
- `ingame/`: real screens at 1920 x 1080 and a `_1x` copy at 640 x 360
  (one sample per 3 x 3 block, so the pixel art is exact and the HD text
  is coarser than on screen).
  - `hud_relic_strip_a`, `_b_overflow`, `_c`: the HUD relic strip in a
    real combat room, all 32 relics across the three shots (shot b has
    12 relics and shows the `+3` overflow). `hud_relic_strips_crop_2x.png`
    crops the three strips side by side.
  - `merchant`: shop tiles with item art.
  - `treasure_relic`, `treasure_relic_and_scroll`: treasure offers.
  - `levelup_perk_cards`, `levelup_boss_relic_cards`: level-up perk cards
    and the boss relic Spoils cards.
- `patches/hud_bench_relics_preview.diff`: a scratch-only change to the
  Combat HUD lane's debug bench that lets it take a relic list. It was
  applied in a scratch copy of the project, never in the repo; the HUD
  code in the shots is the repo's own. The merchant, treasure and
  level-up shots use the repo's own debug routes, unpatched.
- `tests/watched_fail_on_round1_icons.log`: the six new art-rule tests run
  against the round 1 icons (41 failures across all six).

## Census (summary, full table in census.md)

- 96 files: 0 pixels off the master palette, 0 pixels with partial alpha,
  at most one accent ramp per icon.
- 16 px icons over 8 colours: none (round 1: nine).
- Gold, Spark and Candle together: only `perk-brutal-critical` (a crit
  item). Round 1: 17 non-crit files.
- Ember red F3: only `perk-iron-constitution` (the heart) and
  `perk-silver-tongue` (the lips), as object colour on perks. None on
  spells, weapons or player effects.
- Opaque non-Ink pixels on the canvas edge: none (round 1: ten files).

## Tests

`tests/unit/icons/icon_art_rules_test.gd` (new) reads the shipped PNGs and
checks: HUD icons at 8 colours or fewer; nothing but Ink on the canvas
edge; the gilded trio only on crit items (read from `crit_range`,
`crit_damage_bonus`, `crit_range_vs_burning` and `on_crit` in the data);
no Ember red on spells or weapons; the Shortsword has no gold; the Loaded
Die is not gold. All six failed on the round 1 icons (log in `tests/`)
and pass on round 2. Icons folder: 29 test cases, 0 failures.

Full suite (`-a res://tests`, run once at the end): 1146 test cases, 117
suites, 1 failure, 0 errors. The failure is
`tests/unit/run/cutaway_layout_test.gd`
`test_passages_cross_no_other_chamber` ("act 1: a1r6n2 > a1r7n0 runs
through a1r6n1"), a run map file outside this lane. Summary in
`tests/full_suite_summary.log`.

## Critic fixes

### Critic A, must fix

1. Trio off non-crit icons: done. Whetstone sparkle removed, the chip is
   now a notch and a flying chip; spectacles lens glints are Ice C6;
   every gold glint is Straw W6; Firepot and Oak Staff glints are Spark.
2. Cropped outlines: done. Every icon keeps a 1 px margin; Blink
   floaters removed (Blink redrawn).
3. Loaded Die: done. Bone d20 with "20" in Soot and an Ash and Ink lead
   plug; at 16 px a Bone hex and the plug, no numeral. The HUD's Luck
   tokens are now horseshoes (Combat HUD lane), visible in the strip
   shots.
4. Bent Copper Penny, 24 and 16: done. Clean copper ramp, no specks, the
   bend is in the silhouette (a folded-over corner, lit and turned away
   halves), distinct from the Twin-faced Coin at 16 px.
5. Hal's Lantern, 24 and 16: done. Round brass lantern with a ring handle,
   glass globe, ribs, candle stub and Spark flame; no Candle white.
6. Drowned Hymnal, 24 and 16: done. Upright book, spine with two bands,
   page block on the right, Gold note, two Ice drips; tan top removed;
   16 px at 8 colours.
7. HUD icons under 8 colours: done, all 32 redrawn at 16 px.
8. Firebolt: done. No F3, Spark core, Flame body.
9. Shortsword: done. Steel guard and pommel, cloth grip with Honey wraps.
10. Fate's Favour and Graceful Recovery: done. Fate's Favour is a shield
    with two d20s, one greyed as the dropped roll (the advantage look the
    game's roll UI uses), the other Bone. Graceful Recovery is the
    Pewter and Ash fumble d20 with an Ink crack and a diagonal Honey
    bandage.
11. Arcane Echo against Blink: done. Blink shows movement (ghost ring,
    streaks, arrival burst); Arcane Echo is a top-lit orb with repeating
    arcs. Arcane Echo follows critic B's orb version, not a rune.

### Critic A, nice to have

1. Dark icons on Dark oak cards: done in lane (Ysolde's die, Collector's
   Ledger, Warhammer, Deep Reserves, Iron Knuckles lifted a step; Arcane
   Echo and Blink redrawn brighter). The merchant and treasure cards now
   have a dark inset behind each icon (Screens lane), visible in the shots.
2. Unoutlined sparkles: done (lozenge, Shrug It Off, Deep Reserves, the
   heart's strays).
3. Lozenge as a wrapped sweet: done.
4. Stat colour cues: done (Might F4 wrap on the knuckles, Finesse C5
   laces on the boots, Wits A2 bridge on the spectacles, Charm W5 paper
   on the lozenge).
5. Croupier's Marked Card: done (clean diamond, Gold nick on the edge).
6. Edric's Signet: done (a tower crest).
7. Look-alike pairs: done (ruled ledger page with a coin stack; flagon
   as a lidded jug with a spout; ring against signet).
8. Ember Vow end caps: done (half-unrolled with a rolled end and curl).
9. Weighted Die at 16 px: done (hand-drawn hex, three facet tones, lead
   lump). The numeral is dropped, as critic B asked.
10. Healing Draught heal "+": done (L3 "+" on a cork tag).
11. Frost Nova core: done (Ice diamond, Candle centre pixel).
12. Key light: not done. The set stays lit from the top left; the
    bible owner is asked to rule (below).

### Critic B, must fix

1. Non-reads: done for Hal's Lantern, Rattling Cup (upright, two dice,
   rattle ticks; 16 px with a gap between die and cup), Ember Vow,
   Bent Copper Penny (with a face on the 16 px Twin-faced Coin),
   Kerchief against Card, Blink against Arcane Echo, Graceful
   Recovery, Old Hand (side-on pinching hand). Ward: done as a heater
   shield filled with a Honey hex lattice rather than a bubble; Fate's
   Favour: done as dice and shield (critic A's idea) rather than a
   spindle.
2. HUD set redrawn: done. All at 8 colours or fewer; Weighted Die,
   Leaky Coin Purse (coins drop from a hole), Collector's Ledger (clasp
   and page edge) and Iron Knuckles (round holes) redrawn as asked.
   Single-pixel noise reduced (Tavern Tankard 18 to 12, Debtor's Chain
   10 to 5, Collector's Ledger 10 to 5), not cleared.
3. Clipped outlines: done.
4. Trio: done. Gambler's Thumb Ring and Eagle Eye are crit items, but
   their glints are Straw now too.
5. Red to the enemy: done (Firebolt, Spear tassel in Honey, Deflection).

### Critic B, nice to have

- Whetstone cool blue-grey with a notch and a flying chip: done.
- Hymnal spine bands: done. Drowned Teal on a UI icon: needs a ruling.
- Heart of the Hearth glowing core: done.
- Steady Grip as a wrapped hilt with strap ends: done.
- Light Feet with the wing dominant: done.
- Flagon, Healing Draught, Mana Tonic (liquid through the glass): done.
- Contrast on Warhammer, Ysolde's die, Deep Reserves: done.
- Interior lines in W1, not Ink (glove fingers, purse neck): done.
- Eagle Eye feather marks: done.
- Lighting: not done, needs a ruling.
- Shortsword: done.
- Visual weight to a common long axis near 21 px: not done as a pass.
  The long axis now runs 20 to 24 px (most at 22 or 23).

## Outside this lane

- Art bible amendments for the bible owner: a row in section 7 for the
  24 px shop and offer icons; a crit-item exception in 4.3 for the
  gilded trio; an optional variant field in 8.4 for icon file names; a
  ruling on Drowned Teal on the Drowned Hymnal icon; a ruling on the
  top-left key light for UI icons.
- Merchant (Screens lane): long names wrap past the card edge, for
  example "Gambler's Thumb Ring" in `ingame/merchant_1080.png`.
- Seen fixed by other lanes since round 1: HUD Luck tokens are horseshoes;
  merchant and treasure cards have a dark inset behind icons; the
  treasure scroll text names the spell it replaces.

## Open issues

- Iron Constitution and Silver Tongue keep F3 as object colour (a heart
  and lips). Neither critic flagged them; the rule test only bars red on
  spells and weapons.
- Fate's Favour's two dice are small at 24 px.
- The Loaded Die and the Weighted Die are both Bone hexes at 16 px,
  told apart by the plug against the outside lump, as both critics
  directed.
- The coverage and rules tests read `res://data` files directly.
