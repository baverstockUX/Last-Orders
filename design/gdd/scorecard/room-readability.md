# Room readability (scorecard lane room-readability)

## Overview

Combat rooms were very dark (Act 1 back wall luma about 0.06), figures were small in large
rooms, and both assessment bot deaths came from a moth and an archer it never read. This pass
lifts the room, sets figures a value step above it, brings the camera closer while keeping
threats in frame, and gives every non-boss tell a rim, a shape and (for the archer and the moth)
a mark showing where the attack goes, for the whole telegraph.

## Detailed Rules

1. **Lift.** The far and mid backdrop layers are multiplied by `far_gain` and `mid_gain` per act,
   and the room tint (ambience modulate) is moved towards white by `gloom_lift` per act.
2. **Figures.** One DirectionalLight2D in add mode lights only canvas items carrying the
   character light mask bit (the hero and every enemy, marked recursively when they enter the
   room). Behind each figure except bosses a stepped Ink halo sits on the wall (over candle
   pools, under tiles), so the lit figure has its own patch of shadow.
3. **Camera.** Fight and elite rooms rest at `zoom` (1.5). Threats within `fit_range_px` of
   the hero, or within `tell_fit_range_px` while telegraphing, are framed: the focus leans
   `frame_bias` towards them and the zoom drops (never below `zoom_min`) until they fit with
   `fit_margin_px` to spare. Zooming out starts at once; zooming in waits `zoom_in_hold_s`.
   Resting zooms are crisp: the largest k / stretch (k whole) not above the wanted zoom. Boss
   rooms rest at `boss_zoom` (1). Staged pushes multiply the framing zoom. Reduce motion holds
   the zoom at `reduced_motion_zoom` and never moves it.
4. **Tells (non-boss).** Threat type comes from the attack kind: melee (melee, hook, emerge,
   charge, line_dash, blink, cone), ranged (projectile, shockwave), area (anything else). Each
   type has a palette colour and a shape over the head: "!" melee in Ember red, a reticle ranged
   in Flame, two down chevrons area in Spark. The sprite wears an outer rim in that colour from
   tell start to release or cancel (TellRim): `rim_px` while winding up, `imminent_rim_px` in
   the last part, pulsing to Candle at `pulse_hz` (steady under Reduce flashing). Procedural art
   without a texture edge gets a partial body tint instead.
5. **Marks.** A projectile attack with `aim_line` draws a dashed line (Ink under-stroke) from
   the muzzle, clipped at the first solid tile, and a reticle closing on its mark. A non-boss
   lob draws a dotted fall line and a ground ring under the target for the whole tell (the
   release lands it there). Dashes march unless Reduce motion.
6. **Edge marks.** Every live enemy off screen shows a small pip at the screen edge; while it
   telegraphs, a larger arrow in its tell colour with its threat shape. Arrows account for zoom.

## Formulas

- Lifted tint: `tint' = lerp(tint, white, gloom_lift[act])`, alpha 1.
- Fit zoom: `z = clamp(min(W / 2 / (hx + m), H / 2 / (hy + m)), zoom_min, rest)`, where hx, hy
  are the largest distances from the focus to the framed box edges and m is `fit_margin_px`.
- Crisp zoom: `floor(z * s) / s` for stretch s (screen px per view px), never below `zoom_min`.
- Imminent part of a tell of length T: `clamp(max(T * imminent_share, imminent_min_s), 0, T)`.
- Halo scale for a body w x h and radius r: `sy = max(0.625 h / r, 1)`,
  `sx = clamp(max(0.625 w / r, 1), sy / 1.5, 1.5 sy)`, both snapped to 0.25.

## Edge Cases

- A longer tell (Gentle Nights `telegraph_mult`): the rim begins with the length the brain hands
  over and ends on release, so it covers the whole real wind-up; a late release stays imminent.
- Interrupted tell or death mid-tell: `end()` clears the rim at once.
- Hit-stop: rim time does not advance (world clock).
- A threat beyond the tell fit range: edge arrow only, the camera does not chase it.
- Stretch scale unknown (outside a tree) or crisp off: the wanted zoom is used as is.
- `--readability-legacy` (debug) reads every lift, the camera zoom and the tell style as neutral,
  for before and after evidence on one build.

## Tuning Knobs

`data/balance/rooms.json`: `camera.zoom`, `zoom_min`, `boss_zoom`, `crisp`, `zoom_in_speed`,
`zoom_out_speed`, `zoom_in_hold_s`, `fit_range_px`, `tell_fit_range_px`, `fit_margin_px`,
`frame_bias`, `reduced_motion_zoom`; `lighting.backdrop.far_gain`, `mid_gain`, `gloom_lift` (per
act); `lighting.characters.light_energy` (per act), `light_colour`, `boss_scale`, `light_layer`,
`halo` (`colour`, `alpha`, `radius_px`, `bands`, `band_alpha`); `lighting.hero.alpha` lowered to
0.14. `data/balance/enemies.json` `tells`: `enabled`, `colours`, `rim_px`, `imminent_rim_px`,
`imminent_share`, `imminent_min_s`, `pulse_hz`, `aim_line_px`, `aim_dash_px`, `aim_dash_speed`,
`reticle_px`, `drop_ring_px`.

## Acceptance Criteria

- Act 1 back wall mean luma 0.14 to 0.20 in fight rooms (measured 0.146 to 0.170), the play
  plane brighter than the wall, figure ratios not lower than before.
- Every non-boss wind-up shows its rim and shape for its whole telegraph; tests cover the rim
  state machine, threat types, Reduce flashing and an assisted (x1.5) tell.
- The archer shows an aim line and reticle and the moth a drop marker mid-tell (evidence shots).
- Fight rooms rest at a crisp zoom of about 1.5 and pull back to frame nearby and telling
  threats; boss rooms rest at zoom 1; Reduce motion holds the zoom still.
- Off-screen telling enemies show an edge arrow in their tell colour and shape.
