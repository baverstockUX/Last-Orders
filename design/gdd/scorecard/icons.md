# Icons lane: build, bond and wager art (round 3)

Owner: lane icons. Critique: `production/qa/evidence/scorecard/critics/icons-round2.md`.
Evidence: `production/qa/evidence/scorecard/round3/icons/`.

## Overview

Pixel art for the build relics (`tools/builds/relic_icons.py` writes
`assets/art/icons/relics/`), the build family emblems and the set-rule card
(`src/ui/hud/build_badge.gd`), keepsake icons, the travel-light feather and
the bond tankard pips (`src/meta/bonds/bond_glyphs.gd`) and the House Stakes
wager glyphs (`src/meta/stakes/stakes_icons.gd`). All hand-drawn on the
art bible 4.1 palette in the shared grid legend, Ink outline added.

## Detailed Rules

1. Colour meaning (art bible 4.3): Ember red only in crossing shadows
   (Berserker's Knot, under 10%), never as a main tone. Family frames use the
   `colour` in `data/balance/builds.json` (Bruiser Flame, Fumbler Pewter).
2. Ill Omen is the HUD luck horseshoe turned heels down with an Arcane drip.
3. No two icons share a drawing: the travel-light feather (down feather,
   Honey shaft, tip up-left, motion ticks) is not the Blood-Ink Quill.
4. Set-rule card: two lines (rule title in the family colour, one short
   effect line in Candle), as wide as the badge (min 112 px), for
   `ui.build_badge.news_s` seconds. No tier number: the pips count tiers.
   Hovering the badge shows every set rule in full (tooltip).
5. Tier-up flourish: one Candle flash on the badge and a four-ray burst on
   the new pip (Spark centre, Gold rays, Candle tips past the pip edge).
6. Empty bond pips are Dusk with a Pewter outline; full ones carry foam.

## Edge Cases

- A family or tier with no `ui.build_badge.cards` entry falls back to the
  rule's own name (text before a colon) and the rest of the rule.
- Reduced motion: the card fades in instead of swinging; reduced flashing
  keeps only the 1 px Candle outline of the flash.

## Tuning Knobs

- `data/balance/ui.json` `build_badge.news_s` and `build_badge.cards.<family>.<tier>`.
- `BuildBadge.CARD_MIN_W`, `FLASH_S`, `SPARK_S`.

## Acceptance Criteria

- `python3 tools/builds/relic_icons.py --check` reports no flagged file.
- `tests/unit/builds/build_cards_test.gd`: card text is two short lines for
  every family and tier, and carries no tier number.
- Debug capture: `builds_bench.tscn -- --mode=hud --badge-flash-hold=1.0`
  shows the flash and burst in `hud_flourish.png`.
