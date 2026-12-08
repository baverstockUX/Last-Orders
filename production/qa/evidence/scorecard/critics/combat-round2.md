# Critic verdict: combat readability and dice tray, round 2

Critic: senior art critic (demanding pass). Date: 2026-12-07.
Inputs: `design/art/art-bible.md` 4.1, 4.3, 4.5, 4.6, 7 and Appendix A; every PNG and JSON in
`production/qa/evidence/scorecard/round2/combat/` (36 PNGs, full and close); round 1 verdict
`critics/combat-round1.md` for comparison.
Scored on four axes (0 to 10): **R**eadability, **M**ood, **P**alette and colour meaning,
Po**l**ish. Overall is the mean. Ship bar per Appendix A: 8.0 overall, no axis below 6.
8 means shippable. Everything under 8 has fixes below.

## Summary

| # | Element | R | M | P | L | Overall | R1 | Verdict |
|-:|:-|-:|-:|-:|-:|-:|-:|:-|
| 1 | Room lighting (plane lift, lit edges, candle pools, act moods) | 8 | 8 | 7 | 7 | **7.5** | 7.3 | Fix |
| 2 | Figure rim light (hero and enemies) | 7 | 7 | 6 | 6 | **6.5** | 6.5 | Fix |
| 3 | Tell rims and rhythm cues | 8 | 8 | 7 | 7 | **7.5** | 6.5 | Fix |
| 4 | Tell glyphs (melee "!", ranged reticle, drop chevrons, charge chevrons) | 8 | 8 | 8 | 7 | **7.8** | 6.3 | Fix (close) |
| 5 | Archer aim line and hero corner brackets | 9 | 8 | 8 | 8 | **8.3** | 7.0 | Ship |
| 6 | Moth drop arc and landing ring | 8 | 7 | 8 | 7 | **7.5** | 5.0 | Fix |
| 7 | Off-screen edge arrow | 8 | 8 | 8 | 8 | **8.0** | 6.5 | Ship |
| 8 | Camera framing | 6 | 8 | 8 | 6 | **7.0** | 6.5 | Fix |
| 9 | Key hint strip placement | 7 | 8 | 8 | 6 | **7.3** | (in 8) | Fix |
| 10 | Dice tray, normal face (13) | 8 | 8 | 8 | 7 | **7.8** | 7.8 | Fix (close) |
| 11 | Natural 20 face and starburst | 9 | 8 | 8 | 8 | **8.3** | 7.8 | Ship |
| 12 | Natural 1 face, "GLANCE" | 7 | 7 | 8 | 7 | **7.3** | 6.0 | Fix |
| 13 | Luck reroll frame and Luck ring | 7 | 7 | 6 | 6 | **6.5** | 5.0 | Fix |
| 14 | Tray at 150 % text (crowded, and pad) | 6 | 7 | 8 | 6 | **6.8** | 5.3 | Fix |
| 15 | Tray in live play (1x) | 8 | 8 | 8 | 8 | **8.0** | 7.3 | Ship |

**4 of 15 ship.** Mean 7.5 (round 1: 6.4). No element has an axis below 6, so nothing fails
outright. Round 1's seven top fixes landed: the hint strip is back to one row in the bottom band,
the tell grammar is F3 with an F4 pulse step (no more Candle or Spark on the imminent beat), the
moth ring is an Ink-backed F3 ring with ticks, the 150 % overlap is gone, the rotated tumble frame
is gone, the tray sits on an oak plate, and the hero mark is four corner brackets outside the box
with one pip per archer. What is left is consistency and spec detail, not structure.

## Top fixes (priority order)

1. **Enemy rims to spec (4.6 rule 3) and contrast to 4.5.** The elite Barrel Brute's rim is a
   lime yellow (reads as Cellar Mould M5), not Gold F5, and has no 1 Hz pulse in evidence;
   both bosses (Cellar Warden, Croupier's Champion) show at most a 1 px pale edge, not the 2 px
   act colour on head and shoulders. Capture metrics put most figures under the 3:1 target:
   rat swarm 1.46 (`act1_fight`), Champion 1.93, Warden 2.09, hero 1.92 to 2.59. Fix the rim
   colours first; then raise the rim to step 6 on the top edge and darken the plane directly
   behind feet (or drop `lighting` plane lift by one step) until enemy and hero ratios reach 3.0.
2. **Charge chevrons must stay F3.** In `tray_spent_one_in_play` the hound's ground chevrons and
   head glyph are Gold and Honey; in `tray_luck_reroll_ring` and `fight_mixed` they are F3. Gold
   is crit and elite. Whatever beat that is (dash active?), use F3 body with an F4 light step,
   never F5 or W5.
3. **Framing: never let the camera park the hero inside or behind the boss.** `act3_boss` has
   the hero standing inside the Champion's silhouette, the boss cut by the left screen edge and
   the camera centred on the empty wheel. `act1_fight` (zoom 1.5) packs hero and rats into the
   left 250 px. Bias the camera look-ahead towards the midpoint of hero and nearest threat, clamp
   spawn positions at least 48 px apart, and keep a 32 px margin between any boss and the
   screen edge at room start.
4. **Hint strip at 150 % and with a pad.** At 150 % (`tray_hud150_crowded`) the strip is clipped
   after "Dash": Reroll die, Use and Map are lost. In `tray_colourblind_text150_pad` the pad
   glyphs stay at 1x beside 150 % text (the LT cap is about 6 px and unreadable). Wrap to two
   rows only at 150 % (inside the bottom band, the camera reserving it), or drop to the four
   most-used verbs; scale pad glyphs with the text. Give the strip a Soot plate at 70 % so
   Pewter text is not sitting straight on lit floor brick.
5. **Luck ring: own colour, own pixels.** The ring is a thin circle that crosses the tray
   plate's top and left edges and looks soft at 1x; in reduced motion it turns grey and
   vanishes. Gold F5 already means crit and elite. Draw it as a pixel ring (whole-pixel
   circle, 1 px Straw W6 over 1 px Ink), clipped inside the plate, with the three horseshoe pips
   on it; in reduced motion keep it static at full value rather than greying it.
6. **150 % tray placement.** The plate grows to roughly 470 x 170 px and drops to y 335 to 505,
   halfway down the screen over the arches; "Wave 1/2" is pushed into the left column and
   repeats the centre banner. Keep the plate under the XP row with the die at 32 px (not scaled
   with text) and only the labels at 150 %; keep the wave counter at top centre.

## Per-element notes and fixes

### 1. Room lighting: 7.5
Good: the play plane reads above the wall in every act, lit top edges carry the act colour, the
hero light is present, and the three acts have distinct temperature (Act 1 warm pools on mauve,
Act 2 cold teal with the hero the only warm thing, Act 3 gold and velvet). Fixes:
- Act 2 (`act2_fight`) floor top edge is near-white cyan, the brightest line on screen; it beats
  the hero and the thrall. Cap it at Frost C5 / T5, not Ice C6 or brighter.
- Act 3 (`act3_fight`, `act3_boss`) floor edge is a hot magenta stripe; same issue. Use V5, 1 px.
- Candle pools vary in shape: round stepped discs in most rooms, but a hard-edged searchlight
  cone in `act1_fight` and `grunt_tell` that reads as a spotlight. Use the three-band round pool
  everywhere.
- Act 3 candles throw almost no visible pool against the velvet; raise their band 1 by a step.
- Unexplained F3 dashed marks on the floor (`moth_tell` x 960 to 1050, `act2_fight` x 915 to
  1050). If they are hazards they need tick marks per 4.3; if they are debug, remove them.

### 2. Figure rim light: 6.5
The hero's Straw W6 rim reads well. Enemies do not follow 4.6 rule 3: see top fix 1. Also:
- `act1_fight`: hero and rats overlap with the rats' yellow-lime highlights matching the hero's
  Straw scarf; the two read as one blob. Act 1 enemy rim must be Bone N7, not a yellow.
- The Cellar Grunt's body is mostly lime yellow (`grunt_tell`, `fight_mixed`), close to the hero
  scarf in value and hue; pull its body down to M3 to M4 and keep M5/M6 to the rim and sacs.
- Elite crest pip is present over the brute but no elite health bar is visible above it.

### 3. Tell rims and rhythm cues: 7.5
The grammar now holds: F3 rim, F4 thicker on the imminent beat, Candle flash with F3 rim on the
Loan Shark's strike frame (`act3_fight`, matches 4.3). Fixes:
- Top fix 2 (Gold chevrons).
- The ranged blob alternates F3 and F4 rim between captures, fine, but its rim sits outside a
  near-invisible Ink line; keep 1 px Ink outside the F3 rim so the rim does not halo into wall.
- No evidence of the 300 ms hold or pulse rate; add a frame strip or GIF to evidence so the
  rhythm can be scored, not inferred.

### 4. Tell glyphs: 7.8
All four classes now have a distinct shape: "!" (melee), crosshair reticle (ranged), down
chevrons (drop), side chevrons (charge). Fixes:
- Ranged enemies carry two reticles: a crosshair over the head and a ring reticle on the body or
  bow (`far_archer`, `fight_mixed`, blob in all tray shots). Keep the head glyph only.
- Glyph sizes are uneven: "!" about 8 x 16 px, the charge head glyph "<<" about 10 x 8, the moth's
  down chevrons about 8 x 8. Normalise to one 12 px tall glyph box.
- Charge has two chevron sets (ground trail and head glyph); the ground trail is the better read,
  so the head glyph can match the others' size and go.

### 5. Archer aim line and hero brackets: 8.3 (ship)
Ink-backed dashed line, denser and thicker near the hero, goes solid F3 on release
(`fight_mixed`); brackets sit outside the hero and stack one pip per archer. Optional polish:
the bottom brackets sit on the floor's lit edge; lift them 2 px.

### 6. Moth drop arc and ring: 7.5
Ring is now a hazard: F3 over Ink with four tick pairs. Fixes:
- The ticks point both in and out; 4.3 says tick marks, and inward-only ticks read as "closing on
  you". Drop the outward ticks.
- The ring's lower half overdraws the floor's front face and comes within a few pixels of the
  hint strip. Draw it flat on the floor's top surface (half height), or clip it at the edge.
- The arc launches from a moth standing on the floor and lobs 300 px up and over. That reads as
  a thrown projectile, not a drop. If the moth flies up first, capture that; otherwise show the
  arc only from the moth's apex down.

### 7. Off-screen edge arrow: 8.0 (ship)
Soot plate with an F4 reticle and a direction triangle, aim line feeding into it, clean. Polish:
1 px Ink edge on the plate and a triangle one step larger.

### 8. Camera framing: 7.0
See top fix 3. Also the "Wits save ... FAILED" toast (`act1_boss`) is a translucent grey panel
over the candle pool and gate; put it on the oak plate style and above the hero's head height
band, not over the play plane. The mid-screen "Wave 1 / 2" banner covers the upper platform tier
and in `tray_luck_reroll_reduced` sits over the ranged enemy; shorten its hold or raise it 40 px.

### 9. Key hint strip placement: 7.3
Round 1's biggest regression is fixed: one row in the bottom band, below the feet line in every
1x capture. Remaining issues in top fix 4.

### 10. Dice tray, normal face: 7.8
The oak plate fixes round 1's melt. Fixes:
- The plate is a plain 1 px Tan box; Section 7 asks for Ink outer, Dark oak, Honey top-left
  highlight, brass studs and chamfered corners. Use the shared 9-slice.
- The Luck glyph before "Reroll" reads as a letter "U" or "v". Use the 16 x 16 horseshoe icon
  from the top-right HUD.

### 11. Natural 20 and starburst: 8.3 (ship)
Gold and Spark die, 8 rays, 2x numerals, "CRIT". Polish: the 2x "20" overruns the central face
so the die loses its icosahedron read; drop the numerals 1 px and keep the face edges.

### 12. Natural 1, "GLANCE": 7.3
Readable now on the plate. Fixes:
- The crack is drawn through the numeral so the "1" reads as a blackletter glyph. Run the crack
  beside the numeral's stem, crossing it once.
- `tray_loaded_die_two`: a cracked "2" under a "GLANCE" label. The face is illegible and a 2 is
  not a natural 1. Show the natural 1 face with a "+1" oak tag (as Section 7 asks for
  modifiers), or, if the loaded die turns the glance off, show a normal Bone 2 and no label.
- Raise the die's lightest facet to Bone N7 at the top edge so the Pewter die separates from the
  Soot plate (currently Ink outline on Soot is invisible).

### 13. Luck reroll frame and ring: 6.5
The rotated blob is gone and the frame is whole-pixel. Fixes: top fix 5, and the tumble frame
is indistinguishable from a settled die. Use the 8 hand-drawn tumble frames from Section 7 (or at
least shift facets and hide the numeral on tumble frames) so the still reads as "rolling".

### 14. Tray at 150 %: 6.8
Overlap fixed. Fixes: top fixes 4 and 6; also the horseshoe glyph stays at 1x next to 150 % text.

### 15. Tray in live play: 8.0 (ship)
Small, on its plate, does not compete with combat, legible at 1x.
