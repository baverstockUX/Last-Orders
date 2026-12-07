# Critic A2: Hedge Witch in-hand strips, round w2 (rapier, cleaver)

Bar: 8.0 mean. Calibration: Newcomer n8 rapier heavy part1 closeup (viewed this round), n8 rapier and cleaver attack_1 closeups (viewed in w1), her own staff strips (base rows in every sheet).

Evidence viewed: rapier_4x, cleaver_4x, closeup attack_1, heavy part1 and heavy part2 for both weapons, n8 rapier heavy part1, check.md, my w1 report. Not viewed (tool budget): hit-frames_8x, act1 and act1_held panels, attack_2 and attack_3 closeups (seen only at 4x in the strip sheets), raw strips at pixel level, art bible section 5.4. I had no pixel-reading tool, so coordinates are estimated from the 6x closeups (about 5.25 screen px per art px horizontally, 5.1 vertically) and are good to roughly +/-2 px. Cell-local, 128x80, frames 0-based.

check.md: all 8 rapier and cleaver strips 20 colours, 0 off-palette, binary alpha, 0 opaque pixels on the left, right or top edges. No technical faults.

Evidence-sheet labels: fixed. Rows now read "base attack_1", "base heavy" and so on.

---

## Rapier

| Criterion | w1 | w2 |
|---|---|---|
| Palette | 8.5 | 8.5 |
| Silhouette | 8.0 | 8.0 |
| Technical fit | 9.0 | 8.5 |
| Outline | 8.0 | 8.0 |
| Pixel cleanliness | 8.0 | 8.0 |
| Light and form | 7.5 | 7.5 |
| Value hierarchy | 7.5 | 8.0 |
| Set consistency | 8.5 | 8.5 |
| Animation | 7.5 | 8.0 |
| Originality | 7.5 | 8.0 |
| **Mean** | **8.00** | **8.10** |

**Verdict: ships (8.10 against 8.0).** Up from a marginal 8.00.

What changed since w1:
- The three lights are now genuinely different lines: attack_1 a rising jab, attack_2 a low jab, attack_3 a level lunge with a tip glint on f1. In w1 they read as one thrust three times. This is the main reason value hierarchy, animation and originality each rise half a point.
- Heavy now chambers properly: f0 draws the blade back past her hip (tip about (39,60)), which is the same anticipation the passed n8 rapier heavy f0 uses. f1 raises it clear above the hood. f2 steps further in.
- Heavy recovery now varies frame to frame: f4 tip about (114,53), f5 about (106,47), f6 angled up to about (94,35), f7 upright at about (80,24). In w1 the recovery frames were near-identical. This is now a readable return to guard.
- Heavy f2 tip glint sits at about x 125, closer to the right edge than in w1. However the passed n8 rapier heavy f2 places its glint in the same spot, so against calibration this is consistent, not a fault. I withdraw my w1 request to pull it in to x 118.
- Technical fit drops half a point because heavy f1's raised blade now runs to about y 1, one pixel from the top edge (check.md confirms it does not touch). The n8 heavy f1 holds the blade diagonally over the shoulder with plenty of headroom; hers is the riskiest silhouette in either set.

Not changed: the grey pommel stub below the hand (my w1 fix 3) is still there in several frames. Attack_1 f0 still points forward rather than chambering (my w1 fix 1, only partly addressed: the tip moved in from about x 80 to about x 73 and now angles up). Heavy f2 still has no thrust streak (my w1 fix 2), but since n8 does not have one either, I now treat that as optional.

Top 3 fixes:
1. **Heavy f1, blade headroom.** The vertical blade runs from the hand at about (70,28) to a tip at about (71,1). Shorten it by 4 to 5 px so the tip sits at y 5 or lower, or tilt it back over the shoulder (tip about (62,4)) to match the n8 heavy f1 diagonal. One pixel of margin leaves no room for a later palette or outline pass.
2. **Grey pommel stubs (heavy f0, f6, f7; attack_1 f0).** A 2 to 3 px grey cluster hangs below or behind the fist at about (71,54) in heavy f0, (69,55) in f6, (73,56) in f7 and (43,58) in attack_1 f0. At 1x it reads as a stray pixel cluster, not a pommel. Replace each with one clean outlined 2x2 pommel in the guard colour, or remove it.
3. **Attack_1 f0, anticipation.** The hilt sits at about (51,53) with the tip up and forward at about (73,43), so f0 to f1 reads as a lift and extend rather than a jab. Draw the hilt back to about (46,55) and drop the tip so it sits no further right than x 62 (for example tip about (60,50)). The rising jab then has a visible chamber to rise from.

---

## Cleaver

| Criterion | w1 | w2 |
|---|---|---|
| Palette | 8.5 | 8.5 |
| Silhouette | 7.0 | 8.0 |
| Technical fit | 8.5 | 8.5 |
| Outline | 8.0 | 8.0 |
| Pixel cleanliness | 7.5 | 8.0 |
| Light and form | 7.5 | 7.5 |
| Value hierarchy | 8.0 | 8.0 |
| Set consistency | 8.0 | 8.0 |
| Animation | 7.5 | 8.0 |
| Originality | 8.0 | 8.0 |
| **Mean** | **7.85** | **8.05** |

**Verdict: ships (8.05 against 8.0), marginally.** Both w1 readability faults are fixed. Light and form is now the weakest criterion.

What changed since w1:
- **Attack_1 f0 (my w1 blocking fix): fixed.** The head is now raised well clear of the hat at about x 51 to 66, y 11 to 25, with the haft running down to her fist and the hat outline untouched. The stray pixel above the hat is gone. The wind-up reads at 1x.
- **Heavy f1 hat merge: fixed.** The overhead head now sits at about x 64 to 75, y 8 to 23. There is a clear background gap above the hat peak (about y 26).
- **Heavy f2 smear tail: fixed.** The smear no longer reaches back into the hood, and a dark outline row now separates the smear's end from the head (about y 41).
- Heavy f3 now has contact ticks and f5 differs from f4. Recovery f4 to f7 now walks the head down, rotates it level, lifts it and returns it upright. That is readable, though f4 and f5 differ only by a small rotation.
- Not changed: the head shading. It is still essentially one mid-grey slab with a lighter left edge. Heavy f0 still reads as a brick laid across the cloak.

Top 3 fixes:
1. **Heavy f3, contact ticks are detached from the head.** The head stops at about x 73 to 88, y 56 to 68, roughly 7 to 8 px above the floor, but the two ticks sit on the floor line at about (78,76) and (99,76). The right tick is about 10 px past the head's leading corner. They read as loose specks rather than an impact. Either drop the head so its cutting edge touches about y 74 and centre the ticks either side of the contact point (about x 80 and x 90, y 72 to 75), or keep the head where it is and move the ticks to its leading edge (about (89,67) and (89,71)). Her staff heavy f4 puts the ticks around the lantern where it lands; match that.
2. **Head shading, all frames (most visible heavy f0, attack_1 f0, heavy f1).** Add a 1 px light cutting-edge strip along the blade edge and a 1 px dark spine on the opposite edge, as the passed n8 cleaver does. In heavy f0 the head (about x 48 to 61, y 51 to 62) sits over the green cloak with no internal value step and reads as a slab. The edge highlight alone would separate it.
3. **Heavy f4 versus f5, make the difference count.** The head moves from about x 73 to 89, y 58 to 70 (f4) to about x 74 to 90, y 55 to 68 (f5), which at 1x reads as a 1 to 2 px jitter rather than a beat. Either hold f4 as the settle and lift f5 by 4 to 5 px so the head is clearly rising (about y 50 to 63), or rotate the head by a further 15 to 20 degrees in f5. That gives recovery a visible path, as her staff f4 to f5 has.

---

## Summary

| Weapon | w1 mean | w2 mean | Verdict |
|---|---|---|---|
| Rapier | 8.00 | 8.10 | Ships |
| Cleaver | 7.85 | 8.05 | Ships (marginal) |

Both weapons now clear the bar. The cleaver's w1 blocking fault, the missing weapon in attack_1 f0, is resolved. Neither weapon has a blocking issue. The fixes above are recommended polish. Rapier heavy f1 headroom and cleaver heavy f3 ticks are the two I would do first.
