# Critic A: Chain Flail in-hand attack strips (r24)

Assets: chain_flail attack_1 (4 frames), attack_2 (4), attack_3 (5), heavy (8). 128 x 80 cells, anchor (64,79).
Body poses reused from the Shortsword strips. Held frames: attack_1/2/3 frame 1, heavy frame 2.

## Overall score: 7.7 / 10 (does not meet the 8.0 bar)

No criterion is below 6 and the automated check passed (0 off-palette, binary alpha, 16 to 17
colours, no opaque pixels on the left, right or top cell edge, frame timings exactly per 5.5). The
shortfall is animation and readability of the chain: in most active and recovery frames the chain
is drawn as a rigid 1 px rod, so the weapon reads as a morning star on a stick rather than a flail,
and the heavy's recovery freezes the head in one spot for three frames.

Calibration: rapier_attack_1_6x.png reviewed as the 8.0 to 8.3 reference. cleaver_heavy_6x_part1.png
was not on disk at the given path (`closeup/cleaver_heavy_6x_part1.png`), so calibration used the
rapier alone.

Pixel positions below are estimates read from the 6x closeups (panel crops do not show the cell
origin) and are given in cell coordinates assuming the feet centre sits at x = 64, feet row y = 79.
Treat them as plus or minus 2 px.

## Rubric

| # | Criterion | Score | Notes |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | All in palette; steel ramp on the head, Dark oak on the haft, Straw rim and a Candle tip on the top spike. Smears use Candle and Straw with no red, correct for a player-owned effect (4.3). One accent ramp only. |
| 2 | Silhouette and readability | 7.5 | Spiked head reads at 1x in every frame. The weapon type does not: straight horizontal chains in attack_1 f1 to f2 and attack_3 f1 to f2 read as a rigid mace. Attack_1 f1 (held frame) puts the head only about 17 px in front of the hand, so the reach reads shorter than the Shortsword it replaces. |
| 3 | Scale, grid and technical fit | 8 | Exact canvas, anchor, timings, binary alpha, no edge pixels, no mixels seen. Heavy f4 head's lower spike sits within 1 to 2 px of the feet row; acceptable but tight. |
| 4 | Outline and line quality | 7.5 | Head silhouettes have clean Ink outlines and consistent spike steps. The chain alternates between outlined and un-outlined runs (compare attack_2 f2, outlined S-curve, with attack_3 f2, bare grey line), and its curve steps are uneven where it bends near the hand in attack_1 f0 and attack_2 f2. |
| 5 | Pixel cleanliness | 7.5 | Bodies are clean (reused). Heavy f1 has a lone bright pixel standing above the centre of the spin ring at about (61, 6). The hand-to-chain joins in attack_2 f1 and heavy f2 leave 1 px grey stubs against the brown haft. |
| 6 | Light, form and material | 8 | Head lit from the top: Candle/Straw tip spike, mid steel body, dark underside spike. Steel, oak haft and cloth are distinct. The chain carries only one tone, so it has no form. |
| 7 | Value hierarchy in context | 7.5 | Over Act 1 the head and smears pop clearly. The 1 px mid-grey chain sits close to the value of the brick mortar and disappears in several in-context frames, breaking the line from hand to head. |
| 8 | Style and set consistency | 8 | Matches the Shortsword body set, rim, outline weight and smear style of the approved rapier. Head size (about 7 x 7 px) is proportionate to a 48 px figure. |
| 9 | Animation | 7 | Counts and timings exact. Good anticipation (head trailing behind and low in every f0) and good overshoot in attack_2 f2 (head flung above the head on an S-chain) and attack_1 f3 (head drops and swings under). Weak: chain stays rigid in active frames where it should be taut-but-curved or lagging; heavy f5, f6 and f7 hold the head at the same spot (about x 106, y 73) with the same chain shape, so recovery has no settle or swing-back; heavy uses two smear-like frames (ring f1, arc f2) where 5.4 asks for exactly one per swing. |
| 10 | Originality and world fit | 8 | The overhead spin ring on heavy f1 is a strong, weapon-specific wind-up and gives the flail its own identity. Fits the scrappy borrowed-gear tone of the Newcomer. No IP resemblance, no text. |

Mean: 77 / 10 = **7.7**.

## Fixes (numbered, priority order)

1. **Give the chain slack and links in the active and thrust frames.** attack_1 f1 and f2, attack_3
   f1 and f2, heavy f2 and f3: replace the straight 1 px grey line from hand to head with a shallow
   catenary or lag curve (2 to 3 px of sag over its length, bowing against the swing direction),
   and break it into alternating light/dark 1 px link pairs (steel step 4 and step 2) so it reads
   as chain, not rod. In attack_3 f1 (held frame) the chain runs flat from the fist at about
   (100, 40) to the head at about (108, 40); drop its midpoint 1 to 2 px.
2. **Push the head further out in attack_1 f1 (held frame).** The head centre sits at about
   (94, 69), only about 17 px beyond the fist at about (77, 66). Move it 6 to 8 px further forward
   and up the smear's arc (target about (100, 64)) so the reach at least matches the Shortsword's
   blade tip, and land the smear's lower end on the head, not below it.
3. **Animate the heavy recovery.** heavy f5, f6, f7 all place the head at about (106, 73) with an
   identical chain. Let it swing back and settle: f5 head forward and low at about (110, 75), f6
   swung back towards the shin at about (96, 74) with a slack chain, f7 hanging nearly vertical
   under the hand at about (88, 74).
4. **Outline the chain consistently.** Either Ink-outline every chain run (as in attack_2 f2) or
   none; currently attack_1 f2, attack_3 f2 and heavy f4 to f7 are bare grey and attack_2 f2 is
   outlined. An Ink edge on the underside only would also solve fix 6.
5. **Clean the heavy f1 ring.** Remove the lone bright pixel above the ring's centre at about
   (61, 6), and check the ring's rear (left) end, which thickens to 3 px at about (32 to 36, 13)
   while the front end is 2 px; make the far side the thinner one for depth.
6. **Lift the chain off the Act 1 brick values.** Give the chain's top pixels Straw rim (or steel
   step 5) along its upper edge in held frames so it clears the mortar greys at 3:1 (4.5).
7. **Tidy the hand joins.** attack_2 f1 and heavy f2: the 1 px grey stub where chain meets the
   oak haft at the fist reads as an orphan; merge it into a 2 px cluster or tuck it behind the
   knuckle outline.
8. **Optional (smear count).** Heavy has the ring (f1) and the arc (f2). If the bible's "exactly one
   smear frame" is applied strictly, redraw the f1 ring as a motion read on the head only (head
   at the front of the circle plus 2 or 3 ghost spike positions in steel step 2) rather than a full
   Candle smear ring. The ring is the strongest idea in the set, so raise this with the art
   director rather than cutting it.

Fixes 1 to 3 should be enough to lift criteria 2 and 9 by about a point each, which would carry
the overall past 8.0.
