# Stat colours: evidence notes

Request (Christian): "The abilities etc should be colour coded for their like stat buff I get."
Rule: `design/gdd/hud-and-menus.md` Core Rule 16 (also Edge Cases, Tuning Knobs, Acceptance Criteria 19 to 21).

## Colours

One colour per stat, the art bible 4.3 picks kept (Finesse stays Frost):

| Stat | Colour | Hex | on Soot | on Umbra | on Straw (parchment) |
|-|-|-|-|-|-|
| Might | Flame F4 | #E0602F | 4.96 | 4.10 | 2.39 |
| Finesse | Frost C5 | #7FB3B8 | 7.62 | 6.31 | 1.56 |
| Wits | Arcane light A3 | #A574C9 | 5.00 | 4.14 | 2.37 |
| Charm | Honey W5 | #D9A066 | 7.72 | 6.39 | 1.54 |

Arcane A2 (#6B3F8C) reads 2.29 on Soot, so Wits text and bands use A3; A2 stays as icon shading.
None of the four reads on parchment, and none is a reserved colour (Gold, Spark and Candle for crits
and the d20, Ember red for damage and failure, Lichen for success), so every stat colour is drawn on
Soot: the stat chip brings its own Soot plate in an Ink outline. The chip never touches a rarity frame,
so rarity stays the frame, the oak card stays neutral, and Finesse (Frost) is not the Uncommon frame
(Frost): shape, icon and word tell them apart.

## The mark

- **Stat chip** (`StatChip`): Soot plate, 1 px Ink outline; per stat a 3 px band of the stat colour,
  the 16 px stat icon (fist, feather, eye, tankard) and the name in the stat colour (LabelMicro theme
  variation, colour override only). Training shows the gain ("+1 Might"). Compact mode (bands and
  icons) on merchant tiles and two-stat kit cards. A dimmed card dims its chip.
- **HUD relic lip**: a 3 px stat-coloured strip under each relic icon in the HUD strip (halves with an
  Ink seam for two stats); the relic tooltip shows name, rarity line, chip and description.
- **Neutral**: no stat, or more than two, gives no chip and no lip.
- **Slim** (merchant tiles only): when a tile's price row also carries a note ("short", "haggled")
  and the icons do not fit beside it, measured in the live font, the chip keeps only its colour bands.
  Found in the pad bot run: "100 gold" and "short" overlapped beside a two-stat chip.

See `chip_zoom.png`, `hud_zoom.png` and `whet_zoom.png` (enlarged crops).

## Tagging

Derived from effect data by `StatTags` (pure RefCounted), rules in `data/balance/ui.json` section
`ui.stat_marks`. Per effect: own `stat` field ("trap" is Wits, "all" all four), else the modifier key's
stat, else the effect type's (spell casts and mana are Wits), else the buff id's. Only buffs count
(positive values; negative ones for price, dash cooldown and damage taken). Penalties and disadvantage
never mark. Ordered by count, ties Might, Finesse, Wits, Charm. Weapons: every scaling stat at 0.4 or
more, heaviest first. No shipped item needs the `stat_tag` override.

Shipped items (64), as resolved by the game at the time of these shots:

| Kind | Item | Stat mark |
|-|-|-|
| Perk | Iron Constitution | Might |
| Perk | Keen Edge | Might |
| Perk | Light Feet | Finesse |
| Perk | Deep Reserves | Wits |
| Perk | Hearty Meal | neutral |
| Perk | Quick Study | Wits |
| Perk | Light Fingers | Charm |
| Perk | Old Hand | neutral |
| Perk | Lucky Charm | neutral |
| Perk | Graceful Recovery | neutral |
| Perk | Deflection | Finesse |
| Perk | Shrug It Off | Might |
| Perk | Arcane Echo | Wits |
| Perk | Silver Tongue | Charm |
| Perk | Eagle Eye | Finesse |
| Perk | Fate's Favour | neutral |
| Perk | Last Stand | neutral |
| Perk | Brutal Critical | Finesse |
| Relic | Chipped Whetstone | Might |
| Relic | Tavern Tankard | Might |
| Relic | Bent Copper Penny | neutral |
| Relic | Steady Grip | neutral |
| Relic | Cellar Lantern | Wits |
| Relic | Silver Tongue Lozenge | Charm |
| Relic | Iron Knuckles | Might |
| Relic | Scholar's Spectacles | Wits |
| Relic | Soft-soled Boots | Finesse |
| Relic | Leaky Coin Purse | Charm |
| Relic | Gambler's Thumb Ring | Finesse |
| Relic | Weighted Die | neutral |
| Relic | Dicer's Glove | Finesse |
| Relic | Wine-Stained Kerchief | neutral |
| Relic | Snake Eyes Charm | neutral |
| Relic | Merchant's Ledger Page | Charm |
| Relic | Bottomless Flask | Wits |
| Relic | Croupier's Marked Card | Finesse |
| Relic | Twin-Faced Coin | neutral |
| Relic | Heart of the Hearth | neutral |
| Relic | Rattling Cup | neutral |
| Relic | The Loaded Die | Finesse |
| Relic | Choir Tuning Fork | neutral |
| Relic | Debtor's Golden Chain | neutral |
| Relic | The Gnawed Crown | Might |
| Relic | Drowned Hymnal | Wits |
| Relic | Receipt in Full | Charm |
| Relic | Collector's Ledger | Charm |
| Relic | Ember Vow | Finesse |
| Relic | Hal's Lantern | neutral |
| Relic | Ysolde's Shaved Die | neutral |
| Relic | Edric's Signet | Charm |
| Spell | Firebolt | Wits |
| Spell | Frost Nova | Wits |
| Spell | Ward | Wits |
| Spell | Blink | Wits |
| Consumable | Healing Draught | neutral |
| Consumable | Mana Tonic | Wits |
| Consumable | Flagon Ale | neutral |
| Consumable | Firepot | neutral |
| Consumable | Cask of Healing Ale | neutral |
| Weapon | Shortsword | Might and Finesse |
| Weapon | Warhammer | Might |
| Weapon | Twin Daggers | Finesse |
| Weapon | Spear | Finesse and Might |
| Weapon | Oak Staff | Wits |

Neutral items, and why: Luck relics and hooks (Bent Copper Penny, Lucky Charm, Rattling Cup, Debtor's
Golden Chain, whose price rise is a penalty), dice-bending without a stat (Weighted Die, Snake Eyes
Charm, Steady Grip, Graceful Recovery, Ysolde's Shaved Die), all-stat effects (Old Hand, Fate's Favour,
Twin-Faced Coin, Choir Tuning Fork), healing and survival (Hearty Meal, Last Stand, Wine-Stained
Kerchief, Heart of the Hearth, Hal's Lantern, Healing Draught, Flagon Ale, Cask of Healing Ale) and the
Firepot (a thrown attack, no stat). Seasoned is Might (max HP). At the merchant a whetting takes the
carried weapon's stats, a Luck token is neutral.

## Shots (1x, 640x360)

| File | What |
|-|-|
| `levelup_perk.png` | Level-up: Eagle Eye Finesse, Graceful Recovery neutral, Keen Edge Might |
| `levelup_training.png` | Training: "+1 Might" etc. per stat, body "Now +N" |
| `levelup_seasoned.png` | Seasoned card: Might |
| `spoils_boss_relic.png` | Spoils (boss relic choice) with chips |
| `merchant.png` | Merchant tiles (compact chips bottom right, two-stat whet), info plate chip |
| `merchant_short_gold.png` | Merchant with 65 gold: "short" tiles keep the icon chip where it fits (Leaky Coin Purse, Frost Nova scroll) and slim to the colour bands where it does not (Gambler's Thumb Ring, two-stat Whet your blade); `slim_zoom.png` enlarges them |
| `treasure.png` | Treasure: Scholar's Spectacles Wits, Frost Nova scroll Wits, Spear Finesse and Might |
| `hud_relic_row.png` | HUD relic strip: Cellar Lantern Wits lip, Tavern Tankard Might lip, Weighted Die no lip |
| `hud_relic_tooltip.png` | HUD relic tooltip with chip |
| `tavern_background.png` | Tavern Background panel: stat icons on backgrounds, "+1 Might" chip |
| `before/` | The same screens before this change |
| `padbot_levelup_perk.png` | Real play (pad bot): Last Stand neutral, Deep Reserves Wits, Light Fingers Charm |
| `padbot_merchant_overlap_found.png` | Real play, first pad bot run: "100 gold" and "short" overlapped beside the two-stat whet chip (fixed by the slim chip) |
| `padbot_merchant_fixed.png` | Real play after the fix: the whet tile slims to its two bands, one-stat tiles keep their icons |
| `contact_sheet_before_after.png` | Before and after, side by side |

The level-up, merchant and tavern shots were taken at 2x (UiShot doubles a 640x360 window) and
reduced to 1x with nearest sampling; treasure and HUD shots are native 1x.

Commands (repo root, G = Godot 4.7.2, under `xvfb-run -a`, debug builds only):

- Level-up cards: `$G --path . --resolution 640x360 res://src/ui/menus/dev/screens_gallery.tscn --
  --screen=levelup_perk|levelup_training|levelup_relic|levelup_seasoned --gallery-shot=<png>`
- Merchant: `$G --path . --resolution 640x360 -- --route=merchant --act=1 --gold=300 --shot=<png>`
  (and `--gold=65` for the short-of-gold shot)
- Treasure: `$G --path . -- --route=treasure --demo --act=1 --unlocked --auto=open
  --relic=scholars_spectacles --scroll=frost_nova --weapon=spear --shot=<png> --shot-delay=4`
  (the three item flags are new, debug only)
- HUD relic row and tooltip: `$G --path . res://src/ui/hud/dev/hud_bench.tscn -- --moment=normal
  --shots=<dir> --name=hud` and the same with `--hover-relic=0` (new bench flag)
- Tavern: `$G --path . --resolution 640x360 -- --route=tavern --tavern-demo=background
  --tavern-runs=3 --tavern-shot=<png>`

## Art bible amendment (not made here; art-director owns section 4.3)

Stats row: "Might F4, Finesse C5, Wits A3 (A2 for icon shading only), Charm W5. Drawn only on Soot
(the stat chip) or inside an Ink outline, never directly on parchment or a rarity frame; Finesse shares
Frost with the Uncommon frame, so the chip's shape, icon and word carry the meaning."

## Runs

- Unit tests: `tests/unit/progression/stat_tags_test.gd` (17), `stat_colours_test.gd` (6),
  `stat_chip_test.gd` (11), `tests/unit/economy/merchant_stat_tile_test.gd` (6): all pass.
- Full suite (`-a res://tests`): 1618 test cases, 0 failures, 0 errors.
- Pad bot (`--padbot --runs=1 --seconds=600`): three runs. Run 1 logged one FAIL outside this lane
  ("disconnecting the pad in play did not pause", combat room) and showed the merchant overlap; run 2
  clean; run 3 after the slim fix clean (0 fails, 0 rescues), through level-up, Training, treasure,
  merchant, hearth, boss and results.
