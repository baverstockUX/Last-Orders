# Patron Script: losing pays, bonds deepen (lane patron-writer)

Status: written 2026-12-07. Voice rules live in `design/narrative/patron-voices.md`.

## Overview

The tavern script grew from 163 to 547 patron lines (Mara 41 to 123, Brenna 31 to 102, Tobin 33 to 104, Ysolde 27 to 93, Pip 26 to 94, Hal 5 to 31). Every death now gets an answer that names the killer and hands over a usable counter; streaks, near misses at the Champion and losing the Final Hand have their own lines; each patron has a small thread that advances one step per visit and four bond scenes (with the keepsake hand-over at step 2). Uses the existing dialogue schema only; no GDScript.

## Detailed Rules

1. **Death reactions** (tier 3, once): conditions `last_run.result == death` and `last_run.killer == <id>`. Every enemy and boss id in `enemies.json` is answered by at least three patrons (test). Streak lines add `deaths_by_enemy.<id> >= 3` (three conditions, so they beat the first reaction). Milestones at 10, 25 and 30 deaths.
2. **Repeatable death lines** (tier 2, `once: false`, one condition): the floor under fresh content, so a patron with nothing new still says something about the death instead of an idle line. They lose to any fresh tier 2 line, which always carries two conditions.
3. **Wins** (tier 3): by Tale, by weapon, after 15 or more deaths, with House Stakes, as the Hedge Witch.
4. **Turning back** (`last_run.result == abandon`) and **Gentle Nights** (`assist_on`) get a kind line from every patron. Neither is ever the butt of a joke.
5. **Small threads** (tier 2): step *n* of patron *p* requires `patron_thread.<p> == n - 1` and `runs_started >= R_n`, and adds 1 to `patron_thread.<p>` when heard. Only one step is ever eligible, so steps play in order, at most one per visit (headline pacing). Threads: Mara's slate, Brenna's right-handed tongs, Tobin's last bar, Ysolde's covered die, Pip's door frame.
6. **Bond scenes** (tier 5, `design/gdd/scorecard/bonds-keepsakes.md` contract): opener `<p>_bond_<step>` with `bond.<p> >= step` and `bond_heard.<p> == step - 1`; the opener adds 1 to `bond_heard.<p>`. Without the second condition two steps reached in one night tie and could play out of order (step 2 before step 1). Step 2's last line gives the patron's keepsake. Pip's step 4 sets `pip_ally` (a second road to the Final Hand assist); his old P3 beat now requires `pip_ally == false`.
7. **Round lines** `<p>_round_*`: once each, gated by `bond_rounds.<p>` at 1, 3 and 6; when all are heard the bonds.json thank-you plays.
8. **New systems** (tier 3): `assist_on`, `quick_restarted_last`, `stakes_points`, `build_family` (gambler, bruiser, spellwright, fumbler, purse, bulwark) and `keepsake_held`.

## Formulas

Thread step thresholds `R_n` (runs started): Mara 4, 6, 8, 11, 14, 18; Brenna 5, 7, 9, 12, 15, 15 (+ Hal found); Tobin 4, 6, 9, 12, 15, 15 (+ 2 hands); Ysolde 4, 6, 9, 12, 12 (+ 1 hand); Pip 4, 6, 8, 11, 11 (+ 1 hand). A thread step plays on visit `v` when `v >= R_n`, the previous step was heard, and no tier 3 to 5 line is pending for that patron.

Fresh content per patron after the first death, before repeats: 21 to 27 killer lines, 3 to 4 streaks, 5 threads, 4 bond scenes, about 25 other once lines: roughly 60 visits of new material per patron at one headline per visit.

## Edge Cases

- Victory: killer lines need `last_run.result == death`, so they never play after a win.
- Variables: every `{killer_name}` / `{killer_a}` line has a death condition; `{gold_lost}` lines have a gold condition (test).
- Old saves: `patron_thread.*` and `bond_heard.*` default to 0, so threads and bond scenes start at step 1 (test).
- New story: flags and dialogue history reset together, so threads and bond scenes replay from the start.
- Hal: every Hal line needs `brenna_brother_found`.

## Tuning Knobs

Thread thresholds (above, in the line conditions); streak count 3 (`deaths_by_enemy` value); milestone counts 10, 25, 30; round thresholds 1, 3, 6. Pacing stays in `balance/meta.json` `dialogue` (`max_headlines_per_visit`, `repeat_cooldown_visits`).

## Acceptance Criteria

`tests/unit/narrative/patron_script_test.gd` (15 tests): data loads clean; no line over 120 characters, no dashes, no repeated three-word openers per speaker; every line fits the 482 x 72 px box in all four font styles; all condition flags registered; variables guaranteed; per-patron category minimums; three or more patrons per killer; bond scene contract and order; Pip's step 4; threads advance in order; old saves; every patron has something non-idle after each of 20 consecutive deaths; abandon and Gentle Nights lines for all.
