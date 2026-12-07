# Veteran weapon icons: self-review (round 1)

**This is not an independent critic verdict.** The session had no Agent tool, so it could not run the two Opus critics. These are the builder's own scores against the art bible's Appendix A (still assets: the mean of criteria 1 to 8 and 10).

Files: `assets/art/icons/weapons/icon_weapon-chain-flail_24x24.png`, `icon_weapon-rapier_24x24.png` and `icon_weapon-cleaver_24x24.png`. Evidence in this folder: `icons/weapons_lineup_1x.png` and `icons/weapons_lineup_8x.png` (the five existing weapon icons, then the new three, on Umbra, Char and Soot), `icons/*_4x.png` and `icons/check.md`.

Automated: 24 x 24, binary alpha, 0 off-palette pixels, master palette only, 9 colours each.

| Icon | P | S | T | O | C | L | V | St | Or | Mean | Note |
|:-|-:|-:|-:|-:|-:|-:|-:|-:|-:|-:|:-|
| Rapier | 8.5 | 8 | 9 | 8 | 8 | 7.5 | 8 | 8 | 8 | 8.1 | Needle blade, brass guard and knuckle bow, steel pommel. The bow is 1 px wire, so it is thin at 1x. |
| Chain Flail | 8.5 | 8 | 9 | 7.5 | 7.5 | 8 | 8 | 8 | 8 | 8.1 | A spiked ball reads at once. The chain links are small (2 x 2 and 1 px) and read as a dotted line at 1x. |
| Butcher's Cleaver | 8.5 | 9 | 9 | 8 | 8.5 | 8 | 8.5 | 8.5 | 8 | 8.4 | Broad square blade with a Candle edge, a hanging hole and riveted oak handle. The strongest of the three. |

All three follow the set's diagonal (grip bottom left, head top right), Ink outline and top-left light, and sit in the same value range as the shortsword and warhammer.

The coverage test needs Godot's import step. `IconLibrary.has_icon` uses `ResourceLoader.exists`, and these three PNGs have no `.import` files yet. The brief said not to run Godot imports here, so `tests/unit/icons/icon_coverage_test` passes only after the editor or a headless import has imported them.

Shortsword, warhammer, twin daggers and spear icons already exist in `assets/art/icons/weapons/`, so no extra icons were made.
