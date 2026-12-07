# Map Routes: Branching, Lanes and Act 1 Variety

## Overview

Each act's cellar map now branches more, offers two marked lanes and gives Act 1 more variety.
- **Branching:** almost every chamber leads to two or more below.
- **Two lanes:** a *greedy* lane (elites, gold purses, a relic at the bottom) and a *safe* lane (a hearth, a merchant, no elites).
- **Lantern preview:** the lantern shows what each lane pays before you commit.
- **Act 1 variety:** a nightly *cast* gives each night a different mix of guests, there are six new fight rooms, and rows 1 to 3 start gently.

Code: `src/run/map/` (`map_generator.gd`, `route_lanes.gd`, `lane_marks.gd`) and `src/gameplay/rooms/wave_planner.gd`. Data: `progression.json` `map`, `data/balance/encounters.json` and `data/rooms.json`.

## Detailed Rules

1. **Lattice edges** (`map.edge_mode: "lattice"`).
   - Row sizes are drawn from `map.row_shapes`.
   - Between rows of *n* parents and *m* children, `lattice_split` hands out the extra children so that edges never cross and no parent exceeds `max_fan`.
   - The `staircase` mode remains as the fallback.
2. **Lanes.**
   - Rows `lanes.rows` (3 to 6) carry one contiguous greedy column and one contiguous safe column, on opposite sides.
   - The greedy side is drawn from the map stream.
   - **Greedy lane:**
     - `greedy.elites` elites, weighted 1:45 and 2:55;
     - spaced fights;
     - an `end_type` treasure at the bottom;
     - every chamber carries a purse.
   - **Safe lane:**
     - the slots hearth, merchant, fight and event;
     - never an elite.
   - Lane chambers are locked, so the repair pass redraws the free parent instead of them.
3. **Purses.**
   - A purse is paid once, on clearing the chamber (`RouteLanes.pay_purse` through the `run_flow` hook).
   - Paying it raises the toast "Greedy purse: +N gold".
4. **Lantern preview.**
   - A lit lane head shows a pennant and a tally:
     - greedy: elites xN, +gold, relic;
     - safe: hearth, merchant, "No elites".
   - Other lit greedy chambers show their "+N".
   - The card replaces the flavour text with the lane line, for example "Greedy lane: 2 elites, 88 gold, a relic.", and the room's own rewards follow under "This room:"
   - The legend gains Greedy and Safe entries while lane chambers remain below the hero.
5. **`fewer_hearths`** (an int rank in the map options; anything that is not a number counts as 0).
   - **Rank 1:** middle rows draw no hearths.
   - **Rank 2:** row 7 keeps `row7_keep` hearths, and the rest become `row7_replacement`.
6. **Casts.**
   - One Act 1 cast is chosen per night from the run seed (FNV-1a of `seed:act1:cast`), so no run RNG stream moves.
   - The cast multiplies guest weights and adds row-gated guests (wisps, thralls, crabs) that already have art.
7. **Toast versus teaser.**
   - While a toast shows, the "Something waits below" label fades out over `toast_fade_s`, and it returns afterwards.
8. **Large text.**
   - The card's legend drops to one column when two would overflow.
   - The vignette hides when the slip would be taller than the card.

## Formulas

- **Purse:** `purse = round(greedy.purse[type] * purse_act_mult[act-1])`.
  - Act 1 values: fight 14, elite 22, treasure 30.
  - The act multipliers are 1.0, 1.5 and 2.0.
- **Branching ceiling:** under the non-crossing rule, an *n*-to-*m* step has at most `min(n, m-1)` parents with 2+ children.
- **Row budget, Act 1:** `row_budget["1"] = [8, 9, 10, 12, 14, 15, 16]`. The old curve F1 was `8 + 2(row-1)`, which gives 8, 10, 12, 14, 16, 18.
  - The new curve flattens rows 1 to 3 to +1 per row, so a first night learns before it is pressed.
  - Rows 4 and 5 keep the old step of 2.
  - Rows 6 and 7 rise by 1 and stop at 16, below the old 18, because the elite and the boss follow.
  - A three-wave fight is budgeted `three_wave_budget["1"] = 12`.

## Edge Cases

- If a map fails validation (V1 to V10), the fallback map is used. Over 600 seeds this happened 0 times.
- If a map is too narrow for lanes (`fits` is false), it has no lanes and no tallies.
- When the safe lane has no hearth slot (rank 1), that slot becomes `no_hearth_slot` (event).
- A purse is paid once. The `lane_purse_paid` flag is cleared once its toast has shown.
- If the encounters section is missing, the planner uses the old uncast pool and the F1 budget.

## Tuning Knobs

- `map.row_shapes`, `map.edge_mode`
- In `map.lanes`:
  - `rows`
  - `greedy.elites`, `greedy.purse`, `greedy.end_type`
  - `safe.slots`
  - `purse_act_mult`
  - `middle_weight_mult`
  - `fewer_hearths.*`
  - all player copy in `lanes.copy`
- In `encounters`:
  - `casts.*` (weight, mults, guests)
  - `row_budget`, `three_wave_budget`
- `ui.map.boss_teaser.toast_fade_s`

## Acceptance Criteria (measured)

1. Over 200+ seeds per act, at least 80% of non-final-row nodes have 2+ exits.
   - Measured about 0.804 per act, with the worst single map at 0.800 (`map_routes_test.gd`).
   - 80% is near the ceiling that the formula above allows.
2. Every map passes validation, keeps lanes contiguous, and gives the greedy lane an elite and an end while the safe lane has none.
3. Variety over 200 Act 1 nights: the new data must meet the thresholds; the old data fails all four (`act1_variety_test.gd`).

| Measure | Threshold | New data | Old data |
|---|---|---|---|
| Top-3 mix signatures | ≥ 32 | 40 | 21 |
| Leading enemies | ≥ 5 | 5 | 4 |
| Enemy kinds | n/a | 9 | 6 |
| Act 1 fight rooms seen | ≥ 16 | 16 | 10 |

4. At 100% and 150% text, the toast and the teaser never overlap and the card stays on screen. Evidence: `production/qa/evidence/scorecard/map-routes/`.
