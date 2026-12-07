# Screen critique, round 1

Critic: senior UI and art critic (demanding). Date: 2026-12-07.
Basis: art bible §4.1 (master palette), §4.3 (semantic colours), §7 (UI/HUD visual direction).
Screenshots are 1280 x 720 captures of the 640 x 360 game, so "px" below means **game px**
(halve the screenshot coordinate) unless marked "screen px".

Score = one overall 0 to 10 across hierarchy, legibility (incl. 150% text where shown),
consistency with the existing UI, palette discipline and polish. 8 is shippable.

## Summary

| Feature | Screen | Score |
|:-|:-|:-:|
| builds | levelup.png | 7 |
| builds | spoils.png | 6 |
| map-routes | act1_lanes_row2.png | 6 |
| map-routes | act1_lanes_bottom.png | 4 |
| map-routes | act1_lanes_card_text150.png | 5 |
| map-routes | toast_vs_teaser_text100.png | 5 |
| house-stakes | stakes_panel.png | 6 |
| house-stakes | stakes_prop.png | 6 |
| house-stakes | stakes_reveal_veteran.png | 6 |
| house-stakes | stakes_results_victory.png | 5 |
| gentle-nights | assist_tab_on_text100.png | 7 |
| gentle-nights | assist_tab_on_text150.png | 7 |
| gentle-nights | offer_card_text100.png | 5 |
| recap-restart | recap_melee.png | 5 |
| recap-restart | recap_ranged.png | 7 |
| recap-restart | recap_boss_text150.png | 5 |
| recap-restart | quick_roll_inline.png | 6 |
| recap-restart | tavern_news_focus.png | 5 |
| bonds-keepsakes | keepsakes.png | 6 |
| bonds-keepsakes | bonds.png | 5 |
| bonds-keepsakes | tavern_pips.png | 6 |
| bonds-keepsakes | bond_scene_ysolde_2.png | 7 |

Nothing reaches 8. The base kit (oak banners, parchment cards, Jersey type, key-hint strip) is
strong and consistent; what holds every screen back is collisions, empty space and colour drift.

## Cross-cutting fixes (apply once, lift many screens)

1. **Debug toasts in evidence.** "Data reloaded: dialogue/ysolde.json" (offer_card) and
   "Data reloaded: balance/rooms.json" (recap_melee) are visible. Suppress the hot-reload toast in
   capture runs and release builds, and recapture both shots.
2. **One cost colour.** Costs are Wine/Blood on parchment (levelup, spoils) but Flame F4 on Soot
   (keepsakes). Pick one rule: on parchment F2 Blood, on Soot F3 Ember red, always preceded by the
   word "Cost:" (bible §4.3: failure/negative = F3 plus a word).
3. **Lichen L3 is for heals and successes only (§4.3).** It is used for flavour and rules notes
   (stakes chip "Tonight's win...", "No wager ever shortens a wind-up...", keepsake buff line).
   Use Candle N8 for rules text, Straw W6 or Honey W5 for narrative asides; keep L3 for "+" heals
   and ticks.
4. **Gold F5 means crit / elite / coins (§4.3).** "Mid-swing" and "In the air, off screen" on the
   recap are Gold. Use Honey W5 for these context tags.
5. **Close X collides with the frame.** On every modal the round X sits on the top-right brass
   corner. Inset it 4 px inside the frame, or hang it fully outside with a 2 px gap; never
   centre it on the corner. Drop it entirely where the screen already has two exit buttons
   (results, recap).
6. **Button focus vs primary.** On results/recap the focused button is an outlined oak button
   while the unfocused "Straight back down" is a filled orange button, so the eye reads the wrong
   one as selected. Make both buttons the same oak style; focus = Candle outline + Straw label
   (the §7 hover state) and nothing else.
7. **Use the multiplication sign.** "Embers x1.45", "x2", "x1.75" should be "×" (check the Jersey
   Grid font has U+00D7; if not, add the glyph in `prep_jersey_font.py`).
8. **World prompts and nameplates must hide under modals** and must not be drawn over light
   sources (see offer_card, stakes_prop, tavern_pips).

## Per screen

### builds/levelup.png: 7
Good: clear banner, three equal cards, stat chips, rarity footer, rare frame reads gilded.
- Selected card (left) sits 3 px higher and has an orange bar peeking under its bottom edge
  (screen y 630 to 636). Bible says hover/focus lifts 1 px; make it 1 px and remove the stray bar
  or make it a full drop shadow in N1.
- Dead space: on cards 1 and 2 there is a 40 to 50 px gap between effect and cost. Anchor the
  cost/set/stat/rarity block to the bottom and vertically centre the effect in the space above,
  or shrink card height by 16 px.
- Widow: "Crit range +1 (cap 17 to / 20)." Rewrite to "Crits on 19 or 20 (max 17 to 20)." or
  set a non-breaking space so "to 20)." never wraps alone.
- Set progress "BRUISER 3>4" uses ">" as an arrow; use a drawn 5 px arrow glyph or "3 → 4".
- GAMBLER swatch is a hollow cream square that disappears on parchment; give each set swatch a
  1 px Ink outline and a filled colour (Gambler = Gold F5).
- Common frame on the selected card loses its plain-iron look under the orange focus glow;
  keep the rarity frame and put focus as a separate outer Candle outline.

### builds/spoils.png: 6
- Text density: Quake Gauntlet runs 3-line effect + 3-line cost and its cost ends with orphan
  "less." Tighten copy: "Heavies send a shockwave (12 +2/level)." / "Cost: light attacks -15%
  damage."
- Cost lines start at different heights in each card (screen y 446, 452, 496). Pin the cost
  block to a fixed baseline per row so the eye can compare cards horizontally.
- Orphan "x2)." on Counting Board: "Cost: crits deal ×1.75, not ×2."
- Skip card is as wide and tall as a relic, competes for attention and has a lone "GOLD" footer.
  Make Skip a narrower card (about 60% width) or a button under the row: "Skip: take 25 gold".
  Add a full stop or drop it consistently ("Take 25 gold instead" has none, others do).
- Selected-card lift and peeking bar: same fix as levelup.
- "UNCOMMON RELIC" footer is redundant with the Frost notched frame; shorten to "UNCOMMON".

### map-routes/act1_lanes_row2.png: 6
- Header "Act I, row 2" while the focused lane is row 3; the header must name the row the
  player is choosing, or say "Act I, row 2 of 8".
- Legend: Treasure and Greedy use near-identical orange pennant icons. Give Greedy a distinct
  shape (coin-purse pennant with a notch) and colour; currently colour alone separates them.
- Legend last row ("Safe") sits on the screen edge (screen y 703, 1 px from bottom). Add 4 px
  bottom padding or drop the legend to 3 rows by using 3 columns.
- "Something waits below" teaser is a pink not in the master palette. Use Ember red F3 with Ink
  outline, or Straw W6 if it is atmospheric rather than a warning.
- Lane pennant says "+88" gold but the card says "+22 gold": the card mixes the lane total and
  the room reward. Label them: "Lane: 2 elites, 88 gold, relic" and "This room: +22 gold +20 XP".
- Key-hint strip at bottom left sits directly on ladders with no backing; give it the same Soot
  plate used elsewhere.
- "Relics 2" in the HUD is the only text-only stat; give it a 16 px relic icon.

### map-routes/act1_lanes_bottom.png: 4
- **Overlap:** the translucent d20 badge sits on top of the legend word "Treasure"
  (screen x 1210 to 1260, y 650 to 700), making it read "Treas[die]e". Move the badge into the HUD
  bar or above the legend, never inside it.
- **Clipped:** legend "Boss" row is cut by the bottom edge; "Merchant" touches the right edge
  (screen x 1270). The legend needs 4 px padding on all sides and must scroll or reflow, not clip.
- Header still says "Act I, row 4" while the view shows rows 6 and 7; the detail card still
  shows "Elite" with no elite visible. The card and header must follow the scrolled view or the
  focus, not lag.
- The whole map is dimmed with no visible focus; if this is a transition frame, recapture at rest.
  If it is the resting state, the focused room needs a Candle outline (§7 interactable).
- Unexplored row 7 rooms are near-invisible (dark on dark); raise their outline to Dusk N4 so the
  shape of what is coming still reads.
- Floating green Safe pennant at top-left has no room under it; anchor pennants to their lane.

### map-routes/act1_lanes_card_text150.png: 5
- Card preview art is dropped at 150% (good choice), but the legend is reduced to the
  "CHAMBERS" header and a clipped "Fight" row. At 150% hide the legend entirely or move it into
  a toggle; never show a clipped fragment.
- "Down the stairs" wraps to two lines and the card body runs 10 lines; shorten the 150% copy:
  "Greedy lane: 2 elites, 88 gold, a relic."
- "Something waits below" runs into the side panel (ends at screen x 922, panel at 935); cap its
  width or right-align it 8 px inside the map.
- Card title "Fight" with body "The greedy way: 2 elites..." reads as a contradiction; same
  lane-vs-room labelling fix as row2.
- HUD at 150% has "Relics 2" and "Act I, row 3" nearly touching; drop "Relics" label to an icon.
- Ruler marker arrow overlaps the "3" numeral at left; offset it 3 px right.

### map-routes/toast_vs_teaser_text100.png: 5
- **Overlap:** the toast "Greedy purse: +14 gold" lands over the row-5 Fight room art and over
  the "Something waits below" teaser. Reserve a toast lane (top-centre under the HUD, or above
  the key-hint strip) that never overlaps room art or the teaser, or hide the teaser while a toast
  shows.
- The d20 badge again overlaps the legend (beside "Boss" and "Safe").
- Legend now four rows and its last row ("Greedy", "Safe") touches the bottom edge.
- Toast plate is a thin 1 px frame; give it the oak 9-slice so it reads as UI, not a tooltip.

### house-stakes/stakes_panel.png: 6
- **Logic/wording:** "Stake 9 pts" but "Next prize at 8 pts: High Roller". Either the prize is
  already earned (say "Prize reached: High Roller (+100 Embers)" with a tick) or the threshold
  text is wrong.
- Detail pane uses five text colours (Candle, Pewter, Lichen, Gold, Ash). Reduce to Candle body,
  Ash for secondary, one accent (Gold) for the prize. Lichen misuse per cross-cutting fix 3.
- List values mix units: chosen rows show "4 pts", unchosen show "+2". Use one format, e.g.
  "+2 pts" everywhere with chosen rows in Gold.
- "Veteran" in Frost C5 is a new semantic colour with no backup; use Honey W5 and a small horned
  pip (the §4.3 elite pip) so it reads without colour.
- Rank pips are 3 px squares with 1 px gaps; make them 5 x 5 with 2 px gaps and align their right
  edge to a fixed column (1-pip rows currently sit 10 px further right than 2-pip rows).
- Bottom progress track has ticks but no labels; label the prize thresholds (numbers under ticks)
  or drop the track.
- "Done" and the X do the same thing; drop the X.
- Orphan "Embers)" on the prize line: shorten to "Next prize: High Roller at 8 pts (+100 Embers)"
  on two balanced lines, or move the prize into the top chip row.

### house-stakes/stakes_prop.png: 6
- The "[E] Read the House Stakes" prompt sits directly above Pip's nameplate, so it reads as
  Pip's action. Anchor it over the board prop (screen x 560) and hide Pip's nameplate while the
  prompt shows, or offset nameplates vertically.
- "Ysolde" nameplate is drawn over the fireplace flame; the Y is lost. Give nameplates a 1 px Ink
  outline or a Soot backing plate and lift them above light sources.
- World prompt uses "[E]" text while the hint strip uses keycap art; use the keycap glyph in
  world prompts too.
- The board prop is a generic black slate with white lines; it should carry the House Stakes
  identity (oak frame, brass studs, a chalked "STAKES" header) so it reads at a glance.
- Quote attribution "Old Tobin" needs a leading rule before the name and Honey colour to separate it
  from the quote.

### house-stakes/stakes_reveal_veteran.png: 6
- Eight centred lines of body text. Centred paragraphs are hard to scan; left-align the body,
  keep only the title centred.
- Copy is one long paragraph; split into two short paragraphs with a 6 px gap: what changed
  (Veteran Nights are now wagers on the House Stakes board) and what you get (more Embers, wins
  at high stakes count as two hands). Cut "beside harder terms of every kind. Nothing is forced;"
  to "Nothing is forced."
- Key-hint strip offers "Choose" with up/down while only one button exists; show only
  "ENTER Show me the board" and "ESC Back".
- X overlaps the frame corner (cross-cutting fix 5).

### house-stakes/stakes_results_victory.png: 5
- **"Embers earned 0"** while Stakes shows +75 and House prize +100. If this is a count-up start
  frame, recapture at rest; if not, it is a bug. Also show the breakdown line under the total as
  the recap does ("Rooms 40  Gold 7  Stakes +75  Prize +100").
- Three headlines say the same thing: "The hand is won", "Walked out a winner", "The House is
  beaten". Keep the banner and one line; make the right panel's caption the player's title
  ("Walked out a winner") only.
- Left text column starts 5 px inside the torn parchment edge and the values end 5 px from the
  right edge; inset both by 8 px to match the §7 9-slice margin.
- 50 px of empty parchment between Embers earned and the seed; shrink the panel or move the
  seed directly under the total.
- Loose props on the table (key, coins, die) in the empty lower right read as interactables;
  remove or dim them below Dusk N4.
- Button focus ambiguity and redundant X (cross-cutting 5, 6).

### gentle-nights/assist_tab_on_text100.png: 7
- Toggle rows show "On" left-aligned in a full-width box while value rows are centred "< 60% >".
  Centre "On"/"Off" too and make the knob 8 x 6 px (currently about 4 x 4) so state reads without
  the word.
- "Reset Steadying (6% now)" spans the full width and breaks the label/value columns; place it
  in the value column under Steadying, label "Reset (now 6%)".
- Help text at the bottom is static; it should describe the focused row. "Steadying" is never
  explained anywhere on screen.
- "Cancel" and "Back" side by side are ambiguous. Use "Cancel" and "Save" (or "Keep changes").
- Tab bar is left-aligned with 40 px empty on the right; centre it under the banner.
- 70 px empty panel below the rows; shrink the list frame or move the help text up into it.

### gentle-nights/assist_tab_on_text150.png: 7
- Scales cleanly; the scrollbar is present but it is a thin Dusk line on the right of the value
  column and is easy to miss, and two rows (Steadying, Reset) are hidden. Add a "▼ more" cue at
  the list bottom and give the thumb Honey W5.
- Last visible row ("Extra starting Luck") sits on the list's bottom border; add 4 px padding.
- Same toggle, Cancel/Back and static-help fixes as at 100%.

### gentle-nights/offer_card_text100.png: 5
- Debug toast "Data reloaded: dialogue/ysolde.json" in the shot (cross-cutting 1).
- World prompt "[E] Try the front d..." and nameplate fragment "nna" are visible, cut by the
  modal edge. Hide world prompts and nameplates while any modal is open.
- Body text starts 3 px from the inner frame on the left and almost touches the right; use the
  8 px margin.
- Background dims the room but not the "Before the cellar" checklist or the Embers chip; dim all
  HUD under a modal equally.
- Copy is good in tone; trim to 4 lines: "The cellars have been hard on you, love. Gentle Nights
  means softer hits, longer warnings and a little extra Luck. Every win still counts in full.
  Change it any time in Settings, Assist."
- Buttons are different heights to text baseline (the right one has a Candle outline and sits
  2 px lower); align their tops.

### recap-restart/recap_melee.png: 5
- Debug toast "Data reloaded: balance/rooms.json" covers the wax seal and Mara's portrait base
  (cross-cutting 1).
- "Last hits 10 19 19 5 19" is a cryptic run of numbers. Separate with thin dots or bars and
  order oldest to newest with a label: "Last hits: 10 · 19 · 19 · 5 · **19**".
- "19 damage at 9 HP" is ambiguous; "19 damage with 9 HP left".
- "Mid-swing" in Gold violates §4.3 (cross-cutting 4).
- Header "What got you" is centred over the panel while the name/attack block is left-aligned
  beside the sprite; left-align the header with the block or centre the whole group.
- The enemy sprite is small in a large dark well; scale 2x (integer) or crop the well.
- 40 px of empty parchment under Embers earned.
- Redundant X and button-focus fixes (5, 6).

### recap-restart/recap_ranged.png: 7
Same layout as melee without the toast; reads well. Fixes: "Last hits" separators, Gold
"In the air, off screen" to Honey, X and focus fixes, empty parchment gap. Mara's line is
identical to the melee shot ("Wet through and beaten"); a ranged death in Act II could vary it.

### recap-restart/recap_boss_text150.png: 5
- **Collision:** the wax seal jumps to the top-left and overlaps the banner and the parchment
  corner. Pin the seal bottom-right at every text scale.
- **Truncation:** "The Missing Br..." Truncating a story name is worse than wrapping; at 150%
  allow the value to wrap under the label, or drop the dotted leader and right-align on a second
  line.
- The subtitle "You fell in ...", boss sprite, "Most damage" line and Mara's portrait/line all
  disappear at 150%. Keep at least the subtitle and the sprite; drop the dotted stat rows that
  are least important (Relics carried, Gold in hand) instead.
- Right panel has 60 px empty at the bottom after the tip; use it for the sprite.
- "Straight back down" text nearly touches its button edges and the button row is shifted left
  to make room for "ENTER Continue", which sits 10 px away. Give the hint strip its own line
  below the buttons at 150%.

### recap-restart/quick_roll_inline.png: 6
- The roll strip replaces the button row and sits on the parchment's bottom edge and Mara's
  portrait base; give it 6 px clearance from both or place it above the buttons.
- "d20 (14) = 14" is redundant; write "Ysolde's die: 14, Coin and Charm". If modifiers
  exist, show them as the §7 oak tags beside a small die icon rather than inline arithmetic.
- Two accent colours on one line (Gold for part, Candle for the rest); Gold only on the result.
- Strip centre is offset from the screen centre by about 10 px; centre it.

### recap-restart/tavern_news_focus.png: 5
- "New in the tavern" sits directly on the torn parchment edge in Gold with no backing; it is
  partly lost against the paper and touches the button top. Turn it into a small oak tag or a
  Spark dot badge on the button's top-right corner, with a 2 px gap.
- With focus on "Back to the tavern" both buttons are now filled orange; focus is only the
  outline. Cross-cutting fix 6.

### bonds-keepsakes/keepsakes.png: 6
- Bottom 45% of the panel is empty. Shrink the panel to content height or put a larger
  illustration/compare view of the selected keepsake there.
- Slot row is centred but the description block is left-aligned at the panel edge; centre the
  description under the row or left-align the row with the text.
- Empty "none" slot is an unlabelled circle; caption it "None" or use a hand-empty icon.
- Locked slot (whetstone) carries a tiny "+" spark with no meaning on screen; replace with a
  lock glyph and "Bond: Friends" on focus.
- Rank pips under each slot are 3 px; enlarge to 4 to 5 px with 2 px gaps and outline empties.
- "Gambler" and "Rank 2" in Ash are low contrast on Soot; use Pewter N6 at least.
- Buff line in Lichen and cost line in Flame: see cross-cutting 2 and 3; prefix the cost with
  "Cost:" to match the perk and relic cards.

### bonds-keepsakes/bonds.png: 5
- **Clipping:** "Tobin's Cracked Tuning For" is cut by the button column. Wrap item names to two
  lines, or move "Rank 1 of 3" beside the name and give the name the full width.
- **Alignment:** Brenna's button is about 4 px further right and narrower than the others; all
  five buttons need one x and one width.
- **Wording:** "Round, 15" is cryptic. Use "Buy a round" with the Ember icon and "15", e.g.
  "Buy a round  [ember] 15". Show the disabled state reason on focus ("Pip is already Kin").
- Mug pips: empty mugs are drawn as outlines whose handles touch the next mug, reading as
  "D(D(D". Add 2 px gap and fill empties with Umbra N3 so they read as empty mugs.
- "Nodding terms" overruns the progress bar width and nearly touches the icon column; widen the
  tier column 12 px or use a shorter tier name.
- Progress bars under tier names are empty for everyone except Pip, so in-tier progress is
  invisible; show partial fill or remove the bars.
- "185 Embers" lacks the ember icon used in the HUD chip.
- Bottom half of the panel is empty; shrink to content.
- "Given at Friends" reads oddly for a not-yet-given item: "Unlocks at Friends".

### bonds-keepsakes/tavern_pips.png: 6
- Nameplate mug pips are about 4 px tall and the empty ones read as "OO"; at 640 x 360 they need
  to be at least 6 x 7 px with 1 px gaps and filled empties (Umbra), or replace with a short
  "2/4" next to the name.
- "Mara" and "Brenna" nameplates sit over candle flames; add an Ink outline or Soot backing to
  nameplates (same fix as stakes_prop).
- "[E] Talk to Old Tobin" is anchored over the fireplace with no Tobin visible near it; anchor
  prompts above the NPC's head, and use the keycap glyph.
- Gap between name and pips differs (Mara 2 px, Brenna 1 px); fix to 3 px.

### bonds-keepsakes/bond_scene_ysolde_2.png: 7
Best screen of the set: clean dialogue box, strong portrait, good copy that echoes the keepsake
flavour line.
- Key-hint strip overlaps the dialogue box's bottom border (strip at screen y 682 to 710, frame
  at 690). Lift the dialogue box 12 px or move the strip below it.
- The "v" advance caret sits on the bottom-right frame corner; inset it 4 px.
- Portrait's bottom is cut by the frame and its hood breaks the top edge; if the break-out is
  intended, let it break out cleanly by 4+ px and give the bottom a 1 px Ink baseline.
- Speaker tab is wider than the name ("Sister Ysolde" with 30 px of dead tab); fit tab to name
  + 6 px. "Sister Ysolde" here vs "Ysolde" elsewhere: pick one display name.
- X overlaps the frame (cross-cutting 5).
