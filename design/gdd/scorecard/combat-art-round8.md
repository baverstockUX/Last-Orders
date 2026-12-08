# Combat art, round 8

## Overview

Round 8 fixes the one combat element under 8 in round 7 (figure rim: the Act 1 boss clipped to near-white with a pale yellow rim) and the second ring of hostile marks that still showed lit reds: aim lines, projectiles, the fire patch and enemy health bars. The hero brackets now stop above the key hint strip, water glints and bright decor stop at their palette colour, and the evidence catches the crit glint.

## Detailed Rules

- **Boss light cap.** Bosses take the enemy light cap too. Their luma ceiling is their rim colour: Bone N7 in Act 1, T6 in Act 2, V6 in Act 3. The boss rim is 2 px on the head and shoulders in that colour, drawn exactly (no light).
- **Aim lines** draw unshaded at full strength, in the tell rim's colour (F3, then F4 when imminent).
- **Arrow:** Bone shaft on Ink, Ember red head and two swept vanes, each with an Ink edge. **Orb:** Ink edge, an F3 rim with four spikes, an Ice C6 core and a Candle centre, and a solid Frost trail. Both are unshaded.
- **Fire patch:** an F3 base bar on Ink with Ink ticks every 12 px, and F4 spikes rimmed F3 with Spark tips, on whole pixels, unshaded. It shrinks away as it ends rather than fading.
- **Enemy health bar:** F3 over Wine F1 on Ink, unshaded, with no Flame edge.
- **Hero brackets:** the bracket box's bottom (Ink included) stops 2 px above the key hint strip's top.
- **Water glints** draw on an unshaded child in Ice C6. **Decor** pixels at or over `decor_keep_luma` show exactly as painted and take no light. The Act 3 art itself is unchanged.

## Formulas

- Boss cap: the round 7 enemy cap, with luma ceiling = luma(boss rim).
- Bracket box: bottom = min(bottom, strip top - 2 - 1); the height never drops under 2 arms + 2.
- Fire spike height = round((6 + |sin(9t + 1.7i)| * 8) * grow). A spike under 3 px is not drawn.

## Edge Cases

- `--readability-legacy` turns off both the boss cap and the decor cap.
- With no strip on screen (hidden or cinematic), the brackets are not clamped.
- A hurt vignette still darkens marks near the screen edge (`fight_mixed_charge`).

## Tuning Knobs

`rooms.json` lighting.plane `decor_keep_luma` (0.7). The existing `enemy_light_cap` and `enemy_light_cap_gain` now also apply to bosses.

## Acceptance Criteria

- The Cellar Warden shows no #FFFAFB or #F1E59E. Its rim samples Bone (#CABEB7, 1 step off).
- Aim lines sample #E0602F or #B3322F. There is no #F24141, #FF7D41 or #EA733D in any round 8 capture.
- No #FFFFFF in the room captures.
- `tests/unit/art_round8` passes (14 tests).
