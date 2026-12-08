# Dice Tray and Glancing Blows (scorecard lane `dice-tray`)

> Implements: d20-resolution.md R4, R5, R8, R14; combat.md R5; hud-and-menus.md rule 3.
> Scorecard rows: "Randomness as a problem, not a verdict" and "Game feel".

> **Status 2026-12-08: tray off.** The owner found the always-visible die on the battle HUD unnecessary, so `balance.d20.tray.enabled` is `false`: attacks roll on the swing (rule 7), the HUD shows no tray and the "Reroll die" key hint and How to Play row are gone. Glancing blows (rule 1), roll popups and the check, save and Fortune roll animations are unchanged. Luck still rerolls failed checks and saves. To bring the tray back, set `enabled` to `true` and restore the `push_luck` rows in `ui.json` `key_hints.combat` and `how_to_play.json`.

## Overview

Every swing still rolls a d20, but the die is cast before you swing. The next attack die waits face up in a tray under the level badge, so the player decides what to spend it on: a light jab, a heavy, a damaging spell, or a swing at the air to burn it. A natural 1 no longer takes the exchange away: it lands as a glancing blow. Luck can be pushed in a fight to reroll the waiting die.

## Detailed Rules

1. **Fumble mode** (`balance.d20.fumble_mode`). `glance` (shipped): a natural 1 (or 1 to 2 with the Loaded Die) is a glancing blow: reduced damage, no knockback, a share of the hit's poise, a shorter hit-stop, so the foe still flinches by its poise rules. `stagger`: the old fumble (half damage, no knockback, no poise, no hit-stop or shake; the foe never flinches). A data file without the key keeps `stagger`. In both modes the roll stays a fumble: the HUD popup, the Ledger, and every `on_fumble` relic and perk hook fire as before.
2. **The tray** (`balance.d20.tray`). With `enabled`, the next attack die is drawn from the run's `attack` stream ahead of time and shown. Every `D20.roll_attack` takes the front die as its first die: light and heavy swings, Firebolt and Frost Nova. One roll per swing or cast covers every target it hits (multi-hit moves and Nova included). A swing that hits nothing still spends the die (R4), which is how a die is burnt.
3. **At use time** the crit range, advantage or disadvantage (a second die drawn then; the tray shows the natural of the first), fumble pity, the Loaded Die and the Weighted Die (a fresh reroll that stands, never from the tray) all apply.
4. **Pity at fill time.** A die drawn right after a fumble face is redrawn, so the tray never shows a 1 that pity would take away. Pity at use time stays authoritative (it can still spare a shown 1 after an advantage or relic reroll kept a 1).
5. **Push your luck** (action `push_luck`: R, left trigger, touch LUCK). Spends `luck_cost` (1) Luck to redraw the front die. Allowed any time in a fight, whatever the die shows; no pause. Pity applies to the new die. A press with too little Luck plays the fizzle.
6. **Saves.** The queue lives in `RunData.pity["tray"]`, saved with the run; a reload never rerolls it. An old save without it fills a fresh tray.
7. **Off switch.** `enabled: false` rolls on the swing exactly as before (golden sequence test). The tray is never created in the tavern or without a run seed.
8. **HUD.** A 32 px kit d20 with a 2x numeral; a word under it: "Next", "CRIT" (gold, eight rays), "GLANCE" (cracked Pewter die, one pixel low). With two dice the second is a 24 px die beside it. A new die spins in and drops 6 px (0.3 s); a Luck reroll adds a Candle ring with sparks (0.45 s). Reduce motion: no spin, drop or sparks, the ring stays still and fades. Reduce flashing: no flash frame, a soft Bone ring. The reroll key or pad glyph and a horseshoe show while Luck covers a reroll.
9. **First-time tip** `tray_extreme` (trigger `tray:extreme`) the first time a 1 or a 20 waits in the tray.

## Formulas

- Long-run attack rates are unchanged: fumble `f = 1/21` (pity), natural 20 `(1 - f)/20 + f/19` (about 0.0501). Without advantage the tray yields the very same naturals in the same order as rolling on the swing.
- Glance damage factor `R = glance.damage_mult` (0.5), or 1.0 with `fumble_full_damage` (Graceful Recovery, Steady Grip). Knockback `k_R = glance.knock_mult` (0). Poise `points = B x heavy x glance.poise_mult` (0.5). Hit-stop `move stop x glance.hit_stop_mult` (0.5); shake `x glance.shake_mult` (0).

## Edge Cases

- Loaded Die held: 2s show as GLANCE and pity covers them. Crit range widened: the tray marks a 19 CRIT.
- Advantage: the shown die is the first die; the kept die may differ.
- Weighted Die rerolls a fumble from fresh dice; the tray's next die is untouched.
- Snake Eyes Charm bursts on any fumble roll, including a burnt one.
- Tray inactive (tavern, no seed, data off): the HUD hides it and rolls happen on the swing.
- Crowded HUD (HUD 150% with touch): the tray steps below the wave line.

## Tuning Knobs

`fumble_mode`; `glance.{damage_mult, knock_mult, poise_mult, hit_stop_mult, shake_mult, text}`; `tray.{enabled, dice (1 or 2), max_dice, luck_cost}`; `tray.view.{die_px, numeral_px, next_die_px, gap_px, top_gap_px, tumble_s, tumble_turns, drop_px, luck_s, ring_px, glint_s}` and its words, all in `data/balance/d20.json`.

## Acceptance Criteria

1. With the tray off, 40 seeded attack rolls match the pre-tray golden sequence (`dice_tray_test.gd`).
2. Over 100,000 tray rolls: no fumble follows a fumble; fumble rate 1/21 and natural 20 rate within 0.2%.
3. The die shown is the die used (first die) on every roll.
4. A Luck reroll spends exactly `luck_cost`, redraws the front die, and is refused at 0 Luck.
5. A reloaded run shows the same tray.
6. A glance deals 0.5x, no knockback, half poise; the old mode is unchanged (`fumble_rules_test.gd`).
7. Screenshots in `production/qa/evidence/scorecard/dice-tray/`: plain, 20, 1, Luck reroll frame, reduced motion and flashing, two dice, colour-blind with 150% text and pad glyphs, HUD 150%.
