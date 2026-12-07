# Act 1 difficulty: where nights end and why

Source: the baseline batch (`baseline-20261207-2040.md`, 60 nights on commit 690bd9f, 20 per policy, plus 80 route nights) and a diagnostic run of 20 nights with the `oracle` bot (reads every tell at once, always rolls on time). Every night is a first night on a fresh profile. Numbers below are from those files; data in `production/qa/batch/data/`. No gameplay data was changed by this lane: every suggestion is for the owning lane or the lead to apply and then re-measure with `tools/batch/run_batch.py`.

## What the numbers say

- **No bot won a night** (0 of 140 at baseline, 0 of 20 for the oracle). 56 of the 60 policy nights died in Act 1, and 42 of those died at the Act 1 boss (row 8). The Cellar Warden killed 31.
- **The Act 1 boss decides the night.** 46 boss attempts, 4 wins (9%). The Cellar Warden alone: 40 attempts, 37 deaths. Players arrive at the boss with 93 HP on average (of about 130) and lose 97 in the fight. Even the oracle bot, entering with 82 HP, lost 78 on average and won 3 of 18.
- **Rows 3 to 6 are about elites.** Act 1 elites: 24 fought, 14 beaten, 50 HP lost on average. Row 6 killed 9 nights; 7 of those 9 were elites entered at about 65 HP. The worst non-boss rooms are all elites: `a1_elite_flooded_stores` (mean 65 HP lost, max 104), `a1_elite_brute_den` (43, max 86), `a1_elite_long_vault` (40, max 74). Ordinary fights are fair: 13 of 184 Act 1 fights cost 40 HP or more, and none cost more than 60.
- **The 56 HP room the assessor saw** is typical of an Act 1 elite and normal for the Warden, not a fluke.

## Was the damage readable?

Every HP loss is classed by what the bot saw first (`dmg_by_tell`). Across the 60 policy nights:

| Before the hit | Share of HP lost |
|---|---|
| Tell read, evasion tried, still hit | 43% (skilled 73%, oracle 74%) |
| Tell on screen, not read (the policy's read roll) | 32% (novice 62%) |
| Room hazard (spikes, mould, poison ticks) | 18% |
| Tell shown out of view | 7% |
| No tell at all | 0% |

Good news: nothing hit without a tell. Bad news: the bot that reads everything still loses most of its HP to attacks it saw and answered. Part of that is the bot (it rolls by timing, not by watching hitboxes); part is the game. The pattern by attack points at specific attacks rather than at the bot in general.

## The attacks behind unfair-looking losses

| Attack (file) | Act 1 HP lost, all policies | Oracle: read and still hit | Why it looks unfair | Suggestion (value, file) |
|---|---|---|---|---|
| Cellar Warden `key_sweep` (`data/enemies.json`, boss entry; boss lane owns it) | 2194, the top killer (21 deaths) | 673 HP, 6 deaths | 150 px wide box, 0.6 s tell, 2.0 s cooldown at weight 35: it comes back before the player has recovered from the last roll, and it reaches the whole near half of the arena | `telegraph_s` 0.6 to 0.75 and `cooldown_s` 2.0 to 2.6; or `params.box` [150, 96] to [120, 96] |
| Cellar Warden `shoulder_charge` (same) | 624 (170 of it from out of view) | 233 HP, 4 deaths | Starts from 160 px or more away, often off screen in the boss arena | Only choose it when the Warden is on screen, or keep the boss in frame (camera lane: check the closer camera does not raise the out-of-view share) |
| Cellar Warden `lockdown` (same) | 586 | 132 | 30 damage, lanes read late | `damage` 30 to 24 |
| Cellar grunt `club_lunge` (`data/enemies.json` `cellar_grunt`) | 856, 8 deaths, the top non-boss killer | 273 | 0.45 s tell with a 340 px/s lunge: the grunt covers the gap during the tell, so walking out does not work and only a well-timed roll does | `telegraph_s` 0.45 to 0.55, or `params.lunge` 340 to 260 |
| Spike traps (`data/balance/rooms.json` `hazards.spikes`) | 798, 2 deaths | 230 | 0.5 s warning is short for a wide trap at a 300 px/s run | `warning_s` 0.5 to 0.7, or `damage` 12 to 9 |
| Mould and its poison (`data/balance/rooms.json` `hazards.mould`) | 451 contact plus 200 poison ticks | 318 | Poison keeps ticking after the player has left the patch | `poison_s` 3.0 to 2.0 |
| Barrel Brute `barrel_slam` shockwave and `barrel_roll` (`data/enemies.json` `barrel_brute`) | 431 | 90 (barrel) | Shockwave travels 120 px both ways on a 0.7 s tell | `params.shockwave.range_px` 120 to 90 |

## Recovery between fights

- The Hearth at row 7 restores 30% (`data/balance/economy.json` `hearth.rest_pct` 0.3). Every bot rested there and still arrived at the boss with 93 of about 130 HP, against a boss that takes 97. Suggest `rest_pct` 0.3 to 0.45 so a careful player arrives near full.
- Between acts the player heals 25% (`data/balance/progression.json` `map.act_transition_heal`). Skilled nights that beat the Warden on single-digit HP died in the first rooms of Act 2. Suggest 0.25 to 0.5.

## Greed

Greed does not pay at baseline. On the same seeds, the safe route earned more gold (119 against 106), held more relics (1.57 against 1.10) and reached the Act 1 boss more often (90% against 77%) than the greedy route, with the same median depth. Elite fights cost about 50 HP and give one relic at best, and the Act 1 boss then punishes the missing HP. The risky-lane lane should make elite rewards outweigh their HP cost (for example an elite relic drop table at least as good as treasure in Act 1, `data/balance/progression.json` `relic_drops.elite`), or pair elites with healing.

## Suggested order of changes

1. The Warden: longer `key_sweep` tell and cooldown (boss lane). Biggest single lever: 31 of 60 deaths.
2. Hearth `rest_pct` 0.45 before the boss.
3. Grunt `club_lunge` tell 0.55.
4. Spike `warning_s` 0.7 and mould `poison_s` 2.0.
5. Re-run: `python3 tools/batch/run_batch.py --nights 20` and compare with `report.py --compare`. Target: average policy reaching Act 2 in 40% or more of nights, Warden deaths under half of all deaths, read-and-still-hit share for the oracle under 50%.

## Caveats

The bot is a measuring tool, not a player. It rolls by tell timing rather than by watching hitboxes, it cannot stand in the Warden's lockdown safe lanes on purpose, and once (skilled, seed 1011) it could not find the exit of a cleared room (recorded as stuck). Absolute win rates are therefore lower than a practised human's; the comparisons between attacks, rows and routes are what to trust. The playtest sheet (`production/qa/playtest-sheet.md`, block 3) is the human check on whether the Warden feels unfair.

## Applied 2026-12-07 (integration lane, non-boss only)

The Cellar Warden rows (`key_sweep`, `shoulder_charge`, `lockdown`) belong to the boss thread and are untouched. No telegraph was shortened.

| Change | File | Before | After | Why |
|---|---|---|---|---|
| Cellar Grunt `club_lunge` `telegraph_s` | `data/enemies.json` `cellar_grunt` | 0.45 | 0.55 | Top non-boss killer; the grunt closed the gap during the tell, so only a perfect roll worked. The longer tell (rather than a slower lunge) keeps the move's threat and gives walking out a chance. |
| Cinder Guest `club_lunge` `telegraph_s` | `data/enemies.json` `cinder_guest` | 0.45 | 0.55 | The same move on the Act 1 cast's grunt variant; kept in step so the two read alike. |
| Barrel Brute `barrel_slam` shockwave `range_px` | `data/enemies.json` `barrel_brute` | 120 | 90 | A shockwave running 120 px both ways on a 0.7 s tell caught players who had already stepped clear of the slam. |
| Spikes `warning_s` | `data/balance/rooms.json` `hazards.spikes` | 0.5 | 0.7 | A short warning for a wide trap at a 300 px/s run. Applies to spikes in every act (a longer warning only). |
| Mould `poison_s` | `data/balance/rooms.json` `hazards.mould` | 3.0 | 2.0 | Poison kept ticking long after the player left the patch. Applies to mould (and the ember swap) in every act. |

Not applied, and why:
- Hearth `rest_pct` 0.3 to 0.45 (`data/balance/economy.json`): Mara's Bar Towel keepsake sets a Rest floor of 40%, 45% and 50% by rank (`data/keepsakes.json`); a 45% base would make the towel's main gain worthless at ranks 1 and 2. Needs a joint retune of the towel and the base, so it is left for the economy owner.
- Act transition heal 0.25 to 0.5: an all-acts economy change with no Act 1 enemy or room in it; left for the economy owner.
- Elite reward tables: the builds lane already reworked elite rewards into a choice of three relics (`EliteSpoils`), so the greed comparison above predates it and should be re-measured first.
- The Act 1 elite rooms (`a1_elite_flooded_stores` and others) had no specific suggestion; left until the re-run.

Next step: re-run `python3 tools/batch/run_batch.py --nights 20` and compare with `report.py --compare` against the baseline.
