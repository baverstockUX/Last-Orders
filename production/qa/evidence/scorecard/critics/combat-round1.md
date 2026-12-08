# Critic verdict: combat readability and dice tray, round 1

Critic: senior art critic (demanding pass). Date: 2026-12-07.
Inputs: `design/art/art-bible.md` 4.1 to 4.6, 7 (HUD, the d20, Feedback VFX), Appendix A;
`room-readability/before/` and `after/` (all pairs, plus `offscreen_tell`, `autoplay_fight_a/b`);
`room-readability/baseline.md`; `dice-tray/` close and full shots named in the brief.
Each element is scored on four axes (0 to 10): **R**eadability, **M**ood, **P**alette discipline,
Po**l**ish. The overall is their mean. The ship bar follows Appendix A: 8.0 overall, no axis
below 6. Anything under 8 has fixes below.

## Summary

| # | Element | R | M | P | L | Overall | Verdict |
|-:|:-|-:|-:|-:|-:|-:|:-|
| 1 | Room lighting (wall and plane lift, candle pools, act moods) | 8 | 8 | 6 | 7 | **7.3** | Fix |
| 2 | Figure halos and character light | 6 | 7 | 7 | 6 | **6.5** | Fix |
| 3 | Tell rims | 8 | 7 | 5 | 6 | **6.5** | Fix |
| 4 | Tell glyphs ("!", reticles, charge chevrons) | 6 | 7 | 7 | 5 | **6.3** | Fix |
| 5 | Archer aim line and hero reticle | 8 | 7 | 7 | 6 | **7.0** | Fix |
| 6 | Moth drop marker | 5 | 6 | 4 | 5 | **5.0** | Fail (P below 6) |
| 7 | Off-screen edge arrow | 6 | 7 | 8 | 5 | **6.5** | Fix |
| 8 | Camera framing (incl. key hint strip placement) | 5 | 8 | 8 | 5 | **6.5** | Fix (L, R at floor) |
| 9 | d20 normal face (13) | 8 | 7 | 9 | 7 | **7.8** | Fix (close) |
| 10 | Natural 20 face and rays | 9 | 8 | 8 | 6 | **7.8** | Fix (close) |
| 11 | Natural 1 face ("GLANCE") | 5 | 6 | 8 | 5 | **6.0** | Fail (R, L below 6) |
| 12 | Luck reroll tumble frame and Luck ring | 4 | 6 | 7 | 3 | **5.0** | Fail |
| 13 | Tray at 150 % HUD text, crowded | 4 | 6 | 8 | 3 | **5.3** | Fail |
| 14 | Tray in live autoplay (1x) | 7 | 7 | 8 | 7 | **7.3** | Fix |

Nothing ships yet. The lighting pass is a real win (the Act 1 wall went from a black void to
readable stone at 0.146 to 0.170, and enemy luma rose 1.2 to 2.7x), but the new tell layer has
no single colour grammar, and two regressions arrived with this lane: the two-row key hint strip
now sits on the play plane, and the 150 % tray layout collides with the die.

## Top fixes (in priority order)

1. **Get the key hint strip off the play plane.** In every `after/` shot it has grown to two
   rows (y 640 to 715 at 2x) and covers the floor, enemy feet and the moth's fall line
   (`act1_elite` hound and grunt, `far_archer` lower archer, `moth_tell`). In `before/` it was one
   row inside the bottom band. Return it to one row in the bottom HUD band, or fade it after the
   first few rooms, or reserve the band in the camera limits so the floor sits above it.
2. **One tell colour grammar, per 4.3.** Today: archer Flame F4 rim, grunt and hound Ember F3
   rim, moth Spark F6 rim, and the imminent beat flips everything to Candle N8 (`fight_mixed`).
   Spark is the natural-20 and crit colour and Candle is the player-owned colour, so the two
   most dangerous beats borrow the two most "good for you" colours. Make Ember red F3 the one
   hostile tell colour for rim, line, reticle and ring; express "imminent" with shape and
   rhythm (thicker rim, faster pulse, the line going solid), never by switching to Candle or
   Spark. Use Flame F4 as the light step of the pulse if a second value is needed.
3. **Remake the moth drop marker as a hazard.** The landing ring is a Straw or Candle ellipse:
   it reads as a player effect (Ward, pickup ring). Per 4.3 a ground telegraph is a ring with
   tick marks and an F3 rim. Draw an Ink-backed F3 ring with 4 or 8 inward ticks that closes
   over the tell, and drop the dotted line straight down from the moth to the ring (now it runs
   flat along the floor and vanishes under the hint strip).
4. **Fix the 150 % tray layout.** In `tray_hud150_crowded` the "GLANCE" label and the R keycap
   overlap the die's right facets. Anchor the label column at die width plus 4 game px at the
   current scale, or stack the label under the die at 150 %.
5. **Kill the rotated tumble frame.** `tray_luck_reroll_frame_close` shows a free-rotated die:
   round blob silhouette, smeared numeral, mixels. Section 7 asks for an 8-frame hand tumble at
   50 ms, whole pixels. Draw the 8 frames, or at minimum snap rotation to 90 degree steps.
6. **Give the tray a backing.** The die and its text sit straight on the brick wall; the
   natural-1 die (Ash and Pewter) and its Pewter "GLANCE" label melt into Dusk brick. Put the
   die and labels on the Section 7 oak panel (Soot fill, Ink and Dark oak edge, Honey top-left
   highlight), or at least an Ink N1 1 px outline plus a Soot plate behind the labels.
7. **Stop the hero reticle from eating the hero.** The closing reticle is drawn over the hero's
   torso (`archer_tell`, `far_archer`, `offscreen_tell`). Draw it as four corner brackets outside
   the hero's box, or as the ring at the hero's feet, so the hero's silhouette stays clean; stack
   two archers' marks as one ring with two pips, not two concentric rings.

## Per-element notes and fixes

### 1. Room lighting: 7.3

Works: Act 1 wall at 0.146 to 0.170 sits inside the 0.14 to 0.20 target and the plane stays
clearly above it (0.34 to 0.47); arches, bricks and moss read; Act 2 keeps its cold teal key
with the warm player as the only warm figure; candle pools are stepped, as 4.6.8 asks.

Fixes:
- **Act 3 background breaks the 4.5 value cap.** In `after/act3_fight` and `after/act3_boss`
  the wheel's lit wedges and the right curtain's pink hot spot are well above Dusk N4 and pull
  the eye before the loan shark does. Cap the wheel and curtains at N4 (lights and their
  direct pools excepted) and keep the lift in the dark stripes, not the highlights. Clamp the
  candle-pool energy on the velvet; the pink bloom on the right curtain in `act3_boss` has no
  visible source.
- **Dither banding on the lights.** The candle and hero pools resolve to a 50 % checker with
  hard ring steps (very visible in `act2_fight` teal pool and around the hero in
  `archer_tell`). Either commit to the three hard bands of 4.6.8 with no checker between them,
  or use an ordered 4x4 Bayer with more steps so the edge is not a screen door.
- Plane top edge in Act 1 is a bright mould-yellow 1 px line; on the 1.5 zoom it reads as a
  UI line along the whole floor. Drop it one step (M4 to M3) where no light falls on it.

### 2. Figure halos and character light: 6.5

The dark patch behind figures is barely visible in the stills, and the numbers carry it more
than the eye does. Problems in play:
- `fight_mixed`: the hero, on a hurt blink, is reduced to a red smear under a white reticle and
  a "-3"; nothing marks where the hero is. Keep the halo (and the 72 px hero light, 4.6.4)
  drawn through the blink frames so the hero's place never vanishes.
- `act3_boss`: the hero stands inside the boss silhouette and loses to it; hero ratio 1.85.
  Give the hero halo priority over enemy halos (draw last, clear the enemy rim under it).
- `act1_fight`: hero and two rats overlap in one warm pool; enemy ratio 1.34 there is the
  weakest number in the table. The rats' mould body and the Honey pool are the same value.
  Lift the Act 1 enemy rim to the full Bone N7 per 4.6.3 on all small enemies.

### 3. Tell rims: 6.5

The rim does its job as a silhouette device (the archer and loan shark pop). Palette is the
problem (see top fix 2). Also:
- Rims replace the act rim from 4.6.3 rather than adding to it; when the tell ends the enemy
  should fall back to Bone N7 (Act 1), T6, V6. Check the non-tell frames do.
- The loan shark rim in `act3_fight` is 2 px of Flame plus F3 and reads as a sticker outline.
  One px inner rim plus the Ink outline is the bible's form; thicken only on "imminent".

### 4. Tell glyphs: 6.3

- Each archer carries two reticles at once (a crosshair over the head and a ringed diamond on
  the chest). Keep one: the "!" over the head (4.3 names it) and the ringed mark on the
  weapon hand.
- The "!" is a 1 px stroke with a 1 px dot at 1x; on the lit Act 1 wall it is lost at
  `fight_mixed` scale. Draw it 2 px wide with an Ink outline.
- The melee grunt (`autoplay_fight_a/b`) uses the same ringed reticle as the archer, so
  "aimed at you from range" and "about to swing" look identical. Give each attack class its own
  glyph: reticle for ranged, "!" plus a swing arc for melee, chevrons for charge, down
  chevrons for drop.
- Hound charge chevrons in `fight_mixed` are thin, dim F3 on a mid wall: low contrast.
  Ink-outline them and march them, at full F3.

### 5. Archer aim line and hero reticle: 7.0

The dashed line is the clearest new read in the pass. Fixes:
- In `offscreen_tell` the full-length line is 2 game px of Ink and Flame across the whole
  screen and dominates the frame. Taper it: full weight for the last third to the hero, thinner
  or broken dashes near the archer.
- The line overshoots the hero into the wall behind (`archer_tell`, `offscreen_tell`). End it at
  the reticle.
- In `fight_mixed` the imminent beat turns the line, reticle and rim white. Keep F3 (top fix 2).
- See top fix 7 for the hero reticle.

### 6. Moth drop marker: 5.0 (fail)

See top fix 3. Also: the moth's own mark (a Spark star in a gold ring) reads as a coin or
crit pickup. Replace it with two down chevrons in F3 with an Ink outline (the chevrons already
above it are the right idea; remove the star).

### 7. Off-screen edge arrow: 6.5

Right idea (takes the tell's colour and reticle shape for the whole tell). Fixes:
- It is about 10 game px and sits on the lit wall under the gold counter in the top-right
  corner. Put it on a 1 px Ink plate with a Soot fill so it holds against a lit wall, and keep
  it at least 24 px clear of the HUD corner.
- Make it at least 16 x 16 and pulse it in time with the rim.
- When the line itself is on screen (as here), the arrow is redundant; when it is not, it needs
  to carry the "imminent" beat. Both should be specified.

### 8. Camera framing: 6.5

Zoom 1.5 makes the 48 px hero read at last, and the elite pull-back to 1.03 holds the wave.
Fixes:
- Key hint strip on the play plane (top fix 1). This is the largest readability regression.
- The entry framing pins the hero against the left wall (x about 80 of 1280 in every fight).
  Bias the camera so the hero sits a third in from the edge and the room ahead is shown.
- `act3_boss` at zoom 1: the boss fills the left quarter and the hero is lost inside it. Frame
  the boss and hero with 32 px clear between the hero and the frame edge.
- The `act1_boss` "Wits save FAILED" toast is a translucent box over the play area beside the
  hero; move combat toasts above the hero or into the top band.

### 9. d20 normal face: 7.8

Clean Bone die, Soot numeral, reads at 1x. Fixes:
- The two-digit numeral fills the face edge to edge; the "central triangular face" of
  Section 7 is not visible. Show the triangle (one step lighter, N8) behind the numeral, and
  shrink the numeral to the 5 x 7 bitmap at 2x.
- The "Next" label is Pewter-ish on brick: give it the panel from top fix 6.

### 10. Natural 20 face and rays: 7.8

Gold die reads instantly, "CRIT" is right. Fixes:
- The rays are 1 px stubs and only the four cardinal ones read; 4.3 asks for an 8-ray
  starburst. Make 8 rays, 2 px at the root, Spark core and Gold edge, alternating long and
  short.
- No Candle glint (Section 7: "Gold and Spark with a Candle glint"). Add a 2-frame N8 glint on
  the top-left facet.
- Numeral is a dark brown; use Soot N2 or Ink N1 per the swing-die spec.

### 11. Natural 1 face ("GLANCE"): 6.0 (fail)

- Ash and Pewter die on Dusk brick: the die nearly disappears (see top fix 6).
- The crack across the face is not readable at 1x; make it a 1 px Ink zigzag through the
  numeral, top-left to bottom-right.
- The label "GLANCE" contradicts the bible ("FUMBLE", 4.3 and Section 7). If GLANCE is the
  design decision, amend the bible; if not, change the word. Either way, give it F3 or Ash on a
  plate, not Pewter on brick.

### 12. Luck reroll tumble and Luck ring: 5.0 (fail)

- Free-rotated sprite (top fix 5).
- The Luck ring is 8 sparse Gold dots and reads as dust motes. Draw a closed 1 px ring
  (horseshoe motif, Gold F5 with Spark ends) that closes over the tumble, and keep it on whole
  pixels.

### 13. Tray at 150 % text, crowded: 5.3 (fail)

Top fix 4. Also the "Wave 1/2" label moves from the top centre into the left column at 150 %;
it then stacks five lines of text on the left edge. Keep Wave in the top band at every scale.

### 14. Tray in live autoplay: 7.3

Holds at 1x and does not compete with combat. Fixes: the panel from top fix 6; the horseshoe
Luck icon next to "Reroll" is an outline only and reads as a "U" at 1x; fill it (Pewter body,
Bone highlight, Ink outline).

## Not judged

Motion (pulse rate, dash march, zoom easing, die tumble timing) from stills only. Colourblind
simulation was not run on the tell colours; the shape split in fix "Tell glyphs" is what makes
them safe under 4.3's rule.
