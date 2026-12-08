# Critic A2: Hedge Witch in-hand strips, round w1 (rapier, cleaver)

Bar: 8.0 mean. Calibration: Newcomer n8 closeups (rapier and cleaver attack_1), her own staff strips.

Evidence viewed: rapier_4x, cleaver_4x, closeup attack_1 and heavy part1 for both weapons, n8 attack_1 closeups for both weapons, act1_held for both weapons, check.md. Not viewed (tool budget): heavy part2 closeups, attack_2 and attack_3 closeups, hit-frames_8x, raw strips at pixel level, art bible section 5.4. I had no pixel-reading tool, so coordinates are estimated from the 6x closeups (about 5.2 screen px per art px) and are good to roughly +/-2 px. Cell-local, 128x80, frames 0-based.

check.md: all 8 strips 20 colours, 0 off-palette, binary alpha, 0 opaque pixels on the left, right or top edges. No technical faults.

Evidence-sheet note (not a scoring fault): in both 4x sheets the staff rows are labelled "shortsword attack_1", "shortsword heavy" and so on. The generator is labelling her staff base as the Newcomer's shortsword. Fix the label before the next round so reviewers are not misled.

---

## Rapier

| Criterion | Score |
|---|---|
| Palette | 8.5 |
| Silhouette | 8.0 |
| Technical fit | 9.0 |
| Outline | 8.0 |
| Pixel cleanliness | 8.0 |
| Light and form | 7.5 |
| Value hierarchy | 7.5 |
| Set consistency | 8.5 |
| Animation | 7.5 |
| Originality | 7.5 |
| **Mean** | **8.00** |

**Verdict: ships, but only just (8.00 against an 8.0 bar).** The fixes below are strongly recommended rather than blocking.

What works: the blade-and-guard construction matches the passed Newcomer rapier, including the light edge line and the cup-guard ring. The lunge poses from her rig suit a thrust weapon well, and the extended hit frames (attack_1 f1, heavy f2) read cleanly at 1x over the Act 1 brick and the lattice grille. Her back hand rests at the satchel without fighting the cloak. The heavy f2 tip glint is a good, restrained accent. The Newcomer rapier attack_1 also has no smear, so the lack of a smear in attack_1 and attack_2 is consistent with the passed set.

What holds it at the bar: a 1 to 2 px blade against a body that was designed around a long staff with a glowing lantern loses visual weight. Next to her staff strips, where every hit frame has an arc or a lantern flare, the rapier hits feel quiet. Attack_1 f0 also loses the anticipation the Newcomer version has.

Top 3 fixes:
1. **attack_1 f0, anticipation.** The blade already points forward at the waist (hilt about (51,52), tip about (80,52)), so f0 to f1 reads as a slide rather than a thrust. The passed Newcomer f0 chambers the blade low and back. Pull the hilt back to about (44,54) and angle the tip down and back to about (22,72), or at least shorten the forward reach so the tip sits no further right than x=62.
2. **heavy f2, value punch on the hit frame.** The only effect is the cross glint at the tip, about (122,50). Add a short 2 to 3 line thrust streak in the light smear colour behind the guard, about x 70 to 88, y 48 to 52 (same language as her staff attack_3 f1 speed lines), so the heavy reads as heavier than attack_1 f1. Also pull the glint in to x of about 118 so its arms do not finish 5 px from the cell's right edge.
3. **heavy f1, raised guard.** The vertical blade (about x 73, y 16 to 46) is a 1 px line with a grey pommel stub below the hand at about (74,52). Give the blade a 2 px core for y 20 to 40 with the edge highlight on the lit side, and check the pommel stub: it reads as a stray grey pixel cluster rather than a pommel. One clean outlined 2x2 pommel would fix it.

---

## Cleaver

| Criterion | Score |
|---|---|
| Palette | 8.5 |
| Silhouette | 7.0 |
| Technical fit | 8.5 |
| Outline | 8.0 |
| Pixel cleanliness | 7.5 |
| Light and form | 7.5 |
| Value hierarchy | 8.0 |
| Set consistency | 8.0 |
| Animation | 7.5 |
| Originality | 8.0 |
| **Mean** | **7.85** |

**Verdict: does not ship (7.85 against 8.0).** One blocking readability fault, plus two form issues.

What works: the smears (attack_1 f1, attack_2 f1, attack_3 f1, heavy f2) use the same arc language and colours as her staff and the passed Newcomer cleaver, and they read very well in the held Act 1 panels. The chunky rectangular head is a good contrast with her slim silhouette and reads clearly as a cleaver at 1x. The hit-frame poses sit naturally with her lunge.

Top 3 fixes:
1. **attack_1 f0, the weapon is missing (blocking).** In the Witch's f0 the cleaver is fully hidden behind her head and hat. The only trace is a single stray pixel above the hat at about (49,25). The Newcomer f0 shows the head clearly raised behind the shoulder. Raise the cleaver so the head clears the hat outline, about x 40 to 54, y 12 to 24, with the haft running down to the hand. Or bring it forward of the body at chest height. Either way the wind-up has to show the weapon, and the stray pixel has to go.
2. **heavy f1, the head merges with the hat.** The overhead cleaver head (about x 47 to 60, y 20 to 30) sits directly over the hat's peak and drooping tip, and the two shapes fuse into one grey-green lump. Move the head up and back about 4 to 6 px (to about x 42 to 55, y 14 to 24) so a 1 px background gap separates it from the hat outline. Or rotate it so the blade edge points back rather than down over the hat.
3. **Flat head shading (heavy f0, heavy f1, attack_1 f2 and f3).** The head is close to one flat mid-grey slab. In heavy f0 (about x 48 to 60, y 51 to 61) it reads as a brick laid across the cloak. The Newcomer cleaver carries a light cutting-edge strip along the bottom edge and a darker spine. Add a 1 px light edge on the cutting side and a 1 px dark spine on each head, matching the n8 cleaver. In heavy f2, also separate the near-white head (about x 76 to 89, y 42 to 52) from the smear's end by putting at least 1 px of outline between them. At present the head and smear merge, and the merge is more noticeable on her than on the Newcomer because the smear runs over her pale hat outline.

---

## Summary

| Weapon | Mean | Verdict |
|---|---|---|
| Rapier | 8.00 | Ships (marginal) |
| Cleaver | 7.85 | Does not ship; fix attack_1 f0 first |
