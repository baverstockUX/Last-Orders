# Screens: art round 3 fixes

Owner: lane screens. Source verdicts: `production/qa/evidence/scorecard/critics/screens-round2.md`.
Evidence: `production/qa/evidence/scorecard/round3/screens/`.

## Overview

One pass over every new screen of the scorecard push so each reads at 8/10 or better: one close-X
rule, one focus colour, plates behind every world label, keycaps for keys, fixed baselines on choice
cards, a stable map key, and a results page with no stray marks and no dangling separators.

## Detailed Rules

1. **Close X** (art bible 7): every modal the player may leave keeps the corner X, even beside a
   labelled exit. Exceptions: a card that must be answered (level up, Spoils, the Gentle Nights offer)
   and full-screen pages (results, recap). At 150% Text the settings X rides the frame's top rail.
2. **Focus** is a Candle outline everywhere (keepsake shelf included); Spark is never focus.
3. **Choice cards.** Rules text is held to the row's tallest and sits straight above its cost, so
   every cost starts on one baseline; a card with no stat mark keeps the mark's room; an empty
   footer takes no line; Skip is only as tall as its words, centred on the row. A focused card shows
   "Choose / Take" in the key hint strip (`key_hints.contexts.card_pick`).
4. **Map.** The Go button always says "Go". The legend is a "KEY" of every chamber kind on the act's
   map (boss excepted) plus its lanes (`ui.map.legend = "act"`), so it never changes height; its
   recess runs to the board's foot. Lane tags sit 3 px clear of their pennant and 3 px above the
   focus bracket at any Text size. The strip's plate is more solid on the map (`band_alpha` per
   scene). The lair label is sentence case and keeps 16 px from the side card. Looking away shows the
   chosen chamber's picture, dimmed. Toasts use the oak plate, 8 px under the strip.
5. **Results.** The Embers breakdown breaks only between items. Mara's and the tip's notes use the
   parchment without its corner mug ring. Props that peeked through gaps in the page are gone from the
   table art. A seal with no room in the footer is stamped on the page's top right corner. Quick roll
   shows Ysolde's Velvet d20, drops the repeated Tale line and sits 8 px off the screen edge.
6. **Tavern.** Names and prompts sit on Soot plates with an Ink edge; prompts show the key as a
   keycap; bond mugs share their patron's plate. The House Stakes prop has a Blood band with a bone die.
7. **Copy.** Costs that used "fumble" read "a natural 1 or 2 is a glancing blow."

## Edge Cases

- One breakdown item wider than the line keeps a line of its own.
- A lane tag too tall for its pennant (150% Text) lifts; it never drops into the bracket.
- A chosen chamber beyond the lantern shows the unlit picture, undimmed.

## Tuning Knobs

`ui.map.legend`, `ui.key_hints.scenes.<id>.band_alpha`, `ui.key_hints.contexts.card_pick`,
`recap.layout.quick_bottom_px` (default 8), `LaneMarks.GAP`, `BRACKET_CLEAR`, `PENNANT_LIFT`,
`LevelUpPanel.SKIP_PAD_Y`.

## Acceptance Criteria

- `tests/unit/screens_round3/` passes (breakdown wrap, lane tag clearances, scene band alpha,
  keycap names, cost wording, chip room, empty footer, plain parchment).
- Every screen in the round 3 evidence folder shows none of the round 2 cross-cutting faults.
