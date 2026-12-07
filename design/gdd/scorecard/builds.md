# Builds: families, set bonuses, trade-offs and elite spoils

Owner: lane builds. Data: `data/balance/builds.json`, `data/perks.json`,
`data/relics.json`. Code: `src/run/build/` (BuildIdentity, BuildRuntime,
EliteSpoils, RelicOffer, ModifierStack, RelicHooks, BuildEffects),
`src/run/progression/perk_offer.gd`, `src/ui/hud/build_badge.gd`.

## Overview

Every perk and relic belongs to one of six build families: the Gambler,
the Bruiser, the Spellwright, the Fumbler, the Purse and the Bulwark.
Owning two or three items of a family switches on that family's set
bonuses. All 18 perks were reworked so none is a flat bump: each one
changes a rule or carries a stated cost. Every common relic has a
condition or a cost. Twelve new relics fill out the families (44 in all).
Elites now pay one relic from a choice of three, which fixes the bug
where the elite relic was rolled but never granted. A HUD badge names
the leading family and its set tier, and every choice card shows its
family tag, the set progress it would make and its cost in red.

## Detailed Rules

1. **Family membership.** Each perk and relic has a `family` field (one
   of the six ids in `builds.family_order`). The schemas validate it.
2. **Counting.** A family's count is its relics held (inert ones too)
   plus its distinct perks held. Perk ranks do not count twice.
3. **Set bonuses.** At count 2 the tier 2 bonus is active; at 3 both
   tiers are. Bonuses are expressed in the same `build_modifier` and
   `build_hook` vocabulary as items, under owner `set:<family>:<tier>`,
   so ModifierStack and RelicHooks treat them exactly like relics.
   Per-room, per-act and charge state lives in `run_flags.set_state`.
4. **Leading family.** The family with the highest count; ties go to the
   earlier family in `family_order`. The badge appears at
   `badge_min_items` (2) and shows emblem, name, and one pip per active
   tier. When a tier switches on, the badge flashes, plays `relic_land`
   and shows the bonus text for 3.2 s (no scale motion under reduced
   motion).
5. **Offers.** Level-up shortlists and elite spoils hold at least
   `min_families` families when the pool allows it. The last slot is
   weighted by `lead_bias` towards the leading family, so a build can
   be chased without being forced.
6. **Elite spoils.** Entering an elite node rolls `choices` relics (pity
   state is restored afterwards so the preview does not spend it).
   Clearing it queues the Spoils panel once; picking grants the relic,
   skipping pays `exhausted_gold x skip_gold_mult`. If no relic is
   left in the pool, the gold is paid directly.
7. **Costs.** A trade-off item has a `cost` string that is also the
   trailing sentence of its description. Cards render it as a separate
   red "Cost:" line.
8. **Relic count target.** A typical run holds about six relics by the
   end of Act 2: elite, treasure and boss in Act 1, elite and treasure
   in Act 2, plus one or two from events and merchants.

### Set bonuses

| Family | 2 items | 3 items |
|---|---|---|
| Gambler | First attack each room is a guaranteed crit | Each crit makes the next swing deal 20% more |
| Bruiser | Heavy attacks never fumble | Heavy crits throw a shockwave (15 + 2/level, 80 px) |
| Spellwright | Every kill restores 6 mana | Melee hits restore 2 mana; spells hit 20% harder |
| Fumbler | Fumbles deal full damage and refund 15 mana | After a fumble, the next attack is a guaranteed crit |
| Purse | Room clear pays 5% of gold as interest (cap 10) | Once per act, a killing blow costs 50 gold instead |
| Bulwark | When hit, retaliate for 8 + 1/level within 64 px | Once per act, a killing blow leaves 1 HP and heals 20% |

## Formulas

- `count(f) = relics_of(f) + distinct_perks_of(f)`
- `tier(f) = 3 if count >= 3, 2 if count == 2, else none`
- Burst damage `= amount + per_level x player_level`, applied to enemies
  within `radius` px through their hurtbox.
- Interest `= min(cap, floor(gold x rate))` on room clear.
- Per-charge damage `= damage_pct x charges` (charges capped per hook).
- Last-slot weight `= base_weight x lead_bias` for leading-family items.
- Elite skip gold `= exhausted_gold x skip_gold_mult` (25 in Act 1).
- `hp_cost` is paid only while `hp > hp_cost` (`BuildRuntime.payable_hp`):
  a cost never kills.

## Edge Cases

- Old saves need no migration: all new state is in `run_flags` with
  empty defaults; a missing `family` on modded data counts towards no set.
- Losing an item (curse, trade) drops the count; the tier switches off
  and its per-act state is kept, so a once-per-act bonus cannot be
  re-armed by selling and rebuying.
- Purse survive with under 50 gold does not trigger.
- Gold actions clamp at zero gold.
- A shrugged lethal hit leaves the player on 1 HP. If a survive hook
  also fires on that hit, both spend their limits (known gap: wasteful,
  never harmful).
- Elite spoils are granted once per node even if `complete_node` repeats.
- An empty relic pool pays gold instead of showing an empty panel.

## Tuning Knobs

All in `data/balance/builds.json` unless noted: `badge_min_items`,
`family_order`, `offer.lead_bias`, `offer.min_families`,
`elite_spoils.choices`, `elite_spoils.skip_gold_mult`, every set bonus
amount, radius, rate, cap and limit under `families.<id>.sets`,
`hook_stats` and `flat_stat_keys` (stat chips). Per-item numbers live in
`data/perks.json` and `data/relics.json`.

## Acceptance Criteria

- Every perk and relic names a valid family; every common relic has a
  condition or a cost; no perk is a pure flat bump
  (`tests/unit/builds/builds_data_test.gd`).
- Set tiers switch on at 2 and 3 and feed combat mods and hooks
  (`build_identity_test.gd`, `build_hooks_test.gd`, `build_runtime_test.gd`).
- Clearing an elite always offers three relics and grants the pick
  (`build_offers_test.gd`, regression test fails without the fix).
- Cards show family tag, set progress and cost; HUD badge appears at
  two items and flourishes on a new tier (`build_cards_test.gd`;
  screenshots in `production/qa/evidence/scorecard/builds/`).
