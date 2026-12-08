# Critic verdict: combat readability and dice tray, round 4

Critic: senior art critic (demanding pass). Date: 2026-12-08.
Inputs: `design/art/art-bible.md` 4.1, 4.3, 4.5, 4.6 and 7; every PNG in
`production/qa/evidence/scorecard/round4/combat/` (full captures, close crops,
`tell_rhythm_strip.png`), the capture JSONs (luminance ratios), the round 4 note
`design/gdd/scorecard/combat-art-round4.md`, and round 3 verdict `critics/combat-round3.md`.
Pixel colours below were sampled from the captures (2x, 1280 x 720).
Scored on four axes (0 to 10): **R**eadability, **M**ood, **P**alette and colour meaning,
Po**l**ish. Overall is the mean. 8 means shippable for a polished indie game. Everything
under 8 has fixes below.

## Summary

| # | Element | R | M | P | L | Overall | R3 | Verdict |
|-:|:-|-:|-:|-:|-:|-:|-:|:-|
| 1 | Room lighting | 8 | 8 | 6 | 7 | **7.3** | 7.5 | Fix (plank lips regressed) |
| 2 | Figure rim light and contrast | 8 | 8 | 7 | 8 | **7.8** | 7.0 | Fix (close) |
| 3 | Tell rims and rhythm | 9 | 8 | 8 | 7 | **8.0** | 7.8 | Ship |
| 4 | Tell glyphs | 8 | 8 | 8 | 7 | **7.8** | 7.8 | Fix (close) |
| 5 | Archer aim line and hero brackets | 9 | 8 | 8 | 8 | **8.3** | 8.3 | Ship |
| 6 | Moth drop arc and landing ring | 8 | 8 | 7 | 7 | **7.5** | 7.3 | Fix |
| 7 | Off-screen edge arrow | 8 | 8 | 8 | 8 | **8.0** | 7.5 | Ship |
| 8 | Camera framing | 8 | 8 | 8 | 7 | **7.8** | 7.0 | Fix (close) |
| 9 | Key hint strip | 8 | 8 | 8 | 8 | **8.0** | 8.0 | Ship |
| 10 | Dice tray, normal face | 8 | 8 | 8 | 8 | **8.0** | 8.0 | Ship |
| 11 | Natural 20 and starburst | 9 | 8 | 8 | 8 | **8.3** | 8.3 | Ship |
| 12 | Natural 1, "GLANCE" | 8 | 8 | 8 | 7 | **7.8** | 7.5 | Fix (close) |
| 13 | Luck reroll frame and Luck ring | 8 | 8 | 8 | 7 | **7.8** | 7.8 | Fix (close) |
| 14 | Tray at 150 % (crowded, pad) | 8 | 8 | 8 | 8 | **8.0** | 7.5 | Ship |
| 15 | Tray in live play (1x) | 8 | 8 | 8 | 8 | **8.0** | 8.0 | Ship |

**8 of 15 at 8 or above** (round 3: 5). Mean **7.9** (round 3: 7.7, round 2: 7.5,
round 1: 6.4). No axis below 6.

What landed: boss rims are now a visible 2 px act-colour line on head and shoulders (Warden
M6, Champion V6); Act 2 and Act 3 solid floor edges sample at exactly T5 `#4FA9A0` and V5
`#C04F8A` over T4 and V4; the cask-hall candle throws a small disc, not a cone; the Candle flash
is exactly 2 frames and the imminent rim alternates F3 and F4 at 2 px; a charge shows only its
ground chevrons; the archer reticle sits above the health bar; the moth arc now rises from the
moth in a dim Blood step; the edge plate is a Soot plate with a dark edge and a larger F4
triangle; the hero keeps 24 px of air in every capture where the room allows it; the 150 %
wave counter sits on the top row; the Natural 1 keeps the room's colour.

A caution on the contrast numbers: the probe changed this round (ring now excludes the lit
floor band). Most of the jump from about 2.2 to 4 to 6 is the new ruler, not new art. The
screenshots agree the figures read better, mainly because of the boss rims, but the JSONs
are not comparable with round 3's.

What holds the mean down: the plank lips (and Act 1's floor edge) now blow out to near-white,
four round 3 polish notes untouched (archer inner rim, Grunt body hue, "1-2" tag icon, serif
die numerals), and the Act 3 boss still pins itself half off screen.

## Top fixes (priority order)

1. **Plank lips and the Act 1 floor edge are clipped (element 1).** `edge_shown` fixed the
   solid floor in Acts 2 and 3 but not the one-way plank lips. Sampled lip colours:
   Act 2 `#52FFE0`, `#80FFFF`, `#BBFFFF`, `#D5FFFF`; Act 3 `#FFFFFF`, `#FFBFFF`, `#FFFF55`,
   `#FFFF65` (`act2_lip_close`, `act3_lip_close`, `act3_fight`, `act3_boss_after_intro`);
   Act 1 floor edge and lips `#FFFF96` (`act1_fight`, `act1_elite`). These are the brightest
   pixels on screen, brighter than every character rim, off palette, and they fight 4.5's
   value order. Route the plank lip through `edge_shown` too (unshaded, act colours, T5/V5/M5
   tops), add Act 1 to `edge_shown` (M5 `#B8B254` over M4), and keep light and the candle pool
   off the lip rows.
2. **Archer double rim (element 3, carried from round 3).** `archer_tell_close` and
   `fight_mixed_edge_plate_close` still show a Candle-white inner line inside the F4 rim on
   the bow and body. The tell is one rim; drop the inner outline, keep the bowstring and arrow.
   The Grunt shows the same white line under its F3 rim (`grunt_tell_close`); there it is the
   Act 1 Bone rim, so draw the tell rim over it instead of beside it.
3. **Act 3 boss framing (element 8).** `act3_boss` still shows the Champion half off the
   left edge, drawn over the gate, with the hero beside it. The note calls this boss behaviour,
   but the player sees a cut boss. Either keep the boss's body inside the arena wall
   (behaviour clamp at its half width) or let the camera's look-ahead include the boss's box
   during a fight so the left wall is not the screen edge.
4. **Moth drop look (element 6).** The landing ring has two shapes: a flat orange ellipse in
   `moth_tell`, a red half-dome with a translucent Wine fill in `fight_mixed`. The dome reads as
   a ward bubble (a player shape) and the fill is a soft overlay. Use one flat ring with ticks
   and no fill. The falling tallow drop in `fight_mixed` (x 275, y 423) is a round Straw and
   Candle orb with a red core: by 4.3 that is a player-owned effect. Give it an F3 rim and a
   jagged edge.
5. **Glyph spacing and the second marker (element 4).** The moth's down chevrons touch its head
   (`moth_tell_moth_close`, about 2 px gap, not the stated 13). The Champion still carries a
   red reticle on its rake tip (`act3_boss_after_intro`, x 1180) as well as "<<" over its head.
6. **Natural 1 polish (element 12).** The world "GLANCE" is above the swing now but sits on
   bare brick in Pewter with no plate; put it on a Soot plate as asked. The "1-2" tag on the
   loaded die still reads as "minus" and has no icon.

## Per-element notes and fixes

### 1. Room lighting: 7.3
Good: Act 2 and Act 3 floor edges exact (T5 over T4 over C4; V5 over V4 over W3), 1 px clean in
`act2_edge_close` and `act3_edge_close`; floor-standing candle is a small disc
(`act1_fight_pool_close`); candle pools stay three stepped bands. Fixes:
- Top fix 1 (plank lips and Act 1 edge clipped).
- The floor candle's disc is lifted to the hero's chest, so in the cask hall it sits right
  behind the hero (hero ratio 3.04, the lowest room shot). Nudge it towards the wall side of
  the candle, or lower the lift to 0.5.
- The Lichen slab on the great-cellar floor (x 875 to 975 in the `tray_*` captures) is still
  bare Lichen with no shape backing (carried). Ticks or bubbles if hazard; Moss L2 if decor.
- The Champion's sweep line in `act3_boss_after_intro` is a plain red bar (`#BD3030`, not F3
  `#B3322F`) across the whole room. 4.3: ground telegraphs are bars with tick marks. Add ticks
  and use F3.

### 2. Figure rim light and contrast: 7.8
Boss rims landed and read as act colour, top and shoulders, stopping down the sides. Every
enemy at 3.8 or more (keg hound 3.81 in `act1_elite` is the low one), hero 3.04 to 6.29 apart
from the documented blink frame. Fixes:
- The Cellar Grunt is still lime and near-white yellow (`grunt_tell_close`,
  `tell_rhythm_strip`), the same hue and value as the hero's Straw scarf (carried twice). Pull
  the body to M3 and M4; keep M5 and M6 to rim and sacs.
- The hero's hair top still reads Candle-pink white, not Straw W6 (`far_archer_hero_close`).
- The elite's 1 Hz Gold pulse is still not in evidence (one frame only). Add a second frame.

### 3. Tell rims and rhythm: 8.0 (ship)
The strip is now right: 2 Candle frames (0 and 17 ms), F3 1 px wind-up to 333 ms, F3/F4 2 px
imminent to 550 ms, release at 567 ms, glyph stepping with the rim. Polish: the imminent beat
is uneven (1, 4, 4 and 3 frames); lock it to an even 4 frames. Top fix 2 (archer inner rim).

### 4. Tell glyphs: 7.8
Charge: one chevron trail, F3 lead with Ink edge, fading to F1. Archer reticle above the bar.
"!" on its plate. Fixes: top fix 5. Polish: the charge trail floats at the hound's head height
(about 55 px over the floor); 4.3 calls ground telegraphs ground marks, so drop it to the
floor or to shin height.

### 5. Archer aim line and hero brackets: 8.3 (ship)
Two archers read as two lines, F3 dashed for wind-up and F4 for imminent; brackets clean.
Polish: in `far_archer` the near archer's reticle floats on the aim line, about 50 px above its
head, and reads as a waypoint on the line.

### 6. Moth drop arc and landing ring: 7.5
Origin fixed: a dim Blood F2 rise from the moth, bright F4 fall to the hero, ring under the
boots. Fixes: top fix 4. Also: the F2 rising dots are so dim on Ink that they read as stray
embers; one step brighter (F3 at half spacing) would keep the arc whole. The arc passes through
the wave banner in `moth_tell`; the banner should clear before the first drop.

### 7. Off-screen edge arrow: 8.0 (ship)
`offscreen_tell_close`: Soot plate, dark edge, larger F4 triangle, reticle class glyph; clean.
Note: in `fight_mixed_charge` the half-visible archer gets no plate at all (centre on screen),
which is the right behaviour, but no capture shows the plate stepping inward past a half
body; add one if that path ships.

### 8. Camera framing: 7.8
The hero has its 24 px margin and is drawn in front of enemies in every capture where the room
allows; no spawn sits inside the hero. Fixes: top fix 3. Polish: `fight_mixed_charge` holds the
hero about 10 px from the left edge, on the gate; that is the room's end, but the hero then
overlaps the gate bars. Stop the hero's walk box at the gate's inner face.

### 9. Key hint strip: 8.0 (ship)
Unchanged. Polish (carried): labels are Pewter, section 7 says Candle on dark panels. New: the
strip plate is translucent, so brick shows through and the plate changes tone over the water at
the right edge of `tray_colourblind_text150_pad`. Make the plate opaque Soot.

### 10. Dice tray, normal face: 8.0 (ship)
Polish (carried): serif die numerals, not the 5 x 7 bitmap; horseshoe is an 8 px "U", use the
16 x 16 HUD horseshoe.

### 11. Natural 20 and starburst: 8.3 (ship)
Polish (carried, third round): the 2x "20" on the tray die still covers the central face, so
the die reads as a gold hexagon. The round 4 numeral fix applies to the small die only; apply
it to the 32 px tray die too.

### 12. Natural 1, "GLANCE": 7.8
Room keeps its colour; the world word has a die icon and sits above the swing; the tray die
separates from the plate. Fixes: top fix 6. Polish: the "1" is still the serif face.

### 13. Luck reroll frame and Luck ring: 7.8
Tumble frame now shifts the facets; pips spread along the arc; reduced motion holds full value.
Fixes:
- In `tray_luck_reroll_frame` the tumbling die overdraws the ring's top arc and the three pips
  land on the die face. Draw the ring and pips above the die, or keep the die inside the ring.
- Pips are still "U" teeth standing on the ring; make each a 5 px horseshoe with its open end
  down, off the line by 1 px.

### 14. Tray at 150 %: 8.0 (ship)
Wave counter on the top row, clear of mana; tray under XP; pad glyphs scaled. Polish: in the
pad capture the tray's lower right corner touches the plank at y 300.

### 15. Tray in live play: 8.0 (ship)
Small, on its plate, quiet during combat, legible at 1x.
