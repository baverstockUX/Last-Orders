# Critic B: Chain Flail in-hand strips (Newcomer), r9

Scope: `assets/art/sprites/newcomer/char_newcomer_chain-flail-{attack1,attack2,attack3,heavy}_strip0N.png`
(128 x 80 cells). Reference: matching `shortsword-*` strips, `icon_weapon-chain-flail_24x24.png`.
Rubric: art-bible Appendix A. Bar 8.0, no criterion below 6.
Evidence viewed: chain_flail_4x.png, chain_flail_hit-frames_8x.png, chain_flail_act1_2x.png, check.md,
plus my own 8x crops and pixel maps of the strips.

## Pixel checks (my own, on the strips)

- 0 isolated opaque pixels (no opaque 8-neighbour) in any frame; binary alpha; 16-17 colours, 0 off-palette (agrees with check.md).
- Same-colour single-pixel islands: 82-119 per flail frame vs 55-92 for the matching shortsword frame. The extra ~25 per frame
  come from the spiked head (spike tips drawn as `#s#` / `#G#` 1 px points, deliberate) and the alternating s/g link
  pixels of the chain. Deliberate, not noise.
- Weapon layer (flail pixels that differ from the shortsword frame) is one connected component plus 1-2 px outline
  touch-ups in every frame; the whole cell is one 8-connected opaque component in attack1 f1, so the smear is attached
  to the head (smear tip meets the top spike at about x=93, y=64).
- Smears: exactly one per swing used in play: attack1 f1 (crescent, high to low, ends on the head), attack3 f1 (flat
  trail behind the head along the chain), heavy f2 (horizontal ring overhead, head at its right end, Candle flash).
  attack2 f1 (unused) also has one, attached; its tail reaches the bottom row y=79 of the cell.
- Hand contact: fist grips a short wood stub (`b`/`B` pixels under and beside the fist), then links start; true in
  every frame I mapped (attack1 f1, attack3 f0) and visibly in all hit frames.
- Head: one fixed drawing, top-left light (W/S upper left, G/g lower right, cream rim on the top spike); matches
  the icon head's lighting and 8-spike layout.

## Scores

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8.0 | Steel ramp correct on head, cream rim on top spike, wood stub on the hand; 0 off-palette. |
| 2 | Silhouette and readability | 8.0 | Spiked head reads at 1x in every frame; the action is clear from the head's position. The 1-2 px chain disappears at 50%. |
| 3 | Scale, grid and technical fit | 8.5 | Binary alpha, clean edges, same anchor and canvas as shortsword. Only nit: attack2 f1 smear runs into the bottom row (unused anim). |
| 4 | Outline and line quality | 8.0 | Head and chain fully inked; ring smear edges clean. |
| 5 | Pixel cleanliness | 8.0 | No orphans; the extra 1 px islands are spike tips and links, all deliberate. |
| 6 | Light, form and material | 8.0 | Consistent top-left key on the head in all 21 frames; steel vs wood stub vs smear clearly different. |
| 7 | Value hierarchy in context | 7.5 | Head pops over the act-1 bricks; the chain's dark links (70,59,79 / 106,94,110) sit at wall value and vanish in the composite, so the head can look disconnected from the hand. |
| 8 | Style and set consistency | 7.5 | Head matches the icon. The icon's ~9 px wooden haft with steel pommel shrinks to a 1-3 px stub in hand, and the icon's looped links become a straight 2 px bar in most frames. |
| 9 | Animation | 7.5 | Every swing reads and each has one attached smear. But the chain is a rigid straight line in slack frames (it should sag), and heavy f3 to f4 (60 ms each) drops the head from overhead to the floor with no in-between or smear, so it pops. |
| 10 | Originality and world fit | 8.0 | Plain tavern-brawler flail that fits the hero; no IP resemblance, no text. |

**Overall: 7.9 / 10. Below the 8.0 bar. No criterion is under 6, and the palette check passes.**

## Fixes (0-based frames)

1. **Chain sag in slack frames (crit 9, 8).** Redraw the chain as a curve, not a ruler line, wherever it is not under
   tension: attack1 f0 (head held up and behind: let the chain bow down 2-3 px between hand and head),
   attack3 f0 (head dragging behind on the floor: the chain should rest along or near the ground in a shallow curve),
   attack3 f3-f4, attack1 f3, heavy f0 and heavy f5-f7 (recovery: the head hangs, the chain droops). Keep the straight
   chain only in the tension frames attack1 f1-f2, attack3 f1-f2 and heavy f2.
2. **Heavy f3 to f4 pop (crit 9).** Either add a short downward arc smear on heavy f4 from the f3 head position
   to the f4 head, or move the f4 head halfway (to about chest height in front) so the drop reads as follow-through.
   Note: this is a second smear in the heavy. If the "one smear per swing" rule is strict, choose the mid-position option.
3. **Chain value in context (crit 7).** Raise the link highlight: alternate `s` (152,140,148) and `S` (203,191,184)
   rather than `s`/`g` on the lit side, and keep the `#` outline. This applies to all frames and lifts the chain off the
   act-1 brick values. It matters most in attack1 f2-f3 and heavy f4-f7, where the chain crosses the floor and wall.
4. **Haft matches the icon (crit 8).** Show 2-3 more px of the wooden haft past the fist, with the steel pommel pixel on
   the end, in the frames where the fist is side-on: attack1 f1-f3, attack3 f1-f2, heavy f4-f7. Draw the first link
   after the haft as an open loop (`#s#` over `s.s`) to echo the icon's looped links.
5. (Minor, unused) attack2 f1: end the smear tail 1-2 px above the bottom row y=79.

Fixes 1 and 2 alone should bring criterion 9 to 8. With fix 3 or 4 as well, the set clears the bar.
