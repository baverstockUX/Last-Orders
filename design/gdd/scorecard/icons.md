# Icons lane: build, bond and wager art (round 7)

Owner: lane icons. Critique: `production/qa/evidence/scorecard/critics/icons-round6.md`.
Evidence: `production/qa/evidence/scorecard/round7/icons/` (`contact_sheet_1x.png`, every
item at 1x on Soot, its 4x copy, and per-item 4x crops in `items/`).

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
2. Ill Omen is an iron horseshoe heels down (flared heels, Ink nail holes)
   with an Arcane drip. No glyph may match a real-world mark: never an
   arrow on a circle, a box with an antenna, a lone diagonal blade shape,
   a bare arch, a gravestone or an Ink "X" (the failure cross, 4.3). Each
   look-alike was sketched in 2 or 3 silhouettes and the one that cannot be
   misread at 1x kept (Dear Merchants: round coin level with the shaft top
   of an up arrow; Cold Hearths: a fireplace wider than tall with two flat
   logs crossing at one end and a curved wisp from the chimney side;
   Blood-Ink Quill: quill in a blood inkwell; Quake Gauntlet: a fist
   knuckles down, 4 vertical finger lobes with Ink between, the thumb
   across their front, under a short 3 px cuff (never a long arm, which read
   as a robot arm, and never horizontal stripes on a dome, which read as a
   beehive) over a 1 px cracked ground line; Loose Cobble: a short stone with a faceted
   domed top (never a flat block, which read as a stapler, and never a straight wide
   base, which read as a hat brim beside the Kettle Helm); Berserker's Knot: an
   overhand loop, not a long rope; Lean Purses: a tied money sack with a
   Honey rim and its last coin falling clear; The House's Cut: two D-shaped
   coin halves tilted apart by a diagonal knife (never two plump halves
   round a stem, which read as a pumpkin); Thick Hides: a hide pulled to
   4 Ink pegs on cords, no head or tail (never a turtle)).
   Every wager glyph is checked on the oak list row as well as on Soot:
   an Ink outline on every outer edge and a light rim where its body is
   brown or grey.
3. No two icons share a drawing: the travel-light feather (down feather,
   Honey shaft, tip up-left, motion ticks) is not the Blood-Ink Quill.
4. Set-rule card: two lines (rule title in the family colour, one short
   effect line in Candle), as wide as the badge (min 112 px), for
   `ui.build_badge.news_s` seconds. No tier number: the pips count tiers.
   Hovering the badge shows every set rule in full (tooltip).
5. Tier-up flourish: the badge rim flashes solid Candle (outer and inner
   rim, Soot fill kept; never a translucent fill, which mixes to Pewter, the
   fumble colour) and a four-ray burst lights the new pip (Spark centre,
   Gold rays, Candle tips past the pip edge).
6. No "+" shape on any icon (4.3 reserves it for heals): the lockpick hole
   is a round 2 x 2 Ink hole, Champion Escort carries the elite star.
7. Empty bond pips are Dusk with a Pewter outline; full ones carry foam.
8. Every coin (Purse emblem, Dear Merchants, the Cobble, Lean Purses) is
   Gold F5 with a Honey rim, a Spark glint where there is room and an Ink
   outline; no coin or elite star is shaded with Flame F4.
9. The Fumbler emblem is the natural-1 d20 of art bible 7, drawn like the
   dice tray d20: point-up hexagon with 2 vertical sides and 2 px slope
   steps, a Pewter triangle face (Umbra edge on its shaded side), facets in
   Bone, Ash and Dusk, a 1 x 5 px Soot "1" with a 1 px flag and an Ink
   crack corner to corner through it; the 12 px emblem keeps the hexagon,
   the face line and the crack and drops the numeral.

## Edge Cases

- A family or tier with no `ui.build_badge.cards` entry falls back to the
  rule's own name (text before a colon) and the rest of the rule.
- Reduced motion: the card fades in instead of swinging; reduced flashing
  keeps only the 1 px outer Candle outline of the flash.

## Tuning Knobs

- `data/balance/ui.json` `build_badge.news_s` and `build_badge.cards.<family>.<tier>`.
- `BuildBadge.CARD_MIN_W`, `FLASH_S`, `SPARK_S`.

## Acceptance Criteria

- `python3 tools/builds/relic_icons.py --check` reports no flagged file.
- `tests/unit/builds/build_cards_test.gd`: card text is two short lines for
  every family and tier, and carries no tier number.
- Debug capture: `builds_bench.tscn -- --mode=hud --badge-flash-hold=1.0`
  shows the flash and burst in `hud_flourish.png`; add
  `--hud-relics=loose_cobble,apprentices_slip` for a Fumbler badge.
