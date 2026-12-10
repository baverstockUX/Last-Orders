# Run Restart

> **Status**: Designed and built
> **Author**: Christian + Claude agents
> **Last Updated**: 2026-12-10
> **Implements Pillar**: Home between nights (a bad start never costs more than a press)
> **Quick reference**: Layer: `Feature` · Priority: `Polish` · Key deps: `run-flow`, `recap-restart.md` (Straight Back Down), `hud-and-menus.md` rule 9

## Overview

Christian asked (2026-12-10) for a way to restart or wipe the current run. Abandon night already ended a night from the pause menu, but it sent the player through the results page and the tavern, and starting a New night from the title over a saved night silently overwrote it at the cellar door without banking or recording it. This system adds **Restart night** to the pause menu and makes **New night** over a saved night ask first. Only the run is wiped; meta progress (Embers, story flags, the background, unlocks, the Ledger) is always kept, because the story bible makes every night count ("losing a run still moves the story forward", `dialogue-and-story.md`).

## Player Fantasy

"That night is a write-off. Again." One press, one honest question, and a fresh night is on the map with Ysolde's die already thrown. No lecture, no trip through two screens.

## Detailed Rules

1. **Restart night** appears in the pause menu, between Settings and Abandon night, only during a run that `NightRestart.offered` accepts: a run is active, a background has been chosen (the first tavern visit is never skipped) and the story has not ended (`final_hand_won` false: the tavern must offer the new story).
2. Choosing it asks "Restart this night? It counts as a fall, then a fresh night begins. You keep your Embers." with **Keep playing** focused (the safe answer), the same as Abandon night.
3. On yes: the night ends with outcome `abandon` through `RunFlow.end_quietly()` (identical to `abandon()`: Embers banked, story flags, the Ledger entry, feats, the save) but is not routed to the results. Then Straight Back Down's own steps start the next night (settle, open the visit, keep last night's Tale, throw Ysolde's die once, carry stakes and keepsake, start the run), the game saves and the map opens. A toast names the die: "A fresh night. Ysolde's die: d20 (14) = 14, Coin and Charm".
4. **New night over a saved night** (title menu, a run is underway): asks "Start a new night? The night underway (Act 1, row 4) ends as if you fell. You keep your Embers." with Keep playing focused. On yes the night ends quietly (`NightRestart.end_for_new_night`) and the tavern settles it on arrival as it does any ended night.
5. If Straight Back Down cannot start a night (no Tale on offer), the old night is still ended and banked, and the player goes to the tavern.
6. A full save wipe is out of scope: the coordinator's brief and the story bible keep meta progress. Replaying the opening story without a wipe is `opening-story.md`'s Prologue item.

## Formulas

None of its own. Embers for the ended night are `EmberTally.final` exactly as for Abandon night (`run-economy.md`).

## Edge Cases

- **Pressed during a scene change:** the pause menu cannot open while `SceneRouter.is_transitioning()`.
- **First night before a background is chosen:** cannot happen in play (the background is chosen before the cellar door), but `offered` hides the item anyway.
- **Final Hand night:** restart is offered (the story has not ended yet); after the win, `final_hand_won` hides it.
- **Double press:** `end_quietly` is idempotent (`_end_run` returns on an ended run) and `restart` re-checks `offered`.

## Dependencies

`RunFlow` (`end_quietly`), `StraightBackDown` (`start`), `PauseMenu`, `TitleScreen`, `ConfirmDialog`, `SaveService`, `data/balance/ui.json` (`pause` words).

## Tuning Knobs

`data/balance/ui.json` > `pause`: `restart_yes`, `restart_question`, `restart_toast`, `new_night_question`, `new_night_yes`.

## Acceptance Criteria

1. Restart night shows in the pause menu during a run and not outside one (screenshot `production/qa/evidence/restart/pause.png`).
2. Its question has Keep playing focused and clears the close disc (`restart.png`).
3. Restarting ends the old night as `abandon`, never routes to `run_results`, banks Embers once, and leaves a new active run with the next run id on the map, background kept (`tests/integration/flow/night_restart_flow_test.gd`).
4. New night over a saved night ends it without routing; a second call does nothing (same test file).
