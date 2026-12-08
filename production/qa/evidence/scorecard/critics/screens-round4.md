# Screen critique, round 4

Critic: senior UI and art critic (demanding). Date: 2026-12-08.
Basis: art bible §4.1 (master palette), §4.3 (semantic colours), §7 (UI/HUD visual direction,
including the close-X rule and world-label rule), and the round 3 verdict (`screens-round3.md`).
Screenshots are 1280 x 720 captures of the 640 x 360 game, so "px" below means **game px**
(halve the screenshot coordinate) unless marked "screen px". Colours were sampled from the PNGs.

Score = one overall 0 to 10 across hierarchy, legibility (incl. 150% text where shown),
consistency with the rest of the UI, palette and colour meaning, and polish. 8 is shippable for a
polished indie game.

## Summary

| Feature | Screen | R3 | R4 |
|:-|:-|:-:|:-:|
| builds | levelup.png (+ levelup_focus_crop3x) | 8 | 8 |
| builds | spoils.png | 8 | 8 |
| map-routes | act1_lanes_row2.png | 8 | 8 |
| map-routes | act1_lanes_bottom.png | 8 | 8 |
| map-routes | act1_lanes_card_text150.png (+ card150_crop2x, pennant_strip150_crop3x) | 7 | 8 |
| map-routes | toast_vs_teaser_text100.png | 8 | 8 |
| house-stakes | stakes_panel.png (+ stakes_close_x_crop3x, stakes_track_crop3x) | 7 | 7 |
| house-stakes | stakes_prop.png (+ stakes_prop_crop3x) | 7 | 8 |
| house-stakes | stakes_reveal_veteran.png | 8 | 8 |
| house-stakes | stakes_results_victory.png (+ results_focus_crop3x) | 8 | 8 |
| gentle-nights | assist_tab_on_text100.png | 8 | 8 |
| gentle-nights | assist_tab_on_text150.png | 8 | 8 |
| gentle-nights | offer_card_text100.png | 8 | 8 |
| recap-restart | recap_melee.png | 8 | 8 |
| recap-restart | recap_ranged.png | 7 | 8 |
| recap-restart | recap_boss_text150.png (+ recap_boss_card_crop2x) | 7 | 7 |
| recap-restart | quick_roll_inline.png | 8 | 8 |
| recap-restart | tavern_news_focus.png (+ news_tag_crop4x) | 7 | 6 |
| bonds-keepsakes | keepsakes.png | 8 | 8 |
| bonds-keepsakes | bonds.png | 8 | 8 |
| bonds-keepsakes | tavern_pips.png (+ tavern_pips_crop2x, front_door_prompt_crop2x) | 7 | 7 |
| bonds-keepsakes | bond_scene_ysolde_2.png (+ bond_dots_crop3x) | 8 | 7 |

**17 of 22 screens at 8 or above; mean 7.73** (round 3: 15 of 22, mean 7.68). Four at 7, one at 6.

Round 3's cross-cutting asks mostly landed:
- Focus is now full Candle `#F4EDE1` outside a Hearthlight H4 `#E07B23` ring on level-up, spoils,
  results, bonds, keepsakes and settings (sampled). Fixed.
- The stakes close X is clear of the info box. Fixed.
- Recap sprite cell is fixed width: the name column starts at screen x 900 on both melee and
  ranged. Fixed for normal enemies; the boss at 150% still overflows (below).
- Light sources behind world labels: **not fixed**. Mara's, Old Tobin's and Brenna's plates still sit
  directly under candles, and a new "..." bubble sits on the hearth fire.

Two regressions: the "New" tag now covers the primary button's label, and the bond scene's
speech bubble floats over the fire with no visible owner.

## Cross-cutting fixes (round 4)

1. **Light sources behind world labels (carried, now three screens).** No flame may touch or sit
   within 4 px of a plate or bubble edge. Either nudge plates and bubbles sideways at placement time
   (a plate-avoids-light pass over the known candle and hearth rects), or move the candles in the
   tavern dressing. Affects tavern_pips, bond_scene_ysolde_2, stakes_prop.
2. **Lift-on-focus must carry the focus ring with it.** On the House Stakes list the focused row
   lifts 1 px but its focus ring is drawn at the old rect, so the ring has no top edge, a Hearthlight
   orange left edge and Candle only on the right and bottom. Buttons and keepsake slots are correct;
   apply the same ring builder to list rows (§7 "Focus").
3. **One display name per character.** "Sister Ysolde" (bond scene) vs "Ysolde" (everywhere else);
   "Old Tobin" (nameplate, quote) vs "Tobin" (bonds, checklist). Pick one each; use the long form only
   as an eyebrow if wanted.

## Per screen

### builds/levelup.png: 8 (shippable)
Focus ring now full Candle outside an H4 ring (crop sampled `#F4EDE1`). Card hierarchy, stat chips,
rarity frames (Pewter common, Gold rare) and hint strip all consistent.
- Optional (carried): "Cost:" lines still float with the length of the effect text; pin a cost
  baseline. "(up to 17 to 20)" reads clumsily; "(max 17 to 20)" or "(17 to 20)".

### builds/spoils.png: 8 (shippable)
- Optional (carried): pin a cost baseline across cards (Quake Gauntlet's cost starts 2 lines above
  the others).

### map-routes/act1_lanes_row2.png: 8 (shippable)
- Optional (carried): Safe pennant sits left of its tag, Greedy pennants right; pick one side.

### map-routes/act1_lanes_bottom.png: 8 (shippable)
- Optional (carried): about 35 px of bare wood under the key; shorten the side panel or add the act
  emblem.

### map-routes/act1_lanes_card_text150.png: 8 (shippable, was 7)
Better: "Greedy lane: / 2 elites, / 88 gold, a relic." no longer strands a number; rewards are one
per line with icon then label; the hint strip plate now covers map content (no pennant pokes in).
- Optional: "88 gold, a relic." runs to within about 3 px of the parchment's torn edges; drop the
  trailing full stop or allow one more wrap. "Elite" sits 4 screen px under the preview image; add
  2 px. The key is pushed off at 150%, acceptable.

### map-routes/toast_vs_teaser_text100.png: 8 (shippable)
Toast studs now read as the standard 3 x 3 stud. No new issues.

### house-stakes/stakes_panel.png: 7
Better: the X is clear of the info box; the track now shows the Candle "you are here" flag at 0,
the earned Veteran milestone at 4 in Lichen with a tick, and the next prize at 8 as a dotted Gold
marker (clear and §4.3-correct); "Next prize: High Roller at 8 pts, +100 Embers" fits on one line.
- **Focus ring on the list is broken** (cross-cutting 2). On "Champions" the ring has no top edge;
  the left edge is H4 `#E07B23` only, right and bottom edges Candle. Draw the ring around the lifted
  rect, Candle outside H4 on all four sides, as on the buttons.
- "+2 pts" / "+1 pt" are Pewter `#988C94` on Oak `#85502F`, about 2.1:1. Use Bone N7 (or Candle) for
  the points; keep Pewter only for a disabled row.
- Optional: the hint strip says "ENTER Select" while the detail pane says "Press to wager"; say
  "ENTER Wager" in the strip when a row is focused.

### house-stakes/stakes_prop.png: 8 (shippable, was 7)
Better: the prompt has a caret pointing at the board, and the board carries the red shield from the
stakes panel on its header, so the prop is findable without the prompt.
- Ysolde's plate still sits under her table candle (cross-cutting 1).
- Optional: the prompt is 175 game px wide over an 40 px prop; "Read the House Stakes" could be
  "House Stakes" with the keycap.

### house-stakes/stakes_reveal_veteran.png: 8 (shippable)
"Let them come" is the focused state (Candle ring), which answers round 3's question.
- Optional: body text runs to about 18 px from the right frame but 16 px from the left; equalise.

### house-stakes/stakes_results_victory.png: 8 (shippable)
Focus ring on "Back to the tavern" now Candle `#F4EDE1` (crop sampled). Fixed.
- Optional: "Walked out a winner" sits about 3 px under the spotlight ellipse; drop it 2 px or
  raise the pedestal. The "ENTER Continue" strip sits bottom-right here and on recaps but centred on
  every other screen; centre it under the buttons or make right-aligned the rule for full pages.

### gentle-nights/assist_tab_on_text100.png: 8 (shippable)
No new issues.

### gentle-nights/assist_tab_on_text150.png: 8 (shippable)
- Optional (carried): "Every win still counts in full" is dropped at 150%; it is the reassurance
  this feature hinges on. "Lower is gentler." wraps to a second line; cut it and keep the
  reassurance.

### gentle-nights/offer_card_text100.png: 8 (shippable)
- Optional (carried): hide the dimmed Tobin quote parchment while the offer is up.

### recap-restart/recap_melee.png: 8 (shippable)
No new issues.

### recap-restart/recap_ranged.png: 8 (shippable, was 7)
Name column now matches melee (screen x 900); the archer and bow sit inside the cell with clearance.

### recap-restart/recap_boss_text150.png: 7
Better: boss name is Straw like the other recaps; the stray seal is gone at 150%.
- **The Warden sprite is clipped**: its raised arm is cut flat at the top of the sprite cell (crop
  shows a straight cut and a stray pixel above it), and the stage strip butts the frame's left inner
  edge. Scale the cell to the sprite's bounds for bosses (or use a boss portrait pose that fits), and
  keep 4 px inside the frame.
- "Gold in hand", "Relics carried", the breakdown line and the seed all drop at 150%. Gold is player
  information; keep it and drop the seed first.
- Optional: "Tonight's Tale" leader runs to the right edge and the value sits alone on the next line;
  at 150% put the value on the next line without a leader.

### recap-restart/quick_roll_inline.png: 8 (shippable)
"14, Coin and Charm" is Gold F5. Round 3 asked for Straw; on reflection §7 gives Ysolde's die Gold
numerals, so Gold here is consistent. Withdrawn.

### recap-restart/tavern_news_focus.png: 6 (was 7)
Better: the tag now clears the parchment's torn edge.
- **Regression: the "New" tag covers the primary button's label.** "Back to the tavern" reads
  "Back to the tave..." with the tag over "rn" (screen x 530 to 612, y 636 to 664). A label on the
  focused primary action must never be occluded. Put the tag on the button's top edge, overlapping
  the frame by at most 4 px and none of the text (top-right corner, outside the label's bounds), or
  widen the button so the label ends 10 px before the tag.

### bonds-keepsakes/keepsakes.png: 8 (shippable)
- The hint strip shows "▲▼ Choose" on a horizontal shelf; level-up and spoils show "◀▶ Choose" for
  the same layout. Show ◀▶ (or both if ▲▼ moves to the Carry button).
- Optional (carried): "Crit range +1 all night" vs level-up "Crits on 1 more face"; use one phrasing.
- Optional: the focused slot shows an extra H3 line inside the top of the ring (the 1 px lift);
  harmless but visible at 3x.

### bonds-keepsakes/bonds.png: 8 (shippable)
- Optional (carried): Pip's disabled button gives no reason; show "Pip is already Kin" on focus.

### bonds-keepsakes/tavern_pips.png: 7
Better: Mara's and Old Tobin's plates no longer touch; the front-door prompt has a caret.
- Every plate still sits directly under a candle (cross-cutting 1): Mara's flame is about 10 screen px
  above her plate, Old Tobin's about 8, Brenna's touches her plate's top edge.
- "Try the front door" floats about 125 game px above the player in an empty wall area; its caret
  points at nothing visible. Anchor it 8 px above the player's head (or over a visible door if the
  door is on screen).
- "Old Tobin" here vs "Tobin" in the checklist and bonds (cross-cutting 3).

### bonds-keepsakes/bond_scene_ysolde_2.png: 7 (was 8)
- **Regression: the "..." talk bubble floats over the hearth fire** (bond_dots_crop3x): its owner
  (Ysolde) is hidden behind the dialogue box, so the brightest thing in the upper scene is a bubble
  pointing into the flames. Hide world bubbles while the dialogue box is up (as nameplates are), or
  never place one over a light source (cross-cutting 1).
- "Sister Ysolde" here vs "Ysolde" elsewhere (cross-cutting 3, carried).
- Optional (carried): about 40 px of empty box under two lines; fine for a dialogue box that holds
  longer lines.
