# Critic verdict: combat readability and dice tray, round 7

Critic: senior art critic (demanding pass). Date: 2026-12-08.
Inputs: `design/art/art-bible.md` 4.1, 4.3, 4.5, 4.6 and 7; every PNG in
`production/qa/evidence/scorecard/round7/combat/` (full captures, close crops,
`tell_rhythm_strip.png`, `tell_rhythm_frames/` and `frames.jsonl`), the capture JSONs (luminance
ratios), the round 7 note `design/gdd/scorecard/combat-art-round7.md`, and the round 6 verdict
`critics/combat-round6.md`. Pixel colours were sampled from the captures (2x, 1280 x 720) with
PIL and matched to the nearest palette entry. Where a claim in the note and the pixels disagree,
the pixels win.
Scored on four axes (0 to 10): **R**eadability, **M**ood, **P**alette and colour meaning,
Po**l**ish. Overall is the mean of the four. 8 means shippable for a polished indie game.
Everything under 8 has fixes below. Out of scope: marks baked into boss sprites.

## Summary

| # | Element | R | M | P | L | Overall | R6 | Verdict |
|-:|:-|-:|-:|-:|-:|-:|-:|:-|
| 1 | Room lighting | 8 | 8 | 8 | 8 | **8.0** | 7.8 | Ship |
| 2 | Figure rim light and contrast | 8 | 8 | 7 | 8 | **7.8** | 7.3 | Fix (bosses) |
| 3 | Tell rims and rhythm | 9 | 8 | 9 | 8 | **8.5** | 8.0 | Ship |
| 4 | Tell glyphs | 8 | 8 | 8 | 8 | **8.0** | 7.5 | Ship |
| 5 | Archer aim line and hero brackets | 9 | 8 | 7 | 8 | **8.0** | 8.3 | Ship (fix soon) |
| 6 | Moth drop arc and landing ring | 9 | 8 | 8 | 8 | **8.3** | 8.3 | Ship |
| 7 | Off-screen edge arrow | 8 | 8 | 8 | 8 | **8.0** | 8.0 | Ship |
| 8 | Camera framing | 9 | 8 | 8 | 8 | **8.3** | 8.3 | Ship |
| 9 | Key hint strip | 9 | 8 | 9 | 8 | **8.5** | 8.5 | Ship |
| 10 | Dice tray, normal face | 9 | 8 | 8 | 8 | **8.3** | 8.3 | Ship |
| 11 | Natural 20 and crit glint | 9 | 8 | 9 | 8 | **8.5** | 8.8 | Ship (recapture) |
| 12 | Natural 1, "GLANCE" | 8 | 8 | 8 | 8 | **8.0** | 8.0 | Ship |
| 13 | Luck reroll frame and Luck ring | 9 | 8 | 8 | 8 | **8.3** | 7.8 | Ship |
| 14 | Tray at 150 % (crowded, pad) | 9 | 8 | 8 | 8 | **8.3** | 8.0 | Ship |
| 15 | Tray in live play (1x) | 9 | 8 | 8 | 8 | **8.3** | 8.0 | Ship |

**14 of 15 at 8 or above** (round 6: 11). Mean **8.18** (round 6: 8.03). No axis below 7.

**Regression watch (the 11 already at 8+).** No pixel regressed. Two scores moved down for
reasons outside the fix: element 11 because this round's `tray_crit_glint` missed the glint
(its tray pixels are identical to `tray_loaded_20`, 8 Candle pixels against 60 in round 6), and
element 5 because, with every other hostile mark now exact, its aim lines are the odd ones out
in colour (same pixels as round 6; round 6 did not sample them). Both stay at 8 or above.

What landed, and landed exactly:
- **Hero.** The Newcomer is in his own hues again: Straw rim samples exact `#F2CF8C`, tunic
  `#355E7D` (Steel C3 lifted 1.12), skin `#C5824C` over Tan, no clipped Candle slab, no sky-blue
  tunic, no lavender hair. Hero ratios 3.29 to 5.83 in every JSON; `grunt_tell` is now 3.42
  (was 2.91). The lowest, 3.29, is the hurt blink in `fight_mixed_charge`, still over 3:1.
- **Enemy cap.** The Grunt body samples Mould M2 to M5 (`#B9B156` top, `#B8B254` exact), no
  `#F8E773`, no `#FFF8FD`; the moth body has no near-white. Every non-boss enemy is 3.05:1 or
  better. In `act1_elite` the brute's Gold rim is finally findable (`#F6A03B`, 500+ px) with the
  crest pip above its bar, and the rats and hound now read off the floor.
- **Tells.** Rims sample `#B3322F` / `#B2322F` for the wind-up and `#DF5F2F` / `#E0602F` for the
  imminent beat in every capture and every rhythm frame (f02 to f33); the Candle flash in f00 and
  f01 samples exact `#F4EDE1` (no more `#FFFFFF`). "!" pulses with the rim.
- **Charge chevrons.** Exact `#B3322F` on a 1 px Ink edge, unshaded, 600 px at 2x in
  `fight_mixed_charge`; they read as the strongest floor mark in the frame, not dried blood.
- **Room.** Gate bars sample exact Pewter `#988C94` with Umbra and Ash; no `#FFFFFF` wax; floor
  drips peak at M5 `#B8B254`; the cask hall pool peaks at `#FABF88` (warm, not pink); the Act 2
  floor is cold blue (`#3B7198`, Damp C4) with no olive slab.
- **Tray.** Pips sit inside the panel, the ring clears the frame and "Next", the tumble ends in
  Bone shading, the plank at 150 % ends behind the plate's new 2 px Ink drop shadow, and in
  live play the hound's bar sits under its own feet instead of across the hero.
- **Archer reticle.** In `far_archer` the near archer's reticle now sits just over its head
  (carried three rounds, fixed).

What holds one under 8: the Act 1 boss still clips to near-white with a pale yellow rim, because
the note turns the light cap off for bosses. What keeps several at exactly 8: a second ring of
hostile marks (aim lines, projectiles, hazard, enemy health bars) that the F3/F4 pass did not
reach.

## Top fixes (priority order)

1. **Bosses still clip (element 2, the only element under 8).** The Cellar Warden in
   `act1_boss` carries 128 px of `#FFFAFB` on its head and a 1 px rim of `#F1E59E`, a pale
   Spark-yellow, instead of 4.6.3's boss rim: the act colour, Bone N7 `#CBBFB8` in Act 1, 2 px
   thick on head and shoulders. Identical pixel counts to round 6. By 4.3 near-white and Spark
   on an enemy body mislead, and the boss is the one enemy every player sees. Turn
   `enemy_light_cap` on for bosses with the act rim as the luma ceiling (Bone N7 in Act 1, V6 in
   Act 3), and draw the boss rim 2 px in that colour. The Croupier's Champion sits closer (pink
   V-ramp rim) but check its pale hand and rake tips the same way.
2. **The second ring of hostile marks is still lit, not palette (elements 5 and 4).** Every
   sample below is a third red or orange the bible does not own:
   - archer aim lines: near or imminent `#EA733D` (F4 plus light, about 26 off), far dashes
     `#D33A3B`, the charge-shot line `#E53E3E`. Draw them unshaded, `#E0602F` and `#B3322F`;
   - enemy projectiles: the arrow in flight in `fight_mixed` is `#FF4C45` tip, `#E07B45` shaft,
     `#FFFFFF` fletching, no Ink; the wisp orb in `tray_spent_one_in_play` and `tray_crit_glint`
     has a `#F24141` rim around a `#E0FFFF` / `#FFFFFF` core. By 4.3 a projectile is an F3 rim
     with a spiky edge around a palette core: give the arrow an F3 head and Ink edge with a Bone
     shaft, and the orb an F3 rim around an Ice C6 core with a Candle centre;
   - the fire spikes under the hero in `fight_mixed_charge` are soft alpha Flame and Straw
     (`#EB8B43`, `#DE7F40`) over a `#E63D3E` base: quantise the spikes to F4 with F6 tips (flame
     cores are allowed), rim them F3, and make the base bar exact F3 with tick marks;
   - enemy health bars fill `#F24141` with a `#FF7D41` end, the very colours round 6 struck from
     the rims: fill them Ember red F3 over Wine F1 (the player's bar is Blood over Wine).
3. **Hero brackets still slip under the hint strip (element 5, carried three rounds).** In
   `offscreen_tell` the lower brackets at y 668 to 685 are half covered by the strip, and they
   sit inside the floor tile. Clamp the bracket box's bottom to the strip's top minus 2 px.
4. **Evidence.** Recapture `tray_crit_glint` with an `--at` sweep until the four-point Candle star
   is on the die (the script itself notes the phase varies). Several close crops in `crops.py`
   now miss their subject after the tray and layout moves: `glance_word_close` cuts "GLANCE" in
   half, `tray_hud150_crowded_close` and `tray_colourblind_text150_pad_close` show the XP line,
   not the tray, and `act3_boss_sweep_close` shows only the floor ticks. Re-box them.
5. **Small palette leaks in the room (element 1, ship).** The water strip in the great cellar
   shows `#FFFFFF` glints (60 to 150 px per tray capture) and the Act 3 card room's wine bottle
   carries a `#FFFFFF` highlight (36 px): Ice C6 and Candle N8 respectively. The note's
   acceptance line "no #FFFFFF in the room" is not met until these go.

## Per-element notes and fixes

### 1. Room lighting: 8.0 (ship)
Gate bars, wax, drips and the Act 2 floor all fixed exactly (see above). The cask hall pool is a
warm three-band step with no pink; the transition tile into the purple stone (`#9B7775`) is
acceptable. Polish: top fix 5. In `act2_fight` the hero's contrast halo reads as a warm maroon
disc (`#1E141D`) on the cold teal wall (`#091F24`); tint it from C1 in Act 2 so it darkens
without warming.

### 2. Figure rim light and contrast: 7.8 (up from 7.3)
The hero and every ordinary enemy now pass, in palette, with rims in the right colours; this is
the round's big win. Fix: top fix 1. Carried polish: the elite's 1 Hz pulse is still shown in
one frame only.

### 3. Tell rims and rhythm: 8.5 (ship)
Round 6's fix soon is done to the hex: one meaning, two palette reds, Candle flash exact. The
release crescent stays F3 around Straw with a notched tail.

### 4. Tell glyphs: 8.0 (ship)
Chevrons fixed (exact F3, Ink edge, legible across the floor). The moth's down chevrons are F4
with Ink. The moth heart is F3 but its wick flame (`#F5A03B`, `#FDE179`) sits right against it
and still reads as a yellow highlight; move the wick 2 px clear of the heart or give the heart
its one F4 pixel on the far side. Only one charge frame is captured, so the F4 pulse on the
imminent beat is claimed, not seen: add an imminent charge capture. Hazard spikes: top fix 2.

### 5. Archer aim line and hero brackets: 8.0 (ship, fix soon)
Reticle placement fixed; dashed far line and solid near line still read at a glance. Fixes:
top fixes 2 and 3.

### 6. Moth drop arc and landing ring: 8.3 (ship)
Ring exact F3 with Ink and closing ticks; arc dots sample only F3 and F4; the falling drop is an
F3 rim around a Honey core. Polish carried: the ring is about twice the hero's width and reads a
little like a rail; trim it to the landing footprint.

### 7. Off-screen edge arrow: 8.0 (ship)
Soot plate, Ink edge, F4 triangle and reticle hold. The aim line that runs behind it is the
off-palette `#EA733D` (top fix 2). Still no capture of the plate stepping in past a half-visible
body.

### 8. Camera framing: 8.3 (ship)
Unchanged and sound. Carried: the hero in `fight_mixed_charge` still stands against the gate
bars.

### 9. Key hint strip: 8.5 (ship)
Unchanged: opaque Soot, Candle labels, Dusk keycaps; the gamepad set in the colourblind capture
reads as well. It still covers the hero's lower brackets (top fix 3).

### 10. Dice tray, normal face: 8.3 (ship)
Die 4 px lower and 2 px in, the drop shadow seats the plate on the wall. Clean "13". Polish: at
1x the Reroll horseshoe's nail holes vanish and it reads as a "U" again; keep two dark nail
pixels on each arm.

### 11. Natural 20 and crit glint: 8.5 (ship, recapture)
Gold and Spark die, "20" in the face, 8-ray burst, "CRIT" in Gold: all intact. The star is not in
this round's capture (top fix 4); the score returns when it is.

### 12. Natural 1, "GLANCE": 8.0 (ship)
Cracked Pewter die, "GLANCE" in Pewter, the loaded "1 or 2" tag clear. Carried polish: the crack
still meets the numeral's flag, so at 1x the "1" and the crack merge; run the crack down beside
the stem. `tray_after_one_used` is now correctly named: a blank spent die, not natural-1
evidence.

### 13. Luck reroll frame and Luck ring: 8.3 (up from 7.8)
Pips inside the plate, the ring clear of the frame and 3 px clear of "Next", the tumble frame
shaded Bone with no white wedge, reduced motion holds full value. Fixed as asked.

### 14. Tray at 150 %: 8.3 (up from 8.0)
The plank now ends behind the tray's shadow; legible and well spaced, the small Pewter second die
still reads. Re-box the close crops (top fix 4).

### 15. Tray in live play: 8.3 (up from 8.0)
The hound's bar sits under its feet, clear of the hero, as asked. The bar's own colour is top
fix 2. The world-wide grey in `tray_after_one_used` (the glancing-blow moment, also present in
round 6) keeps the HUD in colour and reads as intended.
