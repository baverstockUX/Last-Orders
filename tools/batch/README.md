# Batch play tools (proof kit)

Measure the game with bots: many seeded nights headless, one JSON record per night, a markdown report. Design note: `design/gdd/scorecard/proof-kit.md`.

## Commands

```
# 20 nights for each policy on shared seeds (about 8 nights a minute with 2 processes)
python3 tools/batch/run_batch.py --nights 20 --policies novice,average,skilled --out production/qa/batch/data/x.jsonl

# Does greed pay? Same seeds, two route policies
python3 tools/batch/run_batch.py --nights 20 --policies average,skilled --route-policy safe,greedy --out .../routes.jsonl

# Measure a snapshot instead of the live checkout (e.g. git archive HEAD | tar -x -C /tmp/snap)
python3 tools/batch/run_batch.py --project /tmp/snap ...

# Report (and compare with a baseline)
python3 tools/batch/report.py x.jsonl --title "After" --compare baseline.jsonl --out production/qa/batch/after.md

# Smoke gate: title, tavern, map, fight, results, each policy 60 s; exit 1 on script or data errors
tools/batch/smoke.sh

# Unit tests
python3 -m unittest discover -s tools/batch/tests -v
$G --headless -s -d --path . res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://tests/unit/debug --ignoreHeadlessMode
```

One night by hand (with a window, screenshots in `--shots`):

```
$G --path . -- --autoplay --bot=skilled --route-policy=greedy --seed=1003 --runs=1 --telemetry=/tmp/n.jsonl --shots=/tmp/shots
```

## How a night runs

`run_batch.py` starts one Godot process per night: `--headless --fixed-fps 60 -- --autoplay --bot=<p> --seed=<n> --runs=1 --telemetry=<file>`. Headless with a fixed frame length, the game simulates about 10 times faster than real time and the same seed replays the same night exactly (checked: two runs of one seed gave identical records). Each process gets its own `XDG_DATA_HOME`, and the bot starts a fresh profile in `user://autoplay/`, so every night is a first night on an empty profile.

`--seed` reseeds the generator the tavern draws its visit seed from, so the run seed, Tale offer and map repeat. Policies share seeds, so their results compare on the same maps.

## Policies (`src/debug/batch/bot_policy.gd`, numbers in `data/balance/debug.json` `bot_policies`)

| | novice | average | skilled |
|---|---|---|---|
| Reads a tell | 30% | 75% | 95% |
| Reaction time | 0.35 s | 0.15 s | 0.06 s |
| Answers with a roll (else steps out) | 25% | 60% | 80% |
| Heavy / spell share of swings | 0 / 0 | 20% / 10% | 25% / 15% |
| Spends Luck on a failed roll | no | yes | yes |
| Targets | nearest | nearest | ranged and flying first |
| Default route | safe | mixed | greedy |

A fourth policy, `oracle`, is a diagnostic ceiling and not a player: it reads every tell with no delay and always rolls. Damage it still takes is the game's, or the limits of rolling by timing.

Tells are read the way eyes read them: only an enemy whose brain is in its WINDUP state, only after the reaction time has passed since the tell began, and whether this tell is seen is decided once with the bot's own generator. The bot never reads the game's random streams or an attack's future. A read melee tell is answered by a roll timed to land as the tell ends (so the roll's invulnerability covers the hit), or by walking out when there is time to clear the attack's reach; the bot also stops walking into a swing that is winding up. Shots in flight are rolled through, floor shots jumped. Summons count as enemies. Spike traps are read while rattling or extended, mould always.

Routes: safe prefers treasure, events and the Hearth and never an elite over a fight; greedy prefers elites, treasure and fights and only rests below 30% HP; mixed plays greedy above 60% HP. Map nodes with a lane tag (`content.lane`) break ties for the matching mode. Unknown choice panels (stakes, trade-offs, keepsakes) are answered by button text: greedy looks for raise, stake, wager, risk; safe for decline, skip, pass, walk away.

## Record shape (one JSON line per night)

`seed` (run seed), `batch_seed`, `policy`, `route_policy`, `class`, `tale`, `fortune`, `background`, `outcome` (death, victory, stuck, timeout, crash), `act`, `row`, `level`, `seconds` (game time), `rooms[]` (act, row, kind, room_id, seconds, hp_in, hp_out, hp_lost, hits, dmg_by_enemy, cleared), `nodes[]` (act, row, type, route), `route_counts`, `dmg_by_enemy`, `dmg_by_attack` (`enemy:attack`), `hp_lost`, `healed` (in fights), `killer`, `killing_attack`, `relics_by_act`, `relic_ids`, `perk_ids`, `gold_earned`, `gold_spent`, `luck_spent`, `elites_fought`, `elites_beaten`, `swings`, `crits`, `fumbles` (landed swings), `checks`, `check_crits`, `check_fumbles`, `stakes`, `assist` (copied from run flags when those systems exist), `choices[]`, `stuck`, plus `script_errors`, `wall_s`, `log` added by the runner.

Damage sources: an enemy body's hit is `<enemy>:<attack in progress>` (`contact` when none), a projectile is `<shooter>:shot_<style>`, room and enemy hazards are `environment:hazard_<element>`, and HP lost with no hit at all is `environment:fall_or_hazard`.

## Watchdog

A scene that lasts longer than `--watchdog` game seconds (default 240) ends the night as `stuck`, and the record says where. A process that runs out of real time (`--wall-timeout`, default 600 s) or exits without a record gets a `timeout` or `crash` record, so nothing is silently dropped.
