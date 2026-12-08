# Screen critique, round 3

Critic: senior UI and art critic (demanding). Date: 2026-12-08.
Basis: art bible §4.1 (master palette), §4.3 (semantic colours), §7 (UI/HUD visual direction,
including the close-X rule decided 2026-12-07), and the round 2 verdict (`screens-round2.md`).
Screenshots are 1280 x 720 captures of the 640 x 360 game, so "px" below means **game px**
(halve the screenshot coordinate) unless marked "screen px". Colours were sampled from the PNGs.

Score = one overall 0 to 10 across hierarchy, legibility (incl. 150% text where shown),
consistency with the rest of the UI, palette and colour meaning, and polish. 8 is shippable.

## Summary

| Feature | Screen | R2 | R3 |
|:-|:-|:-:|:-:|
| builds | levelup.png (+ levelup_focus_crop3x) | 7 | 8 |
| builds | spoils.png | 7 | 8 |
| map-routes | act1_lanes_row2.png (+ legend_crop3x, greedy_tally_crop4x) | 7 | 8 |
| map-routes | act1_lanes_bottom.png | 7 | 8 |
| map-routes | act1_lanes_card_text150.png (+ tally150_crop3x) | 7 | 7 |
| map-routes | toast_vs_teaser_text100.png (+ toast_crop3x) | 7 | 8 |
| house-stakes | stakes_panel.png | 8 | 7 |
| house-stakes | stakes_prop.png (+ stakes_prop_crop3x) | n/c | 7 |
| house-stakes | stakes_reveal_veteran.png | 8 | 8 |
| house-stakes | stakes_results_victory.png (+ mara_note_crop3x) | 7 | 8 |
| gentle-nights | assist_tab_on_text100.png | 8 | 8 |
| gentle-nights | assist_tab_on_text150.png | 7 | 8 |
| gentle-nights | offer_card_text100.png | 8 | 8 |
| recap-restart | recap_melee.png | 7 | 8 |
| recap-restart | recap_ranged.png | 7 | 7 |
| recap-restart | recap_boss_text150.png | 6 | 7 |
| recap-restart | quick_roll_inline.png (+ quick_roll_die_crop4x) | 7 | 8 |
| recap-restart | tavern_news_focus.png (+ news_tag_crop4x) | 6 | 7 |
| bonds-keepsakes | keepsakes.png | 8 | 8 |
| bonds-keepsakes | bonds.png | 8 | 8 |
| bonds-keepsakes | tavern_pips.png (+ tavern_pips_crop2x) | 6 | 7 |
| bonds-keepsakes | bond_scene_ysolde_2.png | 8 | 8 |

**15 of 22 screens at 8 or above; mean 7.68** (round 2: 7 of 21). Seven screens at 7, none below.
One regression: the stakes panel dropped from 8 to 7 because the newly mandated close X now
overlaps the info box. Round 2's cross-cutting asks largely landed: the stray orange dot is gone
(replaced by a deliberate wax seal), tavern nameplates have Soot plates and world prompts use the
keycap, the close-X rule is written into §7 and applied, keepsake focus is no longer Spark, and
"fumble" is gone from rules copy ("a natural 1 or 2 is a glancing blow").

## Cross-cutting fixes (round 3)

1. **Focus outline is dimmed off-palette.** The Candle focus outline is drawn under the screen dim:
   sampled `#D4CDC3` on levelup (card 1) and `#BEB9AF` on the results "Back to the tavern" button,
   instead of Candle N8 `#F4EDE1`. The card and button fills next to it are exact palette, so only the
   focus layer is being modulated. Draw focus above the dim (or exempt it from the modulate) so it is
   full Candle everywhere (§7 "Focus"). The keepsake focus is correct (`#F4EDE1`).
2. **The close X now collides in one place.** The §7 rule is applied consistently (good), but on
   the stakes panel the X covers the top-right corner of the info box. The rule's own clause applies:
   the X never collides with the frame or a child panel; inset the info box or move the X onto the
   banner line.
3. **Recap sprite cell width varies with the enemy.** Melee: the name column starts at screen x 920;
   ranged: x 848; boss: x 850. The sprite is cramped against the frame on ranged and boss. Fix the
   sprite cell at the melee width (about 95 px) and centre each sprite in it, so the text column never
   moves.
4. **Light sources behind world labels.** Mara's, Old Tobin's and Brenna's plates each sit directly
   under a candle (and Ysolde's beside one on the prop shot). Nudge plates so no flame touches a plate
   edge, or nudge the candles in the tavern dressing.

## Per screen

### builds/levelup.png: 8 (shippable)
Better: hint strip added ("◀▶ Choose ENTER Take"), "Crits on 1 more face (up to 17 to 20)" no longer
breaks mid-parenthesis, "glancing blow" copy, footers align.
- Focus outline is dimmed (cross-cutting 1).
- Optional: "Cost:" still floats with the effect (screen y 406 on card 1, 408 on card 2); "(up to 17
  to 20)" reads clumsily, "(max 17 to 20)" is shorter.

### builds/spoils.png: 8 (shippable)
Better: Skip card shortened and centred, Counting Board reserves the chip slot so UNCOMMON footers
align, hint strip added.
- Optional: cost lines still start at y 440 vs 442 screen px; pin a fixed cost baseline when the
  next copy pass touches these cards.

### map-routes/act1_lanes_row2.png: 8 (shippable)
Better: button reads "Go" everywhere, legend renamed "KEY" and shows all eight types at all times,
hint strip has a plate, Greedy pennant has a clear gap from its tally plate.
- Optional: the Safe tag puts its pennant on the left, the Greedy tags on the right. Pick one side.
- Optional: about 12 px of empty legend below "Greedy / Safe".

### map-routes/act1_lanes_bottom.png: 8 (shippable)
Legend no longer jumps, teaser in sentence case, the "Looking ahead" preview shows the chosen
chamber instead of a black box.
- Optional: the side panel below the legend is about 30 px of bare wood; shorten the panel or add
  the act emblem.

### map-routes/act1_lanes_card_text150.png: 7
Better: teaser has 18 px clearance from the side panel, the tally plate clears the focus bracket,
the hint strip has a plate.
- The card wraps "Greedy lane: 2 / elites, 88 gold," leaving the number alone at a line end. Use a
  non-breaking space between a count and its noun ("2 elites", "88 gold"), or rewrite to
  "2 elites, 88 gold and a relic on the Greedy lane".
- Reward list wraps raggedly ("+22 gold" alone, then "+20 XP Relic", then "Embers"). At 150% lay
  rewards out one per line, icon then label, left-aligned in the card.
- The Safe pennant at screen (138, 656) pokes into the hint strip plate's top edge; clip map content
  under the strip or lift the strip's plate to cover it.

### map-routes/toast_vs_teaser_text100.png: 8 (shippable)
Toast now has the oak 9-slice and sits in its own lane, clear of ladders and the teaser.
- Optional: its corner studs are much heavier than §7's 3 x 3 brass studs on every other panel;
  use the standard stud.

### house-stakes/stakes_panel.png: 7 (was 8)
- The close X (screen 1177 to 1223, 55 to 101) covers the top-right corner of the info box (top 88,
  right 1220). Shorten the info box by 12 px or move the X onto the banner line (cross-cutting 2).
- The track shows an orange marker at 4 while the stake reads "0 pts". Either the marker is the
  current stake (then it is wrong) or it is a milestone (then it must not look like the "you are
  here" marker). Marker at the current value, milestones as the plain ticks.
- "Next prize: High Roller at 8 pts (+100 / Embers)" leaves "Embers)" alone on a line and the last
  line "No night won at stakes yet" sits 9 px from the pane bottom. Shorten to "Next prize: High
  Roller at 8 pts, +100 Embers" or widen the line.

### house-stakes/stakes_prop.png: 7 (first capture)
Prompt uses the keycap and a Soot plate; the board carries a red House header with a die.
- The prompt is not anchored to the prop: it spans screen x 315 to 665 while the board is at 450 to
  530, so it reads as belonging to the shelf behind. Centre the prompt over the board, 4 px above its
  top.
- At 1x the board reads as a generic chalkboard (tally marks on near-black). Give it one stronger
  House Stakes cue: the shield from the stakes panel on the header, or a pinned Gold token, so the
  prop is findable without the prompt.
- Ysolde's plate sits beside a candle flame (cross-cutting 4).

### house-stakes/stakes_reveal_veteran.png: 8 (shippable)
X added per the rule, button spacing balanced, body left-aligned.
- Optional: "Let them come" uses a Tan-filled button style, unlike the dark oak "Go" and results
  buttons; if that is the focused state, it is fine, otherwise match.

### house-stakes/stakes_results_victory.png: 8 (shippable)
Breakdown unsigned and "·" separated, Mara's line balanced over four lines, the stray dot and stray
ring are gone, the seal reads as intentional.
- Focus outline dimmed to `#BEB9AF` (cross-cutting 1).
- Optional: still three headings (banner, "You climbed out of The Vault", "Walked out a winner"); the
  subtitle now carries information, so this is acceptable.

### gentle-nights/assist_tab_on_text100.png: 8 (shippable)
Moon icon inset. No new issues.

### gentle-nights/assist_tab_on_text150.png: 8 (shippable)
"▾ more" now centred under the list, moon icon inset, X moved onto the banner line per the rule.
- Optional: the secondary help line ("Every win still counts in full") is dropped at 150%; it is the
  reassurance the feature hinges on, so keep it if one more line fits after trimming "Lower is
  gentler." into the first line.

### gentle-nights/offer_card_text100.png: 8 (shippable)
Moon icon and "From Mara" eyebrow give the card a voice; no X, correctly (it asks a question).
- Optional: the dimmed Tobin quote parchment behind the card adds clutter at the top; hide it
  while the offer is up, as nameplates are.

### recap-restart/recap_melee.png: 8 (shippable)
"Last hits" in the right column, Mara's line varies by cause, seal replaces the stray dot.
- Optional: about 30 px of empty parchment above the seal; fine.

### recap-restart/recap_ranged.png: 7
Better: same column layout as melee for "Last hits", Mara's line is specific to a ranged death.
- The sprite cell is narrower than melee's, so the archer's bow touches the frame's inner edge and
  the text column starts 72 screen px further left than on melee (cross-cutting 3).

### recap-restart/recap_boss_text150.png: 7
Better: boss name no longer merges with the attack, "22 dmg, had 21 HP" on one line, subtitle kept,
hint strip on its own line below the buttons, button text clears its edges.
- Boss name is Candle `#F4EDE1`; on melee and ranged the enemy name is Straw `#F2CF8C`. Use Straw
  here too (attack stays Flame).
- The seal moved to the parchment's top-right corner, where it overlaps the torn edge beside the
  banner and reads as a stray badge again. Pin it inside the parchment at bottom-right, as on the
  100% recaps, or drop it at 150%.
- Sprite cramped against the frame (cross-cutting 3).

### recap-restart/quick_roll_inline.png: 8 (shippable)
Velvet d20 icon, the redundant Tale line gone, strip lifted off the edge.
- Optional: "14, Coin and Charm" is Gold F5 (`#F7A13B`). §4.3 reserves Gold for coins and crits;
  a plain 14 should be Straw, with Gold kept for a natural 20.

### recap-restart/tavern_news_focus.png: 7
Better: "New" is now a small tag on the button's top-right corner, not a third button; the dot is
attached to it.
- The tag overlaps both the parchment's torn bottom edge and the button's top frame, so it is
  wedged with no clearance (news_tag_crop4x). Keep it on the button's corner but drop it 3 px so its
  top clears the parchment, and let it overlap the button frame only.

### bonds-keepsakes/keepsakes.png: 8 (shippable)
Focus outline now Candle `#F4EDE1`.
- Optional: rules copy says "Crit range +1 all night" while the level-up card now says "Crits on 1
  more face"; use one phrasing. Icon weights still vary (thin quill vs full die).

### bonds-keepsakes/bonds.png: 8 (shippable)
- Optional (carried from round 2): Pip's disabled button gives no reason; show "Pip is already Kin"
  on focus.

### bonds-keepsakes/tavern_pips.png: 7
Better: Soot plates with an edge, filled mugs Straw against Pewter empties, keycap glyph on the
prompt, Tobin's plate now near his head.
- Mara's plate and Old Tobin's plate touch: Mara's bottom-right corner meets Tobin's top-left
  (crop2x x 340 to 380, y 158 to 160). Keep at least 2 px between plates; stagger by lifting
  Mara's 4 px or shifting Tobin's right.
- Every plate sits directly under a candle (cross-cutting 4).
- "Try the front door" hangs at the screen's left edge 10 px in, far above and left of the
  player; anchor it over the door (or the player) with the 8 px margin.

### bonds-keepsakes/bond_scene_ysolde_2.png: 8 (shippable)
- Optional (carried): "Sister Ysolde" here vs "Ysolde" on bonds, nameplates and the checklist; pick
  one display name. The box still has about 40 px of empty space under two lines.
