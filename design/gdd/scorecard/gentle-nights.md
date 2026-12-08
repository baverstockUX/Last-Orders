# Gentle Nights (lane gentle-nights)

> Status: built (scorecard push, 2026-12-07). Code: `src/gameplay/assist/`,
> `src/ui/accessibility/gentle_offer_card.gd`, Assist tab in
> `src/ui/menus/settings_*`. Data: `data/balance/assist.json`, defaults in
> `data/balance/settings.json`. Tests: `tests/unit/assist/`.

## Overview

Optional help for players who want an easier night, in the spirit of Hades'
God Mode. Five settings on a new **Assist** tab of Settings (reachable from the
title and the pause menu) and a master **Gentle Nights** switch that applies a
preset. Nothing is locked behind skill: a Gentle Night counts in full for
hands won, the Final Hand and the ending, the Hedge Witch, the Ledger, Embers
and feats. After three early deaths in a row, Mara offers it once.

## Detailed Rules

1. **Options** (settings keys, read live so a change from the pause menu
   applies on the next hit or tell):
   - `assist_damage_pct` Damage taken: 100 / 80 / 60 / 40%.
   - `assist_tell_pct` Longer enemy tells: Normal / +25% / +50%. Never shorter.
   - `assist_luck` Extra starting Luck: None / +1 / +2 (from the next night).
   - `assist_steadying` Steadying: each death while on banks a fall; each fall
     is 2% damage resistance for later nights, capped at 20%. The Assist tab
     shows the banked amount on a "Reset (now N%)" button in the value column under Steadying.
   - `assist_gentle` Gentle Nights: on sets the preset (60%, +25%, +1, Steadying
     on); off returns every option to neutral. Changing one option keeps the
     switch showing whether any help is on.
2. **Slower fights is not offered.** The player's movement integrates the real
   physics delta while hit-stop and staged moments scale only the combat
   clocks, so a combat time scale would slow enemies and timers but not the
   player's running and jumping. `Assist.time_scale()` returns 1.0.
3. **Nothing locked.** RunFlow, hands, Embers, Ledger, unlocks and feats never
   read the assist. A night with any help on at any moment is marked
   `run_flags.gentle_night` (never unmarked) and `result.gentle_night`; feats
   earned on it are listed in `profile.feats.gentle` and pay as normal. The
   night-ends page shows "Gentle Night: Counted in full" through
   `ResultsExtras`.
4. **Offer.** `GentleOffer` state machine (table in `gentle_offer.gd`): a death
   in act 1 with no help on adds to `death_streak`; a later death, a win or a
   night with help resets it; abandon leaves it. At 3 with no help on, the
   card shows once on the next tavern visit, after tips and fades. "Gentle
   Nights, please" applies the preset; "Not now" (or cancel) is remembered and
   it never shows again.
5. **Hooks** (one marked line each): player hurt path
   (`player_body._on_hurt`, after DR and saves, before Ward), enemy tell start
   (`enemy_brain._try_begin`), `run_flow.start_run`, the run-end result hook,
   `FeatService.evaluate`, `ResultsExtras._lane_lines`, `TipOverlay` on the
   tavern, and the profile field.

## Formulas

- Damage taken: `max(1, round(D x pct / 100 x (1 - S)))` for `D > 0`, where D
  is damage after reduction and saves, S the Steadying resistance.
- Steadying: `S = min(falls x per_fall_pct, cap_pct) / 100` while on, else 0.
- Tell: `tell = max(floor, authored x tell_mult) x max(1, tell_pct / 100)`.
- Luck at start: `min(luck + assist_luck, luck_max)` (never lowers a higher value).

## Edge Cases

- A value not in the options list (hand-edited save) counts as neutral.
- Old profiles without `assist` load `{}`; new settings keys take defaults.
- `ProfileData.reset` (new story) clears the record like settings.
- Help switched off mid-night leaves the night marked: the mark stays honest.
- Help never makes a hit deal 0: 1 damage stays 1.
- Cancel on the Assist tab restores values without re-applying the preset.

## Tuning Knobs

`data/balance/assist.json`: `options` lists, `preset`, `steadying.per_fall_pct`
and `cap_pct`, `offer.deaths_in_a_row`, `max_act`, `delay_s`, card width, all
words under `text`.

## Acceptance Criteria

- 43 unit tests in `tests/unit/assist/` pass (formulas, master switch, offer
  machine, feats noted not blocked, RunFlow luck and a gentle win counting
  hands and Embers, results line, old-save load).
- Assist tab readable at 100% and 150% text with no overflow; keyboard, pad and
  touch reach every row (evidence in `production/qa/evidence/scorecard/gentle-nights/`).
- Offer card readable at 100% and 150%.

## Comfort settings audit (2026-12-07)

Every existing setting has a live consumer: tips (TipOverlay, KeyHintBar),
show_all_rolls and roll_speed (HUD, roll panel), damage_numbers (player),
pause_on_focus_loss (pause menu), display_mode and pixel_perfect (applier),
screen_shake_pct and hit_stop (HitFeedback, RoomFeedbackBus, moments),
text_scale_pct, ui_scale_pct, colourblind_palette, reduce_flashing,
reduce_motion (HUD, roll panel, title, tavern, cards), volumes (AudioDirector),
controller_rumble and pad_prompts (PadRouter), touch size, opacity and mirror
(TouchControls). One gap: Damage numbers toggled from the pause menu applies
from the next room, not the current one (`player_body._on_settings_changed`
does not re-read it).
