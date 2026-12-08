# Screen critique, round 6

Critic: senior UI and art critic (demanding). Date: 2026-12-08.
Basis: art bible §4.1 (master palette), §4.3 (semantic colours), §7 (UI/HUD visual direction,
including focus, the close-X rule and the world-label rule), and the round 5 verdict
(`screens-round5.md`). Screenshots are 1280 x 720 captures of the 640 x 360 game, so "px" below
means **game px** (halve the screenshot coordinate) unless marked "screen px". Colours were sampled
from the PNGs with PIL. All 36 PNGs in `round6/screens/` were viewed (22 screens plus 14 crops).

Score = one overall 0 to 10 across hierarchy, legibility (incl. 150% text where shown),
consistency with the rest of the UI, palette and colour meaning, and polish. 8 is shippable for a
polished indie game.

## Summary

| Feature | Screen | R5 | R6 |
|:-|:-|:-:|:-:|
| builds | levelup.png | 8 | 8 |
| builds | spoils.png | 8 | 8 |
| map-routes | act1_lanes_row2.png (+ map_focus_crop3x, map_focus_r5_vs_r6_crop3x) | 8 | 8 |
| map-routes | act1_lanes_bottom.png | 8 | 8 |
| map-routes | act1_lanes_card_text150.png (+ map_focus_card150_crop3x) | 8 | 8 |
| map-routes | toast_vs_teaser_text100.png | 8 | 9 |
| house-stakes | stakes_panel.png (+ stakes_focus_row_crop3x, stakes_pts_crop3x) | 8 | 8 |
| house-stakes | stakes_prop.png (+ stakes_prop_crop2x, ysolde_plate_kept_vs_lifted_crop2x) | 8 | 8 |
| house-stakes | stakes_reveal_veteran.png | 8 | 8 |
| house-stakes | stakes_results_victory.png (+ results_buttons_hint_crop2x) | 8 | 8 |
| gentle-nights | assist_tab_on_text100.png | 8 | 8 |
| gentle-nights | assist_tab_on_text150.png | 8 | 9 |
| gentle-nights | offer_card_text100.png | 8 | 8 |
| recap-restart | recap_melee.png | 8 | 8 |
| recap-restart | recap_ranged.png | 8 | 8 |
| recap-restart | recap_boss_text150.png (+ recap_boss_card_crop2x) | 8 | 8 |
| recap-restart | quick_roll_inline.png | 8 | 8 |
| recap-restart | tavern_news_focus.png (+ news_tag_crop4x) | 8 | 8 |
| bonds-keepsakes | keepsakes.png | 8 | 8 |
| bonds-keepsakes | bonds.png | 8 | 8 |
| bonds-keepsakes | tavern_pips.png (+ tavern_pips_crop2x, brenna_plate_crop2x, front_door_prompt_crop2x) | 7 | 8 |
| bonds-keepsakes | bond_scene_ysolde_2.png (+ bond_hearth_crop2x) | 8 | 8 |

**22 of 22 screens at 8 or above; mean 8.09** (round 5: 21 of 22, mean 7.95). None under 8, so
no fix below is blocking; every item is should-fix or optional.

Round 5's asks landed:
- **Map focus is Candle.** The focused room's corner brackets sample Candle N8 `#F4EDE1` over an
  Ink backing; the lane outline stays Hearthlight H4 `#E07B23`. The r5-vs-r6 crop shows the change
  cleanly and the elite meaning (Gold) no longer collides with focus. Fixed.
- **World labels are unlit.** Mara, Tobin, Brenna and Ysolde plates all sample exact Soot N2
  `#1C1622` fill, Ink N1 edge and Straw W6 `#F2CF8C` names; prompts are Soot with Candle text. One
  name colour, chosen on purpose, every plate identical. Fixed.
- **Brenna's plate is centred on Brenna** (plate centre about screen x 1022, Brenna about 1025).
  Fixed.
- **News tag reads as a badge:** Soot fill, Straw text, Candle dot, inset from the button bevel.
  Fixed.
- **150% Assist keeps "Every win still counts in full"** and drops "Lower is gentler." Fixed.

## Cross-cutting fixes (round 6)

1. **Focused button labels turn Spark (should fix, every screen with a focused button).** The
   focused label samples Spark F6 `#FFE27A` on Oak (results, recap, Bonds "Buy a round", Assist
   value, offer card, stakes reveal); unfocused labels are Candle. §7: "Spark is never a focus
   colour (it means a crit or a natural 20)". The Candle outline already carries focus, so the
   label tint is secondary, which is why no score drops for it, but it is the same class of error
   round 5 fixed on the map. Use Straw W6 (as the news tag and name plates now do) or keep Candle.
2. **Hostile text is Flame, not Ember red (optional).** The killing attack's name ("Swipe",
   "Arrow", "Shoulder Charge") and the killing hit in "Last hits" sample Flame F4 `#E0602F`. §4.3
   gives hostile meaning to Ember red F3 and Flame to fire, Might and Embers. F3 on Soot is low
   contrast, so Flame is defensible for legibility; if kept, record it as a §4.3 amendment
   ("hostile text on dark panels uses F4") so it stops being a silent exception.
3. **Carried copy nits (optional).** "(up to 17 to 20)" on Eagle Eye; "Crit range +1 all night"
   (keepsake) vs "Crits on 1 more face" (perk); "ENTER Select" vs "Press to wager" on the stakes
   panel.

## Per screen

### builds/levelup.png: 8 (shippable)
Focus Candle outside H4; rarity frames Pewter and Gold; stat chips from one source.
- Optional (carried): pin the "Cost:" baseline across cards (Iron Constitution's starts a line
  above Deep Reserves'); "(up to 17 to 20)" to "(17 to 20)".

### builds/spoils.png: 8 (shippable)
- Optional (carried): Quake Gauntlet's cost starts two lines above the others; pin a baseline.
- Optional (carried): Counting Board has no stat chip, leaving a hole above "UNCOMMON"; reserve
  the row or show the Finesse chip that Eagle Eye carries for the same Gambler path.

### map-routes/act1_lanes_row2.png: 8 (shippable)
Candle brackets fixed (above).
- Optional (carried): Safe pennant sits left of its tag, Greedy pennants right; pick one side.

### map-routes/act1_lanes_bottom.png: 8 (shippable)
- Optional (carried): about 35 px of bare wood under the key.

### map-routes/act1_lanes_card_text150.png: 8 (shippable)
Brackets stay Candle at 150% (crop).
- Optional (carried): "88 gold, a relic." runs within about 2 to 3 px of the parchment's torn
  edges; drop the full stop or tighten the wrap width.

### map-routes/toast_vs_teaser_text100.png: 9
Clean: Gold-framed toast matches coin meaning, sits clear of the lane tag, focus correct, nothing
carried. The one screen here that needs no note.

### house-stakes/stakes_panel.png: 8 (shippable)
Focus ring wraps the lifted row; points Bone on Oak; track tick at 4 is Lichen with a tick glyph.
- Optional (carried): "ENTER Select" vs "Press to wager"; say "ENTER Wager" in the strip or show
  the keycap in the pane.
- Optional: "Next: High Roller at 8 pts, +100 Embers" is Gold F5 `#F7A13B`; Embers are Flame
  (§4.3 stats/currency). Use Flame F4 or Straw.
- Optional: "No night won at stakes yet" has no full stop where the lines above do.

### house-stakes/stakes_prop.png: 8 (shippable)
Ysolde's plate unlit and identical to the others; the kept placement (beside the wall candle) is
better than the lifted one, which floats over the hearth smoke and crowds the fire.
- Optional (carried): "Read the House Stakes" could be "House Stakes".

### house-stakes/stakes_reveal_veteran.png: 8 (shippable)
- Optional (carried): body text ragged with a wider right margin (about 30 px right, 16 px left);
  widen the text box to match.

### house-stakes/stakes_results_victory.png: 8 (shippable)
Breakdown sums to 416; hint strip centred under the buttons.
- Cross-cutting 1 (Spark focused label).
- Optional (carried): "Walked out a winner" sits tight to the spotlight ellipse.

### gentle-nights/assist_tab_on_text100.png: 8 (shippable)
- Cross-cutting 1 ("< 60% >" in Spark).

### gentle-nights/assist_tab_on_text150.png: 9
Reassurance line kept, "Lower is gentler." dropped, scrollbar and "more" cue present, X on the
banner line per §7. The three-round carry is closed.

### gentle-nights/offer_card_text100.png: 8 (shippable)
No X, correctly (a question card).
- Optional (carried): hide the dimmed Tobin quote behind the offer.

### recap-restart/recap_melee.png: 8 (shippable)
- Optional (carried): "Last hits: 10 · 19 · 19 · 5 · 19" ends at screen x 1247 with the frame's Ink
  at 1252, about 2 px of clearance; trim to four hits or tighten the separators to keep 4 px.
- Cross-cutting 1 and 2.

### recap-restart/recap_ranged.png: 8 (shippable)
- Optional (carried): no "Last hits" row while melee and boss have one; show it or explain it.

### recap-restart/recap_boss_text150.png: 8 (shippable)
Sprite whole; Gold in hand kept at 150%.
- Optional (carried): "Tonight's Tale" leader still runs to the right edge with the value alone
  on the next line; drop the leader when the value wraps. "The Cellar Warden" ends about 5 px from
  the frame.

### recap-restart/quick_roll_inline.png: 8 (shippable)
Velvet die with Gold value line reads as Ysolde's; strip sits cleanly in the button row.
- Inherits melee's "Last hits" clearance.

### recap-restart/tavern_news_focus.png: 8 (shippable)
Tag now a proper inset badge.
- Cross-cutting 1: the Spark label next to a Straw badge makes the mismatch visible here; fixing
  cross-cutting 1 to Straw makes label and badge one family.

### bonds-keepsakes/keepsakes.png: 8 (shippable)
- Optional (carried): one crit phrasing (cross-cutting 3); about 30 px of empty panel between the
  lore line and the Carry button.

### bonds-keepsakes/bonds.png: 8 (shippable)
- Optional (carried): Pip's disabled button gives no reason; show "Pip is already Kin" on focus.
- Cross-cutting 1.

### bonds-keepsakes/tavern_pips.png: 8 (shippable, was 7)
Plates unlit and identical, Brenna's centred, front-door prompt anchored with a caret and the
kit keycap.
- Optional (carried): each of the three plates still has a candle about 5 px off its left end
  (Mara screen x 378 vs plate 400, Tobin 587 vs 608, Brenna 905 vs 925). It meets the 4 px rule
  but reads as a placement pattern; nudge one or two plates up 6 to 8 px so the rhythm breaks.

### bonds-keepsakes/bond_scene_ysolde_2.png: 8 (shippable)
Name tab Hearthlight H5 on Dark oak, Velvet on the hood only.
- Optional: the hearth fire now shows only as flame tips sitting on the dialogue frame's top edge
  (bond_hearth crop), which reads as a small fire on the box rather than in the hearth; either
  raise the camera 8 to 10 px so the grate shows or let the box cover the flames fully.
- Optional (carried): about 40 px of empty box under two lines.
