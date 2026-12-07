# Critic A: Chain Flail in-hand attack strips (r25)

Scope: chain_flail attack_1 (4 frames), attack_2 (4), attack_3 (5), heavy (8); 128 x 80 cells,
anchor (64, 79), Shortsword body poses. Active holds: frame 1 of each light attack, frame 2 of the
heavy. Judged against art-bible Appendix A, sections 4.3 to 5.5, and the passed calibration strips
(rapier attack_1, cleaver heavy part 1).

Evidence read: closeup/chain_flail_attack_1_6x.png, _attack_2_6x.png, _attack_3_6x.png,
_heavy_6x_part1.png, _heavy_6x_part2.png, chain_flail_act1_2x.png, check.md,
closeup/rapier_attack_1_6x.png, closeup/cleaver_heavy_6x_part1.png.

Pixel positions below are cell coordinates (0 to 127, 0 to 79) estimated from the 6x close-ups,
so treat them as accurate to about 1 to 2 px.

## Overall score: 8.0 (mean 8.05). Passes the 8.0 bar narrowly; no criterion below 6.

Automated check: all four strips pass (binary alpha, 0 off-palette, 16 to 17 colours, no opaque
pixels on the left, right or top cell edge, frame_ms exactly per 5.5).

## Rubric

| # | Criterion | Score | Notes |
|:-|:-|:-:|:-|
| 1 | Palette discipline | 8.0 | 0 off-palette, colour count in line with the rapier and cleaver. The head uses one steel ramp in order with a Straw top tip as the weapon rim (4.6.3). The smears are Candle and Straw, so there is no red on a player-owned effect (4.3). The haft is Dark oak. It does not reach 10 because the Candle top tip is on every frame, so the heavy's Candle flash (5.5) is not visible as a separate event. |
| 2 | Silhouette and readability | 8.5 | The spiked head (round core with four spikes) is the dominant trait and reads at 1x and in the 2x Act 1 strip; nothing else in the set has that shape. The heavy frame 1 overhead whirl ring is a clear, unique silhouette. The chain is 1 px, as expected, but in attack_3 frames 1 and 2 and heavy frame 0 it reads as a rigid rod. |
| 3 | Scale, grid and technical fit | 8.5 | Correct canvas, anchor and frame counts. Binary alpha, no edge pixels. The head stays inside the cell even at its furthest reach (attack_3 frame 1, about x 111 to 118). Body poses match the approved Shortsword poses exactly. |
| 4 | Outline and line quality | 7.5 | The head has an Ink outline and clean spikes. The smear tips merge into the head with no Ink break: attack_1 frame 1 (smear end touches the top spike near (97, 62)), attack_3 frame 1 (near (110, 50)) and heavy frame 2 (near (97, 66)). Where the chain turns, its curve steps are uneven (the attack_1 frame 0 arc over the head, about x 36 to 49, y 26 to 31). |
| 5 | Pixel cleanliness | 7.5 | Mostly clean. Heavy frame 1 has a 1 px tick sitting just above the whirl ring at about (61, 11). It reads as an orphan, not a deliberate cluster. Chain links alternate single pixels; that is tolerable on a 1 px line, as the passed rapier blade shows, but the links break up against the brick in context. |
| 6 | Light, form and material | 8.0 | The head has a consistent top key: light upper half, dark underside, Straw tip on top. The haft wood and the steel chain are clearly different materials. The chain itself is flat, with no lit-top and shadow-under split where it runs horizontally (attack_3 frame 2, heavy frame 4). |
| 7 | Value hierarchy in context | 8.0 | In chain_flail_act1_2x.png the head pops clearly against the Act 1 brick, and the Straw tip catches the eye. The grey chain sinks into the lighter mortar lines in several poses (the attack_2 recovery and heavy recovery frames), so the link from hand to head is lost at 1x. |
| 8 | Style and set consistency | 8.5 | Same smear language, rim treatment and frame structure as the rapier and cleaver. The heavy uses the same re-ordered body poses as the passed cleaver (whirl or raise on frame 1, smear on frame 2), so it fits the set's convention. |
| 9 | Animation | 8.0 | Good weapon-specific secondary motion: the chain drapes and swings through in recovery (attack_1 frame 3, attack_2 frame 3, heavy frames 5 to 7), and the S-curve in attack_2 frame 2 with the head overhead is the best frame in the set. The whirl is a strong tell. Weaker points: the smears are shorter than the Shortsword's on a longer-reach weapon. attack_1 frame 1 spans about y 32 to 66 against the Shortsword's y 8 to 68. attack_3 frame 1 is meant to be "the biggest arc of the combo" (5.5) but has the smallest smear (about y 51 to 74). |
| 10 | Originality and world fit | 8.0 | A dungeon-scavenged flail with a wooden haft suits the Newcomer's borrowed-gear story and the Act 1 mood. It is a generic flail design and adds no story detail. No resemblance to existing IP, and no text or marks. |

Mean: (8.0 + 8.5 + 8.5 + 7.5 + 7.5 + 8.0 + 8.0 + 8.5 + 8.0 + 8.0) / 10 = 8.05.

## Fixes (in priority order)

1. **Break the smear from the head (attack_1 frame 1, attack_3 frame 1, heavy frame 2).** These
   are the held active frames, so they are the most-seen frames of the weapon. Put a 1 px Ink gap,
   or end the smear 2 px short of the spike, where the crescent meets the head: about (97, 60 to 62)
   on attack_1 frame 1, (110, 49 to 51) on attack_3 frame 1, and (97, 64 to 66) on heavy frame 2.
   At present the Straw tip and the smear end form one blob, and the head's spike silhouette is
   lost at the very moment it should read best.
2. **Enlarge the active smears to show the flail's reach.** On attack_1 frame 1, start the crescent
   near y 14 to 18 (it currently starts near (81, 32)), so the arc is at least as tall as the
   Shortsword's. On attack_3 frame 1, make the smear the biggest in the combo, as 5.5 requires:
   either a long horizontal sweep trailing back from the head towards x 80 along y 44 to 50, or a
   taller crescent starting near y 30. It is currently a short downward hook at about x 101 to 114,
   y 51 to 74.
3. **Make the heavy's Candle flash readable (heavy frame 2).** The Straw or Candle tip is on the
   head in every frame, so the 5.5 flash on the third frame does not read as an event. Either flash
   the whole head's top half to Candle on heavy frame 2 only, or drop the tip to a steel highlight
   on the non-active frames.
4. **Remove the orphan tick above the whirl ring (heavy frame 1, about (61, 11)).** Either delete it,
   or make it a 2 px motion-tick pair at both ends of the ring so it reads as deliberate.
5. **Give the chain a value break where it crosses the background.** On horizontal or diagonal runs
   (attack_3 frames 1 and 2, about x 86 to 104, y 44 to 47; heavy frames 4 to 7), use a lighter steel
   step on the top pixel of each link pair and keep the Ink-side pixel dark. The line then holds
   against the Act 1 mortar instead of breaking up. Also add one pixel of sag near the head in
   attack_3 frame 2 so it does not read as a rod once the hit has landed.
6. **Smooth the chain curve on attack_1 frame 0** (the arc over the head, about x 36 to 49, y 26 to
   31). Use consistent step lengths (for example 3-2-1-1-2-3) rather than the current uneven run,
   so it reads as a swinging chain and not a bent wire.

Fixes 1 and 2 are the ones that would most lift criteria 4 and 9. None of them blocks shipping at
the current score.
