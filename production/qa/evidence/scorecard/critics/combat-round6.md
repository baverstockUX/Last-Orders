# Critic verdict: combat readability and dice tray, round 6

Critic: senior art critic (demanding pass). Date: 2026-12-08.
Inputs: `design/art/art-bible.md` 4.1, 4.3, 4.5, 4.6 and 7; every PNG in
`production/qa/evidence/scorecard/round6/combat/` (full captures, close crops,
`tell_rhythm_strip.png`, `tell_rhythm_frames/frames.jsonl`), the capture JSONs (luminance
ratios), the round 6 note `design/gdd/scorecard/combat-art-round6.md`, and the round 5 verdict
`critics/combat-round5.md`. Pixel colours were sampled from the captures (2x, 1280 x 720).
Scored on four axes (0 to 10): **R**eadability, **M**ood, **P**alette and colour meaning,
Po**l**ish. Overall is the mean of the four. 8 means shippable for a polished indie game.
Everything under 8 has fixes below. Out of scope: marks baked into boss sprites.

## Summary

| # | Element | R | M | P | L | Overall | R5 | Verdict |
|-:|:-|-:|-:|-:|-:|-:|-:|:-|
| 1 | Room lighting | 8 | 8 | 7 | 8 | **7.8** | 7.8 | Fix (close) |
| 2 | Figure rim light and contrast | 8 | 7 | 7 | 7 | **7.3** | 8.0 | Fix (regressed) |
| 3 | Tell rims and rhythm | 9 | 8 | 7 | 8 | **8.0** | 7.8 | Ship |
| 4 | Tell glyphs | 7 | 8 | 7 | 8 | **7.5** | 7.8 | Fix (charge chevrons) |
| 5 | Archer aim line and hero brackets | 9 | 8 | 8 | 8 | **8.3** | 8.3 | Ship |
| 6 | Moth drop arc and landing ring | 9 | 8 | 8 | 8 | **8.3** | 7.8 | Ship |
| 7 | Off-screen edge arrow | 8 | 8 | 8 | 8 | **8.0** | 8.0 | Ship |
| 8 | Camera framing | 9 | 8 | 8 | 8 | **8.3** | 8.0 | Ship |
| 9 | Key hint strip | 9 | 8 | 9 | 8 | **8.5** | 8.0 | Ship |
| 10 | Dice tray, normal face | 9 | 8 | 8 | 8 | **8.3** | 8.3 | Ship |
| 11 | Natural 20 and crit glint | 9 | 8 | 9 | 9 | **8.8** | 8.5 | Ship |
| 12 | Natural 1, "GLANCE" | 8 | 8 | 8 | 8 | **8.0** | 8.0 | Ship |
| 13 | Luck reroll frame and Luck ring | 8 | 8 | 8 | 7 | **7.8** | 7.8 | Fix (crowding) |
| 14 | Tray at 150 % (crowded, pad) | 8 | 8 | 8 | 8 | **8.0** | 8.0 | Ship |
| 15 | Tray in live play (1x) | 8 | 8 | 8 | 8 | **8.0** | 8.0 | Ship |

**11 of 15 at 8 or above** (round 5: 10). Mean **8.03** (round 5: 7.98). No axis below 7.

What landed, and landed exactly: the enemy swing crescent samples `#B2322F` rim and `#F1CE8C`
core with a notched tail (F3 and Straw, within 1 step of the hex); the imminent pulse runs F4 x4,
F3 x4, F4 x4 (frames 22 to 33) and releases on frame 34; the archer's bow openings stay dark; the
cask hall floor pool is warm Honey bands with no pink; the moth ring is a flat F3 `#B3322F` bar with
Ink edge and closing ticks, and the rise dots read as a dotted path, not embers; the Champion's
sweep bar is exact F3 with Ink edge and upward ticks every 16 px; `act3_boss.json` now counts the
Champion; the hint strip is opaque Soot `#1C1622` with Candle `#F4EDE1` labels; the d20 keeps its
hexagon while tumbling; the crit glint star is finally captured.

What holds four under 8: the hero light fix overshot (pastel hero, clipped enemy tops in Spark
yellow, hero under 3:1 in one shot), the charge chevrons were moved to the floor but went dim,
lighting-driven off-palette colours around the room, and the Luck ring crowding the tray frame.

## Top fixes (priority order)

1. **Hero gain flattens the hero and lights enemies in crit colours (element 2).** With
   `hero_gain` 3.3 the hero's shirt is a flat slab of Candle N8 plus clipped `#F4EDAA` (about 1080
   px at 2x in `act1_fight`, no shading left), the Steel C3 tunic renders `#69B4E1` sky blue and
   the hair `#9D7EC5` lavender: the Newcomer reads pastel, not candle-lit. Worse, the hero light
   lifts enemy tops: the Grunt's back samples `#F8E773` (next to Spark F6, the natural-20 colour)
   with a near-white `#FFF8FD` top rim (`grunt_release_close`, `grunt_tell`), and the moth's belly
   samples `#FFF8FD` (`moth_tell_moth_close`). By 4.3 Spark and Candle on an enemy body mislead.
   Lower `hero_gain` until the shirt keeps its N7/N8 two-step shading and the tunic stays in the
   C ramp; cap the hero light's contribution on enemy sprites at the act rim colour (Bone N7 in
   Act 1). And `grunt_tell.json` gives the hero 2.91:1, under the 4.5 floor of 3:1; that frame
   needs the hero's Ink outline and Straw rim to survive the dark halo of the candle pool.
2. **Charge chevrons are now on the floor but read as dried blood (element 4).** In
   `fight_mixed_charge` the trail samples `#641F21` and `#782324`, between Wine F1 and Blood F2,
   about 1.6:1 against the floor behind it. It is the weakest hostile mark in the game. Draw it
   unshaded in F3 `#B3322F` with the Ink edge, as the moth ring and the sweep bar already are
   (both sample exact F3), and let it pulse to F4 on the imminent beat like the rims.
3. **Tell rims are drawn lit, so one meaning has two reds (element 3, ship but fix).**
   `frames.jsonl` logs `b3322f` and `e0602f`, but on screen the wind-up rim samples `#F24141` and
   the imminent rim `#FF7D41` (`grunt_tell`, `f24`, `archer_tell_close`, moth); Act 3 shows
   `#EA3B3B`. The moth's heart is `#F24141` too, while the ground ring beside it is true
   `#B3322F`. Apply the `smear_gain` treatment (or unshaded draw) to tell rims, glyphs and the
   heart so every hostile mark samples F3 or F4. The Candle flash also samples pure `#FFFFFF`
   (`f00`, `f01`), not Candle N8 `#F4EDE1`.
4. **Off-palette lights around the room (element 1).** The arena gate bars on the left of every
   room sample pinkish white `#F8D2D8` to `#F2CED6` and glow brighter than anything but the HUD; the
   candle wax is pure `#FFFFFF`; moss drips inside the warm pool sample `#DFD15C`, close to Spark;
   in `act2_fight` the hero's warm light leaves a sour olive slab on the cold floor (x 40 to 360),
   against 4.4's cold Act 2 key. Quantise gate bars to Pewter N6 / Bone N7, wax to Candle N8, keep
   drips at or under M6 `#DCD98E`, and tint the hero light on Act 2 floors from Straw, not a lift.
   The warm-to-cold floor seam under the cask hall pool is a hard vertical step; let the outer band
   end on a tile joint.
5. **Luck ring crowds the tray (element 13).** In `tray_luck_reroll_ring_close` and
   `tray_luck_reroll_frame_close` the three horseshoe pips sit on top of the oak top rail, the
   ring's left arc nearly touches the inner frame, and its right arc butts "Next". Give the die
   slot 4 px more height (or drop the pips 4 px inside the panel) and 2 px more gap to the label.
   The tumble frame still ends in a flat white wedge at the base of the die; shade it Bone N7.

## Per-element notes and fixes

### 1. Room lighting: 7.8
Good: the cask hall floor pool is now warm Honey bands (`#CB925C`, `#B58466`), no pink, no
clipped drips; lips stay exact M5 over M4; Act 3 keeps its gold key over velvet. Fixes: top fix 4.

### 2. Figure rim light and contrast: 7.3 (regressed from 8.0)
Enemies all 3.77:1 or more; the Champion is now measured (3.77 and 5.05). Hero ratios 3.05 to
5.98 except 2.91 in `grunt_tell`. Fixes: top fix 1. Carried polish: the elite's 1 Hz Gold pulse
still shows in one frame only, and in `act1_elite` the Gold rim on the brute is hard to find under
its lit Lichen-yellow top; the rats and hound at the right of that shot are near-black on near-black.

### 3. Tell rims and rhythm: 8.0 (ship)
Both carried faults are fixed exactly: the release arc is F3 around Straw with a notched tail, and
the imminent beat is even and ends on a full light beat. Fix soon: top fix 3.

### 4. Tell glyphs: 7.5
"!" on its plate, archer reticle above the bar, moth down chevrons clear of the head, the heart now
a round dot (no more crosshair). Fix: top fix 2. Also the heart's highlight reads yellow, not
Flame F4; make it one F4 pixel as the note says.

### 5. Archer aim line and hero brackets: 8.3 (ship)
Solid F4 line, dashed F3 for the far archer, brackets with count pips. Carried polish (third
round): in `far_archer` the near archer's reticle floats on its aim line about 25 px ahead of and
above the archer instead of over its head. In `offscreen_tell` the hero's lower brackets slip under
the hint strip; clamp brackets above the strip.

### 6. Moth drop arc and landing ring: 8.3 (ship)
The ring is a ground mark now: flat, exact F3, Ink edge, closing ticks. The dotted rise path is
readable and the banner no longer crosses it. Polish: the moth body clips (top fix 1); the ring is
wider than the hero by about 2x and reads a little like a rail; trimming it to the landing
footprint would tighten it.

### 7. Off-screen edge arrow: 8.0 (ship)
Soot plate, Ink edge, exact F4 `#E0602F` triangle, reticle. Still no capture of the plate stepping
in past a half-visible body.

### 8. Camera framing: 8.3 (ship)
The Champion is whole and centred, the unexplained chest X is gone, exterior stone fills the
overscan. Carried: the hero in `fight_mixed_charge` still stands against the gate bars.

### 9. Key hint strip: 8.5 (ship)
Opaque Soot, Candle labels, Dusk keycaps, Ink edge; reads over water and stone alike. Polish: it
covers the hero's lower brackets near the floor (see 5).

### 10. Dice tray, normal face: 8.3 (ship)
Clean "13", hexagon, good plate. The 16 px Reroll horseshoe now carries nail holes and reads as a
horseshoe, not a "U".

### 11. Natural 20 and crit glint: 8.8 (ship)
Gold and Spark die, "20" in the face, 8-ray burst, "CRIT" in Gold, and the four-point Candle star
with Gold halo is caught in `tray_crit_glint_close`. Best element in the lane.

### 12. Natural 1, "GLANCE": 8.0 (ship)
`tray_natural_one` finally shows the cracked Pewter 1 with "GLANCE". Polish: the Ink "1" and the
crack merge into one dark blob at 1x; put the crack beside the numeral's stem, not through its
flag. `tray_one_glance` still shows a blank Bone die with "Next"; rename or drop that capture so it
is not mistaken for the natural-1 evidence.

### 13. Luck reroll frame and Luck ring: 7.8
Hexagon held through the tumble, pips are true horseshoes now, reduced motion keeps full value.
Fix: top fix 5.

### 14. Tray at 150 %: 8.0 (ship)
Legible and well spaced inside the plate. Carried twice: in `tray_hud150_crowded` the plank at
y 300 still runs into the tray's right frame; nudge the tray or let the plank pass behind it.

### 15. Tray in live play: 8.0 (ship)
Quiet, on its plate, legible at 1x. Carried twice: in `tray_spent_one_in_play` the hound's red
health bar is drawn across the hero's waist; draw enemy bars beneath the hero or offset them.
