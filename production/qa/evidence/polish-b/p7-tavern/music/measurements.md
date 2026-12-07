# Fight layers: sync measurements

Made by `tools/audio/fight_layers.py` (its header explains the method). **Nobody has listened to these files.**
Every number below is measured on the encoded .ogg, decoded again.

| track | ships | samples track / layer | loop_offset s | trusted grid | hits vs grid p95 / max ms | grid vs track onsets median / IQR ms | 10 s window lag median / max ms (inside 8 ms) | twin diff | layer LUFS |
|---|---|---|---|---|---|---|---|---|---|
| cellar | yes | 7437456 / 7437456 | 3.645 | 90 % | 0.62 / 0.75 | 0.04 / 2.98 (n 560) | -0.66 / 1.53 (100 %, n 29) | 0.0 | -25.9 |
| drowned_cellar | NO: layer hits are off the grid | 8269439 / 8269439 | 2.894979 | 82 % | 4.39 / 14.24 | -0.54 / 5.56 (n 352) | -2.41 / 6.36 (100 %, n 33) | 0.02293 | -25.6 |
| battling_the_shadow | yes | 6069984 / 6069984 | 2.27 | 95 % | 0.69 / 1.07 | 0.17 / 5.08 (n 1134) | -0.95 / 2.17 (100 %, n 24) | 0.04455 | -26.0 |

What the columns mean:

- samples: decoded length of the track and of its layer at 48 kHz (must be equal).
- trusted grid: share of the file where nine beat-tracker runs agree on the eighth-note grid within 12 ms; the layer is silent elsewhere.
- hits vs grid: where each layer hit peaks on the onset envelope against its grid time.
- grid vs track onsets: where the track's own nearest onset peaks against each grid time (the songs are played loosely, so this spreads by a few ms; the median shows there is no steady offset).
- window lag: cross-correlation of the two onset envelopes in 10 s windows across the whole loop (positive: layer early). Flat near 0 means no drift.
- twin diff: largest sample difference between the layer's last second and the second before loop_offset (0 is identical before encoding; the codec leaves a little).

Ship rules: `{"coverage_min": 0.6, "hit_vs_grid_p95_ms": 3.0, "grid_vs_track_median_ms": 4.0, "grid_vs_track_iqr_ms": 16.0, "window_lag_max_ms": 8.0, "window_lag_share": 0.95}`

## cellar (music_act1)

Eighth note: median 0.3146 s (95.4 bpm), from 0.3101 to 0.3249 s. Bar (8 eighths): 2.517 s. Tracker runs agree on 90 % of eighths. 560 hits.

| segment s | beat-level drums | low band on / off beat |
|---|---|---|
| 4.3 to 17.7 | silent (beat phase not trusted) | 3.49 / 3.92 |
| 20.6 to 123.2 | yes | 4.39 / 3.91 |
| 130.7 to 154.8 | yes | 4.81 / 4.07 |

![cellar](cellar.png)

## drowned_cellar (music_act2)

Eighth note: median 0.2297 s (130.6 bpm), from 0.2223 to 0.2379 s. Bar (8 eighths): 1.838 s. Tracker runs agree on 83 % of eighths. 352 hits.

| segment s | beat-level drums | low band on / off beat |
|---|---|---|
| 1.6 to 8.6 | yes | 4.62 / 4.24 |
| 16.8 to 40.3 | yes | 4.79 / 3.93 |
| 45.9 to 80.7 | silent (beat phase not trusted) | 4.33 / 4.10 |
| 82.1 to 95.4 | yes | 4.37 / 3.50 |
| 102.3 to 130.2 | silent (beat phase not trusted) | 3.83 / 4.32 |
| 131.8 to 162.3 | yes | 4.44 / 3.99 |
| 167.8 to 172.1 | silent (beat phase not trusted) | 4.31 / 4.35 |

![drowned_cellar](drowned_cellar.png)

## battling_the_shadow (music_act3)

Eighth note: median 0.1549 s (193.7 bpm), from 0.1504 to 0.1656 s. Bar (8 eighths): 1.239 s. Tracker runs agree on 91 % of eighths. 1139 hits.

| segment s | beat-level drums | low band on / off beat |
|---|---|---|
| 0.1 to 7.0 | silent (beat phase not trusted) | 4.23 / 4.38 |
| 8.4 to 40.3 | yes | 3.71 / 3.37 |
| 41.3 to 60.1 | yes | 4.09 / 3.20 |
| 61.0 to 106.0 | yes | 4.90 / 3.99 |
| 108.4 to 126.4 | yes | 4.25 / 3.57 |

![battling_the_shadow](battling_the_shadow.png)
