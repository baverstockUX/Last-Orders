# Critic B, round 2: item icons (relics, perks, consumables, spells, weapons, HUD relics)

Reviewer stance: a player seeing the game fresh, scored against Appendix A of the art bible.
Scope: 64 icons at 24 x 24 (32 relics, 18 perks, 5 consumables, 4 spells, 5 weapons) and 32 HUD relic
icons at 16 x 16. Judged from the source PNGs, the round2 contact sheets and in-game shots, plus my own
renders in `/tmp/critic_icons_B/` (in-slot composite at 3x on the Umbra card slot, solid Ink silhouettes,
10x detail crops, palette and pixel census). I read no maker notes, census report or other critic file.

## 1. Overall

**Lane overall: 7.7. Does not ship at 8.0.**

- Palette check: passed. 0 off-palette pixels across all 96 files; alpha strictly 0 or 255 everywhere;
  no embedded profile; every icon uses the master palette plus at most one accent ramp; every 16 px icon
  is within the 8-colour cap (5 to 8).
- No criterion below 6. The lane misses only on the overall, and the shortfall is concentrated in about
  a dozen icons that do not read as their item (perks and spells above all).
- Consumables (8.1) and weapons (8.3) clear the bar on their own. Relics 24 px (7.8) and HUD relics 16 px
  (7.7) are close. Perks (7.2) and spells (7.3) hold the lane back.

## 2. Scores

Criterion 9 (animation) does not apply; overall is the mean of the other nine. Lane overall is weighted
by icon count (96 files); the unweighted mean of the six groups is also 7.7.

| Group | Icons | 1 Palette | 2 Silhouette and read | 3 Technical fit | 4 Line | 5 Cleanliness | 6 Light and material | 7 Value in context | 8 Set consistency | 10 World fit | Overall |
|:-|-:|-:|-:|-:|-:|-:|-:|-:|-:|-:|-:|
| Relics 24 px | 32 | 8 | 7 | 9 | 8 | 7 | 7 | 7 | 8 | 9 | **7.8** |
| HUD relics 16 px | 32 | 8 | 7 | 8 | 8 | 8 | 7 | 7 | 8 | 8 | **7.7** |
| Perks | 18 | 8 | 6 | 9 | 7 | 7 | 7 | 7 | 7 | 7 | **7.2** |
| Consumables | 5 | 9 | 8 | 9 | 8 | 8 | 8 | 7 | 8 | 8 | **8.1** |
| Spells | 4 | 9 | 6 | 9 | 7 | 8 | 6 | 7 | 7 | 7 | **7.3** |
| Weapons | 5 | 9 | 9 | 9 | 8 | 8 | 8 | 8 | 9 | 7 | **8.3** |
| **Lane** | 96 | | | | | | | | | | **7.7** |

### Read at 1x, icon by icon

"Strong" means I named it correctly from the icon alone before reading the label; "OK" means it fitted
the label once read; "Weak" means I guessed something else.

| Kind | Strong | OK | Weak |
|:-|:-|:-|:-|
| Relics 24 px | Cellar Lantern, Tavern Tankard, Scholar's Spectacles, Soft-soled Boots, Croupier's Marked Card, Choir Tuning Fork, Drowned Hymnal, Snake Eyes Charm, The Gnawed Crown, Leaky Coin Purse, Receipt in Full, Silver Tongue Lozenge, Gambler's Thumb Ring, Heart of the Hearth, Hal's Lantern, Dicer's Glove, Debtor's Golden Chain, Twin-Faced Coin, Ysolde's Shaved Die, The Loaded Die, Ember Vow | Edric's Signet, Iron Knuckles, Chipped Whetstone, Merchant's Ledger Page, Weighted Die, Bottomless Flask, Rattling Cup | **Bent Copper Penny** (a biscuit or leather pouch), **Steady Grip** (a grave cross or a "T"), **Wine-Stained Kerchief** (a folded map), **Collector's Ledger** (a leather pouch) |
| HUD relics 16 px | Same as 24 px for most | Hal's Lantern, Chipped Whetstone, Iron Knuckles, Bottomless Flask | **Bent Copper Penny**, **Steady Grip**, **The Loaded Die and Weighted Die** (two grey hexagons once the numerals drop out), **Wine-Stained Kerchief**, **Rattling Cup** |
| Perks | Lucky Charm, Eagle Eye, Iron Constitution, Hearty Meal, Quick Study, Deep Reserves, Last Stand | Arcane Echo, Brutal Critical, Deflection, Light Fingers, Shrug It Off, Silver Tongue (reads, but see the resemblance note) | **Graceful Recovery** (a rock with a stick), **Fate's Favour** (a muddle of shield and grey shapes), **Old Hand** (a bread loaf with a sugar cube), **Light Feet** (a quill on a loaf), **Keen Edge** (a stick of chalk) |
| Consumables | Healing Draught, Mana Tonic | Cask of Healing Ale, Firepot | **Flagon Ale** (a dim pewter jug; "ale" does not come through) |
| Spells | Frost Nova | Ward | **Blink** (a purple key), **Firebolt** (a carrot) |
| Weapons | Shortsword, Warhammer, Spear, Oak Staff | Twin Daggers (reads as crossed swords) | none |

### Measurements

- Outline: Ink N1 on 100% of outer boundary pixels in every icon except deliberate unoutlined glints
  (Keen Edge 5 px, Light Fingers 4, Deflection 4, Croupier's Marked Card 16 px 2). Fine.
- Accent ramps: Hearthlight on Cellar Lantern, Hal's Lantern and Heart of the Hearth (allowed for UI and
  Hearth items). Drowned Teal on Drowned Hymnal (section 4.2 allows Teal for Act 2 environment and
  enemies only). Velvet on Ysolde's Shaved Die using V2 to V6 with V5 as the main fill (section 7 gives
  Ysolde's die as V2 to V4 with Gold numerals). No other icon uses an accent ramp.
- Share of non-outline pixels at 3:1 or better against Soot: lowest Healing Draught 18%, Flagon Ale 22%,
  Eagle Eye 25%, Shrug It Off 27%, Collector's Ledger 16 px 28%, Arcane Echo 30%, Steady Grip 16 px 30%.
  Highest Frost Nova and Ward 100%, Firebolt 96%. The in-game slots are Umbra N3 (cards, merchant) and
  Soot N2 (HUD), so low-share icons sink.
- 16 px canvas: 25 of 32 HUD icons touch at least one canvas edge, so in the 20 x 20 slot they sit hard
  against the rarity frame. This matches the bible's 16-on-20 spec, so it costs little, but it crowds
  the lantern hangers, the Snake Eyes cord and the kerchief.

## 3. First read at 1x as a player

The HUD strip is the first place I meet these, and it works: a row of warm, chunky, Ink-outlined
objects in rarity frames. Tankard, lantern, boot, purse, glove, dice, tuning fork and the hearth heart
are instantly what they say. The 16 px set looks drawn for its size, not shrunk. Two things snag. A few
icons are brown or grey blobs in that row (the penny, the steady grip, the rattling cup). The Loaded Die
and the Weighted Die are the same grey hexagon until I squint for the weight.

On the cards (merchant, treasure, level-up, spoils) the 24 px icons get a dark Umbra slot and read well
on the whole: the coin purse, the glove, the thumb ring, the potions, the eagle, the lozenge and the d20
"20" all land. Graceful Recovery on the level-up screen made me stop and wonder what the grey rock with
a gold stick was. On the merchant shelf the Blink scroll is a purple key. Keen Edge is a white bar with no
handle.

The set does feel like one hand: same Ink line, same chunky 2 to 3 px clusters, same top-left key light,
same restrained master-palette colour, and it sits comfortably beside the shipped Newcomer (his
shortsword and the weapon icon are clearly siblings). The spells are the exception in feel. Ward, Frost
Nova, Firebolt and Blink use 5 colours each and almost no material shading, so they look flatter and
cleaner than everything else.

## 4. What works

- **Semantic colour use is excellent and better than the bible asks for.** Lichen "+" on Healing Draught
  and Cask of Healing Ale, Lichen tick on Receipt in Full, the Gold 8-ray burst on Brutal Critical, the
  Might F4 bar on Iron Knuckles, Finesse C5 laces on Soft-soled Boots, a Wits A2 bridge on Scholar's
  Spectacles, Charm W5 wrappers on the Silver Tongue Lozenge, Damp and Frost for mana on Mana Tonic and
  Deep Reserves, and horseshoes for Lucky Charm that match the HUD Luck tokens. The spells follow the
  section 7 VFX colours exactly (Firebolt Spark and Flame with no red rim, Frost Nova Ice, Frost and Damp,
  Ward Honey and Straw, Blink Arcane).
- **Story in small details:** the bite out of The Gnawed Crown, the smile and frown halves of the
  Twin-Faced Coin, the padlock on Debtor's Golden Chain, the one-pip pair on Snake Eyes Charm, the burning
  corner of Ember Vow, the drips under the Drowned Hymnal, Wendel's tap on the cask. These earn the high
  world-fit score for relics.
- **Strongest icons in the lane:** Tavern Tankard, Cellar Lantern, Scholar's Spectacles, Soft-soled
  Boots, Croupier's Marked Card, Choir Tuning Fork, Frost Nova, Lucky Charm, Healing Draught, and the five
  weapons. Any of these could be the reference for the redraws below.
- Technically clean: exact canvases, binary alpha, consistent naming, a `.gdignore` in `_wip/`, and a
  faithful 16 px family rather than a mechanical downscale.

## 5. Fixes

Coordinates are (x, y) in source pixels from the top left, zero-based, on the 24 px file unless stated.

### Must fix to reach 8 (ranked by score gain)

1. **`spells/icon_spell-blink_24x24.png` (Blink).** It reads as a key because a hollow ring (x2 to 12,
   y11 to 20) is joined to the star by a shaft (x9 to 13, y10 to 12). Delete the shaft so the ring and
   star are separate. Replace the ring with a trail of 3 shrinking afterimage blobs in A2 with A1 shadow,
   running from bottom left towards the star with 1 px gaps (section 7: "afterimage in A2"). Grow the
   star at top right to about 9 x 9 with a 2 x 2 Candle core and A3 body. Raises spells criteria 2, 4
   and 7.
2. **`spells/icon_spell-firebolt_24x24.png` (Firebolt).** A smooth capsule with brown at the tail reads as
   a carrot. Keep the round head and Spark core, but cut the rear half (x0 to 10, y11 to 19) into 3
   flame tongues separated by transparent notches. Replace the Oak W3 pixels at (2,16), (3,17), (2,18),
   (6,18), (8,17) with Flame and Gold embers. Add a 2 x 2 Candle hot point at (15,5) to (16,6). Raises
   spells criteria 2 and 6.
3. **`perks/icon_perk-graceful-recovery_24x24.png` (Graceful Recovery).** The grey hexagon has no facets
   (left half N6, right half N5, bottom band N4), so it is a rock, and the W4 to W6 stripe from (3,15) to
   (20,6) is a stick. Draw it as the section 7 d20: central triangular face in Bone N7 with a Soot "1"
   (fumble), six facets in N6, N5 and N4. Keep the Ink crack. Replace the edge-to-edge stripe with a short
   Bone bandage wrap of 2 turns, 3 px wide, across the crack only.
4. **`perks/icon_perk-fates-favour_24x24.png` (Fate's Favour).** The grey hooded shape (x10 to 20, y4 to 11)
   and the white blob under it (x8 to 18, y11 to 20) overlap the shield and turn into a muddle. Make one
   centred heater shield about 18 px tall (Oak W3 and W4 with a Pewter rim) carrying a small d20 emblem in
   Gold F5 and Spark F6. That says "saves" and "luck" with one shape.
5. **`perks/icon_perk-old-hand_24x24.png` (Old Hand).** The palm is a flat W4 mass with W2 specks at (8,9),
   (10,10), (9,12), (11,14) and (13,17), which read as crumbs on a loaf. Remove the specks and draw a thumb
   as a Honey W5 curve from (7,9) to (12,12) with W3 underneath, so the fist reads. Add one cue for "old",
   such as a Pewter N6 wrinkle line on the knuckles or a grey cuff in place of the blue sleeve.
6. **`perks/icon_perk-light-feet_24x24.png` (Light Feet).** The brown shape at x9 to 23, y11 to 19 is a loaf,
   not a shoe, and it also clashes with the Soft-soled Boots relic. Make the feather the subject (the
   Finesse stat icon in 4.3 is a feather): enlarge it to an 18 px diagonal and give its shadow side Frost
   C5. Drop the shoe, or shrink it to a small sole under the quill tip, and add 2 or 3 short Candle motion
   dashes behind.
7. **`perks/icon_perk-keen-edge_24x24.png` (Keen Edge).** The blade has no hilt and its body is Candle N8
   (60 of 183 pixels), so it is a white bar. Add a crossguard (N5 and N6, 5 px) and a W3 grip of about
   4 px at the bottom left (x1 to 6, y16 to 22). Repaint the blade body in N7 and N6 and keep N8 only as
   the 1 px cutting-edge line on the upper-left side. Keep the C6 glint.
8. **`relics/icon_relic-bent-copper-penny_24x24.png` and `_16x16.png` (Bent Copper Penny).** A lumpy
   irregular disc in the oak and leather ramp, with Honey W5 on every outer edge (left x2 to 3, bottom
   rows 19 to 21, right x18 to 21): pillow shading, which 4.6 forbids, and no visible bend or stamp.
   Redraw it as a round coin of about 18 px (12 px at 16) with one clear fold crease, the lit half in
   Flame F4 with a Gold F5 highlight, and the far half in Oak W3 and Dark oak W2. Add a small stamped
   mark (a crown or "1") in W2. Light from the top only.
9. **`relics/icon_relic-steady-grip_24x24.png` and `_16x16.png` (Steady Grip).** The crossguard spans 17 px
   (x3 to 20, rows 5 to 7) over a 6 px grip, so the silhouette is a grave cross. Either reduce the guard to
   11 px and lengthen the blade stub (x10 to 13, y0 to 4) to 8 px so it is clearly a sword hilt, or show a
   Dark oak glove clenched around the grip (the stronger read for "grip"). Replace the scattered W1 specks
   in the grip (x9 to 14, y9 to 17) with 2 clean diagonal wrap bands. Lift its value: 35% of its fill
   reaches 3:1 on Soot.
10. **The Loaded Die (`relics/icon_relic-the-loaded-die_*`) against the Weighted Die
    (`relics/icon_relic-weighted-die_*`).** At 16 px both are grey hexagons with a white top face. Give The
    Loaded Die a Gold F5 and Spark F6 face at both sizes, which is the natural-20 colour in section 7 and
    fits "crit range +2". Keep the Weighted Die in Bone and Pewter, the natural-1 colours. That separates
    the pair in the HUD without needing numerals.
11. **`relics/icon_relic-wine-stained-kerchief_24x24.png` and `_16x16.png` (Wine-Stained Kerchief).** A
    rectangle hung from two pegs (x2 to 4, y1 to 3 and x19 to 20, y1 to 3) with two straight N6 fold lines
    (x8 to 9 and x14 to 15) reads as a folded map. Remove the pegs and draw a kerchief folded into a
    triangle or knotted, with soft curved folds. Move the stain off the right edge (x16 to 20, y10 to 18)
    to a round Blood F2 blot with a Wine F1 core near the centre, plus one drip.
12. **`relics/icon_relic-collectors-ledger_24x24.png` (Collector's Ledger).** The outline is lumpy on the
    left (x2 to 4, y3 to 13) and jagged on the right (x19 to 22, rows 5 to 18 step in and out a pixel at a
    time), so it reads as a pouch. Straighten it into a book block in 3/4 view: cover in W3 and W2 with
    straight edges, a 2 px Honey W5 page edge on the right and bottom, and the coin kept on the cover. A
    small Gold clasp would finish it.
13. **`perks/icon_perk-silver-tongue_24x24.png` (Silver Tongue): resemblance risk.** Full red lips, a row
    of white teeth and a tongue hanging out is very close to a famous rock band's lips-and-tongue logo. I
    have not scored criterion 10 as 0, because the Appendix A rule names published games, but I would not
    show it publicly as it stands. Redesign away from that motif, for example a closed smile with a
    silver ribbon of speech curling out, or a silver tongue shown as a scroll. It is a cheap redraw.
14. **Value lift for dim icons.** These sink on the Umbra and Soot slots. Raise the lit faces one ramp step
    and add a top-left highlight run:
    - `consumables/icon_consumable-flagon-ale_24x24.png`: body N4 and N5 to N5 and N6, an N7 edge on the
      lit side, and a foam cap of 3 or 4 px of Candle and Bone bulging over the lip with one drip, so it
      says "ale" like the Tavern Tankard does.
    - `relics/icon_relic-bottomless-flask_24x24.png`: N4 fill to N5, with an N7 highlight on the shoulder.
    - `perks/icon_perk-shrug-it-off_24x24.png`: W2 planks to W3, with W5 on the top rim.
    - `perks/icon_perk-eagle-eye_24x24.png`: add a W5 highlight run along the crown of the head.
    - `perks/icon_perk-arcane-echo_24x24.png`: outer arcs A1 to A2, and add an A3 inner line.

    Raises criterion 7 for perks, consumables and relics.

If items 1 to 12 and 14 are done, I expect relics at about 8.1, perks 8.0 to 8.1, spells 8.0, HUD 16 px
8.0, and the lane at or just over 8.0.

### Nice to have

- **Ysolde's Shaved Die (both sizes).** The main fill is V5 (pink). Shift it down one step (V5 to V4, V4
  to V3, V3 to V2) and keep V5 or V6 only on the top-facet highlight, so it matches section 7's Velvet V2
  to V4 die with Gold marks and reads as velvet, not candy.
- **Drowned Hymnal (both sizes).** It uses the Drowned Teal ramp, which 4.2 reserves for Act 2
  environments and enemies. I like it as a story touch. Either get art-director sign-off that a relic icon
  may carry its act's ramp, and write that into 4.2, or remap T2 to T5 onto C2 to C5.
- **`spells/icon_spell-ward_24x24.png`.** The W4 lines on Straw are irregular, so they read as crazing (a
  cracked shield). Regularise them into 4 or 5 clear hexagon cells with Straw centres and Tan edges, plus
  one Candle glint. That matches the section 7 "hexagonal shimmer".
- **`relics/icon_relic-rattling-cup_24x24.png` and `_16x16.png`.** The cup reads as a wooden bucket. Make
  it a taller leather dice cup (W2 and W3 with a stitched rim), tipped so the dice tumble out of the
  mouth. Draw the rattle at x19 to 20 as two short Bone strokes, not grey bars.
- **Pixel noise.** Remove the single-pixel C1 and C3 specks on Chipped Whetstone at (11,10), (6,12),
  (13,12), (9,13), (16,14), (12,15) and (11,17). Merge the stray W1 and W2 specks on Shrug It Off into 2
  plank lines.
- **`weapons/icon_weapon-twin-daggers_24x24.png`.** The blades are as long as the Shortsword's, so it reads
  as crossed swords. Shorten each blade by 3 to 4 px and widen the guards slightly.
- **`consumables/icon_consumable-firepot_24x24.png`.** The flame at the neck is 6 px and easy to miss.
  Enlarge it to about 8 x 6 px with a Candle core, so "lit" reads at 1x.
- **HUD fit.** For the hanging items (both lanterns, Snake Eyes Charm, Leaky Coin Purse), shorten the
  hanger by 1 px so the top edge clears the slot frame.
- **Graceful Recovery and Steady Grip** share one effect ("Fumbles deal full damage"). Once both are
  redrawn, keep them visibly related (for example, both showing the cracked Pewter die) so a player
  connects them.
