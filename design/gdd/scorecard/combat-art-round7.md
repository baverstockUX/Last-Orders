# Combat art, round 7

## Overview

Round 7 fixes the four combat elements the round 6 critic scored under 8 (figure light, tell glyphs, room lighting, Luck ring) and the carried notes. The hero shows his own palette hues. Lit foes never pass their own art or the act rim's value. Every hostile mark samples F3 or F4 on screen. The room keeps palette values where lights used to clip.

## Detailed Rules

- **Hero.** The hero's gain is flat: his art times `hero_gain` (1.12) in every channel, with no room tint. Pixels at or above `hero_keep_luma` (0.75: Straw, Bone, Candle) show as painted. Nothing goes over Candle N8, and that includes his hurt flash. The rim stays Straw. His halo is drawn over the candle pools, so a candle behind him cannot raise the wall he is seen against. The probe now measures the hero by his own opaque pixels, as it already measures enemies.
- **Enemy light cap** (non-boss, `enemy_light_cap`). A lit pixel shows no brighter than its art times `enemy_light_cap_gain` (1.2) and no brighter than the act rim's luma (Bone N7 in Act 1). Art pixels in F3, F4, F5 or F6 (eyes, the moth heart, wicks) are drawn at their palette colour and take no light. The same applies to the tell rim and to the Candle flash.
- **Glyphs.** The Telegraph draws unshaded. Charge chevrons are whole-pixel F3 on a 1 px Ink edge at full strength, and they pulse to F4 on the rim's imminent light beat. The archer reticle sits 4 px above the art as drawn.
- **Room.** Gate bars and the candle sprite are unshaded and keep their atlas palette (Pewter, Ash, Umbra; Bone wax). The floor's warm light is worked out in screen space. Its target is held to `lit_max_luma` (0.5), so it stays warm and never turns pink. Moss pixels are never brighter than painted. Bright pixels under the fill light stop at their painted colour. The Act 2 floor gets no warm mix.
- **Tray.** The die sits 4 px lower and 2 px further in. The words start 3 px past the ring's outer Ink. The tumble's light tone never lands on the underside slot. The plate has a 2 px Ink drop shadow.
- **Health bar.** An enemy health bar that would cross the hero's body is drawn just under the enemy's feet instead.

## Formulas

- Hero: out = min(art >= keep_luma ? art : art * gain, Candle).
- Enemy: base = art * tint; want = min(base + art * L, art * g); if luma(want) > rim luma, want *= rim luma / luma(want); LIGHT = max(want - base, 0).
- Floor: base = C * tint; target = warm * min(luma(base + C * L), lit_max) / luma(warm); add = mix(base, target, mix * step) - base.

## Edge Cases

- Bosses keep the round 6 lighting: the cap is off for them.
- `--readability-legacy` turns off the cap, the flat hero gain and the floor cap.
- A capture can still catch the hero mid-hurt, with the blink alpha on (`fight_mixed_charge`).

## Tuning Knobs

`rooms.json` characters: `hero_gain`, `hero_gain_by_tint`, `hero_keep_luma`, `enemy_light_cap`, `enemy_light_cap_gain`, and `halo.hero_over_pools`. plane.floor_warm: `lit_max_luma`, `mix_by_act`, `hero_lights_floor`.

## Acceptance Criteria

- Hero contrast is 3:1 or better in every capture, `grunt_tell` included. Every enemy is at 3:1 or better.
- The tell rims, glyphs and chevrons sample #B3322F or #E0602F within 1 step, and the flash samples #F4EDE1.
- The gate bars sample #988C94, there is no #FFFFFF in the room, and the floor drips sample M5 or darker.
- `tests/unit/art_round7` passes (16 tests).
