# Combat art, round 6

## Overview

Round 6 fixes the five combat elements the round 5 critic scored under 8, plus the evidence problems and carried notes. Changes: enemy swing smears carry the Ember red rim, the imminent rim pulses in even beats, the archer rim traces the outer silhouette only, candle light warms the cask hall floor instead of turning it pink, and the hero no longer clips to white. The moth's landing ring is a flat floor ellipse. Its heart is a round dot. Charge chevrons sit at shin height. The shared sweep bar has ticks. The d20 keeps its shape while tumbling, Luck pips are horseshoes, and the crit glint is a visible star. Boss behaviour, boss art, icons and panel screens are untouched.

## Detailed Rules

- **Swing smears.** `EnemySmear` finds the pale swing crescents in non-boss attack frames that have no Ink outline. Each crescent is restyled with a 1 px Ember red F3 rim, a Straw W6 core and Ink outside, and its trailing half is notched. Every restyled pixel carries alpha 254/255. The enemy shader reads that mark and keeps the act rim and every light off the smear. It multiplies the smear by `smear_gain`, the inverse of the room tint, which `EnemyVisual` reads from the Gloom CanvasModulate. In play, the smear samples F3 and Straw exactly.
- **Imminent rhythm.** The imminent span is an odd number of whole beats, and a beat is 0.5 / `pulse_hz`. With `pulse_hz` 7.5, a beat lasts 4 frames at 60 fps. Beats are counted from the start of the imminent span, light first. `release_lag_s` (0.0333) adds the two frames before the release shows, so the run ends on a full light beat: F4 x4, F3 x4, F4 x4.
- **Archer rim.** A clear pixel that has art within `tell_hole_px` (40) texels on all four sides is treated as a hole and gets no tell rim. The bow's openings stay dark.
- **Cask hall light.** The floor uses `floor_warm.gdshader`. Point lights push a floor pixel towards Hearthlight H4 in 3 bands and keep its luma. Pixels brighter than `max_luma` are left alone, so moss drips are untouched. Pool discs are not lit.
- **Hero.** The hero is drawn unshaded at the room tint times `hero_gain` (3.3). No channel goes over Candle N8. The top rim is Straw.
- **Moth.** The landing ring is a flat ellipse 5 px tall in unshaded F3 with an Ink edge. A pair of upright ticks on each side closes in over the tell. Rise dots are 2 px F3 on Ink, 8 px apart along the arc. The heart on the wind-up frame is a filled round F3 dot with one Flame highlight, not a cross.
- **Charge and sweep.** Chevrons sit on the floor under the charger, 12 px tall. The shared line telegraph is a steady F3 bar with an Ink edge and ticks every 16 px. It thickens from 2 to 3 px when the tell is 70 percent done.
- **Banner.** When any foe starts a tell, the wave banner fades.
- **Dice tray.** Tumble frames never flip vertically, so the d20 keeps its hexagon. Luck pips are 7 px horseshoes. The Reroll hint uses a 16 px horseshoe. The crit glint is a four-point Candle star with a Gold halo. The Luck ring clears the die by 3 px.
- **Carried notes.** The hint strip plate is opaque with Candle labels. The closed gate block extends 8 px inward. The readability probe measures a figure that is at least half on screen.

## Formulas

- beat = 0.5 / pulse_hz. Imminent span = the largest odd whole number of beats that fits within the shown length (length_s + release_lag_s).
- pulse_on = floor((t - (seen - span)) / beat) is even.
- Floor light: target = warm * luma(plain) / luma(warm). lit = mix(base, target, mix * round(a * steps) / steps).
- smear_gain = 1 / max(tint channel, 0.05) per channel.
- Ring tick x = round(r * lerp(0.85, 0.35, k)).

## Edge Cases

- Boss frames are never restyled.
- A frame without a qualifying pale part is returned unchanged.
- Under `readability_legacy`, the floor warm light and the hero cap are both off.
- With reduce flashing on, there is no pulse.
- The crit glint shows for 0.1 s every 1.6 s, so a capture has to be timed to catch it.

## Tuning Knobs

- `enemies.json` tells: `pulse_hz`, `release_lag_s`.
- `rooms.json` plane.floor_warm: `enabled`, `colour`, `mix`, `steps`, `max_luma`.
- `rooms.json` characters: `hero_cap`, `hero_cap_colour`, `hero_rim_colour`, `hero_gain`.
- `enemy_fx.gdshader`: `tell_hole_px`.
- `ui.json` hint placement: `alpha`, `band_alpha`, `label_colour`.

## Acceptance Criteria

- `grunt_release_close`: the crescent's rim samples #B3322F and its core samples #F2CF8C.
- `tell_rhythm_frames/frames.jsonl`: the imminent frames run F4 x4, F3 x4, F4 x4.
- `moth_tell_close`: the ring is no more than 6 px tall, in F3, with ticks.
- `moth_tell_moth_close`: the heart is a round dot.
- `act3_boss_after_intro`: the sweep bar samples #B3322F and has ticks.
- `act3_boss.json`: one enemy is on screen.
- `tray_natural_one`: shows the cracked 1 with GLANCE.
- `tray_crit_glint_close`: the star is visible.
- Tests in `tests/unit/art_round6` pass (29 tests).
