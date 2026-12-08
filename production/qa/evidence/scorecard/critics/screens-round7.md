# Screen critique, round 7

Critic: senior UI and art critic (demanding). Date: 2026-12-08.
Basis: art bible §4.1 (master palette), §4.3 (semantic colours, including the 2026-12-08 amendment
"Hostile text on dark panels"), §7 (UI/HUD visual direction), and the round 6 verdict
(`screens-round6.md`). Screenshots are 1280 x 720 captures of the 640 x 360 game, so "px" below
means **game px** unless marked "screen px". Colours were sampled from the PNGs with PIL and every
round 7 full screen was pixel-diffed against its round 6 twin. All 27 PNGs in `round7/screens/`
were viewed (22 screens plus 5 r6-vs-r7 crops). Contrast ratios are WCAG.

Score = one overall 0 to 10 across hierarchy, legibility (incl. 150% text where shown),
consistency with the rest of the UI, palette and colour meaning, and polish. 8 is shippable for a
polished indie game.

## Summary

| Feature | Screen | R6 | R7 |
|:-|:-|:-:|:-:|
| builds | levelup.png | 8 | 8 |
| builds | spoils.png | 8 | 8 |
| map-routes | act1_lanes_row2.png | 8 | 8 |
| map-routes | act1_lanes_bottom.png | 8 | 8 |
| map-routes | act1_lanes_card_text150.png | 8 | 8 |
| map-routes | toast_vs_teaser_text100.png | 9 | 9 |
| house-stakes | stakes_panel.png (+ stakes_next_line_r6_vs_r7_crop2x) | 8 | 8 |
| house-stakes | stakes_prop.png | 8 | 8 |
| house-stakes | stakes_reveal_veteran.png | 8 | 8 |
| house-stakes | stakes_results_victory.png (+ focus_label_r6_vs_r7_crop2x) | 8 | 8 |
| gentle-nights | assist_tab_on_text100.png (+ assist_focus_r6_vs_r7_crop2x) | 8 | 9 |
| gentle-nights | assist_tab_on_text150.png | 9 | 9 |
| gentle-nights | offer_card_text100.png | 8 | 8 |
| recap-restart | recap_melee.png (+ last_hits_r6_vs_r7_crop3x) | 8 | 9 |
| recap-restart | recap_ranged.png | 8 | 9 |
| recap-restart | recap_boss_text150.png | 8 | 8 |
| recap-restart | quick_roll_inline.png | 8 | 9 |
| recap-restart | tavern_news_focus.png | 8 | 8 |
| bonds-keepsakes | keepsakes.png | 8 | **7** |
| bonds-keepsakes | bonds.png | 8 | 8 |
| bonds-keepsakes | tavern_pips.png | 8 | 8 |
| bonds-keepsakes | bond_scene_ysolde_2.png (+ bond_hearth_r6_vs_r7_crop2x) | 8 | 9 |

**21 of 22 screens at 8 or above; mean 8.27** (round 6: 22 of 22, mean 8.09).

The one drop is **not a regression**: keepsakes.png is pixel-identical to round 6 in the region
concerned. It drops because the new §4.3 amendment states in writing that Ember red F3 on Soot
(2.9:1) is too dim for words, and the keepsake's "Cost:" line is exactly that. I missed it in
round 6; the bible now makes it a measurable defect, so it is scored as one.

No screen got worse in its pixels. The diffs outside the claimed changes are flame and candle
animation frames and the focused-label recolour.

## What landed (verified in pixels)

- **Focused button labels are Candle, not Spark.** Focused labels sample Candle N8 `#F4EDE1` on
  Oak `#85502F` on every screen that has one (results, recap, quick roll, news, Bonds "Buy a round",
  Assist "< 60% >", offer card, stakes reveal). No `#FFE27A` remains in any focused button.
  Focus is still carried by the Candle outline with a Hearthlight H5 inner line. Fixed, and the
  §7 "Spark is never a focus colour" rule now holds on every screen.
- **"Last hits" fits.** Melee now shows four hits, "19 · 19 · 5 · 19", ending about screen x 1197,
  some 25 game px inside the frame (was about 2 px). The killing hit is Flame F4 `#E0602F` at
  4.96:1 on Soot; the others Bone N7, dots and label Pewter N6. The ranged recap now carries a
  "Last hits" row too ("10 · 11 · 10 · 10"), closing a carry from round 4. Boss at 150% fits.
- **"Next: High Roller at 8 pts, +100 Embers" is Straw W6** `#F2CF8C` (11.9:1 on Soot). Fixed.
- **Bond scene hearth.** The camera rose about 15 game px: the grate, the log bed and a full flame
  now sit inside the hearth arch about 4 px above the dialogue frame, with the pot hanging over
  them. It reads as a fire in a hearth, not flame tips on the box. Fixed.

## The bible amendment (§4.3, hostile text on dark panels): sound, with two holes

The principle is right. Ember red F3 at 2.88:1 on Soot fails AA for words; stepping one rung up
the same ramp to Flame F4 (4.96:1) keeps the hue family and the meaning, the attack name always
carries a word, and the killing hit is also the last number in its row, so colour is never the
only cue. Routing it through `UiPalette.semantic_text(&"hostile", bg)` rather than a bare Flame is
the right engineering. Flame's other meanings (Might, Embers) do not collide on the recap card,
where neither appears as text. Two holes:

1. **Umbra is listed but the rule fails there.** The amendment names Soot, Umbra and Ink, but F4 on
   Umbra N3 is 4.10:1, under the 4.5:1 that `readable_on` enforces, so `semantic_text` would walk
   on to **Gold F5**, which means crit and elite. On Umbra the code silently gives hostile text the
   crit colour. Fix: either strike Umbra from the amendment (and assert hostile text never sits on
   Umbra), or cap the hostile ramp walk at F4 and enlarge to Jersey 15 where F4 lands under 4.5:1
   (large text needs 3:1). Add a test that `semantic_text(&"hostile", UMBRA)` is never F5.
2. **Scope is too narrow.** It names only the recap's killing attack and "Last hits". Other
   Ember red words on dark panels exist, and one ships now (keepsakes, below). Widen it to "any
   hostile, failure or price text on a dark panel" so the one rule covers them.

## Cross-cutting (round 7)

1. **Ember red words on Soot outside the recap (should fix).** The keepsake "Cost:" line is a bare
   `P.F3` (`src/meta/tavern/panels/keepsake_panel.gd` line 95), 2.88:1. Route it through
   `semantic_text`, which returns Flame. Grep the other dark panels for bare F3 on text.
2. **Embers numerals are Gold (optional).** "Embers earned 52 / 416" samples Gold F5 `#F7A13B` on
   Umbra; §4.3 and §7 give Embers to Flame, and the ember icon beside it is Flame. Gold reads well
   (7.0:1 on Umbra) and it is a big total, so this is a meaning nit, not a legibility one; either
   record "totals in Gold" or use Flame at Jersey 15 or larger (F4 on Umbra 4.1:1 passes for large
   text).
3. **Carried copy nits (optional).** "(up to 17 to 20)"; "Crit range +1 all night" vs "Crits on 1
   more face"; "ENTER Select" vs "Press to wager".

## Per screen

### builds/levelup.png: 8 (shippable)
Unchanged. Cost lines Blood F2 on Straw (6.8:1).
- Optional (carried): pin the "Cost:" baseline across cards; "(up to 17 to 20)" to "(17 to 20)".

### builds/spoils.png: 8 (shippable)
- Optional (carried): Quake Gauntlet's cost starts two lines above the others; Counting Board has
  no stat chip, leaving a hole above "UNCOMMON".

### map-routes/act1_lanes_row2.png: 8 (shippable)
- Optional (carried): Safe pennant left of its tag, Greedy pennants right; pick one side.

### map-routes/act1_lanes_bottom.png: 8 (shippable)
Identical to round 6.
- Optional (carried): about 35 px of bare wood under the key.

### map-routes/act1_lanes_card_text150.png: 8 (shippable)
- Optional (carried): "88 gold, a relic." still sits about 3 px from the torn edges.

### map-routes/toast_vs_teaser_text100.png: 9
Clean, nothing carried.

### house-stakes/stakes_panel.png: 8 (shippable)
Next line Straw (fixed).
- Optional (carried): "ENTER Select" vs "Press to wager"; "No night won at stakes yet" lacks the
  full stop the lines above carry.

### house-stakes/stakes_prop.png: 8 (shippable)
- Optional (carried): "Read the House Stakes" could be "House Stakes".

### house-stakes/stakes_reveal_veteran.png: 8 (shippable)
"Let them come" Candle (fixed).
- Optional (carried): ragged body, about 30 px right margin vs 16 px left; widen the text box.

### house-stakes/stakes_results_victory.png: 8 (shippable)
Focused label Candle (fixed).
- Optional (carried): "Walked out a winner" tight to the spotlight ellipse.
- Cross-cutting 2 (Embers total Gold).

### gentle-nights/assist_tab_on_text100.png: 9 (was 8)
"< 60% >" Candle under the Candle outline (fixed). Nothing carried.

### gentle-nights/assist_tab_on_text150.png: 9
Focused value Candle; scrollbar, "more" cue and banner-line X intact.

### gentle-nights/offer_card_text100.png: 8 (shippable)
"Gentle Nights, please" Candle (fixed).
- Optional (carried): hide the dimmed Tobin quote behind the offer.

### recap-restart/recap_melee.png: 9 (was 8)
Last hits fits with room; Swipe and the killing hit are F4 under the amendment; focus Candle.
- Cross-cutting 2.

### recap-restart/recap_ranged.png: 9 (was 8)
Now has its "Last hits" row, matching melee and boss. Carry closed.

### recap-restart/recap_boss_text150.png: 8 (shippable)
Last hits fits at 150%.
- Optional (carried): the "Tonight's Tale" leader still runs to the right edge with the value on
  the next line; drop the leader when the value wraps. "The Cellar Warden" ends about 5 px from
  the frame.

### recap-restart/quick_roll_inline.png: 9 (was 8)
Inherits the Last hits fix; the Velvet-die strip is centred and clean.

### recap-restart/tavern_news_focus.png: 8 (shippable)
Candle label beside a Straw badge is acceptable.
- Optional (new): the label plus badge group is pushed right: about 56 px of empty button left of
  "Back to the tavern" against about 4 px right of the badge. Centre the label in the space left of
  the badge.

### bonds-keepsakes/keepsakes.png: 7 (was 8; pixels unchanged)
- **Fix (to reach 8):** the cost line "Cost: your first 3 skill checks take -1." is Ember red F3
  `#B3322F` on Soot `#1C1622`, **2.88:1**, the very pairing the §4.3 amendment calls too dim for
  words, and it is the line that tells the player the price. In `keepsake_panel.gd` replace
  `para("", col_w, 12, P.F3)` with the `semantic_text` route (giving Flame F4, 4.96:1), keep the
  "Cost:" word as the non-colour cue, and widen the amendment's scope to price text (above).
- Optional (carried): one crit phrasing; about 30 px of empty panel above the Carry button.

### bonds-keepsakes/bonds.png: 8 (shippable)
"Buy a round" focused label Candle (fixed).
- Optional (carried): Pip's disabled button gives no reason; show "Pip is already Kin" on focus.

### bonds-keepsakes/tavern_pips.png: 8 (shippable)
- Optional (carried): a candle sits about 5 px off the left end of each of the three plates; nudge
  one or two plates up 6 to 8 px to break the pattern.

### bonds-keepsakes/bond_scene_ysolde_2.png: 9 (was 8)
Hearth fixed (above); Ysolde's tab, portrait and box unchanged.
- Optional (carried): about 40 px of empty box under two lines.
