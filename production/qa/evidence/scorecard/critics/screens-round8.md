# Screen critique, round 8

Critic: senior UI and art critic (demanding). Date: 2026-12-08.
Basis: art bible §4.3 (semantic colours, including the widened "Hostile text on dark panels"
amendment), §7 (UI/HUD), and the round 7 verdict (`screens-round7.md`). Screens are 1280 x 720
captures of the 640 x 360 game; "px" means game px unless marked "screen px". All 25 PNGs in
`round8/screens/` were viewed (22 screens plus 3 r7-vs-r8 crops), colours sampled with PIL, and
every full screen pixel-diffed against its round 7 twin. Contrast ratios are WCAG.

Score = one overall 0 to 10 across hierarchy, legibility, consistency, palette and colour
meaning, and polish. 8 is shippable for a polished indie game.

## Summary

| Feature | Screen | R7 | R8 |
|:-|:-|:-:|:-:|
| builds | levelup.png | 8 | 8 |
| builds | spoils.png | 8 | 8 |
| map-routes | act1_lanes_row2.png | 8 | 8 |
| map-routes | act1_lanes_bottom.png | 8 | 8 |
| map-routes | act1_lanes_card_text150.png | 8 | 8 |
| map-routes | toast_vs_teaser_text100.png | 9 | 9 |
| house-stakes | stakes_panel.png | 8 | 8 |
| house-stakes | stakes_prop.png | 8 | 8 |
| house-stakes | stakes_reveal_veteran.png | 8 | 8 |
| house-stakes | stakes_results_victory.png (+ embers_total crop) | 8 | 8 |
| gentle-nights | assist_tab_on_text100.png | 9 | 9 |
| gentle-nights | assist_tab_on_text150.png | 9 | 9 |
| gentle-nights | offer_card_text100.png | 8 | 8 |
| recap-restart | recap_melee.png | 9 | 9 |
| recap-restart | recap_ranged.png | 9 | 9 |
| recap-restart | recap_boss_text150.png | 8 | 8 |
| recap-restart | quick_roll_inline.png | 9 | 9 |
| recap-restart | tavern_news_focus.png (+ news_label crop) | 8 | 8 |
| bonds-keepsakes | keepsakes.png (+ keepsake_cost crop) | 7 | **8** |
| bonds-keepsakes | bonds.png | 8 | 8 |
| bonds-keepsakes | tavern_pips.png | 8 | 8 |
| bonds-keepsakes | bond_scene_ysolde_2.png | 9 | 9 |

**22 of 22 screens at 8 or above; mean 8.32** (round 7: 21 of 22, mean 8.27).

No regressions. Outside the claimed changes the diffs are fire, candle and lantern animation
frames, the focus inner line's pulse phase (Hearthlight H5 vs darker rungs, the Candle outline
is intact on every focused element), and one unclaimed icon change (Quake Gauntlet, below).

## Claims, checked in pixels

- **Keepsake "Cost:" line is Flame.** Samples Flame F4 `#E0602F` on Soot `#1C1622`, **4.96:1**,
  the only text colour in that line. Was Ember red F3 at 2.88:1. Fixed; the word "Cost:" keeps the
  non-colour cue.
- **Hostile text never falls through to Gold.** Every hostile word on the recap cards samples F4
  on Soot: "Swipe", "Arrow", "Shoulder Charge" (150%) and each killing hit in "Last hits". No Gold
  `#F7A13B` in any hostile text. `UiPalette.semantic_text` now clamps Gold, Spark or Candle back to
  Flame for hostile, failure and damage keys on dark backgrounds, matching the amendment. (Read for
  context; the score rests on the pixels.)
- **Embers totals are Flame.** "52" and "416" sample F4 on Umbra `#2E2536`, 4.10:1. The numerals
  measure 15 px cap (Jersey 15) at 100% and 20 px at 150%, so AA large (3:1) holds. Fixed.
- **News label centred.** The space left of the badge runs screen x 228 to 604; the label spans
  288 to 533: 60 screen px left, 71 right, so it sits about 3 game px left of centre. Was 56 vs 4
  game px. Fixed to within a pixel or three; good enough.

## Cross-cutting (round 8)

1. **Embers colour now splits three ways (should fix, new by contrast).** The recap totals and the
   map HUD ember count are Flame; the tavern HUD "185" (stakes_prop, tavern_pips, offer card) and
   the House Stakes header "Embers x1" are still Gold F5 `#F7A13B` on Umbra; Bonds "185 Embers" is
   Candle. Pixels there are unchanged from round 7, so no score drops, but §7 gives Embers to
   Flame and Gold means a crit. Fix: one `UiPalette` token for Embers numerals (Flame through
   `semantic_text`, Jersey 15 or larger on Umbra, or set on a Soot plate) and use it in the tavern
   HUD, the stakes header and the Bonds footer.
2. **Carried copy nits (optional).** "(up to 17 to 20)"; "Crit range +1 all night" vs "Crits on 1
   more face"; "ENTER Select" vs "Press to wager".

## Per screen

### builds/levelup.png: 8
Only the focus inner-line pulse frame differs. Cost lines Blood F2 on Straw.
- Optional (carried): pin the "Cost:" baseline across cards; "(17 to 20)".

### builds/spoils.png: 8
New Quake Gauntlet icon: it now reads as a plated fist over a cracked ground line, where round 7
was an unreadable lump. A quiet improvement.
- Optional (carried): Quake Gauntlet's cost starts two lines above the others; Counting Board has
  no stat chip, leaving a hole above "UNCOMMON".

### map-routes/act1_lanes_row2.png: 8
Lantern-glow frame only.
- Optional (carried): Safe pennant left of its tag, Greedy pennants right; pick one side.

### map-routes/act1_lanes_bottom.png: 8
Identical to round 7.
- Optional (carried): about 35 px of bare wood under the key.

### map-routes/act1_lanes_card_text150.png: 8
- Optional (carried): "88 gold, a relic." about 3 px from the torn edges.

### map-routes/toast_vs_teaser_text100.png: 9
Clean.

### house-stakes/stakes_panel.png: 8
- Cross-cutting 1: "Embers x1" header is Gold.
- Optional (carried): "ENTER Select" vs "Press to wager"; "No night won at stakes yet" lacks a full
  stop.

### house-stakes/stakes_prop.png: 8
- Cross-cutting 1 (HUD "185" Gold). Optional (carried): "Read the House Stakes" could be "House
  Stakes".

### house-stakes/stakes_reveal_veteran.png: 8
- Optional (carried): ragged body, about 30 px right margin vs 16 px left; widen the text box.

### house-stakes/stakes_results_victory.png: 8
"416" Flame, Jersey 15 (fixed).
- Optional (carried): "Walked out a winner" tight to the spotlight ellipse.

### gentle-nights/assist_tab_on_text100.png: 9
Only the focus pulse frame differs.

### gentle-nights/assist_tab_on_text150.png: 9
Unchanged in substance.

### gentle-nights/offer_card_text100.png: 8
- Optional (carried): hide the dimmed Tobin quote behind the offer.

### recap-restart/recap_melee.png: 9
Embers Flame; hostile text F4 throughout.

### recap-restart/recap_ranged.png: 9
Same.

### recap-restart/recap_boss_text150.png: 8
"52" Flame at Jersey 20.
- Optional (carried): the "Tonight's Tale" leader runs to the right edge when the value wraps;
  "The Cellar Warden" ends about 5 px from the frame.

### recap-restart/quick_roll_inline.png: 9
Ysolde's result in Gold matches her die's Gold numerals (§7), so acceptable.

### recap-restart/tavern_news_focus.png: 8
Label centred (above).
- Optional (new): the "New" badge's Ink edge reaches screen x 695 against the Oak fill ending at
  693, so it touches the button's inner rim on the right. Inset the badge 2 to 3 px.

### bonds-keepsakes/keepsakes.png: 8 (was 7)
Cost line Flame, 4.96:1 (fixed).
- Optional (carried): one crit phrasing; about 30 px of empty panel above the Carry button.

### bonds-keepsakes/bonds.png: 8
- Cross-cutting 1 ("185 Embers" Candle). Optional (carried): Pip's disabled button gives no
  reason; show "Pip is already Kin" on focus.

### bonds-keepsakes/tavern_pips.png: 8
- Optional (carried): a candle about 5 px off the left end of each of the three plates.

### bonds-keepsakes/bond_scene_ysolde_2.png: 9
Fire frame only.
- Optional (carried): about 40 px of empty box under two lines.
