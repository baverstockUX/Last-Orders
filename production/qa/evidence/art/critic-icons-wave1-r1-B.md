# Critic B verdict: item icons, polish wave 1, round 1

Scope: 64 icons at 24 x 24 (32 relics, 18 perks, 5 consumables, 4 spells, 5 weapons) and the 32 relic HUD icons at 16 x 16. Judged against `design/art/art-bible.md` sections 3, 4, 7, 8 and Appendix A, with the shipped tavern, title, Act 1 backgrounds, Newcomer and Cellar Grunt as the bar. Lens for this critic: does each icon read as its item at 1x, does the set feel like one hand, does it sit with what already shipped.

## 1. Overall

**7.4 overall (mean of the six groups; 7.3 weighted by file count). Does not ship at 8.0.**

No criterion falls below 6, binary alpha passes on all 96 files, and the palette census passes (every pixel is in the master 32 plus at most one accent ramp). What holds the lane back is readability: about one icon in five does not read as its item at 1x, and the 16 px HUD set loses more on top of that. The spells and the HUD set are the two groups that need real redraws; relics, perks, consumables and weapons are each a handful of fixes away from 8.

## 2. Scores

Criterion 9 (animation) does not apply; each overall is the mean of the other nine.

| Group | 1 Palette | 2 Read | 3 Tech | 4 Line | 5 Clean | 6 Light | 7 Value | 8 Set | 10 World | Overall |
|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| Relics 24 px (32) | 7 | 7 | 8 | 8 | 7 | 7 | 8 | 8 | 8 | **7.6** |
| Perks 24 px (18) | 8 | 7 | 8 | 8 | 7 | 7 | 7 | 8 | 8 | **7.6** |
| Consumables 24 px (5) | 7 | 8 | 8 | 8 | 8 | 8 | 7 | 8 | 8 | **7.8** |
| Spells 24 px (4) | 7 | 7 | 7 | 7 | 6 | 6 | 7 | 6 | 7 | **6.7** |
| Weapons 24 px (5) | 7 | 8 | 8 | 8 | 8 | 8 | 7 | 8 | 7 | **7.7** |
| HUD relics 16 px (32) | 6 | 6 | 8 | 7 | 6 | 7 | 8 | 7 | 7 | **6.9** |

### Weakest individual icons (estimated overall)

| Icon | Overall | Main reason |
|:-|:-:|:-|
| `spells/icon_spell-ward_24x24` | 6.1 | Point-up Honey hexagon is the d20 silhouette (bible 3: dice are the only hexagons); flat 4 colours, no top light; top tip clipped with no Ink |
| `relics/icon_relic-hals-lantern_16x16` | 6.0 | Gold stack with no read; 9 colours (cap 8) |
| `relics/icon_relic-hals-lantern_24x24` | 6.4 | Reads as a gold bell, beehive or gift box, not a lantern: no flame, no glass |
| `relics/icon_relic-weighted-die_16x16` | 6.3 | The "1" became an Ink blob over Candle: a grey rock with a ghost face; 10 colours |
| `spells/icon_spell-blink_24x24` | 6.4 | Thin broken spiral, three floating pixels, clipped at x 0; reads as an eye; twin of Arcane Echo |
| `relics/icon_relic-rattling-cup_24x24` (and 16) | 6.6 (6.2) | A wooden cylinder on its side reads as a barrel or log; at 16 the two dice merge into one white blob |
| `relics/icon_relic-ember-vow_24x24` (and 16) | 6.7 (6.4) | Reads as a lit cigar or firework stick; 11 colours at 16 |
| `relics/icon_relic-bent-copper-penny_24x24` (and 16) | 6.8 (6.3) | The bend is only a stripe; noisy rim; at 16 it is the same orange disc with a seam as the Twin-Faced Coin |
| `relics/icon_relic-leaky-coin-purse_16x16` | 6.6 | The coin on the sack reads as an eye: an animal head |
| `relics/icon_relic-collectors-ledger_16x16` | 6.6 | Coin emblem reads as an eye; brown blob next to the purse |
| `perks/icon_perk-graceful-recovery_24x24` | 6.8 | Cracked die with a bandage reads as a slice of cake; dash pips read as a face |
| `perks/icon_perk-fates-favour_24x24` | 6.9 | Gold spool reads as a third lantern |
| `perks/icon_perk-arcane-echo_24x24` | 6.9 | Generic purple vortex, same idea as Blink; 2.8:1 on the Soot slot |
| `relics/icon_relic-wine-stained-kerchief_24x24` | 7.0 | White rectangle with a red blot: the same read as the Croupier's Marked Card |
| `perks/icon_perk-old-hand_24x24` | 7.1 | The hand reads as a box holding a die |
| `relics/icon_relic-chipped-whetstone_24x24` | 7.1 | Reads as an iron ingot; the chip is not in the silhouette |

Icons I would pass now, or after the one-pixel glint swap in fix 4: tavern-tankard, choir-tuning-fork, gnawed-crown, debtors-golden-chain, twin-faced-coin (24), scholars-spectacles, snake-eyes-charm, soft-soled-boots, cellar-lantern, leaky-coin-purse (24), weighted-die (24), dicers-glove, perk silver-tongue, lucky-charm, hearty-meal, eagle-eye, iron-constitution, quick-study, brutal-critical, cask-of-healing-ale, frost-nova, shortsword, twin-daggers.

## 3. First read at 1x as a player

**HUD relic strip** (`after_hud_relics_1x.png`). Lantern, heart, dice, tankard and parchment register in a glance. The first slot (Weighted Die) reads as a grey stone with an "A" on it. The fifth (Bent Copper Penny) reads as a round shield or barrel lid. The seventh (Hal's Lantern) is a gold stack I could not name. Three of nine slots need the tooltip.

**Merchant** (`after_merchant_patched_preview_1x.png`). Boots, firepot, mana tonic and Blink read. The lozenge reads as a gem, which is close enough. The whetstone reads as an iron ingot. The Wine-Stained Kerchief reads as an envelope or card. The icons sit well on the oak cards and make the shop far easier to scan than the text-only `before_merchant` shot.

**Treasure** (`after_treasure_offers_patched_preview_1x.png`). Lozenge and Frost Nova read instantly. Frost Nova is one of the best icons in the lane.

**Level-up** (`after_levelup_perk_patched_preview_1x.png`). Deflection (sword with a returning arrow), Silver Tongue (lips with a silver tongue) and Shrug It Off (shield) all read as their perk before I read the card. This is the screen where the icons do the most good.

**One hand?** Mostly yes. Every icon has the 1 px Ink outline, 2 px clusters, the same saturation and the same lighting, and the set sits comfortably beside the Newcomer and the Cellar Grunt. The outliers are the spells (Blink, Ward and Frost Nova are drawn as thin 1 px strokes and flat fills, like VFX frames rather than objects) and the 16 px HUD versions. These look reduced rather than redrawn, with noisier clusters (tavern-tankard_16 has 18 single pixels).

## 4. What works

- **Palette discipline at the census level.** All 96 files are in palette with at most one accent ramp. Hearthlight is used only on the hearth and tavern pieces (cellar-lantern, hals-lantern, heart-of-the-hearth, the-loaded-die). Velvet appears only on Ysolde's die, and Drowned Teal only on the Drowned Hymnal. Alpha is binary everywhere.
- **Semantics that teach the game.** The heal cross on the cask is Lichen (4.3). Mana items use the Damp and Frost ramp of the mana bar. Lucky Charm is the HUD's Luck horseshoe. Brutal Critical uses the 8-ray crit starburst. Frost Nova, Ward and Blink use the exact colours of their VFX rows in section 7.
- **Story in the pixels (criterion 10).** The Gnawed Crown's bite notch (rats), the Debtor's chain ending in a padlock, the Twin-Faced Coin's two moods, water dripping off the Drowned Hymnal, the Choir tuning fork's Ice sound waves, a bandaged cracked die for recovering from fumbles. These hint at the world rather than at a generic RPG.
- **Material separation.** Gold (F4, F5, F6 over a W3 shadow), iron (N3 to N7), oak (W1 to W4), glass (C3 to C5) and parchment (W5, W6) are clearly different materials at 1x.
- **No IP or text.** The die numeral on the Weighted Die is allowed by the d20 spec. The ledger and receipt "writing" is abstract dashes. Edric's signet shows a turret crest, not a letter.

## 5. Fixes, ranked by score lift

### Must fix to reach 8

1. **Redraw the non-reads (criterion 2; lifts relics, perks and spells by about +0.3 each).**
   - `icon_relic-hals-lantern_24x24` and `_16x16`: redraw as a lantern. Oak or iron frame (W2/W3 or N4/N5), a ring handle on top, two glass panes in H5/H6 with a 2 x 3 F6 flame at the centre, one F5 brass cap. Give it a round bellied body (tavern rounds, bible 3) so it differs from the squat rectangular Cellar Lantern by silhouette, not just colour.
   - `icon_relic-rattling-cup_24x24`: stand the cup upright, tilted about 20 degrees, with the mouth as a W1 ellipse at the top and two Bone dice leaping out above it, with 1 px motion ticks either side for the rattle. In `_16x16`, keep one die and leave a 1 px gap so the die does not merge with the cup (now a single white mass at x 9 to 14, y 10 to 14).
   - `icon_relic-ember-vow_24x24`: lay the scroll horizontal and partly unrolled, with three W3 dash "lines" and the F2 seal. Move the flame onto the paper's burning edge with a W1 char line, so it reads as a burning oath rather than a cigar.
   - `icon_relic-bent-copper-penny_24x24`: put the bend into the silhouette. Fold the right half back about 30 degrees, so it becomes a narrower, darker ellipse (W2/W3) next to a full left half. Remove the single F4 speckles round the rim. In `_16x16`, do the same so it no longer matches `icon_relic-twin-faced-coin_16x16`, and give the 16 px coin a 1 px eye and mouth on its gold half so the faces survive.
   - `icon_relic-wine-stained-kerchief_24x24` against `icon_relic-croupiers-marked-card_24x24`: make the kerchief soft. Use a draped triangle of cloth with a hanging corner, two N6 fold shadows, and a F1/F2 stain that runs off one edge. On the card, port the red diamond pip from its own 16 px version to the 24 px version and add a 1 px Ink nick in the edge as the "mark".
   - `icon_spell-ward_24x24`: replace the point-up hexagon (it reads as a d20 or honeycomb) with a rounded shell or bubble in W5, with a W6 top light and W4 underside. Keep 3 or 4 hex cells inside as the shimmer. Replace the dotted single-pixel inner ring with 2 px clusters.
   - `icon_spell-blink_24x24` and `icon_perk-arcane-echo_24x24`: separate them. Blink should show movement: an A1/A2 ghost ring on the left and a bright A3 plus N8 arrival burst offset to the right, with two A2 dash streaks between them. Delete the floaters at (2,3), (20,4) and (21,20). Arcane Echo keeps its orb but lights it from the top (A3 top-left, A1 low) instead of the current dark-centre pillow shading, with 2 or 3 repeating echo arcs on one side. That also lifts it above its current 2.8:1 on the Soot slot.
   - `icon_perk-graceful-recovery_24x24`: swap the 2 x 1 Ink dash pips (they read as eyes and a mouth) for round 2 x 2 N3 pips. Narrow the bandage to 2 px and run it diagonally so it is not read as a cake layer.
   - `icon_perk-fates-favour_24x24`: give the spool a spindle (hourglass) silhouette, with a 4 px waist and diagonal F4/F5 thread wraps. Lengthen the loose thread to 6 px or more so it cannot be read as a lantern.
   - `icon_perk-old-hand_24x24`: draw a side-on weathered hand, with curled fingers and a thumb over the die and W2 knuckle creases, instead of the cupped bowl shape.

2. **Redraw the HUD 16 px set rather than reducing it (lifts HUD from 6.9 to about 7.8).**
   - Bring these to 8 colours or fewer (bible 7): tavern-tankard 12, ember-vow 11, steady-grip 10, weighted-die 10, dicers-glove 9, drowned-hymnal 9, hals-lantern 9, rattling-cup 9, receipt-in-full 9.
   - `icon_relic-weighted-die_16x16`: drop the numeral, keep three facet tones and the central triangle, and make the lead weight a clear 3 x 3 N2/N4 lump at the lower right.
   - `icon_relic-leaky-coin-purse_16x16`: move the gold coin at about (12..13, 5..7) off the side of the sack, where it reads as an eye. Show a hole at the base with two coins dropping from it.
   - `icon_relic-collectors-ledger_16x16`: replace the round coin emblem (also read as an eye) with a gold clasp across the right edge, and add a W5 page-edge strip.
   - `icon_relic-iron-knuckles_16x16`: open the four finger rings as round 3 x 3 holes and slim the grip bar. It currently reads as an anvil or cassette.
   - Clean single-pixel noise to 2 px clusters, starting with tavern-tankard_16 (18 orphans), debtors-golden-chain_16 (10) and collectors-ledger_16 (10).

3. **Close clipped outlines (criteria 3 and 4).** These pixels sit on the canvas edge with no Ink beyond them. Shift or trim by 1 px so every icon has a 1 px margin and a closed outline:
   - `perk-last-stand`: F6 at (10..13,0); N4 stone base at (7..16,23) has no Ink under it.
   - `spell-ward`: N8 at (10..12,0).
   - `spell-blink`: A3 at (0,9..12).
   - `relic-the-loaded-die`: (11,0).
   - `relic-ysoldes-shaved-die`: (11,0).
   - `relic-ember-vow`: (17,0).
   - `consumable-firepot`: (17,0).
   - `relic-bottomless-flask`: (10..11,0).
   - `weapon-oak-staff` and `weapon-spear`: (1,23).

4. **Keep the d20 trio for the d20 (bible 1, Principle 2; criterion 1).** Gold F5, Spark F6 and Candle N8 appear together in 17 non-die icons, mostly as 1 to 5 Candle glints. The visual cost is small, but the rule is explicit and the fix is mechanical: swap the N8 pixels for W6 Straw on gold, or N7 Bone on steel.
   - Relics:
     - chipped-whetstone (19,5)
     - drowned-hymnal (12,20)
     - edrics-signet (8,4), (8,13), and 16 px (5,8)
     - ember-vow (17,2), and 16 px (11,2)
     - gamblers-thumb-ring (10,5), (10,6), (8,10), (6,11), (7,11), and 16 px (6,2), (5,6), (3,7), (4,7)
     - gnawed-crown (10,11)
     - hals-lantern (8,9), (9,9), (8,10), and 16 px (5,7)
     - scholars-spectacles (5,11), (16,11), (4,12), (15,12), and 16 px (2,9)
     - steady-grip (19,2), (18,3), (2,18)
     - twin-faced-coin (5,5), and 16 px (3,3)
   - Perks: deflection (6,11), eagle-eye (13,7).
   - Consumables: firepot (15,2).
   - Weapons: oak-staff (16,5), shortsword (19,3), (18,4).
   - `icon_spell-firebolt_24x24`: follow its VFX row ("Spark core, Flame body"). Turn the 10 px N8 core at (13..16, 5..8) into F6 and step the F5 body down to F4.
   - `icon_relic-the-loaded-die`: it is a die but not a natural 20, and its all-gold body with Spark and Candle is the exact natural-20 look. Consider a Bone die with a visible gold or lead weight, or at least drop the N8 at (7,5), (8,5).

5. **Red belongs to the enemy (bible 4.3; criterion 1).**
   - `icon_spell-firebolt_24x24`: the 22 F3 pixels along the lower edge of the trail are a red rim on a player effect, which the Firebolt row forbids. Recolour them to F4, with W3 at the tail tip.
   - `icon_weapon-spear_24x24`: the tassel at (12..14, 9..11) is F3, and an F3 glint on a weapon is the enemy tell. Make it Honey W5/W4, which also ties it to the Newcomer's scarf.
   - `icon_perk-deflection_24x24`: the sparks at (11,10) and (11,12) should be F5.

### Nice to have

- `icon_relic-chipped-whetstone_24x24`: move the stone to a cool blue-grey (C2, C3, C4 with an N6 top) so it is not read as iron. Cut a 2 x 2 notch from the top-right corner of the silhouette, and let the spark be the chip flying off.
- `icon_relic-drowned-hymnal_24x24` and `_16x16`: fan the pages open a few pixels at the top, or show the spine with two raised bands. It currently reads as a teal box. Keep the drips. Also confirm with the art-director that Drowned Teal is allowed on a UI icon: bible 4.2 lists it for Act 2 environment and enemies only.
- `icon_relic-heart-of-the-hearth_24x24`: give it a 3 x 3 H5/H6 core so it reads as glowing coals, not gingerbread.
- `icon_relic-steady-grip_24x24`: crop to a wrapped hilt with strap ends or a gripping hand. As a full sword, it reads as a weapon drop next to `icon_weapon-shortsword`.
- `icon_perk-light-feet_24x24`: it reuses the Soft-soled Boots drawing with a wing added. Change the footwear, or make the wing the dominant shape.
- `icon_consumable-flagon-ale_24x24`: draw a flagon (tall jug with a spout) so it is not a pewter twin of the Tavern Tankard relic.
- `icon_consumable-healing-draught_24x24`: add a 3 x 3 L3 "+" on a cork tag so both heal consumables speak the same 4.3 language as the cask.
- `icon_consumable-mana-tonic_24x24`: show C4/C5 liquid through the glass, not just a blue label. At 1x it can pass for a wine bottle.
- Contrast on dark slots: warhammer head (3.3:1 mean on Soot, 26% of pixels under 1.5:1), Ysolde's die (2.8:1 on Soot, 1.9:1 on the oak card) and Deep Reserves (3.1:1). Lift each one ramp step.
- Interior lines: the finger separations on dicers-glove and the neck line on leaky-coin-purse are Ink. Bible 8.2 wants the darkest local tone (W1).
- `icon_perk-eagle-eye_24x24`: the single W4 speckles on the chest read as noise. Make them 2 px feather marks or remove them.
- Lighting: 41 of 64 icons are lit from the top-left, while bible 4.6 says top, never left or right. Icons never flip, so this is a fair UI convention, but the art-director should rule on it and write it down.
- `icon_weapon-shortsword_24x24`: the gold guard and pommel do not match the Newcomer's shipped sword, which has a dark grip and no gold. Match the sprite so the icon shows the weapon you are holding.
- Visual weight: bounding boxes range from 12 x 23 (mana-tonic) to full-bleed 24 x 24 (arcane-echo, brutal-critical). A common long-axis target of about 21 px with a 1 px margin would even out the grid in the merchant and HUD rows.

Outside the art lane, seen in the evidence shots:
- The Treasure offer for the Frost Nova scroll reads "Replaces ." with the spell name missing.
- Merchant names truncate ("Silver Tongue Loz...", "Wine-Stained Ker...").
