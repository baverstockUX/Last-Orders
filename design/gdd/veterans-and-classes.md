# Veteran Nights and the Second Class

> **Status**: Approved for build (Christian's brief, 2026-12-06 21:56: "add further variants after the player is on say 5 or more runs. More variation in the bosses, perhaps some extra weapon choices. If they complete it, add a second character class the player can choose to play as instead (which starts a new game entirely, and from that point they can pick that class instead)"; 22:07: "more enemy variety so each run feels fresh").
> **Owner**: game-designer. **Depends on**: enemies.md, weapons-and-relics.md, meta-progression.md, tales.md, run-map.md, rooms-and-floors.md, dialogue-and-story.md, save-and-settings.md.

## Summary

Three layers of freshness. (1) Six new everyday enemies, two per act, join the spawn pools from the first run. (2) Veteran Nights switch on after the fifth night: champion enemies with one affix, boss forms (two per boss), the Rat King joining the Act 1 boss pool outside his Tale, elite pools that use every elite, and three new forgeable weapons. (3) Finishing the story (the Final Hand) unlocks a second class, the Hedge Witch. Choosing her starts a new story; from then on the player picks a class each night.

## Overview

Repeat runs of Last Orders were drawing from 2 to 4 enemies per act, one boss per act outside Tales and five weapons. This document adds content and a gate. Everyday content (new enemies) is ungated, because a first-time player benefits from it as much as a veteran. The spikier content (champions, boss forms, extra weapons) waits for the fifth night so the first nights stay readable, which matches the onboarding hand-holding of the first three nights. The second class is a post-game reward and a reason to play the story again.

## Player Fantasy

"The cellars remember me." After a handful of nights the House notices you: the Warden turns up in iron, the rats carry a crown, a gilded grunt glitters in the second wave, and Brenna has new steel on the rack. After the Final Hand, a stranger in a moss-green cloak takes your stool and you get to see the whole story again through her eyes.

## Detailed Design

### Core Rules

1. **New enemies (all nights).** Added to `data/enemies.json` and `balance.rooms.pools`:

| id | Name | Act | Role | Attacks (existing kinds) | Cost | Weight |
| --- | --- | --- | --- | --- | --- | --- |
| `keg_hound` | Keg Hound | 1 | Fast melee rusher; a cellar mastiff with a brass spigot collar | `bite` melee; `bowl_over` charge | 2 | 20 |
| `tallow_moth` | Tallow Moth | 1 | Flying, ranged; a moth of candle wax | `wax_drip` lob (small burning patch) | 2 | 15 |
| `bilge_crab` | Bilge Crab | 2 | Armoured melee; high poise, low knockback | `pinch` melee; `shell_rush` charge | 3 | 25 |
| `bell_ringer` | Drowned Bellringer | 2 | Ranged controller; a drowned acolyte with a handbell | `peal` ring (as `hollow_note`) | 3 | 20 |
| `chip_golem` | Chip Stack | 3 | Heavy melee; a golem of stacked gambling chips | `stack_slam` melee; `chip_wave` shockwave | 3 | 25 |
| `loan_shark` | Loan Shark | 3 | Mid-range bruiser; a dapper shark-headed lender | `ledger_jab` melee; `repo_hook` hook | 3 | 20 |

Stats follow enemies.md tier budgets at their home act (HP, damage, telegraph at least 0.4 s for normals). Existing weights are kept; the new rows only add to the pool.

2. **Veteran Nights gate.** Open when `runs_started >= veteran.runs_required` (5) or `legacy.stories_completed >= 1`. *Changed 2026-12-07 (House Stakes, design/gdd/scorecard/house-stakes.md):* the open gate no longer switches Veteran Nights on. It unlocks Mara's House Stakes board, where champions (rule 3) and boss forms (rules 4 and 5) are two wagers the player may chalk before a night. The night's wagers are read once at run start into `run.run_flags.stakes`, and `run.run_flags.veteran` is true when either Veteran wager is on, so a resumed run never changes. The first tavern visit with the gate open shows a one-time card ("Word travels below...") introducing the board; it replaces the old Veteran card, and profiles that had automatic Veteran Nights see a "Veteran Nights are a wager now" text with nothing forced on.

3. **Champions (Champions wager).** In Fight rooms, each spawned normal enemy rolls on the `rooms` stream: chance `veteran.champion_chance` per act (0.08, 0.12, 0.16); at most `veteran.champion_max_per_wave` (1) per wave and none in the first room of a run. Elites roll at `veteran.elite_champion_chance` (0.25). A champion takes one affix by weight:

| Affix | Effect | Look |
| --- | --- | --- |
| Ironhide | Damage taken x0.7, poise +20, knockback x0.5 | Steel-grey rim |
| Quick | Move speed x1.3, cooldowns x0.8 (telegraphs unchanged) | Pale-green rim, after-images |
| Embered | Leaves a 2 s fire patch on death (Cinder Guest rule) | Hot-orange rim, ember motes |
| Bloated | HP x1.6, size x1.15 | Moss rim |
| Gilded | Gold x3 and +1 Ember | Gold rim and sparkle |

Every champion gives XP x1.5 and shows its affix name above its HP bar. Telegraph timings are never shortened (fairness rule in enemies.md).

4. **Boss forms (Boss Forms wager).** When a boss node is generated on a night with the Boss Forms wager, it rolls `veteran.boss_form_chance` (0.5) for a form from that boss's list. A form: display name, tint, `hp_mult`, `damage_mult`, `move_mult`, `cooldown_mult` (not below 0.75), and `add_attacks` (attack defs borrowed from the existing kinds). The map and the boss bar show the form's name. Forms:

| Boss | Form | Gist |
| --- | --- | --- |
| Cellar Warden | The Iron Warden | HP x1.25, armour (damage taken x0.85), keg toss throws two kegs |
| Cellar Warden | The Ratcatcher Warden | Summons rats instead of grunts, adds a net lob that slows |
| Rat King | The Plague King | Plague cough twice as wide, rat tide every phase |
| Rat King | The Gilded King | Crown toss splits in three, drops extra gold |
| Drowned Choirmaster | The Tidal Choirmaster | Undertow more often, adds a wave shockwave |
| Drowned Choirmaster | The Bellwether | Summons Bellringers instead of wisps |
| Croupier's Champion | The High Roller | Roulette floor twice per phase, faster deals |
| Croupier's Champion | The Loan Champion | Adds the Loan Shark's repo hook, gilded drops |

5. **Boss pool (veteran).** With no Tale override or planned boss for the act, Act 1 picks between `cellar_warden` (weight 60) and `rat_king` (40). Tales keep their pinned bosses.

6. **Elite pools (all nights).** Elite nodes draw from an act pool instead of a single elite: Act 1 `barrel_brute`; Act 2 `siren_matron` 60, `hollow_cantor` 40; Act 3 `debt_collector`. (Fixes the Hollow Cantor never spawning outside The Drowned Choir.)

7. **New weapons (veteran).** Forged at Brenna's once the gate is open (`unlock` condition `runs_started >= 5`, or `legacy.stories_completed >= 1`), then they join the run pool and the Weapon Rack like the others:

| Weapon | Embers | Scaling | Combo | Trait |
| --- | --- | --- | --- | --- |
| Chain Flail (`chain_flail`) | 90 | Might 0.8, Finesse 0.2 | 2 wide arcs, heavy is a spin that hits both sides | Hits ignore half of an enemy's poise threshold |
| Rapier (`rapier`) | 110 | Finesse 1.0 | 4 fast narrow thrusts, long reach | `crit_range_bonus` 1; a crit refunds 30% of the dash cooldown |
| Butcher's Cleaver (`cleaver`) | 100 | Might 0.6, Finesse 0.4 | 3 chops | Every third hit on the same enemy deals +50% damage ("chop") |

8. **The Hedge Witch (second class).**
   - *Unlock:* the first time `final_hand_won` is true, the class is added to `legacy.classes_unlocked` (survives a new story). A reveal card shows on the results screen after the ending.
   - *Starting a new story:* while the Witch is unlocked but `legacy.class_select_open` is false, the tavern (and the title menu) offer "Begin a new story as the Hedge Witch". It asks for confirmation, then resets the profile to a fresh story (Embers, forge, unlocks, Tales, story flags, stats, dialogue history, tavern and fortune state) while keeping settings, onboarding seen-state and `legacy`. It sets `legacy.class_select_open = true`, `legacy.stories_completed += 1` (already counted at the ending) and selects the Witch for the first night.
   - *Choosing afterwards:* once `class_select_open`, the tavern's "Who are you tonight?" panel (the background panel) shows a class row above the backgrounds: The Newcomer or The Hedge Witch. The choice is remembered in `profile.tavern.class_id`.
   - *Kit:* starts with the Oak Staff (tier 0) and Firebolt; Wits +2, Might -1 (floor 0); max HP 80 (Newcomer 100); passive **Hedgecraft**: each kill restores 5 mana and spells cost 15% less (after the existing cost floor). Backgrounds still apply on top.
   - *Look:* her own full sprite set at the hero's 128 x 80 cell and 48 px body, same animation names as the Newcomer.
   - The Newcomer remains the default class and is unchanged.

### States and Transitions

Veteran gate: `closed` to `open` (never closes; a new story keeps it open through `legacy.stories_completed`). Class: `locked` to `unlocked` (final hand) to `selectable` (new story begun).

### Interactions with Other Systems

Wave planner (pools, champion rolls), map generator (boss pool and forms), enemy factory (affix and form application), combat (Hedgecraft modifiers, weapon traits), forge (weapon entries), tavern background panel (class row), profile (legacy block, reset), ending/results (reveal), How to Play and onboarding text.

## Formulas

- Champion chance per spawned normal: `p = veteran.champion_chance[act]`; expected champions per Fight room with about 6 normals: 0.5 (Act 1), 0.7 (Act 2), 1.0 (Act 3, capped at 1 per wave).
- Champion XP: `floor(base_xp x 1.5)`. Gilded gold: `gold x 3`.
- Boss form HP: `hp_form = floor(hp x hp_mult)`; effective cooldown `cd x max(cooldown_mult, 0.75)`.
- Hedgecraft spell cost: `max(cost_floor, round(cost x (1 - 0.15)))`.

## Edge Cases

- A resumed run reads `run_flags.stakes` (or, for saves from before the board, `run_flags.veteran`), never the live profile, so a run never changes mid-way.
- Champions never spawn in Tale scripted fights' first wave, the first room, or as summons.
- A boss form that borrows an attack the boss's art lacks uses the boss's generic attack animation.
- The Witch with a background that gives Might still floors at 0 before the bonus.
- A save from before this change has no `legacy` block: treated as empty; a profile that already has `final_hand_won` unlocks the Witch on the next results or tavern visit.
- Debug: `--veteran` forces the gate and puts both Veteran wagers on; `--stakes=id:rank,...` chalks any wagers; `--class=hedge_witch` selects the class for screenshots.

## Dependencies

See header. Content data in `data/enemies.json`, `data/weapons.json`, `data/forge.json`, `data/classes.json`; tuning in `data/balance/veteran.json`.

## Tuning Knobs

`veteran.runs_required` (5), `champion_chance` per act, `champion_max_per_wave`, `elite_champion_chance`, affix weights and multipliers, `boss_form_chance`, per-form multipliers, `boss_pools` weights, weapon Embers prices, Witch `max_hp`, stat changes, Hedgecraft `kill_mana` and `spell_cost_pct`.

## Acceptance Criteria

1. A fresh profile never sees champions, boss forms or the new weapons; a profile with `runs_started >= 5` can forge the weapons and sees champions and boss forms only on nights it wagers them (unit tests on the gate, the board, the wave planner and the map generator with fixed seeds).
2. Each new enemy spawns in its act's Fight rooms and has a full sprite set (idle, move, windup, attack, hurt, death) that passed critic review.
3. Every boss form changes the boss's name on the map and boss bar and its numbers as listed.
4. Hollow Cantor appears in Act 2 elite nodes outside its Tale.
5. The three weapons can be forged after the gate opens and play their trait.
6. Winning the Final Hand unlocks the Hedge Witch; choosing her asks for confirmation, starts a fresh story, keeps settings; afterwards the class row lets the player pick either class each night.
7. How to Play and onboarding mention champions, boss forms and classes; every new spell-like text keeps `spell_what` in step.
