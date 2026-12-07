# Feats (Mara's Tab)

> **Status**: Implemented (polish Iteration B, plan item 5.4)
> **Data**: `data/balance/feats.json` | **Code**: `src/meta/feats/`, `src/meta/tavern/panels/feats_panel.gd`
> **Depends on**: `meta-progression.md` (Embers), `tavern-hub.md` (Mara), `veterans-and-classes.md` (new story)

## Overview

Mara keeps a slate behind the bar. Each chalked line is a feat: a small, named thing to do in the cellar ("clear a fight without losing any health", "fell an Elite with a spell", "win a night as the Hedge Witch"). Doing it marks the line done; back in the tavern the player claims it from Mara's tab and it pays its Embers, once. There are 22 feats in four tiers. The slate gives a night a second goal beside "get deeper", and gives the walk back to the bar something to collect.

## Player Fantasy

"Mara will want to hear about this." The player does something neat, a notice says the barkeep would like to know, and later Mara strikes a line off the slate and counts Embers out of the tin. It should feel like a regular being bought a drink for a good story, not like a checklist being audited: short lines, pub names, a stamp, coins on the counter.

## Detailed Rules

1. **A feat** has an id, a title, a hint, a tier (1 to 4), an Ember reward, an optional `hidden` flag, a `type` and `params`. All of it is data (`feats.json`); no feat is named in code.
2. **Events.** A feat listens to one event: `room_cleared` (a Fight, Elite or boss room is cleared), `node_completed` (any map node is finished), `boss_killed`, `run_ended`. When its event fires, every `params.when` condition (`{key, op, value}`, ops `== != >= <= > < in`) must hold on the event's facts.
3. **Types.** `once`: done on the first matching event. `count`: done after `target` matching events, or once the fact named by `add` has summed to `target` (progress carries across nights). `distinct`: done once the fact named by `key` has taken `target` different values (every value of `of` when no target is given).
4. **Done, then claimed.** A done feat is recorded on the profile at once. Its Embers are paid only when the player claims the line on Mara's tab, exactly once. Nothing expires.
5. **In the run** a done feat shows one notice (the shared toast): "<Title>. Mara will want to hear about this." The night's feats are also listed in the run result (`feats_completed`) for the results page.
6. **In the tavern** a small slate with a lit ember stands by Mara's name while anything is claimable, and her talk menu line reads "What's on my tab? (N to claim)".
7. **Mara's tab** lists every feat under its tier heading with its reward. Open lines are plain chalk, claimable lines are lit, claimed lines are struck and stamped. The detail pane shows the hint, progress for counted feats, the reward and the state. Pressing a claimable line strikes it, stamps it and flies Embers to the counter, which counts up as they land. Under Reduce motion the line is simply struck and the counter rolls.
8. **Hidden feats** (tier 4) show "Mara keeps this one quiet" and no hint until done. Their reward is always shown.
9. **New story.** The feats record (done, claimed, progress) outlives a new story, like the legacy block and the Ledger; only a full profile wipe clears it. Embers follow the existing rule (a new story starts at 0), so lines done but not yet claimed can be claimed into the new story.

### Facts

Every event carries the run's context: `act`, `row`, `nodes` (nodes entered tonight), `class_id`, `level`, `gold`, `hp`, `max_hp`, `hp_pct`, `relics` (count), `luck`, `fortune`, `tale_id`, `weapon_id`, `spell_id`, `run_kills`; and the current node's counters: `hits_taken`, `damage_taken`, `dashes`, `spell_kills`, `elite_spell_kills`, `nat20_attacks`, `nat20_checks`, `checks_rolled`. Per event: `room_cleared` and `node_completed` add `kind`; a merchant node adds `merchant_items`, `merchant_sold`, `merchant_unsold`; `boss_killed` adds `enemy_id`; `run_ended` adds `outcome`, `kills`, `bosses`, `tale_completed`, `embers`.

### The slate

| Tier | Embers | Feats |
| --- | --- | --- |
| 1 Small beer | 10 | First Pour (clear a Fight), Clean Apron (clear a fight unhurt), Feet on the Floor (win a fight without rolling or dashing), Bottom of the Stairs (four nodes in one night), Thirsty Work (50 kills, lifetime), Last One Standing (beat any boss) |
| 2 A proper round | 20 | Table Stakes (natural 20 on an event check), Hex and Done (fell an Elite with a spell), Wet Boots (reach Act 2), Not a Scratch (clear an Elite room unhurt), By a Whisker (leave a fight at 15% health or less), Heavy Purse (carry 250 gold), Seasoned (level 7), Storyteller (finish 3 different Tales) |
| 3 Top shelf | 40 | Down to the Vault (reach Act 3), Last Orders (win a night), Witching Hour (win as the Hedge Witch), House Rules (beat a boss unhurt), Bought the Round (buy out a merchant) |
| 4 Under the counter (hidden) | 75 | Called Every Bluff (beat all six bosses), Travelling Light (win with two relics or fewer), Full House (win three nights) |

Considered and dropped because nothing in the game reports them reliably yet: natural 20 on a merchant haggle or a treasure lock (those rolls do not pass a shared hook), feats for consumable use, and "no damage for a whole act" (hazard damage applied by the room bypasses the damage hook, see Edge Cases).

## Formulas

**Reward of a feat**: `E_feat = embers` when the feat sets it, else `tier_embers[tier]` = 10, 20, 40, 75.

**Total payout**: `E_slate = 6 x 10 + 8 x 20 + 5 x 40 + 3 x 75 = 60 + 160 + 200 + 225 = 645`.

**Rationale against the Ember economy** (`meta-progression.md`, Formulas and Sink and faucet balance):

- Exhaustible sinks total 3,120 Embers (forge and weapons 1,620, Blessing 300, renovations 1,200). The slate is 645, **20.7%** of that, inside the 15% to 25% budget the data test enforces. It is about 2.7 reference victories (241 each) spread over the whole game.
- The price rule says a forge item costs 0.6 to 1.0 runs at its stage. Tier prices sit **below** that: tier 1 (10) is 0.6 of a first-night run (16); tier 2 (20) is 0.8 of an Act 1 boss run (25); tier 3 (40) is 0.5 of an Act 2 boss run (81); tier 4 (75) is 0.3 of a victory (241). A feat is a tip, never a substitute for a run.
- Pacing: a median player claims about 4 tier 1 lines in nights 1 to 3 (+40 on a cumulative 66, so Belt Pouch and Mail Shirt I land a night sooner), most of tier 2 by night 8 (+160 on 449), tier 3 around the first win and tier 4 after it. Core forge completion moves from about night 15 to about night 13, still inside the 12 to 18 target. The post-forge surplus noted as an open sink question grows by at most 645.
- The Forge is not trivialised: 645 buys 40% of the core set and no single claim buys an item priced above 75.

**Motes on a claim**: `n = clamp(ceil(E_feat / motes_per_embers), motes_min, motes_max)` = 5, 5, 8, 12 for the four tiers.

## Edge Cases

- **Several feats at once** (a clean first fight completes three): each gets its own notice; the toast queue stacks them.
- **Quit mid-run.** Completed ids are also kept in the run save (`run_stats.feats_done`) and merged into the profile on the next event, so a restored run loses nothing. Lifetime counters are added at run end only.
- **Room re-entered after a quit.** The node's counters are saved with the run and are not reset, so quitting to dodge a hit does not clean the apron.
- **Abandoned run.** Feats already done stay done; `run_ended` still fires with outcome `abandon`, so kills count.
- **Ember cap.** A claim at the cap still marks the line paid; the overflow is lost, as with any Ember income.
- **A feat removed from data** is ignored (its id may stay in old saves). A feat added later starts open.
- **Old saves** without a feats block load an empty record; a mistyped block is repaired in place.
- **Hits** are counted when damage reaches health. A hit soaked by Ward does not count; damage applied directly by a room hazard intent does not pass the hook and is not counted (known gap, generous to the player).
- **Spell kills** are detected when a spell's hit leaves its target dead; a kill by a burn that ticks later does not count.
- **Event that turns into a fight**: the event's `node_completed` (with its check rolls) is judged before the fight replaces it; the fight is then judged as a room.
- **No feats data loaded** (tests, stripped builds): every hook is a no-op.

## Dependencies

- **Reads**: `RunData` (context, `node_state`, `run_stats`), `GameDb.balance("feats")`, `GameDb.spell`.
- **Writes**: `ProfileData.feats`, `ProfileData.embers` (through `add_embers`, on claim only), `RunData.node_state.feat_facts`, `RunData.run_stats.feats_done`, the run result key `feats_completed`.
- **Hooks** (one line each): `RunFlow.notify`, `complete_node`, `on_boss_killed`, `_end_run`; `EventRunner.resolve`; `CombatRoom._spawn_player`.
- **Tavern**: Mara's talk menu, `_open_panel("feats")`, `_refresh` (her slate mark); `ui.json` key hint context `feats`.
- **Presentation**: `Bus.toast_requested`, `TavernPanel`, UI kit, existing cues (`event_stamp_pass`, `xp_mote`, `coins`, `ui_denied`).
- **Not depended on**: the results page and the Ledger; the results page may read `feats_completed`.

## Tuning Knobs

| Knob (`balance.feats`) | Value | Effect |
| --- | --- | --- |
| `tier_embers` | 10, 20, 40, 75 | Reward per tier; keep the total between 15% and 25% of exhaustible sinks |
| `list[].embers` | unset | Per-feat override of the tier price |
| `list[].params` thresholds | 4 nodes, 50 kills, 15% health, 250 gold, level 7, 3 Tales, 2 relics, 3 wins | Difficulty of each line |
| `list[].hidden` | tier 4 only | Which lines keep their secret |
| `ui.strike_s`, `ui.stamp_s`, `ui.stamp_scale`, `ui.stamp_turn_deg` | 0.22, 0.16, 1.8, -8 | The strike and the stamp |
| `ui.motes_per_embers`, `motes_min`, `motes_max`, `mote_gap_s`, `mote_fly_s`, `mote_arc_px` | 5, 5, 12, 0.06, 0.5, 26 | The Embers' flight |
| `ui.count_s` | 0.3 | Counter roll under Reduce motion |
| `ui.row_stagger_s` | 0.03 | Lines chalking in on open |
| `ui.mark_bob_px`, `ui.mark_bob_hz` | 1.5, 0.9 | Mara's slate mark |
| `ui.sfx_*` | existing cue ids | Sounds of the claim |
| `text.*` | | Every player-facing string |

## Acceptance Criteria

1. A feat completes only when its event fires and every condition holds; a missing fact fails the condition.
2. A completed feat is reported once and never again.
3. Counted feats sum across nights; distinct feats need each listed value once and ignore values outside the list.
4. A claim pays the feat's Embers exactly once, and only for a done feat.
5. Hidden feats show the hidden title and hint until done.
6. The feats record survives a save round trip and a new story; a full wipe clears it; an old save loads it empty.
7. A room is judged once per node, whether the room or the node completion reports it.
8. The run result lists the night's feats with title and Embers.
9. The shipped slate has 18 to 24 well-formed feats that read only known facts.
10. The total payout is 645 Embers, between 15% and 25% of the 3,120 Embers of exhaustible sinks.
11. Mara's tab works with keyboard, gamepad and pointer, shows its own key hints, and fits at 150% text size (evidence: `production/qa/evidence/polish-b/p5-run-end/feats-*.png`).
