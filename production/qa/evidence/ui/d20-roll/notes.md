# The d20 rolls again (2026-12-07)

Christian: Ysolde's D20 "just bounces it no longer rolls".

Cause: polish round 3 (PR 25) rebuilt FortuneDie on the kit's D20Glyph and
dropped the old free rotation so the die stayed on the pixel grid
(art bible 8.1). D20Glyph also undoes any rotation a parent sets, so the
throw kept its hops and face flicker but never turned.

Fix: `D20Glyph.spin` turns the die in game pixels. The body (Scale2x twice,
RotSprite style) and numeral are rotated as one pixel-art image at 24 angles a
turn and cached, so every pixel is still a whole game pixel. `roll_spin()`
eases the turn out to upright at landing.

Where the d20 appears:
- Ysolde's Fortune Roll (FortuneDie): rolled before PR 25, regressed; fixed
  (3 turns, data/balance/meta.json fortune.spin_turns).
- Event and check roll panel (RollPanel): never rolled, only hopped; now rolls
  too (2 turns, ui.json check_spin_turns; off with Reduce motion).
- EventRollPanel fallback, HUD roll popups, choice card badges, fader, Luck
  pips: no tumble animation, unchanged.

Evidence:
- fortune_die_rolling_3frames.png, fortune_die_roll_strip.png (12 frames of
  one throw): `xvfb-run godot --path . -s tools/ui/fortune_die_roll_shots.gd -- <dir>`
- check_roll_tumbling.png, check_roll_landed.png:
  `screens_gallery.tscn -- --screen=roll_pass --settle=0.4|3 --gallery-shot=<png>`

Run result: OBSERVED. The velvet die turns as it crosses the cloth and lands
upright; the check die turns as it hops and lands upright on the rolled face.
Tests: tests/unit/ui and tests/unit/tavern, 460 passed.
