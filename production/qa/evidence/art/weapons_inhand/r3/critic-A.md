# Critic A: Newcomer in-hand weapon strips (r3)

Scope: Rapier, Butcher's Cleaver and Chain Flail strips (attack1, attack2, attack3, heavy), judged
against art bible Appendix A plus 4.3, 4.6 rule 3, 5.4, 5.5 and 8.2. Body poses are shared with the
Shortsword set by design and were not marked down. Frames are 0-based.

Evidence used: `<weapon>_4x.png` (the image was shown to me downscaled to about 2x, so single-pixel
judgements below are marked "unverified" where it matters), `<weapon>_act1_2x.png`, `check.md`, and
`char_newcomer_chain-flail-heavy_strip08.png` at 1x.

Automated observations (check.md): every strip has the frame counts and frame_ms from 5.5, binary
alpha, 16 to 17 colours, 0 off-palette, 0 opaque pixels on a left, right or top cell edge. Criterion 3
is strong for all three.

## Scores

| # | Criterion | Rapier | Cleaver | Chain Flail |
|:-|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | 8 | 8 |
| 2 | Silhouette and readability | 8 | 9 | 8 |
| 3 | Scale, grid and technical fit | 9 | 9 | 9 |
| 4 | Outline and line quality | 8 | 8 | 7 |
| 5 | Pixel cleanliness | 8 | 8 | 7 |
| 6 | Light, form and material | 7 | 7 | 7 |
| 7 | Value hierarchy in context | 8 | 7 | 8 |
| 8 | Style and set consistency | 8 | 8 | 8 |
| 9 | Animation | 7 | 8 | 7 |
| 10 | Originality and world fit | 8 | 8 | 8 |
| | **Overall (mean)** | **7.9** | **8.0** | **7.7** |

Ship rule: Cleaver meets the 8.0 bar. Rapier and Chain Flail are just under it. No criterion is
below 6 for any weapon.

## Rapier: 7.9 (returns to clean-up)

What works: it reads at once as a rapier, not the Shortsword. The blade is long and thin, and the
gold cup guard sits in the fist (attack1 frame 2, attack3 frame 2). The thrust smears are straight
streaks along the blade line (attack1 frame 1, attack2 frame 1, attack3 frame 1, heavy frame 2)
instead of the Shortsword's crescents, which is right for a thrusting weapon. In the Act 1
composite every held active frame shows a horizontal blade at chest height, so the hit line is
clear. The attack3 lunge visibly gives the longest reach of the combo.

Fixes:
1. **Animation (9): attack1 and attack2 are nearly the same thrust.** Frame 1 of both is a
   horizontal chest-height thrust with the same streak, so the 4-thrust combo (a1, a2, a1, a3)
   reads as one move played three times. 5.5 asks Attack 2 for the opposite arc. Keep attack1 as
   the level thrust. Make attack2 frame 1 a low-line thrust angled about 15 degrees down (or a
   rising one, from the low guard in attack2 frame 0), with the streak following that angle, and
   carry the angle into frame 2.
2. **Animation (9): the heavy's anticipation is weak.** Heavy frames 0 and 1 both hold the blade
   low and pointing back, so nothing announces a charged lunge. The heavy is told apart from
   attack3 only by being longer. Redraw heavy frame 1 as a coil: blade drawn back beside the head,
   tip aimed forward, guard at the cheek, exaggerated 2 to 4 px past attack3 frame 0 (5.4). The
   Candle flash then belongs on heavy frame 2, the frame the game holds: make the whole blade
   Candle for that one frame, not only the streak, so the heavy reads differently from attack3
   frame 1.
3. **Light and form (6): rim and material are thin.** A 1 px blade cannot carry 3 tones plus a
   highlight, but the guard and pommel can. Give the cup guard a dark underside and a Straw W6
   top-edge pixel cluster (4.6 rule 3, "top of weapon"). Use a 2 px blade (Pewter underside, Frost
   or Bone top) for the forte, the half nearest the guard, tapering to 1 px at the tip. That also
   gives the outline something to sit on (criterion 4) and makes the blade read better against the
   dark Act 1 arches.
4. Minor: attack2 frame 3 and attack3 frame 4 both end with the blade raised diagonally (a salute).
   That is fine as character, but make sure the tip stays at least 2 px inside the cell top in any
   future pose change (it is currently clean per check.md).

## Butcher's Cleaver: 8.0 (meets bar)

What works: this is the strongest set. The cleaver's square head is the clearest silhouette of the
three at 1x and at 50%. The three arcs do exactly what the brief asks: attack1 a downward chop
(frame 0 overhead, frame 1 crescent ending low in front), attack2 a rising cut (frame 0 low behind
the leg, frame 1 head up and in front with the crescent below), attack3 an overhead finishing chop
with a deep lunge and an impact hold (frame 2 with the head buried at the floor line). The heavy
raises the cleaver straight up with a Candle flash on frame 2, which gives it real weight.

Fixes (polish, not blocking):
1. **Value hierarchy (7) and light (6): the head is almost too bright.** The cleaver face reads
   near Bone/Candle across most frames, so in the Act 1 composite it is the lightest thing on the
   Newcomer, and the heavy frame 2 Candle flash is only slightly brighter than its normal state.
   Shade the flat face mid-steel (Pewter N6 body, Ash N5 bottom edge), keep the spine top as the
   Straw W6 rim (4.6 rule 3), and put a single 2 px Frost highlight near the edge. The flash on
   heavy frame 2 will then be unmistakable.
2. **Animation:** attack1 frame 0 and attack3 frame 0 are both an overhead hold, so the finisher's
   wind-up needs more difference. Raise attack3 frame 0 another 2 to 3 px and tip the head further
   back behind the skull, so the finisher announces itself.
3. Minor: on heavy frame 2 (the frame the game holds through the active hit) the cleaver points
   straight up, while the hit lands in front. That is inherited from the Shortsword heavy and is a
   playback choice, so I did not mark it down. Flag it to whoever owns the hold frame: holding frame
   4 (the crescent) would put the cleaver where the hitbox is.

## Chain Flail: 7.7 (returns to clean-up)

What works: the ball hangs and swings with believable gravity. It dangles near the feet in the
recovery frames (attack1 frame 3, attack3 frames 3 and 4, heavy frames 5 to 7) and sits on the
floor in the attack3 frame 2 impact hold. The heavy's frame 2 is the best idea in the submission:
an elliptical warm halo round the head, with the ball out at the far edge, reads at once as an
overhead spin covering both sides. Because that is the frame the game holds, the gameplay intent
(hits both sides) is visible on screen.

Fixes:
1. **Animation (9): the ball disappears on heavy frame 3.** Frame 2 has the ball at the right of
   the halo and frame 4 has it low in front, but frame 3 shows only a short chain arc above the
   head and no ball. The eye loses the weapon on the release frame. Draw the ball in front of and
   above the shoulder on frame 3 with the chain taut from the fist, so frame 2 (spin), frame 3
   (release forward) and frame 4 (ball strikes low) form one path.
2. **Animation (9) and silhouette (2): attack1 and attack3 share one arc.** The combo is only two
   hits, and both are overhead-to-low-front crescents (attack1 frame 1, attack3 frame 1). The
   finisher should read as a different swing. Make attack3 frame 0 a wide sidearm wind-up, with the
   ball trailing behind the hip at full chain length, and attack3 frame 1 a flatter, wider
   horizontal crescent at waist height ending in the floor strike on frame 2. That also tells the
   player the finisher reaches further.
3. **Pixel cleanliness (5) and line quality (4): spikes and chain.** At 1x the ball's spikes and the
   chain links include single-pixel protrusions, and the chain sometimes reads as a broken dotted
   line (unverified at full zoom: the evidence was downscaled). 5.4 and 8.2 ask for clusters of 2 px
   or more and no orphans. Reduce the ball to 4 spikes of 2 px each (N, E, S, W, rotated 45 degrees
   on alternate frames for spin) and draw the chain as a continuous 1 px Ink or Ash line with a
   lighter pixel every 2 px, not separate dots. Check that every chain pixel touches its neighbour
   diagonally or orthogonally.
4. **Light (6):** the ball is a flat light grey. Give it the top key: a Straw W6 rim pixel cluster
   on the upper-left spike side (top of weapon, 4.6 rule 3), mid Pewter body, Ash underside.
5. Minor: attack2 frame 2 stands the chain rigidly upright above the hand like a pole. attack2 is
   not played in the Flail combo, so this does not block, but if the strip ships let the chain sag
   into a curve with the ball falling behind the head.
6. Shape language note (4.3): spikes are the bible's backup shape for enemy hazards. On a weapon
   in the player's hand with no red this is acceptable, and I did not mark it down, but keep the
   flail's smears round and smooth (they are) and never give the ball an Ember accent.

## Notes common to all three

- Hand contact is convincing in all three sets at the evidence scale. Grips sit inside the fist,
  with no floating weapons and no melted hands.
- Smear rule (5.4, exactly one smear per swing) holds in every strip: frame 1 of attack1/2/3,
  frame 2 or 4 of the heavy.
- The rim rule (4.6 rule 3) on the weapons themselves could not be confirmed at the evidence
  scale. Please include a 8x crop of one active frame per weapon next time so the critic can check
  the weapon rim and the outline pixel by pixel.
