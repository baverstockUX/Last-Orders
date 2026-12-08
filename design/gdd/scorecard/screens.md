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
   table art. A seal with no room in the footer is left off the page (round 4). Quick roll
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

## Round 4 (verdicts: `critics/screens-round3.md`; evidence: `round4/screens/`)

1. **Focus never dims.** The breathing focus ring keeps its Candle line at N8 on every frame; the
   breath steps the inner Hearthlight line through `ui.ui_kit.focus_pulse_steps` (H3, H4, H5),
   whole palette colours, by swapping recoloured textures (`FocusPulse.step_for`, `ring_variants`).
   Reduce motion holds the authored ring.
2. **Close X clearance.** A top-row child of a tavern panel stops `TavernPanel.close_clearance()` px
   short of the body's right edge (disc + inset + 2 px); the stakes info box uses it.
3. **Recap figure cell.** One width, `recap.layout.figure_w` (86), on every recap at a Text size, the
   sprite centred with a 4 px margin; only a name or hit that cannot fit one line narrows it to
   `figure_w_compact` (72); a strip too wide moves under the figure. Killer names are Straw always.
4. **World labels.** Prompts hang an Oak pointer (`InteractionPrompt.TAIL_W` x `TAIL_H`) whose tip is
   on the station; the plate slides to stay 8 px inside the room, the pointer does not. Name plates
   (tankards included) keep `NameTags.PLATE_AIR_PX` rows and `separate_px` columns apart; the
   fresh-line candle stands `names.candle_gap_px` (4) clear of the capitals.
5. **House Stakes.** The board wears the stakes shield as a crest over its rail; its prompt's tip is
   4 px over the crest. The prize track has one "you are here" mark (a Candle arrowhead at tonight's
   stake); prizes are plain ticks: Ash ahead, Straw reached tonight, Lichen with a tick glyph when won
   before; the two-hands mark is a dotted Honey post.
6. **Map card.** Counts keep their nouns (`ChamberCopy.NBSP`); rewards that do not fit one line take
   the widest reward's width each, so they stack in aligned rows. Lane marks reaching below the key
   strip (`hint_clear_px` x Text size) are not drawn.
7. **Results.** The "New" tag clears the page by 2 px and overlaps the button frame only; the seal is
   dropped when the footer has no room. Bubbles keep 4 px off an open dialogue box.

Tests: `tests/unit/screens_round4/` (focus steps keep Candle, prompt plate slide, NBSP, reward
stacking, mark clipping, prize tick colours, plate separation).
