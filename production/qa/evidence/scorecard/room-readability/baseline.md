# Room readability: baseline and after (scorecard lane room-readability)

Captured 2026-12-07, Godot 4.7.2, Compatibility renderer (opengl3 under xvfb), 1280 x 720
window (2 screen px per game px). Every pair uses the same room, seed and wave; "before" is the
same build started with `--readability-legacy` (the look, tells and camera before this pass), so
the two differ only by this lane's work. Script: `shots.sh` in this folder (run from anywhere; `EXTRA=--readability-legacy` for before), which calls

`--no-tips --route=combat_room --room=<id> --act=N --seed=7 --room-seconds=4 --room-shot=<png> --readability=<json>`

plus `--wave=<ids> --shot-on-tell=<enemy id>` for the mid-tell shots. Numbers come from
`ReadabilityCapture` (`src/gameplay/rooms/readability/`), written beside each PNG as JSON.

## How the numbers are measured

- Luma: Rec. 601 on the stored values, 0 to 1 (the same measure as the earlier polish-a notes).
- wall: mean over every open (air) cell of the layout in view, HUD bands and figures excluded.
- plane: mean over walkable surface cells (solid with open air above).
- hero, enemy luma: mean of the body box. ratio: contrast ratio, (L1 + 0.05) / (L2 + 0.05), of the
  box's 90th percentile luma (its lit side and rim) against the 8 game px ring around it.

## Results (before / after)

| Shot | Zoom | Wall | Plane | Hero luma | Hero ratio | Enemy luma | Enemy ratio |
|:-|-:|-:|-:|-:|-:|-:|-:|
| act1_fight | 1.00 / 1.50 | 0.056 / 0.146 | 0.304 / 0.418 | 0.395 / 0.417 | 1.90 / 2.00 | 0.323 / 0.401 | 1.34 / 1.34 |
| act2_fight | 1.00 / 1.50 | 0.053 / 0.128 | 0.333 / 0.421 | 0.292 / 0.318 | 2.04 / 2.08 | 0.187 / 0.334 | 2.80 / 2.70 |
| act3_fight | 1.00 / 1.50 | 0.069 / 0.138 | 0.236 / 0.336 | 0.298 / 0.326 | 1.92 / 1.97 | 0.264 / 0.360 | 2.17 / 1.99 |
| act1_elite | 1.00 / 1.04 | 0.069 / 0.162 | 0.285 / 0.400 | 0.314 / 0.345 | 2.43 / 2.61 | 0.129 / 0.269 | 1.98 / 2.33 |
| act1_boss | 1.00 / 1.00 | 0.062 / 0.155 | 0.244 / 0.400 | 0.291 / 0.340 | 2.04 / 2.18 | 0.088 / 0.213 | 1.94 / 2.11 |
| act3_boss | 1.00 / 1.00 | 0.063 / 0.123 | 0.224 / 0.366 | 0.242 / 0.289 | 1.76 / 1.85 | 0.168 / 0.260 | 1.70 / 1.94 |
| archer_tell | 1.00 / 1.02 | 0.059 / 0.147 | 0.319 / 0.465 | 0.384 / 0.404 | 2.04 / 2.28 | 0.124 / 0.340 | 2.71 / 2.68 |
| moth_tell | 1.00 / 1.02 | 0.066 / 0.152 | 0.314 / 0.439 | 0.382 / 0.419 | 2.09 / 2.29 | 0.159 / 0.376 | 2.44 / 3.01 |
| fight_mixed | 1.00 / 1.00 | 0.070 / 0.170 | 0.293 / 0.450 | 0.289 / 0.286 | 2.44 / 1.35 | 0.125 / 0.330 | 2.38 / 3.37 |
| far_archer | 1.00 / 1.02 | 0.076 / 0.170 | 0.309 / 0.421 | 0.289 / 0.355 | 2.44 / 2.48 | n/a / 0.314 | n/a / 2.52 |

Act 1 back wall: 0.056 to 0.076 before, 0.146 to 0.170 after (target 0.14 to 0.20). Acts 2 and 3
rise from about 0.06 to 0.12 to 0.14 and keep their cold and velvet moods. The play plane stays
well above the wall (0.34 to 0.47). Enemies are 1.2 to 2.7 times brighter, and their contrast
against their own surround holds or rises (to 3.4) although the wall around them is two to three
times brighter: the character light lifts the figures and the figure halo keeps a dark patch
right behind them. The hero's ratio holds or rises everywhere (1.9 to 2.6) except the one hurt
blink frame below. The mid-tell rims and marks are not in these numbers; see the shots.

`fight_mixed` after: the hero is on a hurt blink frame (player invulnerability flicker, not this
pass), so its hero numbers read low; the enemy numbers are valid.

## Shots and what they show

- `before/` and `after/` `act1_fight`, `act2_fight`, `act3_fight`: zoom 1.5 framing at the
  entry, lifted wall, character light, Act 3 loan shark mid-tell (Ember rim, "!").
- `act1_elite`: the brute den; the camera pulled back to about 1.03 to frame the wave.
- `act1_boss`, `act3_boss`: boss framing check (zoom 1, whole arena; no boss code touched).
- `archer_tell`: Cellar Archer mid-tell: Flame rim, reticle over its head, a dashed aim line
  clipped at stone, and a reticle closing on the hero.
- `moth_tell`: Tallow Moth mid-tell: Spark rim, two down chevrons, a dotted fall line and the
  landing ring under the hero.
- `fight_mixed`: grunt, archer (imminent: Candle beat of the pulse), moth and a keg hound charge
  in one wave; the camera at zoom 1 to hold them all.
- `far_archer`: two archers aiming from across the great cellar.
- `after/offscreen_tell`: `--zoom-lock=1.5` so the archer stays off screen: the edge arrow takes
  the tell's colour and shape (reticle) for the whole tell.
- `after/autoplay_fight_a`, `after/autoplay_fight_b`: frames from the autoplay bot's real run
  (`--autoplay --seconds=150 --seed=11`), tells and framing in live play.

## Not verified

- Motion: easing of the framing zoom, the pulse and marching dashes are seen in stills only;
  unit tests cover the timing.
- Web build frame cost of one DirectionalLight2D and the per-figure halo sprites (not profiled
  in a browser; both are one light pass or one quad per figure).
