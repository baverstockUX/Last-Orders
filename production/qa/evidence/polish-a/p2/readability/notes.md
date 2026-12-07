# Room readability pass (polish A, P2)

Captured 2026-12-07, Godot 4.7.2, Compatibility renderer (opengl3 under xvfb),
1280 x 720 window (2 screen px per game px), `--no-tips --route=combat_room
--act=N --kind=fight|elite --shot-delay=4` (boss: `--route=boss_room --act=1`;
death: `--moment=death --moment-at=1`).

## What changed

- Value hierarchy: solid and plank layers are lifted (plane.gain 1.2, oneway_gain
  1.15); a lit 2 px edge is drawn on every walkable stone top and 1 px on planks
  (Straw over Mould 5 in Act 1, Teal 6 over 5 in Act 2, Velvet 6 over 5 in
  Act 3); procedural surface bricks (Acts 2 and 3) sit one stone step above the
  fill; the far layer is a little darker (far_shade 0.6 to 0.55) and the mid
  layer a little lighter (mid_shade 0.72 to 0.8) so arches and pillars separate.
- Light pools: a three band stepped additive pool with 2 x 2 checker rings on
  the wall behind each candle (Hearthlight 4 in Acts 1 and 3, Drowned Teal 4 in
  Act 2 so the cistern stays cold), breathing in three hard steps at 0.8 Hz.
- Hero light: a stepped Hearthlight 5 pool (72 px) behind the first node in
  group "player", plus one PointLight2D (energy 0.9) that the real player scene
  did not have; a hero that already carries a light gets no second one.
- Atmosphere: four warm motes per pool, two or three drips per screen in Acts 1
  and 2, corner cobwebs in Acts 1 and 2. None in the gaming hall.
- Reduce flashing (or photosensitivity) holds the pools and the candle lights
  steady; Reduce motion drops motes and drips.

## Mean luminance (Rec. 601, 0 to 1)

Regions in screen pixels: wall (60,130)-(500,250); edge is the brightest row
mean in y 652-663, x 120-1160 (the floor's top edge); hero (56,562)-(104,656).
Script: `measure.py` in this folder.

| Shot | Wall before | Wall after | Edge before | Edge after | Hero before | Hero after |
|:-|-:|-:|-:|-:|-:|-:|
| act1_fight | 0.054 | 0.060 | 0.470 | 0.750 | 0.097 | 0.291 |
| act2_fight | 0.046 | 0.071 | 0.512 | 0.719 | 0.091 | 0.284 |
| act3_fight | 0.069 | 0.113 | 0.390 | 0.586 | 0.098 | 0.289 |
| act1_elite | 0.054 | 0.061 | 0.356 | 0.576 | 0.120 | 0.313 |
| act1_boss | 0.044 | 0.049 | 0.294 | 0.487 | 0.085 | 0.275 |

The hero region (sprite plus the wall behind it) is about three times brighter
than before; the back wall is nearly unchanged in Act 1 and rises slightly in
Acts 2 and 3 because the wall box there overlaps the edge of a candle pool.

## Checked by eye

- after_act1_fight, after_act2_fight, after_act3_fight, after_act1_elite,
  after_act1_boss: hero and platforms read at a glance; Act 2 stays cold, Act 3
  stays rich.
- after_act1_death: the colour drain still reads as a warm duotone with the
  pools draining with the room.

## Not verified

- Flicker, motes and drips in motion (stills only); the Reduce flashing and
  Reduce motion paths are covered by unit tests, not by a capture.
- Web export frame cost (one extra PointLight2D, up to seven additive sprites,
  up to six 4-particle emitters per room; not profiled in a browser).
- Act 1 fight rooms with candles only on the floor still have a quiet upper
  wall: the pools go where the layouts place lights.
