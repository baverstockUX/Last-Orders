# The Tavern Ledger

> **Status**: Built in polish Iteration B, lane 5B (plan items 5.2 and 5.3).
> **Owner**: game-designer. **Depends on**: tavern-hub.md, enemies.md, veterans-and-classes.md, weapons-and-relics.md, tales.md, save-and-settings.md, hud-and-menus.md.

## Overview

The Ledger is a book lying on the bar in the tavern. The player walks up to it, opens it, and reads what their nights have added up to: every foe met, every relic found, every Tale told, the last twenty nights, and a page of running tallies. It is the same open book as Tobin's Ledger of Tales, with five leather bookmarks down its fore edge. It records as the player plays and it survives a new story.

## Player Fantasy

"Mara has been writing it all down." The book is the tavern's memory of you: wry one-liners about the things that killed you, blank lines where something is still waiting below, and a tally that only ever grows. Opening it after a bad night should feel like progress anyway (a new silhouette filled in), and after a good one like a trophy shelf.

## Detailed Rules

### The book

1. A station `ledger` sits on the bar left of Mara (`TavernView.STATIONS`, prompt "Read the Ledger"). The prop is drawn in code (`TavernProps._ledger`). Using it opens `LedgerPanel`.
2. The book has five sections in fixed order: `foes`, `relics`, `tales`, `nights`, `stats`. The left page lists; the right page tells.
3. **Foes Met**: one tile per enemy id in `data/enemies.json` and per Veteran boss form in `balance/veteran.json` (`boss_forms`), ordered by act, then normal, elite, boss, each boss followed by its forms. An unmet foe is an ink silhouette named "???" with only its kind shown. A met foe shows its sprite, name, kind and place, a one-line entry (`balance/ledger.json`, `text.foes.<id>`), times met, times felled, and the nights it ended, if any.
4. **Relics Found**: one tile per relic in `data/relics.json`. Found relics show icon, name, rarity, description and nights carried. Unfound ones show "?".
5. **Tales Told**: one row per Tale. A told Tale shows its woodcut (at Text size 100), times told, times seen through and its best night. Untold Tales are "???".
6. **Past Nights**: the last `nights_kept` nights, newest first: "Night N", depth, class and weapon, Tale, and how it ended (killer named on a death). Ordinals never reset.
7. **The Tally**: only numbers the Ledger records itself (see Formulas).
8. Input: arrows move the pick in Foes, Relics and Tales, and turn the page at the page's edge; in Past Nights and The Tally left and right turn pages. `ui_tab_prev` and `ui_tab_next` (Q and E, shoulder buttons) change section. Cancel, the close button, or a tap outside closes. Mouse and touch use the tiles, rows, bookmarks and dog-eared corners. Key hint contexts: `ledger`, `ledger_pages`.
9. Motion: a page turn (`TalePageFlip`) between spreads and sections, rows and tiles inked in with a stagger and soft ticks, tallies counting up. Reduce motion removes all three.

### Recording

| Event | Call site | API |
|---|---|---|
| Foe met (once per spawn draw) | `CombatRoom`, spawn | `LedgerHooks.foe_met(body)` |
| Foe felled | `CombatRoom._on_enemy_killed` | `LedgerHooks.foe_felled(body)` |
| Natural 20 or 1 presented | `Bus.roll_presented` (attached by the `RunState` autoload) | `LedgerHooks.attach()` |
| Relic gained | `RunFlow.add_relic` | `LedgerLog.note_relic(profile, id)` |
| Night ended | `RunFlow._end_run` | `LedgerLog.record_run_end(profile, db, run, result)` |

Hooks write only while a run is live. A Veteran form is keyed by its form id, so the Iron Warden and the Cellar Warden are separate entries. Tale, weapon, class, killer and Embers are read from the night record at run end.

### API for other lanes

`LedgerLog.of(profile)` gives the record. Queries: `foe_met`, `foe_felled`, `foe_seen`, `deaths_to`, `relic_found`, `relic_nights`, `tale_row`, `nights()`, `nights_total()`, `stat(LedgerLog.STAT_*)`, `favourite_weapon()`, `favourite_class()`, `nemesis()`, `most_felled()`. Writers: `record_met`, `record_felled`, `record_relic`, `record_roll`, `record_night`. `LedgerCatalogue.from_db(db, log)` joins the record with game data and words (`foes()`, `relics()`, `tales()`, `nights()`, `stat_rows()`). The results page (5A) can show "Night N" from `nights_total()`; Mara's feats (5C) can read any tally.

## Formulas

- `night_ordinal = nights_total + 1`, then `nights_total += 1`. The list keeps the newest `nights_kept`.
- `deeper(a, r, A, R) = a > A or (a == A and r > R)`; the deepest act and row and each Tale's best night use it. A win beats any loss as a Tale's best night.
- `favourite(table)` = the id with the highest count; ties go to the id that sorts first.
- `spreads = max(1, ceil(items / per_spread))`. For picking sections `per_spread = columns * rows`; for Past Nights `rows + (rows + right_extra)`; for The Tally `2 * rows`.
- Figure scale in a box = the largest of 1, 0.5, 0.25 at which the body fits.
- Tallies: nights, wins, deaths, abandons, deepest act and row, best level, foes felled, bosses felled, natural 20s, natural 1s, Embers earned, gold picked up, Tales seen through.

## Edge Cases

- **Old save with no `ledger` block**: loads as an empty book. Nothing is back-filled from old flags.
- **Damaged block** (wrong types, junk list entries, negative numbers): repaired on first use; unknown keys are kept.
- **Unknown ids** (content removed later): kept in the save, not listed; a past night shows the id in title case.
- **New story** (`ProfileData.reset`): the Ledger is kept, like `legacy`. Only `wipe_all` clears it.
- **Felled without being met** (summons): counts as met once.
- **Abandoned night**: recorded as "Walked out", no killer.
- **Crash mid-run**: foes, rolls and found relics are already in the profile and save with its next write; the night is not recorded.
- **Text size 125 or 150**: fewer rows per page, a shorter picture, two-line tally rows when a pair does not fit.

## Dependencies

- `ProfileData.ledger` (save block), `RunFlow` (relic and run-end calls), `CombatRoom` (met and felled), `Bus.roll_presented`.
- `EnemyVisual`, `VeteranMods`, `IconLibrary` (pictures); `TalePanel` art and `TalePageFlip` (the book); `ModalCloser`, `KeyHintBar`.
- Data: `data/balance/ledger.json`, `data/balance/ui.json` (`key_hints.contexts.ledger`, `ledger_pages`).

## Tuning Knobs

All in `data/balance/ledger.json`.

| Knob | Default | Meaning |
|---|---|---|
| `nights_kept` | 20 | Past nights listed |
| `book.turn_s` | 0.34 | One page turn |
| `book.reveal_step_s`, `reveal_fade_s`, `tick_every` | 0.03, 0.12, 3 | Stagger, fade and tick spacing of fresh ink |
| `book.count_up_s` | 0.45 | Tally count-up |
| `book.foes`, `book.relics` | 5 x 4 at 44 px, 7 x 5 at 30 px | Grid shape and tile size |
| `book.tales.rows`, `nights.rows`, `stats.rows` (+ `rows_text_150`) | 8, 3, 9 | Rows per page |
| `book.plate_px` | 124, 84 | Picture height by Text size |
| `sounds.*` | existing cues | Cue per moment |
| `text.*` | | Every word in the book |

## Acceptance Criteria

1. Every enemy id and every Veteran form id has a line in `text.foes`, and no line exists for an unknown id (`ledger_data_test.gd`).
2. Meeting, felling, relics, rolls and nights update the record as specified; the nights list never exceeds `nights_kept` while ordinals keep counting (`ledger_log_test.gd`).
3. A profile round trip keeps the Ledger; an old save loads empty; a new story keeps it; a full wipe clears it.
4. Unmet foes, unfound relics and untold Tales never show their names or lines (`ledger_catalogue_test.gd`).
5. Every section opens on an empty and on a filled book; keys, tabs and corners move as in rule 8 (`ledger_panel_test.gd`).
6. Captures of each section (empty and filled), a page mid-turn, Text size 150 and the prop on the bar are retained in `production/qa/evidence/polish-b/p5-run-end/`.
