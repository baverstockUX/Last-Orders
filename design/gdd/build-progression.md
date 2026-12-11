# Build Progression: Signatures, Mastery and The Usual

Status: **Phase 1 built** (2026-12-11: A1, A2, A4, A5). Phases 2 and 3 are proposed. Owner: lane builds.
Extends `design/gdd/scorecard/builds.md` (families and set bonuses),
`progression.md` (perks), `enemies.md` (act scaling) and `meta-progression.md`.

> **Quick reference**: Layer: `Feature` · Priority: `Post-MVP` · Key deps:
> `scorecard/builds.md, progression.md, enemies.md, meta-progression.md,
> weapons-and-relics.md, tavern-hub.md`

## Why this exists

Christian's ask (2026-12-11): builds should progress over time so the player
builds up a sense of being overpowered, and can zone into repeatable play
styles they enjoy most.

What the game does today, and why neither feeling lands:

1. **The power curve is flat by design.** `enemies.md` F1 sets enemy
   HP_mult to 1.0, 1.6 and 2.2 per act, "slightly above the expected player
   damage multiplier P(a) = 1.0, 1.5, 2.1, so each act is a touch tougher".
   A standard foe takes about as many hits in Act 3 as in Act 1. The player
   gets stronger on paper and never feels it.
2. **Builds peak early and stop.** Set bonuses top out at 3 items. A run holds
   about 9 perks and 6 to 8 relics, so the last half of a run adds items that
   change nothing you can see.
3. **Costs never go away.** The scorecard push (PR 45) gave every perk and
   common relic a cost, which fixed "flat perks" but means a late build is a
   pile of trade-offs, not a power fantasy.
4. **No style carries between nights.** Every run starts from a blank slate
   and the offer bias only kicks in after two items of one family. A player
   who loves the Gambler has no way to say so, and nothing about having played
   it twenty times shows.

The fix has two halves: **in a run**, power should compound and visibly
outpace the crowd by Act 3; **across runs**, the families you play should
grow a reputation that lets you order your favourite style at the bar.

## Overview

- **Signatures (in run).** A third set tier at 5 items: one loud,
  rule-breaking effect per family that makes Act 3 feel like the build is
  breaking the cellar.
- **Mastered perks (in run).** From level 6, a perk you already hold can be
  taken again as its Mastered form: the cost is gone and the gain grows.
  Early picks are trade-offs; late picks pay them back.
- **The crowd falls behind (in run).** Ordinary enemies scale more gently
  than the player, so fodder that took four hits in Act 1 dies in one or two
  by Act 3. Elites and bosses keep their current curve, so the test stays.
- **Renown (across runs).** Each family earns Renown when a run reaches its
  set tiers. Renown ranks unlock new items for that family, then the right
  to **order The Usual**: name a family at the bar and start the night
  leaning into it.
- **Chalk it off (across runs).** Strike up to three items from the pool so
  the builds you like turn up more often.

## Player Fantasy

"By the Vault I'm a walking disaster for anything that isn't a boss." The
early acts are about making choices with teeth; the last act is about
watching the choices pay out. Back at the Hollow Flagon, Mara knows your
order ("The usual? Dice and bad decisions, then"), your family's emblem is
chalked on the board, and you can walk into the next night already leaning
into the style you love, or say "surprise me" and take your chances.

## Detailed Rules

### Part A: in a run

**A1. Signature tier.** Each family gains a set tier at 5 items
(`builds.families.<id>.sets.5`), counted exactly like tiers 2 and 3 (relics
held plus distinct perks). Tiers 2 and 3 stay on. Only one family can hold
its Signature at a time in practice; if two reach 5, both are active.

| Family | Signature (5 items) | Effect |
|---|---|---|
| Gambler | **House Edge** | Natural 19 and 20 both crit (crit range +1). Each crit arcs to the nearest other foe within 120 px for half its damage. Card: "Crits chain on". |
| Bruiser | **Earthshaker** | Every heavy throws a shockwave (15 damage, +2 a level, 80 px), crit or not. Each kill adds 5% damage for the rest of the room (up to 5 stacks, 25%). Card: "Heavies quake". |
| Spellwright | **Overflow** | Kills refill 12 mana and spells hit 30% harder. Card: "Kills refill mana". (Built simpler than first proposed: the free-spell-after-a-kill timing is left for a later pass.) |
| Fumbler | **Pratfall Master** | A fumble counts as a crit: crit damage and every on-crit effect, plus the fumble burst. Card: "Fumbles now crit". |
| Purse | **Paid in Full** | Every 100 gold you carry adds 6% damage (up to 36%). Kills drop 2 extra gold. Card: "Gold hits hard". |
| Bulwark | **Immovable** | You cannot be knocked back (a hit still grants its invulnerability). Each hit taken throws a retaliation burst (16 damage, +2 a level, 64 px). Card: "No knockback". |

Each Signature is expressed in the existing `build_modifier` and
`build_hook` vocabulary where it can be; new hook actions needed: `arc`
(Gambler), `room_stack` (Bruiser), `free_cast` (Spellwright),
`fumble_as_crit` (Fumbler), `gold_scaled_damage` (Purse), `no_knockback`
(Bulwark). When a Signature switches on: badge gains a gold third pip, a
3.2 s banner with the Signature's name, a unique sting (ElevenLabs SFX),
and its effect has a distinct VFX so the player sees it fire.

**A2. Offer pull towards 5.** Once the leading family is at 3 or more,
`lead_bias` rises to `signature_lead_bias` (4.5) so a committed build can
realistically reach 5 by mid Act 2 to early Act 3. `min_families` (2) still
holds, so every offer keeps an out.

**A3. Mastered perks.** Every perk with a `cost` gains a `mastered` block in
`data/perks.json`: `{ "gain": "...", "effects": [...] }`. From
`mastery_min_level` (6), a perk the player already holds at its max stacks
can appear in a shortlist as its Mastered form (gold frame, "Mastered"
tag). Taking it removes the perk's cost effects and adds the mastered
effects, which are the gain at 1.5 times. A Mastered perk counts once
for family sets (it is the same perk). At most one Mastered card per
shortlist. Example: Heavy Hand (Heavy +20%, Light -5%) masters to
Heavy +30%, Light penalty gone.

**A4. The crowd falls behind.** Enemy HP_mult splits by role:

| Role | Act 1 | Act 2 | Act 3 | Change |
|---|---|---|---|---|
| Fodder and standard | 1.00 | 1.35 | 1.70 | Was 1.0, 1.6, 2.2 |
| Elite | 1.00 | 1.60 | 2.20 | Unchanged |
| Boss | per boss | per boss | per boss | Unchanged |

Damage multipliers (`dmg_mult_step`) are unchanged, so ordinary foes still
hurt; they just fall over faster. To keep fights full, Act 3 waves gain
`act3_extra_per_wave` (1) standard enemy. The player now cuts through crowds
and is still tested by elites and bosses.

**A5. Power readout.** The results page gains one line: "Hits to fell a
cellar rat: Act 1 4, Act 3 1" (average hits to kill per act, for the most
common standard enemy met in both). Damage numbers above 2x the target's
max HP show as "OVERKILL" (built in Candle with an Ink outline, sitting on the hit's damage number: the art critics ruled the crit Spark and Gold pair out).

### Part B: across runs

**B1. Renown.** Each family has lifetime Renown on the profile
(`profile.renown.<family>`, survives a new story like the legacy block).
At run end, for every family whose set tier reached at least 2 during the
run: `renown += tier_reached x act_reached` (tier 2, 3 or 5; act 1 to 3).
A first Signature in a family also pays a one-off 10.

**B2. Renown ranks.** Thresholds 10 / 30 / 60 / 100 / 160.

| Rank | Name | Unlock for that family |
|---|---|---|
| 1 | Regular | You may **order** this family at the bar (B3). |
| 2 | On the Slate | Two new items join that family's pool (12 new relics in all). Unlocks Chalk it off (B5) the first time any family reaches rank 2. |
| 3 | The Usual | Ordering this family also starts the night with one of its commons (choice of 2). |
| 4 | House Special | A second Signature for the family; pick which one at the bar when ordering. |
| 5 | Name on the Wall | A painted plaque for the family on the tavern wall, and a title on the results page. |

**B3. Ordering at the bar.** Before a night starts, Mara asks "The usual?"
The player picks one family at rank 1 or more, or **Surprise me** (default
on a fresh profile, and the old behaviour). An ordered family:

- counts as the leading family for offer bias from the first offer
  (`lead_bias` applies even at 0 items);
- shows its emblem on the HUD badge from the start, dimmed until 2 items;
- (rank 3) grants a starting common of that family, chosen from 2;
- (rank 4) uses the Signature the player picked.

Ordering never grants set progress on its own, and never removes other
families from offers (`min_families` holds). The last order is remembered.

**B4. Classes and weapons.** Orders work for any class. The Hedge Witch's
order screen suggests the Spellwright, the Newcomer's suggests nothing.
No weapon is locked to a family.

**B5. Chalk it off.** Once any family reaches Renown rank 2, Mara's slate
gains a "Not on my tab" list: strike up to `chalk_slots` (3) perks or
relics from the run pool. Struck items never appear in shortlists, spoils
or shops. Changes are free and only take effect from the next night.
Boss relics and Tale relics cannot be struck.

## Formulas

**F1. Expected player damage multiplier with this spec.**
`P(a) = stat(a) x weapon_tier(a) x items(a)`, with stat 1.1 / 1.3 / 1.4,
weapon tier 1.0 / 1.15 / 1.45, items 1.0 / 1.1 / 1.3 (sets, mastered perks
and a likely Signature). P = 1.10, 1.64, 2.64.

**F2. Hits to kill a standard foe, relative to Act 1.**
`H(a) = HP_mult_role(a) / P(a)`, normalised to Act 1.

| Act | Today (HP 2.2 path) | With this spec |
|---|---|---|
| 1 | 1.00 | 1.00 |
| 2 | 1.07 | 0.90 |
| 3 | 1.05 | 0.71 |

Elites keep H(3) near 0.92, so they still feel like walls. The 29% drop for
crowds is the felt "I'm stronger now"; a Signature run lands nearer 0.55.

**F3. Renown pacing (median player).** A typical run reaches Act 2 with one
family at tier 3: 3 x 2 = 6 Renown. Rank 1 (10) arrives in run 2, rank 3
(60) in about 8 runs of one family, rank 5 (160) in about 20. A player
spreading across families reaches rank 1 in most families by run 12.

## Edge Cases

- **Two families at 5.** Both Signatures are active. Rare enough to leave
  as a jackpot; batch bots report how often (target under 3% of runs).
- **Ordered family with its pool exhausted.** Offer bias falls back to the
  real leading family; no empty slots.
- **Mastered perk when stacks are not maxed.** Not offered; Mastery only
  follows full stacks so it never competes with an ordinary rank.
- **Chalk it off empties a family.** Striking is refused if it would leave
  a family with fewer than 5 items in the pool, so every Signature stays
  reachable.
- **Purse Signature and the Purse tier 3 death save.** The save costs 50
  gold first, then damage recalculates from the new total.
- **Gentle Nights assist.** Renown is earned normally; assist does not
  change the crowd curve.
- **Veteran Nights and House Stakes.** Unchanged. Champions count as
  elites for HP_mult.
- **Old saves.** Renown starts at 0; a one-off backfill grants rank 1 in the
  family the save's last three runs led most (from the Ledger), so returning
  players can order from their first night back.

## Dependencies

- `scorecard/builds.md`: families, counting, offers. This spec adds tier 5,
  `signature_lead_bias` and the ordered-family override.
- `progression.md` R6/R7: shortlist draw gains Mastered cards.
- `enemies.md` F1: HP_mult splits by role.
- `meta-progression.md` and `save-and-settings.md`: `profile.renown`,
  `profile.chalked`, `profile.last_order`.
- `tavern-hub.md` and `feats.md`: the order prompt and Chalk it off live on
  Mara's side of the bar.
- `hud-and-menus.md`: badge third pip, results page line, Mastered frame.

## Tuning Knobs

| Knob | Default | Range | Effect |
|---|---|---|---|
| `builds.signature_items` | 5 | 4 to 6 | Items for the Signature |
| `builds.offer.signature_lead_bias` | 4.5 | 3 to 6 | Pull towards 5 once at 3 |
| `progression.mastery_min_level` | 6 | 4 to 8 | When Mastered cards can appear |
| `progression.mastery_gain_mult` | 1.5 | 1.2 to 2.0 | Mastered gain size |
| `enemies.hp_mult_step_crowd` | 0.35 | 0.2 to 0.6 | Crowd toughness per act |
| `encounters.act3_extra_per_wave` | 1 | 0 to 2 | Act 3 wave density |
| `meta.renown_thresholds` | 10/30/60/100/160 | | Rank pace |
| `meta.chalk_slots` | 3 | 0 to 5 | Items you can strike |

## Acceptance Criteria

1. A run whose family reaches 5 items shows the Signature banner, the gold
   third pip, and the effect fires with its own VFX and sting (screenshot
   evidence in `production/qa/evidence/build-progression/`).
2. In 200 batch-bot runs, the median hits-to-kill a standard foe in Act 3
   is at most 0.75 of Act 1, and elites stay within 0.85 to 1.05.
3. At least 35% of bot runs that reach Act 3 hold a Signature; under 3%
   hold two.
4. From level 6, a held max-stack perk can appear as a Mastered card and
   taking it removes its cost (unit test on the modifier stack).
5. A profile with a family at rank 1 sees "The usual?" before a night;
   ordering makes the first level-up shortlist's last slot that family
   (when eligible) and shows the dimmed badge.
6. Struck items never appear in any offer across 1,000 seeded draws.
7. Renown survives a new story and old saves receive the backfill.
8. Bot win rate (normal nights) rises by no more than 10 points; if it
   rises further, tune `hp_mult_step_crowd` up before shipping.

## Delivery plan

| Phase | Contents | Art and audio |
|---|---|---|
| 1. Power you can feel (built 2026-12-11) | A1 Signatures, A2, A4 crowd curve, A5 readout | Signature gem pip and card, House Edge chain arc, OVERKILL, 6 stings (critic scores: production/qa/evidence/build-progression/critic-summary.md) |
| 2. Your style | B1 to B3 Renown and ordering, A3 Mastered perks | Order prompt panel, Mastered card frame |
| 3. Deeper styles | B2 rank 2 and 4 content (12 relics, 6 alt Signatures), B5 Chalk it off, rank 5 plaques | 12 relic icons, 6 plaques |

All new art goes through the Opus critic loop to 8/10.

## Open Questions

1. Is the softer crowd curve (A4) too generous with the Signature on top?
   Batch bots answer the numbers; Christian's hands-on play answers the feel.
2. Should ordering cost anything (a round for the house, 10 gold)? Proposed:
   no, ordering is a preference, not a power purchase.
