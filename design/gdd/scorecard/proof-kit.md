# Proof kit: batch bots, telemetry and the owner's playtest (lane proof-kit)

> Status: built (scorecard push, 2026-12-07). Tools: `tools/batch/README.md`. Results: `production/qa/batch/`.

## Overview

Some scorecard rows (fair deaths, risk versus reward, moment-to-moment fun, game feel) cannot move on opinion. The proof kit measures the game: a bot that plays whole nights at three skill levels and three route policies, one JSON record per night, a batch runner and a report. A 20-minute playtest sheet covers what bots cannot judge. Debug builds only; nothing here ships or changes gameplay.

## Detailed Rules

1. `--autoplay --bot=novice|average|skilled` plays with a `BotPolicy` (`src/debug/batch/bot_policy.gd`). Without `--bot` the classic autoplay bot is unchanged.
2. Tells are read as eyes read them: only an enemy in its WINDUP state, only after the policy's reaction time, with a read chance decided once per tell from the bot's own generator. The bot never reads the game's random streams or an attack's future. Room hazards are read the same way: mould at all times, spike traps while rattling or extended.
3. A read melee tell is answered by a roll timed so its invulnerability covers the hit, or by walking out until the swing ends. A read ranged tell is answered by rolling as the tell ends.
4. Routes: safe, greedy, mixed (greedy above 60% HP). Unknown choice panels are answered by button words for the route mode. Lane tags on map nodes break ties.
5. `--seed=N` reseeds the generator the tavern draws its visit seed from, so the run seed, Tale offer, map and every roll repeat. Headless with `--fixed-fps 60`, the same seed replays the same night exactly.
6. `--telemetry=FILE` appends one record per night (`NightTelemetry`, shape in the README). Every HP loss is attributed to an enemy and attack and classed by what the bot saw first: read, missed, offscreen, no_tell, hazard.
7. A scene that outlasts `--watchdog` seconds ends the night as `stuck` with the place recorded; a process with no record gets a `crash` or `timeout` record.

## Formulas

- Depth = (act minus 1) x 8 + row. The Act 1 boss is depth 8; a full win is 24.
- Crit rate = crits / landed swings (one count per swing id). Check rates = natural 20s or 1s / checks and saves shown.
- Threat targeting: effective distance = distance minus `threat_ranged_px` (ranged) minus `threat_flying_px` (flying).

## Edge Cases

- Other lanes' new panels: the bot presses a choice by route words after 4 s (map) or 12 s (event); an unknown scene gets the same generic loop and a 60 s limit.
- A broken build mid-batch shows as `crash` records with `script_errors`; baselines are measured on a `git archive HEAD` snapshot (`--project`), which stays stable while the checkout changes.
- Heals outside fights (Hearth, level up) are not counted in `healed`.

## Tuning Knobs

`data/balance/debug.json` `bot_policies`: per skill `read_chance`, `reaction_s`, `roll_share`, `roll_lead_s`, `attack_cd_s`, `heavy_share`, `cast_share`, `use_luck`, `item_hp_frac`, `target` (nearest or threat), `default_route`, optional `threat_ranged_px`, `threat_flying_px`, `melee_margin_px`; `routes`: `mixed_greedy_hp_frac`, `greedy_heal_hp_frac`, `safe_heal_hp_frac`. Defaults mirror `BotPolicy.DEFAULTS`.

## Acceptance Criteria

- Unit tests in `tests/unit/debug/` (policy and record builder) and `tools/batch/tests/` (runner and report) pass.
- Two runs of one seed give identical records.
- `tools/batch/smoke.sh` exits 0 on a clean build and 1 on any script or data error.
- Baseline and after reports exist in `production/qa/batch/` with at least 20 nights per policy, plus a route comparison.
