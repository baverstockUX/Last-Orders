# Combat readability and dice tray: art round 4 (lane combat)

## Overview

Round 4 answers every item under 8 in
`production/qa/evidence/scorecard/critics/combat-round3.md`: camera framing,
boss rims, figure contrast and the probe that measures it, Act 2 and 3 floor
edges, the moth drop, the edge plate, the crowded HUD, tell flash timing,
chevrons, glyph stacking, the d20 numerals and the cask-hall candle. Evidence
is in `production/qa/evidence/scorecard/round4/combat/`.

## Detailed Rules

- **Camera framing.** Outside a staged push, the camera keeps the hero's box
  (24 x 48 px, feet at the origin) at least `camera.hero_margin_px` (24) from
  every screen edge (`CameraFraming.keep_in_view`). If the hero cannot fit,
  the camera centres on them. A staged push (boss intro, kill focus) frames its
  own point and is not clamped. Spawns stay 48 px from the hero, and the hero
  draws in front of enemies.
- **Boss rims.** Bosses take a 2 px act-colour rim (M6, T6, V6 from
  `EnemyVisual.boss_rim_for`) through the shared enemy shader, plus an Ink
  outline. The top rim follows the depth below open air and steps one pixel
  in when the edge pixel is Ink. Side rims stop at 40% of the body height
  (60% for ordinary foes). Rims only land on the art's opaque pixels, so tell
  outlines never pick up a rim. Bosses now get the dark halo too, and the
  character light is scaled by 0.8 in boss rooms. No boss behaviour or boss
  art was changed.
- **Figure contrast probe.** The surround ring is now the band above the
  figure plus the two side bands. It leaves out the band under the feet (the
  lit floor) and every solid cell. The figure's value comes from its opaque
  texels only (`ReadabilityCapture.drawn_points`). The old ring counted the
  lit floor edge as the surround, which made figures look weaker than they
  are.
- **Floor edges.** Acts listed in `plane.edge_shown` draw their solid top
  edge and plank lip unshaded, at exactly the listed colours, with no light
  and no room tint. Act 2 tops out at T5 and Act 3 at V5.
- **Moth drop.** The arc rises from the moth in Blood F2 dots on Ink, then
  falls. The landing ring draws on a layer at the moth's absolute z, under the
  hero.
- **Edge plate.** It steps inward until it clears any half-visible enemy body.
  Its triangle is larger: Ink at side 9, colour at side 7.
- **HUD at 150%.** When the HUD is crowded, the wave counter moves to the top
  row between health and the charms, clear of the mana number. The wave banner
  is raised 40 px and scaled to 0.8, so it stays above the figures.
- **Tell flash.** Leading frames painted at least 90% Candle (outline
  excluded) are skipped, so the shader's flash is the only flash: exactly
  2 frames (33 ms at 60 fps). Imminent then pulses F3 and F4 at 2 px.
- **Glyphs.** A charge shows only its ground chevron trail, with no head
  "<<". A boss shows one class glyph over its head, with no star and no
  closing ring. The glyph sits at least 13 px above the body, so it never
  stacks on the health bar.
- **d20 numerals.** A two-digit numeral on a small die drops 1 px and gets a
  1 px edge in the face colour, so 20 reads clear of the centre face. The
  crack on a 1 runs beside the stem and then across the foot.
- **Cask-hall candle.** A candle standing on the floor uses a pool at 0.45 of
  the radius, lifted 0.8 of its radius, so it shows as a small whole disc
  rather than a cone across the hero.

## Formulas

- Clamp per axis: half = view / (2 * zoom) - margin. The focus is clamped to
  [hero.end - half, hero.position + half]. If hero.size > 2 * half, the focus
  is the hero's centre.
- Floor pool radius = round(pool_radius_px * floor_scale) = round(64 * 0.45)
  = 29 px. The centre rises by radius * floor_scale * floor_lift.
- Contrast ratio = (L_bright + 0.05) / (L_ring + 0.05). L_bright is the q0.9
  luma of the figure's opaque texels. L_ring is the median of the
  above-and-sides ring, without solid cells.

## Edge Cases

- During a staged push the hero may sit near an edge on purpose.
- `act3_boss` at 5.2 s: boss behaviour pins the Champion against the room's
  left wall, partly off screen, so the probe counts 0 foes. The clean boss
  shot is `act3_boss_after_intro`.
- `fight_mixed_charge` catches the hero mid i-frame blink (ratio 1.49). It is
  there to show the single chevron set and the edge plate. `fight_mixed`
  (3.6 s) is the contrast shot.

## Dependencies

- Builds on the round 3 note: `combat-art-round3.md`.
- Uses the room lighting, the camera, the enemy visuals and telegraphs, the
  HUD and dice tray, and the readability capture tools.
- Bosses: these changes are visual only and come through the shared enemy
  visual code. Boss behaviour is unchanged.

## Tuning Knobs

- `data/balance/rooms.json`:
  - `camera.hero_margin_px`
  - `lighting.plane.gain_by_act` and `lighting.plane.edge_shown`
  - `lighting.pool.floor_scale` and `lighting.pool.floor_lift`
  - `lighting.characters.boss_scale`
- `data/balance/ui.json`: `banner_raise_px`, `banner_s`.
- Shader uniforms: `rim_side_y`, `rim_top_y`. Constants: SIDE_SHARE and
  BOSS_SIDE_SHARE in `enemy_visual.gd`.

## Acceptance Criteria

- `tests/unit/art_round4/` passes 16 of 16.
- With the fixed probe, every room shot has a hero ratio of 3.0 or more
  (except the documented blink frame), and every enemy ratio is 4.1 or more.
- `tell_rhythm_strip.png` (fixed 60 fps) shows exactly 2 flash frames and the
  F3/F4 imminent pulse.
- In the close crops: one chevron set on a charge, one glyph over each head,
  the moth ring under the hero's boots, the plate clear of the half-visible
  archer, and 20 and the crack clear of the face.
