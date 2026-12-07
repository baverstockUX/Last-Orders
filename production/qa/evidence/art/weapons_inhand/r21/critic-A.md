# Critic A: Chain Flail in-hand attack strips (r21)

Scope: attack_1, attack_2, attack_3, heavy; 128 x 80 cells, anchor (64,79). Body poses are the approved
Shortsword poses, so this judges the weapon, its smears and how it sits with the body. Icon out of scope.

Sources read: art bible 4.3, 4.6, 5.4, 5.5 and Appendix A; r21/check.md; the 6x close-ups for
attack_1, attack_3, heavy part 1 and part 2; r21/chain_flail_act1_2x.png. Calibration: cleaver_attack_1_6x.png
and rapier_heavy_6x_part1.png. attack_2 close-up not opened (unused in play for this weapon; check.md
reports it clean).

## Automated check (check.md)

All four strips: frame counts and frame_ms exactly match 5.5 (4 x [50, 80, 80, 80]; 5 x [80, 100, 90, 90, 80];
8 x [90, 90, 80, 60, 60, 120, 110, 110]), alpha binary {0, 255}, 16 to 17 colours, 0 off-palette, 0 opaque
pixels on left, right or top cell edges. Same as the approved Rapier and Cleaver rows.

## What works

- The head is a clear four-spike morning star with the key light on top (lighter top, darker underside)
  and a Straw W6 tip on the upper spike, which gives the "top of weapon" rim 4.6.3 asks for.
- Wooden haft then steel chain: two materials that read as different.
- Anticipation and follow-through are the best in the in-hand set so far. attack_3 frame 0 drags the head
  on the floor behind the back foot; heavy frame 5 lets the chain fall from the hand and lie along the floor
  to the head; frames 6 and 7 drag it back. That is real weight.
- attack_3 frame 1: the smear rises from the floor row to the head at arm height, radius roughly the chain
  length about the hand, so the "big rising sweep from the floor" reads in one frame.
- Heavy frame 2: the head flashes Candle as 5.5 requires, and the spin ring is a distinct horizontal ellipse
  over the head that cannot be mistaken for a Shortsword smear.
- Smear colours match the approved Shortsword smears (Straw and Honey edge, Candle core), no red, round
  shapes: correct player-owned effect per 4.3.

## Problems

1. **The chain reads as a rod or wire, not a chain.** In every frame it is a 1 px uniform grey core between
   Ink sides with no link rhythm. At 6x it looks like a bent stick; at 1x in the Act 1 composite it all but
   disappears against the brick, leaving the head floating beside the hand (attack_1 frames 2 and 3, heavy
   frames 6 and 7 are the clearest cases).
2. **attack_3 frame 1: chain held dead straight and rigid.** Tension is right for the sweep, but it is a
   ruler line with no link breaks, so it reads as a spear shaft out of the fist, especially next to the
   Shortsword's lunge.
3. **attack_1 frame 1 smear is short and starts in front of the face.** Frame 0 parks the head behind and
   above the back shoulder; the smear starts at about head height in front of the body, so the over-the-top
   journey is missing. It is also thinner and shorter than the Shortsword smear beside it. There is a small
   Candle blob where the smear tail meets the top spike that reads as a stray mark rather than a spike.
4. **Heavy frame 2: clutter inside the ring.** A short Candle streak sits over the chain inside the ellipse,
   doubling up with the chain line; the chain, streak and ring's inner edge fight in a 3 to 4 px band just
   above the hair.
5. **Heavy frame 4: contact ticks are two isolated square dots** either side of the head, a few px above the
   floor row. They read as orphan pixels or dust rather than impact. Shaped ticks (2 px angled strokes
   radiating from the contact point, sitting on the floor row) would read as contact.
6. **Value in context:** the head passes; the chain (grey on Ink against mid-grey brick) does not meet the
   3:1 intent of 4.5 at 1x.

## Scores (Appendix A)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | 0 off-palette, correct steel and wood ramps, Straw tip rim and Candle flash used as specified; chain is a single flat tone. |
| 2 | Silhouette and readability | 8 | The spiked head and each action read at 1x; the chain drops out at 1x and at 50%. |
| 3 | Scale, grid and technical fit | 8 | Canvas, counts, binary alpha and edges all clean; head size proportionate to the body. |
| 4 | Outline and line quality | 7 | Head outline clean; chain is a uniform rod line, attack_3 f1 dead straight, heavy f2 doubled lines in the ring. |
| 5 | Pixel cleanliness | 7 | Floating square ticks in heavy f4, Candle blob at the smear join in attack_1 f1, streak in heavy f2. |
| 6 | Light, form and material | 8 | Consistent top key on the head, Straw tip, wood and steel distinct; chain shows no form or links. |
| 7 | Value hierarchy in context | 7 | Head pops over Act 1 brick; the chain competes with and loses to the background. |
| 8 | Style and set consistency | 8 | Sits with the Shortsword, Rapier and Cleaver sets; smear language matches. |
| 9 | Animation | 9 | Exact timings, strong anticipation, excellent chain follow-through in recovery; attack_1 smear arc is the weak frame. |
| 10 | Originality and world fit | 8 | A plain morning star, fits the borrowed-gear tone; nothing resembles existing IP. |

**Overall mean: 78 / 10 = 7.8. Does not meet the 8.0 bar.**

It is close. The motion is better than the calibration sets; what holds it back is line and pixel work on
the chain and three small mark-making faults. Fixes 1 to 4 below should be enough to clear 8.

## Fixes (0-based frame numbers)

1. **All strips, all frames with a chain:** give the chain a link rhythm: alternate 1 px light (Bone N7 or
   Frost) and 1 px mid steel along the core, or a 2-on 1-off light pattern, so it reads as chain at 1x and
   separates from the brick. Keep the Ink sides. Check at 1x in the Act 1 composite.
2. **attack_3 frame 1:** keep the chain taut but put one 1 px step or link break in it and apply the link
   pattern, so it stops reading as a rigid shaft.
3. **attack_1 frame 1:** start the smear higher and further back (from above the head, near where frame 0
   parks the flail head) and thicken it to match the Shortsword smear's weight; remove the Candle blob at the
   smear and spike join or redraw it as the lit spike tip.
4. **heavy frame 2:** remove the Candle streak inside the ring, or make it the single Candle-flashed chain,
   so only the ring, one chain line and the Candle head occupy that band.
5. **heavy frame 4:** replace the two square dots with 2 or 3 short angled Straw ticks on the floor row
   radiating from the head's contact point.
6. **attack_2 (unused):** no change needed, but apply fix 1 for consistency if the strip ships.
