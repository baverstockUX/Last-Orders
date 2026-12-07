# Critic B: Newcomer in-hand weapon strips (r3)

Rubric: art-bible Appendix A (10 criteria, bar 8.0, no criterion under 6). Frames are 0-based.
What I looked at: the r3 4x sheets, chain_flail_act1_2x.png (in scene), my own 3x composites and 5x crops of
rapier attack1 f1 / heavy f3 / attack3 f2, cleaver attack1 f0 / heavy f2 / attack3 f2, chain flail heavy f2 / heavy f3 / attack1 f1, and the three icons at 10x.
Pixel checks (Python): no orphan pixels (8-neighbour) in any frame of any strip. check.md: off-palette 0, binary alpha, no cell-edge pixels.
I scored timing against data/weapons.json as the brief says; I did not re-check it against the Section 5.5 frame counts.

## Scores

| # | Criterion | Rapier | Cleaver | Chain Flail |
|:-|:-|:-:|:-:|:-:|
| 1 | Palette discipline | 8 | 8 | 8 |
| 2 | Silhouette / readability | 8 | 8 | 8 |
| 3 | Scale, grid, technical fit | 8 | 8 | 8 |
| 4 | Outline and line quality | 7 | 7 | 8 |
| 5 | Pixel cleanliness | 7 | 7 | 8 |
| 6 | Light, form, material | 8 | 6 | 8 |
| 7 | Value hierarchy in context | 8 | 8 | 8 |
| 8 | Style / set consistency | 8 | 7 | 8 |
| 9 | Animation | 8 | 8 | 7 |
| 10 | Originality / world fit | 8 | 8 | 8 |
| | **Overall** | **7.8** | **7.5** | **7.9** |

All three are below the 8.0 bar, but each one is close and the fixes are local.

## Rapier (7.8)

Good: all four strips now read as thrusts (wind-back, then a horizontal streak, then extension, then recovery). The heavy
lunge reads clearly: f2 streak, then f3-f4 at full extension. The gold swept/ring hilt and thin steel blade match the icon,
the hand closes on the grip in every frame, and I found no shortsword leftovers.

Fixes:
- **attack1 f1 and attack2 f1 (also heavy f2 and attack3 f1):** the thrust smear is a flat, near-white wedge that is about 3-4 px thick
  and has a stepped, jaggy lower edge. At 5x there is a small dark hook or drip under the wedge near the tip on attack1 f1. Taper
  the smear to 1-2 px at the tip, smooth the lower edge into even steps, and remove the hanging dark pixels. The wedge also
  makes the blade read wider than the rapier on the very next frame (f2), so the weapon's design changes between frames.
- **Blade length drift:** the tip reaches x=105 in attack1/2 f2 but x=119 in attack3 f2 and heavy f3. The extra length is fine for the lunge,
  but in attack3 f2 it should come from body travel, not a longer blade. Check that the blade length (guard to tip) is the same in both.

## Butcher's Cleaver (7.5)

Good: the chop, the rising cut and the overhead finisher each have exactly one smear (attack1 f1, attack2 f1, attack3 f1,
heavy f4). The blade is a rectangle with a hole, matching the icon. The low frames (attack3 f2, heavy f5) read as a
heavy blade biting downward.

Fixes:
- **heavy f2 (the frame held during the heavy hit):** the raised cleaver is an unshaded paper-white block. Its top area holds
  86 px of the lightest tone (244,237,225), 5 px of mid-grey and outline only. That tone is the smear cream, not steel. It reads
  as a card or a flag, not a steel blade, and it breaks the top-light rule. Repaint it with the steel ramp used in
  attack1 f0 / attack3 f0: a light top edge, mid face and dark lower edge, keeping the hole.
- **heavy f2 shape and size:** the blade is taller and narrower than in attack1 f0, attack3 f0 and heavy f3. Match the width
  and height from those frames so the weapon does not change size at the top of the swing.
- **attack2 f2 / attack3 f0 (lower confidence, seen at 3x only and not pixel-checked):** the outline on the blade's back corner
  looks doubled. Confirm at 8x and, if it is, clean it to one pixel of ink.

## Chain Flail (7.9)

Good: the ball, chain and handle match the icon (spiked grey ball and short haft). The smears are a thin 1 px arc on
attack1 f1, attack2 f1 and attack3 f1. The heavy f2 horizontal ring reads well as the overhead spin and covers both sides.
In the scene composite the ball reads at 2x against the dungeon wall.

Fixes:
- **heavy f3:** the flail almost vanishes. Only about 7 new pixels are drawn: a small grey wedge above the head, with no ball and no chain.
  Coming out of the f2 spin, the ball has to stay visible. Draw the ball and chain mid-arc (behind the head or swinging
  forward toward the f4 impact position) so the spin flows into the impact.
- **heavy f1:** the ball behind the head merges with the hair and scarf outline. Move it 2-3 px clear, or give it a light
  rim on its top-left so it separates.

## Cross-weapon notes
- Light direction: steel highlights sit on top edges in every frame except cleaver heavy f2.
- Smear count: one per swing everywhere, which is correct.
- Hand contact: correct in every frame I checked. No floating grips.
