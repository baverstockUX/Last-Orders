# Combat art, round 9

## Overview

Round 9 fixes the one combat element under 8 in round 8 (the hurt blink's ghost frame dropped the hero to 1.98:1) and the leaks that held several elements at exactly 8: lit red floor spike traps with no Ink, a pale yellow shelf lip in the Act 1 boss room, a warm halo in Act 2 and white hit effects.

## Detailed Rules

- **Hurt blink ghost.** On a blink-off frame only the interior fill fades (to `BLINK_GHOST_ALPHA`, 0.4). The Ink outline stays opaque, the top rim stays Straw, and the ring one pixel in from the outline shows Straw all round, so the hero reads as a lit outline with a faded body. Drawn by `figure_light_cap.gdshader` (`ghost_alpha`), or `hero_ghost.gdshader` when the hero has no capped material. The puppet fallback still fades whole.
- **Spike traps.** The plate is drawn unshaded: Ink bar, F3 bar inside it, Ink ticks between the teeth, F3 teeth edged in Ink. The spikes are code-drawn (the act 2 and 3 art is not used for them): four flat needles per cell, edged in Ink, F3, and Flame F4 only while extended (the trigger beat).
- **Shelf lip.** The Warden's shelf prop draws its pale lip pixels (`#DCD98E`) in the act's first floor edge colour (Mould M5 `#B8B254` in Act 1), exactly, with no light.
- **Act 2 halo** is T1 `#08181C`, drawn unshaded, so it is a cold shadow on cold stone.
- **Hit effects.** The swing trail and the CombatFx world layer (sparks, puffs, dust) are unshaded, so Candle samples Candle and the Bone and Frost puffs of a natural 1 no longer lift to white.

## Edge Cases

- `--blink-phase=ghost|lit` (debug) holds the blink on one phase through the i-frame window, for evidence.
- A natural 1's grey wash still desaturates Candle to about `#EFEEEC`. That is the wash, not a lift.

## Tuning Knobs

`rooms.json` lighting.character.halo `colour_by_act` (an act listed here is drawn unshaded). `BLINK_GHOST_ALPHA` in `player_animator.gd`.

## Acceptance Criteria

- `fight_mixed_charge` holds 3:1 or more for the hero on both blink phases.
- No `#DF4340`, `#EA3B3B`, `#F1E59E` or `#FFFFFF` in the round 9 captures.
- `tests/unit/art_round9` passes (11 tests).
