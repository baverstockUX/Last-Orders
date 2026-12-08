# Screen critique, round 5

Critic: senior UI and art critic (demanding). Date: 2026-12-08.
Basis: art bible §4.1 (master palette), §4.3 (semantic colours), §7 (UI/HUD visual direction,
including focus, the close-X rule and the world-label rule), and the round 4 verdict
(`screens-round4.md`). Screenshots are 1280 x 720 captures of the 640 x 360 game, so "px" below
means **game px** (halve the screenshot coordinate) unless marked "screen px". Colours were sampled
from the PNGs with PIL.

Score = one overall 0 to 10 across hierarchy, legibility (incl. 150% text where shown),
consistency with the rest of the UI, palette and colour meaning, and polish. 8 is shippable for a
polished indie game.

## Summary

| Feature | Screen | R4 | R5 |
|:-|:-|:-:|:-:|
| builds | levelup.png | 8 | 8 |
| builds | spoils.png | 8 | 8 |
| map-routes | act1_lanes_row2.png | 8 | 8 |
| map-routes | act1_lanes_bottom.png | 8 | 8 |
| map-routes | act1_lanes_card_text150.png | 8 | 8 |
| map-routes | toast_vs_teaser_text100.png | 8 | 8 |
| house-stakes | stakes_panel.png (+ stakes_focus_row_crop3x, stakes_pts_crop3x) | 7 | 8 |
| house-stakes | stakes_prop.png (+ stakes_prop_crop2x) | 8 | 8 |
| house-stakes | stakes_reveal_veteran.png | 8 | 8 |
| house-stakes | stakes_results_victory.png (+ results_buttons_hint_crop2x) | 8 | 8 |
| gentle-nights | assist_tab_on_text100.png | 8 | 8 |
| gentle-nights | assist_tab_on_text150.png | 8 | 8 |
| gentle-nights | offer_card_text100.png | 8 | 8 |
| recap-restart | recap_melee.png | 8 | 8 |
| recap-restart | recap_ranged.png | 8 | 8 |
| recap-restart | recap_boss_text150.png (+ recap_boss_card_crop2x) | 7 | 8 |
| recap-restart | quick_roll_inline.png | 8 | 8 |
| recap-restart | tavern_news_focus.png (+ news_tag_crop4x) | 6 | 8 |
| bonds-keepsakes | keepsakes.png | 8 | 8 |
| bonds-keepsakes | bonds.png | 8 | 8 |
| bonds-keepsakes | tavern_pips.png (+ tavern_pips_crop2x, front_door_prompt_crop2x) | 7 | 7 |
| bonds-keepsakes | bond_scene_ysolde_2.png (+ bond_hearth_crop2x) | 7 | 8 |

**21 of 22 screens at 8 or above; mean 7.95** (round 4: 17 of 22, mean 7.73). One at 7.

Round 4's asks landed:
- Stakes list focus ring now wraps the lifted row on all four sides, Candle outside H4 (crop).
  Fixed. Points are Bone N7 on Oak, not Pewter. Fixed.
- "New" tag sits inside the button after the label; "Back to the tavern" reads in full (tag
  sampled Soot fill, Straw text, Candle dot). Fixed.
- Warden sprite fits its cell with the raised arm whole; Gold in hand kept at 150%, seed dropped
  first. Fixed.
- Bond scene "..." bubble is gone; name tab reads "Ysolde". Fixed.
- Candles no longer sit under plates: nearest flame halo is 5 to 6 px from a plate edge on Mara,
  Tobin and Brenna, and about 11 px from Ysolde's. Meets the 4 px rule.
- Front-door prompt anchored over the player's head with a caret. Fixed. "Tobin" everywhere. Fixed.
- Keepsakes hint strip shows ◀▶. Fixed. Results hint strip is centred under the buttons. Fixed.

## Cross-cutting fixes (round 5)

1. **Map focus is Gold, not Candle (should fix, 4 screens).** The focused room on the Act 1 map
   (row2, bottom, card150, toast) is marked by corner brackets sampled Gold F5 `#F7A13B`, with the
   lane's rooms outlined in the same Gold. §7: focus is always a Candle N8 outline outside the
   element; §4.3 gives Gold to coins, crits and the **elite rim**, and the focused room here is an
   Elite, so the focus mark and the elite meaning share one colour. Draw the focused room's
   brackets in Candle (outside an H4 ring, as on buttons) and keep Gold/H4 for the lane outline.
   Not scored down this round because every other focus in the game is now correct, but this is
   the last place the rule is broken.
2. **World labels are lit by the scene (should fix).** Nameplate text samples differently per plate:
   Mara `#D9BA7F`, Brenna `#C4A874`, Ysolde `#D4B57C`, and plate fills `#1A1420`/`#19131E` rather
   than Soot `#1C1622`. The prompt plate on the same screen is exact Soot and Candle `#F4EDE1`.
   Labels are taking the room's CanvasModulate or light; put name plates on the same unlit layer as
   prompts so every plate is identical, and pick one name colour (Straw W6 or Candle N8) on purpose.
3. **Carried copy nits (optional).** "(up to 17 to 20)" on Eagle Eye; "Crit range +1 all night"
   (keepsake) vs "Crits on 1 more face" (perk); "ENTER Select" vs "Press to wager" on the stakes
   panel.

## Per screen

### builds/levelup.png: 8 (shippable)
Focus Candle outside H4; rarity frames Pewter and Gold; stat chips consistent.
- Optional (carried): pin the "Cost:" baseline across cards; "(up to 17 to 20)" to "(17 to 20)".

### builds/spoils.png: 8 (shippable)
- Optional (carried): Quake Gauntlet's cost starts two lines above the others; pin a baseline.
- Optional: Counting Board (Gambler) has no stat chip where Eagle Eye (Gambler) on level-up carries
  Finesse, leaving a hole above "UNCOMMON". Show the chip or reserve its row consistently.

### map-routes/act1_lanes_row2.png: 8 (shippable)
- Cross-cutting 1 (Gold focus brackets).
- Optional (carried): Safe pennant sits left of its tag, Greedy pennants right; pick one side.

### map-routes/act1_lanes_bottom.png: 8 (shippable)
- Optional (carried): about 35 px of bare wood under the key.

### map-routes/act1_lanes_card_text150.png: 8 (shippable)
- Optional (carried): "88 gold, a relic." runs within about 2 px of the parchment's torn edges;
  drop the full stop.

### map-routes/toast_vs_teaser_text100.png: 8 (shippable)
No new issues.

### house-stakes/stakes_panel.png: 8 (shippable, was 7)
Focus ring and point contrast fixed (above). Track markers stay §4.3-correct.
- Optional (carried): strip says "ENTER Select", pane says "Press to wager" with no key; show the
  keycap in the pane or say "ENTER Wager" in the strip.

### house-stakes/stakes_prop.png: 8 (shippable)
Ysolde's plate cleared of the table candle; a wall candle sits about 11 px to its left, fine.
- Cross-cutting 2 (lit label).
- Optional (carried): "Read the House Stakes" could be "House Stakes".

### house-stakes/stakes_reveal_veteran.png: 8 (shippable)
- Optional (carried): body text is ragged with a wider right margin (lines end about 35 px from the
  right frame, 16 px from the left); widen the text box or justify the wrap width.

### house-stakes/stakes_results_victory.png: 8 (shippable)
Hint strip centred under the buttons; focus correct; breakdown sums to 416.
- Optional: "Walked out a winner" still sits tight to the spotlight ellipse.

### gentle-nights/assist_tab_on_text100.png: 8 (shippable)
No new issues.

### gentle-nights/assist_tab_on_text150.png: 8 (shippable)
X moves up onto the banner line as §7 asks.
- Optional (carried, third round): "Every win still counts in full" is still dropped at 150% while
  "Lower is gentler." wraps. Cut "Lower is gentler." at 150% and keep the reassurance.

### gentle-nights/offer_card_text100.png: 8 (shippable)
- Optional (carried): hide the dimmed Tobin quote while the offer is up.

### recap-restart/recap_melee.png: 8 (shippable)
- Optional: "Last hits: 10 · 19 · 19 · 5 · 19" ends about 1 px from the frame's inner edge
  (screen x 1248); trim to the last four hits or shrink the spacing so it keeps 4 px.

### recap-restart/recap_ranged.png: 8 (shippable)
- Optional: no "Last hits" row here while melee and boss have one; show it (or say why it is absent).

### recap-restart/recap_boss_text150.png: 8 (shippable, was 7)
Sprite whole, Gold in hand kept, seed dropped first.
- Optional (carried): "Tonight's Tale" still has a leader running to the right edge with the value
  alone on the next line; drop the leader when the value wraps. "The Cellar Warden" ends about 5 px
  from the frame.

### recap-restart/quick_roll_inline.png: 8 (shippable)
No new issues.

### recap-restart/tavern_news_focus.png: 8 (shippable, was 6)
Label fully visible; tag inside the button.
- Optional: the tag fills the button's full inner height and sits about 1 px from its right bevel;
  inset it 2 px on all sides so it reads as a badge, not a second button.

### bonds-keepsakes/keepsakes.png: 8 (shippable)
- Optional (carried): one crit phrasing (cross-cutting 3). About 30 px of empty panel between the
  lore line and the Carry button.

### bonds-keepsakes/bonds.png: 8 (shippable)
- Optional (carried): Pip's disabled button gives no reason; show "Pip is already Kin" on focus.

### bonds-keepsakes/tavern_pips.png: 7
Candles, front-door prompt and the Tobin name are fixed. Two new problems from the plate-avoids-light
pass:
- **Brenna's plate is no longer centred on Brenna.** Plate spans screen x 1030 to 1225 (centre about
  1128); Brenna stands at about 1025, so the plate overhangs about 50 game px to her right and floats
  over empty wall. Mara's (477 vs 500) and Tobin's (688 vs 672) stay centred. When the light pass
  moves a plate, move it vertically first (up 6 to 8 px) or shift by the minimum needed, and cap
  horizontal offset at about 12 px from the owner's centre.
- **Plates are lit by the room** (cross-cutting 2): Brenna's name is visibly dimmer than Mara's
  (`#C4A874` vs `#D9BA7F`), and the prompt on the same screen is a different, unlit Candle. Render
  plates unlit.
- Optional: all three plates now have a candle hugging their left end, which reads as a pattern;
  once plates move vertically this resolves itself.

### bonds-keepsakes/bond_scene_ysolde_2.png: 8 (shippable, was 7)
Bubble gone, name consistent, Velvet stays on Ysolde's hood only.
- Optional: the fire's flame tips poke 2 to 3 px above the dialogue frame's top edge; either let the
  box cover them or leave 4 px.
- Optional (carried): about 40 px of empty box under two lines.
