# Screen critique, round 2

Critic: senior UI and art critic (demanding). Date: 2026-12-07.
Basis: art bible §4.1 (master palette), §4.3 (semantic colours), §7 (UI/HUD visual direction),
and the round 1 verdict (`screens-round1.md`) for what was asked.
Screenshots are 1280 x 720 captures of the 640 x 360 game, so "px" below means **game px**
(halve the screenshot coordinate) unless marked "screen px". Colours named here were sampled from
the PNGs, not guessed.

Score = one overall 0 to 10 across hierarchy, legibility (incl. 150% text where shown),
consistency with the existing UI, palette and colour meaning, and polish. 8 is shippable.

## Summary

| Feature | Screen | R1 | R2 |
|:-|:-|:-:|:-:|
| builds | levelup.png (+ levelup_focus_crop3x.png) | 7 | 7 |
| builds | spoils.png | 6 | 7 |
| map-routes | act1_lanes_row2.png (+ legend_crop3x, greedy_tally_crop4x) | 6 | 7 |
| map-routes | act1_lanes_bottom.png | 4 | 7 |
| map-routes | act1_lanes_card_text150.png | 5 | 7 |
| map-routes | toast_vs_teaser_text100.png | 5 | 7 |
| house-stakes | stakes_panel.png | 6 | 8 |
| house-stakes | stakes_prop.png | 6 | not captured |
| house-stakes | stakes_reveal_veteran.png | 6 | 8 |
| house-stakes | stakes_results_victory.png | 5 | 7 |
| gentle-nights | assist_tab_on_text100.png | 7 | 8 |
| gentle-nights | assist_tab_on_text150.png | 7 | 7 |
| gentle-nights | offer_card_text100.png | 5 | 8 |
| recap-restart | recap_melee.png | 5 | 7 |
| recap-restart | recap_ranged.png | 7 | 7 |
| recap-restart | recap_boss_text150.png | 5 | 6 |
| recap-restart | quick_roll_inline.png | 6 | 7 |
| recap-restart | tavern_news_focus.png | 5 | 6 |
| bonds-keepsakes | keepsakes.png | 6 | 8 |
| bonds-keepsakes | bonds.png | 5 | 8 |
| bonds-keepsakes | tavern_pips.png (+ tavern_pips_crop2x.png) | 6 | 6 |
| bonds-keepsakes | bond_scene_ysolde_2.png | 7 | 8 |

Seven of 21 captured screens reach 8 (stakes panel, stakes reveal, assist 100%, offer card,
keepsakes, bonds, bond scene). No screen went backwards. Round 1's cross-cutting fixes landed well:
debug toasts gone, Lichen and Gold misuse cleaned up (map teaser is now Straw `#F2CF8C`, "Mid-swing"
is Honey `#D9A066`, keepsake cost is Ember red `#B3322F` with "Cost:"), "×" used throughout,
results/recap buttons share one oak style with Candle-outline focus, world prompts hide under modals.
**`stakes_prop.png` is missing from round 2**: the prop and its "[E]" prompt cannot be judged
and stay at the round 1 score until captured.

## Cross-cutting fixes (round 2)

1. **Stray orange dot under the results parchment.** A Gold/Flame dot (`#F7A13B`/`#E0602F`) sits
   at screen (68, 643) on recap_melee, recap_ranged, quick_roll, recap_boss and results. It reads as
   a misplaced notification badge. Remove it, or if it is the "news" spark, draw it only when there is
   news and attach it to the tag it belongs to.
2. **Nameplates and world prompts in the tavern** still have no backing (tavern_pips) and the world
   prompt still uses typed "[E]" instead of the keycap art from the hint strip. Same fix as round 1:
   Soot plate or 1 px Ink outline, keycap glyph.
3. **Redundant X.** The X is now inset correctly, but it still doubles a labelled exit on the reveal
   (ESC Back), settings (Cancel), keepsakes, bonds and bond scene (ESC Close). Either keep the X on
   every modal as a mouse affordance (then fine, it is consistent) or drop it everywhere a button or
   key exits. Pick one and write it into §7.
4. **Focus colour.** Keepsake focus is Spark F6 (`#FFE27A`); everywhere else focus is a Candle N8
   outline. §4.3 reserves Spark for crits and natural 20s. Use Candle.
5. **"Fumble" in rules copy.** Eagle Eye's cost reads "your attacks fumble on a natural 1 or 2"; the
   bible (amended 2026-12-07) calls a natural 1 a glancing blow, word "GLANCE". Rewrite: "Cost: a
   natural 1 or 2 is a glancing blow."

## Per screen

### builds/levelup.png: 7
Better: selected lift is now 1 px with no stray bar, set swatches are filled and outlined, the arrow
is a drawn glyph, rare frame reads gilded, focus is a separate outer outline.
- Effect-to-cost spacing still differs per card: cards 1 and 2 have a blank line before "Cost:",
  card 3 has none because the effect wraps. Pin the cost block to a fixed top (same y on every card)
  and let the effect sit above it.
- "Crit range +1 (cap / 17 to 20)." still wraps mid-parenthesis. Write "Crits on 1 more face
  (up to 17 to 20)." or force a non-breaking space between "cap" and "17".
- Copy uses "fumble" (cross-cutting 5).
- 30 px dead band under the cards and no key-hint strip; every other modal has one. Add
  "◀▶ Choose  ENTER Take" at the bottom.

### builds/spoils.png: 7
Better: Skip is a narrower card, copy tightened, "×1.75" fixed, footers shortened to "UNCOMMON".
- Cost lines still start at different heights (Quake Gauntlet at screen y 440, the other two at 442
  after a blank line). Same fixed-baseline fix as levelup.
- Skip card is two-thirds empty parchment and its bottom has no footer while the others do. Shorten it
  to content height and centre it vertically, or turn it into a button under the row.
- Counting Board has no stat chip so its set line floats 46 screen px lower than its siblings'.
  Reserve the chip slot (empty) so footers align across the row.
- No key-hint strip (same as levelup).

### map-routes/act1_lanes_row2.png: 7
Better: header now "row 2 of 7", lane-vs-room labelling is clear ("Greedy lane... / This room:"),
Greedy and Safe have distinct icons, teaser is Straw, legend has bottom padding.
- Card button says "Down the stairs" here but "Go" in the 150% and bottom views and in the hint strip.
  One label: "Go" (it matches ENTER Go).
- Legend header "CHAMBERS" lists Greedy and Safe, which are lanes, not chambers. Split into
  "CHAMBERS" and "LANES" or rename the header "KEY".
- Key-hint strip still has no plate; the Safe pennant at screen (140, 668) shows through behind
  "Choose path". Give the strip the Soot plate used on the tavern screens.
- Lane tally plate (greedy_tally_crop4x) puts the Greedy pennant outside its plate with a 1 px gap;
  either put the pennant inside the plate as the first glyph (as "No elites" does with its icons) or
  give it a clear 3 px gap.
- Below the legend is an empty wood panel with a stray 1 px vertical line (screen x 1190). Fill with
  the act emblem or shorten the side panel.

### map-routes/act1_lanes_bottom.png: 7
Big step up: nothing overlaps the legend, nothing is clipped, unexplored rooms are outlined and read,
the card says "Looking ahead" and explains itself.
- Teaser is "SOMETHING WAITS BELOW" in caps here and sentence case on row2. One case (sentence case,
  as Jersey body text elsewhere).
- Legend gains a Hearth row here, so the legend's height and layout jump as the player scrolls. Show
  every chamber type for the act at all times, or reserve the slot.
- The "?" preview in the card is a near-black box; use a dim silhouette of the next act's emblem or the
  Ledger page texture so the card is not a black hole.

### map-routes/act1_lanes_card_text150.png: 7
Better: legend hidden at 150% instead of clipped, card copy wraps cleanly, ruler marker no longer hits
the numeral.
- "Something waits below" ends 5 px from the side panel (screen x 915 vs 935). Cap its width or
  centre it on the map column with 8 px clearance.
- The "×2 +88" tally plate overlaps the focused room's corner bracket (plate bottom at screen y 310,
  bracket at 296 to 305). Lift lane tags 3 px above the room's focus bracket.
- Hint strip at 150% runs to screen x 800 over the bottom room row without a plate (row2 fix).

### map-routes/toast_vs_teaser_text100.png: 7
Better: toast has its own lane at top-centre and no longer hits the teaser or room art.
- Toast plate is still a thin 1 px frame on Soot; give it the oak 9-slice (or at least the Honey
  top-left highlight) so it reads as game UI.
- The toast sits over ladders at screen x 290 and 420; give its lane a 2 px darkened band or drop it
  4 px so it sits on the rock between ladders.

### house-stakes/stakes_panel.png: 8 (shippable)
Prize logic now consistent, one value format, Veteran in Honey with a horn pip, pips right-aligned,
track labelled, X dropped, Lichen gone from the chip.
- Optional polish: the detail pane has a 60 screen px gap between "Top rank..." and the rules note;
  "Press again to wipe it off the board" is unclear ("Press again to remove it"). "Done" is a filled
  orange button while focus is in the list: fine as the primary, but make sure it gets the Candle
  outline when focused so focus is never orange-on-orange.

### house-stakes/stakes_prop.png: not captured
Not in `round2/screens/`. Capture it with the round 1 fixes (prompt over the board, keycap glyph,
nameplate backing, House Stakes identity on the prop) before it can be scored.

### house-stakes/stakes_reveal_veteran.png: 8 (shippable)
Body left-aligned in two paragraphs, one button, hint strip reduced, X inset.
- Optional: button sits 10 px from the frame bottom and 25 screen px under the text; give it 6 px
  above and below for balance.

### house-stakes/stakes_results_victory.png: 7
Better: Embers earned 416 with a correct breakdown (193 + 18 + 5 + 25 + 75 + 100), buttons share one
style with Candle focus, X gone.
- Breakdown format mixes bare and signed numbers ("Rooms 193 Gold 18" then "Stakes +75 Prize +100").
  Sign all or none, and separate with "·" as the "Last hits" line does.
- Still three headlines ("The hand is won", "The House pays out, for once", "Walked out a winner").
  Keep the banner and the caption; drop or shorten the subtitle.
- Mara's line ends with "morning." alone on the last row; rebalance to three lines or widen her box.
- Stray dot (cross-cutting 1); a small ring at Mara's box top-right corner (screen 1240, 432) also
  reads as a stray; if it is a nail, put one on every corner or none.
- "ENTER Continue" plate is 10 screen px from the right edge; inset it to the 8 px game margin.

### gentle-nights/assist_tab_on_text100.png: 8 (shippable)
Toggles centred with a readable knob, Reset in the value column, help text follows focus and explains
Steadying, Cancel/Save, tabs centred.
- Optional: the moon icon touches the panel's left inner edge (screen x 100 vs 92); inset it 4 px.

### gentle-nights/assist_tab_on_text150.png: 7
- The "▾ more" cue is placed mid-row beside "Extra starting Luck", so it reads as part of that row.
  Put it centred on the list's bottom border, under the last visible row.
- Moon icon is clipped against the panel's left edge at 150% (screen x 100). Inset it.
- The X now sits 20 screen px from the E tab and nearly touches the top frame; at 150% move it to
  the banner line or drop it (cross-cutting 3).

### gentle-nights/offer_card_text100.png: 8 (shippable)
Debug toast gone, prompts and nameplates hidden, HUD dimmed with the room, 8 px margins, copy trimmed
to four lines, buttons centred on one line.
- Optional: buttons sit 3 to 4 px from the frame bottom; add 2 px.

### recap-restart/recap_melee.png: 7
Better: toast gone, "Last hits" separated with the final hit in Flame, "with 9 HP left", Mid-swing in
Honey, header aligned, sprite larger.
- 50 screen px of empty parchment between the breakdown and the seed. Move the seed directly under
  the breakdown, or shrink the parchment.
- Stray dot (cross-cutting 1).
- "19 damage with 9 HP left" still reads as "9 HP remained after". Use "19 damage, you had 9 HP".

### recap-restart/recap_ranged.png: 7
- The layout shifts between melee and ranged: "Last hits" sits in the right column on melee
  (screen x 920) but drops under the sprite at the left edge here (x 720). Keep one layout; put
  "Last hits" in the right column in both, under the context tag.
- Mara's line is still word-for-word the melee line; vary it by cause of death.
- Same seed gap and stray dot as melee.

### recap-restart/recap_boss_text150.png: 6
Better: seal pinned bottom-right with no collision, Tale wraps instead of truncating.
- Boss name "The Cellar Warden" is Flame F4 (`#E0602F`), the same as the attack name, so the two lines
  merge; on the melee/ranged recaps the enemy name is Straw. Boss name in Straw, attack in Flame.
- "22 damage with 21 / HP left" wraps "HP left" to its own line. Use the shorter "22 dmg, had 21 HP"
  at 150%, or allow the right column to be wider.
- Subtitle "You fell in ..." and Mara are still dropped at 150%; at least keep the subtitle (one line).
- Button row: "Straight back down" text still touches its button edges and the "ENTER Continue"
  plate butts against that button (5 screen px). Put the hint strip on its own line below the buttons
  at 150%, as asked in round 1.
- Stray dot (cross-cutting 1).

### recap-restart/quick_roll_inline.png: 7
Better: strip centred, redundant arithmetic gone, accent on the result only.
- The leading icon is a gold coin, not a die; use the 16 x 16 d20 (Velvet, it is Ysolde's die per §7).
- "Tonight's Tale: The Missing Brewer" repeats the stats column two lines above; say what the roll
  changed instead, or drop the second line.
- Strip bottom is 4 px from the screen edge; lift it 4 px.

### recap-restart/tavern_news_focus.png: 6
- "New in the tavern" is now an oak plate in the button row, the same height and style as the two
  buttons, so it reads as a third button the player cannot focus. Make it a small tag pinned to the
  top-right corner of "Back to the tavern" (a Spark dot plus "New", 2 px gap), not a sibling in the row.
- The orange dot floating above it at screen (68, 643) is detached from the tag (cross-cutting 1).

### bonds-keepsakes/keepsakes.png: 8 (shippable)
Panel shrunk to content, text aligned with the row, lock glyph on the locked slot, bigger outlined
pips, Pewter metadata, Candle buff line, Ember red "Cost:".
- Focus outline is Spark F6 (cross-cutting 4).
- Icon scale varies (thin knife vs full-width towel); centre each icon on a 16 x 16 cell at the same
  visual weight.

### bonds-keepsakes/bonds.png: 8 (shippable)
Names no longer clip, buttons share one x and width, "Buy a round 15 [ember]", in-tier progress
shows, "Unlocks at Friends", ember icon on the total, panel shrunk.
- Optional: Pip's disabled button gives no reason; on focus show "Pip is already Kin". Empty mugs are
  hollow Dusk outlines; filling them with Umbra N3 would read better on the tavern nameplates too.

### bonds-keepsakes/tavern_pips.png: 6
- Nameplate text and mugs are Pewter/Tan on warm dark wood with no backing; at 1x the filled mugs
  (dull Tan) and empty mugs (dark outlines) are near the same value (see crop2x). Give nameplates a
  Soot plate with 1 px Ink edge, filled mugs in Honey W5 or Straw W6, empties in Umbra N3.
- "Old Tobin" plate floats 60 screen px above the seated Tobin and right under the hearth candle;
  anchor plates a fixed 4 px above each NPC's head.
- Mara's plate and Tobin's plate each sit beside a candle flame; lift plates off light sources
  (cross-cutting 2).
- World prompt "[E] Try the front door" uses typed brackets; use the keycap glyph.

### bonds-keepsakes/bond_scene_ysolde_2.png: 8 (shippable)
Hint strip below the box, caret inset, speaker tab fits the name, portrait inside the frame.
- Optional: "Sister Ysolde" here vs "Ysolde" on the bonds page and checklist; pick one display name.
  The box is tall for two lines (about 60 px empty); fine for longer lines, but consider
  shrinking to three text lines.
