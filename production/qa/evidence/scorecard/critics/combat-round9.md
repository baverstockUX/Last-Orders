# Critic verdict: combat readability and dice tray, round 9

Critic: senior art critic (demanding pass). Date: 2026-12-08.
Inputs: `design/art/art-bible.md` 4.1, 4.3, 4.5, 4.6 and 7; every PNG and JSON in
`production/qa/evidence/scorecard/round9/combat/` (9 full captures, 9 close crops), the round 9
note `design/gdd/scorecard/combat-art-round9.md`, the round 8 verdict `critics/combat-round8.md`
and the round 8 captures for side-by-side regression checks. Every image was looked at; pixel
colours were sampled with PIL from the 2x captures (1280 x 720) and matched to the nearest palette
entry. Where the note and the pixels disagree, the pixels win.
Scored on four axes (0 to 10): **R**eadability, **M**ood, **P**alette and colour meaning,
Po**l**ish. Overall is the mean of the four. 8 means shippable for a polished indie game.
Out of scope as before: marks baked into boss sprites.

## Summary

| # | Element | R | M | P | L | Overall | R8 | Verdict |
|-:|:-|-:|-:|-:|-:|-:|-:|:-|
| 1 | Room lighting | 8 | 8 | 9 | 8 | **8.3** | 8.0 | Ship |
| 2 | Figure rim light and contrast | 9 | 8 | 8 | 8 | **8.3** | 7.8 | Ship |
| 3 | Tell rims and rhythm | 9 | 8 | 9 | 8 | **8.5** | 8.5 | Ship (not re-evidenced) |
| 4 | Tell glyphs and hazards | 8 | 8 | 9 | 8 | **8.3** | 8.0 | Ship (polish) |
| 5 | Archer aim line and hero brackets | 9 | 8 | 9 | 8 | **8.5** | 8.5 | Ship |
| 6 | Moth drop arc and landing ring | 9 | 8 | 8 | 8 | **8.3** | 8.3 | Ship (not re-evidenced) |
| 7 | Off-screen edge arrow | 8 | 8 | 9 | 8 | **8.3** | 8.3 | Ship (not re-evidenced) |
| 8 | Camera framing | 9 | 8 | 8 | 8 | **8.3** | 8.3 | Ship |
| 9 | Key hint strip | 9 | 8 | 9 | 9 | **8.8** | 8.8 | Ship |
| 10 | Dice tray, normal face | 9 | 8 | 8 | 8 | **8.3** | 8.3 | Ship (not re-evidenced) |
| 11 | Natural 20 and crit glint | 9 | 8 | 9 | 9 | **8.8** | 8.8 | Ship (not re-evidenced) |
| 12 | Natural 1, "GLANCE" | 8 | 8 | 8 | 8 | **8.0** | 8.0 | Ship (polish) |
| 13 | Luck reroll frame and Luck ring | 9 | 8 | 8 | 8 | **8.3** | 8.3 | Ship (not re-evidenced) |
| 14 | Tray at 150 % (crowded, pad) | 9 | 8 | 8 | 9 | **8.5** | 8.5 | Ship (not re-evidenced) |
| 15 | Tray in live play (1x) | 9 | 8 | 9 | 8 | **8.5** | 8.3 | Ship |

**15 of 15 at 8 or above** (round 8: 14). Mean **8.37** (round 8: 8.28). No axis below 8.

**Evidence gap.** The round 9 folder holds 9 full captures, not the round 8 set: `act1_fight`,
`act1_elite`, `act3_boss`, `act3_boss_after_intro`, `archer_tell`, `far_archer`, `offscreen_tell`,
`moth_tell`, `grunt_tell`, `fight_mixed` and every dice tray bench shot (`tray_normal_13`,
`tray_crit_glint`, `tray_loaded_20`, `tray_natural_one`, `tray_luck_reroll_*`, `tray_hud150_crowded`,
`tray_colourblind_text150_pad` and the rest) are missing. Elements marked "not re-evidenced" keep
their round 8 score because nothing seen contradicts it, not because round 9 proves it. This round
made the swing trail and the whole CombatFx layer unshaded, which touches the tell flash, the moth
drop and the crit burst: recapture the full set before the next round or those scores lapse.

**Regression watch (the 14 at 8+ in round 8).** Where round 9 re-shot a frame, the marks were
compared with round 8 side by side. The hint strip in `act1_boss` is pixel-identical; the tray in
`tray_spent_one_in_play` differs by 9 px (the level readout); in `fight_mixed_charge` the camera
zoom moved slightly (1.083 to 1.091), so whole-frame diffs are positional, but the aim line,
reticle, brackets, chevrons, fire patch and edge plate look the same and sample the same hexes
(`#B3322F` 3,657 px, plus the `#B2322F` one-off and the hurt vignette's darker F3 at the screen
edge). The Loan Shark's tell in `act3_fight` keeps its F3 rim and "!". No element fell.

What landed, and landed exactly:
- **Hurt ghost (top fix 1).** `fight_mixed_charge_blink_ghost` hero ratio **3.528** (round 8:
  1.979), `_blink_lit` 3.428, default 3.377. On the ghost frame the hero carries 560 px of Straw
  (`#ECC687` / `#E6BE82`, W6 under the warm hero light) round the whole silhouette, and almost half
  of the ring's outer neighbours are Ink or Ink-dark; the interior fill is faded. The same holds in
  `tray_spent_one_in_play_blink_ghost` (516 Straw px, 358 Ink neighbours). The hero now reads as a
  lit outline with a faded body on both phases: the round 8 failure is gone.
- **Spike traps (top fix 2).** Act 2 (x 915 to 1050, y 606 to 623) and Act 3 strips are only
  `#B3322F` F3 and `#0E0A12` Ink: 1,422 and 918 F3 px, 0 px of `#DF4340` or `#EA3B3B`. Base bar
  with Ink ticks between teeth, teeth edged in Ink, flat and whole-pixel.
- **White hit arc (top fix 3).** 0 px of `#FFFFFF` in every round 9 capture (round 8
  `tray_after_one_used`: 99). The glancing swing now samples a washed Bone grey (`#B4ACAC`) and
  the brightest pixel near the hit is the hero's lit Straw rim.
- **Shelf lip (top fix 4).** `act1_boss` y 270 to 271, x 640 to 959: 640 px of `#B7B154`, Mould
  M5 one step off; 0 px of `#F1E59E`.
- **Act 2 halo (top fix 4).** The region round the hero now samples `#09171B`, `#08191D` and
  `#0C131A` (T1 within 1 to 5 steps); the warm maroon `#1E141D` is gone. Cold shadow on cold stone,
  as 4.4 asks for Act 2.

## Remaining fixes (none blocking; priority order)

1. **Recapture the full round 8 set** (see Evidence gap). Without it, eight elements are carried,
   not judged.
2. **Spike teeth are blunt (element 4).** Each tooth is a stepped column (3 px nub on a 9 px
   shaft on a 12 px foot at 2x), which reads as crenellations or candle stubs, not points. 4.3
   asks for a "spiky or jagged edge". Taper each tooth to a 1 px tip over 3 to 4 steps (1, 3, 5 px
   wide), keep the Ink edge and ticks, and show the F4 trigger beat in one capture.
3. **Ghost ring runs under the figure (element 2).** On the ghost frame the Straw ring also lines
   the soles, the underside of the arms and the crotch, which breaks 4.6.1 (key light from the
   top) and 4.6.3 (rim on top and outer edges). It reads, so it ships, but drop Straw on downward
   facing edges and leave them Ink, or amend 4.6 to name the hurt ghost as an all-round rim.
4. **Act 1 boss bottle glints (element 1).** 40 px of `#D4EFF5` on the shelf bottles (x 904 to 907,
   y 252 and the like): off palette, unchanged since round 8 and missed then. Draw them Ice C6
   `#C2E3DC` or Candle, as the Act 3 bottle was fixed. The plank row under the lip
   (`#C9BB5D`, 128 px) is lit M5 drifting 17 steps; acceptable as runtime light, but note it.
5. **Carried polish (elements 4, 6, 8, 10, 12).** Moth wick 2 px clear of its F3 heart; imminent
   charge capture; landing ring trimmed to the hero's footprint; two dark nail pixels per arm on
   the Reroll horseshoe at 1x (the in-play tray still shows a plain "U"); natural 1 crack clear of
   the "1"'s flag; hero still stands against the gate bars in `fight_mixed_charge`.
6. **Observations outside this lane (not scored).** The damage-taken numerals ("-3", "-11") are
   F3 over dark stone, which 4.3's hostile text amendment puts at 2.9:1; set them in Flame F4 with
   the Ink edge. The "Wits save ... FAILED" toast in `act1_boss` is caught mid-fade: its plate is
   gone, so "FAILED" (`#663223`) sits on the candle pool at under 2:1. Keep the Soot plate opaque
   until the text has gone, or fade plate and text together. Both unchanged since round 8.

## Per-element notes

### 1. Room lighting: 8.3 (up from 8.0)
Lip and halo fixed to the hex; no white anywhere; the hanging lamp's 4 px of `#FFFFB8` is a light
source and allowed. P rises to 9. Held under 8.5 by the bottle glints (fix 4).

### 2. Figure rim light and contrast: 8.3 (up from 7.8)
Hero 3.38 to 5.86 across every capture and both blink phases; enemies 3.23 (keg hound, ghost
capture) to 5.52. Boss rim unchanged (`#CABEB7`, 816 px). R to 9 for a hero who reads on every
frame. P stays 8 for the all-round ghost ring (fix 3).

### 3. Tell rims and rhythm: 8.5 (hold)
The Loan Shark's F3 rim and "!" in `act3_fight` match round 8. No strip recaptured.

### 4. Tell glyphs and hazards: 8.3 (up from 8.0)
Spikes now palette-exact F3 and Ink with ticks, so P rises to 9. Shape (fix 2) and carried items
keep R and L at 8.

### 5. Archer aim line and hero brackets: 8.5 (hold)
In `fight_mixed_charge` the line, reticle and brackets are unchanged and exact.

### 6. Moth drop arc and landing ring: 8.3 (hold, not re-evidenced)
Only the moth's idle body is in frame. `fight_mixed` and `moth_tell` were not recaptured.

### 7. Off-screen edge arrow: 8.3 (hold, not re-evidenced)
The edge plate in `fight_mixed_charge` matches round 8; `offscreen_tell` not recaptured.

### 8. Camera framing: 8.3 (hold)
Sound. Gate bars behind the hero carried (fix 5).

### 9. Key hint strip: 8.8 (hold)
Pixel-identical to round 8 in `act1_boss`.

### 10 to 14. Dice tray bench elements (hold, not re-evidenced)
No bench capture this round. The 1x tray in the in-play frames is unchanged; the horseshoe is
still a plain "U" (fix 5).

### 15. Tray in live play: 8.5 (up from 8.3)
The white hit arc is gone and the hurt ghost beside the tray now keeps its outline and rim. Orb
and enemy bar unchanged and exact. P rises to 9.
