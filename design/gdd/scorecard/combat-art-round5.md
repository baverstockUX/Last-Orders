# Combat art, round 5

## Overview

Round 5 fixes the seven combat elements the round 4 critic scored under 8. Edges no longer blow out to near-white. The archer's tell rim has no white line inside it. The Grunt moves off the hero's scarf colour. The loaded-die tag gets its icon. Die numerals are cleaner. The Act 3 boss is framed whole. The moth's lob reads as one Ember red ring with a red-rimmed drop. The Champion's doubled rake marker is baked into boss art, so it is left as it is.

## Detailed Rules

- **Edges.** One-way planks are drawn with the no-light shader (`no_light.gdshader`), so candles and the lantern cannot lift them. Each act shows painted lip rows from `oneway_shown_rows`: 1 in Act 1, 2 in Acts 2 and 3. Solid floor edges use the act's shown palette pair; Act 1 now has its own pair. Foes skip the room lights (`characters.room_lights: false`). The hero is exempt, so its lantern contrast holds.
- **Archer rim.** While the tell is on, the shader's rim-drop pass recolours the art's pale inner rim to the darker inner pixel next to it. The act rim light stays off for the length of the tell.
- **Grunt.** `palette_shift` in the grunt's enemy data remaps the M ramp down one step from step 3. This is a shader remap, not a repaint.
- **Loaded tag.** The tag shows the loaded die icon followed by "1 or 2".
- **Numerals.** The "1" has no foot. A crit numeral too wide for its die drops back to plain size. The inset is 14 px. The Luck ring stays outside the die and its pips open downwards.
- **Boss framing.** The camera widens past the room by up to `boss_overscan_px` so the boss's widest frame fits. The space beyond the room is filled with exterior stone, so the overscan shows wall, not void.
- **Moth lob.** A flat F3 ring stays steady from the tell until impact. The drop is a notched teardrop: Ink edge, F3 rim, Honey core and Flame heart.
- **Glyphs.** The tell glyph sits at least 12 px above the top of the art. Rise dots are spaced 9 px apart.

## Formulas

- Rows shown on a plank = clamp(`oneway_shown_rows[act]`, 0, 2), or 0 when the edge is not shown.
- Overscan per side = min(ceil(art half width + boss margin past the room edge), `boss_overscan_px`), eased each frame.
- Rim drop applies when the pixel is pale (luma > 0.55), the inner neighbour is opaque, and that neighbour's luma is at least 0.05 lower.
- Ring floor = (s >> 1) + 1. Pip distance = r + 5.

## Edge Cases

- A wide crit numeral falls back to plain size.
- Boss lobs keep their dome; only styled non-boss lobs draw the flat ring.
- Changing the "1" glyph changes every PixelNumerals use.
- The hero keeps the room lights.

## Tuning Knobs

All of these live in data files:

- `rooms.json`: `oneway_shown_rows`, `oneway_lit`, `edge_shown`, `characters.room_lights`, `camera.boss_overscan_px`
- `enemies.json` (grunt): `palette_shift`
- `d20.json`: `loaded_tag`, `inset_px`
- `Telegraph.GLYPH_ART_GAP_PX`
- `TellMarks.RISE_SPACING_PX`, `DROP_R_PX`

## Acceptance Criteria

- Every painted edge colour is in the master palette plus the act ramp. Covered by `tests/unit/art_round5/combat_edges_round5_test.gd`.
- Rim, remap, glyph, drop, tray, overscan and exterior behaviour pass `tests/unit/art_round5/combat_art_round5_test.gd`.
- The evidence in `production/qa/evidence/scorecard/round5/combat/` shows each item above.
