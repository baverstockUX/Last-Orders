# Critic A (art director): item icons, round 2

Scope: 64 icons at 24 x 24 (32 relics, 18 perks, 5 consumables, 4 spells, 5 weapons) and 32 HUD relic
icons at 16 x 16, as on disk on 2026-12-06 in `assets/art/icons/{relics,perks,consumables,spells,weapons}/`
(`_wip` skipped). Standard: art bible sections 3, 4, 7, 8 and Appendix A. Evidence used:
`production/qa/evidence/art/icons/round2/` (in-game shots first, then contact sheets and
`index_labelled.png`) plus my own measurements and zooms in `/tmp/critic_icons_A/`. I read no notes,
reports or other critics' files.

## 1. Verdict

**Overall 7.4. Does not ship at 8.0.**

- Automated palette check: **passed** for all 96 files (0 off-palette pixels, alpha strictly 0 or 255,
  RGBA 8-bit, no colour profile chunks, never more than one accent ramp, every 16 px icon at 8 colours
  or fewer including Ink, imports lossless with mipmaps off and the project filter nearest).
- No group criterion is below 6, so the lane is close. What holds it under 8 is a band of about 20
  icons that misread at 1x, one icon with an IP likeness (Silver Tongue perk, which I would block on its
  own), one icon that breaks a written colour spec (Ysolde's Shaved Die), and dark outer edges that
  vanish on the Soot slot.
- The "must fix" list in section 5 is about 20 icons of targeted redraws plus three global passes. Done
  as written, every group reaches 8.

## 2. Scores

Criterion 9 (animation) does not apply; each overall is the mean of the other nine. The lane overall
is the mean weighted by icon count.

| Group (count) | 1 Palette | 2 Silhouette | 3 Tech fit | 4 Line | 5 Clean | 6 Light and form | 7 Value in context | 8 Set consistency | 10 World fit | Overall |
|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| Relics 24 px (32) | 8 | 7 | 8 | 7 | 7 | 7 | 7 | 8 | 8 | **7.4** |
| Relics 16 px HUD (32) | 8 | 7 | 8 | 8 | 8 | 7 | 7 | 8 | 8 | **7.7** |
| Perks 24 px (18) | 7 | 6 | 8 | 7 | 7 | 7 | 6 | 7 | 6 | **6.8** |
| Consumables 24 px (5) | 8 | 7 | 8 | 8 | 7 | 7 | 6 | 8 | 8 | **7.4** |
| Spells 24 px (4) | 9 | 7 | 8 | 8 | 7 | 7 | 8 | 8 | 7 | **7.7** |
| Weapons 24 px (5) | 8 | 8 | 8 | 8 | 8 | 7 | 7 | 8 | 7 | **7.7** |
| **Lane (96)** | | | | | | | | | | **7.4** |

### Weakest icons by kind (indicative per-icon overall)

| Kind | Weakest | Why, in one line |
|:-|:-|:-|
| Perks | `perk-silver-tongue` (blocked, criterion 10 at 2) | Red lips, upper teeth, tongue hanging over the lower lip: the composition of the Rolling Stones lips-and-tongue logo |
| Perks | `perk-fates-favour` 6.0, `perk-graceful-recovery` 6.2, `perk-arcane-echo` 6.4, `perk-light-feet` 6.5, `perk-keen-edge` 6.6, `perk-shrug-it-off` 6.6, `perk-old-hand` 6.7 | Two-object muddles, grey-on-Soot edges, a white stick with no hilt, a quill on a loaf |
| Relics | `relic-bent-copper-penny` 6.3 (both sizes), `relic-steady-grip` 6.3 (both), `relic-wine-stained-kerchief` 6.4 (both) | A tan biscuit, a grave cross, a sheet pinned on two pegs |
| Relics | `relic-ysoldes-shaved-die` 6.8 (both), `relic-the-loaded-die` and `relic-weighted-die` at 16 px 6.9, `relic-cellar-lantern` 16 px 7.0, `relic-rattling-cup` 16 px 7.0 | Velvet out of spec and a face in the dots; two near-identical grey hexagons; iron frame lost on Soot; flowerpot and eyeball |
| Consumables | `consumable-flagon-ale` 6.5, `consumable-firepot` 6.7, `consumable-cask-of-healing-ale` 7.0 | Grey teapot with no ale; brown onion with a 6 px flame; lumpy green plus and Dusk hoops |
| Spells | `spell-blink` 6.2, `spell-ward` 7.2 | A purple key; a crackled pie slice rather than a hex shimmer |
| Weapons | `weapon-warhammer` 7.0 | Head is a lozenge with an Umbra streak through it; Umbra pommel lost on Soot |

Strongest, to use as the house bar for the redraws: `relic-tavern-tankard`, `relic-drowned-hymnal`,
`relic-scholars-spectacles`, `relic-croupiers-marked-card`, `relic-gnawed-crown`, `relic-snake-eyes-charm`,
`relic-debtors-golden-chain`, `perk-lucky-charm`, `perk-iron-constitution`, `perk-brutal-critical`,
`perk-eagle-eye`, `spell-frost-nova`, `spell-firebolt`, `consumable-healing-draught`,
`consumable-mana-tonic`, `weapon-twin-daggers`, `weapon-shortsword`.

### Measurements (my census, `/tmp/critic_icons_A/census.json`)

| Group | Max colours | Over 8 colours | Mean single-pixel clusters | Mean interior Ink pixels |
|:-|:-:|:-:|:-:|:-:|
| Relics 16 | 8 | 0 of 32 | 3.2 | 4.2 |
| Relics 24 | 13 (Hal's Lantern) | 14 of 32 | 7.1 | 5.3 |
| Perks | 12 | 12 of 18 | 5.8 | 10.5 (Arcane Echo 62) |
| Consumables | 11 | 4 of 5 | 6.0 | 4.0 |
| Spells | 5 | 0 of 4 | 6.5 | 4.2 |
| Weapons | 11 | 2 of 5 | 3.8 | 2.0 |

- Outer outline: 100% Ink on every icon except deliberate glints left unoutlined in `perk-keen-edge`
  (5 px at (7..10, 6..9)), `perk-deflection` fletching (4 px at x 6..7, y 9..13), `perk-light-fingers`
  motion ticks (4 px) and `relic-croupiers-marked-card` 16 px (2 px at (13, 9..10)).
- Contrast against the Soot slot fill: Ink against Soot is 1.11:1, so in every in-game slot the
  silhouette is carried by the first ring of fill inside the outline. Share of that ring at 3:1 or
  better against Soot: `relic-cellar-lantern` 0% (16 px) and 2% (24 px), `perk-shrug-it-off` 7%,
  `perk-silver-tongue` 9%, `perk-fates-favour` 9%, `consumable-mana-tonic` 12%, `perk-graceful-recovery`
  22%, `spell-blink` 28%, `relic-ysoldes-shaved-die` 29 to 31%, `relic-dicers-glove` 16 px 29%,
  `consumable-cask-of-healing-ale` 30%, `consumable-flagon-ale` 34%.

## 3. First read at 1x, as a player

- **HUD relic strip** (`hud_relic_strip_*_1x.png`): a tidy, warm row of framed trinkets that belongs to
  this game. Without the tooltip I can name the lantern, hymnal (book with a note), card, crown,
  spectacles, ring, boots, tankard, knuckle-duster and the two dice charms. The second slot of strip A
  is a brown lump (bread? a pouch?), not a penny. The seventh is a pale sheet I took for a map, not a
  kerchief. The last two (Loaded Die, Weighted Die) are the same grey hexagon with a white triangle;
  the lead weight that should tell them apart is a near-Soot nub. Rattling Cup reads as a flowerpot
  with an eyeball over it. Steady Grip reads as a totem or a grave marker. The Cellar Lantern is an
  orange window floating in nothing: its iron frame is gone against the slot.
- **Merchant**: purse, glove, ring, potion, bottle, horseshoe and whetstone all read at a glance. The
  Blink scroll is a purple key or a Venus symbol.
- **Level-up and spoils cards**: Eagle Eye is instant. Graceful Recovery is a grey rock with a stick
  through it. Keen Edge is a white stick. Silver Tongue Lozenge (a wrapped sweet) and The Loaded Die
  (d20 with "20") are clear and pleasing.
- **Treasure**: Gambler's Thumb Ring, Weighted Die (24 px, the "1" helps) and Frost Nova read well.

Overall impression: a cohesive, palette-true set that already looks like one hand made it, let down by
a minority of icons that need the tooltip to be understood.

## 4. What works

- **Palette discipline is exemplary.** Zero off-palette pixels in 96 files; weapons and pickups stay on
  the master 32 as 4.2 requires; Hearthlight appears only on hearth and lantern pieces, where 4.2
  permits it.
- **Semantic colour is used with real intent (4.3).** Might Flame on the Iron Knuckles grip, Finesse
  Frost on the Soft-soled Boots laces, Wits Arcane on the spectacles' bridge, Charm Honey on the
  lozenge wrappers, a Lichen tick on Receipt in Full, a Lichen "+" on both healing consumables,
  Firebolt exactly to spec (Spark core, Flame body, round head, no red), Frost Nova in Ice, Frost and
  Damp, Ward in Honey and Straw, Lucky Charm matching the HUD's horseshoe Luck tokens, The Loaded Die
  in Bone with Soot numerals as section 7 specifies.
- **The 16 px HUD set is genuinely redrawn, not shrunk.** At most 8 colours, few orphans, curves that
  step cleanly, and the concept of each 24 px parent kept.
- **Story in the object (criterion 10).** Hal's Lantern, Edric's Signet, the dripping Drowned Hymnal,
  the bite out of the Gnawed Crown, the drilled hole in The Loaded Die and Wendel's cask all hint at
  characters and Tales.
- **Set consistency with the approved bar.** Flat 2 to 4 tone clusters, Ink outer line and warm
  hue-shifted shadows sit comfortably beside the Newcomer and Cellar Grunt sprites.

## 5. Fixes, ranked by how much each raises the score

### Must fix to reach 8

1. **`perk-silver-tongue_24x24` (IP likeness, blocks the icon).** Rows 3 to 19: wide red lips, a white
   upper tooth row (y 7 to 8), an Ink mouth band (y 9 to 10) and a grey tongue hanging over the lower
   lip (x 8 to 15, y 10 to 18) reproduce the layout of the Rolling Stones lips-and-tongue logo. Redraw
   with a different idea: a closed, side-on smirk (lips only, no teeth, no protruding tongue) with a
   2 x 2 Candle and Pewter glint at the corner of the mouth, and a Honey W5 accent for Charm (4.3).
   Keep F3 out of it (F3 means hostile intent); use F2 for the lips with F1 shadow and F4 highlight.
   Raises perks criterion 10 from 6 to 8.

2. **Silhouette redraws of the misreads (criterion 2, all groups; also 5 and 7).** Each must pass the
   solid-Ink test at 1x and read on the Soot slot.
   - `relic-bent-copper-penny` (16 and 24): it is Tan and Honey, so it reads as leather or bread. Make it
     copper: body W3 Oak, light side W4, a 1 px F4 Flame rim highlight on the upper-left arc, W2 shadow.
     Add a 1 px W2 inner rim ring one pixel inside the outline so it reads as a coin. Turn the bend into
     a clear fold: the top-right flap (16 px: the W2 wedge at x 7 to 12, y 3 to 8) becomes W4 catching
     light, with a W1 crease along its lower edge and a one-pixel step in the outline where the fold
     starts.
   - `relic-wine-stained-kerchief` (16 and 24): remove the two pegs (16 px: (1..3, 0..2) and
     (12..14, 0..2); 24 px: W pixels in x 3 to 20, y 2 to 3), which make it a hung sheet. Draw a
     folded triangular kerchief or one with a knot at top centre, and move the stain from the right
     edge (24 px: x 16 to 20, y 10 to 18; 16 px: x 11 to 13, y 6 to 12) to a round F2 blot of about
     5 x 4 px (3 x 3 at 16 px) in the middle, F1 on its lower-right edge, with one 1 px drip.
   - `relic-steady-grip` (16 and 24): the T crossbar on top plus the wide pommel at the bottom reads as
     a grave cross and duplicates Last Stand's sword-in-stone. Rotate to the weapons' 45 degree
     diagonal, show a short crossguard, a wrapped grip in regular 2 px diagonal W3 and W2 bands
     (replace the random W1, W2, W3 checker at 16 px rows 5 to 11, which is noise) and a Honey strap.
   - `perk-fates-favour`: the brown and grey shield and the grey die merge into one blob. One object:
     a heater shield in C3 and C4 with an N6 rim, carrying a Bone d20 face emblem (central N8
     triangle, Ink outline), so it says "saves" and "dice" at once.
   - `perk-graceful-recovery`: the 1 px Honey stick reads as a skewer. Make it a 3 px bandage in N7 and
     N8 with W5 wrap marks, and draw the crack in N3, not Ink (see fix 4).
   - `spell-blink`: the ring on the left (A1 and A2, x 3 to 11, y 12 to 20) joined to a star makes a key.
     Show the implosion from 7: an A3 and Candle 4-point star at the centre with two or three
     concentric broken A2 rings collapsing onto it, or a stepped A2 afterimage of a small figure. No
     A1 at the edge.
   - `perk-light-feet`: the wing is a quill (it duplicates Quick Study) and the shoe a loaf. Use the
     Soft-soled Boots silhouette (heel, ankle, toe) with a three-feather fan rising from the heel,
     feathers N8 and N7 with N6 shadow and Frost C5 tips (Finesse, 4.3).
   - `perk-keen-edge`: an all-Candle blade with no hilt reads as a stick. Steel in N6 and N5 with a 1 px
     N8 cutting edge, a short W3 hilt and crossguard at the lower left, and the glint as one Ink-outlined
     2 x 2 cluster instead of five loose pixels at (7..10, 6..9).
   - `consumable-flagon-ale`: a grey jug with no ale (21% of fill at 3:1 against Soot). Lift the pewter
     to N6 and N7 with N8 top-left highlights, keep N4 and N5 only for the shadow side, and show ale:
     a Honey and Gold surface at the mouth with an N8 foam lip spilling over.
   - `consumable-firepot`: enlarge the flame (now 12 px at x 13 to 18, y 1 to 4) to about 5 x 6 with an
     F6 core, F5 body and F4 tips, give the pot a defined neck, and stuff a Bone N7 rag into it so
     "lit rag" reads.
   - `relic-rattling-cup` 16 px: draw the die as a cube (N8 top face, N7 front, N6 side, Soot N2 pips,
     not Ink), not the rounded blob at (7..11, 0..4); flare the cup mouth wider than the base and
     replace the two W1 stripes (rows 7 and 10) with one W2 lip line, so it stops reading as a
     flowerpot.

3. **Tell The Loaded Die from the Weighted Die at 16 px, and put Ysolde's die back in spec
   (criteria 1 and 2).**
   - `relic-the-loaded-die_16x16`: make the central face Gold (F5 with an F6 apex, rows 3 to 9) to say
     "crit range +2", in line with the natural-20 Gold rule in section 7. Delete the three Soot pixels at
     (11, 11), (10, 12), (11, 12): invisible on the slot, and they read as dirt on the parchment sheet.
   - `relic-weighted-die` (16 and 24): the lead weight is N2, N3 and N4 (24 px: x 17 to 22, y 13 to 20)
     and vanishes on Soot. Repaint it N6 and N5 with an N7 top-left highlight, N4 only on its underside,
     and grow it by 1 px so it reads as metal hanging off the corner.
   - `relic-ysoldes-shaved-die` (16 and 24): section 7 fixes Ysolde's die at Velvet V2 to V4 with Gold
     numerals; the icon's body is V5 (118 px at 24 px) with V6 highlights (23 px at x 12 to 20,
     y 2 to 7). Shift down one step (V5 to V4, V4 to V3, V3 to V2) and keep V5 only as a 1 px rim on the
     top-right edge; drop V6. Replace the gold dots (16 px: (7..8, 5), (6, 7), (9, 7), (5, 9), (7..8, 9),
     (10, 9)), which read as a jack-o'-lantern face, with a continuous 1 px F5 triangle or a small F5
     "10" (the relic turns a natural 1 into a 10).

4. **Interior lines in the local dark tone, holes transparent (criterion 4).** 8.2 says interior lines
   never use Ink. Recolour:
   - `perk-arcane-echo`: the doubled Ink lines between the arcs (x 12 to 13, 15 to 16 and 18 to 19,
     y 2 to 22) become one shared Ink line or a transparent gap; recolour the outer arc from A1 (it is
     35% near-Soot) to A2 and the inner arcs to A3; replace the three scattered Candle pixels on the orb
     at (5, 8), (4, 9), (3, 11) with one 2 x 2 Candle highlight at (4..5, 9..10).
   - `relic-hals-lantern_24x24` window mullions: Ink to H2 or W2.
   - `relic-dicers-glove` finger separations: Ink to W1.
   - `perk-graceful-recovery` crack: Ink to N3.
   - `perk-quick-study` book gutter: Ink to W2.
   - `relic-twin-faced-coin` centre seam: Ink to W1, keep the F4 stitches.
   - Holes that are Ink-filled should be transparent: the gap between the tines of
     `relic-choir-tuning-fork_16x16` (and between the tines and the vibration arcs), the link holes of
     `relic-debtors-golden-chain`, the finger holes of `relic-iron-knuckles_16x16`.

5. **Light the outer edge for the Soot slot (criterion 7).** Every in-game slot is Soot, against which
   Ink is invisible (1.11:1), so the outer ring of fill must carry the shape. Target: at least half of
   that ring at 3:1 against Soot, lit on the top and left.
   - `relic-cellar-lantern` (0% and 2% now): 16 px left frame post x = 4 to N6, right post x = 11 to N5,
     cap row 4 to N6 with N7 at (5, 4), handle ring rows 1 to 3 from N5 to N6; the same at 24 px for
     the N3 and N4 frame at x 6 to 16, y 1 to 19.
   - `perk-shrug-it-off`: rim from N3 and N5 to N5 and N6 with an N7 arc on the top-left quarter; boss
     highlight a 2 x 2 N7 cluster.
   - `consumable-cask-of-healing-ale`: hoops from Dusk N4 (77 px) to N5 and N6; redraw the plus at
     x 5 to 11, y 9 to 15 as a crisp 5 x 5 L3 cross with L2 on its lower and right edges (it is lumpy
     now).
   - `weapon-warhammer`: remove the Umbra streak through the head (N3 at about x 12 to 16, y 6 to 10);
     make the head a block with an N7 striking face, N6 body, N5 underside and a short back spike;
     pommel (x 2 to 4, y 20 to 22) from N3 to N5.
   - `relic-steady-grip`, `relic-dicers-glove` 16 px and `relic-ysoldes-shaved-die` lower facets get the
     same treatment as part of fixes 2 and 3.

6. **Speckle clean-up (criterion 5).** Single pixels that read as noise rather than detail: the
   whetstone grain on `relic-chipped-whetstone_24x24` (group into 2 px flecks or remove), the ragged page
   edge of `relic-collectors-ledger_24x24` (a clean W5 page block with W4 lines on alternate rows),
   `perk-old-hand` and `perk-light-feet` skin and leather flecks, `perk-shrug-it-off` wood flecks. Studs,
   rivets and glints (Lucky Charm nails, cask rivets) are deliberate and can stay.

### Nice to have

- `spell-ward`: replace the irregular crackle (W4, x 4 to 20, y 3 to 20) with a regular honeycomb of
  3 or 4 cells in 1 px W4 on W6, plus one N8 glint, to match the "hexagonal shimmer" in section 7.
- `perk-brutal-critical`: the burst is nearly all F5; put F6 on the ray tips and a 2 x 2 Candle core
  where the hammer strikes, so it carries the full crit trio (Gold, Spark, Candle).
- `perk-iron-constitution` mid tone F3 to F2 or F4: F3 is reserved for hostile tells.
- `perk-old-hand`: let it hold a Bone d20 in an open palm rather than a fist round a white block.
- `weapon-spear`: widen the head to a 3 px leaf with an N8 edge so it survives 1x.
- Colour economy at 24 px: Hal's Lantern (13), Tavern Tankard, Deflection, Old Hand, Shrug It Off (12
  each) and ten more at 11. Merge near-duplicate tones to reach 10 or fewer (see the bible note below).
- Lighting: the whole set is keyed from the top left, where 4.6 says top. It is consistent and fine for
  icons that never flip; record it in the bible rather than repaint.

### Outside this lane (for the bible owner and the HUD lane)

- **Bible gap, 24 px icons.** Section 7 specifies only 16 x 16 icons ("at most 8 colours"). By that rule
  32 of the 64 card icons fail; I have not blocked on it because the rule is scoped to the HUD. Add a
  24 x 24 card-icon row to section 7; I recommend at most 10 colours including Ink (15 icons exceed that
  today).
- **Palette lock, Drowned Hymnal.** It uses the Drowned Teal ramp, which 4.2 allows only for Act 2
  environments and enemies. Either repaint in the C ramp (Slate, Steel, Damp) or add one line to 4.2
  allowing a Tale relic icon to use its act's ramp. I accept either; it needs a decision on paper.
- **Naming and folders (8.4, 8.5).** Files omit the variant field shown in the bible example
  (`icon_relic-lucky-horseshoe_rare_16x16.png`) and live in `assets/art/icons/<kind>/` rather than
  `assets/art/ui/icons/`. Rarity lives in data and can change, so I would amend the bible example and
  folder list rather than rename 96 files.
- **HUD slot size.** The relic slots measure 18 x 18 at 1x (1 px frame, 16 px interior), so each icon
  touches its frame; section 7 asks for 16 px icons on 20 x 20 slots. A 2 px gutter would also help
  the dark-edged icons in fix 5.
