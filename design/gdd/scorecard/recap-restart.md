# Death Recap and Straight Back Down (lane recap-restart)

> Status: built (scorecard push, 2026-12-07). The "Extension points" section
> at the end is stable for other lanes.

## Overview

When a night ends in death, the night-ends page (PR 37 style, same reveal
pacing) shows "What got you" in place of the killer card: the killing hit
with the killer held in its wind-up pose, the last five hits, the biggest
damage source and one advice line chosen by data rules. Under the page a
second button, "Straight back down", starts the next night from there in
two presses and about three seconds: last night's Tale, one quick inline
Fortune Roll, the same stakes and keepsake, and the same Embers and story
credit the tavern gives. "Back to the tavern" keeps the default focus only
when something new waits there.

## Detailed Rules

### Damage log

1. Every hit the player takes passes `PlayerBody._apply_damage_to_hp`, the
   one place HP is lowered. One hook line there calls
   `DamageProbe.record(self, info, dmg)` before the HP change.
2. The probe reads the hit (source id, enemy or hazard, tier, attack id and
   kind, projectile or patch, wind-up seconds of the attack), the player's
   state (swing, cast, roll, air, stagger), whether the source was on
   screen, the time into the room, and HP before and after.
3. `DamageLog` keeps the last `log.max_hits` hits in `run.run_stats`
   (`recap_hits`), plus whole-night totals and hit counts per source. It is
   saved with the run, so a run resumed from a save keeps its log. No
   RunData migration: old runs simply have no log.
4. `RunFlow._end_run` stamps `result["recap"] = DamageLog.snapshot(...)`.

### What got you

1. `DeathRecap.build` turns the snapshot into: the killing hit (the last
   logged hit), the timeline (last `log.shown_hits` hits, oldest first),
   the top source (most total damage; ties broken by id, alphabetically)
   and one advice line.
2. Advice: rules in `balance.recap.advice` are tried in `order`. The first
   rule whose `when` holds and whose line fills every `{placeholder}` wins.
   When a rule has several lines, one is picked by a stable hash of the
   run's seed, so a given death always reads the same.
3. `when` keys: `outcome`, `kind_any`, `tier_any`, `group_any`, `state_any`,
   `state_none`, `tell_min`, `off_screen`, `room_s_max`, `share_min`,
   `top_hits_min`, `potions_min`, `damage_pct_min`, `has_kind_tip`,
   `has_enemy_tip`. An unknown key fails the rule (a typo never fires).
4. The killer is drawn from its own sprite held on the last wind-up frame,
   else its procedural figure in the wind-up pose; a hazard shows a
   cracked heart. A boss's name is in ember red.
5. Reveal: the card fades in with the killer step of the PR 37 reveal; any
   key, pad button, click or touch skips the whole reveal.
6. Big text: the figure goes first, then the top line, the last hits and
   the state words, until the killing hit and the advice fit. A later,
   smaller cut gives back an earlier part that then fits. Mara's portrait,
   then Mara, give way before the advice does.
7. A night with no log (old save, victory, abandon) shows the old killer
   card.

### Straight Back Down

1. Offered when the run has ended, a background has been chosen once and
   the story has not just ended (the tavern's first visit and a story's
   end are never skipped).
2. `StraightBackDown.start` does, in the tavern's order: credit the night
   (`credit_if_ended`, `StoryRecorder.record_run_end`, legacy), open the
   visit (`ensure_visit`), keep last night's Tale when the new offer holds
   it else take the first of the offer, roll the Fortune once with the same
   `FortuneSession` and `D20` the tavern panel uses (same distribution,
   pity and luck), `descend`, `QuickRestart.carry_over` (stakes,
   keepsake), then `MetaRunStart.flow_options`, `RunFlow.start_run`,
   `MetaRunStart.apply_extras`, save, and the map.
3. `start_run` writes the profile flag `last_start_was_quick` (true on this
   route, false from the cellar door; old saves read false).
4. The roll shows inline in place of the buttons: "Ysolde's die", the
   result, and tonight's Tale. It holds `quick.roll_hold_s` (or
   `reduced_hold_s` with reduced motion); any press goes on at once.
5. Focus: "Back to the tavern" has the default focus, with "New in the
   tavern" above it, only when `TavernNews.what_waits` is not empty: a
   class or veteran card or new story offer, an unseen story line of
   priority `news.min_line_priority` or more from the listed speakers, a
   pinned Tale, or a Forge item the player can now afford. Otherwise
   "Straight back down" has focus.

### The tavern route, measured

Data: walker 150 px/s, return point x 176, Tobin x 336, Ysolde x 1026,
cellar x 1233, door fade 0.5 s, Fortune tumble 1.2 s, descend 1.2 s.

| Step | Presses | Seconds |
|---|---|---|
| Results page, skip reveal and confirm | 1 to 2 | 0.5 |
| Door fade into the tavern | 0 | 0.5 |
| Walk to Tobin (160 px) | hold | 1.1 |
| Tobin: talk, pick Tale, close | 3 | 2.0 |
| Walk to Ysolde (690 px) | hold | 4.6 |
| Ysolde: talk, throw, close | 3 | 2.5 |
| Walk to cellar (207 px) | hold | 1.4 |
| Cellar door, descend fade | 1 | 1.2 |
| Total | 8 to 9 plus two long walks | about 14 |

Straight Back Down: 1 press (focus is already on it) or 2 (skip the
reveal first), about 2.5 s including the roll hold, which a press cuts.

Made skippable (no new information in them): the Fortune die's tumble
(a press lands it; the face, pity and moment still show) and the cellar
door fade (a press finishes it and starts the run). Both are one marked
hook in `tavern_view.gd` through `StraightBackDown.skip_wait`.

Bigger wants (not done, need the tavern's owner):
- A "Same Tale as last night" button on Tobin's panel, or Tobin's Tale
  kept by default when it is still on offer (saves 3 presses).
- Ysolde nearer the cellar door, or the Fortune panel offered from the
  door when it is the only thing missing (saves the 4.6 s walk).
- The door fade into the tavern skipped by a press.

## Formulas

- `pct = round(100 * damage_from_top_source / total_damage_taken)`
- `share = damage_from_top_source / total_damage_taken`
- `damage_pct = hit_damage / max_hp`
- `tell` = the wind-up seconds the brain reported at the hit, else the
  attack's `telegraph_s`, or for a hazard its `warning_s` in
  `balance.rooms.hazards`, shown to 0.05 s.
- `room_s = (hit time in ms - room start ms) / 1000`, -1 when unknown.
- Advice line pick: `lines[StableHash(seed_key) % lines.size()]`.
- Quick roll: exactly the tavern's `FortuneSession.roll()` (d20 plus Forge
  fortune bonus plus pity, luck token rules unchanged).

## Edge Cases

- No hits logged (old save, death before the hook): the old killer card.
- Killer freed before the hit is read: the id and attack come from the hit
  info; unknown ones use `words.unknown_name` and `unknown_attack`.
- Projectile or patch: the owner is credited; a patch's attack reads
  "{attack} ground".
- Hazard death: hazard name and tip; the `hazard` rule comes first.
- A line whose placeholders cannot all be filled is skipped, never shown
  with braces.
- Tied top sources: alphabetical by id, so the result is stable.
- Last night's Tale no longer offered: the first Tale of the fresh offer.
- Bonds lane writes `keepsake_id: ""` into run options: an empty value
  counts as unset, so last night's keepsake still carries.
- Straight Back Down fails to start (empty result): the page goes to the
  tavern instead.
- Victory or story end: no quick button, single "Back to the tavern".

## Tuning Knobs

All in `data/balance/recap.json`:
- `log.max_hits` (8), `log.shown_hits` (5), `log.off_screen_margin_px` (4)
- `layout.*`: card and Mara rects, button sizes, `hint_clear_px` (112, the
  key hint's width at 100% text, scaled with text size), figure size and
  scales
- `words.*`, `attack_names`, `attack_groups`, `kind_tips`, `hazards`,
  `enemy_tips`, `potion_effects`
- `advice.order` and `advice.rules.*.when` and `.lines`
- `quick.roll_hold_s` (1.6), `quick.reduced_hold_s` (0.9),
  `quick.roll_spin_s` (0.5), `quick.words.*`
- `news.*`: what counts as new in the tavern

## Acceptance Criteria

- [x] One hook line in the player hurt path feeds the log (unit tests:
  `tests/unit/results/damage_log_test.gd`, `damage_probe_test.gd`).
- [x] Every advice rule fires on its case and not on its near misses
  (`tests/unit/results/death_recap_test.gd`).
- [x] Death screenshots for melee, ranged, hazard, boss and potion, and
  150% text for melee and boss, in
  `production/qa/evidence/scorecard/recap-restart/`.
- [x] Any input skips the reveal.
- [x] Straight Back Down lands on the map with the profile and run equal to
  the tavern route's, apart from the quick flag
  (`tests/integration/flow/straight_back_down_flow_test.gd`).
- [x] Embers banked once; stakes and keepsake carried.
- [x] Focus rule: tavern first only when `TavernNews` reports something
  (`tests/unit/run/straight_back_down_test.gd`).
- [x] Two presses and under 10 s from death to the map.

### Debug arguments

`--route=run_results --demo=death` with:
- `--recap=<melee|ranged|hazard|boss|potion|none>`
- `--results-killer=<enemy id>`
- `--quick-shot` (presses Straight Back Down and freezes the landed roll)
- `--tavern-news` (as if something waits in the tavern)
- `--text=<pct>`, `--reduce-motion`

### For the lead

- How to Play: no wording changed. Suggested line: "After a death, Straight
  back down starts the next night at once with the same Tale."
- Sound: no new cues; the inline roll reuses `dice_roll` and `dice_land`.
- Art for critics: the killer in its wind-up pose on the recap card.

## Extension points (for other lanes)

Three seams, each a marked block that takes ONE line per lane. Mark your
line with a trailing `# [lane:<your lane id>]`.

### 1. Put your own keys on the night's result

File `src/run/flow/run_flow.gd`, function `_end_run`, between the comments
`# --- result hooks start` and `# --- result hooks end ---`. In scope there:
`run: RunData`, `result: Dictionary`, `db: GameDb`, `profile: ProfileData`,
`outcome: StringName`, `won: bool`. Example:

```gdscript
	result["stakes"] = HouseStakes.result_stamp(run, db)  # [lane:house-stakes]
```

`result` becomes `RunState.data.last_result` (memory only, never saved), so
anything JSON-like is fine. Prefix keys with your feature name.

### 2. Add a line to the night-ends page

File `src/run/results/results_extras.gd`, class `ResultsExtras`, function
`_lane_lines`, between `# --- lane hook lines start` and
`# --- lane hook lines end ---`. Signature of what you call:

```gdscript
## In your own folder. Pure: never writes to the profile.
static func results_lines(result: Dictionary, db: GameDb, profile: ProfileData) -> Array
```

and the hook line is

```gdscript
	out.append_array(HouseStakesResults.results_lines(result, db, profile))  # [lane:house-stakes]
```

Each entry is built with

```gdscript
ResultsExtras.line(label: String, value: String = "", icon: String = "", tone: String = ResultsExtras.TONE_PLAIN) -> Dictionary
```

- `label`: two or three words ("Stakes", "Gentle Night", "Build").
- `value`: what it says ("Double or nothing", "x1.5 Embers"); may be "".
- `icon`: a `PixelIcon` id (`src/ui/icons/`) or "" for none.
- `tone`: `ResultsExtras.TONE_PLAIN`, `TONE_GOOD`, `TONE_BAD` or `TONE_GOLD`.

Return `[]` when your key is missing from `result` (old results, the debug
sample night). The page shows at most three extra lines
(`balance.recap.extras.max_lines`), in hook order, as one strip under the
ledger rows. A provider can also be registered at run time with
`ResultsExtras.register(Callable)`; same signature.

### 3. Carry last night's choice into Straight Back Down

Straight Back Down starts the next night from the night-ends page with last
night's choices. File `src/run/flow/quick_restart.gd`, class `QuickRestart`,
function `carry_over`, between its two marker comments. In scope:
`profile: ProfileData`, `db: GameDb`, `options: Dictionary` (the
`RunFlow.start_run` options being built). Example:

```gdscript
	options["stakes"] = HouseStakes.last_choice(profile, db)  # [lane:house-stakes]
	options["keepsake_id"] = Keepsakes.last_choice(profile, db)  # [lane:bonds-keepsakes]
```

If no line is added, `QuickRestart` reads these defensively itself: the
first of `profile.tavern["last_stakes"]`, `profile.tavern["stakes"]`,
`profile.get("last_stakes")` that exists becomes `options["stakes"]`, and the
first of `profile.tavern["last_keepsake_id"]`, `profile.tavern["keepsake_id"]`,
`profile.get("last_keepsake_id")` becomes `options["keepsake_id"]`. If your
field has another name, add the hook line.

Whatever `MetaRunStart.flow_options` and `apply_extras` do with those
options happens on this route too: it calls the same two functions the
cellar door calls.
