# Critic verdict: combat readability and dice tray, round 3

Critic: senior art critic (demanding pass). Date: 2026-12-08.
Inputs: `design/art/art-bible.md` 4.1, 4.3, 4.5, 4.6 and 7; every PNG in
`production/qa/evidence/scorecard/round3/combat/` (full captures, close crops and
`tell_rhythm_strip.png`) and the capture JSONs (luminance ratios); round 2 verdict
`critics/combat-round2.md` for comparison.
Scored on four axes (0 to 10): **R**eadability, **M**ood, **P**alette and colour meaning,
Po**l**ish. Overall is the mean. 8 means shippable. Everything under 8 has fixes below.

## Summary

| # | Element | R | M | P | L | Overall | R2 | Verdict |
|-:|:-|-:|-:|-:|-:|-:|-:|:-|
| 1 | Room lighting | 8 | 8 | 7 | 7 | **7.5** | 7.5 | Fix |
| 2 | Figure rim light and contrast | 7 | 7 | 7 | 7 | **7.0** | 6.5 | Fix |
| 3 | Tell rims and rhythm | 8 | 8 | 8 | 7 | **7.8** | 7.5 | Fix (close) |
| 4 | Tell glyphs | 8 | 8 | 8 | 7 | **7.8** | 7.8 | Fix (close) |
| 5 | Archer aim line and hero brackets | 9 | 8 | 8 | 8 | **8.3** | 8.3 | Ship |
| 6 | Moth drop arc and landing ring | 7 | 7 | 8 | 7 | **7.3** | 7.5 | Fix |
| 7 | Off-screen edge arrow | 7 | 8 | 8 | 7 | **7.5** | 8.0 | Fix (regressed) |
| 8 | Camera framing | 6 | 8 | 8 | 6 | **7.0** | 7.0 | Fix |
| 9 | Key hint strip | 8 | 8 | 8 | 8 | **8.0** | 7.3 | Ship |
| 10 | Dice tray, normal face (13) | 8 | 8 | 8 | 8 | **8.0** | 7.8 | Ship |
| 11 | Natural 20 and starburst | 9 | 8 | 8 | 8 | **8.3** | 8.3 | Ship |
| 12 | Natural 1, "GLANCE" | 7 | 8 | 8 | 7 | **7.5** | 7.3 | Fix |
| 13 | Luck reroll frame and Luck ring | 8 | 8 | 8 | 7 | **7.8** | 6.5 | Fix (close) |
| 14 | Tray at 150 % text (crowded, pad) | 7 | 8 | 8 | 7 | **7.5** | 6.8 | Fix |
| 15 | Tray in live play (1x) | 8 | 8 | 8 | 8 | **8.0** | 8.0 | Ship |

**5 of 15 at 8 or above.** Mean **7.7** (round 2: 7.5, round 1: 6.4). No axis below 6.

What landed since round 2: the tray plate is the real oak 9-slice with brass studs; the Luck
ring is a Straw-over-Ink pixel ring clipped inside the plate with three pips, and stays at full
value in reduced motion; charge chevrons are F3 in every capture; ranged enemies carry one
reticle (head only); the "!" sits on an Ink plate; the elite brute has a Gold F5 rim; the hint
strip sits on a Soot plate, drops to six verbs at 150 % and scales pad glyphs; the 150 % tray
stays under the XP row with the die unscaled; the Natural 1 die now separates from the plate;
the moth ring is flat on the floor with inward ticks; a rhythm strip now exists as evidence.

What holds the mean down: camera framing (hero parked inside or behind enemies, or cut by the
screen edge, in five captures), boss rims and figure contrast still short of 4.5, and three
round 2 notes not touched (Act 2/3 floor-edge brightness, crit numerals over the face, crack
through the "1").

## Top fixes (priority order)

1. **Camera framing (element 8).** The hero is overlapped by an enemy or cut by the screen
   edge in `act3_boss` (inside the Champion at room start, boss cut by the left edge, again),
   `offscreen_tell` (hero half off the left edge), `fight_mixed` (pinned on the gate, behind a
   hazard), `tray_crit_glint` and `tray_hud150_crowded` (hound on top of the hero), and
   `act1_fight` (rat inside the hero). Keep a 24 px dead zone between the hero and the camera
   edge (clamp to room bounds only when the room ends there), bias look-ahead to the midpoint
   of hero and nearest threat, and push spawns at least 48 px from the hero. Draw the hero
   above enemies in z when they overlap, so the player always sees their own silhouette.
2. **Boss rims and figure contrast (4.6 rule 3, 4.5).** Cellar Warden and Croupier's Champion
   still show a 1 px pale edge, not a 2 px act-colour rim on head and shoulders. JSON ratios:
   Warden 2.14, Champion 2.04 and 1.84, Loan Shark 2.32, rat swarm 1.86, keg hound 2.40,
   thrall 2.64; hero 2.18 to 2.95 in six captures. Target 3:1. Add the 2 px rim, then darken
   the plane band behind the feet one step (`lighting` plane lift in `data/balance/rooms.json`)
   and recapture.
3. **Floor-edge brightness (carried from round 2).** Act 2's top edge is still near-white Ice,
   the brightest line on screen; Act 3's is still hot magenta. Cap at C5 / T5 and V5, 1 px.
4. **Moth arc origin (element 6).** The dotted arc now starts in mid-air at about x 620 while
   the moth stands on the floor at x 1100: the drop has no source. Either show the moth rising
   to the apex and the arc from there, or draw a short rising segment from the moth to the
   apex in a dimmer step.
5. **Edge arrow with the enemy partly on screen (element 7).** In `offscreen_tell` the marker
   plate sits on top of a half-visible archer and hides its own direction triangle. Show the
   edge marker only while the enemy's centre is off screen, or offset it inward by the
   enemy's visible width; give the plate a 1 px Ink edge and the triangle one step larger.
6. **150 % wave counter (element 14).** In `tray_hud150_crowded` "Wave 1/2" drops onto the
   mana row and a platform and reads as "19 Wave 1/2". Keep it at top centre (as the pad
   capture already does) or put it on its own Soot plate.

## Per-element notes and fixes

### 1. Room lighting: 7.5
Good: Act 1 candle pools are now round three-band discs in the boss, elite and great-cellar
rooms; Act 3 candles finally throw a visible pool; floor spikes (F3 at `act2_fight` x 915 to
1050, `act3_fight` x 580 to 670) are now jagged and read as hazards. Fixes:
- Top fix 3 (Act 2 and Act 3 floor edges).
- The cask hall (`act1_fight`, `grunt_tell`, `moth_tell`) still has the hard trapezoid
  "searchlight" cone behind the floor candle. Use the round pool there too.
- The green slab on the floor in the great cellar (`tray_*`, x 880 to 970) is Lichen-coloured
  with no shape backing (4.3: Lichen is healing and poison, always shape-backed). Add tick
  marks or bubbles if it is a hazard; dim it to Moss L2 if it is decor.

### 2. Figure rim light and contrast: 7.0
The elite brute's rim is now Gold F5 (fixed; the 1 Hz pulse is still not in evidence, add two
frames). The hero's rim is Straw on the scarf but reads Candle white on the hair top
(`far_archer_hero_close`, `moth_tell_close`); use W6 there. Fixes:
- Top fix 2.
- The Cellar Grunt is still mostly lime yellow (`grunt_tell_close`, `tell_rhythm_strip`),
  next to the hero's Straw scarf in hue and value. Pull the body to M3 and M4, keep M5 and M6
  to the rim and sacs.

### 3. Tell rims and rhythm: 7.8
The strip proves the grammar: Candle flash, F3 1 px from about 70 to 310 ms, F4 2 px imminent
from about 400 to 600 ms, release at about 700 ms, so the wind-up hold is well over 300 ms and
the glyph steps F3 to F4 with the rim. Fixes:
- The Candle flash is visible at 68 and 150 ms, so it lasts at least 80 ms (about 5 frames);
  4.3 says 2 frames. Cut it to 2 frames (about 33 ms).
- The imminent beat is a steady F4 across three samples; 4.3 asks for a faster pulse. Pulse
  F3 to F4 at the imminent rate and sample densely enough to show it.
- Archers carry a Candle inner line inside the F4 rim on the bow (`far_archer_close`,
  `archer_tell_close`), a second rim. Keep the bowstring and arrow, drop the inner outline.
- Recrop the strip on the enemy's bounds: the grunt's weapon arm is cut by the frame edge in
  every sample and the last sample shows an empty wall.

### 4. Tell glyphs: 7.8
One reticle per ranged enemy, head only; "!" on an Ink plate; glyph sizes now close to one
box. Fixes:
- The charge still has two sets: the ground chevron trail and a "<<" head glyph
  (`fight_mixed_charge_close`, `tray_luck_reroll_ring`). Drop the head glyph or make the trail
  the only glyph, as round 2 asked.
- The Champion shows "!" and a reticle stacked (`act3_boss_after_intro`) and a second reticle
  on the rake tip. One glyph per attack, over the head.
- In `archer_tell` the reticle sits under the health bar and is clipped by it to a heart shape
  (reads as HP). Place glyphs above the health bar.

### 5. Archer aim line and hero brackets: 8.3 (ship)
Ink-backed dashed line, heavier near the hero, solid F3 on release; brackets outside the hero
with one pip per archer. Polish (carried): lift the bottom brackets 2 px off the floor edge.

### 6. Moth drop arc and ring: 7.3
Ring now flat on the floor, F3 over Ink, inward ticks: fixed. Fixes:
- Top fix 4 (arc has no source).
- The ring is drawn over the hero's shins and boots (`moth_tell_close`). Draw it behind the
  hero's feet (front half in front, back half behind) or under the sprite entirely.
- The Wave banner covers the arc's upper third; see element 8.

### 7. Off-screen edge arrow: 7.5 (regressed from 8.0)
Top fix 5. The plate and reticle themselves are still clean.

### 8. Camera framing: 7.0
Top fix 1. Also:
- The "Wits save 7 vs DC 12 FAILED" toast (`act1_boss`) is still a translucent grey panel over
  the candle pool and gate. Put it on the oak plate and above the head-height band.
- The mid-screen "Wave 1 / 2" ribbon is a better object than round 2's text, but it still sits
  over the upper platform tier (`far_archer`, `moth_tell`, `tray_luck_reroll_ring`,
  `tray_spent_one_in_play`). Raise it 40 px into the top band or cut its hold to 0.8 s.

### 9. Key hint strip: 8.0 (ship)
One row, Soot plate, kit keycaps, legible at 1x, 150 % and with a pad. Polish: section 7 sets
text on dark panels to Candle N8; the labels are Pewter. Either keep Pewter on purpose and note
the exception in section 7, or use Candle at reduced opacity.

### 10. Dice tray, normal face: 8.0 (ship)
Oak 9-slice, brass corners, keycap, horseshoe. Polish: the horseshoe is about 8 px and still
reads as a "U" at 1x; use the 16 x 16 HUD horseshoe. The die numerals are a serif face, not the
5 x 7 bitmap numerals of section 7.

### 11. Natural 20 and starburst: 8.3 (ship)
Polish (carried, untouched): the 2x "20" still overruns the central face so the die reads as a
gold hexagon. Drop the numerals 1 px and keep the face edges.

### 12. Natural 1, "GLANCE": 7.5
The die now separates from the plate and the loaded die's "2" carries a "1-2" tag that says
why it glances. Fixes:
- The crack still runs through the numeral and the serif "1" reads as blackletter. Run the
  crack beside the stem, crossing it once, and use the bitmap numeral.
- The "1-2" tag reads as "minus" at 1x and has no icon. Add the loaded-die relic icon to the
  tag, per section 7 (every modifier tag has an icon).
- In play (`tray_spent_one_in_play`) the world "GLANCE" label is faint, tiny and sits under
  the white swing arc, and the whole room drops to greyscale. Put the word on a Soot plate
  above the swing, and keep the room's colour (desaturate the target and the puff only).

### 13. Luck reroll frame and ring: 7.8
Ring and reduced-motion fixes landed. Fixes:
- The tumble frame hides the numeral but keeps the settled facets; shift the facets one step
  on tumble frames so the still reads as rolling.
- The three pips sit on top of the ring as "U" teeth and read as a crown; space them along
  the ring's upper arc and make each a 5 px horseshoe.
- The ring hugs and overdraws the die's edge; give it 1 px of air.

### 14. Tray at 150 %: 7.5
Placement and size fixed, pad glyphs scale. Fix: top fix 6 (wave counter collides with the
mana number in the keyboard capture).

### 15. Tray in live play: 8.0 (ship)
Small, on its plate, does not compete with combat, legible at 1x.
