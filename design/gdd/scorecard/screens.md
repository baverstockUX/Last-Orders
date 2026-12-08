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

## Round 5 (verdicts: `critics/screens-round4.md`; evidence: `round5/screens/`)

1. **Results and recap key hints are centred** like every other screen (`ui.key_hints.scenes.run_results.align = "center"`).
   The button row always rides above the strip (`recap.layout.stack_hint_text_pct` 0); the strip's band is
   `hint_band_px` (23) plus `hint_band_step_px` (3) per 50% of Text over 100 (`RunResults.hint_band`). The page,
   Mara's card and the killer card stop `stack_clear_px` (5) above the row's real height (the buttons' own minimum,
   not `button_h`). Mara's portrait is trimmed of its empty top rows (`RunResults.trim_top`).
2. **What big text gives up** (`RunResults.compact_plan`): the ledger gap tightens 1 px, the seed goes, the gap
   closes to 0, then the Embers breakdown, the seal, `compact_drop_first` rows, the sub heading, the rest;
   `compact_drop` ends with Gold in hand. A recap card that shed a line shrinks to what it shows.
3. **The "New" badge** sits inside the tavern button's right end, `NEWS_INSET_PX` (4) from the edge, centred on its
   rows; the button widens (`RunResults.news_button_w`) so its centred words end `recap.layout.news_clear_px` (10)
   before it. It never covers the label or the focus ring.
4. **Recap figure.** A boss taller than every `figure_scales` step is drawn at the largest whole eighth that fits
   (`ResultsRecapCard.fit_scale`), centred on its painted pixels, not its anchor; the stage keeps 4 px off the frame
   (`STAGE_INSET_PX` plus the card's margin).
5. **House Stakes list.** The rows sit in a margin of `FOCUS_EXPAND` + 1 px inside the scroll, so the lifted row's
   ring is whole on all four sides; unwagered "+N pts" are Bone N7 (Pewter is for disabled rows).
6. **Tavern lights.** The fresh-line candle stands beside the name plate, on its left, its glow `candle_gap_px`
   clear (`NameTagLayout.candle_beside`, `candle_slot`); no flame sits over a plate. A plate (with its candle slot)
   within `names.light_clear_px` (6) of a fire's flame box (`TavernView.flame_boxes`) slides clear by at most
   `light_shift_max_px` (56) (`NameTagLayout.light_shift`). Mara's feats slate stands left of her candle.
7. **Front door.** No door is painted, so its prompt hangs over the Newcomer's head (`HERO_HEAD_PX` + 8) while in
   reach.
8. **Talk bubble.** The "..." bubble hides while its speaker stands behind the dialogue box
   (`TavernBubbles.speaker_covered`), as the name plates do: bond scenes show no ownerless bubble over the fire.
9. **One name each.** "Ysolde" and "Tobin" on plates, dialogue box names (`data/dialogue/*.json` `name`), the Tale
   caption and the first-night tip. Dialogue prose is unchanged.
10. **Keepsake shelf** names its own keys (`card_pair`: left and right Choose).

Tests: `tests/unit/screens_round5/` (badge clearance, hint band, compact plan, trim top, boss fit scale, candle
beside plate, plate light shift, flame boxes, speaker covered, display names); `tests/unit/tavern/name_tags_test.gd`
candle rule updated on purpose.

## Round 6 (verdicts: `critics/screens-round5.md`; evidence: `round6/screens/`)

1. **Plates stay on their patrons** (`NameTagLayout.light_offset`). The whole plate, bond tankards included, is
   centred on the figure. Near a flame box a plate stands where it is if `light_clear_px` (6) clear; else rises by the
   fewest rows up to `light_lift_max_px` (8); else slides at most `light_near_shift_px` (12); else stays if the flame is
   only above or below it, `light_min_px` (2) clear (Brenna under the forge, Tobin under the hearth: about 4 px from the
   flame); else the round 5 slide up to `light_shift_max_px` (56) for a flame level with the plate (Ysolde beside the
   hearth; the lifted alternative read as a label for the fireplace, see `ysolde_plate_kept_vs_lifted_crop2x.png`);
   else rises over it by at most `light_lift_far_px` (40).
2. **One plate look.** Plates were never lit by the room: the distance fade (`names.far_alpha` 0.8) blended them into
   the wall. `far_alpha` is now 1.0, so every plate is exact Soot with Straw names; Straw (not the prompts' Candle) on
   purpose, so a name reads quieter than an action.
3. **Map focus is Candle outside H4** (`MapFocusMarks`): the focused chamber's rim is Hearthlight H4 over Ink, its
   corner brackets and arrow Candle with an Ink edge and a Bone shade, same shapes and places as before. Reachable lane
   chambers keep their Gold outline.
4. **Assist promise at 150%** (`AssistHelpLines`). When the rows fill the well, the focused row's
   `assist.text.help_short` line and `tab_note_short` ("Every win still counts in full.") share the two help rows; a
   help that already makes the promise (Gentle Nights) keeps both rows. At 100% both lines read in full as before.

Tests: `tests/unit/screens_round6/` (lift before slide, 12 px cap, fire above stays, long slide for a flame level with
the plate, far lift, one-strength names, focus colours and cell sizes, assist line plans, short lines fit).

## Round 7 (critic round 6 "should fix" list)

1. **Focused labels are Candle, never Spark** (art bible 7). `UiThemeBuilder.BUTTON_TEXT` hover and focus letters for
   plank and danger buttons, the PopupMenu hover, the title boards and `NodeUiKit.fallback_theme` are Candle; theme.tres
   carries the same 17 colour lines. Straw was tried on paper and rejected: on the Oak hover face that focus borrows it
   is 4.4:1, under AA. The Candle ring, the brighter face and the 1 px lift carry focus.
2. **Hostile text on dark panels is Flame F4 by amendment** (art bible 4.3, 2026-12-08): Ember red F3 is 2.9:1 on Soot.
   The recap's killing attack and killing hit take `UiPalette.semantic_text(&"hostile", bg)`, so the meaning stays
   Ember red's.
3. **"Last hits" fits**: the strip's spacing is set before it is measured, and the oldest hits drop (never below
   `ResultsRecapCard.TIMELINE_MIN_HITS`, 4; the killing hit always stays) before it would leave the facts column.
4. **Stakes "Next:" line is Straw**, not Gold (coin, crit) or Flame (now hostile text on this pane).
5. **Talk camera** (`TalkCamera`): while a dialogue box is open the tavern camera eases `DROP_PX` (16, the letterbox
   bar's height) lower, so the hearth's grate and whole fire sit above the box. A speaker whose bubble anchor is less
   than `TavernBubbles.SPEAKER_HEAD_PX` (12) above the box counts as covered, so a hood tip gets no "..." bubble.
6. **Not changed: the plate candles.** The candle left of each plate is the patron's fresh-line marker, placed by
   `NameTagLayout.candle_beside` 4 px clear (asked for in rounds 3 to 5); it moves with its plate, so nudging plates
   would not break the pattern, and the same offset on every plate is the point of a marker.

Tests: `tests/unit/screens_round7/` (no Spark focus in the builder, baked theme and fallback; Candle focus passes AA on
the hover face; hostile text ramp; timeline trim; talk camera easing and bar limit; hood tip counts as covered).
`tests/unit/ui/ui_kit_test.gd` now samples the hover face for the focus slot, since focus borrows it.

## Round 9 (verdicts: `critics/screens-round8.md`; evidence: `round9/screens/`)

- **One Embers text colour.** `UiPalette.EMBERS_TEXT` (Flame F4) and `UiPalette.embers_text(bg, large)`: Flame whenever it
  passes AA (large text, Jersey 15 and up, needs 3:1; smaller text 4.5:1), never walking into Gold or Spark. Used by the
  tavern HUD purse (now `LabelNumber`, Jersey 15, so Flame on Umbra at 4.1:1 is large text), the House Stakes
  "Embers x1" plaque (16 px), the Bonds purse (Flame on Soot, 5.0:1), the results total, the map strip, the room HUD and
  the Feats reward price.
- **News badge inset.** `NEWS_INSET_PX` 4 to 7: the badge keeps 5 px of Oak fill before the button's inner rim (was 2).

Tests: `tests/unit/screens_round9/`.
