# Critic verdict: combat readability and dice tray, round 8

Critic: senior art critic (demanding pass). Date: 2026-12-08.
Inputs: `design/art/art-bible.md` 4.1, 4.3, 4.5, 4.6 and 7; every PNG in
`production/qa/evidence/scorecard/round8/combat/` (27 full captures and their close crops), the
capture JSONs (luminance ratios), the round 8 note `design/gdd/scorecard/combat-art-round8.md`,
the round 7 verdict `critics/combat-round7.md`, and the round 7 captures for side-by-side
regression checks. Pixel colours were sampled from the captures (2x, 1280 x 720) with PIL and
matched to the nearest palette entry. Where the note and the pixels disagree, the pixels win.
Scored on four axes (0 to 10): **R**eadability, **M**ood, **P**alette and colour meaning,
Po**l**ish. Overall is the mean of the four. 8 means shippable for a polished indie game.
Everything under 8 has fixes below. Out of scope: marks baked into boss sprites (the Champion's
gold epaulette and buttons carry Spark highlights; that is sprite art, not this lane).

## Summary

| # | Element | R | M | P | L | Overall | R7 | Verdict |
|-:|:-|-:|-:|-:|-:|-:|-:|:-|
| 1 | Room lighting | 8 | 8 | 8 | 8 | **8.0** | 8.0 | Ship |
| 2 | Figure rim light and contrast | 7 | 8 | 9 | 7 | **7.8** | 7.8 | Fix (hurt ghost) |
| 3 | Tell rims and rhythm | 9 | 8 | 9 | 8 | **8.5** | 8.5 | Ship |
| 4 | Tell glyphs and hazards | 8 | 8 | 8 | 8 | **8.0** | 8.0 | Ship (fix soon) |
| 5 | Archer aim line and hero brackets | 9 | 8 | 9 | 8 | **8.5** | 8.0 | Ship |
| 6 | Moth drop arc and landing ring | 9 | 8 | 8 | 8 | **8.3** | 8.3 | Ship |
| 7 | Off-screen edge arrow | 8 | 8 | 9 | 8 | **8.3** | 8.0 | Ship |
| 8 | Camera framing | 9 | 8 | 8 | 8 | **8.3** | 8.3 | Ship |
| 9 | Key hint strip | 9 | 8 | 9 | 9 | **8.8** | 8.5 | Ship |
| 10 | Dice tray, normal face | 9 | 8 | 8 | 8 | **8.3** | 8.3 | Ship |
| 11 | Natural 20 and crit glint | 9 | 8 | 9 | 9 | **8.8** | 8.5 | Ship |
| 12 | Natural 1, "GLANCE" | 8 | 8 | 8 | 8 | **8.0** | 8.0 | Ship |
| 13 | Luck reroll frame and Luck ring | 9 | 8 | 8 | 8 | **8.3** | 8.3 | Ship |
| 14 | Tray at 150 % (crowded, pad) | 9 | 8 | 8 | 9 | **8.5** | 8.3 | Ship |
| 15 | Tray in live play (1x) | 9 | 8 | 8 | 8 | **8.3** | 8.3 | Ship |

**14 of 15 at 8 or above** (round 7: 14). Mean **8.28** (round 7: 8.18). No axis below 7.
Element 2 is 7.75 exactly; it is shown as 7.8 and stays under the bar.

**Regression watch (the 14 already at 8+).** The tray region of every tray capture was compared
with round 7 side by side: die, numerals, ring, "GLANCE" plate and horseshoe are unchanged. Tells,
chevrons, moth ring and glyph colours sample the same hexes as round 7. No element at 8+ fell.

What landed, and landed exactly:
- **Boss cap.** The Cellar Warden in `act1_boss` has 0 px of `#FFFAFB` (round 7: 180 at this
  capture's scan) and its brightest pixel is now the rim, `#CABEB7` (Bone N7, 1 step off),
  816 px, 4 screen px thick on head and shoulders, which is 4.6.3's 2 px boss rim. Ratio 3.38.
  The Champion carries a V6 rim (`#EF8BB3`, 1 step off) and holds 3.00 and 4.00.
- **Aim lines.** Every red or orange in `archer_tell`, `far_archer`, `offscreen_tell` and
  `fight_mixed_charge` is `#B3322F`, `#E0602F` or the one-off `#DF5F2F` / `#B2322F`. No
  `#EA733D`, `#D33A3B`, `#E53E3E`, `#F24141` or `#FF7D41` in any capture.
- **Projectiles.** The arrow in `fight_mixed` is an F3 head and vanes, Bone shaft `#CBBFB8`, Ink
  edge, nothing else. The orb in `tray_spent_one_in_play` is Ink, F3 rim with four spikes, Ice C6
  core, Candle centre, Frost trail, all exact.
- **Fire patch.** F3 base bar with Ink ticks, F4 spikes rimmed F3, Spark tips, whole pixels; the
  only drift is the hurt vignette darkening it at the screen edge (`#B0312F`, `#D3582E`), as the
  note says.
- **Enemy health bars.** `#B3322F` over Wine `#4A1420` on Ink (`act1_elite`, live play).
- **Hero brackets.** In `offscreen_tell` the bracket Ink ends at y 669 and the strip starts at
  y 676: clear by 7 px. Carried four rounds, fixed.
- **Room.** No `#FFFFFF` in any room capture; the great cellar water glints sample Ice C6
  `#C2E3DC`; the Act 3 bottle highlight is Candle `#F3ECE0`.
- **Evidence.** `tray_crit_glint` now differs from `tray_loaded_20` and carries 64 Candle pixels
  against 12: the four-point star is on the die. The four close crops round 7 asked for are
  re-boxed on their subjects.

What holds element 2 under 8: both hurt captures this round land on the i-frame ghost frame, and
the ghost fails 4.5. What keeps several at exactly 8: floor spike traps and a white hit arc that
no round has yet reached.

## Top fixes (priority order)

1. **The hurt ghost drops the hero to 1.98:1 (element 2).** In `fight_mixed_charge` the JSON
   reads hero ratio **1.979** (round 7: 3.29) and the hero's brightest pixel is `#986E6E`; in
   `tray_spent_one_in_play` it is `#A59EA3`. Both have 0 px of Straw rim and no Ink outline:
   `player_animator.gd` sets the whole sprite to `BLINK_GHOST_ALPHA` 0.4 on blink-off frames, so
   the outline and rim fade with the fill. Round 7 caught the lit phase; round 8 caught the ghost
   phase, and half of every i-frame window looks like this. The hero is the one figure that must
   read at 3:1 on every frame, and most of all just after a hit. Keep the Ink outline and Straw rim
   at full alpha on ghost frames and ghost only the interior fill (or raise the ghost alpha until
   the hero ratio holds 3:1 in the ghost frame), then capture both blink phases for
   `fight_mixed_charge` and check the JSON for each.
2. **Floor spike traps are still a lit red with no Ink (element 4).** The trap strip in
   `act2_fight` (x 915 to 1050, y 604 to 622) is 550 px of `#DF4340`, and in `act3_fight`
   (x 579 to 1279, y 616 to 623) 459 px of `#EA3B3B`: neither is F3 nor F4, they sit straight on
   the dark floor with no Ink edge, and the base has no tick marks. Identical pixel counts in
   round 7 (not reported then). Give them the fire patch's treatment: F3 base bar on Ink with
   Ink ticks, spikes F3 with an Ink edge (F4 only on the trigger beat), unshaded.
3. **A pure white hit arc (element 15).** `tray_after_one_used` has 99 px of `#FFFFFF` at x 535
   to 551, y 600 to 612: the slash or hit spark on the hound's head (154 px in round 7, also
   missed). A player-owned effect is Candle or Straw by 4.3, never white. Clamp it to Candle N8
   at source, so the glancing-blow grey pass cannot lift it to white.
4. **Small room leaks (element 1).** The lit top edge of the shelf in `act1_boss` (x 640 to 959,
   y 270 to 271) is 640 px of `#F1E59E`, the pale yellow the note banned from the boss; draw the
   lip in the act's top-edge colour (Mould M5 or M6, as on the floors). The Act 2 hero halo is
   still a warm maroon (`#1E141D` beside the hero against cold `#091F24` stone); tint it from C1.
5. **Carried polish (elements 4, 6, 10, 12).** Move the moth's wick 2 px clear of its F3 heart
   (it still reads as a yellow highlight); add an imminent charge capture to show the F4 beat;
   trim the moth landing ring to the hero's footprint (still about three hero widths in
   `fight_mixed`); keep two dark nail pixels on each arm of the Reroll horseshoe at 1x (still a
   plain "U" in `tray_normal_13`); run the natural 1 crack beside the stem, not into the flag.

## Per-element notes and fixes

### 1. Room lighting: 8.0 (ship)
Water and bottle leaks gone exactly. Top fix 4 holds it at 8: one off-palette lip colour and
the Act 2 halo.

### 2. Figure rim light and contrast: 7.8 (fix)
The round 7 failure is fixed to the hex: the Warden no longer clips, its rim is Bone and 2 px,
and the Champion's rim is V6. Every ordinary enemy holds 3.07:1 or better (lowest the keg hound
in `act1_elite`). Every non-hurt hero reading is 3.38 to 5.83. The one fail is the hurt ghost
(top fix 1). P rises to 9 for the boss work; R and L fall to 7 for a hero at 1.98:1 with no
outline. Carried polish: the elite's 1 Hz pulse is still shown in one frame only.

### 3. Tell rims and rhythm: 8.5 (ship)
Unchanged and exact: F3 wind-up rim, F4 imminent, "!" in F3 on Ink, Candle flash. No regression.

### 4. Tell glyphs and hazards: 8.0 (ship, fix soon)
The fire patch is now a model hazard: bar, ticks, spikes, Spark cores, all on whole pixels.
Chevrons still exact F3 with Ink. Held at 8 by the floor spike traps (top fix 2) and the carried
wick and imminent-charge items (top fix 5).

### 5. Archer aim line and hero brackets: 8.5 (up from 8.0)
Near line solid F4, far line dashed F3, reticles F3 over the heads, brackets clear the strip.
Both round 7 fixes landed. Polish: the far dashes alternate red and Ink so densely near the hero
that, at 1x, they read as a darker second line; lengthen the Ink gaps.

### 6. Moth drop arc and landing ring: 8.3 (ship)
Drop is an F3 rim round a Honey core with an F4 point; the ring is F3 on Ink with ticks. Ring
width carried (top fix 5).

### 7. Off-screen edge arrow: 8.3 (up from 8.0)
Soot plate, Ink edge, F4 triangle and reticle, and now an F4 line behind it: every pixel of the
mark is palette. Still no capture of the plate stepping in past a half-visible body.

### 8. Camera framing: 8.3 (ship)
Sound. Carried: in `fight_mixed` the moth hangs over the grunt and the pair read as one shape at
1x; in `fight_mixed_charge` the hero still stands against the gate bars.

### 9. Key hint strip: 8.8 (up from 8.5)
Opaque Soot, Candle labels, Dusk keycaps, and nothing of the hero's under it any more.

### 10. Dice tray, normal face: 8.3 (ship)
Unchanged. Horseshoe nail holes carried (top fix 5).

### 11. Natural 20 and crit glint: 8.8 (up from 8.5)
Recaptured as asked: Gold and Spark die, "20" in the face, 8-ray burst, "CRIT", and now the
four-point Candle star on the upper face. Every rule in 4.3's crit row is visible in one frame.

### 12. Natural 1, "GLANCE": 8.0 (ship)
Cracked Pewter die and the Pewter word, crop now whole. Crack still touches the "1"'s flag
(top fix 5).

### 13. Luck reroll frame and Luck ring: 8.3 (ship)
Identical to round 7 in the tray region. No regression.

### 14. Tray at 150 %: 8.5 (up from 8.3)
The re-boxed crops finally show the tray: at 150 % the horseshoe's nail holes, the Pewter second
die and the "LT" pad glyph all read. Well spaced.

### 15. Tray in live play: 8.3 (ship)
The orb and the enemy bar are now palette-exact, which would lift P, but the white hit arc
(top fix 3) and the hurt ghost beside the tray (top fix 1) hold it at 8.
