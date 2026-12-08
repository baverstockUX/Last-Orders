# Critic verdict: combat readability and dice tray, round 5

Critic: senior art critic (demanding pass). Date: 2026-12-08.
Inputs: `design/art/art-bible.md` 4.1, 4.3, 4.5, 4.6 and 7; every PNG in
`production/qa/evidence/scorecard/round5/combat/` (full captures, close crops,
`tell_rhythm_strip.png`, `tell_rhythm_frames/frames.jsonl`), the capture JSONs (luminance
ratios), the round 5 note `design/gdd/scorecard/combat-art-round5.md`, and the round 4 verdict
`critics/combat-round4.md`. Pixel colours were sampled from the captures (2x, 1280 x 720).
Scored on four axes (0 to 10): **R**eadability, **M**ood, **P**alette and colour meaning,
Po**l**ish. Overall is the mean. 8 means shippable for a polished indie game. Everything under 8
has fixes below. Out of scope for this lane: the Champion's rake reticle baked into the boss
sprite.

## Summary

| # | Element | R | M | P | L | Overall | R4 | Verdict |
|-:|:-|-:|-:|-:|-:|-:|-:|:-|
| 1 | Room lighting | 8 | 8 | 8 | 7 | **7.8** | 7.3 | Fix (close) |
| 2 | Figure rim light and contrast | 9 | 8 | 7 | 8 | **8.0** | 7.8 | Ship |
| 3 | Tell rims and rhythm | 9 | 8 | 7 | 7 | **7.8** | 8.0 | Fix (white release arc) |
| 4 | Tell glyphs | 8 | 8 | 8 | 7 | **7.8** | 7.8 | Fix (close) |
| 5 | Archer aim line and hero brackets | 9 | 8 | 8 | 8 | **8.3** | 8.3 | Ship |
| 6 | Moth drop arc and landing ring | 8 | 8 | 7 | 8 | **7.8** | 7.5 | Fix (close) |
| 7 | Off-screen edge arrow | 8 | 8 | 8 | 8 | **8.0** | 8.0 | Ship |
| 8 | Camera framing | 9 | 8 | 8 | 7 | **8.0** | 7.8 | Ship |
| 9 | Key hint strip | 8 | 8 | 8 | 8 | **8.0** | 8.0 | Ship |
| 10 | Dice tray, normal face | 9 | 8 | 8 | 8 | **8.3** | 8.0 | Ship |
| 11 | Natural 20 and starburst | 9 | 8 | 9 | 8 | **8.5** | 8.3 | Ship |
| 12 | Natural 1, "GLANCE" | 8 | 8 | 8 | 8 | **8.0** | 7.8 | Ship |
| 13 | Luck reroll frame and Luck ring | 8 | 8 | 8 | 7 | **7.8** | 7.8 | Fix (close) |
| 14 | Tray at 150 % (crowded, pad) | 8 | 8 | 8 | 8 | **8.0** | 8.0 | Ship |
| 15 | Tray in live play (1x) | 8 | 8 | 8 | 8 | **8.0** | 8.0 | Ship |

**10 of 15 at 8 or above** (round 4: 8). Mean **7.98** (round 4: 7.9). No axis below 7.

What landed: every painted edge is now exactly in palette (Act 1 lip and floor `#B8B254` M5 over
`#8A8638` M4; Act 2 `#4FA9A0` T5 over `#23787A` T4; Act 3 `#C04F8A` V5 over `#8E2C6E` V4), and no
plank lip clips any more; the Grunt sits on M4/M5 and no longer matches the hero's Straw scarf;
the moth's down chevrons clear its head by about 16 px; one landing ring shape in both moth
shots and a red-rimmed notched drop; die numerals are a clean bold sans and the "20" fits the
central face; the loaded tag carries its icon and reads "1 or 2"; the world "GLANCE" sits on a
Soot plate with a die icon; the Luck ring stays outside the die with its pips opening down; the
Champion is framed whole, with exterior stone behind the overscan.

What holds the five under 8: an enemy swing that lands as a pure white crescent (player colours),
light still clipping the moss drips and the hero under the floor candle, the moth ring standing up
as a dome in a lifted red, the charge chevrons floating at head height, and the Luck tumble frame.

## Top fixes (priority order)

1. **Enemy release arc is pure white (element 3).** The Grunt's swing crescent at release
   (`tell_rhythm_strip`, frames 34 and 39) samples `#FFFFFF` and `#FFF8FD` with no rim. By 4.3 a
   Candle core with no red is a *player-owned* effect; the one moment the hit lands is drawn in
   the hero's colours. Give enemy swing arcs an Ember red F3 rim (1 px, Ink outside it) around a
   Candle or Straw core, with a jagged trailing edge; keep pure smooth white for the hero's arcs.
2. **Light still clips in the cask hall (element 1).** The lips are fixed, but under the floor
   candle the moss drips below the lip sample `#FFFF78` and `#FFFF6B`, the floor stones go pink
   `#DE9DA7` (`act1_edge_close`, `act1_fight`), and the hero under the candle disc carries 465
   pure `#FFFFFF` pixels (`act1_fight_pool_close`). Cap the drip rows like the lip rows (no-light
   or clamp at M6 `#DCD98E`), tint the floor pool from Hearthlight H4/H5 instead of lifting to
   pink, and clamp the hero light so the hero's brightest pixel is Candle N8, not white. The disc
   itself reads as a muddy olive `#827238` behind the hero; warm it to the H ramp.
3. **Moth landing ring shape and red (element 6).** The ring is now one shape, but it is a
   half-dome arch about 18 px tall over the boots (`moth_tell_close`,
   `fight_mixed_moth_ring_close`), which reads as jaws or a ward, not a ground mark; and it
   samples `#F24141`, not the F3 `#B3322F` the note specifies (the drop's rim is the same
   `#F24141`). Flatten it to a 4 to 6 px tall ellipse on the floor line with its tick marks, and
   draw it unshaded in F3 with an Ink edge.
4. **Charge chevrons float (element 4, carried).** The "<" trail in `fight_mixed_charge` sits at
   y 540 over a floor at 650, about 55 px up, above the hound's head. 4.3 calls ground telegraphs
   ground marks: drop the trail to the floor line or shin height. Also the moth shows a red
   reticle on its body during the drop tell (`moth_tell_moth_close`), which reads as a second
   class glyph beside its down chevrons; if it is the emissive heart, make it a round dot, not a
   crosshair.
5. **Luck tumble frame (element 13).** In `tray_luck_reroll_frame_close` the tumbling die is a
   round blob with a flat white base; it reads as an egg, not a d20. Keep the hexagonal silhouette
   on every tumble frame (shift facets only). The three pips are 3 px staples at 1x and do not
   read as horseshoes; use a 5 px horseshoe as asked in round 4.
6. **Imminent beat still uneven (element 3, carried twice).** `frames.jsonl` imminent colours run
   F4 x1, F3 x4, F4 x4, F3 x3, F4 x1 (frames 21 to 33). Lock it to an even 4-frame alternation that
   starts and ends on a full beat.

## Per-element notes and fixes

### 1. Room lighting: 7.8
Good: all three acts' edges sample exactly as their palette pairs, 1 px clean; plank lips sit
below character rims in value again; candle pools stay three stepped bands. Fixes: top fix 2.
Carried: the Champion's sweep line (`act3_boss_after_intro`) is still a plain bar in `#BD3030`
across the room with no tick marks; use F3 and ticks (4.3). The Lichen slab on the great-cellar
floor (`tray_*`, x 875 to 975) still has no shape backing.

### 2. Figure rim light and contrast: 8.0 (ship)
Every enemy at 3.8:1 or more (keg hound 3.81 lowest), hero 3.02 to 6.26 outside the dash frame
(1.49 in `fight_mixed_charge`, translucent by design). Boss rims are act colour on head and
shoulders; the elite carries a Gold rim and its crest pip. Polish: the hero's hair top still
samples `#FFFFE6`, not Straw W6 (`far_archer_hero_close`); the elite's 1 Hz pulse is still shown
in one frame only; `act3_boss.json` reports 0 enemies on screen although the Champion is fully
in frame, so that shot's contrast is unmeasured; fix the probe.

### 3. Tell rims and rhythm: 7.8
Candle flash is exactly 2 frames, F3 1 px wind-up to 333 ms, 2 px imminent to 550 ms, release at
567 ms. The archer's pale inner rim is gone from the body. Fixes: top fixes 1 and 6. Polish: on the
archer the F4 rim also traces the inside of the bow's openings (`archer_tell_close`,
`fight_mixed_edge_plate_close`), so the bow reads as an orange cage; rim the outer silhouette only.

### 4. Tell glyphs: 7.8
"!" on its plate, reticle above the archer's bar, moth chevrons now clear of the head. Fixes: top
fix 4.

### 5. Archer aim line and hero brackets: 8.3 (ship)
Two archers, two lines, dashed F3 wind-up and solid F4 imminent; brackets clean with a count pip
pair. Polish (carried): the near archer's reticle in `far_archer` still floats on the aim line
about 50 px above its head.

### 6. Moth drop arc and landing ring: 7.8
One ring shape; the drop is a notched teardrop with a red rim, Honey core and Flame heart; the
fall arc is F4 with Ink. Fixes: top fix 3. Carried: the rising dots near the moth are still sparse
and dim and read as embers; the arc still crosses the fading wave banner in `moth_tell`.

### 7. Off-screen edge arrow: 8.0 (ship)
Soot plate, Ink edge, F4 triangle, reticle class glyph (`offscreen_tell_close`). No capture shows
the plate stepping inward past a half-visible body.

### 8. Camera framing: 8.0 (ship)
The Champion is whole in `act3_boss` and exterior stone fills the overscan; the hero keeps its
margin in every room that allows it. Polish: the boss still ends about 15 px from the left edge,
drawn over the gate bars; the hero in `fight_mixed_charge` still stands in the gate (carried). Stop
walk boxes at the gate's inner face. A white X on the Champion's chest in `act3_boss` is unexplained
in the note; if it is a hit mark, it should follow the hit-spark look (shards, Straw edge).

### 9. Key hint strip: 8.0 (ship)
Polish (carried twice): labels sample `#877D7E` (Pewter range), section 7 asks for Candle on dark
panels; the plate is translucent and shifts to `#1C1E29` over the water at the right of
`tray_colourblind_text150_pad`. Make the plate opaque Soot.

### 10. Dice tray, normal face: 8.3 (ship)
Bold sans "13" centred on the face, second die smaller and clear. Polish (carried): the Reroll
horseshoe is still an 8 px "U".

### 11. Natural 20 and starburst: 8.5 (ship)
"20" now sits inside the central face; 8-ray starburst; "CRIT" in Gold. Polish:
`tray_crit_glint` is indistinguishable from `tray_loaded_20`; capture the Candle glint frame.

### 12. Natural 1, "GLANCE": 8.0 (ship)
World "GLANCE" on a Soot plate with a die icon; loaded tag with icon and "1 or 2"; the cracked
Pewter die reads in `tray_loaded_die_two`. Polish: `tray_one_glance` catches the tray on a blank
Bone die with "Next", so no capture shows the tray for a true natural 1; recapture after the die
lands. The world "5" collides with the hound's health bar end.

### 13. Luck reroll frame and Luck ring: 7.8
Ring sits outside the die; pips open downwards 1 px off the line; reduced motion holds full value.
Fixes: top fix 5.

### 14. Tray at 150 %: 8.0 (ship)
Polish: in `tray_hud150_crowded` the plank at y 300 runs into the tray's right frame; nudge the
tray or let the plank pass behind an opaque plate edge.

### 15. Tray in live play: 8.0 (ship)
Quiet, on its plate, legible at 1x. Polish: in `tray_spent_one_in_play` the hound's health bar is
drawn across the hero's legs; draw enemy bars beneath the hero or offset them.
