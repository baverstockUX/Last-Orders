# Critic A1: Hedge Witch in-hand strips, round w2 (spear, warhammer)

Bar: 8.0 mean. Judged against her approved staff strips and the passed Newcomer n8 versions of the same weapons. Body pixels come from the approved rig and are not scored on their own. frame_ms values are not treated as a fault.

Evidence read: `check.md`, `spear_4x.png`, `warhammer_4x.png`, `closeup/spear_attack_2_6x.png`, `closeup/spear_heavy_6x_part1.png`, `closeup/warhammer_heavy_6x_part1.png`, `closeup/warhammer_heavy_6x_part2.png`, `spear_act1_held_2x.png`, `warhammer_act1_held_2x.png`, n8 `closeup/warhammer_heavy_6x_part1.png`, and my w1 report. The raw strips were not pixel-sampled (no shell in this session), so the coordinates are read off the closeups and the 4x strips. They are cell-local (128x80), frames 0-based, and accurate to about +/-2 px. Confirm them against the raw PNGs before editing.

check.md: every strip has 0 off-palette pixels, binary alpha and 0 opaque pixels on the left, right or top cell edge (spear 19 colours, warhammer 20). There are no technical blockers.

## What changed since w1

- Spear: the w1 complaint that all four moves ended in the same mid-height thrust is largely answered. attack_1 is now a rising jab, attack_2 drives down into a low jab (tip about y 57 on frame 1), attack_3 is a level lunge with a glint, and the heavy winds the head back behind her hip on frame 0 (head about x 32-42, y 58-62), raises it vertical on frame 1, then lunges further in on frame 2 and recovers through visibly different angles on frames 3-7. The broken butt squiggle on heavy frame 1 is gone: the shaft is now one straight line. The attack_1 frame 0 anticipation I asked for is in. Not fixed: the tips still crowd the right edge on the heavy, and attack_2 frame 0 starts already extended.
- Warhammer: all three w1 fixes landed. attack_1 frame 0 now lifts the head clear above the hood. Heavy frame 1 holds the head high and clear (about x 61-75, y 3-10) with a visible haft, which now matches n8 heavy frame 1. The stray grey cluster on the heavy hit frame is gone, and the smear's tail now stops just above the hood. Heavy frame 0 shows the head behind the back hip with haft visible. Heavy frame 3 has contact ticks and frame 5 differs from frame 4, but only slightly (see fixes).
- Evidence captions now read "base". The caption bug noted in w1 is fixed.

---

## Spear

| Criterion | w1 | w2 |
|---|---|---|
| Palette | 8.5 | 8.5 |
| Silhouette | 7.5 | 8.0 |
| Technical fit | 8.0 | 8.0 |
| Outline | 8.0 | 8.0 |
| Pixel cleanliness | 7.5 | 8.0 |
| Light and form | 8.0 | 8.0 |
| Value hierarchy | 7.5 | 7.5 |
| Set consistency | 8.0 | 8.0 |
| Animation | 7.0 | 8.0 |
| Originality | 7.0 | 7.5 |
| **Mean** | **7.70** | **7.95** |

**Verdict: does not ship (7.95 < 8.0), by a hair.** It is a real improvement and fixes 1 and 2 below should take it over the bar.

What works: the three lights are now readable as three different moves, and the heavy has a proper arc of wind-back, raise, lunge and recovery. The cream speed lines match the n8 thrust language and art bible 5.4, and on the Act 1 brick they carry the hit frames well. The steel head's light/shadow split is clean.

What holds it back: the held heavy hit frame pushes the tip almost to the right cell edge, and the raised heavy frame 1 pushes it almost to the top edge, so the point has no air on two of the most visible frames. attack_2 frame 0 gives the low jab nothing to release from. The shaft is still a thin mid-brown line that sinks into the brick on the held frames, so value hierarchy has not moved.

### Top 3 fixes (spear)
1. **heavy frame 2 (held hit frame): tip against the right edge.** The tip reaches about x 126, y 50, with the speed lines at about x 92-115, y 43-52. This is legal per check.md, but on the frame the engine holds through the active window the point looks clipped. Move the weapon and its lines back 4 px so the tip ends at x <= 122. Do the same on heavy frame 3 (tip about x 124, y 46) and attack_2 frame 1 (tip about x 124, y 57).
2. **heavy frame 1: tip against the top edge.** The raised spearhead sits at about x 69-73, y 0-4, with the point at the first legal row. Lower the whole spear 3-4 px (or tilt it about 10 degrees back) so the point ends at y >= 4 and the head reads as an arrowhead rather than a stub.
3. **attack_2 frame 0: add a wind-up.** The spear is already extended at shoulder height (tip about x 114, y 43), so the low jab on frame 1 starts from the same reach it ends at. Draw it back to the shoulder, with the tip near x 96, y 40 and the hand tucked near x 70, y 40, so frame 1 reads as a drive down and out. While there, lift the shaft's top row on the held hit frames (attack_1 f1, heavy f2: about x 60-120 along the shaft) to the lightest wood tone so the line holds against Act 1 brick.

---

## Warhammer

| Criterion | w1 | w2 |
|---|---|---|
| Palette | 8.5 | 8.5 |
| Silhouette | 8.0 | 8.5 |
| Technical fit | 8.5 | 8.5 |
| Outline | 8.0 | 8.0 |
| Pixel cleanliness | 7.5 | 8.0 |
| Light and form | 8.0 | 8.0 |
| Value hierarchy | 8.5 | 8.5 |
| Set consistency | 8.0 | 8.5 |
| Animation | 8.0 | 8.0 |
| Originality | 7.5 | 7.5 |
| **Mean** | **8.05** | **8.20** |

**Verdict: ships (8.20 >= 8.0).**

What works: every wind-up now shows the hammer clearly, and the silhouette reads as a hammer in all frames I checked except heavy frame 7. The cream arc smears match her staff arcs and the n8 warhammer, and they hold strongly on the Act 1 brick. The heavy hit frame is cleaner than n8 heavy frame 2, where the smear also crosses the head. The back hand resting at the satchel still suits a one-hander.

What holds it back: the heavy follow-through is nearly static. Heavy frames 3, 4 and 5 hold the head in almost the same place (about x 85-97, y 53-68), so the slam has no weight after impact. The new contact ticks float below a head that never reaches the floor.

### Top 3 fixes (warhammer)
1. **heavy frame 3: land the head where the ticks are.** The head's bottom edge is at about y 68 (head about x 85-97, y 55-68), but the ticks sit at about x 80-83 and x 100-103, y 73-76, so they read as stray specks under the hammer. Either drop the head 6-8 px so its face meets the floor at about y 74-77 between the ticks (this needs the haft extended down from the hand at about x 72, y 52), or raise the ticks to flank the head's bottom corners at about x 82 and x 99, y 66-69.
2. **heavy frames 4-5: make the recovery move.** Frame 4 (head about x 86-97, y 55-68) repeats frame 3, and frame 5 (about x 86-97, y 53-67) only rises about 2 px. Give frame 4 a 1-2 px rebound off the floor and pull frame 5's head back and up about 6 px (to about x 82-93, y 47-61), so frames 3-6 read as slam, rebound and lift rather than a hold.
3. **heavy frame 7: head over the face.** The resting head at about x 70-84, y 29-37 overlaps the hood's right edge and her face, so their outlines fuse, which is the same problem w1 flagged on frame 1. Move it forward to about x 80-92, or lower it to her chest at about y 38-46, and leave at least 1 px of background between the head's outline and the hood. Also check heavy frame 2: the smear's tail ends at about x 61-68, y 25-28, about 1 px above the hood outline, so keep that gap when the frame is edited.

---

## Notes outside the scores
- Coordinates are approximate (read from the closeups and 4x strips, +/-2 px). Verify them against `assets/art/sprites/hedge_witch/char_hedge-witch_<weapon>-*.png`.
- I did not re-read the art bible this round. The 5.4 smear judgement is carried over from w1, and the smear shapes have not changed except for the shortened warhammer tail.
