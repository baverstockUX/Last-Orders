# House Stakes (lane house-stakes)

> Status: built (scorecard push, 2026-12-07). Code `src/meta/stakes/`,
> panel `src/meta/tavern/panels/stakes_panel.gd`, data `data/balance/stakes.json`,
> tests `tests/unit/stakes/`.

## Overview

Mara's chalk board by the hearth. Before a night the player chalks up to ten
wagers that make the night harder, each rank worth stake points. Points buy a
bigger Ember payout, one-time house prizes and, at 8 points or more, a won
night that counts as two hands towards the story. Veteran Nights (champions,
boss forms) are no longer switched on by themselves: they are two wagers on
this board, and the old Veteran gate is now the board's unlock.

## Detailed Rules

1. **Unlock.** The board opens with the Veteran gate (5 nights started or one
   finished story; `VeteranGate.is_open`) and never closes. A one-time card
   introduces it; it replaces the old Veteran Nights card. Profiles that had
   automatic Veteran Nights get the "Veteran Nights are a wager now" text and
   an empty board: nothing is forced on.
2. **Wagers** (balance.stakes.wagers; points are the total at each rank):

| Wager | Ranks: points | Rule |
| --- | --- | --- |
| Champions (Veteran) | 2, 4 | Champion rolls (veterans-and-classes.md rule 3). Rank 2: a second roll at half the act chance, up to one more a wave. |
| Boss Forms (Veteran) | 3 | Bosses may come in a stronger form (rule 4). |
| Champion Escort | 2 | Each elite room's first wave gains one champion normal from the act pool. |
| Thick Hides | 1, 2, 3 | Foe and boss health x1.1 / 1.2 / 1.3. |
| Dear Merchants | 1, 2 | Merchant prices x1.15 / 1.3 (the price note names it). |
| Cold Hearths | 2, 3 | Map option `fewer_hearths` 1 / 2 (lane map-routes: no spare Hearths; then one Hearth on the last row). |
| Thin Broth | 1, 2 | Hearth Rest heals x0.75 / 0.5. |
| Lean Purses | 1, 2 | Gold from foes x0.8 / 0.6. |
| Ill Omen | 1 | Start without the Luck token. |
| The House's Cut | 1, 2 | As Acts 2 and 3 begin, the house takes 10% / 20% of gold (a toast says how much). |

3. **Fairness.** No wager shortens a wind-up, a telegraph or a cooldown below
   the Veteran floor, or hides a tell. A unit test checks no wager carries
   such a key.
4. **Run start.** `start_run(options)` reads `options.stakes` ({id: rank}),
   sanitised, only while the board is open. They are kept in
   `run.run_flags.stakes` with the points in `run_flags.stakes_points`;
   `run_flags.veteran` is true when a Veteran wager is on, so every old reader
   stays right and a resumed night never changes. Saves from before the board
   (no `stakes` key) keep their old `veteran` flag for both Veteran rules.
5. **Rewards.** Ember multiplier on everything banked at run end. On a won
   night at P points every unclaimed prize at or below P is paid once: its
   Embers, its title, and its dressing on the tavern board (chalk star, brass
   plaque, gilt frame, lantern, crown). Best points won are kept per class
   (`profile.legacy.stakes.best`) and as story flag `stakes_best_won`.
6. **Skill over grind.** A won night at `double_hand_points` (8) or more adds
   two to `hands_won` (still capped at 3). The Final Hand is unchanged. The
   board states the promise at all times.
7. **Persistence.** The chalked board is `profile.tavern.stakes` (a new story
   wipes it); prizes, bests and the reveal are in `profile.legacy.stakes`
   (they outlive a story). Straight Back Down carries the same board.

## Formulas

- `points = sum(points[id][rank - 1])` over the chalked wagers; max 24.
- `ember_mult = clamp(1 + 0.05 x points, 1, 2.0)`; `banked = floor(embers x ember_mult)`.
- `hands_added = 2 if won and points >= 8 else 1`; `hands_won = min(3, hands_won + hands_added)`.
- Thick Hides `hp = max(1, round(hp x hp_mult))`; Dear Merchants `price = max(1, round(price x price_mult))`;
  Lean Purses `gold = floor(gold x enemy_gold_mult)`; House's Cut `take = floor(gold x cut_pct)`.

## Edge Cases

- Board shut: `options.stakes` is ignored. Debug `--veteran` and `--stakes=id:rank,...` always apply.
- Unknown ids and ranks beyond the top are dropped or clamped; rank 0 is off.
- A lost or abandoned night pays the multiplier but no prize, best or extra hand.
- The cut on 9 gold at 10% takes nothing; gold never goes negative.
- Champions never roll in the first room or as bosses; the escort keeps to normals.

## Tuning Knobs

`ember_mult_per_point` (0.05), `ember_mult_max` (2.0), `double_hand_points` (8),
every wager's `points` and per-rank numbers, `rewards[].points/embers/title`,
`prop` size. All in `data/balance/stakes.json`.

## Acceptance Criteria

1. A fresh profile sees no board; at 5 nights the board and its card appear, empty (unit + screenshot).
2. With the board open but empty, a night has no champions or boss forms (`stakes_flow_test`).
3. Each wager changes exactly its rule (`stakes_run_test`, `stakes_waves_test`).
4. A win at 8+ points adds two hands; at less, one; never past 3 (`stakes_flow_test`).
5. Embers scale by the multiplier; prizes pay once (`stakes_board_test`, `stakes_results_test`).
6. Old profiles and runs load with nothing wagered (`stakes_board_test`, `stakes_run_test`).
7. The panel works by keyboard, gamepad and touch, and always shows stake, multiplier and promise (screenshots in `production/qa/evidence/scorecard/house-stakes/`).
