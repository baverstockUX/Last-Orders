# Tavern cast, lane A: Mara, Hal, Pip (evidence notes)

Owner's ask: "Ensure the art pass includes the characters in the tavern they still look very basic apart from Tobin." Lane A replaces the PixelFigures placeholders for Mara (barkeep), Hal and Pip with sprite sets on Old Tobin's standard, and wires every patron (lane B's Brenna, Ysolde and the ghost included) to use art when a folder exists.

## What is here

| File | What it shows |
|:-|:-|
| `contact_1x.png`, `contact_4x.png` | every frame of every animation, one row per animation (Mara idle, talk, gesture; Hal idle, talk, gesture; Pip idle, talk, walk, gesture), cell crop x 20 to 76, y 24 to 80, on Umbra N3 |
| `<id>_<anim>_4x.gif` | each animation at 4x at its `frame_ms` timings (11 gifs) |
| `side_by_side_tobin_<id>.png` | Tobin's idle frame 0 beside the character's idle frame 0, same baseline, 4x |
| `before_after_placeholder_<id>.png` | the old procedural placeholder (PixelFigures, dumped by `_wip/tavern_cast/lane_a/placeholder_dump.gd`) beside the new idle frame 0, feet on the same row, 4x |
| `lineup_1x.png`, `lineup_4x.png` | the Newcomer, Tobin, Mara, Hal and Pip on one floor line (scale check) |
| `ingame_walk_250_{1x,3x}.png` | in game, the Newcomer beside Mara (x 250); Tobin to her right |
| `ingame_walk_462_{1x,3x}.png` | beside Hal (x 462; shown because the harness sets `brenna_brother_found`), with lane B's Brenna |
| `ingame_walk_820_{1x,3x}.png` | beside Pip on his patrol (walk loop), with lane B's Ysolde |
| `ingame_<id>_crop_3x.png` | close crops of the three walk shots above (game pixels, no resampling) |
| `ingame_talk_<id>_{1x,3x}.png` | talking to each: the dialogue open, line complete |
| `ingame_talk_<id>_nobox_{1x,3x}.png` | the same moment with the dialogue box hidden, so the talk loop itself shows (the box covers the bottom third of the screen, where the patrons stand) |
| `raw_<id>_<generation>.jpg` | the three generated guide sheets (locally saved previews), pose and costume only |
| `palette_check.md` | `pixelize.py check --ramp H`, `strip_check.py --ramp H`, per-frame heights, extents, single-pixel clusters and interior Ink, colour census per character |

In-game shots: `talk_shot.gd` (in `_wip`, never shipped) boots the game to the tavern on the demo profile, sets Hal's flag, walks the Newcomer beside each patron and opens their dialogue; run with
`xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-driver opengl3 --resolution 1920x1080 -s res://assets/art/_wip/tavern_cast/lane_a/talk_shot.gd -- --route=tavern --tavern-runs=1 --tavern-quiet --out=DIR --talk=mara,hal,pip --walk=250,462,820`.
The 1x files are the 3x frame reduced by nearest neighbour (one game pixel each).

## Judged against Tobin (my own reading, no critic round)

- Same kit and passes as Tobin round 4: palette letters, master palette plus Hearthlight only, 1 px Ink outline outside the silhouette, H5 rim on the upper figure's top edges, Ink sole on row 79, no single-pixel clusters in any of the 66 frames, alpha 0 or 255; the only interior Ink is each face's 2 px eye.
- Scale: Mara 50 px standing, Pip 36, Hal 40 seated on his cask (about 52 if he stood), next to Tobin's 36 seated and the Newcomer's 47 (`lineup_4x.png`).
- Reads at 1x and 3x: Mara's tankard and cloth, Hal's hood, beard, cask and lantern, Pip's cap, apron and tray are each clear at game size (`ingame_*_crop_3x.png`).
- Where they fall short of Tobin: Hal's face is small inside the hood (as on his portrait) and his cloak is one large mass with three creases, not Tobin's patched detail; Pip's face is simpler than Tobin's (no moustache or wrinkles to carry it). Neither has Tobin's eight-frame strum richness: their idles are a breath, a hand action and a blink.
