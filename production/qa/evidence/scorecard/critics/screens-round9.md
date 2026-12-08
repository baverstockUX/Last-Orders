# Screen critique, round 9

Critic: senior UI and art critic (demanding). Date: 2026-12-08.
Basis: art bible §4.3 (semantic colours, with the "Hostile text on dark panels" amendment), §7
(UI/HUD, including "Embers as a Flame ember icon"), and the round 8 verdict (`screens-round8.md`).
Screens are 1280 x 720 captures of the 640 x 360 game; "px" means game px unless marked "screen
px". Contrast ratios are WCAG.

Evidence: the 6 recaptured screens and 4 r8-vs-r9 crops in `round9/screens/` were viewed and
sampled with PIL, and each recaptured screen was pixel-diffed against its round 8 twin. The other
16 screens are scored from `round8/screens/`. None of them carries a tavern HUD or an Embers figure
outside the recap totals, which round 8 already found Flame, so nothing in them is touched by the
claimed changes. They were taken as unchanged. Keepsakes and stakes_reveal_veteran were checked
again for stray Embers text and have none.

Score = one overall 0 to 10 across hierarchy, legibility, consistency, palette and colour
meaning, and polish. 8 is shippable for a polished indie game.

## Summary

| Feature | Screen | R8 | R9 |
|:-|:-|:-:|:-:|
| builds | levelup.png | 8 | 8 |
| builds | spoils.png | 8 | 8 |
| map-routes | act1_lanes_row2.png | 8 | 8 |
| map-routes | act1_lanes_bottom.png | 8 | 8 |
| map-routes | act1_lanes_card_text150.png | 8 | 8 |
| map-routes | toast_vs_teaser_text100.png | 9 | 9 |
| house-stakes | stakes_panel.png (+ embers_stakes crop) | 8 | 8 |
| house-stakes | stakes_prop.png (+ embers_hud crop) | 8 | 8 |
| house-stakes | stakes_reveal_veteran.png | 8 | 8 |
| house-stakes | stakes_results_victory.png | 8 | 8 |
| gentle-nights | assist_tab_on_text100.png | 9 | 9 |
| gentle-nights | assist_tab_on_text150.png | 9 | 9 |
| gentle-nights | offer_card_text100.png | 8 | 8 |
| recap-restart | recap_melee.png | 9 | 9 |
| recap-restart | recap_ranged.png | 9 | 9 |
| recap-restart | recap_boss_text150.png | 8 | 8 |
| recap-restart | quick_roll_inline.png | 9 | 9 |
| recap-restart | tavern_news_focus.png (+ news_badge crop) | 8 | 8 |
| bonds-keepsakes | keepsakes.png | 8 | 8 |
| bonds-keepsakes | bonds.png (+ embers_bonds crop) | 8 | 8 |
| bonds-keepsakes | tavern_pips.png | 8 | 8 |
| bonds-keepsakes | bond_scene_ysolde_2.png | 9 | 9 |

**22 of 22 screens at 8 or above; mean 8.32** (round 8: 22 of 22, mean 8.32).

No score drops and no score rises. The round 8 cross-cutting fault (Embers split three ways) is
fixed. The tavern HUD font change brings a small new layout fault (below). It costs no score, but
it should be fixed.

## Claims, checked in pixels

- **One Flame Embers colour.** Each of these samples Flame F4 `#E0602F` and no other text colour:
  the tavern HUD "185" (stakes_prop, tavern_pips), the House Stakes header "Embers x1" and the Bonds
  footer "185 Embers".
  - The HUD and the header sit on Umbra `#2E2536` at 4.1:1. Both are large enough for AA large
    (3:1): the HUD numerals measure 15 px cap (screen y 26 to 55) and the header 15 px.
  - The Bonds footer sits on Soot `#1C1622` at 4.96:1, where Jersey 10 is enough.
  - On the offer card's dim layer the HUD figure dims with everything else: `#622C1D`, about the
    same weight as the dimmed checklist `#5F4634`.
  - Two Embers figures remain off the token. In both cases the alternative would fail contrast, so
    this is defensible: "+100 Embers" in the stakes "Next:" line is Straw F `#F2CF8C` on Umbra, at
    Jersey 10, where Flame would be 4.1:1 at small size. The "15" on Bonds' "Buy a round" buttons is
    Candle on Oak, where Flame would fail. Fixed, but the claim's "everywhere" overstates it.
- **News badge inset.** At screen y 642 the badge's Ink edge ends at x 688. Oak fill runs from 690
  to 699 and the inner rim starts at 700: 5 px of Oak, as claimed. This was done by widening the
  button 3 px each side, not by moving the badge.
  - The "Straight back down" button moved right by the same amount, so the 10 px gap between the
    buttons holds and the pair stays centred: screen 214 to 1063, midpoint 638.5.
  - The label now has 64 screen px of fill on its left and 73 on its right before the badge, so it
    sits about 2 px left of centre. That is acceptable. Fixed.

## New problem (should fix)

**Tavern HUD plate after the switch to Jersey 15** (stakes_prop, tavern_pips, offer card). The
plate grew 6 px taller to hold the 15 px numerals (screen y 14 to 72, was 14 to 60), and three
things now look unfinished:
1. **The icon is too small for the numerals.** The ember icon is still about 9 x 10 px. Beside a
   15 px cap figure it reads as a bullet, not a currency glyph. §7 sets HUD icons at 16 x 16 on
   20 x 20 slots.
2. **The numerals sit off centre.** Inside the fill (screen y 20 to 65) they leave 3 px above and
   5 px below. The icon is centred, so the icon and the figure are 1 px apart vertically.
3. **The plate is mostly empty on the right.** The figure ends at screen x 1187 and the plate fill
   runs to about 1262, leaving about 37 px of bare Umbra on the right. At the old size this read as
   room to grow. At 15 px it reads as a left-heavy plate.

Fix:
- Use the 16 x 16 ember icon, or a 2x-clean 12 px version, centred on the numeral cap.
- Centre the numerals on the fill: 4 px above, 4 px below.
- Either fit the plate to its content plus 8 px of padding on each side (keeping its right edge on
  the 16 px screen margin) or right-align the figure.

The Ink drop shadow the Gold numerals had in round 8 is gone. That matches the recap "52" and
needs no shadow on Umbra, so it is not a fault.

## Cross-cutting (round 9)

1. **Flame now means both "price or hostile" (§4.3 amendment) and "Embers" (§7).** These are two
   meanings for one colour. The keepsake "Cost:" line and the Embers footer are never on the same
   screen in this set, and both have non-colour cues (the word "Cost:", the ember icon), so this is
   acceptable. Keep the ember icon beside every Embers figure so that the icon, not the hue,
   carries the currency meaning.
2. **Carried copy nits (optional).** "(up to 17 to 20)"; "Crit range +1 all night" vs "Crits on 1
   more face"; "ENTER Select" vs "Press to wager".

## Per screen

Unchanged screens keep their round 8 notes; only the changes are listed for them.

### builds/levelup.png: 8
Unchanged. Optional (carried): pin the "Cost:" baseline across cards; "(17 to 20)".

### builds/spoils.png: 8
Unchanged. Optional (carried): Quake Gauntlet's cost starts two lines high; Counting Board has no
stat chip.

### map-routes/act1_lanes_row2.png: 8
Unchanged. Optional (carried): put the pennants on one side of their tags.

### map-routes/act1_lanes_bottom.png: 8
Unchanged. Optional (carried): about 35 px of bare wood under the key.

### map-routes/act1_lanes_card_text150.png: 8
Unchanged. Optional (carried): "88 gold, a relic." about 3 px from the torn edges.

### map-routes/toast_vs_teaser_text100.png: 9
Unchanged.

### house-stakes/stakes_panel.png: 8
"Embers x1" is now Flame at 15 px cap on Umbra (fixed). The other differences from round 8:
- Three wager icons redrawn and cleaner (Cold Hearths, Lean Purses, The House's Cut).
- The focus pulse is in a different phase; the Candle outer line is intact.
- Hint strip background frame.
- Optional: "+100 Embers" in the Next line is Straw. Either put the ember icon after the number,
  or set the line on a Soot plate and take it to Flame.
- Optional (carried): "ENTER Select" vs "Press to wager"; "No night won at stakes yet" lacks a full
  stop.

### house-stakes/stakes_prop.png: 8
HUD "185" is Flame, Jersey 15 (fixed).
- New problem (above): undersized icon, numerals 1 px high, empty right half of the plate.
- Optional (carried): "Read the House Stakes" could be "House Stakes".

### house-stakes/stakes_reveal_veteran.png: 8
Unchanged. Optional (carried): ragged body; widen the text box.

### house-stakes/stakes_results_victory.png: 8
Unchanged. Optional (carried): "Walked out a winner" tight to the spotlight.

### gentle-nights/assist_tab_on_text100.png: 9
Unchanged.

### gentle-nights/assist_tab_on_text150.png: 9
Unchanged.

### gentle-nights/offer_card_text100.png: 8
The dimmed HUD is larger but dims correctly.
- New problem (above), seen dimmed.
- Optional (carried): hide the dimmed Tobin quote behind the offer.

### recap-restart/recap_melee.png: 9
Unchanged.

### recap-restart/recap_ranged.png: 9
Unchanged.

### recap-restart/recap_boss_text150.png: 8
Unchanged. Optional (carried): the "Tonight's Tale" leader; "The Cellar Warden" about 5 px from the
frame.

### recap-restart/quick_roll_inline.png: 9
Unchanged.

### recap-restart/tavern_news_focus.png: 8
Badge inset 5 px (fixed). The label sits within about 2 px of centre. The only other differences
are the background plank texture at the left edge and the focus pulse phase.

### bonds-keepsakes/keepsakes.png: 8
Unchanged. Optional (carried): one crit phrasing; about 30 px of empty panel above the Carry
button.

### bonds-keepsakes/bonds.png: 8
"185 Embers" is Flame on Soot, 4.96:1 (fixed). The other differences are the background below the
panel and the focus pulse phase.
- Optional (carried): Pip's disabled button gives no reason; show "Pip is already Kin" on focus.
- Optional (new observation, unchanged pixels): the focused "Buy a round" Candle outline ends at
  screen x 1244, against the frame's Ink at 1246, so it touches the frame with no gap. The footer
  also ends 2 px from the frame. Pull the button column and the footer in by 3 px.

### bonds-keepsakes/tavern_pips.png: 8
HUD "185" is Flame (fixed).
- New problem (above).
- Optional (carried): a candle about 5 px off the left end of each name plate.

### bonds-keepsakes/bond_scene_ysolde_2.png: 9
Unchanged. Optional (carried): about 40 px of empty box under two lines.
