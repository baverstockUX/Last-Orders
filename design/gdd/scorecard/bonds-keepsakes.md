# Bonds and Keepsakes (lane bonds-keepsakes): design note and data contract

Status: contract published 2026-12-07.
- 2026-12-07 (later): `assist_on` reads `Assist.current().is_on()` (the lane's real API). Bond scenes of the same priority now play in step order (lowest `bond.<patron>` value first), so writers need no extra sequencing; the writers' own `bond_heard.<patron>` counter also works. Tobin's keepsake is named "Tobin's Tuning Fork" (fits the Bonds page). A second press at the cellar door while the shelf is open goes down with the current choice.

## Overview

Every patron (Mara, Brenna, Ysolde, Pip, Tobin, Hal) has a **bond** from step 0 to step 4 ("Strangers", "Nodding terms", "Friends", "Trusted", "Kin"). Bond points come from things that happen anyway, weighted towards losing. Each new step makes that patron's **bond scene** eligible (top priority, once). At step 2 the patron hands over a **keepsake**: one is carried into each night and gives a starting slant towards one build family, with a gain and a stated cost. Keepsakes rank up at steps 3 and 4. Bonds show as tankard pips beside each patron's name tag and on the Bonds page (Mara's talk menu); the carried keepsake shows on the HUD beside the relic strip and on the pause page.

## Detailed Rules

1. Points (all numbers in `data/balance/bonds.json`). At the end of every night each present patron gains `night` points, plus `death` more when the night ended in death, or `win` more on a win; an abandoned night earns only `night`. The first conversation with a patron in a visit gains `talk`. Finishing a Tale gains `tale` for its teller (Tobin). Once per visit the player may **buy a round** for one patron (talk menu "Buy <name> a round", or the Bonds page) for `round_cost` Embers, gaining `round`; the patron answers with a `<patron>_round_*` line.
2. Steps are cumulative thresholds (`thresholds`). Step = thresholds reached. Points stop at the last threshold.
3. A patron is **present** unless `present_when` lists conditions for them (Hal: `brenna_brother_found`), or once they have been talked to. Absent patrons gain nothing and are hidden on the Bonds page and shelf.
4. A new step changes the derived flag `bond.<patron>` at once, so the scene line becomes eligible and the candle marker shows. Two steps in one night queue both; one plays per visit (headline pacing), lowest step first.
5. Keepsakes are given by the step 2 scene's `give_keepsake` effect. Safety net at night end: a patron at step 2 with no line carrying `give_keepsake` for their keepsake gives it at once. Rank = 1 at step 2, 2 at step 3, 3 at step 4.
6. With at least one keepsake owned, the cellar door opens the **Keepsake Shelf**: cards for each present patron's keepsake (dark until given) and "Travel light". Focus or tap shows gain (green), cost (red) and blurb; pressing the chosen card again, or Carry, goes down. The choice persists (`ProfileData.bonds.last_keepsake_id`) and is preselected. `start_run(options)` reads `options["keepsake_id"]` (TavernDirector adds it; Straight Back Down reads `BondBook.chosen_on(profile)`).
7. New story: bond points, steps, talk and round records reset with the story (the dialogue history resets too, so the scenes replay coherently). Owned keepsakes and the last choice are KEPT, at rank 1 until the bond regrows.

## Formulas

```
gain_night(p) = night + (death if outcome == death, win if victory, 0 if abandon)   for each present p
gain_tale     = tale (teller only, on a completed Tale)
step(p)       = count(t in thresholds where points(p) >= t)          0..4
rank(k)       = clamp(count(s in rank_steps where step >= s), 1, 3)
```
Defaults: night 1, death 1, win 2, talk 2, tale 3, round 2, round_cost 15, thresholds [5, 18, 40, 75], rank_steps [2, 3, 4]. Talked to after every death: 4 a night, steps at nights 2, 5, 10, 19 (keepsake on night 5). Ignored: 2 a night, nights 3, 9, 20, 38. A round every visit on top: 6 a night, step 4 by night 13 for 195 Embers.

## Data contract for lane patron-writer

All bond content lives in `data/dialogue/<patron>.json` in the existing schema.

### Condition keys (existing `{"flag", "op", "value"}` form)

Derived flags: registered in `data/flags.json`, read only (writes are refused), computed on read, and 0, false or "" when the owning system is absent.

| Key (brief name) | Write it as | Meaning |
|---|---|---|
| `bond_at_least` | `{"flag": "bond.ysolde", "op": ">=", "value": 2}` | bond step 0 to 4 |
| `bond_step` | `{"flag": "bond.ysolde", "op": "==", "value": 2}` | exact step |
| `stakes_points_at_least` | `{"flag": "stakes_points", "op": ">=", "value": 3}` | House Stakes points of the live or last night (`Stakes.points(run)`) |
| `stakes_has` | `{"flag": "stakes_has.<stake_id>", "op": "==", "value": true}` | that wager was on (`Stakes.has(run, id)`) |
| `assist_on` | `{"flag": "assist_on", "op": "==", "value": true}` | Gentle Nights is on (`Assist.current().is_on()`) |
| `build_family` | `{"flag": "build_family", "op": "==", "value": "gambler"}` | leading family of the live or last night (`BuildIdentity.summary(run, db).family_id`) |
| `quick_restarted_last` | `{"flag": "quick_restarted_last", "op": "==", "value": true}` | profile `last_start_was_quick` (flags, tavern or bonds block) |
| `keepsake_held` | `{"flag": "keepsake_held", "op": "==", "value": "ysoldes_bone_die"}` | carried on the live or last night |
| (extra) | `{"flag": "keepsake_owned.<id>", "op": "==", "value": true}` | owned |
| (extra) | `{"flag": "bond_rounds.<patron>", "op": ">=", "value": 1}` | rounds ever bought |

"Last night" values come from a snapshot taken at night end (`ProfileData.bonds.last_night`), so they survive a restart.

### Bond scene (per patron, steps 1 to 4)

Opener id `<patron>_bond_<step>`, priority **5**, `once: true`, conditions `[{"flag": "bond.<patron>", "op": ">=", "value": <step>}]`. Following lines: `"chain": true`, `"conditions": []`, priority 5, ids `<patron>_bond_<step>_b`, `_c`. Choices work as usual.

```json
{"id": "ysolde_bond_1", "text": "...", "priority": 5,
 "conditions": [{"flag": "bond.ysolde", "op": ">=", "value": 1}], "once": true, "effects": [], "next": "ysolde_bond_1_b"},
{"id": "ysolde_bond_1_b", "text": "...", "priority": 5, "chain": true, "conditions": [], "once": true, "effects": []}
```

### Keepsake hand-over (step 2 scene)

The line where the object changes hands carries `{"type": "give_keepsake", "keepsake": "<keepsake_id>"}`, best on the last line.

### Round lines

Ids starting `<patron>_round_`, priority 2; reusable ones `once: false`, step-specific ones `once: true` with bond conditions. Picked by priority then most conditions; pacing ignored. Without any, `round_thanks` from bonds.json is shown.

## Keepsake table (`data/keepsakes.json`)

`effects` apply once at the cellar door (start Luck, gold, max HP, run modifiers, stat bonus). `build` are passive build effects served by `Keepsakes.build_effects(run, db)` and `Keepsakes.hook_owner(run, db)`; they act only once the build readers call those (see Edge Cases).

| id | patron | family | rank 1 gain | cost |
|---|---|---|---|---|
| `maras_bar_towel` | mara | bulwark | +10 max HP; first Rest heals 60%; every Rest at least 40% | 20 less gold |
| `brennas_whetstone` | brenna | bruiser | +1 Might; heavy attacks +20% | an extra Cellar Grunt in the first fight |
| `ysoldes_bone_die` | ysolde | gambler | +1 Luck; crit range +1 in Act 1 (all night from rank 2); crits +25% | first 3 skill checks -1 |
| `pips_lockpick` | pip | purse | merchants 15% cheaper all night; +1 Charm (rank 3: Patron's Gift relic pick) | first Event's DCs +2; foes drop 20% less gold |
| `tobins_tuning_fork` | tobin | spellwright | a spell scroll; spells 20% cheaper (rank 2+: mana per kill) | -10 max HP |
| `hals_cinder_mitt` | hal | fumbler | +1 Luck; first natural 1 each room gives Luck back; fumbles deal full damage | start at 85% HP; fumble on 1 or 2 |

## Edge Cases

- No keepsake owned: the cellar door behaves exactly as before (no shelf, no extra press).
- Chosen keepsake no longer owned (edited save): treated as travelling light.
- `--keepsake=<id>` in a debug build carries that keepsake even unowned.
- Round with too few Embers, already bought this visit, or patron at step 4: the button is disabled and nothing is spent.
- Hal before he is found: gains nothing, hidden from the shelf and Bonds page.
- Abandon: only `night` points; no death bonus, so walking out never farms trust.
- Keepsake run modifiers add to Fortune ones of the same key (the `run_modifier` handler sums values); the keepsake's `act` scope wins.
- Passive `build` parts (heavy damage, crit damage, hearth floor, fumble hooks, enemy gold) reach ModifierStack, RelicHooks and EconomyRules through `Keepsakes.build_effects` / `Keepsakes.hook_owner` (wired 2026-12-07, `tests/unit/builds/keepsake_wiring_test.gd`), and the carried keepsake counts as one item of its family for set bonuses.
- Old saves: `bonds` absent loads as an empty block; tested.

## Tuning Knobs (`data/balance/bonds.json`)

`thresholds` (pace of the whole arc; keep first under 6 and last 60 to 90), `points.*` (night 0 to 2, death 0 to 2, talk 1 to 3, tale 2 to 5, round 1 to 3), `round_cost` (10 to 30 Embers), `keepsake_step` (2), `rank_steps`, `present_when`, `tale_teller`. Keepsake numbers per rank in `data/keepsakes.json`.

## Acceptance Criteria

1. A fresh profile reaches Ysolde step 1 within 3 nights of dying, and step 2 (keepsake) by night 5 when talked to every visit (unit test `test_pacing_matches_design_targets`).
2. Each derived condition key returns true when its system says so and its default when the system is absent (`tests/unit/narrative/derived_flags_test.gd`).
3. The step 2 scene plays and gives the keepsake; without a scene the keepsake is given at night end (`bond_book_test.gd`).
4. Carrying the bone die starts the night with +1 Luck and an Act 1 crit modifier; the HUD shows the die in a Honey frame beside the relics (evidence `hud_keepsake_badge.png`).
5. New story keeps keepsakes and resets steps; old saves load (`bond_book_test.gd`).
6. The shelf, Bonds page, tavern pips and a bond scene are captured in `production/qa/evidence/scorecard/bonds-keepsakes/`.
