# Combat readability and dice tray: art round 3 (lane combat)

## Overview

Round 3 applies the round 2 critic fixes (`production/qa/evidence/scorecard/critics/combat-round2.md`)
for the combat lane: figure rims and contrast, tell glyphs and marks, camera framing, the key hint
strip, the Luck reroll ring, the tray at 150 % and the act floor edges and candle pools. Evidence:
`production/qa/evidence/scorecard/round3/combat/`.

## Detailed Rules

1. **Rims (4.6 rule 3).** Act enemies take the act rim (Bone N7, T6, V6) on the top edge and the
   outer sides of the upper figure; elites take Gold F5 pulsing at 1 Hz between 0.55 and 1; bosses
   take a 2 px rim on head and shoulders (shader only, no boss code). Elites show their health bar
   at all times, with the crest pip on it.
2. **Tells.** Every class glyph fits one 12 px box ("!", reticle, drop and charge chevrons). A
   ranged enemy has one reticle, over its head. Tell marks ignore scene lights, so a charge's
   chevrons stay Ember red F3 with a Flame F4 pulse and never turn gold under a candle.
3. **Drop.** The fall line starts at the throw's apex; the ground ring lies flat (far half only)
   with inward ticks. Resting spike plates are Ink bars with F3 teeth, not loose dashes.
4. **Lighting.** Act 2 and 3 floor edges are capped at T5/T4 and V5/V4. Candle pools are the
   stepped three-band disc everywhere: the decor layer (bottle racks, casks) draws under the pools,
   figure halos draw under them, the hero pool fades out where it meets a candle pool, and the soft
   lights skip the backdrop. Act 3 pools are raised to 0.75. Character light 0.7 (0.65 Act 3),
   figure halo 0.9.
5. **Camera.** The focus leans half way from the hero to the nearest framed threat; a framed boss
   keeps 32 px of screen margin; the hero's entry cell keeps 48 px from enemy spawn markers.
6. **Hint strip.** One row in fights; hints that do not fit drop Pause, Map, Use, Drop, Heavy in
   that order. Pad glyphs and the Luck glyph scale 2x from 150 % text. The strip sits on a Soot
   plate at 85 %.
7. **Tray.** The plate is the kit oak 9-slice; the die keeps its 1x pixel size at any HUD scale
   (only words grow); at a crowded HUD the wave counter stays top centre on the second row, nudged
   only as far as it must. The Luck ring is a whole-pixel Straw over Ink ring inside the plate with
   three horseshoe pips, static at full value under Reduce motion. Tumble frames turn the facet
   tones and hide the numeral. The natural 1 crack runs beside the stem; a Loaded Die 2 keeps a
   clear numeral and an oak "1-2" tag. The reroll hint uses the HUD's horseshoe icon. The room
   banner holds 0.9 s.

## Formulas

- Elite rim strength: `0.55 + 0.45 * (0.5 + 0.5 * sin(2 * PI * t))`.
- Focus: `mid = lerp(follow, nearest - (0, h / 2), nearest_bias)`, then
  `lerp(mid, box_centre, frame_bias * (1 - nearest_bias))`.
- Die px: `k = max(round(g / hud_scale), 1)`, local px per art px `k / g`.
- Wave counter x: `clamp(w / 2, mana_end + half, relic_start - half)`, none if the gap < `2 half`.

## Edge Cases

- A boss pinned against the room wall cannot get the 32 px margin (the camera stops at the room
  limit); the hero still draws over the boss.
- Reduce motion: no drips (fixed a crash in lighting setup), static Luck ring, no marching dashes.

## Tuning Knobs

`rooms.json camera.nearest_bias, boss_margin_px, entry_clear_px`; `lighting.plane.edges`,
`pool.act_scale`, `backdrop.unlit`, `characters.light_energy`, `halo.alpha`; `d20.json
tray.view.ring_px, inset_px, loaded_tag`; `ui.json key_hints.band_colour`, scene `band_alpha`,
`drop_first`; `hud.banner_s`.

## Acceptance Criteria

- `tests/unit/art_round3/combat_art_round3_test.gd` passes (23 cases).
- Evidence set recaptured with close crops and `tell_rhythm_strip.png` (grunt: Candle flash,
  F3 1 px rim, F4 2 px imminent rim, release).
