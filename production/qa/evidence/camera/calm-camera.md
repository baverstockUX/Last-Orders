# Calm combat camera (2026-12-11)

Playtest feedback: the combat camera panning felt too frantic. Change: fights,
elites and bosses rest at zoom 1 (the whole 352 px room height in view, so the
camera only scrolls sideways and the zoom no longer pumps between 1.5 and 1),
plus a 40 px follow dead zone, follow_speed 8 to 4, look ahead 56 to 40 px at
speed 3 to 1.2, nearest_bias 0.5 to 0.2 and frame_bias 0.35 to 0.2
(data/balance/rooms.json rooms.camera).

Measured with tools/camera_probe.gd (local override.cfg autoload, user arg
`--probe=DIR`) and tools/camera_probe_stats.py over 57 s autoplay fights,
seed 7, 1280 x 720:

| Room | Zoom changes / min | Zoom range | Mean pan px/s | p95 pan px/s | Direction reversals / min |
|---|---|---|---|---|---|
| Great cellar, before | 4.2 | 1.00 to 1.50 | 38 | 289 | 21 |
| Great cellar, after | 2.1 (staged moments only) | 1.00 to 1.08 | 16 | 120 | 9 |
| Cask hall, before | 3.1 | 1.00 to 1.50 | 27 | 231 | 19 |
| Cask hall, after | 1.1 (staged moments only) | 1.00 to 1.08 | 1 | 0 | 3 |

The remaining zoom moves are the staged pushes (last kill) and crit punches,
left as they were. Screenshots: before-after.png, before_great_cellar.png,
after_great_cellar.png. Full suite: 3,481 tests pass.
