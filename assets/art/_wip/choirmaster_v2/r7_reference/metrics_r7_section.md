## Round 7 (critic-r6-A.md, critic-r6-B.md)

Round 6 figures come from the round 6 strips kept in `assets/art/_wip/choirmaster_v2/r6_reference/`.

### Isolated pixels (no same-colour 4-neighbour, Ink included, share of opaque, whole strip)

| Animation | Round 6 | Round 7 |
|:-|-:|-:|
| idle_p1 | 0.50% | 0.06% |
| idle | 0.68% | 0.05% |
| idle_p3 | 1.06% | 0.06% |
| move | 0.73% | 0.05% |
| windup | 0.70% | 0.04% |
| attack | 0.90% | 0.15% |
| windup_baton_wave | 0.65% | 0.06% |
| attack_baton_wave | 0.83% | 0.14% |
| windup_crescendo_slam | 0.56% | 0.04% |
| attack_crescendo_slam | 1.10% | 0.27% |
| windup_undertow | 0.94% | 0.08% |
| windup_summon_wisps | 0.77% | 0.04% |
| windup_final_verse | 0.97% | 0.14% |
| phase_shift | 0.74% | 0.14% |
| intro | 0.87% | 0.04% |
| hurt | 0.75% | 0.10% |
| death | 0.89% | 0.02% |

Round 7 joins every 45 degree step of the Ink outline into a 4-connected stair by filling its outside corner (cm.ink_stairs); lone Ink pixels on diagonal outlines were most of the isolated count.

### Outer boundary Ink share, whole strip minimum (critic B fix 1)

| Animation | Round 6 whole | Round 7 whole | Round 6 rows 205 to 223 | Round 7 rows 205 to 223 |
|:-|-:|-:|-:|-:|
| idle_p1 | 80.6% | 100.0% | 7.4% | 100.0% |
| idle | 80.7% | 100.0% | 6.8% | 100.0% |
| idle_p3 | 72.8% | 91.0% | 26.6% | 100.0% |
| move | 74.9% | 95.2% | 4.7% | 80.5% |

### Crown colours, top 40 rows of the figure, frame 0 (critic A fix 1)

Round 7 pipes: Pewter N6 on the outer half, Ash N5 body, Dusk N4 on the inner (shadow) side, a 2 px Soot N2 mouth notch with an N7 lip under it about a third of the way down what shows, T6 only on the 2 px top lip and the outer edge. The C (Frost, Ice) metal of round 6 is gone. The count includes the hood and face pixels in those rows (the T6 there is mostly the hood's rim).

| Frame | N2 | N4 | N5 | N6 | N7 | T6 | C2 | C3 | C4 | C5 | C6 |
|:-|-:|-:|-:|-:|-:|-:|-:|-:|-:|-:|-:|
| round 6 idle_p1 f0 | 2 | 3 | 25 | 136 | 112 | 386 | 12 | 79 | 64 | 103 | 64 |
| round 7 idle_p1 f0 | 47 | 113 | 76 | 266 | 143 | 335 | 0 | 0 | 0 | 0 | 0 |
| round 6 idle f0 | 0 | 0 | 18 | 116 | 39 | 352 | 10 | 128 | 87 | 146 | 101 |
| round 7 idle f0 | 50 | 175 | 109 | 297 | 78 | 291 | 0 | 0 | 0 | 0 | 0 |
| round 6 idle_p3 f0 | 0 | 0 | 17 | 0 | 0 | 398 | 5 | 39 | 40 | 74 | 35 |
| round 7 idle_p3 f0 | 23 | 63 | 50 | 75 | 18 | 370 | 0 | 0 | 0 | 0 | 0 |

### Skirt side planes, rows 170 to 215, outer 13 px each side (critic A fix 2)

Share of the body pixels there by colour.

| Frame | T2 | T3 | T4 | T5 | T6 |
|:-|-:|-:|-:|-:|-:|
| round 6 idle_p1 f0 | 37% | 18% | 23% | 10% | 7% |
| round 7 idle_p1 f0 | 11% | 28% | 39% | 10% | 7% |
| round 6 idle f0 | 32% | 23% | 14% | 9% | 7% |
| round 7 idle f0 | 10% | 31% | 28% | 9% | 7% |
| round 6 move f0 | 29% | 22% | 16% | 13% | 7% |
| round 7 move f0 | 7% | 30% | 32% | 11% | 8% |

### Linen lit from the top (critic A fix 2)

Mean relative luminance of the linen by thirds, top to bottom, and the first row where its darkest value (N3, the hem shadow) appears. Round 7 has no N6 hairline: every linen shade starts 2 px wide.

| Frame | Upper third | Middle third | Lower third | First N3 row (linen rows) |
|:-|-:|-:|-:|:-|
| round 6 idle_p1 f0 | 0.127 | 0.111 | 0.095 | none (120 to 219) |
| round 7 idle_p1 f0 | 0.180 | 0.098 | 0.076 | 209 (120 to 219) |
| round 6 idle f0 | 0.118 | 0.128 | 0.096 | none (120 to 219) |
| round 7 idle f0 | 0.172 | 0.119 | 0.076 | 208 (120 to 219) |

### Crescendo slam follow-through (critic B fix 3)

Shape residual per step, best shift up to 4 px: round 7 46.0 22.7 14.4; round 6 46.9 22.6 15.7. On f3 the hem stays 3 px out to the strike side (hdx 0 instead of -3, flare_r 3).

