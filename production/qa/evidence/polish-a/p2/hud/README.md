# Polish A, package 2: HUD and key strip evidence (2026-12-07)

1280 x 720 shots of the real combat room through the HUD bench
(`src/ui/hud/dev/hud_bench.gd`, see its header for the arguments).

| Shot | Shows |
|---|---|
| `first-night-full-strip_0.png` | First night (`--hint-nights=1`): the full hint list in Jersey, two rows; no "Act 1" at the top centre |
| `later-night-short-strip_0.png` | Later night: Attack, Heavy, Dash, Cast (a spell is held), Item (a belt item is held), one row in Jersey |
| `status-icons_0.png` | Ward (ending, its pip in the failure colour), Mana Tonic and Tipsy under the level badge; a spell is held and no belt item, so the strip shows Cast and not Item |
| `spell-not-ready_0.png` | Mana under the cost: the spell glyph dimmed |
| `spell-ready-glint_0.png`, `_1`, `_2` | Mana reaches the cost: the solid Candle frame, the corner sparkle, then the lit glyph |
| `xp-motes_0.png` to `_3` | Motes fanning out of the enemy, flying to the level badge, landed (61 to 81 XP) |
| `text-150_0.png`, `text-150-first-night_0.png` | Text size 150%: short strip and full strip |
| `hud-scale-150-text-150_0.png` | HUD scale 150% with Text size 150% |

Known and not fixed here: at HUD scale 150% with Text size 150% the room
banner's left end meets the XP label for the banner's 1.2 s (the banner and the
label were not moved by this package; not compared with a build before it); the "New spell" reminder plate (onboarding lane,
`balance.onboarding.spell_reminder.position_px` [8, 56]) covers the level
badge row and the new status row until the first cast.
